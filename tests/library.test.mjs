import assert from 'node:assert/strict';
import { appendFileSync, cpSync, mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { RuleInputError, describe, list, run, statusSentence } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';
import { checkSchema, validate } from '../lib/schema.mjs';

const root = new URL('../', import.meta.url);
const folder = name => fileURLToPath(new URL(`rules/${name}/`, root));

test('list returns the rules, sorted', () => {
  const names = list();
  assert.deepEqual(names, [...names].sort());
  assert.ok(names.includes('cdpa_duration') && names.includes('carers_allowance_earnings'));
});

for (const name of list()) {
  test(`${name}: describe gives the rule and its recorded hash`, () => {
    const rule = describe(name);
    assert.equal(rule.name, name);
    assert.match(rule.module_sha256, /^[0-9a-f]{64}$/);
    assert.deepEqual(checkSchema(rule.input, 'input'), []);
    assert.deepEqual(checkSchema(rule.output, 'output'), []);
  });

  test(`${name}: every worked example fits input, and run matches the wrapper`, async () => {
    const rule = describe(name);
    const wrapper = await import(pathToFileURL(`${folder(name)}run_model.mjs`).href);
    const examples = await workedExamples(folder(name));
    assert.ok(examples.length > 0);
    for (const { name: label, facts } of examples) {
      assert.deepEqual(validate(rule.input, facts), [], label);
      const envelope = await run(name, facts);
      assert.deepEqual(validate(rule.output, envelope.answer), [], label);
      const direct = wrapper[rule.entry.export](facts);
      assert.deepEqual(envelope.answer, direct, label);
    }
  });

  test(`${name}: the answer carries its status and caution`, async () => {
    const [{ facts }] = await workedExamples(folder(name));
    const rule = describe(name);
    const envelope = await run(name, facts);
    for (const key of ['rule', 'title', 'answer', 'status', 'reviewed_by', 'caution', 'sources', 'applies_in',
      'checked_on', 'review_by', 'past_review_date', 'not_covered', 'module_sha256']) {
      assert.ok(key in envelope, key);
    }
    assert.equal(envelope.rule, name);
    assert.equal(envelope.module_sha256, rule.module_sha256);
    assert.ok(envelope.caution.startsWith(statusSentence(rule)));
    assert.ok(envelope.caution.includes(rule.caution));
    assert.equal('figures_on_file' in envelope, 'figures_on_file' in rule);
  });

  test(`${name}: past_review_date follows the date`, async () => {
    const [{ facts }] = await workedExamples(folder(name));
    const rule = describe(name);
    const before = await run(name, facts, { today: rule.review_by });
    assert.equal(before.past_review_date, false);
    assert.doesNotMatch(before.caution, /has passed/);
    const after = await run(name, facts, { today: '2030-01-01' });
    assert.equal(after.past_review_date, true);
    assert.match(after.caution, /has passed/);
    assert.equal(typeof (await run(name, facts)).past_review_date, 'boolean');
  });
}

test('invalid facts throw RuleInputError naming the path', async () => {
  await assert.rejects(
    run('cdpa_duration', { work: { computer_generated: false, made: 'x', available: null, uk_origin: true, origin_term: null }, authors: [] }),
    error => error instanceof RuleInputError && error.problems.some(p => p.startsWith('work.made:')),
  );
  await assert.rejects(run('cdpa_duration', {}), error => error instanceof RuleInputError && error.problems.length === 2);
});

test('an unknown rule throws and lists the names', async () => {
  await assert.rejects(run('nope', {}), error => !(error instanceof RuleInputError) && /cdpa_duration/.test(error.message));
  assert.throws(() => describe('../etc'), /Unknown rule/);
});

test('a wrapper RangeError becomes a RuleInputError with its message', async () => {
  const facts = {
    limit_pence: 20400, weekly_rate_pence: 8645, weeks: 2,
    pays: [{ pence: 100, due: 0, period: 'month' }], // the wrapper wants `next` for a monthly payment
  };
  await assert.rejects(run('carers_allowance_earnings', facts), error => {
    assert.ok(error instanceof RuleInputError);
    assert.match(error.problems[0], /next must be a whole number/);
    return true;
  });
});

test('a year below nought is refused, because the copyright model counts from nought', async () => {
  const work = { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null };
  const author = { known_from: 1990, died: 2000, uk_national: true };
  const refusals = [
    [{ work: { ...work, made: -5 }, authors: [] }, 'work.made:'],
    [{ work: { ...work, available: -1 }, authors: [] }, 'work.available:'],
    [{ work: { ...work, origin_term: -1 }, authors: [] }, 'work.origin_term:'],
    [{ work, authors: [{ ...author, known_from: -1 }] }, 'authors[0].known_from:'],
    [{ work, authors: [{ ...author, died: -1 }] }, 'authors[0].died:'],
  ];
  for (const [facts, path] of refusals) {
    await assert.rejects(run('cdpa_duration', facts), error =>
      error instanceof RuleInputError && error.problems.some(p => p.startsWith(path) && /at least 0/.test(p)), path);
  }
});

// Found by tests/random.test.mjs on 9 December 2026: the built module throws a string, not
// an error, when a year or a year plus the term is past the largest number it holds, and
// the copyright wrapper let that string through.
test('a year too large for the copyright model is refused, not thrown as a string', async () => {
  const work = { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null };
  const author = { known_from: 1990, died: 2000, uk_national: true };
  const largest = 2 ** 48 - 1;
  const refusals = [
    { work: { ...work, made: largest - 69 }, authors: [] },
    { work: { ...work, made: Number.MAX_SAFE_INTEGER }, authors: [author] },
    { work: { ...work, computer_generated: true, made: largest + 1 }, authors: [] },
    { work, authors: [{ ...author, died: largest - 69 }] },
    { work, authors: [{ ...author, died: Number.MAX_SAFE_INTEGER }] },
  ];
  for (const facts of refusals) {
    await assert.rejects(run('cdpa_duration', facts), error => {
      assert.ok(error instanceof RuleInputError, `threw ${typeof error === 'string' ? `the string "${error}"` : error}`);
      assert.match(error.problems[0], /a year too large to work out/);
      return true;
    });
  }
  // The last year that still fits is answered.
  const fits = await run('cdpa_duration', { work, authors: [{ ...author, died: largest - 70 }] });
  assert.equal(fits.answer.expires_end_of, largest);
});

test('facts too large to work through are refused in plain words', async () => {
  const facts = { limit_pence: 20400, weekly_rate_pence: 8645, weeks: 1_000_000, pays: [] };
  await assert.rejects(run('carers_allowance_earnings', facts), error => {
    assert.ok(error instanceof RuleInputError);
    assert.match(error.problems[0], /too large/);
    assert.doesNotMatch(error.message, /call stack/i);
    return true;
  });
});

test('the status sentence is the one carried in the answer', async () => {
  for (const name of list()) {
    const rule = describe(name);
    assert.match(statusSentence(rule), rule.status === 'proved' ? /^Proved by machine/ : /^Reviewed by/);
  }
});

const firstExample = async name => (await workedExamples(folder(name)))[0].facts;

test('a "today" option that is not a real date is a TypeError', async () => {
  const facts = await firstExample('cdpa_duration');
  for (const today of ['08/12/2027', new Date('nonsense'), '2027-02-30']) {
    await assert.rejects(run('cdpa_duration', facts, { today }), TypeError, String(today));
  }
});

test('a "today" option can be a text date or a Date, and moves past_review_date', async () => {
  const facts = await firstExample('cdpa_duration');
  assert.equal((await run('cdpa_duration', facts, { today: '2999-01-01' })).past_review_date, true);
  const early = new Date('2000-01-01T00:00:00Z');
  assert.equal((await run('cdpa_duration', facts, { today: early })).past_review_date, false);
});

// A list (or an object) with another inside it, `depth` times, built without recursion.
function nested(kind, depth) {
  let value = kind === 'array' ? [] : {};
  for (let i = 0; i < depth; i += 1) value = kind === 'array' ? [value] : { a: value };
  return value;
}

for (const name of list()) {
  test(`${name}: very deeply nested extra facts are refused as RuleInputError`, async () => {
    const facts = await firstExample(name);
    const first = Object.keys(facts)[0];
    for (const kind of ['array', 'object']) {
      for (const key of [first, 'zzz']) {
        await assert.rejects(run(name, { ...facts, [key]: nested(kind, 20000) }),
          error => error instanceof RuleInputError, `${kind} under ${key}`);
      }
    }
  });
}

test('a module changed after it was checked is refused, an untouched copy is not', async () => {
  const scratch = mkdtempSync(join(tmpdir(), 'library-copy-'));
  try {
    const make = label => {
      const copy = join(scratch, label);
      mkdirSync(join(copy, 'rules'), { recursive: true });
      cpSync(new URL('index.mjs', root), join(copy, 'index.mjs'));
      cpSync(new URL('lib/', root), join(copy, 'lib'), { recursive: true });
      cpSync(new URL('rules/cdpa_duration/', root), join(copy, 'rules', 'cdpa_duration'), { recursive: true });
      return copy;
    };
    const load = async copy => import(pathToFileURL(join(copy, 'index.mjs')).href);

    const untouched = await load(make('untouched'));
    assert.equal(untouched.describe('cdpa_duration').module_sha256, describe('cdpa_duration').module_sha256);

    const changed = make('changed');
    appendFileSync(join(changed, 'rules', 'cdpa_duration', 'cdpa_duration.mjs'), '\n');
    const library = await load(changed);
    assert.throws(() => library.describe('cdpa_duration'), /recorded hash/);
    const facts = await firstExample('cdpa_duration');
    await assert.rejects(library.run('cdpa_duration', facts), /recorded hash/);
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
});
