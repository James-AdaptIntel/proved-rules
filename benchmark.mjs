// How fast do the rules run? Times each built rule over many records.
//
//   node benchmark.mjs
//
// The copyright rule answers a million made-up works. The Carer's Allowance rule assesses
// 100,000 claims by repeating its worked examples. These are made-up records, not real
// ones, and the time depends on your machine: the point is the order of size.
import { readFileSync } from 'node:fs';

import * as copyright from './rules/cdpa_duration/run_model.mjs';
import * as carers from './rules/carers_allowance_earnings/run_model.mjs';

const seconds = since => (performance.now() - since) / 1000;
const count = n => n.toLocaleString('en-GB');

// A fixed sequence, so every run times the same records.
let seed = 12345;
const pick = n => (seed = (seed * 1103515245 + 12345) & 0x7fffffff) % n;

const WORKS = 1_000_000;
let started = performance.now();
let fixed = 0;
for (let i = 0; i < WORKS; i++) {
  const made = 1900 + pick(120);
  const authors = Array.from({ length: 1 + pick(3) }, () => ({
    known_from: pick(10) ? made : null,
    died: pick(3) ? made + pick(70) : null,
    uk_national: pick(2) === 0,
  }));
  const year = copyright.expiresEndOf({
    work: {
      computer_generated: pick(20) === 0,
      made,
      available: pick(2) ? made + pick(5) : null,
      uk_origin: pick(4) !== 0,
      origin_term: pick(8) ? null : made + 50,
    },
    authors,
  });
  if (year !== null) fixed++;
}
let took = seconds(started);
console.log(`Copyright duration: ${count(WORKS)} made-up works in ${took.toFixed(1)} seconds`
  + ` (${count(Math.round(WORKS / took))} a second). ${count(fixed)} had a year fixed.`);

const file = JSON.parse(readFileSync(new URL('./rules/carers_allowance_earnings/examples.json', import.meta.url), 'utf8'));
const claims = file.cases.map(c => carers.expand({ ...file.defaults, ...c }));
const CLAIMS = 100_000;
started = performance.now();
let weeks = 0;
for (let i = 0; i < CLAIMS; i++) {
  const claim = claims[i % claims.length];
  carers.assess(claim);
  weeks += claim.weeks;
}
took = seconds(started);
console.log(`Carer's Allowance: ${count(CLAIMS)} claims (${count(weeks)} benefit weeks) in ${took.toFixed(1)} seconds`
  + ` (${count(Math.round(CLAIMS / took))} claims a second), the ${claims.length} worked examples repeated.`);
