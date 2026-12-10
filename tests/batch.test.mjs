import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { Readable, Writable } from 'node:stream';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { run } from '../index.mjs';
import { batch } from '../lib/batch.mjs';
import { workedExamples } from '../lib/examples.mjs';

const root = new URL('../', import.meta.url);
const folder = name => fileURLToPath(new URL(`rules/${name}/`, root));
const MOTOR = 'motor_finance_redress';

// One agreement with a discretionary commission arrangement, level instalments of £251.12.
const agreement = {
  agreement_date: '2018-03-10',
  first_payment_date: '2018-04-10',
  term_months: 48,
  total_amount_of_credit_pence: 1_000_000,
  total_charge_for_credit_pence: 200_000,
  commission_pence: 80_000,
  apr_basis_points: 990,
  discretionary_commission: { rate_basis_points: 990, lowest_rate_basis_points: 500 },
  redress_date: '2027-06-01',
};
const month = i => new Date(Date.UTC(2018, 3 + i, 10)).toISOString().slice(0, 10);
const schedule = Array.from({ length: 48 }, (_, i) => ({ due_date: month(i), due_pence: 25_112 }));

async function through(name, text) {
  let out = '';
  const sink = new Writable({
    write(chunk, encoding, done) {
      out += chunk;
      done();
    },
  });
  const counts = await batch(name, Readable.from([text]), sink);
  return { counts, records: out.split('\n').filter(Boolean).map(line => JSON.parse(line)) };
}

test('batch: one record for each line that is not blank, in order, and a bad line does not stop it', async () => {
  const lines = [
    JSON.stringify({ id: 'first', ...agreement }),
    '',
    'not json',
    '[1, 2]',
    JSON.stringify({ id: 7, ...agreement, term_months: undefined }),
    JSON.stringify({
      ...agreement,
      payment_schedule: schedule,
      early_settlement: [{ date: '2019-05-01', kind: 'part', paid_pence: 100_000 }],
    }),
    JSON.stringify({ ...agreement, payment_schedule: schedule }),
  ];
  const { counts, records } = await through(MOTOR, `\uFEFF${lines.join('\r\n')}\r\n`);

  assert.deepEqual(counts, { answered: 2, refused: 4, failed: 0 });
  assert.deepEqual(records.map(record => record.line), [1, 3, 4, 5, 6, 7]);
  assert.deepEqual(records.map(record => record.id), ['first', undefined, undefined, 7, undefined, undefined]);
  assert.deepEqual(records[0].answer, (await run(MOTOR, agreement)).answer);
  assert.deepEqual(records[1].refused, ['this line is not JSON']);
  assert.deepEqual(records[2].refused, ['this line is not a JSON object']);
  assert.match(records[3].refused.join(' '), /term_months/);
  assert.match(records[4].refused.join(' '), /part early settlement/);
  assert.equal(records[5].answer.payment_option, 2);
});

for (const name of [MOTOR, 'cdpa_duration']) {
  test(`batch: ${name}'s worked examples get the answers run() gives`, async () => {
    const examples = await workedExamples(folder(name));
    const { counts, records } = await through(name, examples.map(({ facts }) => JSON.stringify(facts)).join('\n'));
    assert.deepEqual(counts, { answered: examples.length, refused: 0, failed: 0 });
    for (const [i, { name: label, facts }] of examples.entries()) {
      assert.deepEqual(records[i], { line: i + 1, answer: (await run(name, facts)).answer }, label);
    }
  });
}

const command = (args, input) => spawnSync(
  process.execPath,
  [fileURLToPath(new URL('lib/batch.mjs', root)), ...args],
  { input, encoding: 'utf8', maxBuffer: 1 << 26 },
);

test('batch: the command writes answers to the output and the caution and counts to the error output', () => {
  const done = command([MOTOR], `${JSON.stringify(agreement)}\nnot json\n`);
  assert.equal(done.status, 0, done.stderr);
  const records = done.stdout.trim().split('\n').map(line => JSON.parse(line));
  assert.deepEqual(records.map(record => Object.keys(record)), [['line', 'answer'], ['line', 'refused']]);
  assert.match(done.stderr, /module [0-9a-f]{64}/);
  assert.match(done.stderr, /Proved by machine/);
  assert.match(done.stderr, /1 answered, 1 refused, 0 failed/);
});

test('batch: the command does not start for an unknown rule or a wrong use', () => {
  for (const args of [[], ['no_such_rule'], [MOTOR, 'extra']]) {
    const done = command(args, '');
    assert.equal(done.status, 2, args.join(' '));
    assert.equal(done.stdout, '');
  }
});
