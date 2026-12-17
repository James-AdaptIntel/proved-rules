// The made-up cases for timing the rules (studies/speed/cases): the same seed and size give
// the same cases, and the rule answers every one of them (the motor book's planted
// terminations apart; tests/motor_book.test.mjs covers those).
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { answerer } from '../lib/batch.mjs';

const RULES = [
  'app_scam_reimbursement',
  'chaps_scam_reimbursement',
  'app_scam_deadlines',
  'app_scam_scope',
  'section_75_cca',
  'motor_finance_redress',
  'uk_transaction_reporting_scope',
  'eu_record_disposition',
];
const SEED = 41;
const SIZE = 300;

for (const rule of RULES) {
  test(`${rule}: the same seed and size give the same cases`, async () => {
    const { makeCases, ASSUMPTIONS } = await import(`../studies/speed/cases/${rule}.mjs`);
    assert.ok(Object.keys(ASSUMPTIONS).length > 0);
    for (const part of Object.values(ASSUMPTIONS)) assert.equal(typeof part.label, 'string', `${rule}: an assumption has no label`);
    const first = JSON.stringify(makeCases(SEED, SIZE));
    assert.equal(JSON.stringify(makeCases(SEED, SIZE)), first);
    assert.notEqual(JSON.stringify(makeCases(SEED + 1, SIZE)), first);
    assert.equal(makeCases(SEED, SIZE).length, SIZE);
  });

  if (rule === 'motor_finance_redress') continue;
  test(`${rule}: every case is answered`, async () => {
    const { makeCases } = await import(`../studies/speed/cases/${rule}.mjs`);
    const answer = await answerer(rule);
    for (const [i, claim] of makeCases(SEED, SIZE).entries()) {
      const record = await answer(JSON.stringify(claim), i + 1);
      assert.equal(record.error, undefined, `${claim.id}: ${record.error}`);
      assert.ok(record.answer, `${claim.id} refused: ${record.refused}`);
    }
  });
}
