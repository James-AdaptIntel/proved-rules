import assert from 'node:assert/strict';
import { appendFileSync, cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { createHash } from 'node:crypto';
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

const sha256File = path => createHash('sha256').update(readFileSync(path)).digest('hex');

for (const name of list()) {
  test(`${name}: describe gives the rule and its recorded hash`, () => {
    const rule = describe(name);
    assert.equal(rule.name, name);
    assert.match(rule.module_sha256, /^[0-9a-f]{64}$/);
    assert.equal(rule.module_sha256, sha256File(`${folder(name)}${name}.mjs`));
    assert.equal(rule.wrapper_sha256, sha256File(`${folder(name)}${rule.entry.module}`));
    assert.equal(rule.rule_json_sha256, sha256File(`${folder(name)}rule.json`));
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
      'checked_on', 'review_by', 'past_review_date', 'not_covered', 'module_sha256', 'wrapper_sha256', 'rule_json_sha256']) {
      assert.ok(key in envelope, key);
    }
    assert.equal(envelope.rule, name);
    assert.equal(envelope.module_sha256, rule.module_sha256);
    assert.equal(envelope.wrapper_sha256, rule.wrapper_sha256);
    assert.equal(envelope.rule_json_sha256, rule.rule_json_sha256);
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
// an error, when a year or a year plus the term is past the largest number it holds. Since
// challenge 14 the input description gives the largest year that fits, so such a year is
// refused before the module runs.
test('a year too large for the copyright model is refused, not thrown as a string', async () => {
  const work = { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null };
  const author = { known_from: 1990, died: 2000, uk_national: true };
  const largest = 2 ** 48 - 1;
  const refusals = [
    [{ work: { ...work, made: largest - 69 }, authors: [] }, 'work.made:'],
    [{ work: { ...work, made: Number.MAX_SAFE_INTEGER }, authors: [author] }, 'work.made:'],
    [{ work: { ...work, computer_generated: true, made: largest + 1 }, authors: [] }, 'work.made:'],
    [{ work, authors: [{ ...author, died: largest - 69 }] }, 'authors[0].died:'],
    [{ work, authors: [{ ...author, died: Number.MAX_SAFE_INTEGER }] }, 'authors[0].died:'],
  ];
  for (const [facts, path] of refusals) {
    await assert.rejects(run('cdpa_duration', facts), error => {
      assert.ok(error instanceof RuleInputError, `threw ${typeof error === 'string' ? `the string "${error}"` : error}`);
      assert.ok(error.problems.some(p => p.startsWith(path) && /at most 281474976710585/.test(p)), error.problems.join('; '));
      return true;
    });
  }
  // The last year that still fits is answered.
  const fits = await run('cdpa_duration', { work, authors: [{ ...author, died: largest - 70 }] });
  assert.equal(fits.answer.expires_end_of, largest);
});

// Challenge 14: the copyright wrapper imported on its own, with no input description in
// front of it, gave answers to malformed facts. It now refuses what the library refuses.
test('the copyright wrapper called directly refuses malformed facts', async () => {
  const { expiresEndOf, run: direct, LARGEST_YEAR, MOST_AUTHORS } = await import('../rules/cdpa_duration/run_model.mjs');
  const work = { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null };
  const author = { known_from: 1990, died: 2000, uk_national: true };
  const { died, ...noDeath } = author;
  const { available, ...noAvailable } = work;
  const refusals = [
    [{ work, authors: [noDeath] }, /must give died/],
    [{ work: noAvailable, authors: [] }, /must give available/],
    [{ work: { ...work, computer_generated: 'false' }, authors: [] }, /computer_generated must be true or false/],
    [{ work: { ...work, uk_origin: 'no' }, authors: [] }, /uk_origin must be true or false/],
    [{ work, authors: [{ ...author, uk_national: 1 }] }, /uk_national must be true or false/],
    [{ work: { ...work, computer_generated: true, made: -10 }, authors: [] }, /work.made must be a year/],
    [{ work: { ...work, made: 2000.5 }, authors: [] }, /work.made must be a year/],
    [{ work: { ...work, made: '1990' }, authors: [] }, /work.made must be a year/],
    [{ work: { ...work, origin_term: LARGEST_YEAR + 1 }, authors: [] }, /origin_term must be no later than/],
    [{ work: { ...work, mde: 1990 }, authors: [] }, /mde is not one of the facts/],
    [{ work, authors: [{ ...author, dead: 2000 }] }, /dead is not one of the facts/],
    [{ work, authors: [], extra: 1 }, /extra is not one of the facts/],
    [{ work, authors: {} }, /authors must be a list/],
    [{ work, authors: [, author] }, /authors\[0\]\) must be an object/],
    [{ work, authors: Array(MOST_AUTHORS + 1).fill(author) }, /no more than 1000 authors/],
    [{ work: null, authors: [] }, /the work must be an object/],
    [null, /a case must be an object/],
  ];
  for (const [facts, message] of refusals) {
    assert.throws(() => expiresEndOf(facts), error => error instanceof RangeError && message.test(error.message), String(message));
    assert.throws(() => direct(facts), RangeError);
  }
  assert.equal(expiresEndOf({ work, authors: [author] }), 2070);
  assert.equal(expiresEndOf({ work, authors: [{ ...author, died: null }] }), null);
  assert.equal(expiresEndOf({ work, authors: Array(MOST_AUTHORS).fill(author) }), 2070);
  assert.equal(expiresEndOf({ work, authors: [{ ...author, died: LARGEST_YEAR }] }), 2 ** 48 - 1);
});

// Challenge 25 of the carers rule: called directly, its runner read an optional fact given
// as null as the fact's default, where the library refuses it.
test('the carers runner called directly refuses an optional fact given as null', async () => {
  const { run: direct } = await import('../rules/carers_allowance_earnings/run_model.mjs');
  const base = { limit_pence: 19600, weekly_rate_pence: 8310, weeks: 2,
    pays: [{ pence: 10000, due: 0, next: 1, period: 'days', days: 7 }] };
  const pay = base.pays[0];
  const none = { pence: 100, due: 0, period: 'none' };
  const nulls = [
    { ...base, pays: [{ ...pay, source: null }] },
    { ...base, pays: [{ ...pay, kind: null }] },
    { ...base, pays: [{ ...none, least_weeks: null }] },
    { ...base, pays: [{ ...none, spread_limit_pence: null }] },
    { ...base, facts: { cycle_weeks: null } },
    { ...base, facts: { not_every_week: null } },
    { ...base, averaging: null },
    { ...base, limit_changes: null },
    { ...base, pays: [{ ...pay, source: undefined }] },
  ];
  for (const facts of nulls) {
    assert.throws(() => direct(facts), error => error instanceof RangeError && /must be left out or given/.test(error.message));
    await assert.rejects(run('carers_allowance_earnings', facts), RuleInputError);
  }
  // Left out, each takes its default.
  assert.equal(direct(base).weeks_lost, 0);
  assert.equal(direct({ ...base, pays: [none] }).weeks_lost, 0);
});

test('facts too large to work through are refused in plain words', async () => {
  const facts = { limit_pence: 20400, weekly_rate_pence: 8645, weeks: 1_000_000, pays: [] };
  await assert.rejects(run('carers_allowance_earnings', facts), error => {
    assert.ok(error instanceof RuleInputError);
    assert.match(error.problems[0], /weeks: must be at most 1000/);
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

    const wrapperChanged = make('wrapper-changed');
    appendFileSync(join(wrapperChanged, 'rules', 'cdpa_duration', 'run_model.mjs'), '\n// edited\n');
    const wrapperLib = await load(wrapperChanged);
    assert.notEqual(wrapperLib.describe('cdpa_duration').wrapper_sha256, describe('cdpa_duration').wrapper_sha256);
    assert.equal(wrapperLib.describe('cdpa_duration').module_sha256, describe('cdpa_duration').module_sha256);
    const wrapperRun = await wrapperLib.run('cdpa_duration', facts);
    assert.equal(wrapperRun.wrapper_sha256, wrapperLib.describe('cdpa_duration').wrapper_sha256);

    const schemaChanged = make('schema-changed');
    appendFileSync(join(schemaChanged, 'rules', 'cdpa_duration', 'rule.json'), '\n');
    const schemaLib = await load(schemaChanged);
    assert.notEqual(schemaLib.describe('cdpa_duration').rule_json_sha256, describe('cdpa_duration').rule_json_sha256);
    const schemaRun = await schemaLib.run('cdpa_duration', facts);
    assert.equal(schemaRun.rule_json_sha256, schemaLib.describe('cdpa_duration').rule_json_sha256);
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
});

test('uk_transaction_reporting_scope schema enforces trade_date and conditional underlying rules', async () => {
  const base = await firstExample('uk_transaction_reporting_scope');
  const rule = describe('uk_transaction_reporting_scope');
  const venues = {
    uk_trading_venue: false,
    uk_overseas_mtf_otf: false,
    gibraltar_trading_venue: false,
    eu_trading_venue: false,
  };

  assert.deepEqual(validate(rule.input, base), []);

  const invalidCases = [
    [{ ...base, trade_date: '2020-12-31' }, 'trade_date:'],
    [{ ...base, trade_date: '2200-01-01' }, 'trade_date:'],
    [{ ...base, trade_date: '2025-02-29' }, 'trade_date:'],
    [{ ...base, trade_date: '2026/07/06' }, 'trade_date:'],
    [{ ...base, underlying: { kind: 'none', immediate: venues } }, 'underlying.immediate:'],
    [{ ...base, underlying: { kind: 'single_chain', deeper: [] } }, 'underlying.immediate:'],
    [{ ...base, underlying: { kind: 'single_chain', immediate: venues, constituents: [] } }, 'underlying.constituents:'],
    [{ ...base, underlying: { kind: 'instrument_index', constituents: [] } }, 'underlying.constituents_confirmed:'],
    [{ ...base, underlying: { kind: 'instrument_index', constituents_confirmed: true } }, 'underlying.constituents:'],
    [{ ...base, underlying: { kind: 'instrument_index', constituents: [], constituents_confirmed: true, immediate: venues } }, 'underlying.immediate:'],
    [{ ...base, underlying: { kind: 'basket' } }, 'underlying.constituents:'],
    [{ ...base, underlying: { kind: 'basket', constituents: [], constituents_confirmed: false } }, 'underlying.constituents_confirmed:'],
  ];

  for (const [facts, pathPrefix] of invalidCases) {
    const problems = validate(rule.input, facts);
    assert.ok(problems.some(p => p.startsWith(pathPrefix)), `${pathPrefix} not in ${JSON.stringify(problems)}`);
    await assert.rejects(
      run('uk_transaction_reporting_scope', facts),
      error => error instanceof RuleInputError && error.problems.some(p => p.startsWith(pathPrefix)),
    );
  }
});
