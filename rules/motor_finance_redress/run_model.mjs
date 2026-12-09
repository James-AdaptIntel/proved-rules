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
//    readings: {...}}
// The first eight are required. The answer is described in rule.json. Every figure and
// every yes or no in it comes from the module. This file checks what it is given, turns
// dates into the module's Date, fills in defaults, and lays the module's answer out. It
// does no working on any figure.
import model from './motor_finance_redress.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The largest amounts the built module takes (it works in whole numbers up to 2^48 - 1):
// the credit up to 2^31 - 1 pence, the other amounts up to 2^36 - 1.
const LARGEST_CREDIT = 2147483647;
const LARGEST_AMOUNT = 68719476735;
const LAST_REDRESS_DATE = '2028-12-31';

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
  'adapted_vehicle', 'adequately_disclosed', 'unfairness_rebuttal_shown', 'loss_rebuttal_shown', 'total_payments_made_pence', 'readings'];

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
const ARRANGEMENTS = ['discretionary_commission', 'high_commission', 'tied'];

const readings = input => {
  const given = input === undefined ? {} : input;
  only(given, Object.keys(READINGS), 'readings');
  const used = {};
  for (const [key, values] of Object.entries(READINGS)) {
    const value = given[key];
    used[key] = value === undefined ? values[0] : value;
    if (!values.includes(used[key])) refuse(`readings.${key} must be one of ${values.map(v => `"${v}"`).join(', ')}`);
  }
  return used;
};

const none = { $: 'Nope' };
const some = value => ({ $: 'Has', value });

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
const REMEDY = { NoRemedy: null, CommissionRepayment: 'commission_repayment', Hybrid: 'hybrid' };

const names = rel => ARRANGEMENTS.filter((name, i) => [rel.dca, rel.high, rel.tied][i]);
const figure = opt => (opt.$ === 'Has' ? Number(opt.value) : null);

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
  if (given.adequately_disclosed !== undefined && !Array.isArray(given.adequately_disclosed)) refuse('adequately_disclosed must be a list');
  const disclosed = given.adequately_disclosed === undefined ? [] : Array.from(given.adequately_disclosed);
  for (const name of disclosed) if (!ARRANGEMENTS.includes(name)) refuse(`adequately_disclosed may list only ${ARRANGEMENTS.map(v => `"${v}"`).join(', ')}`);
  if (new Set(disclosed).size !== disclosed.length) refuse('adequately_disclosed may name each arrangement once');
  const paid = given.total_payments_made_pence === undefined ? none
    : some(pence(given.total_payments_made_pence, 'total_payments_made_pence', LARGEST_AMOUNT));
  const used = readings(given.readings);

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

  let ans;
  try {
    ans = model['assess'](facts, rd);
  } catch (error) {
    // The module throws a string when a number outgrows the whole numbers it can hold exactly.
    if (typeof error === 'string') refuse('these figures are too large for this rule to work out to the penny, so it gives no answer');
    throw error;
  }
  const hy = ans.hy;
  const fig = hy.$ === 'HyFig';
  return {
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
    monthly_payment_pence: fig ? Number(hy.a) : null,
    market_adjusted_payment_pence: fig ? Number(hy.b) : null,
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
