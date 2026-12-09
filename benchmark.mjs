// How fast do the rules run? Times each built rule over many records.
//
//   node benchmark.mjs
//
// The copyright rule answers a million made-up works. The Carer's Allowance rule assesses
// 100,000 claims by repeating its worked examples. The motor finance rule works out 20,000
// made-up agreements, and says how long a large lender's book of 300,000 would take at
// that rate. These are made-up records, not real
// ones, and the time depends on your machine: the point is the order of size.
import { fileURLToPath } from 'node:url';

import { workedExamples } from './lib/examples.mjs';

import * as copyright from './rules/cdpa_duration/run_model.mjs';
import * as carers from './rules/carers_allowance_earnings/run_model.mjs';
import * as motor from './rules/motor_finance_redress/run_model.mjs';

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

// The worked examples as the library builds them everywhere else: only the facts the rule
// takes, so that the runner does not refuse a case for carrying its name.
const claims = (await workedExamples(fileURLToPath(new URL('./rules/carers_allowance_earnings/', import.meta.url))))
  .map(({ facts }) => facts);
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

// Motor finance: agreements from April 2007 to November 2024, terms of 12 to 60 months,
// with and without a discretionary commission arrangement or a tie, redress in June 2027.
const AGREEMENTS = 20_000;
const day = (y, m, d) => `${y}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
started = performance.now();
let owed = 0;
let paid = 0;
for (let i = 0; i < AGREEMENTS; i++) {
  const year = 2008 + pick(17);
  const month = 1 + pick(12);
  const date = year === 2024 ? day(2024, 1 + pick(10), 1 + pick(28)) : day(year, month, 1 + pick(28));
  const credit = 300_000 + pick(2_500_000);
  const charge = Math.floor(credit * (5 + pick(40)) / 100);
  const apr = 200 + pick(2500);
  const lowest = pick(apr + 1);
  const agreement = {
    agreement_date: date,
    first_payment_date: date,
    term_months: 12 * (1 + pick(5)),
    total_amount_of_credit_pence: credit,
    total_charge_for_credit_pence: charge,
    commission_pence: Math.floor(charge * (5 + pick(60)) / 100),
    apr_basis_points: apr,
    redress_date: '2027-06-01',
    tied: pick(3) === 0,
    ...(pick(2) ? { discretionary_commission: { rate_basis_points: lowest + pick(500), lowest_rate_basis_points: lowest } } : {}),
  };
  const answer = motor.run(agreement);
  if (answer.redress_pence > 0) {
    owed++;
    paid += answer.redress_pence;
  }
}
took = seconds(started);
console.log(`Motor finance redress: ${count(AGREEMENTS)} made-up agreements in ${took.toFixed(1)} seconds`
  + ` (${count(Math.round(AGREEMENTS / took))} a second; 300,000 would take about ${Math.round(300_000 * took / AGREEMENTS / 60)}`
  + ` minutes). ${count(owed)} were owed redress, £${count(Math.round(paid / 100))} in all.`);
