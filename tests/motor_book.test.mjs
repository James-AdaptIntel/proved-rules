// The made-up motor finance book (studies/motor_finance_book): the same seed gives the same
// book, and the rule answers every agreement in it but the terminations the book plants.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { answerer } from '../lib/batch.mjs';
import { ASSUMPTIONS, assumptionsFor, makeBook } from '../studies/motor_finance_book/book.mjs';

const RUN = fileURLToPath(new URL('../studies/motor_finance_book/run.mjs', import.meta.url));
const STUDY = fileURLToPath(new URL('../studies/motor_finance_book/', import.meta.url));
const sha = book => createHash('sha256').update(JSON.stringify(book)).digest('hex');

const RULE = 'motor_finance_redress';
const SEED = 41;
const SIZE = 300;
const TERMINATIONS = ['voluntary_termination', 'repossession', 'lender_termination'];
const described = Object.keys(JSON.parse(readFileSync(new URL(`../rules/${RULE}/rule.json`, import.meta.url), 'utf8')).input.properties);

test('the same seed and size give the same book, byte for byte', () => {
  const first = JSON.stringify(makeBook(SEED, SIZE));
  assert.equal(JSON.stringify(makeBook(SEED, SIZE)), first);
  assert.notEqual(JSON.stringify(makeBook(SEED + 1, SIZE)), first);
});

test('the rule is given only the facts it describes', () => {
  for (const entry of makeBook(SEED, SIZE)) {
    for (const key of Object.keys(entry.facts)) assert.ok(described.includes(key), `${entry.id}: ${key}`);
  }
});

test('every agreement is answered, or refused only for a termination the book planted', async () => {
  const book = makeBook(SEED, SIZE);
  const answer = await answerer(RULE);
  let planted = 0;
  for (const [i, entry] of book.entries()) {
    const record = await answer(JSON.stringify({ id: entry.id, ...entry.facts }), i + 1);
    assert.equal(record.error, undefined, `${entry.id}: ${record.error}`);
    if (entry.planted === null) {
      assert.ok(record.answer, `${entry.id} refused: ${record.refused}`);
      continue;
    }
    planted += 1;
    assert.ok(TERMINATIONS.includes(entry.planted));
    assert.equal(record.refused?.length, 1, `${entry.id} was not refused`);
    assert.match(record.refused[0], new RegExp(`^early_settlement\\[\\d+\\]\\.kind ${entry.planted}:`));
    // A termination is refused before the schedule is looked at, so check the schedule alone.
    const { early_settlement, ...rest } = entry.facts;
    const alone = await answer(JSON.stringify(rest), i + 1);
    assert.ok(alone.answer, `${entry.id} without its termination refused: ${alone.refused}`);
  }
  assert.ok(planted > 0, 'the book plants at least one termination');
});

test('the sum paid to settle is the figure the rule works at the contract rate', async () => {
  // Without arrears or a part settlement, option 2 works the same settlement figure itself.
  const book = makeBook(SEED, SIZE).filter(e => e.shape.option_1 && !e.shape.arrears && !e.shape.part_settlement);
  const answer = await answerer(RULE);
  let compared = 0;
  for (const entry of book) {
    const facts = structuredClone(entry.facts);
    const full = facts.early_settlement.at(-1);
    const paid = full.paid_pence;
    delete full.paid_pence;
    for (const row of facts.payment_schedule) {
      delete row.paid_pence;
      delete row.paid_date;
    }
    const record = await answer(JSON.stringify({ ...facts, show_working: true }), 1);
    const settlement = record.answer.working.settlement;
    if (settlement === null) continue;
    assert.equal(settlement.paid_pence, paid, entry.id);
    compared += 1;
  }
  assert.ok(compared > 10, `only ${compared} settlements compared`);
});

test('the default book is the published one, agreement for agreement', () => {
  assert.equal(sha(makeBook(2026, 10000)), 'f86c8f319c079d80be4acc63830ee4af2242b9f006c5f1321d136251ef4f724f');
  assert.equal(sha(makeBook(7, 500)), '6ee37316795a2add7cfb3a6323b84a1839b4b065268008a09b885c02b43fa7e7');
  assert.equal(sha(makeBook(7, 500, {})), sha(makeBook(7, 500)));
  assert.equal(assumptionsFor({}), ASSUMPTIONS);
});

test('a shape changes what it says it changes', () => {
  assert.ok(makeBook(5, 300, { pcp_share: 1 }).every(e => e.product === 'PCP'));
  assert.ok(makeBook(5, 300, { pcp_share: 0 }).every(e => e.product === 'HP'));
  const dated = makeBook(5, 300, { agreement_dates: { from: '2016-03-01', to: '2016-03-31' } });
  assert.ok(dated.every(e => e.facts.agreement_date >= '2016-03-01' && e.facts.agreement_date <= '2016-03-31'));
  const years = makeBook(5, 600, { agreement_years: { 2007: 1, 2018: 3 } });
  const in2018 = years.filter(e => e.facts.agreement_date.startsWith('2018')).length;
  assert.ok(years.every(e => /^(2007-(0[4-9]|1)|2018-)/.test(e.facts.agreement_date)), 'only 2007 (from 6 April) and 2018');
  assert.ok(years.every(e => e.facts.agreement_date >= '2007-04-06'));
  assert.ok(in2018 > 350 && in2018 < 550, `${in2018} of 600 in 2018`);
  const terms = makeBook(5, 300, { term_months: { 12: 1, 84: 3 } });
  assert.deepEqual([...new Set(terms.map(e => e.facts.term_months))].sort((a, b) => a - b), [12, 84]);
  const credit = makeBook(5, 300, { credit_pounds: { min: 8000, max: 9000 } });
  assert.ok(credit.every(e => e.facts.total_amount_of_credit_pence >= 800000 && e.facts.total_amount_of_credit_pence <= 900000));
  const apr = makeBook(5, 300, { apr_percent: { min: 5, max: 5.5, zero_share: 0 } });
  assert.ok(apr.every(e => e.facts.apr_basis_points >= 500 && e.facts.apr_basis_points <= 550 && e.facts.apr_basis_points % 10 === 0));
  assert.ok(makeBook(5, 300, { apr_percent: { zero_share: 1 } }).every(e => e.facts.apr_basis_points === 0));
  const none = makeBook(5, 300, { tied_share: 0, discretionary_commission_share: 0, settled_early_share: 0, voluntary_termination_share: 0, repossession_share: 0 });
  assert.ok(none.every(e => !e.facts.tied && !e.facts.discretionary_commission && !e.facts.early_settlement && e.planted === null));
  const all = makeBook(5, 100, { tied_share: 1, discretionary_commission_share: 1 });
  assert.ok(all.every(e => e.facts.tied === true));
  assert.ok(all.filter(e => e.facts.agreement_date < '2021-01-28').every(e => e.facts.discretionary_commission));
  assert.ok(all.filter(e => e.facts.agreement_date >= '2021-01-28').every(e => !e.facts.discretionary_commission));
  const settled = makeBook(5, 300, { settled_early_share: 1, voluntary_termination_share: 0, repossession_share: 0 });
  assert.ok(settled.every(e => e.shape.settled || e.facts.early_settlement === undefined));
  const repossessed = makeBook(5, 300, { settled_early_share: 0, voluntary_termination_share: 0, repossession_share: 1 });
  assert.ok(repossessed.every(e => e.planted === 'repossession' || e.facts.early_settlement === undefined));
});

test('a shaped book is answered by the rule, and says what it assumes', async () => {
  const shape = { pcp_share: 0.9, term_months: { 12: 1, 84: 1 }, balloon_share_of_credit: { min: 0.1, max: 0.2 },
    commission_share_of_charge: { min: 0.2, max: 0.3 }, credit_pounds: { min: 2000, max: 3000 } };
  const book = makeBook(3, 120, shape);
  const answer = await answerer('motor_finance_redress');
  for (const [i, entry] of book.entries()) {
    const record = await answer(JSON.stringify({ id: entry.id, ...entry.facts }), i + 1);
    assert.equal(record.error, undefined, `${entry.id}: ${record.error}`);
    if (entry.planted === null) assert.ok(record.answer, `${entry.id} refused: ${record.refused}`);
  }
  const labels = Object.values(assumptionsFor(shape)).map(item => item.label);
  assert.ok(labels.includes('Product: PCP 90%, with a balloon of 10% to 20% of the credit (uniform, whole pounds) due a month after the last instalment, entered as a fixed sum; HP 10%, no balloon.'));
  assert.ok(labels.includes('Term: 12 months 50%, 84 months 50%.'));
  assert.ok(labels.includes('Credit: £2,000 to £3,000, uniform, whole pounds.'));
  assert.ok(labels.includes('Commission: 20% to 30% of the charge for credit, uniform; for a 0% APR agreement, 1% to 3% of the credit.'));
});

test('weights are made to add to 1, and each overridden label is the sentence of the default', () => {
  const A = assumptionsFor({ term_months: { 24: 1, 36: 3 }, credit_pounds: { min: 8000, max: 35000 }, apr_percent: { min: 3.9, max: 19.9, zero_share: 0.1 },
    pcp_share: 0.55, tied_share: 0.15 });
  assert.equal(A.term_months.label, 'Term: 24 months 25%, 36 months 75%.');
  assert.equal(A.credit.label, 'Credit: £8,000 to £35,000, uniform, whole pounds.');
  assert.equal(A.apr.label, ASSUMPTIONS.apr.label);
  assert.equal(A.product.label, ASSUMPTIONS.product.label);
  assert.equal(A.tied.label, ASSUMPTIONS.tied.label);
  assert.match(assumptionsFor({ agreement_dates: { from: '2016-01-01', to: '2016-12-31' } }).agreement_date.label, /from 1 January 2016 to 31 December 2016/);
  assert.match(assumptionsFor({ agreement_years: { 2016: 1, 2017: 2 } }).agreement_date.label, /2016 33\.3% and 2017 66\.7%/);
});

test('every invalid shape is refused with a message naming the field', () => {
  const bad = [
    ['pcp_share', { pcp_share: 1.5 }], ['pcp_share', { pcp_share: -0.1 }], ['pcp_share', { pcp_share: '0.5' }], ['pcp_share', { pcp_share: NaN }],
    ['agreement_dates', { agreement_dates: { from: '2016-03-01', to: '2016-01-01' } }],
    ['agreement_dates.from', { agreement_dates: { from: '2007-04-05', to: '2016-01-01' } }],
    ['agreement_dates.to', { agreement_dates: { from: '2016-01-01', to: '2024-11-02' } }],
    ['agreement_dates.from', { agreement_dates: { from: '2016-02-30' } }],
    ['agreement_dates.to', { agreement_dates: { to: '1 June 2016' } }],
    ['agreement_dates', { agreement_dates: { from: '2016-01-01', until: '2017-01-01' } }],
    ['agreement_dates', { agreement_dates: '2016' }],
    ['agreement_dates and shape.agreement_years', { agreement_dates: { from: '2016-01-01' }, agreement_years: { 2016: 1 } }],
    ['agreement_years', { agreement_years: {} }], ['agreement_years', { agreement_years: { 2006: 1 } }], ['agreement_years', { agreement_years: { 2025: 1 } }],
    ['agreement_years', { agreement_years: { sixteen: 1 } }], ['agreement_years', { agreement_years: { 2016: -1 } }], ['agreement_years', { agreement_years: { 2016: 0 } }],
    ['agreement_years', { agreement_years: { 2016: 'a lot' } }], ['agreement_years', { agreement_years: [2016] }],
    ['term_months', { term_months: { 11: 1 } }], ['term_months', { term_months: { 85: 1 } }], ['term_months', { term_months: { '36.5': 1 } }],
    ['term_months', { term_months: { 36: -2 } }], ['term_months', { term_months: { 36: 0, 48: 0 } }], ['term_months', { term_months: 36 }],
    ['credit_pounds.min', { credit_pounds: { min: 500, max: 9000 } }], ['credit_pounds.max', { credit_pounds: { min: 5000, max: 300000 } }],
    ['credit_pounds.min', { credit_pounds: { min: 5000.5, max: 9000 } }], ['credit_pounds', { credit_pounds: { min: 9000, max: 5000 } }],
    ['credit_pounds', { credit_pounds: { low: 5000 } }],
    ['apr_percent.min', { apr_percent: { min: 3.95, max: 10 } }], ['apr_percent.max', { apr_percent: { min: 3, max: 60 } }],
    ['apr_percent.min', { apr_percent: { min: -1, max: 10 } }], ['apr_percent', { apr_percent: { min: 12, max: 10 } }],
    ['apr_percent.zero_share', { apr_percent: { zero_share: 2 } }], ['apr_percent', { apr_percent: { mean: 5 } }],
    ['balloon_share_of_credit.max', { balloon_share_of_credit: { min: 0.3, max: 0.95 } }], ['balloon_share_of_credit.min', { balloon_share_of_credit: { min: -0.1, max: 0.5 } }],
    ['balloon_share_of_credit', { balloon_share_of_credit: { min: 0.6, max: 0.4 } }],
    ['commission_share_of_charge.max', { commission_share_of_charge: { min: 0.1, max: 1.2 } }], ['commission_share_of_charge', { commission_share_of_charge: { min: 0.7, max: 0.3 } }],
    ['discretionary_commission_share', { discretionary_commission_share: 3 }], ['tied_share', { tied_share: -1 }],
    ['settled_early_share', { settled_early_share: 1.1 }], ['voluntary_termination_share', { voluntary_termination_share: 'none' }],
    ['repossession_share', { repossession_share: 2 }],
    ['settled_early_share, shape.voluntary_termination_share and shape.repossession_share', { settled_early_share: 0.9, voluntary_termination_share: 0.2 }],
    ['unknown_field', { unknown_field: 1 }],
  ];
  for (const [field, shape] of bad) {
    assert.throws(() => makeBook(1, 5, shape), error => error instanceof RangeError && error.message.includes(`shape.${field}`) && error.message.length > 20, `${JSON.stringify(shape)} should be refused naming ${field}`);
  }
  assert.throws(() => makeBook(1, 5, { colour: 'red' }), /pcp_share, agreement_dates, agreement_years, term_months/, 'the allowed fields are listed');
  assert.throws(() => makeBook(1, 5, [1]), /shape must be an object/);
  assert.throws(() => makeBook(1, 5, 'pcp'), /shape must be an object/);
});

const run = args => spawnSync(process.execPath, [RUN, ...args], { encoding: 'utf8', timeout: 120000 });

test('--shape needs --out, and --out cannot be the study folder', () => {
  const folder = mkdtempSync(join(tmpdir(), 'shape-test-'));
  const file = join(folder, 'shape.json');
  writeFileSync(file, JSON.stringify({ pcp_share: 1, size: 5 }));
  const before = readFileSync(join(STUDY, 'sensitivity.json'), 'utf8');
  const noOut = run(['--shape', file]);
  assert.notEqual(noOut.status, 0);
  assert.match(noOut.stderr, /--shape needs --out/);
  for (const out of [STUDY, STUDY.replace(/\/$/, ''), `${STUDY}../motor_finance_book`]) {
    const same = run(['--shape', file, '--out', out]);
    assert.notEqual(same.status, 0);
    assert.match(same.stderr, /published study must not be overwritten/);
  }
  assert.equal(readFileSync(join(STUDY, 'sensitivity.json'), 'utf8'), before);
  const unknown = join(folder, 'unknown.json');
  writeFileSync(unknown, JSON.stringify({ colour: 'red' }));
  const refused = run(['--shape', unknown, '--out', join(folder, 'out')]);
  assert.notEqual(refused.status, 0);
  assert.match(refused.stderr, /shape\.colour/);
});

test('a shaped run records the shape and says so in its first paragraph', () => {
  const folder = mkdtempSync(join(tmpdir(), 'shape-test-'));
  const file = join(folder, 'shape.json');
  writeFileSync(file, JSON.stringify({ pcp_share: 1, term_months: { 36: 1 }, size: 40, seed: 1 }));
  const out = join(folder, 'out');
  const done = run(['--shape', file, '--out', out, '--size', '30']);
  assert.equal(done.status, 0, done.stderr);
  const report = JSON.parse(readFileSync(join(out, 'sensitivity.json'), 'utf8'));
  assert.deepEqual(report.book.shape, { pcp_share: 1, term_months: { 36: 1 } });
  assert.equal(report.book.size, 30, 'the command line wins over the file');
  assert.equal(report.book.seed, 1, 'the file gives the seed');
  assert.equal(report.book.counts.by_product.HP, 0);
  const md = readFileSync(join(out, 'SENSITIVITY.md'), 'utf8');
  const first = md.split('\n\n')[2];
  assert.match(first, /a made-up book in a described shape, not any lender's book/);
  assert.match(md, /- Term: 36 months 100%\./);
  assert.match(md, /- Product: PCP 100%/);
});
