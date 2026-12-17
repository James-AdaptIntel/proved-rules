import assert from 'node:assert/strict';
import { spawn, spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { test } from 'node:test';
import { fileURLToPath } from 'node:url';

import { RuleInputError, run } from '../index.mjs';
import { batch } from '../lib/batch.mjs';
import { expand } from '../rules/carers_allowance_earnings/run_model.mjs';
import { run as runScam } from '../rules/app_scam_reimbursement/run_model.mjs';
import { run as runMotor } from '../rules/motor_finance_redress/run_model.mjs';
import { Readable, Writable } from 'node:stream';

const root = fileURLToPath(new URL('../', import.meta.url));

test('oversized payments array refuses boundedly in JS API, batch, and MCP without RangeError', async () => {
  const hugeFacts = {
    reported_on: '2025-01-01',
    excess_chosen_pence: 0,
    payments: Array.from({ length: 50000 }, () => ({})),
  };

  await assert.rejects(
    run('app_scam_reimbursement', hugeFacts),
    err => err instanceof RuleInputError && err.problems.length === 1 && /at most 1000/.test(err.problems[0]),
  );

  let batchOut = '';
  const counts = await batch(
    'app_scam_reimbursement',
    Readable.from([`${JSON.stringify(hugeFacts)}\n`]),
    new Writable({
      write(chunk, _enc, cb) {
        batchOut += chunk;
        cb();
      },
    }),
  );
  assert.deepEqual(counts, { answered: 0, refused: 1, failed: 0 });
  const rec = JSON.parse(batchOut.trim());
  assert.equal(rec.refused.length, 1);

  const mcpReply = await new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [join(root, 'mcp/server.mjs')], { stdio: ['pipe', 'pipe', 'pipe'] });
    let stdout = '';
    child.stdout.on('data', d => { stdout += d; });
    child.on('error', reject);
    child.on('close', () => resolve(stdout));
    child.stdin.end(
      `${JSON.stringify({
        jsonrpc: '2.0',
        id: 1,
        method: 'tools/call',
        params: { name: 'app_scam_reimbursement', arguments: hugeFacts },
      })}\n`,
    );
  });
  const msg = JSON.parse(mcpReply.trim());
  assert.equal(msg.result?.isError, true);
  assert.match(msg.result?.content?.[0]?.text ?? '', /at most 1000/);
});

test('app_scam_reimbursement getter TOCTOU is blocked via index.mjs#run and direct wrapper', async () => {
  const basePayment = firm => ({
    made_on: '2025-01-01',
    amount_pence: 10000,
    receiving_firm: firm,
    gross_negligence_shown: false,
    victim_party_to_fraud: false,
    claiming_dishonestly: false,
    private_civil_dispute: false,
    unlawful_purpose: false,
    vulnerable_when_made: false,
    vulnerability_material_impact: false,
    vulnerability_affected_ability: false,
  });

  const makeFacts = () => {
    const p2 = basePayment('A');
    let firmReads = 0;
    Object.defineProperty(p2, 'receiving_firm', {
      enumerable: true,
      get() {
        firmReads += 1;
        return firmReads === 1 ? 'A' : 'B';
      },
    });
    return {
      reported_on: '2025-02-01',
      excess_chosen_pence: 0,
      payments: [basePayment('B'), basePayment('A'), p2],
    };
  };

  const viaIndex = await run('app_scam_reimbursement', makeFacts());
  const firmAIndex = viaIndex.answer.receiving_firms.find(f => f.receiving_firm === 'A');
  assert.equal(firmAIndex.reimbursable_sent_pence, 20000);

  const viaDirect = runScam(makeFacts());
  const firmADirect = viaDirect.receiving_firms.find(f => f.receiving_firm === 'A');
  assert.equal(firmADirect.reimbursable_sent_pence, 20000);
});

test('claimed_from_receiving_firms_pence maxItems and motor_finance_redress pre-cap Array bounds are enforced', async () => {
  await assert.rejects(
    run('app_scam_reimbursement', {
      reported_on: '2025-02-01',
      excess_chosen_pence: 0,
      payments: [{
        made_on: '2025-01-01',
        amount_pence: 10000,
        receiving_firm: 'A',
        gross_negligence_shown: false,
        victim_party_to_fraud: false,
        claiming_dishonestly: false,
        private_civil_dispute: false,
        unlawful_purpose: false,
        vulnerable_when_made: false,
        vulnerability_material_impact: false,
        vulnerability_affected_ability: false,
      }],
      claimed_from_receiving_firms_pence: Array.from({ length: 1001 }, () => ({ receiving_firm: 'A', claimed_pence: 1 })),
    }),
    err => err instanceof RuleInputError && /at most 1000/.test(err.problems[0]),
  );

  const sparse = [];
  sparse.length = 50;
  assert.throws(
    () => runMotor({
      agreement_date: '2020-01-01',
      first_payment_date: '2020-02-01',
      redress_date: '2026-07-01',
      term_months: 36,
      total_amount_of_credit_pence: 1000000,
      total_charge_for_credit_pence: 200000,
      commission_pence: 150000,
      apr_basis_points: 1000,
      adequately_disclosed: sparse,
    }),
    RangeError,
  );
});

test('carers_allowance_earnings expand() bounds repeat.times and CLI stdin validates unknown keys', () => {
  assert.throws(
    () => expand({ pays: [{ pence: 100, due: 0, period: 'none', kind: 'one_off', repeat: { times: 1500, every: 1 } }] }),
    RangeError,
  );
  assert.throws(() => expand({ pays: [{ repeat: null }] }), RangeError);

  const got = spawnSync(
    process.execPath,
    [join(root, 'rules/carers_allowance_earnings/run_model.mjs')],
    {
      input: JSON.stringify([{
        limit_pence: 20400,
        weekly_rate_pence: 8645,
        weeks: 1,
        pays: [],
        unexpected_key: true,
      }]),
      encoding: 'utf8',
    },
  );
  assert.equal(got.status, 0, got.stderr);
  const parsed = JSON.parse(got.stdout);
  assert.match(parsed[0].refused ?? '', /unexpected_key/);
});

test('validate() enforces MAX_PROBLEMS across combinators and exits oneOf early; snapshot() handles combinator getters and deep objects safely', async () => {
  const { validate } = await import('../lib/schema.mjs');
  const { answerFrom, dayOf } = await import('../lib/envelope.mjs');
  const { assertSafeEntryModule } = await import('../index.mjs');

  assert.throws(() => assertSafeEntryModule('../evil.mjs'), /Unsafe rule\.entry\.module/);
  assert.equal(assertSafeEntryModule('run_model.mjs'), 'run_model.mjs');

  // >100 array problems must short-circuit before oneOf / anyOf / not / if
  let notProbe = 0;
  const manySchema = {
    type: 'object',
    properties: {
      items: { type: 'array', items: { type: 'integer', minimum: 10 } },
    },
    oneOf: [
      { type: 'object' },
      { properties: { items: { type: 'array' } } },
      { get type() { notProbe += 1; return 'object'; } },
    ],
    if: { get type() { notProbe += 1; return 'object'; } },
    then: { type: 'object' },
  };
  const problems = validate(manySchema, { items: Array.from({ length: 120 }, () => 1) });
  assert.equal(problems.at(-1), 'too many problems; remaining checks skipped');
  assert.equal(notProbe, 0, 'oneOf/if skipped once MAX_PROBLEMS is exceeded');

  // Combinator properties must be snapshotted once (no getter TOCTOU)
  let reads = 0;
  const combinatorRule = {
    name: 'test_comb',
    title: 'Test',
    status: 'proved',
    reviewed_by: null,
    caution: 'caution',
    sources: [],
    applies_in: 'UK',
    checked_on: '2026-01-01',
    review_by: '2027-01-01',
    not_covered: '',
    module_sha256: '0'.repeat(64),
    input: {
      type: 'object',
      allOf: [{ properties: { x: { type: 'integer' } } }],
    },
    output: { type: 'integer' },
  };
  const factsWithGetter = {};
  Object.defineProperty(factsWithGetter, 'x', {
    enumerable: true,
    get() {
      reads += 1;
      return reads === 1 ? 1 : -1;
    },
  });
  const ans = await answerFrom('test_comb', combinatorRule, factsWithGetter, dayOf('2026-06-01'), async () => input => input.x);
  assert.equal(reads, 1);
  assert.equal(ans.answer, 1);
});
