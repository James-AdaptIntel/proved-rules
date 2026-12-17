// A made-up book of motor finance agreements, for the rule motor_finance_redress.
//
//   import { ASSUMPTIONS, makeBook } from './book.mjs';
//   const book = makeBook(2026, 10000);   // [{ id, product, scheme, planted, facts }, ...]
//   const shaped = makeBook(2026, 10000, { pcp_share: 0.7 });   // some assumptions overridden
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
//
// A third argument, a `shape`, overrides some of the assumptions (see SHAPE_FIELDS below and
// README.md). With no shape, or an empty one, the book is the one ASSUMPTIONS describes, with
// the same draws in the same order. `assumptionsFor(shape)` gives the assumptions, with their
// labels, of the book a shape makes.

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

function agreement(seed, index, A) {
  const rng = streamFor(seed, index);
  const id = `A${String(index + 1).padStart(6, '0')}`;

  let dateFrom = dayNumber(A.agreement_date.from);
  let dateTo = dayNumber(A.agreement_date.to);
  if (A.agreement_date.years) {
    // Only with a shape that weights the years: one more draw, before the day.
    let yearPick = rng();
    let year = A.agreement_date.years[A.agreement_date.years.length - 1][0];
    for (const [each, share] of A.agreement_date.years) {
      if (yearPick < share) { year = each; break; }
      yearPick -= share;
    }
    dateFrom = Math.max(dateFrom, dayNumber(`${year}-01-01`));
    dateTo = Math.min(dateTo, dayNumber(`${year}-12-31`));
  }
  const agreed = dayText(between(rng, dateFrom, dateTo));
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
  const balloonLow = Math.ceil(creditPounds * A.product.balloon_from);
  const balloon = pcp
    ? 100 * between(rng, balloonLow, Math.max(balloonLow, Math.floor(creditPounds * A.product.balloon_to)))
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

  const chargeLow = Math.ceil(charge * A.commission.of_charge_from);
  const commission = apr === 0
    ? between(rng, Math.ceil(credit * A.commission.of_credit_at_zero_from), Math.floor(credit * A.commission.of_credit_at_zero_to))
    : between(rng, chargeLow, Math.max(chargeLow, Math.floor(charge * A.commission.of_charge_to)));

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


// ---- shapes -------------------------------------------------------------------------------

export const SHAPE_FIELDS = [
  'pcp_share', 'agreement_dates', 'agreement_years', 'term_months', 'credit_pounds', 'apr_percent',
  'balloon_share_of_credit', 'commission_share_of_charge', 'discretionary_commission_share',
  'tied_share', 'settled_early_share', 'voluntary_termination_share', 'repossession_share',
];

const SPAN = { from: ASSUMPTIONS.agreement_date.from, to: ASSUMPTIONS.agreement_date.to };
const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const longDate = text => `${+text.slice(8, 10)} ${MONTHS[+text.slice(5, 7) - 1]} ${text.slice(0, 4)}`;
const pc = x => `${Math.round(x * 1000) / 10}%`;
const money = n => `£${String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ',')}`;
const isPlain = x => x !== null && typeof x === 'object' && !Array.isArray(x);
const isNumber = x => typeof x === 'number' && Number.isFinite(x);
const joined = items => (items.length <= 1 ? items.join('') : `${items.slice(0, -1).join(', ')} and ${items.at(-1)}`);

const refuse = (field, message) => {
  throw new RangeError(`shape.${field} ${message}`);
};

const share = (field, value) => {
  if (!isNumber(value) || value < 0 || value > 1) refuse(field, `must be a number from 0 to 1 (got ${JSON.stringify(value)})`);
  return value;
};

// An object with only the named keys.
const object = (field, value, allowed) => {
  if (!isPlain(value)) refuse(field, `must be an object with ${joined(allowed.map(key => `"${key}"`))}`);
  for (const key of Object.keys(value)) {
    if (!allowed.includes(key)) refuse(field, `has an unknown field "${key}"; the allowed fields are ${allowed.join(', ')}`);
  }
  return value;
};

const range = (field, value, [low, high], what) => {
  if (!isNumber(value) || value < low || value > high) refuse(field, `must be ${what} from ${low} to ${high} (got ${JSON.stringify(value)})`);
};

// A date given as YYYY-MM-DD, a real day inside the span of the two schemes.
const spanDay = (field, value) => {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value) || dayText(dayNumber(value)) !== value) {
    refuse(field, `must be a real date written YYYY-MM-DD (got ${JSON.stringify(value)})`);
  }
  if (value < SPAN.from || value > SPAN.to) refuse(field, `must be from ${SPAN.from} to ${SPAN.to} (got ${value})`);
  return value;
};

// Weights keyed by whole numbers: [[key, weight], ...] in key order, weights made to add to 1.
const weights = (field, value, [low, high], what) => {
  if (!isPlain(value) || Object.keys(value).length === 0) {
    refuse(field, `must be an object of ${what} to weight, each from ${low} to ${high}, such as {"${low}": 1}`);
  }
  const rows = Object.entries(value).map(([key, weight]) => {
    if (!/^\d+$/.test(key) || +key < low || +key > high) refuse(field, `has the key "${key}"; each key must be a whole number from ${low} to ${high}`);
    if (!isNumber(weight) || weight < 0) refuse(field, `has the weight ${JSON.stringify(weight)} for "${key}"; each weight must be a number of 0 or more`);
    return [+key, weight];
  }).sort(([a], [b]) => a - b);
  const total = rows.reduce((sum, [, weight]) => sum + weight, 0);
  if (!(total > 0)) refuse(field, 'must give some key a weight above 0');
  return rows.map(([key, weight]) => [key, weight / total]);
};

// The assumptions, with their labels, of the book a shape makes. A shape is a plain object
// with any of SHAPE_FIELDS; one that overrides nothing gives ASSUMPTIONS itself.
export function assumptionsFor(shape) {
  if (shape === undefined || shape === null) return ASSUMPTIONS;
  if (!isPlain(shape)) throw new RangeError(`shape must be an object with any of: ${SHAPE_FIELDS.join(', ')}`);
  for (const key of Object.keys(shape)) {
    if (!SHAPE_FIELDS.includes(key)) {
      throw new RangeError(`shape.${key} is not a field of a shape; the allowed fields are ${SHAPE_FIELDS.join(', ')}`);
    }
  }
  const given = SHAPE_FIELDS.filter(key => shape[key] !== undefined);
  if (given.length === 0) return ASSUMPTIONS;
  if (shape.agreement_dates !== undefined && shape.agreement_years !== undefined) {
    throw new RangeError('shape.agreement_dates and shape.agreement_years cannot both be given: use one');
  }
  const A = structuredClone(ASSUMPTIONS);

  if (shape.agreement_dates !== undefined) {
    const d = object('agreement_dates', shape.agreement_dates, ['from', 'to']);
    const from = d.from === undefined ? SPAN.from : spanDay('agreement_dates.from', d.from);
    const to = d.to === undefined ? SPAN.to : spanDay('agreement_dates.to', d.to);
    if (from > to) refuse('agreement_dates', `has "from" ${from} after "to" ${to}`);
    A.agreement_date = {
      label: `Agreement date: uniform by day from ${longDate(from)} to ${longDate(to)}.`, from, to,
    };
  }
  if (shape.agreement_years !== undefined) {
    const years = weights('agreement_years', shape.agreement_years, [+SPAN.from.slice(0, 4), +SPAN.to.slice(0, 4)], 'years');
    A.agreement_date = {
      label: `Agreement date: by year, ${joined(years.map(([year, w]) => `${year} ${pc(w)}`))}, then uniform by day within the year, kept within ${longDate(SPAN.from)} to ${longDate(SPAN.to)}, the span of the two schemes.`,
      from: SPAN.from, to: SPAN.to, years,
    };
  }

  if (shape.pcp_share !== undefined || shape.balloon_share_of_credit !== undefined) {
    if (shape.pcp_share !== undefined) A.product.pcp_share = share('pcp_share', shape.pcp_share);
    if (shape.balloon_share_of_credit !== undefined) {
      const b = object('balloon_share_of_credit', shape.balloon_share_of_credit, ['min', 'max']);
      if (b.min !== undefined) { range('balloon_share_of_credit.min', b.min, [0, 0.9], 'a share'); A.product.balloon_from = b.min; }
      if (b.max !== undefined) { range('balloon_share_of_credit.max', b.max, [0, 0.9], 'a share'); A.product.balloon_to = b.max; }
      if (A.product.balloon_from > A.product.balloon_to) refuse('balloon_share_of_credit', 'has "min" above "max"');
    }
    const p = A.product;
    p.label = `Product: PCP ${pc(p.pcp_share)}, with a balloon of ${pc(p.balloon_from)} to ${pc(p.balloon_to)} of the credit (uniform, whole pounds) due a month after the last instalment, entered as a fixed sum; HP ${pc(1 - p.pcp_share)}, no balloon.`;
  }

  if (shape.term_months !== undefined) {
    const shares = weights('term_months', shape.term_months, [12, 84], 'terms in whole months');
    A.term_months = { label: `Term: ${shares.map(([months, w]) => `${months} months ${pc(w)}`).join(', ')}.`, shares };
  }

  if (shape.credit_pounds !== undefined) {
    const c = object('credit_pounds', shape.credit_pounds, ['min', 'max']);
    for (const key of ['min', 'max']) {
      if (c[key] === undefined) continue;
      if (!Number.isInteger(c[key]) || c[key] < 1000 || c[key] > 250000) {
        refuse(`credit_pounds.${key}`, `must be a whole number of pounds from 1000 to 250000 (got ${JSON.stringify(c[key])})`);
      }
    }
    const from = c.min ?? A.credit.from_pounds;
    const to = c.max ?? A.credit.to_pounds;
    if (from > to) refuse('credit_pounds', 'has "min" above "max"');
    A.credit = { label: `Credit: ${money(from)} to ${money(to)}, uniform, whole pounds.`, from_pounds: from, to_pounds: to };
  }

  if (shape.apr_percent !== undefined) {
    const r = object('apr_percent', shape.apr_percent, ['min', 'max', 'zero_share']);
    const tenths = key => {
      if (r[key] === undefined) return key === 'min' ? A.apr.from_basis_points : A.apr.to_basis_points;
      if (!isNumber(r[key]) || r[key] < 0 || r[key] > 50 || Math.abs(r[key] * 10 - Math.round(r[key] * 10)) > 1e-9) {
        refuse(`apr_percent.${key}`, `must be a number from 0 to 50 in steps of 0.1 (got ${JSON.stringify(r[key])})`);
      }
      return Math.round(r[key] * 10) * 10;
    };
    const from = tenths('min');
    const to = tenths('max');
    if (from > to) refuse('apr_percent', 'has "min" above "max"');
    const zero = r.zero_share === undefined ? A.apr.zero_share : share('apr_percent.zero_share', r.zero_share);
    const rate = bp => `${bp / 100}%`;
    A.apr = {
      label: zero === 0
        ? `APR: ${rate(from)} to ${rate(to)} in steps of 0.1%, uniform; no share set apart at 0%.`
        : `APR: 0% for ${pc(zero)} of agreements; otherwise ${rate(from)} to ${rate(to)} in steps of 0.1%, uniform.`,
      zero_share: zero, from_basis_points: from, to_basis_points: to, step_basis_points: 10,
    };
  }

  if (shape.commission_share_of_charge !== undefined) {
    const c = object('commission_share_of_charge', shape.commission_share_of_charge, ['min', 'max']);
    if (c.min !== undefined) { range('commission_share_of_charge.min', c.min, [0, 1], 'a share'); A.commission.of_charge_from = c.min; }
    if (c.max !== undefined) { range('commission_share_of_charge.max', c.max, [0, 1], 'a share'); A.commission.of_charge_to = c.max; }
    if (A.commission.of_charge_from > A.commission.of_charge_to) refuse('commission_share_of_charge', 'has "min" above "max"');
    A.commission.label = `Commission: ${pc(A.commission.of_charge_from)} to ${pc(A.commission.of_charge_to)} of the charge for credit, uniform; for a 0% APR agreement, 1% to 3% of the credit.`;
  }

  if (shape.discretionary_commission_share !== undefined) {
    const d = A.discretionary_commission;
    d.share = share('discretionary_commission_share', shape.discretionary_commission_share);
    d.label = `Discretionary commission arrangement: ${pc(d.share)} of agreements dated before 28 January 2021, none after. The rate charged is the APR; the lowest rate the broker could choose is the APR less 0 to 500 basis points, uniform, not below 0.`;
  }
  if (shape.tied_share !== undefined) {
    A.tied.share = share('tied_share', shape.tied_share);
    A.tied.label = `Tied arrangement: ${pc(A.tied.share)} of agreements; no captive or white label exception shown.`;
  }

  if (shape.settled_early_share !== undefined) {
    const e = A.early_settlement;
    e.share = share('settled_early_share', shape.settled_early_share);
    e.label = `Full early settlement: ${pc(e.share)} of agreements, on a day uniform from 10% to 90% of the way from the agreement to the last instalment, kept only if before the redress date (otherwise the agreement runs on).`;
  }
  if (shape.voluntary_termination_share !== undefined) {
    A.terminations.voluntary_termination = share('voluntary_termination_share', shape.voluntary_termination_share);
  }
  if (shape.repossession_share !== undefined) {
    A.terminations.repossession = share('repossession_share', shape.repossession_share);
  }
  const ends = A.early_settlement.share + A.terminations.voluntary_termination + A.terminations.repossession;
  if (ends > 1 + 1e-9) {
    throw new RangeError('shape.settled_early_share, shape.voluntary_termination_share and shape.repossession_share must add up to 1 or less '
      + `(they add up to ${Math.round(ends * 1e6) / 1e6})`);
  }
  if (shape.voluntary_termination_share !== undefined || shape.repossession_share !== undefined) {
    A.terminations.label = `Terminations, refused by the rule on purpose: voluntary termination ${pc(A.terminations.voluntary_termination)}, repossession ${pc(A.terminations.repossession)}, dated as a settlement is and kept only if before the redress date.`;
  }
  return A;
}

export function makeBook(seed, size, shape) {
  if (!Number.isInteger(seed) || seed < 0 || seed > 0xffffffff) throw new RangeError('seed must be a whole number from 0 to 4294967295');
  if (!Number.isInteger(size) || size < 1) throw new RangeError('size must be a whole number from 1');
  const A = assumptionsFor(shape);
  return Array.from({ length: size }, (_, i) => agreement(seed, i, A));
}
