// Runs one purchase through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// The facts are described in rule.json. Dates are written YYYY-MM-DD and money is whole
// pence. Every yes or no in the answer comes from the module. This file checks what it is
// given, splits each sum into thousands of pounds, pounds and pence, names the module's
// grounds and does no working of its own.
import model from './section_75_cca.mjs';

const refuse = text => {
  throw new RangeError(text);
};

const LAST = '2199-12-31';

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
  if (value < '1900-01-01' || value > LAST) refuse(`${name} must be from 1900-01-01 to ${LAST}`);
  return { $: 'Date', year, month, day };
};

// A plain object, as JSON gives it: not a list, a date or a map, and with nothing inherited
// that could be read as a fact.
const plain = value => {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return false;
  const parent = Object.getPrototypeOf(value);
  // The parent of a plain object is nothing, or the Object prototype of whatever realm made it.
  return parent === null || (Object.getPrototypeOf(parent) === null && Object.hasOwn(parent, 'hasOwnProperty'));
};

const only = (object, names, what) => {
  if (!plain(object)) refuse(`${what} must be an object`);
  for (const key of Object.keys(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
};

// A yes or no that must be given.
const yesNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

// A yes or no that may be left out, and is then no. Null is not a way of leaving it out.
const optional = (value, name) => (value === undefined ? false : yesNo(value, name));

const oneOf = (value, name, names) => {
  if (typeof value !== 'string' || !Object.hasOwn(names, value)) {
    refuse(`${name} must be one of ${Object.keys(names).join(', ')}`);
  }
  return { $: names[value] };
};

// The largest sum taken, in pence: far above any price, and well inside the exact integers.
const MOST_PENCE = 100_000_000_000_000;

const pence = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0 || value > MOST_PENCE) {
    refuse(`${name} must be a whole number of pence from 0 to ${MOST_PENCE}`);
  }
  return value + 0; // so that a negative nought is answered as nought
};

// A sum as the module takes it: whole thousands of pounds, pounds left over, pence left over.
const sum = value => ({
  $: 'Sum',
  thousands: Math.floor(value / 100_000),
  pounds: Math.floor((value % 100_000) / 100),
  pence: value % 100,
});

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });
const unlist = xs => {
  const out = [];
  for (let node = xs; node.$ === 'Con'; node = node.tail) out.push(node.head);
  return out;
};

const USES = {
  buys_from_the_lender: 'CreditorSells',
  pays_a_supplier: 'PaysSupplier',
  free_to_spend: 'FreeToUse',
  refinances_a_debt: 'Refinances',
};
const ARRANGEMENTS = { made_before: 'MadeBefore', expected: 'Expected', none: 'NoArrangements' };
const LIMBS = { TwelveA: 'a', TwelveB: 'b', TwelveC: 'c', OutsideTwelve: 'none' };
const ROUTES = {
  Both: 'section_75_and_section_75a',
  OnlySeventyFive: 'section_75',
  OnlySeventyFiveA: 'section_75a',
  Neither: 'neither',
};

// The module's grounds, each with the name the answer gives it.
const GROUNDS = [
  ['not_regulated', 'agreement_not_regulated'],
  ['outside_12_b_or_c', 'agreement_outside_section_12_b_and_c'],
  ['non_commercial', 'non_commercial_agreement'],
  ['charge_card', 'repaid_in_one_payment_each_period'],
  ['no_claim', 'no_misrepresentation_or_breach'],
  ['not_financed', 'credit_did_not_finance_the_transaction'],
];
const GROUNDS_A = [
  ['not_regulated', 'agreement_not_regulated'],
  ['made_too_early', 'agreement_made_before_section_75a_applied'],
  ['not_a_linked_agreement', 'not_a_linked_credit_agreement'],
  ['secured_on_land', 'secured_on_land'],
  ['value_30000_or_less', 'cash_value_30000_pounds_or_less'],
  ['credit_over_60260', 'credit_over_60260_pounds'],
  ['business', 'business_borrowing'],
  ['no_breach', 'no_breach_of_contract'],
  ['not_financed', 'credit_did_not_finance_the_transaction'],
  ['supplier_not_pursued', 'supplier_not_pursued_enough'],
];
const named = (grounds, table) => table.filter(([key]) => grounds[key]).map(([, name]) => name);

// A fixed sentence: the rule decides nothing about a card scheme's chargeback.
export const CHARGEBACK = 'A chargeback, if one is open, is a matter for the card scheme\'s own rules. This rule does not decide it.';

// Added where the lender is the seller (section 12(a)), so that "neither" is not read as
// leaving no claim against the lender.
export const LENDER_SELLS = 'The lender is itself the seller under this agreement, so a claim about what it sold is made against the lender directly. This rule does not decide that claim.';

const FACTS = ['agreement', 'transaction', 'items', 'linked_credit'];
const AGREEMENT = [
  'made_on', 'regulated', 'credit_use', 'arrangements_with_the_supplier',
  'arrangements_only_pay_suppliers_generally', 'arrangements_only_move_money_from_a_current_account',
  'lender_knew_what_the_credit_was_for', 'non_commercial', 'secured_on_land', 'running_account',
  'repayment_by_periods', 'applied_early_under_regulation_101_or_101a',
];
const PERIODS = ['longest_period_months', 'must_clear_each_period_in_one_payment'];
const TRANSACTION = [
  'paid_with_this_credit', 'misrepresentation', 'breach_of_contract', 'exceeded_credit_limit_or_broke_a_term',
];
const LINKED = [
  'finances_only_this_supply', 'supplier_helped_arrange_the_credit', 'agreement_names_the_goods_or_service',
  'cash_value_pence', 'amount_of_credit_pence', 'for_renovating_residential_property', 'other_security_given',
  'mainly_for_business',
  'supplier',
];
const SUPPLIER = [
  'cannot_be_traced', 'contacted_but_no_response', 'insolvent', 'reasonable_steps_taken',
  'satisfaction_obtained', 'settlement_accepted',
];

const settlementOf = input => {
  const running = yesNo(input.running_account, 'agreement.running_account');
  const periods = input.repayment_by_periods;
  const unreached = { $: 'Settlement', running, periodic: false, months: 0, one_payment: false };
  if (periods === undefined) {
    // Section 75(3)(c) can shut a running account out, so for one the question is not skipped.
    if (running) {
      refuse('agreement.repayment_by_periods is needed where running_account is true: say whether each period must be cleared in one payment (section 75(3)(c)); where there are no such periods, give {"must_clear_each_period_in_one_payment": false}');
    }
    return unreached;
  }
  only(periods, PERIODS, 'agreement.repayment_by_periods');
  const one = yesNo(periods.must_clear_each_period_in_one_payment, 'agreement.repayment_by_periods.must_clear_each_period_in_one_payment');
  const months = periods.longest_period_months;
  // How long the periods are matters only where each must be cleared in one payment.
  if (months === undefined && !one) return unreached;
  if (!Number.isSafeInteger(months) || months < 1 || months > 1200) {
    refuse('agreement.repayment_by_periods.longest_period_months must be a whole number of months from 1 to 1200');
  }
  return { $: 'Settlement', running, periodic: true, months, one_payment: one };
};

const linkedOf = input => {
  only(input, LINKED, 'linked_credit');
  const exclusive = yesNo(input.finances_only_this_supply, 'linked_credit.finances_only_this_supply');
  // Needed where the credit serves only this supply, and checked whenever it is given.
  const fact = (key, check) =>
    exclusive || input[key] !== undefined ? check(input[key], `linked_credit.${key}`) : undefined;
  const pursuit = fact('supplier', (supplier, name) => {
    only(supplier, SUPPLIER, name);
    return SUPPLIER.map(key => optional(supplier[key], `${name}.${key}`));
  });
  const services = fact('supplier_helped_arrange_the_credit', yesNo);
  const specified = fact('agreement_names_the_goods_or_service', yesNo);
  const value = fact('cash_value_pence', pence);
  const credit = fact('amount_of_credit_pence', pence);
  const renovation = {
    $: 'Works',
    for_renovation: optional(input.for_renovating_residential_property, 'linked_credit.for_renovating_residential_property'),
    other_security: optional(input.other_security_given, 'linked_credit.other_security_given'),
  };
  const business = fact('mainly_for_business', yesNo);
  if (!exclusive) return { $: 'NotExclusively' };
  // Left out, this would be read in the borrower's favour, so it is not skipped.
  if (renovation.for_renovation && input.other_security_given === undefined) {
    refuse('linked_credit.other_security_given must be true or false where the loan is for renovating a home: the exception needs an unsecured agreement (section 189)');
  }
  const [untraced, no_response, insolvent, steps, satisfied, settled] = pursuit;
  return {
    $: 'Exclusively',
    supplier_services: services,
    specified,
    value: sum(value),
    credit: sum(credit),
    renovation,
    business,
    pursuit: { $: 'Pursuit', untraced, no_response, insolvent, steps, satisfied, settled },
  };
};

export function assess(input) {
  only(input, FACTS, 'a purchase');
  const a = input.agreement;
  only(a, AGREEMENT, 'agreement');
  const made = date(a.made_on, 'agreement.made_on');
  if (!model['answerable'](made)) {
    refuse('agreement.made_on is before 1985-05-20, the day the later of today\'s two price limits came into force: this rule does not answer earlier agreements');
  }
  const agreement = {
    $: 'Agreement',
    made,
    regulated: yesNo(a.regulated, 'agreement.regulated'),
    non_commercial: optional(a.non_commercial, 'agreement.non_commercial'),
    secured: optional(a.secured_on_land, 'agreement.secured_on_land'),
    early: optional(a.applied_early_under_regulation_101_or_101a, 'agreement.applied_early_under_regulation_101_or_101a'),
  };
  if (agreement.early && !model['applied_early'](made, true)) {
    refuse('agreement.applied_early_under_regulation_101_or_101a can be true only for an agreement made from 2010-04-30 to 2011-01-31');
  }
  const use = oneOf(a.credit_use, 'agreement.credit_use', USES);
  if (use.$ === 'FreeToUse' && a.lender_knew_what_the_credit_was_for === undefined) {
    refuse('agreement.lender_knew_what_the_credit_was_for must be true or false where credit_use is free_to_spend (section 12(c))');
  }
  const chain = {
    $: 'Chain',
    use,
    arrangements: oneOf(a.arrangements_with_the_supplier, 'agreement.arrangements_with_the_supplier', ARRANGEMENTS),
    general_payments: optional(a.arrangements_only_pay_suppliers_generally, 'agreement.arrangements_only_pay_suppliers_generally'),
    current_account: optional(a.arrangements_only_move_money_from_a_current_account, 'agreement.arrangements_only_move_money_from_a_current_account'),
    knew: optional(a.lender_knew_what_the_credit_was_for, 'agreement.lender_knew_what_the_credit_was_for'),
  };
  const settlement = settlementOf(a);

  const t = input.transaction;
  only(t, TRANSACTION, 'transaction');
  const claim = {
    $: 'Claim',
    misrepresentation: yesNo(t.misrepresentation, 'transaction.misrepresentation'),
    breach: yesNo(t.breach_of_contract, 'transaction.breach_of_contract'),
    financed: yesNo(t.paid_with_this_credit, 'transaction.paid_with_this_credit'),
    over_limit: optional(t.exceeded_credit_limit_or_broke_a_term, 'transaction.exceeded_credit_limit_or_broke_a_term'),
  };

  if (!Array.isArray(input.items) || input.items.length < 1 || input.items.length > 100) {
    refuse('items must be a list of 1 to 100 items');
  }
  const prices = Array.from(input.items).map((item, i) => {
    only(item, ['cash_price_pence'], `items[${i}]`);
    return pence(item.cash_price_pence, `items[${i}].cash_price_pence`);
  });
  const sums = list(prices.map(sum));
  const linked = linkedOf(input.linked_credit);
  if (linked.$ === 'Exclusively' && a.secured_on_land === undefined) {
    refuse('agreement.secured_on_land must be true or false where finances_only_this_supply is true (section 75A(8))');
  }

  const grounds = model['grounds'](agreement, chain, settlement, claim);
  const covered = unlist(model['each_covered'](grounds, sums));
  const any = model['any_covered'](grounds, sums);
  const groundsA = model['grounds_a'](agreement, chain, claim, linked);
  const open = model['none_a'](groundsA);

  const within = LIMBS[model['limb_of'](chain).$];

  return {
    route: ROUTES[model['route_of'](agreement, chain, settlement, claim, sums, linked).$],
    agreement_within_section_12: within,
    ...(within === 'a' ? { lender_as_seller: LENDER_SELLS } : {}),
    section_75: {
      creditor_jointly_and_severally_liable: any,
      not_reached_because: named(grounds, GROUNDS),
      items: prices.map((price, i) => ({
        cash_price_pence: price,
        covered: covered[i],
        price_outside_the_limits_because: [
          ...(model['too_cheap'](sum(price)) ? ['cash_price_100_pounds_or_less'] : []),
          ...(model['too_dear'](sum(price)) ? ['cash_price_over_30000_pounds'] : []),
        ],
      })),
    },
    section_75a: {
      claim_may_be_pursued_against_the_creditor: open,
      not_because: named(groundsA, GROUNDS_A),
    },
    chargeback: CHARGEBACK,
  };
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  const real = path => {
    try {
      return realpathSync(path);
    } catch {
      return null; // imported by something whose first argument is not a file
    }
  };
  const self = real(fileURLToPath(import.meta.url));
  if (self !== null && self === real(process.argv[1])) {
    if (process.argv[2]) {
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      const keep = facts => Object.fromEntries(Object.entries(facts).filter(([key]) => FACTS.includes(key)));
      for (const example of file.cases) {
        const got = assess(keep({ ...file.defaults, ...example }));
        const items = got.section_75.items.map(i => (i.covered ? 'yes' : 'no')).join(',');
        console.log(`${got.route}\titems ${items}\t${example.name}`);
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
