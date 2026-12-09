// Runs a claim through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Dates are written YYYY-MM-DD. A claim is
//   {payer: {service_user, individual, enterprise?, charity?}, payments: [...]}
// The payer, who holds the account paid from, is a service user or not, and an individual
// or not (both required). A payer that is an enterprise adds
//   enterprise: {persons_employed, annual_turnover_euro_cents, annual_balance_sheet_euro_cents}
// and a payer that is a charity adds
//   charity: {annual_income_pence}
// and each payment is
//   {made_on, through_faster_payments, executed_in_the_uk, authorised_by_the_payer, app_scam,
//    sending_account: {held_by_the_payer, held_in_the_uk, provided_by},
//    receiving_account: {controlled_by_the_payer, held_in_the_uk, provided_to_a_service_user, provided_by},
//    grounds_for_refusal?}
// provided_by is credit_union, municipal_bank, national_savings_bank or another_firm.
// grounds_for_refusal is what app_scam_reimbursement gave for a payment in scope. Give it
// for every payment in scope or for none.
// The answer is described in rule.json. Every yes or no in it comes from the module. This
// file checks what it is given, splits the sums of money the way the module takes them, and
// lays the module's answers out, and does no working.
import model from './app_scam_scope.mjs';

const refuse = text => {
  throw new RangeError(text);
};

// The largest whole number the built module takes: 2^48 - 1.
const LARGEST = 281474976710655;
// The most payments in one claim. The built module walks the list one call deep for each
// payment, and a much longer list would run out of call stack.
const MOST_PAYMENTS = 1000;
// One million euros in cents, and one million pounds in pence.
const MILLION = 100000000;

const whole = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number, 0 or more`);
  if (value > LARGEST) refuse(`${name} must be no more than ${LARGEST}`);
  return value;
};

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

// A real day of the calendar, written YYYY-MM-DD, from the year 0001. Nothing else is read
// as a date.
const date = (value, name) => {
  const parts = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(value) : null;
  if (!parts) refuse(`${name} must be a date written YYYY-MM-DD`);
  const [year, month, day] = parts.slice(1).map(Number);
  if (year === 0) refuse(`${name} is in the year 0000, which the calendar does not have: ${value}`);
  const real = new Date(Date.UTC(2000, month - 1, day));
  real.setUTCFullYear(year);
  if (real.getUTCFullYear() !== year || real.getUTCMonth() !== month - 1 || real.getUTCDate() !== day) {
    refuse(`${name} is not a day of the calendar: ${value}`);
  }
  return { $: 'Date', year, month, day };
};

const only = (object, names, what) => {
  if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
  for (const key of Object.keys(object)) {
    if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
  }
};

// Every fact the object must have is checked as it is read, so a missing one is named.
// Only the object's own facts are read, never one it would take from elsewhere.
const given = (object, names, what) => {
  for (const key of names) {
    if (!Object.hasOwn(object, key) || object[key] === undefined) refuse(`${key} must be given for ${what}`);
  }
};

// A list of at most `most` entries. Its length is checked before it is copied, so a huge
// list with gaps is refused at once. Array.from reads a gap as a missing entry, which is
// then refused.
const each = (value, name, most, things) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  if (value.length > most) refuse(`${name} must list no more than ${most} ${things}`);
  return Array.from(value);
};

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

// A sum split into whole millions and what is left over, as the module takes it.
const millions = v => ({ $: 'Millions', whole: Math.floor(v / MILLION), left_over: v % MILLION });
const NOTHING = { $: 'Millions', whole: 0, left_over: 0 };

const CLAIM = ['payer', 'payments'];
const PAYER = ['service_user', 'individual', 'enterprise', 'charity'];
const ENTERPRISE = ['persons_employed', 'annual_turnover_euro_cents', 'annual_balance_sheet_euro_cents'];
const CHARITY = ['annual_income_pence'];
const PAYMENT = [
  'made_on', 'through_faster_payments', 'executed_in_the_uk', 'authorised_by_the_payer', 'app_scam',
  'sending_account', 'receiving_account', 'grounds_for_refusal',
];
const SENDING = ['held_by_the_payer', 'held_in_the_uk', 'provided_by'];
const RECEIVING = ['controlled_by_the_payer', 'held_in_the_uk', 'provided_to_a_service_user', 'provided_by'];

const PROVIDERS = {
  credit_union: 'CreditUnion',
  municipal_bank: 'MunicipalBank',
  national_savings_bank: 'NationalSavingsBank',
  another_firm: 'AnotherFirm',
};

// The grounds app_scam_reimbursement gives, and the module's name for each.
const GROUNDS = {
  consumer_standard_of_caution: 'caution',
  party_to_the_fraud: 'party',
  claiming_dishonestly: 'dishonest',
  private_civil_dispute: 'dispute',
  unlawful_purpose: 'unlawful',
  reported_late: 'late',
};

const OUTCOMES = {
  NoPaymentInScope: 'no_payment_in_scope',
  InScope: 'in_scope',
  Rejected: 'rejected',
  IncludesReimbursable: 'includes_reimbursable_payments',
};

const provider = (value, name) => {
  if (typeof value !== 'string' || !Object.hasOwn(PROVIDERS, value)) {
    refuse(`${name} must be credit_union, municipal_bank, national_savings_bank or another_firm`);
  }
  return { $: PROVIDERS[value] };
};

const payerOf = input => {
  only(input, PAYER, 'the payer');
  given(input, ['service_user', 'individual'], 'the payer');
  const payer = {
    $: 'Payer',
    service_user: yesOrNo(input.service_user, 'payer.service_user'),
    individual: yesOrNo(input.individual, 'payer.individual'),
  };
  if (!Object.hasOwn(input, 'enterprise') || input.enterprise === undefined) {
    Object.assign(payer, { enterprise: false, persons: 0, turnover: NOTHING, balance_sheet: NOTHING });
  } else {
    only(input.enterprise, ENTERPRISE, 'an enterprise');
    given(input.enterprise, ENTERPRISE, 'an enterprise');
    Object.assign(payer, {
      enterprise: true,
      persons: whole(input.enterprise.persons_employed, 'payer.enterprise.persons_employed'),
      turnover: millions(whole(input.enterprise.annual_turnover_euro_cents, 'payer.enterprise.annual_turnover_euro_cents')),
      balance_sheet: millions(whole(input.enterprise.annual_balance_sheet_euro_cents, 'payer.enterprise.annual_balance_sheet_euro_cents')),
    });
  }
  if (!Object.hasOwn(input, 'charity') || input.charity === undefined) {
    Object.assign(payer, { charity: false, income: NOTHING });
  } else {
    only(input.charity, CHARITY, 'a charity');
    given(input.charity, CHARITY, 'a charity');
    Object.assign(payer, {
      charity: true,
      income: millions(whole(input.charity.annual_income_pence, 'payer.charity.annual_income_pence')),
    });
  }
  return payer;
};

const NO_GROUNDS = { $: 'Grounds', caution: false, party: false, dishonest: false, dispute: false, unlawful: false, late: false };

// The grounds of one payment as the module takes them, from the list the reimbursement
// rule gave. That rule gives at most seven: the six here and before_7_october_2024.
const groundsOf = (value, name) => {
  const names = each(value, name, Object.keys(GROUNDS).length + 1, 'grounds');
  const grounds = { ...NO_GROUNDS };
  const seen = [];
  names.forEach((ground, i) => {
    if (typeof ground !== 'string') refuse(`${name}[${i}] must be the name of a ground, written as a string`);
    if (ground === 'before_7_october_2024') {
      refuse(`${name}[${i}] is before_7_october_2024: a payment given to app_scam_reimbursement is in scope, and so made on or after 7 October 2024, so that rule cannot have found before_7_october_2024 for it`);
    }
    if (!Object.hasOwn(GROUNDS, ground)) {
      refuse(`${name}[${i}] is ${JSON.stringify(ground)}, which is not a ground app_scam_reimbursement gives: use ${Object.keys(GROUNDS).join(', ')}`);
    }
    if (seen.includes(ground)) refuse(`${name} names ${ground} twice`);
    seen.push(ground);
    grounds[GROUNDS[ground]] = true;
  });
  return grounds;
};

const paymentOf = (p, at) => {
  only(p, PAYMENT, 'a payment');
  given(p, PAYMENT.filter(key => key !== 'grounds_for_refusal'), `${at}`);
  const made = date(p.made_on, `${at}.made_on`);
  const fps = yesOrNo(p.through_faster_payments, `${at}.through_faster_payments`);
  const inUk = yesOrNo(p.executed_in_the_uk, `${at}.executed_in_the_uk`);
  const authorised = yesOrNo(p.authorised_by_the_payer, `${at}.authorised_by_the_payer`);
  const scam = yesOrNo(p.app_scam, `${at}.app_scam`);
  only(p.sending_account, SENDING, 'a sending account');
  given(p.sending_account, SENDING, `${at}.sending_account`);
  const s = p.sending_account;
  const sending = {
    $: 'Sending',
    holder: yesOrNo(s.held_by_the_payer, `${at}.sending_account.held_by_the_payer`),
    uk: yesOrNo(s.held_in_the_uk, `${at}.sending_account.held_in_the_uk`),
    provider: provider(s.provided_by, `${at}.sending_account.provided_by`),
  };
  only(p.receiving_account, RECEIVING, 'a receiving account');
  given(p.receiving_account, RECEIVING, `${at}.receiving_account`);
  const r = p.receiving_account;
  const receiving = {
    $: 'Receiving',
    controlled: yesOrNo(r.controlled_by_the_payer, `${at}.receiving_account.controlled_by_the_payer`),
    uk: yesOrNo(r.held_in_the_uk, `${at}.receiving_account.held_in_the_uk`),
    service_user: yesOrNo(r.provided_to_a_service_user, `${at}.receiving_account.provided_to_a_service_user`),
    provider: provider(r.provided_by, `${at}.receiving_account.provided_by`),
  };
  // The grounds are read later, once the payment is known to be in scope.
  return { $: 'Payment', made, fps, in_uk: inUk, authorised, scam, sending, receiving, grounds: NO_GROUNDS };
};

// The names of the fields of a module record that are true, in the module's order.
const trueNames = record => Object.keys(record).filter(name => name !== '$' && record[name] === true);

export function assess(input) {
  only(input, CLAIM, 'a claim');
  given(input, CLAIM, 'a claim');
  const payer = payerOf(input.payer);
  const consumer = model['consumer'](payer);

  const entries = each(input.payments, 'payments', MOST_PAYMENTS, 'payments');
  if (entries.length === 0) refuse('payments must list at least one payment');
  const payments = entries.map((p, i) => paymentOf(p, `payments[${i}]`));

  // Grounds belong to a payment in scope, and are given for every one of them or none.
  // Each payment's grounds are read once, here, and must be a list.
  const givenGrounds = entries.map(p => (Object.hasOwn(p, 'grounds_for_refusal') ? p.grounds_for_refusal : undefined));
  const withGrounds = givenGrounds.map(g => g !== undefined);
  withGrounds.forEach((has, i) => {
    if (has && !Array.isArray(givenGrounds[i])) refuse(`payments[${i}].grounds_for_refusal must be a list`);
  });
  const inScope = payments.map(p => model['in_scope'](consumer, p));
  withGrounds.forEach((has, i) => {
    if (has && !inScope[i]) {
      refuse(`payments[${i}].grounds_for_refusal is given for a payment that is not in scope: app_scam_reimbursement should be given only the payments in scope`);
    }
  });
  const assessed = withGrounds.some(Boolean);
  if (assessed && inScope.some((yes, i) => yes && !withGrounds[i])) {
    refuse('grounds_for_refusal is given for some payments in scope but not all: give grounds_for_refusal for every payment in scope or for none');
  }
  // Only now, with every payment that has grounds known to be in scope, are they read.
  payments.forEach((p, i) => {
    if (withGrounds[i]) p.grounds = groundsOf(givenGrounds[i], `payments[${i}].grounds_for_refusal`);
  });

  const claim = list(payments);
  return {
    payer_is_a_consumer: consumer,
    payments: payments.map((p, i) => {
      const answer = {
        in_scope: inScope[i],
        outside_scope_because: trueNames(model['tests'](consumer, p)),
      };
      if (assessed) answer.reimbursable = model['reimbursable'](consumer, assessed, p);
      answer.cdrs_reason_codes = trueNames(model['codes'](consumer, p));
      return answer;
    }),
    claim: OUTCOMES[model['outcome'](consumer, assessed, claim).$],
    cdrs_reason_codes: trueNames(model['claim_codes'](consumer, assessed, claim)),
  };
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

// The command-line part. A browser has no process, so it never enters it. Run as a command
// only when this file is the one node was asked to run: both paths are resolved, so a link
// to this file runs it too, and a first argument that is not a file (as when the module is
// imported from `node -e`) means it was not.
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
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      const keep = facts => Object.fromEntries(Object.entries(facts).filter(([key]) => CLAIM.includes(key)));
      for (const example of file.cases) {
        const got = assess(keep({ ...file.defaults, ...example }));
        console.log(`${got.claim}\t${got.cdrs_reason_codes.join(' ') || 'no codes'}\t${example.name}`);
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
