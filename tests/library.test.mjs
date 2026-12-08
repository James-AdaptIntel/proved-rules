import assert from 'node:assert/strict';
import { test } from 'node:test';
import { pathToFileURL } from 'node:url';

import { RuleInputError, describe, list, run, statusSentence } from '../index.mjs';
import { workedExamples } from '../lib/examples.mjs';
import { checkSchema, validate } from '../lib/schema.mjs';

const root = new URL('../', import.meta.url);
const folder = name => new URL(`rules/${name}/`, root).pathname;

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
      const direct = name === 'cdpa_duration' ? { expires_end_of: wrapper.expiresEndOf(facts) } : wrapper.assess(facts);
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
    assert.ok(envelope.caution.startsWith('Proved by machine'));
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
