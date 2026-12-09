// Runs a claim through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Money is whole pence. A claim is
//   {maximum_reimbursement_pence, maximum_excess_pence, excess_chosen_pence,
//    sent_to_receiving_firms_pence: [...],
//    vulnerable, gross_negligence_shown, victim_party_to_fraud_or_dishonest,
//    private_civil_dispute, unlawful_purpose, reported_late}
// sent_to_receiving_firms_pence has one entry for each receiving firm: the total of the
// claim's scam payments sent to that firm. The six yes-or-no facts are what the sending
// firm found when it assessed the claim; the rule does not work them out.
// The answer is
//   {reimbursable, grounds_for_refusal: [...], loss_pence, required_reimbursement_pence,
//    excess_taken_pence, above_maximum_pence, receiving_firms_owe_pence: [...],
//    receiving_firms_owe_total_pence, sending_firm_bears_pence}
// receiving_firms_owe_pence is in the order the firms were given. Every figure comes from
// the module. This file checks what it is given, gives the grounds for refusal their names
// and adds the list of what the firms owe to a total, and does no other working.
import model from './app_scam_reimbursement.mjs';

const whole = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0) {
    throw new RangeError(`${name} must be a whole number of pence, 0 or more`);
  }
  return value;
};

const yesOrNo = (value, name) => {
  if (typeof value !== 'boolean') throw new RangeError(`${name} must be true or false`);
  return value;
};

const list = xs => xs.reduceRight((tail, head) => ({ $: 'Con', head, tail }), { $: 'Nil' });

const array = xs => {
  const out = [];
  for (let node = xs; node.$ === 'Con'; node = node.tail) out.push(node.head);
  return out;
};

// The names the answer gives to the grounds of rule 3.11, in the rule's own order. Rule 3.11
// lists six; (2) and (3), the victim party to the fraud and the claim made fraudulently or
// dishonestly, are one fact here.
const GROUNDS = [
  ['consumer_standard_of_caution', f => model['caution_exception'](f.negligent, f.vulnerable)],
  ['victim_party_to_fraud_or_dishonest', f => f.fraud],
  ['private_civil_dispute', f => f.dispute],
  ['unlawful_purpose', f => f.unlawful],
  ['reported_late', f => f.late],
];

export function assess(input) {
  try {
    return worked(input);
  } catch (error) {
    // The module throws a string when a number outgrows what it can hold exactly.
    if (typeof error === 'string') throw new RangeError(`too large to work out exactly (${error})`);
    throw error;
  }
}

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

// The ten facts a claim is made of, and nothing else.
const FACTS = [
  'maximum_reimbursement_pence', 'maximum_excess_pence', 'excess_chosen_pence',
  'sent_to_receiving_firms_pence', 'vulnerable', 'gross_negligence_shown',
  'victim_party_to_fraud_or_dishonest', 'private_civil_dispute', 'unlawful_purpose',
  'reported_late',
];

function worked(input) {
  if (typeof input !== 'object' || input === null || Array.isArray(input)) {
    throw new RangeError('a claim must be an object holding the ten facts');
  }
  for (const key of Object.keys(input)) {
    if (!FACTS.includes(key)) throw new RangeError(`${key} is not one of the facts of a claim`);
  }
  const maximum = whole(input.maximum_reimbursement_pence, 'maximum_reimbursement_pence');
  const maximumExcess = whole(input.maximum_excess_pence, 'maximum_excess_pence');
  const chosen = whole(input.excess_chosen_pence, 'excess_chosen_pence');
  if (!Array.isArray(input.sent_to_receiving_firms_pence) || input.sent_to_receiving_firms_pence.length === 0) {
    throw new RangeError('sent_to_receiving_firms_pence must list at least one receiving firm');
  }
  // Array.from reads a gap in the list as a missing amount, which `whole` then refuses.
  const sent = list(Array.from(input.sent_to_receiving_firms_pence, p => whole(p, 'sent_to_receiving_firms_pence')));
  const found = {
    $: 'Found',
    vulnerable: yesOrNo(input.vulnerable, 'vulnerable'),
    negligent: yesOrNo(input.gross_negligence_shown, 'gross_negligence_shown'),
    fraud: yesOrNo(input.victim_party_to_fraud_or_dishonest, 'victim_party_to_fraud_or_dishonest'),
    dispute: yesOrNo(input.private_civil_dispute, 'private_civil_dispute'),
    unlawful: yesOrNo(input.unlawful_purpose, 'unlawful_purpose'),
    late: yesOrNo(input.reported_late, 'reported_late'),
  };

  const loss = model['total'](sent);
  const required = model['required'](found, maximum, maximumExcess, chosen, sent);
  const owed = model['owed'](found, maximum, maximumExcess, sent);
  const owedTotal = model['total'](owed);
  return {
    reimbursable: model['reimbursable'](found),
    grounds_for_refusal: GROUNDS.filter(([, applies]) => applies(found)).map(([name]) => name),
    loss_pence: loss,
    required_reimbursement_pence: required,
    excess_taken_pence: model['excess_taken'](found, maximum, maximumExcess, chosen, sent),
    above_maximum_pence: model['over_maximum'](found, maximum, sent),
    receiving_firms_owe_pence: array(owed),
    receiving_firms_owe_total_pence: owedTotal,
    sending_firm_bears_pence: model['borne'](found, maximum, maximumExcess, chosen, sent),
  };
}

const pounds = pence => `£${(pence / 100).toFixed(2)}`;

if (globalThis.process?.argv?.[1]) {
  const { readFileSync, realpathSync } = await import('node:fs');
  const { fileURLToPath } = await import('node:url');
  if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
    if (process.argv[2]) {
      const file = JSON.parse(readFileSync(process.argv[2], 'utf8'));
      for (const { name, source, working, expect, ...facts } of file.cases) {
        const got = assess({ ...file.defaults, ...facts });
        const owe = got.receiving_firms_owe_pence.map(pounds).join(' + ');
        console.log(`${got.reimbursable ? 'pay' : 'refuse'}\t${pounds(got.required_reimbursement_pence)}\treceiving ${owe}\t${name}`);
      }
    } else {
      const cases = JSON.parse(readFileSync(0, 'utf8'));
      process.stdout.write(JSON.stringify(cases.map(assess)));
    }
  }
}
