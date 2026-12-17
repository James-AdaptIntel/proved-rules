// Runs one motor finance agreement through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples (one line each)
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Money is whole pence and dates are written YYYY-MM-DD. The facts are
//   {agreement_date, first_payment_date, term_months, total_amount_of_credit_pence,
//    total_charge_for_credit_pence, commission_pence, apr_basis_points, redress_date,
//    discretionary_commission: {rate_basis_points, lowest_rate_basis_points},
//    tied, captive_or_white_label_exception_shown, adapted_vehicle,
//    adequately_disclosed: ["discretionary_commission", "high_commission", "tied"],
//    unfairness_rebuttal_shown, loss_rebuttal_shown, total_payments_made_pence,
//    readings: {...},
//    payment_schedule: [{due_date, due_pence, fixed_pence, paid_date, paid_pence,
//                        market_adjusted_pence, fifth_percentile_pence}, ...],
//    fee_paid_at_signing_pence, early_settlement: [{date, kind, paid_pence, paid_date}, ...],
//    show_working, schedule_readings: {...}}
// The first eight are required. The answer is described in rule.json. Every figure and
// every yes or no in it comes from the module. This file checks what it is given, turns
// dates into the module's Date and lists into its lists, fills in defaults, and lays the
// module's answer out. It does no working on any figure.
//
// With no payment_schedule, early_settlement or show_working the module's `assess` answers.
// With any of them its `scheduled` does, which takes the same decisions and works the
// hybrid figures payment by payment.
import model from './motor_finance_redress.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The largest amounts the built module takes (it works in whole numbers up to 2^48 - 1):
// the credit up to 2^31 - 1 pence, the other amounts up to 2^36 - 1.
const LARGEST_CREDIT = 2147483647;
const LARGEST_AMOUNT = 68719476735;
const LAST_REDRESS_DATE = '2028-12-31';
// Each payment of a schedule and each settlement, and how many of them.
const LARGEST_PAYMENT = 2147483647;
const MOST_ROWS = 121;
const MOST_SETTLEMENTS = 24;

const pence = (value, name, most) => {
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number of pence, 0 or more`);
  if (value > most) refuse(`${name} must be no more than ${most} pence`);
  return value;
};

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

// A real day of the calendar, written YYYY-MM-DD, from 1900 to 2199.
const date = (value, name) => {
  const parts = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(value) : null;
  if (!parts) refuse(`${name} must be a date written YYYY-MM-DD`);
  const [year, month, day] = parts.slice(1).map(Number);
  const real = new Date(Date.UTC(2000, month - 1, day));
  real.setUTCFullYear(year);
  if (real.getUTCFullYear() !== year || real.getUTCMonth() !== month - 1 || real.getUTCDate() !== day) {
    refuse(`${name} is not a day of the calendar: ${value}`);
  }
  if (year < 1900 || year > 2199) refuse(`${name} must be from 1900 to 2199`);
  return { $: 'Date', year, month, day };
};

const only = (object, names, what) => {
  if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
  const prototype = Object.getPrototypeOf(object);
  if (prototype !== Object.prototype && prototype !== null) refuse(`${what} must be a plain object`);
  for (const key of Object.keys(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
};

const REQUIRED = ['agreement_date', 'first_payment_date', 'term_months', 'total_amount_of_credit_pence',
  'total_charge_for_credit_pence', 'commission_pence', 'apr_basis_points', 'redress_date'];
const FACTS = [...REQUIRED, 'discretionary_commission', 'tied', 'captive_or_white_label_exception_shown',
  'adapted_vehicle', 'adequately_disclosed', 'unfairness_rebuttal_shown', 'loss_rebuttal_shown', 'total_payments_made_pence', 'readings',
  'payment_schedule', 'fee_paid_at_signing_pence', 'early_settlement', 'show_working', 'schedule_readings'];

// Each reading: its values, the one that is the rules as made first.
const READINGS = {
  scheme_1: ['in_force', 'quashed'],
  liability_rules: ['in_force', 'quashed'],
  redress_rules: ['in_force', 'quashed'],
  high_commission: ['39_and_10', '55_and_26'],
  commission_repayment_remedy: ['as_made', 'every_case'],
  apr_adjustment: ['flat', 'by_year'],
  compensatory_interest: ['table', 'eight_percent'],
};
// The choices a payment schedule or early settlement leaves open, the default first.
const SCHEDULE_READINGS = {
  rework: ['reamortise', 'given'],
  contract_rate: ['equivalent', 'twelfth'],
  part_settlement: ['same_sum', 'instalment_only'],
  settlement_history: ['market_adjusted'],
  part_period: ['compound'],
  negative_differential: ['netted', 'nil'],
  running_total: ['to_term', 'paid_so_far'],
};
const ARRANGEMENTS = ['discretionary_commission', 'high_commission', 'tied'];

const readings = (input, table, what) => {
  const given = input === undefined ? {} : input;
  only(given, Object.keys(table), what);
  const used = {};
  for (const [key, values] of Object.entries(table)) {
    const value = given[key];
    used[key] = value === undefined ? values[0] : value;
    if (!values.includes(used[key])) refuse(`${what}.${key} must be one of ${values.map(v => `"${v}"`).join(', ')}`);
  }
  return used;
};

const none = { $: 'Nope' };
const some = value => ({ $: 'Has', value });

// The module's lists.
const toList = items => items.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const fromList = list => {
  const items = [];
  for (let at = list; at.$ === 'Con'; at = at.tail) items.push(at.head);
  return items;
};

// A list of plain objects, each fact of each read once.
const entries = (value, name, most, fields) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  if (value.length < 1 || value.length > most) refuse(`${name} must have from 1 to ${most} entries`);
  const items = new Array(value.length);
  for (let i = 0; i < value.length; i += 1) items[i] = value[i];
  return items.map((item, i) => {
    only(item, fields, `${name}[${i}]`);
    const copy = {};
    for (const key of fields) copy[key] = item[key];
    return copy;
  });
};

const payment = (value, name, least) => {
  const amount = pence(value, name, LARGEST_PAYMENT);
  if (amount < least) refuse(`${name} must be ${least} or more`);
  return amount;
};
const optionalPayment = (value, name, least) => (value === undefined ? undefined : payment(value, name, least));

const ROW = ['due_date', 'due_pence', 'fixed_pence', 'paid_date', 'paid_pence', 'market_adjusted_pence', 'fifth_percentile_pence'];
const SETTLEMENT = ['date', 'kind', 'paid_pence', 'paid_date'];
const KINDS = ['full', 'part', 'voluntary_termination', 'repossession', 'lender_termination'];

const scheduleRows = value => entries(value, 'payment_schedule', MOST_ROWS, ROW).map((row, i) => {
  const at = `payment_schedule[${i}]`;
  if (row.due_date === undefined) refuse(`${at}.due_date must be given`);
  if (row.due_pence === undefined) refuse(`${at}.due_pence must be given`);
  return {
    at,
    due: date(row.due_date, `${at}.due_date`),
    dueText: row.due_date,
    pence: payment(row.due_pence, `${at}.due_pence`, 1),
    fixed: optionalPayment(row.fixed_pence, `${at}.fixed_pence`, 0),
    paidOn: row.paid_date === undefined ? undefined : date(row.paid_date, `${at}.paid_date`),
    paidText: row.paid_date,
    paid: optionalPayment(row.paid_pence, `${at}.paid_pence`, 0),
    adjusted: optionalPayment(row.market_adjusted_pence, `${at}.market_adjusted_pence`, 0),
    low: optionalPayment(row.fifth_percentile_pence, `${at}.fifth_percentile_pence`, 0),
  };
});

const settlementEntries = value => entries(value, 'early_settlement', MOST_SETTLEMENTS, SETTLEMENT).map((entry, i) => {
  const at = `early_settlement[${i}]`;
  if (entry.date === undefined) refuse(`${at}.date must be given`);
  if (!KINDS.includes(entry.kind)) refuse(`${at}.kind must be one of ${KINDS.map(v => `"${v}"`).join(', ')}`);
  return {
    at,
    on: date(entry.date, `${at}.date`),
    text: entry.date,
    kind: entry.kind,
    paid: optionalPayment(entry.paid_pence, `${at}.paid_pence`, 1),
    paidOn: entry.paid_date === undefined ? undefined : date(entry.paid_date, `${at}.paid_date`),
    paidText: entry.paid_date,
  };
});

const iso = d => `${String(d.year).padStart(4, '0')}-${String(d.month).padStart(2, '0')}-${String(d.day).padStart(2, '0')}`;

// How far, as a rate of APR, the contract's payments may be from the APR stated: 0.1 of a
// percentage point. A contract states its APR to one decimal place.
const APR_LEEWAY = 0.001;

// The months from the agreement to the first payment: whole months, then the days left
// over as parts of a year of 365.
const monthsToFirst = (agreed, first, firstText) => {
  let months = (first.year - agreed.year) * 12 + first.month - agreed.month;
  if (iso(model['add_months'](agreed, months)) > firstText) months -= 1;
  const whole = model['add_months'](agreed, months);
  const days = (Date.UTC(first.year, first.month - 1, first.day) - Date.UTC(whole.year, whole.month - 1, whole.day)) / 86400000;
  return months + days * 12 / 365;
};

// The two ways a contract's APR gives a month's rate: the monthly equivalent, and the APR
// divided by 12.
const equivalentMonth = rate => Math.pow(1 + rate, 1 / 12) - 1;
const twelfthMonth = rate => rate / 12;

// The contract's payments, fees and balloon with them, must be worth the credit at the APR
// stated. The rule works the contract again at a lower rate and counts every difference
// from these payments, so a payment, a credit or an APR that is wrong would go straight
// into D. A fee paid at signing is worth its whole amount. With contract_rate "twelfth" the
// payments may have been priced either way, at the monthly rate equivalent to the APR or at
// a twelfth of it, since the setting is about how the contract is worked again. Where there
// are part settlements, the instalments may be the original ones, or the ones as reduced by
// them, worth the credit together with the sums repaid. This test of the input is in
// ordinary floating point; no figure of an answer comes from it.
const checkFit = (rows, settings, { agreed, first, firstText, credit, apr, fee }, settlements) => {
  const twelfth = settings.contract_rate === 'twelfth';
  const months = twelfth ? [twelfthMonth, equivalentMonth] : [equivalentMonth];
  const lead = monthsToFirst(agreed, first, firstText);
  const parts = settlements.filter(entry => entry.kind === 'part' && entry.paid !== undefined)
    .map(entry => ({ pence: entry.paid, after: monthsToFirst(agreed, entry.on, entry.text) }));
  const worth = (rate, month, repaid) => {
    const v = 1 / (1 + month(rate));
    let factor = Math.pow(v, lead);
    let total = fee;
    for (const row of rows) {
      total += row.pence * factor;
      factor *= v;
    }
    for (const part of repaid) total += part.pence * Math.pow(v, part.after);
    return total;
  };
  const stated = apr / 10000;
  // Payments are worth less the higher the rate.
  const fits = (month, repaid) => worth(stated - APR_LEEWAY, month, repaid) >= credit && worth(stated + APR_LEEWAY, month, repaid) <= credit;
  if (months.some(month => fits(month, []) || (parts.length > 0 && fits(month, parts)))) return;
  let low = -0.99;
  let high = 10;
  for (let step = 0; step < 100; step++) {
    const middle = (low + high) / 2;
    if (worth(middle, months[0], []) > credit) low = middle; else high = middle;
  }
  const given = low > 9.99 ? 'more than 999%' : `${(low * 100).toFixed(2)}%`;
  refuse(`payment_schedule does not fit total_amount_of_credit_pence and apr_basis_points: these payments give an APR of ${given}, `
    + `not the ${(apr / 100).toFixed(2)}% stated, and may differ from it by 0.1 percentage points at most. `
    + 'Check the amounts, the credit and the APR, give every fee paid with an instalment in due_pence of that row, and give one paid at signing as fee_paid_at_signing_pence'
    + (twelfth ? '' : '; if the contract divides the APR by 12, set schedule_readings.contract_rate "twelfth"'));
};

// What the shape and order of a schedule and its settlements must be, before the module
// is asked anything.
const checkSchedule = (rows, settlements, settings, given, first, contract) => {
  const ownFigures = settings.rework === 'given';
  const full = settlements.find(entry => entry.kind === 'full');
  settlements.forEach((entry, i) => {
    if (entry.kind !== 'full' && entry.kind !== 'part') refuse(`${entry.at}.kind ${entry.kind}: this rule has no settlement figure for it, because regulation 4 of the 2004 Regulations gives none`);
    if (entry.text < given.agreement_date) refuse(`${entry.at}.date is before agreement_date`);
    if (entry.text > given.redress_date) refuse(`${entry.at}.date is after redress_date`);
    if (i > 0 && entry.text < settlements[i - 1].text) refuse('early_settlement must be in date order');
    if (entry.kind === 'full' && i !== settlements.length - 1) refuse('only the last early_settlement may be full');
    if (entry.kind === 'part' && entry.paid === undefined) refuse(`${entry.at}.paid_pence must be given for a part settlement`);
    if (entry.paidText !== undefined) {
      if (entry.kind !== 'full') refuse(`${entry.at}.paid_date is used only for a full settlement: date a part settlement the day it was paid`);
      if (entry.paid === undefined) refuse(`${entry.at}.paid_date is given without paid_pence`);
      if (entry.paidText < given.agreement_date) refuse(`${entry.at}.paid_date is before agreement_date`);
      if (entry.paidText > given.redress_date) refuse(`${entry.at}.paid_date is after redress_date`);
    }
  });
  if (rows) {
    if (rows[0].dueText !== given.first_payment_date) refuse('the first payment_schedule row must fall due on first_payment_date');
    const n = given.term_months;
    if (!ownFigures && (rows.length < n || rows.length > n + 1)) refuse('payment_schedule must have term_months rows, or one more for a balloon a month later (any number with schedule_readings.rework "given")');
    rows.forEach((row, i) => {
      if (i > 0 && row.dueText <= rows[i - 1].dueText) refuse('payment_schedule must be in due date order, no two rows on one day');
      // The rule works a contract again, and a settlement balance, as one row to a month.
      const monthly = iso(model['add_months'](first, i));
      if (row.dueText !== monthly) refuse(`${row.at}.due_date must be ${monthly}, not ${row.dueText}: instalments, and a balloon after them, fall due a month apart from first_payment_date, on the same day of the month or on the last day of a month without it`);
      if (row.fixed !== undefined && ownFigures) refuse(`${row.at}.fixed_pence is not used with schedule_readings.rework "given"`);
      if (row.fixed !== undefined && row.fixed > row.pence) refuse(`${row.at}.fixed_pence is more than due_pence`);
      if (ownFigures && (row.adjusted === undefined || row.low === undefined)) refuse(`${row.at} needs market_adjusted_pence and fifth_percentile_pence with schedule_readings.rework "given"`);
      if (!ownFigures && (row.adjusted !== undefined || row.low !== undefined)) refuse(`${row.at}: market_adjusted_pence and fifth_percentile_pence are used only with schedule_readings.rework "given"`);
      if (row.paidText !== undefined && row.paid === undefined) refuse(`${row.at}.paid_date is given without paid_pence`);
      if (row.paid > 0 && row.paidText === undefined) refuse(`${row.at}.paid_date must be given where paid_pence is above 0`);
      if (row.paidText !== undefined && row.paidText < given.agreement_date) refuse(`${row.at}.paid_date is before agreement_date`);
      if (row.paidText !== undefined && row.paidText > given.redress_date) refuse(`${row.at}.paid_date is after redress_date`);
      if (full && row.paidText !== undefined && row.paidText > full.text) refuse(`${row.at}.paid_date is after the full settlement`);
      if (full && row.paid !== undefined && row.dueText > full.text) refuse(`${row.at}.paid_pence is given for a payment falling due after the full settlement`);
    });
    checkFit(rows, settings, contract, settlements);
  }
  if (settlements.length) {
    // Without a schedule the payments fall due a month apart from the first, as option 3 has them.
    const last = rows ? rows[rows.length - 1].dueText : iso(model['add_months'](first, given.term_months - 1));
    for (const entry of settlements) if (entry.text >= last) refuse(`${entry.at}.date is not before the last payment falls due, so nothing is left to repay early: leave this settlement out, and give the money paid as the payments it paid`);
  }
};

const rowFor = row => ({
  $: 'Row',
  due: row.due,
  pence: row.pence,
  fixed: row.fixed ?? 0,
  // A missed instalment is a payment of nothing, dated the day it fell due.
  paid: row.paid === undefined ? { $: 'Unpaid' } : { $: 'Paid', date: row.paid > 0 ? row.paidOn : row.due, pence: row.paid },
  given_b: row.adjusted ?? 0,
  given_e: row.low ?? 0,
});

// A settlement paid on another day than its own carries that day.
const settleFor = entry => ({
  $: 'Settle', date: entry.on, full: entry.kind === 'full', paid: entry.paid === undefined ? none : some(entry.paid),
  paid_on: entry.paidOn ?? entry.on,
});

const settingFor = (settings, fee) => ({
  $: 'Setting', given: settings.rework === 'given', twelfth: settings.contract_rate === 'twelfth',
  part_alone: settings.part_settlement === 'instalment_only', floor_nil: settings.negative_differential === 'nil',
  so_far: settings.running_total === 'paid_so_far', fee,
});

const WHY = {
  Scheme1: 'scheme_1_quashed',
  Liability: 'liability_rules_quashed',
  RedressRules: 'redress_rules_quashed',
  Table11: 'no_table_11_figure_for_the_year',
};
const NOT_BECAUSE = {
  NcNone: null,
  NcOutside: 'outside_both_schemes',
  NcNotRegulated: 'not_a_regulated_agreement',
  NcNoCommission: 'no_commission',
  NcAboveLimit: 'credit_above_the_limit',
};
const SCHEME = { Outside: null, Conred5: 'CONRED 5', Conred6: 'CONRED 6' };
// Why the module gives no answer over a schedule.
const REFUSALS = {
  BadPart: 'a part early settlement is answered under option 1 only: give payment_schedule with every actual payment, and paid_pence for every settlement',
  BadUneven: 'the instalments are not level, so the contract cannot be worked again at another rate: put what does not depend on the rate in fixed_pence, or give the lender\'s own figures with schedule_readings.rework "given"',
  BadFixed: 'the contract cannot be worked again at another rate: what does not depend on the rate is worth more than the credit, or the instalment would be too large',
  BadPeriod: 'the instalment dates either side of a settlement are more than 92 days apart',
  BadBalance: 'a settlement figure is too large for this rule to work out to the penny',
  BadTotal: 'total_payments_made_pence is less than the actual payments given, with any fee paid at signing',
};
const LIMITED_BY = [null, 'hybrid_formula', 'adjusted_commission_plus_interest', 'adjusted_realised_cost_of_credit', 'total_realised_cost_of_credit'];
const COLUMNS = ['date', 'paid_pence', 'market_adjusted_pence', 'differential_pence', 'interest_pence', 'fifth_percentile_pence', 'cap_differential_pence', 'cap_interest_pence'];
const REMEDY = { NoRemedy: null, CommissionRepayment: 'commission_repayment', Hybrid: 'hybrid' };

const names = rel => ARRANGEMENTS.filter((name, i) => [rel.dca, rel.high, rel.tied][i]);
const figure = opt => (opt.$ === 'Has' ? Number(opt.value) : null);
// A signed figure of the module is two numbers of which one is nothing.
const signed = s => (Number(s.down) ? -Number(s.down) : Number(s.up));

// Anything the module throws as a string is a number outgrowing the whole numbers it can
// hold exactly.
const ask = call => {
  try {
    return call();
  } catch (error) {
    if (typeof error === 'string') refuse('these figures are too large for this rule to work out to the penny, so it gives no answer');
    throw error;
  }
};

const working = (out, feeLeft) => {
  const work = out.work.$ === 'Work' ? out.work : null;
  const settled = work && work.settled.$ === 'Settled' ? work.settled : null;
  return {
    columns: [...COLUMNS],
    rows: work ? fromList(work.rows).map(row => [iso(row.date), Number(row.paid), Number(row.adjusted), signed(row.diff),
      signed(row.interest), Number(row.low), signed(row.cap_diff), signed(row.cap_interest)]) : [],
    differentials_pence: work ? signed(work.diff) : null,
    interest_pence: work ? signed(work.interest) : null,
    cap_differentials_pence: work ? signed(work.cap_diff) : null,
    cap_interest_pence: work ? signed(work.cap_interest) : null,
    market_adjusted_apr_ten_millionths: work ? Number(work.adjusted_apr) : null,
    fifth_percentile_apr_basis_points: work ? Number(work.low_apr) : null,
    settlement: settled ? {
      date: iso(settled.date),
      instalments_before: Number(settled.before),
      paid_pence: Number(settled.paid),
      market_adjusted_pence: Number(settled.adjusted),
      fifth_percentile_pence: Number(settled.low),
      monthly_rates_millionths: [Number(settled.rate), Number(settled.adjusted_rate), Number(settled.low_rate)],
    } : null,
    total_payments_counted_pence: work ? figure(work.counted) : null,
    commission_interest_pence: figure(out.comm_interest),
    redress_limited_by: LIMITED_BY[Number(out.limit)],
    facts_not_used: ['actual_payments', 'settlement_payment', 'fee_paid_at_signing'].filter((name, i) => [out.actual_unused, out.settlement_unused, feeLeft][i]),
  };
};

export function assess(input) {
  only(input, FACTS, 'an agreement');
  // Each fact is read from the input once, here; everything below uses these copies, so an
  // input whose properties answer differently each time cannot pass a check with one value
  // and reach the module with another.
  const given = {};
  for (const key of FACTS) given[key] = input[key];
  for (const key of REQUIRED) if (given[key] === undefined) refuse(`${key} must be given`);
  const agree = date(given.agreement_date, 'agreement_date');
  const first = date(given.first_payment_date, 'first_payment_date');
  const redress = date(given.redress_date, 'redress_date');
  if (given.first_payment_date < given.agreement_date) refuse('first_payment_date is before agreement_date');
  if (given.redress_date < given.agreement_date) refuse('redress_date is before agreement_date');
  if (given.redress_date > LAST_REDRESS_DATE) refuse(`redress_date must be no later than ${LAST_REDRESS_DATE}: the scheme sets no interest rate for later years`);
  const n = given.term_months;
  if (!Number.isInteger(n) || n < 1 || n > 120) refuse('term_months must be a whole number from 1 to 120');
  const credit = pence(given.total_amount_of_credit_pence, 'total_amount_of_credit_pence', LARGEST_CREDIT);
  if (credit === 0) refuse('total_amount_of_credit_pence must be more than 0');
  const charge = pence(given.total_charge_for_credit_pence, 'total_charge_for_credit_pence', LARGEST_AMOUNT);
  const commission = pence(given.commission_pence, 'commission_pence', LARGEST_AMOUNT);
  const apr = given.apr_basis_points;
  if (!Number.isInteger(apr) || apr < 0 || apr > 10000) refuse('apr_basis_points must be a whole number from 0 to 10000 (100%)');
  // The charge for credit is what the APR is worked from, so a credit with no charge has none.
  if (charge === 0 && apr > 0) refuse('total_charge_for_credit_pence is 0 but apr_basis_points is above 0: a credit with no charge has an APR of 0');

  let dca = { $: 'NoDca' };
  if (given.discretionary_commission !== undefined) {
    const d = given.discretionary_commission;
    only(d, ['rate_basis_points', 'lowest_rate_basis_points'], 'discretionary_commission');
    const rate = d.rate_basis_points;
    const lowest = d.lowest_rate_basis_points;
    for (const [value, name] of [[rate, 'rate_basis_points'], [lowest, 'lowest_rate_basis_points']]) {
      if (!Number.isInteger(value) || value < 0 || value > 10000) refuse(`discretionary_commission.${name} must be a whole number from 0 to 10000`);
    }
    if (lowest > rate) refuse('discretionary_commission.lowest_rate_basis_points must be no more than rate_basis_points');
    if (lowest > apr) refuse('discretionary_commission.lowest_rate_basis_points must be no more than apr_basis_points');
    dca = { $: 'HasDca', rate, lowest };
  }
  const flag = key => (given[key] === undefined ? false : yesOrNo(given[key], key));
  const disclosed = [];
  if (given.adequately_disclosed !== undefined) {
    if (!Array.isArray(given.adequately_disclosed)) refuse('adequately_disclosed must be a list');
    if (given.adequately_disclosed.length > ARRANGEMENTS.length) refuse('adequately_disclosed may name each arrangement once');
    for (let i = 0; i < given.adequately_disclosed.length; i += 1) {
      const name = given.adequately_disclosed[i];
      if (!ARRANGEMENTS.includes(name)) refuse(`adequately_disclosed may list only ${ARRANGEMENTS.map(v => `"${v}"`).join(', ')}`);
      disclosed.push(name);
    }
    if (new Set(disclosed).size !== disclosed.length) refuse('adequately_disclosed may name each arrangement once');
  }
  const paid = given.total_payments_made_pence === undefined ? none
    : some(pence(given.total_payments_made_pence, 'total_payments_made_pence', LARGEST_AMOUNT));
  const used = readings(given.readings, READINGS, 'readings');
  const settings = readings(given.schedule_readings, SCHEDULE_READINGS, 'schedule_readings');
  const show = flag('show_working');
  const rows = given.payment_schedule === undefined ? null : scheduleRows(given.payment_schedule);
  const fee = given.fee_paid_at_signing_pence === undefined ? 0 : pence(given.fee_paid_at_signing_pence, 'fee_paid_at_signing_pence', LARGEST_CREDIT);
  if (fee >= credit) refuse('fee_paid_at_signing_pence must be less than total_amount_of_credit_pence');
  // Option 3's formula takes the amount borrowed, so with no schedule a fee is not used.
  const feeUsed = rows === null ? 0 : fee;
  const settlements = given.early_settlement === undefined ? [] : settlementEntries(given.early_settlement);
  checkSchedule(rows, settlements, settings, {
    agreement_date: given.agreement_date, first_payment_date: given.first_payment_date, redress_date: given.redress_date, term_months: n,
  }, first, { agreed: agree, first, firstText: given.first_payment_date, credit, apr, fee });
  // Whether the answer is worked payment by payment, and whether it says which settings it used.
  const stepped = rows !== null || settlements.length > 0 || show;
  const echoed = rows !== null || settlements.length > 0 || given.schedule_readings !== undefined;

  const facts = {
    $: 'Facts', agree, first, n, credit, tcc: charge, comm: commission, apr, dca,
    tied: flag('tied'), exc: flag('captive_or_white_label_exception_shown'), adapted: flag('adapted_vehicle'),
    d_dca: disclosed.includes('discretionary_commission'), d_high: disclosed.includes('high_commission'),
    d_tied: disclosed.includes('tied'), unfair_rebut: flag('unfairness_rebuttal_shown'), rebut: flag('loss_rebuttal_shown'), paid, redress,
  };
  const rd = {
    $: 'Readings', s1q: used.scheme_1 === 'quashed', liabq: used.liability_rules === 'quashed',
    redq: used.redress_rules === 'quashed', high55: used.high_commission === '55_and_26',
    every: used.commission_repayment_remedy === 'every_case', by_year: used.apr_adjustment === 'by_year',
    eight: used.compensatory_interest === 'eight_percent',
  };

  const out = stepped
    ? ask(() => model['scheduled'](facts, rd, toList((rows ?? []).map(rowFor)), toList(settlements.map(settleFor)), settingFor(settings, feeUsed), show))
    : null;
  if (out && out.bad.$ !== 'BadNone') refuse(REFUSALS[out.bad.$]);
  const ans = out ? out.ans : ask(() => model['assess'](facts, rd));
  const hy = ans.hy;
  const fig = hy.$ === 'HyFig';
  // Over a schedule the two monthly figures are the contract's, which it need not have.
  const monthly = () => (out ? (out.work.$ === 'Work' ? figure(out.work.monthly) : null) : (fig ? Number(hy.a) : null));
  const adjusted = () => (out ? (out.work.$ === 'Work' ? figure(out.work.other) : null) : (fig ? Number(hy.b) : null));
  const answer = {
    scheme: SCHEME[ans.scope.$],
    scheme_case: ans.scase,
    not_a_scheme_case_because: NOT_BECAUSE[ans.nc.$] === undefined ? null : (ans.scase ? null : NOT_BECAUSE[ans.nc.$]),
    high_commission: ans.info.high,
    very_high_commission: ans.info.very,
    relevant_arrangements: names(ans.info.rel),
    undisclosed_arrangements: names(ans.info.und),
    unfair_relationship: ans.info.unfair,
    loss: ans.info.loss,
    remedy: REMEDY[ans.remedy.$],
    commission_repayment_pence: figure(ans.c),
    minimal_cost_of_credit: hy.$ === 'HyMin',
    monthly_payment_pence: monthly(),
    market_adjusted_payment_pence: adjusted(),
    apr_adjustment_pence: fig ? Number(hy.d) : null,
    hybrid_formula_pence: fig ? Number(hy.h) : null,
    caps: fig ? {
      adjusted_commission_plus_interest_pence: Number(hy.cap1),
      adjusted_realised_cost_of_credit_pence: Number(hy.cap2),
      total_realised_cost_of_credit_pence: figure(hy.cap3),
    } : null,
    redress_pence: ans.res.$ === 'Pay' ? Number(ans.res.pence) : null,
    no_figure_because: ans.res.$ === 'NoFig' ? WHY[ans.res.why.$] : null,
    readings: used,
  };
  if (out) answer.payment_option = Number(out.option);
  if (echoed) answer.schedule_readings = settings;
  if (show) answer.working = working(out, fee > feeUsed);
  return answer;
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

// Run as a command only when node was asked to run this file, through a link too. A first
// argument that is not a file (as when the module is imported from `node -e`) means it was not.
if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  const runAsCommand = () => {
    try {
      return realpathSync(fileURLToPath(import.meta.url)) === realpathSync(process.argv[1]);
    } catch {
      return false;
    }
  };
  if (runAsCommand()) {
    if (process.argv[2]) {
      // The facts of each worked case as the library builds them: the file's defaults, then
      // the case, only the facts of an agreement, a fact given as null left out.
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      for (const example of file.cases) {
        const merged = { ...file.defaults, ...example };
        const facts = Object.fromEntries(Object.entries(merged).filter(([key, value]) => FACTS.includes(key) && value !== null));
        const got = assess(facts);
        console.log(`${got.scheme ?? 'no scheme'}\t${got.remedy ?? 'no remedy'}\tredress ${got.redress_pence ?? got.no_figure_because}\t${example.name ?? ''}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(facts => {
        try {
          return { answer: assess(facts) };
        } catch (error) {
          if (error instanceof RangeError) return { refused: error.message };
          throw error;
        }
      })));
    }
  }
}
