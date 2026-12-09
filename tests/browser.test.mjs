// browser.mjs, the entry point for a browser: that it is the file its script generates,
// that nothing it loads needs Node, and that it gives what index.mjs gives.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import * as nodeModule from 'node:module';
import { dirname, relative, resolve } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import * as browser from '../browser.mjs';
import * as library from '../index.mjs';
import { generated } from '../lib/build_browser.mjs';
import { workedExamples } from '../lib/examples.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const TODAY = '2026-12-09';

// What a call came to, in a form two calls can be compared by.
const outcome = async call => {
  try {
    return { result: await call() };
  } catch (error) {
    return { threw: error.name, message: error.message, problems: error.problems };
  }
};

test('browser.mjs is the file lib/build_browser.mjs generates', () => {
  assert.equal(readFileSync(`${root}browser.mjs`, 'utf8'), generated(),
    'run  node lib/build_browser.mjs  and commit browser.mjs');
});

// Every file browser.mjs can load: the files its import and export statements and its
// import() calls name, and theirs in turn. An import() whose address is not written out
// could load anything, so it is a finding.
const loadedBy = start => {
  const files = [];
  const visit = file => {
    if (files.includes(file)) return;
    files.push(file);
    const text = readFileSync(file, 'utf8');
    const code = text.split('\n').map(line => (line.trimStart().startsWith('//') ? '' : line)).join('\n');
    const named = [
      ...[...text.matchAll(/^\s*(?:import|export)\b[^'"\n]*?from\s*['"]([^'"]+)['"]/gm)].map(found => found[1]),
      ...[...code.matchAll(/\bimport\s*\(\s*'(\.\.?\/[^']+)'\s*\)/g)].map(found => found[1]),
    ];
    for (const found of code.matchAll(/\bimport\s*\(\s*([^)]*)\)/g)) {
      if (/^'node:[a-z_/]+'$/.test(found[1].trim())) continue;  // checked by the test below
      assert.match(found[1].trim(), /^'\.\.?\/[^']+'$/, `${relative(root, file)} has import(${found[1]}), whose address is not written out`);
    }
    for (const specifier of named) {
      assert.match(specifier, /^\.\.?\//, `${relative(root, file)} imports ${specifier}, which is not a file beside it`);
      const target = resolve(dirname(file), specifier);
      assert.ok(target.startsWith(root) && existsSync(target), `${relative(root, file)} imports ${specifier}, which is not in the library`);
      visit(target);
    }
    for (const [, specifier] of text.matchAll(/^\s*import\s*['"]([^'"]+)['"]/gm)) {
      assert.fail(`${relative(root, file)} imports ${specifier} for its effects`);
    }
  };
  visit(start);
  return files;
};

test('nothing browser.mjs loads imports a Node module', () => {
  const files = loadedBy(`${root}browser.mjs`);
  const names = files.map(file => relative(root, file));
  assert.ok(names.includes('lib/envelope.mjs') && names.includes('lib/schema.mjs'));
  for (const rule of library.list()) {
    assert.ok(names.includes(`rules/${rule}/run_model.mjs`) && names.includes(`rules/${rule}/${rule}.mjs`), rule);
  }
  // A wrapper may ask for Node only in its command-line part, which starts with a test
  // that a browser does not pass. Anywhere else, the word is a finding.
  const guard = 'if (globalThis.process?.argv?.[1]) {';
  for (const file of files) {
    const text = readFileSync(file, 'utf8');
    const code = text.split('\n').map(line => (line.trimStart().startsWith('//') ? '' : line)).join('\n');
    const guarded = code.indexOf(guard);
    for (const found of code.matchAll(/['"]node:[a-z_/]+['"]|\brequire\s*\(|\bprocess\b/g)) {
      const allowed = guarded !== -1 && found.index >= guarded;
      assert.ok(allowed, `${relative(root, file)} uses ${found[0]} outside a command-line part`);
    }
  }
});

test('browser.mjs loads a rule only when it is run, and only once its facts fit', { skip: typeof nodeModule.registerHooks !== 'function' && 'this Node has no module.registerHooks' }, async () => {
  const asked = (await workedExamples(`${root}rules/cdpa_duration/`))[0].facts;
  const script = `
    import { registerHooks } from 'node:module';
    import { readFileSync, writeSync } from 'node:fs';
    const asked = JSON.parse(readFileSync(0, 'utf8'));
    const loaded = [];
    registerHooks({
      load(url, context, next) {
        const at = url.indexOf('/rules/');
        if (at !== -1) loaded.push(url.slice(at + 1));
        return next(url, context);
      },
    });
    const browser = await import(${JSON.stringify(new URL('../browser.mjs', import.meta.url).href)});
    const seen = {};
    seen.imported = [...loaded];
    for (const name of browser.list()) browser.describe(name);
    seen.described = [...loaded];
    try { await browser.run('carers_allowance_earnings', { not_a_fact: 1 }); } catch {}
    seen.refused = [...loaded];
    await browser.run('cdpa_duration', asked, { today: ${JSON.stringify(TODAY)} });
    seen.run = [...loaded];
    await browser.run('cdpa_duration', asked, { today: ${JSON.stringify(TODAY)} });
    seen.again = [...loaded];
    await browser.run('chaps_scam_reimbursement', ${JSON.stringify((await workedExamples(`${root}rules/chaps_scam_reimbursement/`))[0].facts)}, { today: ${JSON.stringify(TODAY)} });
    seen.chaps = [...loaded];
    writeSync(1, JSON.stringify(seen));
  `;
  const seen = JSON.parse(execFileSync(process.execPath, ['--input-type=module', '-e', script],
    { input: JSON.stringify(asked), encoding: 'utf8', cwd: root, maxBuffer: 16 * 1024 * 1024 }));
  assert.deepEqual(seen.imported, [], 'importing browser.mjs loads no rule');
  assert.deepEqual(seen.described, [], 'list() and describe() load no rule');
  assert.deepEqual(seen.refused, [], 'facts that do not fit are refused before the rule is loaded');
  assert.deepEqual(seen.run.slice().sort(), ['rules/cdpa_duration/cdpa_duration.mjs', 'rules/cdpa_duration/run_model.mjs']);
  assert.deepEqual(seen.again, seen.run, 'a rule is loaded once');
  const chaps = seen.chaps.slice(seen.run.length);
  assert.ok(chaps.length > 0 && chaps.every(file => /^rules\/(chaps|app)_scam_reimbursement\//.test(file)), chaps.join(', '));
});

test('browser.mjs lists and describes the rules as index.mjs does', () => {
  assert.deepEqual(browser.list(), library.list());
  for (const name of library.list()) assert.deepEqual(browser.describe(name), library.describe(name));
  assert.equal(browser.RuleInputError, library.RuleInputError);
  assert.equal(browser.statusSentence, library.statusSentence);
  // What describe() hands out is the caller's own copy.
  browser.describe('cdpa_duration').caution = 'changed';
  assert.equal(browser.describe('cdpa_duration').caution, library.describe('cdpa_duration').caution);
});

test('browser.mjs gives the same result as index.mjs for every worked example', async () => {
  let compared = 0;
  for (const name of library.list()) {
    const examples = await workedExamples(`${root}rules/${name}/`);
    assert.ok(examples.length > 0, name);
    for (const { name: example, facts } of examples) {
      for (const today of [TODAY, '2099-01-01']) {
        const fromBrowser = await outcome(() => browser.run(name, facts, { today }));
        const fromNode = await outcome(() => library.run(name, facts, { today }));
        assert.deepEqual(fromBrowser, fromNode, `${name}: ${example}`);
        compared += 1;
      }
    }
  }
  assert.ok(compared >= 100, `only ${compared} comparisons were made`);
});

test('browser.mjs refuses what index.mjs refuses, in the same words', async () => {
  const cases = [
    ['no_such_rule', {}, {}],
    ['__proto__', {}, {}],
    ['cdpa_duration', {}, {}],
    ['cdpa_duration', null, {}],
    ['cdpa_duration', { work: { computer_generated: false, made: 2 ** 48, available: null, uk_origin: true, origin_term: null }, authors: [] }, {}],
    ['carers_allowance_earnings', { limit_pence: 20400, weekly_rate_pence: 8645, weeks: 2, pays: [{ pence: 100, due: 0, period: 'month' }] }, {}],
    ['carers_allowance_earnings', { limit_pence: 20400, weekly_rate_pence: 8645, weeks: 1_000_000, pays: [] }, {}],
    ['cdpa_duration', {}, { today: 'tomorrow' }],
  ];
  for (const [name, facts, options] of cases) {
    const fromBrowser = await outcome(() => browser.run(name, facts, options));
    const fromNode = await outcome(() => library.run(name, facts, options));
    assert.ok(fromNode.threw, `${name} was expected to be refused`);
    assert.deepEqual(fromBrowser, fromNode, name);
  }
  assert.throws(() => browser.describe('no_such_rule'), /Unknown rule "no_such_rule"\. The rules are: app_scam_deadlines,/);
});

// The nearest thing to a browser that Node can be made into: every Node module is refused
// at the point of asking, and there is no `process`. browser.mjs must still load and answer.
test('browser.mjs loads and answers with every Node module refused and no process', { skip: typeof nodeModule.registerHooks !== 'function' && 'this Node has no module.registerHooks' }, async () => {
  const asked = {};
  for (const name of library.list()) asked[name] = (await workedExamples(`${root}rules/${name}/`))[0].facts;
  const script = `
    import { registerHooks, builtinModules } from 'node:module';
    import { readFileSync, writeSync } from 'node:fs';
    const asked = JSON.parse(readFileSync(0, 'utf8'));
    const refused = [];
    registerHooks({
      resolve(specifier, context, next) {
        if (specifier.startsWith('node:') || builtinModules.includes(specifier)) {
          refused.push(specifier);
          throw new Error('a Node module was asked for: ' + specifier);
        }
        return next(specifier, context);
      },
    });
    delete globalThis.process;
    const browser = await import(${JSON.stringify(new URL('../browser.mjs', import.meta.url).href)});
    const answers = {};
    for (const [name, facts] of Object.entries(asked)) answers[name] = await browser.run(name, facts, { today: ${JSON.stringify(TODAY)} });
    writeSync(1, JSON.stringify({ process: typeof globalThis.process, refused, rules: browser.list(), answers }));
  `;
  const out = JSON.parse(execFileSync(process.execPath, ['--input-type=module', '-e', script],
    { input: JSON.stringify(asked), encoding: 'utf8', cwd: root, maxBuffer: 16 * 1024 * 1024 }));
  assert.equal(out.process, 'undefined');
  assert.deepEqual(out.refused, []);
  assert.deepEqual(out.rules, library.list());
  for (const [name, facts] of Object.entries(asked)) {
    assert.deepEqual(out.answers[name], await library.run(name, facts, { today: TODAY }), name);
  }
});
