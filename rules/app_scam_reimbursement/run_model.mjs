// Runs a claim through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Money is whole pence and dates are written YYYY-MM-DD. A claim is
//   {reported_on, payments: [...], excess_chosen_pence,
//    maximum_reimbursement_pence, maximum_excess_pence}
// and each payment is
//   {made_on, amount_pence, receiving_firm,
//    gross_negligence_shown, victim_party_to_fraud, claiming_dishonestly,
//    private_civil_dispute, unlawful_purpose,
//    vulnerable_when_made, vulnerability_material_impact, vulnerability_affected_ability}
// receiving_firm is any label that tells the receiving firms apart. The eight yes-or-no
// facts are what the sending firm found about that payment; the rule does not work them
// out. A firm testing its own figures may add what it used:
//   paid_to_victim_pence, and
//   claimed_from_receiving_firms_pence: [{receiving_firm, claimed_pence}, ...]
// The answer is described in rule.json. Every figure and every yes or no in it comes from
// the module. This file checks what it is given, gives each receiving firm a number in the
// order the firms first appear, and lays the module's answers out, and does no working.
import model from './app_scam_reimbursement.mjs';

const refuse = text => {
  throw new RangeError(text);
};

const whole = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number of pence, 0 or more`);
  return value;
};

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') refuse(`${name} must be true or false`);
  return value;
};

// A real day of the calendar, written YYYY-MM-DD. Nothing else is read as a date.
const date = (value, name) => {
  const parts = typeof value === 'string' ? /^(\d{4})-(\d{2})-(\d{2})$/.exec(value) : null;
  if (!parts) refuse(`${name} must be a date written YYYY-MM-DD`);
  const [year, month, day] = parts.slice(1).map(Number);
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

// Array.from reads a gap in a list as a missing entry, which is then refused.
const each = (value, name) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  return Array.from(value);
};

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

const array = xs => {
  const out = [];
  for (let node = xs; node.$ === 'Con'; node = node.tail) out.push(node.head);
  return out;
};

const CLAIM = [
  'reported_on', 'payments', 'excess_chosen_pence', 'maximum_reimbursement_pence', 'maximum_excess_pence',
  'paid_to_victim_pence', 'claimed_from_receiving_firms_pence',
];

const FOUND = [
  ['negligent', 'gross_negligence_shown'],
  ['party', 'victim_party_to_fraud'],
  ['dishonest', 'claiming_dishonestly'],
  ['dispute', 'private_civil_dispute'],
  ['unlawful', 'unlawful_purpose'],
  ['vulnerable', 'vulnerable_when_made'],
  ['impact', 'vulnerability_material_impact'],
  ['affected', 'vulnerability_affected_ability'],
];

const PAYMENT = ['made_on', 'amount_pence', 'receiving_firm', ...FOUND.map(([, name]) => name)];

// Above this many pence of reimbursable payments, a claim spread over several receiving
// firms may be too large for the module's whole numbers.
const ALWAYS_ANSWERED_PENCE = 56294995342131;

export function assess(input) {
  try {
    return worked(input);
  } catch (error) {
    // The module throws a string when a number outgrows the whole numbers it can hold exactly.
    if (typeof error === 'string') {
      refuse('this claim is too large for this rule to work out to the penny, so it gives no answer. '
        + `Every claim whose reimbursable payments come to £${(ALWAYS_ANSWERED_PENCE / 100).toLocaleString('en-GB', { minimumFractionDigits: 2 })} or less is answered.`);
    }
    throw error;
  }
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

// A worked example may write the findings that are the same for all its payments once, as
// `payment_defaults`. This writes them out on every payment.
export function expand(example) {
  const { payment_defaults: defaults, ...rest } = example;
  if (!defaults || !Array.isArray(rest.payments)) return rest;
  return { ...rest, payments: rest.payments.map(p => ({ ...defaults, ...p })) };
}

function worked(input) {
  only(input, CLAIM, 'a claim');
  const reported = date(input.reported_on, 'reported_on');
  const maximum = whole(input.maximum_reimbursement_pence, 'maximum_reimbursement_pence');
  const maximumExcess = whole(input.maximum_excess_pence, 'maximum_excess_pence');
  const chosen = whole(input.excess_chosen_pence, 'excess_chosen_pence');

  const given = each(input.payments, 'payments');
  if (given.length === 0) refuse('payments must list at least one payment (rule 3.4)');
  const firms = [];
  const payments = list(given.map((p, i) => {
    const at = `payments[${i}]`;
    only(p, PAYMENT, 'a payment');
    if (typeof p.receiving_firm !== 'string' || p.receiving_firm.trim() === '') {
      refuse(`${at}.receiving_firm must be a label for the receiving firm`);
    }
    if (!firms.includes(p.receiving_firm)) firms.push(p.receiving_firm);
    const found = { $: 'Found' };
    for (const [field, name] of FOUND) found[field] = yesOrNo(p[name], `${at}.${name}`);
    // "This had a material impact" and "vulnerability affected" say something about a
    // vulnerability, so they cannot be true of a victim who was not vulnerable.
    if (!found.vulnerable && (found.impact || found.affected)) {
      refuse(`${at}: vulnerability cannot have had an effect when vulnerable_when_made is false`);
    }
    const made = date(p.made_on, `${at}.made_on`);
    // A claim reports payments already made (rule 3.4), so a report dated before one of
    // its payments is a mistake in the dates and is not answered.
    if (input.reported_on < p.made_on) refuse(`reported_on is before ${at}.made_on: a claim reports payments already made`);
    return {
      $: 'Payment',
      made,
      pence: whole(p.amount_pence, `${at}.amount_pence`),
      firm: firms.indexOf(p.receiving_firm),
      found,
    };
  }));

  const barred = model['barred'](payments);
  const grounds = array(model['payment_grounds'](reported, payments));
  const reimbursable = array(model['payments_reimbursable'](reported, payments));
  const sent = array(model['sent'](reported, payments));
  const owed = array(model['firms_owe'](reported, payments, maximum, maximumExcess));
  const required = model['to_victim'](reported, payments, maximum, maximumExcess, chosen);

  const answer = {
    claim_reported_in_time: model['in_time'](reported, payments),
    caution_exception_lifted: model['lifted'](payments),
    excess_barred: barred,
    payments: reimbursable.map((yes, i) => ({
      reimbursable: yes,
      grounds_for_refusal: Object.keys(grounds[i]).filter(name => name !== '$' && grounds[i][name]),
    })),
    claimed_pence: model['claimed'](payments),
    not_reimbursable_pence: model['not_reimbursable'](reported, payments),
    reimbursable_pence: model['value'](reported, payments),
    required_reimbursement_pence: required,
    excess_allowed_pence: model['excess_allowed'](barred, maximumExcess, chosen),
    excess_not_allowed_pence: model['excess_refused'](barred, maximumExcess, chosen),
    excess_above_the_maximum_excess: model['excess_over_the_limit'](barred, maximumExcess, chosen),
    excess_entered_where_none_is_allowed: model['excess_where_barred'](barred, chosen),
    excess_taken_pence: model['excess_taken'](reported, payments, maximum, maximumExcess, chosen),
    above_maximum_pence: model['over_maximum'](reported, payments, maximum),
    receiving_firms: firms.map((name, i) => ({
      receiving_firm: name,
      reimbursable_sent_pence: sent[i],
      owes_pence: owed[i],
    })),
    receiving_firms_owe_total_pence: model['firms_owe_in_all'](reported, payments, maximum, maximumExcess),
    sending_firm_bears_pence: model['sending_firm_bears'](reported, payments, maximum, maximumExcess, chosen),
  };

  const beside = (actual, ruled) => ({
    agrees: model['agrees'](actual, ruled),
    more_pence: model['more_than'](actual, ruled),
    less_pence: model['less_than'](actual, ruled),
  });
  if (input.paid_to_victim_pence !== undefined) {
    answer.paid_to_victim = beside(whole(input.paid_to_victim_pence, 'paid_to_victim_pence'), required);
  }
  if (input.claimed_from_receiving_firms_pence !== undefined) {
    const claims = each(input.claimed_from_receiving_firms_pence, 'claimed_from_receiving_firms_pence');
    const named = claims.map((c, i) => {
      only(c, ['receiving_firm', 'claimed_pence'], 'a sum claimed from a receiving firm');
      if (!firms.includes(c.receiving_firm)) {
        refuse(`claimed_from_receiving_firms_pence[${i}].receiving_firm is not a receiving firm of this claim`);
      }
      whole(c.claimed_pence, `claimed_from_receiving_firms_pence[${i}].claimed_pence`);
      return c.receiving_firm;
    });
    // One entry for each receiving firm of the claim: a firm left out is not read as nothing claimed.
    if (named.length !== firms.length || firms.some(name => named.filter(n => n === name).length !== 1)) {
      refuse('claimed_from_receiving_firms_pence must name each receiving firm of the claim once');
    }
    answer.claimed_from_receiving_firms = firms.map((name, i) => ({
      receiving_firm: name,
      ...beside(claims[named.indexOf(name)].claimed_pence, owed[i]),
    }));
  }
  return answer;
}

const pounds = pence => `£${(pence / 100).toFixed(2)}`;

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
    if (process.argv[2]) {
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      const keep = facts => Object.fromEntries(Object.entries(facts).filter(([key]) => CLAIM.includes(key)));
      for (const example of file.cases) {
        const got = assess(keep(expand({ ...file.defaults, ...example })));
        const owe = got.receiving_firms.map(f => `${f.receiving_firm} ${pounds(f.owes_pence)}`).join(', ');
        const counted = got.payments.filter(p => p.reimbursable).length;
        console.log(`${counted} of ${got.payments.length} reimbursable\tpay ${pounds(got.required_reimbursement_pence)}\treceiving: ${owe}\t${example.name}`);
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
