// A made-up book of motor finance agreements, for the rule motor_finance_redress.
//
//   import { ASSUMPTIONS, makeBook } from './book.mjs';
//   const book = makeBook(2026, 10000);   // [{ id, product, scheme, planted, facts }, ...]
//
// Each entry's `facts` is exactly what the rule takes (rules/motor_finance_redress/rule.json,
// input properties); `id` goes in the input line and the batch runner takes it off. `product`
// (PCP or HP), `scheme` (by the agreement date) and `planted` (a termination put in on
// purpose, or null) are kept beside the facts and never given to the rule.
//
// Every figure of the book comes from ASSUMPTIONS below, which the published table prints.
// The draws are made by a small seeded generator (mulberry32), one stream per agreement, so
// the same seed and size give the same book, byte for byte, and a smaller book is the start
// of a larger one with the same seed. Nothing here describes any real lender's book.

export const ASSUMPTIONS = {
  agreement_date: {
    label: 'Agreement date: uniform by day from 6 April 2007 to 1 November 2024, the span of the two schemes.',
    from: '2007-04-06', to: '2024-11-01',
  },
  redress_date: {
    label: 'Redress date: 1 June 2027 for every agreement.',
    date: '2027-06-01',
  },
  first_payment: {
    label: 'First payment: one calendar month after the agreement for 85%; for 15%, 30 to 60 days after, uniform.',
    one_month_share: 0.85, days_from: 30, days_to: 60,
  },
  product: {
    label: 'Product: PCP 55%, with a balloon of 30% to 50% of the credit (uniform, whole pounds) due a month after the last instalment, entered as a fixed sum; HP 45%, no balloon.',
    pcp_share: 0.55, balloon_from: 0.30, balloon_to: 0.50,
  },
  term_months: {
    label: 'Term: 24 months 10%, 36 months 30%, 48 months 35%, 60 months 25%.',
    shares: [[24, 0.10], [36, 0.30], [48, 0.35], [60, 0.25]],
  },
  credit: {
    label: 'Credit: £5,000 to £30,000, uniform, whole pounds.',
    from_pounds: 5000, to_pounds: 30000,
  },
  apr: {
    label: 'APR: 0% for 10% of agreements; otherwise 3.9% to 19.9% in steps of 0.1%, uniform.',
    zero_share: 0.10, from_basis_points: 390, to_basis_points: 1990, step_basis_points: 10,
  },
  instalments: {
    label: 'Instalments: level, fitted to the APR over the agreement\'s own first period as the rule\'s fit check counts it (whole months, then days over 365; the monthly rate equivalent to the APR): the credit, less the balloon\'s present value, divided by the present value of the instalments, rounded to the penny. At 0% the last instalment takes the rounding, so the payments add up to the credit. The total charge for credit is the sum of the schedule less the credit.',
  },
  commission: {
    label: 'Commission: 10% to 60% of the charge for credit, uniform; for a 0% APR agreement, 1% to 3% of the credit.',
    of_charge_from: 0.10, of_charge_to: 0.60, of_credit_at_zero_from: 0.01, of_credit_at_zero_to: 0.03,
  },
  discretionary_commission: {
    label: 'Discretionary commission arrangement: 45% of agreements dated before 28 January 2021, none after. The rate charged is the APR; the lowest rate the broker could choose is the APR less 0 to 500 basis points, uniform, not below 0.',
    share: 0.45, before: '2021-01-28', below_apr_most_basis_points: 500,
  },
  tied: {
    label: 'Tied arrangement: 15% of agreements; no captive or white label exception shown.',
    share: 0.15,
  },
  disclosure: {
    label: 'Disclosure: nothing shown to be adequately disclosed, and no rebuttal of unfairness or of loss.',
  },
  early_settlement: {
    label: 'Full early settlement: 40% of agreements, on a day uniform from 10% to 90% of the way from the agreement to the last instalment, kept only if before the redress date (otherwise the agreement runs on).',
    share: 0.40, from: 0.10, to: 0.90,
  },
  actual_payments: {
    label: 'Payments actually made (option 1): for half of the settled agreements. Each instalment due on or before the settlement is paid on its due date; the settlement pays the regulation 4(1) figure at the contract rate (the monthly rate equivalent to the APR, to six decimal places, as the rule works it) on the payments actually made.',
    share_of_settled: 0.5,
  },
  arrears: {
    label: 'Arrears: 5% of the option 1 agreements miss one instalment and pay it with the next.',
    share_of_option_1: 0.05,
  },
  part_settlement: {
    label: 'Part settlement: 3% of the option 1 agreements (drawn apart from arrears) also make one part settlement of 5% to 20% of the credit, uniform, on a day strictly between two instalments before the full settlement; cut where needed so that at least half of the full settlement figure is still owed.',
    share_of_option_1: 0.03, of_credit_from: 0.05, of_credit_to: 0.20, keep_owed_at_least: 0.5,
  },
  terminations: {
    label: 'Terminations, refused by the rule on purpose: voluntary termination 4%, repossession 1%, dated as a settlement is and kept only if before the redress date.',
    voluntary_termination: 0.04, repossession: 0.01,
  },
  running: {
    label: 'Agreements still running on the redress date: nothing special; the rule\'s defaults apply.',
  },
};

// ---- the generator ------------------------------------------------------------------------

export function mulberry32(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// One stream for each agreement, from the seed and the agreement's place in the book.
const streamFor = (seed, index) => {
  let h = (Math.imul(seed >>> 0, 0x85ebca6b) ^ Math.imul(index + 1, 0x9e3779b9)) >>> 0;
  h = Math.imul(h ^ (h >>> 16), 0x7feb352d) >>> 0;
  h = Math.imul(h ^ (h >>> 15), 0x846ca68b) >>> 0;
  return mulberry32((h ^ (h >>> 16)) >>> 0);
};

// A whole number from `low` to `high`, both included.
const between = (rng, low, high) => low + Math.floor(rng() * (high - low + 1));

// ---- days ---------------------------------------------------------------------------------

const DAY = 86400000;
const dayNumber = text => Date.UTC(+text.slice(0, 4), +text.slice(5, 7) - 1, +text.slice(8, 10)) / DAY;
const dayText = number => new Date(number * DAY).toISOString().slice(0, 10);
const monthLength = (year, month) => new Date(Date.UTC(year, month, 0)).getUTCDate();

// A day moved on k months: the same day of the month, or the last day of a month without it.
export function addMonths(text, k) {
  const month0 = +text.slice(5, 7) - 1 + k;
  const year = +text.slice(0, 4) + Math.floor(month0 / 12);
  const month = (month0 % 12) + 1;
  const day = Math.min(+text.slice(8, 10), monthLength(year, month));
  return `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
}

// From the agreement to a day: whole months, then the days left over.
const lead = (agreed, day) => {
  let whole = 0;
  while (addMonths(agreed, whole + 1) <= day) whole += 1;
  return [whole, dayNumber(day) - dayNumber(addMonths(agreed, whole))];
};

// ---- regulation 4(1), as the rule works it (test_model.py: _owed and _balance) -----------

const halfUp = x => Math.floor(x + 0.5);
const monthlyRate = apr => halfUp((Math.pow(1 + apr / 10000, 1 / 12) - 1) * 1e6) / 1e6;
const cut9 = x => Math.floor(x * 1e9) / 1e9;
const partFactor = (rate, part) => cut9(Math.pow(1 + rate, part));

// The months before the step that reaches the first instalment, and the days of that step
// where it is not a month like the others.
const firstPeriod = ([months, days]) => (days === 0 && months > 0 ? [months - 1, null] : [months, days]);

const grown = (rate, first, start, end) => {
  const [empty, days] = firstPeriod(first);
  if (days !== null && start <= empty && empty < end) {
    return Math.pow(1 + rate, end - start - 1) * partFactor(rate, days * 12 / 365);
  }
  return Math.pow(1 + rate, end - start);
};

// The time from the agreement to a day between the first and last instalments, in months.
const periods = (first, due, day) => {
  const done = due.filter(each => each <= day).length;
  const reached = firstPeriod(first)[0] + done;
  const start = due[done - 1];
  if (day === start) return reached;
  return reached + (dayNumber(day) - dayNumber(start)) / (dayNumber(due[done]) - dayNumber(start));
};

// What is owed `at` periods in, before rounding: the credit grown, less each payment grown
// from its own period. `paid` is [[period, pence], ...].
const owed = (credit, rate, first, paid, at) => {
  const done = Math.floor(at);
  let total = credit * grown(rate, first, 0, done);
  for (const [when, pence] of paid) {
    const whole = Math.floor(when);
    total -= (pence / partFactor(rate, when - whole)) * grown(rate, first, whole, done);
  }
  return total * partFactor(rate, at - done);
};

// The settlement figure the rule would work at the contract rate, rounded once.
export const settlementFigure = (credit, apr, first, paid, at) =>
  Math.max(halfUp(owed(credit, monthlyRate(apr), first, paid, at)), 0);

// ---- one agreement ------------------------------------------------------------------------

function agreement(seed, index) {
  const A = ASSUMPTIONS;
  const rng = streamFor(seed, index);
  const id = `A${String(index + 1).padStart(6, '0')}`;

  const agreed = dayText(between(rng, dayNumber(A.agreement_date.from), dayNumber(A.agreement_date.to)));
  const firstDate = rng() < A.first_payment.one_month_share
    ? addMonths(agreed, 1)
    : dayText(dayNumber(agreed) + between(rng, A.first_payment.days_from, A.first_payment.days_to));
  const pcp = rng() < A.product.pcp_share;

  let pick = rng();
  let term = A.term_months.shares[A.term_months.shares.length - 1][0];
  for (const [months, share] of A.term_months.shares) {
    if (pick < share) { term = months; break; }
    pick -= share;
  }

  const creditPounds = between(rng, A.credit.from_pounds, A.credit.to_pounds);
  const credit = creditPounds * 100;
  const apr = rng() < A.apr.zero_share ? 0
    : A.apr.from_basis_points + A.apr.step_basis_points
      * between(rng, 0, (A.apr.to_basis_points - A.apr.from_basis_points) / A.apr.step_basis_points);
  const balloon = pcp
    ? 100 * between(rng, Math.ceil(creditPounds * A.product.balloon_from), Math.floor(creditPounds * A.product.balloon_to))
    : 0;

  // The schedule, fitted to the APR over the agreement's own first period.
  const due = Array.from({ length: term + (pcp ? 1 : 0) }, (_, i) => addMonths(firstDate, i));
  const first = lead(agreed, firstDate);
  const months = first[0] + first[1] * 12 / 365;
  const v = 1 / (1 + (Math.pow(1 + apr / 10000, 1 / 12) - 1));
  let instalmentsWorth = 0;
  for (let i = 0; i < term; i++) instalmentsWorth += Math.pow(v, months + i);
  const instalment = halfUp((credit - balloon * Math.pow(v, months + term)) / instalmentsWorth);
  const amounts = Array(term).fill(instalment);
  // At 0% the rounding goes into the last instalment, so the payments are the credit.
  if (apr === 0) amounts[term - 1] = credit - balloon - instalment * (term - 1);
  if (pcp) amounts.push(balloon);
  const schedule = due.map((day, i) => (pcp && i === term
    ? { due_date: day, due_pence: balloon, fixed_pence: balloon }
    : { due_date: day, due_pence: amounts[i] }));
  const charge = amounts.reduce((sum, x) => sum + x, 0) - credit;

  const commission = apr === 0
    ? between(rng, Math.ceil(credit * A.commission.of_credit_at_zero_from), Math.floor(credit * A.commission.of_credit_at_zero_to))
    : between(rng, Math.ceil(charge * A.commission.of_charge_from), Math.floor(charge * A.commission.of_charge_to));

  const facts = {
    agreement_date: agreed,
    first_payment_date: firstDate,
    term_months: term,
    total_amount_of_credit_pence: credit,
    total_charge_for_credit_pence: charge,
    commission_pence: commission,
    apr_basis_points: apr,
    redress_date: A.redress_date.date,
  };
  if (agreed < A.discretionary_commission.before && rng() < A.discretionary_commission.share) {
    facts.discretionary_commission = {
      rate_basis_points: apr,
      lowest_rate_basis_points: Math.max(0, apr - between(rng, 0, A.discretionary_commission.below_apr_most_basis_points)),
    };
  }
  if (rng() < A.tied.share) facts.tied = true;

  // How it ended, if it has: dated from 10% to 90% of the way to the last instalment.
  const ending = rng();
  const T = A.terminations;
  const kind = ending < A.early_settlement.share ? 'full'
    : ending < A.early_settlement.share + T.voluntary_termination ? 'voluntary_termination'
      : ending < A.early_settlement.share + T.voluntary_termination + T.repossession ? 'repossession'
        : null;
  const span = dayNumber(due[term - 1]) - dayNumber(agreed);
  const endDay = dayText(dayNumber(agreed)
    + between(rng, Math.ceil(span * A.early_settlement.from), Math.floor(span * A.early_settlement.to)));
  const option1 = rng() < A.actual_payments.share_of_settled;
  const missed = rng() < A.arrears.share_of_option_1;
  const parted = rng() < A.part_settlement.share_of_option_1;
  const partShare = A.part_settlement.of_credit_from + rng() * (A.part_settlement.of_credit_to - A.part_settlement.of_credit_from);
  const missAt = rng();
  const partAt = rng();
  const partDay = rng();

  let planted = null;
  const shape = { settled: false, option_1: false, arrears: false, part_settlement: false };
  if (kind !== null && endDay < A.redress_date.date) {
    if (kind !== 'full') {
      planted = kind;
      facts.early_settlement = [{ date: endDay, kind }];
    } else {
      shape.settled = true;
      const settlement = { date: endDay, kind: 'full' };
      const settlements = [];
      if (option1) {
        shape.option_1 = true;
        const paidRows = due.filter(day => day <= endDay).length;
        const paid = schedule.slice(0, paidRows).map(row => row.due_pence);
        if (missed && paidRows >= 2) {
          shape.arrears = true;
          const k = Math.floor(missAt * (paidRows - 1));
          paid[k + 1] += paid[k];
          paid[k] = 0;
        }
        paid.forEach((pence, i) => {
          schedule[i].paid_pence = pence;
          if (pence > 0) schedule[i].paid_date = schedule[i].due_date;
        });
        const history = paid.map((pence, i) => [firstPeriod(first)[0] + i + 1, pence]);
        const at = periods(first, due, endDay);
        if (parted && paidRows >= 2) {
          // Strictly between instalments j and j + 1, both due by the settlement.
          const j = Math.floor(partAt * (paidRows - 1));
          const gap = dayNumber(due[j + 1]) - dayNumber(due[j]);
          const day = dayText(dayNumber(due[j]) + 1 + Math.floor(partDay * (gap - 1)));
          const when = periods(first, due, day);
          const rate = monthlyRate(apr);
          const without = owed(credit, rate, first, history, at);
          const perPenny = without - owed(credit, rate, first, [...history, [when, 1]], at);
          const most = Math.floor((without * (1 - A.part_settlement.keep_owed_at_least)) / perPenny);
          const sum = Math.min(Math.round(credit * partShare), most);
          if (sum >= 1) {
            shape.part_settlement = true;
            history.push([when, sum]);
            settlements.push({ date: day, kind: 'part', paid_pence: sum });
          }
        }
        settlement.paid_pence = settlementFigure(credit, apr, first, history, at);
      }
      facts.early_settlement = [...settlements, settlement];
    }
  }
  facts.payment_schedule = schedule;

  return {
    id,
    product: pcp ? 'PCP' : 'HP',
    scheme: agreed < '2014-04-01' ? 'CONRED 6' : 'CONRED 5',
    planted,
    shape,
    facts,
  };
}

export function makeBook(seed, size) {
  if (!Number.isInteger(seed) || seed < 0 || seed > 0xffffffff) throw new RangeError('seed must be a whole number from 0 to 4294967295');
  if (!Number.isInteger(size) || size < 1) throw new RangeError('size must be a whole number from 1');
  return Array.from({ length: size }, (_, i) => agreement(seed, i));
}
