// The made-up push payment scam claims (studies/app_scam_timing): the same seed gives the
// same claims, and the rule answers every one of them.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { answerer } from '../lib/batch.mjs';
import { makeClaims } from '../studies/app_scam_timing/claims.mjs';

const RULE = 'app_scam_reimbursement';
const SEED = 41;
const SIZE = 300;

test('the same seed and size give the same claims, byte for byte', () => {
  const first = JSON.stringify(makeClaims(SEED, SIZE));
  assert.equal(JSON.stringify(makeClaims(SEED, SIZE)), first);
  assert.notEqual(JSON.stringify(makeClaims(SEED + 1, SIZE)), first);
});

test('the rule answers every claim', async () => {
  const answer = await answerer(RULE);
  for (const [i, claim] of makeClaims(SEED, SIZE).entries()) {
    const record = await answer(JSON.stringify(claim), i + 1);
    assert.equal(record.error, undefined, `${claim.id}: ${record.error}`);
    assert.ok(record.answer, `${claim.id} refused: ${record.refused}`);
  }
});
