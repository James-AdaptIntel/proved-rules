// The motor finance study in a browser: the page's tool (provedrules.com/motor-finance) makes the
// book with book.mjs, splits the work with scenarios.mjs and answers each agreement with the
// rule's own `assess`. For the same shape, seed and size it must give exactly the figures that
//   node studies/motor_finance_book/run.mjs --shape FILE --out DIR
// writes to sensitivity.json, which answers through the batch runner and the rule's description.
// Here the browser's path runs in this process, with its tasks done in a shuffled order as workers
// finish them, and every figure of every scenario is compared with the command's.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { assess } from '../rules/motor_finance_redress/run_model.mjs';
import { makeBook } from '../studies/motor_finance_book/book.mjs';
import { DISPUTED_POINTS, SCENARIOS, compareRuns, planTasks, runTask, runsFrom, spreadOf } from '../studies/motor_finance_book/scenarios.mjs';

const RUN = fileURLToPath(new URL('../studies/motor_finance_book/run.mjs', import.meta.url));

// What a browser does: a book, tasks of `chunk` agreements, answered in any order, put together.
function inBrowser(seed, size, shape, chunk, wanted = SCENARIOS) {
  const book = makeBook(seed, size, shape);
  const tasks = planTasks(size, chunk, wanted);
  assert.equal(tasks.length, wanted.length * Math.ceil(size / chunk));
  let state = seed + 1;
  const order = tasks.map(task => [(state = (Math.imul(state, 1103515245) + 12345) >>> 0), task]).sort(([a], [b]) => a - b).map(([, task]) => task);
  const results = order.map(task => runTask(assess, task, book.slice(task.from, task.to).map(entry => entry.facts)));
  return compareRuns(runsFrom(results, size, wanted), book);
}

// What the command does, from the file the page's download button writes.
function onTheCommandLine(file) {
  const out = mkdtempSync(join(tmpdir(), 'motor-parity-'));
  try {
    const run = spawnSync(process.execPath, [RUN, '--shape', file, '--out', out, '--cores', '2'], { encoding: 'utf8' });
    assert.equal(run.status, 0, run.stderr);
    return JSON.parse(readFileSync(join(out, 'sensitivity.json'), 'utf8'));
  } finally {
    rmSync(out, { recursive: true, force: true });
  }
}

const SHAPES = [
  { name: 'a described shape', size: 30, seed: 2026,
    shape: { pcp_share: 0.7, agreement_dates: { from: '2014-01-01', to: '2021-12-31' }, credit_pounds: { min: 8000, max: 35000 },
      apr_percent: { min: 3, max: 12 }, commission_share_of_charge: { min: 0.2, max: 0.5 }, discretionary_commission_share: 0.6 } },
  { name: 'a shape across every year of the schemes', size: 24, seed: 7,
    shape: { pcp_share: 0.55, agreement_dates: { from: '2007-04-06', to: '2024-11-01' }, discretionary_commission_share: 0.45 } },
  { name: 'a shape with no change', size: 16, seed: 11, shape: {} },
];

for (const { name, size, seed, shape } of SHAPES) {
  test(`${name}: the browser's figures are the command's, to the penny`, () => {
    const dir = mkdtempSync(join(tmpdir(), 'motor-shape-'));
    try {
      const file = join(dir, 'shape.json');
      writeFileSync(file, JSON.stringify({ size, seed, ...shape }, null, 2));
      const command = onTheCommandLine(file);
      assert.equal(command.book.size, size);
      assert.equal(command.book.seed, seed);
      const browser = inBrowser(seed, size, shape, 7);
      assert.equal(browser.length, SCENARIOS.length);
      // Every figure, whole: totals, changes, moves, no-figure counts, splits by scheme and product.
      assert.deepEqual(JSON.parse(JSON.stringify(browser)), command.scenarios);
      // The page runs the rules as made and the seven switches only: the same figures, and the same
      // as the command's for those eight.
      const disputed = inBrowser(seed, size, shape, 5, DISPUTED_POINTS);
      assert.equal(disputed.length, 8);
      assert.deepEqual(JSON.parse(JSON.stringify(disputed)), command.scenarios.slice(0, 8));
      assert.deepEqual(disputed, browser.slice(0, 8));
      // And the chunk does not matter.
      assert.deepEqual(inBrowser(seed, size, shape, size), browser);
      assert.deepEqual(inBrowser(seed, size, shape, 1), browser);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
}

test('a scenario that leaves agreements with no figure is not compared', () => {
  const book = makeBook(5, 40, { pcp_share: 0.5 });
  const table = compareRuns(runsFrom(planTasks(40, 40).map(task => runTask(assess, task, book.map(e => e.facts))), 40), book);
  const quashed = table.find(s => s.key === 'liability_rules_quashed');
  assert.ok(quashed.no_figure > 0);
  assert.equal(table[0].key, 'as_made');
  assert.equal(table[0].comparable, true);
});

test('runsFrom stops on a missing answer', () => {
  const book = makeBook(5, 10);
  const some = planTasks(10, 10).slice(1).map(task => runTask(assess, task, book.map(e => e.facts)));
  assert.throws(() => runsFrom(some, 10), /no answer for agreement 1/);
  assert.throws(() => runsFrom(some, 10, DISPUTED_POINTS.slice(1)), /which was not asked for/);
});

// The range a sample gives is worked from the run's own figures for each agreement.
function runOf(seed, size) {
  const book = makeBook(seed, size);
  const results = planTasks(size, size, DISPUTED_POINTS).map(task => runTask(assess, task, book.map(e => e.facts)));
  const runs = runsFrom(results, size, DISPUTED_POINTS);
  return { table: compareRuns(runs, book), spread: spreadOf(runs, book) };
}

test('the sampling range is worked from the same figures as the totals, and leaves out a change with no figure', () => {
  const size = 40;
  const { table, spread } = runOf(3, size);
  assert.equal(Math.round(spread.as_made.mean_pence * size), table[0].total_redress_pence);
  for (const row of table.slice(1)) {
    if (row.no_figure > 0) assert.equal(spread[row.key], undefined, row.key);
    else {
      assert.equal(Math.round(spread[row.key].mean_pence * size), row.change_pence, row.key);
      assert.equal(spread[row.key].moved, row.moved, row.key);
    }
  }
  assert.ok(spread.as_made.se_pence > 0);
  assert.equal(spread.as_made.moved, table[0].owed_redress);
});

test('the sampling range narrows as the sample grows, and most ranges from small samples hold the published figure, standing in for the long-run average', () => {
  const published = JSON.parse(readFileSync(new URL('../studies/motor_finance_book/sensitivity.json', import.meta.url), 'utf8'));
  const truth = published.scenarios[0].total_redress_pence / published.book.size;
  const small = runOf(2, 30).spread.as_made;
  const large = runOf(2, 100).spread.as_made;
  assert.ok(large.se_pence < small.se_pence);
  // Seeds 1 to 5 at 80 agreements: the published figure is inside twice the standard error of most.
  let inside = 0;
  for (let seed = 1; seed <= 5; seed += 1) {
    const { mean_pence, se_pence } = runOf(seed, 80).spread.as_made;
    if (Math.abs(mean_pence - truth) <= 2 * se_pence) inside += 1;
  }
  assert.ok(inside >= 3, `only ${inside} of 5 ranges hold the published figure`);
});

test('a change has a range only where both sides give a figure for every agreement', () => {
  const record = pence => ({ answer: { redress_pence: pence } });
  const book = [{}, {}, {}];
  const runs = (base, other) => [
    { scenario: { key: 'as_made' }, records: base.map(record) },
    { scenario: { key: 'other' }, records: other.map(record) },
  ];
  const both = spreadOf(runs([100, 200, 0], [100, 300, 0]), book);
  assert.equal(both.other.moved, 1);
  assert.equal(both.as_made.moved, 2);
  assert.equal(spreadOf(runs([100, null, 0], [100, 300, 0]), book).other, undefined);
  assert.equal(spreadOf(runs([100, 200, 0], [100, null, 0]), book).other, undefined);
  assert.equal(spreadOf(runs([100, 200, 0], [100, 200, 0]), book).other.moved, 0);
});

// The page also runs a visitor's own file (the-rules-site, own-file.mjs), where an agreement has
// no product and may be dated outside both schemes. It counts in the totals and in no part.
test('an agreement with no product, or outside both schemes, counts in the totals and in no part', () => {
  const [made] = makeBook(2026, 1);
  const outside = { ...made.facts, agreement_date: '2025-03-10', first_payment_date: '2025-04-10' };
  delete outside.payment_schedule;
  delete outside.early_settlement;
  delete outside.discretionary_commission;
  const book = [{ scheme: made.scheme }, {}];
  const facts = [made.facts, outside];
  const results = planTasks(2, 5, DISPUTED_POINTS).map(task => runTask(assess, task, facts.slice(task.from, task.to)));
  const [base] = compareRuns(runsFrom(results, 2, DISPUTED_POINTS), book);
  assert.equal(base.answered, 2);
  assert.equal(base.total_redress_pence, assess(made.facts).redress_pence + (assess(outside).redress_pence ?? 0));
  assert.equal(base.by_scheme[made.scheme].agreements, 1);
  assert.equal(base.by_product.PCP.agreements + base.by_product.HP.agreements, 0);
});
