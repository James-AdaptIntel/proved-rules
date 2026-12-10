// The made-up motor finance book (studies/motor_finance_book): the same seed gives the same
// book, and the rule answers every agreement in it but the terminations the book plants.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { answerer } from '../lib/batch.mjs';
import { makeBook } from '../studies/motor_finance_book/book.mjs';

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
