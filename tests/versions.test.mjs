// A rule's name stays tied to one version of its source. When the source is replaced, the
// new version is a new rule, and the old one says so: "When a source changes" in
// CONTRIBUTING.md. No rule in the library has been replaced yet, so these tests use
// made-up ones: first a description that exists only here, then a copy of the library
// with a made-up successor to the copyright rule in it.
import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { answerFrom, supersededSentence } from '../lib/envelope.mjs';
import { workedExamples } from '../lib/examples.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));

// A rule that exists only in this file: it doubles a number.
const madeUp = extra => ({
  name: 'made_up',
  title: 'A made-up rule',
  question: 'What is twice this number?',
  status: 'proved',
  reviewed_by: null,
  caution: 'This rule is made up.',
  sources: [{ title: 'A made-up source', url: 'https://example.invalid/source' }],
  applies_in: null,
  checked_on: '2026-12-09',
  review_by: '2027-12-09',
  not_covered: ['Everything else.'],
  input: { type: 'object', required: ['n'], additionalProperties: false, properties: { n: { type: 'integer', minimum: 0 } } },
  output: { type: 'object', required: ['twice'], additionalProperties: false, properties: { twice: { type: 'integer' } } },
  module_sha256: '0'.repeat(64),
  ...extra,
});
const double = () => facts => ({ twice: facts.n * 2 });
const PROVED = 'Proved by machine to keep its own stated claims. That does not show the reading of the source is right.';
const REPLACED = 'This rule follows its source as it stood up to 2027-03-31; for the source as it stands after that day, use the rule made_up_2027.';

test('a rule that has not been replaced says nothing about versions', async () => {
  const rule = madeUp();
  assert.equal(supersededSentence(rule), '');
  const envelope = await answerFrom('made_up', rule, { n: 4 }, '2026-12-09', double);
  assert.deepEqual(envelope.answer, { twice: 8 });
  assert.equal(envelope.caution, `${PROVED} This rule is made up.`);
  for (const key of ['in_force_from', 'in_force_to', 'superseded_by']) assert.equal(key in envelope, false, key);
});

test('a rule that names its successor says so in one sentence of the caution', async () => {
  const rule = madeUp({ in_force_from: '2020-01-01', in_force_to: '2027-03-31', superseded_by: 'made_up_2027' });
  assert.equal(supersededSentence(rule), REPLACED);
  const envelope = await answerFrom('made_up', rule, { n: 4 }, '2026-12-09', double);
  assert.equal(envelope.caution, `${PROVED} This rule is made up. ${REPLACED}`);
  assert.equal(envelope.caution.split('made_up_2027').length, 2, 'the successor is named once');
  assert.equal(envelope.in_force_from, '2020-01-01');
  assert.equal(envelope.in_force_to, '2027-03-31');
  assert.equal(envelope.superseded_by, 'made_up_2027');
  // The old rule still answers, and its answer is its own.
  assert.deepEqual(envelope.answer, { twice: 8 });
  assert.equal(envelope.rule, 'made_up');
});

test('the sentence about a successor comes before the one about a review date that has passed', async () => {
  const rule = madeUp({ in_force_to: '2027-03-31', superseded_by: 'made_up_2027' });
  const envelope = await answerFrom('made_up', rule, { n: 1 }, '2030-01-01', double);
  assert.equal(envelope.past_review_date, true);
  assert.ok(envelope.caution.startsWith(`${PROVED} This rule is made up. ${REPLACED} This rule was due to be read against its source again by 2027-12-09`));
});

test('the rule written for the new version carries its first day and no sentence', async () => {
  const rule = madeUp({ name: 'made_up_2027', in_force_from: '2027-04-01' });
  const envelope = await answerFrom('made_up_2027', rule, { n: 1 }, '2027-06-01', double);
  assert.equal(envelope.in_force_from, '2027-04-01');
  assert.equal(envelope.caution, `${PROVED} This rule is made up.`);
  assert.equal('superseded_by' in envelope, false);
});

// A copy of what the library needs to run, with a made-up rule cdpa_duration_2030 beside
// the copyright rule and the copyright rule marked as replaced by it.
function libraryWithASuccessor() {
  const copy = mkdtempSync(join(tmpdir(), 'versions-'));
  for (const file of ['index.mjs', 'package.json']) cpSync(`${root}${file}`, join(copy, file));
  for (const folder of ['lib', 'mcp']) cpSync(`${root}${folder}`, join(copy, folder), { recursive: true });
  for (const name of readdirSync(`${root}rules`)) {
    const from = `${root}rules/${name}`;
    const to = join(copy, 'rules', name);
    mkdirSync(to, { recursive: true });
    for (const file of readdirSync(from)) {
      if (/\.(mjs|sha256|json|md)$/.test(file)) cpSync(join(from, file), join(to, file));
    }
  }
  const old = join(copy, 'rules', 'cdpa_duration');
  const next = join(copy, 'rules', 'cdpa_duration_2030');
  cpSync(old, next, { recursive: true });
  const built = readFileSync(join(next, 'cdpa_duration.mjs'));
  writeFileSync(join(next, 'cdpa_duration_2030.mjs'), built);
  writeFileSync(join(next, 'cdpa_duration_2030.mjs.sha256'),
    `${createHash('sha256').update(built).digest('hex')}  cdpa_duration_2030.mjs\n`);
  const edit = (folder, change) => {
    const path = join(folder, 'rule.json');
    const rule = JSON.parse(readFileSync(path, 'utf8'));
    change(rule);
    writeFileSync(path, `${JSON.stringify(rule, null, 2)}\n`);
  };
  edit(next, rule => { rule.name = 'cdpa_duration_2030'; rule.in_force_from = '2030-01-01'; });
  edit(old, rule => { rule.in_force_to = '2029-12-31'; rule.superseded_by = 'cdpa_duration_2030'; });
  return copy;
}

const SENTENCE = 'This rule follows its source as it stood up to 2029-12-31; for the source as it stands after that day, use the rule cdpa_duration_2030.';

test('in a library where a rule has been replaced, both stay callable and the old one says which follows it', async () => {
  const copy = libraryWithASuccessor();
  try {
    // The check accepts both descriptions.
    for (const name of ['cdpa_duration', 'cdpa_duration_2030']) {
      const done = spawnSync(process.execPath, [join(copy, 'lib', 'check_rule.mjs'), join(copy, 'rules', name)], { encoding: 'utf8' });
      assert.equal(done.status, 0, done.stdout + done.stderr);
    }

    // Called from a program.
    const library = await import(pathToFileURL(join(copy, 'index.mjs')).href);
    assert.ok(library.list().includes('cdpa_duration') && library.list().includes('cdpa_duration_2030'));
    const { facts } = (await workedExamples(`${root}rules/cdpa_duration/`))[0];
    const before = await library.run('cdpa_duration', facts, { today: '2026-12-09' });
    const after = await library.run('cdpa_duration_2030', facts, { today: '2026-12-09' });
    assert.ok(before.caution.includes(SENTENCE));
    assert.equal(before.superseded_by, 'cdpa_duration_2030');
    assert.equal(before.in_force_to, '2029-12-31');
    assert.equal(after.caution.includes('cdpa_duration_2030'), false);
    assert.equal(after.in_force_from, '2030-01-01');
    assert.deepEqual(before.answer, after.answer);

    // From a browser: the generated entry says the same.
    const built = spawnSync(process.execPath, [join(copy, 'lib', 'build_browser.mjs')], { encoding: 'utf8' });
    assert.equal(built.status, 0, built.stdout + built.stderr);
    const browser = await import(pathToFileURL(join(copy, 'browser.mjs')).href);
    assert.deepEqual(await browser.run('cdpa_duration', facts, { today: '2026-12-09' }), before);

    // To an AI assistant: the tool's description says it before the tool is ever called.
    const server = spawn(process.execPath, [join(copy, 'mcp', 'server.mjs')], { stdio: ['pipe', 'pipe', 'inherit'] });
    let out = '';
    server.stdout.on('data', chunk => { out += chunk; });
    server.stdin.end(`${JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'tools/list' })}\n`);
    await new Promise(resolve => server.on('close', resolve));
    const tools = JSON.parse(out.trim().split('\n')[0]).result.tools;
    const described = name => tools.find(tool => tool.name === name).description;
    assert.ok(described('cdpa_duration').includes(`${SENTENCE} Not covered:`));
    assert.equal(described('cdpa_duration_2030').includes('This rule follows its source as it stood'), false);
    assert.equal(described('carers_allowance_earnings').includes('This rule follows its source as it stood'), false);
  } finally {
    rmSync(copy, { recursive: true, force: true });
  }
});
