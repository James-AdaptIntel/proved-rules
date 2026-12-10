// How fast do the rules run? Times each built rule over many records.
//
//   node benchmark.mjs
//
// The copyright rule answers a million made-up works. The Carer's Allowance rule assesses
// 100,000 claims by repeating its worked examples. The motor finance rule works out 20,000
// made-up agreements by the formula, then 2,000 payment by payment in each of three ways (a
// payment schedule, a schedule with a full early settlement, and the actual payments with
// one), and says how long a large lender's book of 300,000 would take at each rate. These
// are made-up records, not real ones, and the time depends on your machine: the point is
// the order of size.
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
// One made-up agreement.
const madeUp = () => {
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
  return agreement;
};
const minutes = (n, took) => Math.round(300_000 * took / n / 60);
started = performance.now();
let owed = 0;
let paid = 0;
for (let i = 0; i < AGREEMENTS; i++) {
  const answer = motor.run(madeUp());
  if (answer.redress_pence > 0) {
    owed++;
    paid += answer.redress_pence;
  }
}
took = seconds(started);
console.log(`Motor finance redress: ${count(AGREEMENTS)} made-up agreements in ${took.toFixed(1)} seconds`
  + ` (${count(Math.round(AGREEMENTS / took))} a second; 300,000 would take about ${minutes(AGREEMENTS, took)}`
  + ` minutes). ${count(owed)} were owed redress, £${count(Math.round(paid / 100))} in all.`);

// The same agreements worked payment by payment: level instalments a month apart, and a
// full early settlement half way through the term.
const SCHEDULED = 2_000;
// The made-up dates fall on a day every month has. With a schedule the first payment is a
// month after the agreement: the runner refuses any other first period (reading 17).
const monthsOn = (date, months, days = 0) => {
  const [y, m, d] = date.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1 + months, d + days)).toISOString().slice(0, 10);
};
// The level instalment that repays the credit at the APR, the first paid a month on: the
// runner refuses a contract that does not fit its APR.
const fitting = (credit, apr, n) => {
  const v = (1 + apr / 10_000) ** (-1 / 12);
  return Math.round(credit * (1 - v) / (v * (1 - v ** n)));
};
const scheduled = {
  'with its payment schedule': ({ rows }) => ({ payment_schedule: rows }),
  'with a full early settlement as well': ({ rows, settled }) => ({
    payment_schedule: rows,
    early_settlement: [{ date: settled, kind: 'full' }],
  }),
  'with the payments actually made and the settlement sum': ({ rows, settled }) => ({
    payment_schedule: rows.map(row => (row.due_date <= settled ? { ...row, paid_date: row.due_date, paid_pence: row.due_pence } : row)),
    early_settlement: [{ date: settled, kind: 'full', paid_pence: rows[0].due_pence * Math.floor(rows.length / 2) }],
  }),
};
for (const [label, extra] of Object.entries(scheduled)) {
  const cases = Array.from({ length: SCHEDULED }, () => {
    const made = madeUp();
    const agreement = { ...made, first_payment_date: monthsOn(made.agreement_date, 1) };
    const n = agreement.term_months;
    const instalment = fitting(agreement.total_amount_of_credit_pence, agreement.apr_basis_points, n);
    const rows = Array.from({ length: n }, (_, i) => ({ due_date: monthsOn(agreement.first_payment_date, i), due_pence: instalment }));
    const settled = monthsOn(agreement.first_payment_date, n / 2 - 1, 10);
    return { ...agreement, ...extra({ rows, settled }) };
  });
  started = performance.now();
  const options = new Set();
  for (const each of cases) options.add(motor.run(each).payment_option);
  took = seconds(started);
  console.log(`  ${count(SCHEDULED)} ${label} (option ${[...options].sort().join(' and ')}): ${took.toFixed(1)} seconds`
    + ` (${count(Math.round(SCHEDULED / took))} a second; 300,000 would take about ${minutes(SCHEDULED, took)} minutes).`);
}
