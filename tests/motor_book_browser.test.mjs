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
import { DISPUTED_TERMS, SCENARIOS, compareRuns, planTasks, runTask, runsFrom } from '../studies/motor_finance_book/scenarios.mjs';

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
      const disputed = inBrowser(seed, size, shape, 5, DISPUTED_TERMS);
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
  assert.throws(() => runsFrom(some, 10, DISPUTED_TERMS.slice(1)), /which was not asked for/);
});
