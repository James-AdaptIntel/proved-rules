// Runs a claim through the module emitted from MODEL.bend.
//
//   node run_model.mjs examples.json   a readable list of the worked examples
//   node run_model.mjs < cases.json    JSON in, JSON out, for the pytest
//
// Money is whole pence and dates are written YYYY-MM-DD. A claim is
//   {reported_on, payments: [...], excess_chosen_pence,
//    maximum_reimbursement_pence, maximum_excess_pence}
// where the last two are optional: left out, the module's figure on file for the day the
// claim was reported is used (a claim reported on a day no figure on file covers is
// refused); given, the figure is used in place of the one on file. Each payment is
//   {made_on, amount_pence, receiving_firm,
//    gross_negligence_shown, victim_party_to_fraud, claiming_dishonestly,
//    private_civil_dispute, unlawful_purpose,
//    vulnerable_when_made, vulnerability_material_impact, vulnerability_affected_ability}
// receiving_firm is any label that tells the receiving firms apart. The eight yes-or-no
// facts are what the sending firm found about that payment; the rule does not work them
// out. A firm testing its own figures may add what it used:
//   paid_to_victim_pence, and
//   claimed_from_receiving_firms_pence: [{receiving_firm, claimed_pence}, ...]
// A sum claimed is set beside the contribution on full payment, unless paid_to_victim_pence
// shows the victim was paid less than the rules require. Then no claim agrees, and each
// line carries a status and its reason.
// A claim linked to earlier claims for the same scam (rule 4.4) adds
//   earlier_linked_claims: {required_reimbursement_pence, excess_taken_pence}
// and money recovered from the payments (section 6) is given as
//   recovered_funds: {amount_pence, when}
// The answer is described in rule.json. Every figure and every yes or no in it comes from
// the module, the figures on file and the day they begin included, and the answer says
// which figure was used for each of the two and whether it was given or on file. This file
// checks what it is given, gives each receiving firm a number in the
// order the firms first appear, and lays the module's answers out, and does no working.
//
// The CHAPS rule's wrapper is this one with its own model, its own way of sharing money
// recovered after the victim was paid and its own answer on a claim made while the victim
// was paid short: it calls claimRunner() and commandLine() below, so a change to the checks
// or the answer is made once, for both rules.
import fasterPayments from './app_scam_reimbursement.mjs';

export const refuse = text => {
  throw new RangeError(text);
};

// The largest amount the built module takes: 2^48 - 1 pence.
const LARGEST = 281474976710655;
// The most payments in one claim. The built module walks the list one call deep for each
// payment, and a much longer list would run out of call stack.
const MOST_PAYMENTS = 1000;

const whole = (value, name) => {
  if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number of pence, 0 or more`);
  if (value > LARGEST) refuse(`${name} must be no more than ${LARGEST} pence`);
  return value;
};

// A figure the caller may leave out: the module's Omitted, or Given with the pence.
const figure = (value, name) => (value === undefined ? { $: 'Omitted' } : { $: 'Given', pence: whole(value, name) });

// A day of the module, written YYYY-MM-DD.
const written = ({ year, month, day }) => [year, month, day].map((n, i) => String(n).padStart(i === 0 ? 4 : 2, '0')).join('-');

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

const copyOwn = (object, names, what) => {
  only(object, names, what);
  const out = {};
  for (const key of Object.keys(object)) out[key] = object[key];
  return out;
};

// Copy slot-by-slot after checking length bounds so gaps become `undefined` (and get refused).
const each = (value, name, most) => {
  if (!Array.isArray(value)) refuse(`${name} must be a list`);
  if (most !== undefined && value.length > most) {
    refuse(`${name} must list no more than ${most} ${name === 'payments' ? 'payments' : 'entries'}`);
  }
  const out = new Array(value.length);
  for (let i = 0; i < value.length; i += 1) out[i] = value[i];
  return out;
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
  'earlier_linked_claims', 'recovered_funds',
];

// When the money was recovered: rule 6.2 or rule 6.3.
export const BEFORE = 'before_the_victim_was_paid';
export const AFTER = 'after_the_victim_and_the_contribution_were_paid';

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

// Above this many pence of payments in all (those that are not reimbursable counted too
// and, on a linked claim, the earlier claims' required reimbursement and excess added), a
// claim may be too large for the module's whole numbers.
const ALWAYS_ANSWERED_PENCE = 56294995342131;

// The wrapper for one model. `recovery(model, paid, recovered, required, owedInAll)` gives
// where money recovered goes, once the checks every rule shares have passed; `paid` is
// whether it came back after the victim and the contribution were paid. `short(model,
// line)` gives what is said of a sum claimed from a receiving firm while the victim has
// been paid less than the rules require.
export function claimRunner(model, recovery, short) {
  const assess = input => {
    try {
      return worked(model, recovery, short, input);
    } catch (error) {
      // The module throws a string when a number outgrows the whole numbers it can hold exactly.
      if (typeof error === 'string') {
        refuse('this claim is too large for this rule to work out to the penny, so it gives no answer. '
          + `Every claim whose payments come to £${(ALWAYS_ANSWERED_PENCE / 100).toLocaleString('en-GB', { minimumFractionDigits: 2 })} or less in all is answered, `
          + 'counting those that are not reimbursable and, on a linked claim, the earlier claims\' required reimbursement and excess taken.');
      }
      throw error;
    }
  };
  return assess;
}

// Money recovered under the Faster Payments rules: rule 6.2 before the victim is paid, and
// after, the working this rule reads from rule 6.3 and SR1 paragraph 5.17.
const fasterPaymentsRecovery = (model, paid, recovered, required, owedInAll) => ({
  to_victim_pence: model['returned_to_victim'](paid, recovered, required, owedInAll),
  to_sending_firm_pence: model['returned_to_sending'](paid, recovered, required, owedInAll),
  to_receiving_firm_pence: model['returned_to_receiving'](paid, recovered, owedInAll),
});

// What every line says first when the victim has been paid less than the rules require.
export const NOT_YET_PAYABLE = 'The victim has been paid less than the rules require, so the contribution is not yet payable (rule 5.1).';

// The Faster Payments rules on a claim made then: the cap of SR1 paragraph 5.12 where it is
// settled, and no figure where it is not. The module says which.
const fasterPaymentsShort = (model, { paid, required, claimed, owes, sent, value }) => {
  if (!model['cap_settled'](paid, required, sent, value, owes)) {
    return {
      status: 'not_settled',
      reason: `${NOT_YET_PAYABLE} What this claim is capped at is not settled: Specific Requirement 1, paragraph 5.12 takes what was paid that is attributable to each receiving firm's payments, and does not say how a shortfall is shared among receiving firms.`,
    };
  }
  const cap = model['cap_when_short'](paid, required, owes);
  return {
    status: 'not_yet_payable',
    reason: `${NOT_YET_PAYABLE} The claim is set beside the cap: 50% of the lower of what was paid and what was required (Specific Requirement 1, paragraph 5.12), and no more than the contribution on full payment.`,
    cap_pence: cap,
    more_pence: model['more_than'](claimed, cap),
    less_pence: model['less_than'](claimed, cap),
  };
};

export const assess = claimRunner(fasterPayments, fasterPaymentsRecovery, fasterPaymentsShort);

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

// A worked example may write the findings that are the same for all its payments once, as
// `payment_defaults`. This writes them out on every payment.
export function expand(example) {
  const { payment_defaults: defaults, ...rest } = example;
  if (!defaults || !Array.isArray(rest.payments)) return rest;
  return { ...rest, payments: rest.payments.map(p => ({ ...defaults, ...p })) };
}

function worked(model, recovery, short, rawInput) {
  const input = copyOwn(rawInput, CLAIM, 'a claim');
  const reported = date(input.reported_on, 'reported_on');
  const maximumFigure = figure(input.maximum_reimbursement_pence, 'maximum_reimbursement_pence');
  const excessFigure = figure(input.maximum_excess_pence, 'maximum_excess_pence');
  for (const [name, one] of [['maximum_reimbursement_pence', maximumFigure], ['maximum_excess_pence', excessFigure]]) {
    if (!model['figure_known'](reported, one)) {
      refuse(`${name} was not given, and no figure is on file for a claim reported on ${input.reported_on}: `
        + `the figures on file are for claims reported on or after ${written(model['figures_from']())}. Give ${name}.`);
    }
  }
  const pound = model['pence_in_a_pound']();
  const maximum = model['maximum_used'](reported, maximumFigure, pound);
  const maximumExcess = model['maximum_excess_used'](reported, excessFigure, pound);
  const chosen = whole(input.excess_chosen_pence, 'excess_chosen_pence');

  const given = each(input.payments, 'payments', MOST_PAYMENTS);
  if (given.length === 0) refuse('payments must list at least one payment (rule 3.4)');
  const firms = [];
  const firmSet = new Set();
  const payments = list(given.map((rawP, i) => {
    const at = `payments[${i}]`;
    const p = copyOwn(rawP, PAYMENT, 'a payment');
    if (typeof p.receiving_firm !== 'string' || p.receiving_firm.trim() === '') {
      refuse(`${at}.receiving_firm must be a label for the receiving firm`);
    }
    if (!firmSet.has(p.receiving_firm)) {
      firmSet.add(p.receiving_firm);
      firms.push(p.receiving_firm);
    }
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

  // A claim linked to earlier claims for the same scam is worked out by the module's
  // functions for linked claims, from what the earlier claims required and took.
  const linked = input.earlier_linked_claims !== undefined;
  let before = [];
  if (linked) {
    const linkedInput = copyOwn(input.earlier_linked_claims, ['required_reimbursement_pence', 'excess_taken_pence'], 'earlier_linked_claims');
    before = [
      whole(linkedInput.required_reimbursement_pence, 'earlier_linked_claims.required_reimbursement_pence'),
      whole(linkedInput.excess_taken_pence, 'earlier_linked_claims.excess_taken_pence'),
    ];
  }
  const first = [reported, payments, maximum, maximumExcess];
  const later = [reported, payments, maximum, ...before];

  const barred = model['barred'](payments);
  const grounds = array(model['payment_grounds'](reported, payments));
  const reimbursable = array(model['payments_reimbursable'](reported, payments));
  const sent = array(model['sent'](reported, payments));
  const owed = array(linked ? model['linked_firms_owe'](...later) : model['firms_owe'](...first));
  const owedInAll = linked ? model['linked_firms_owe_in_all'](...later) : model['firms_owe_in_all'](...first);
  const required = linked ? model['linked_to_victim'](...later) : model['to_victim'](...first, chosen);
  const value = model['value'](reported, payments);

  const used = (one, pence) => ({
    pence,
    source: one.$ === 'Given' ? 'given' : 'on_file',
    ...(one.$ === 'Given' ? {} : { period_from: written(model['figures_from']()) }),
  });
  const answer = {
    figures_used: {
      maximum_reimbursement: used(maximumFigure, maximum),
      maximum_excess: used(excessFigure, maximumExcess),
    },
    claim_reported_in_time: model['in_time'](reported, payments),
    caution_exception_lifted: model['lifted'](payments),
    excess_barred: barred,
    payments: reimbursable.map((yes, i) => ({
      reimbursable: yes,
      grounds_for_refusal: Object.keys(grounds[i]).filter(name => name !== '$' && grounds[i][name]),
    })),
    claimed_pence: model['claimed'](payments),
    not_reimbursable_pence: model['not_reimbursable'](reported, payments),
    reimbursable_pence: value,
    required_reimbursement_pence: required,
    excess_allowed_pence: linked ? model['linked_excess_allowed'](chosen) : model['excess_allowed'](barred, maximumExcess, chosen),
    excess_not_allowed_pence: linked ? model['linked_excess_refused'](chosen) : model['excess_refused'](barred, maximumExcess, chosen),
    excess_above_the_maximum_excess: model['excess_over_the_limit_on'](linked, barred, maximumExcess, chosen),
    excess_entered_where_none_is_allowed: model['excess_where_barred'](barred, chosen),
    excess_entered_on_a_linked_claim: model['excess_on_a_linked_claim'](linked, chosen),
    excess_taken_pence: linked ? model['linked_excess_taken'](...later) : model['excess_taken'](...first, chosen),
    above_maximum_pence: linked ? model['linked_over_maximum'](...later) : model['over_maximum'](reported, payments, maximum),
    receiving_firms: firms.map((name, i) => ({
      receiving_firm: name,
      reimbursable_sent_pence: sent[i],
      owes_pence: owed[i],
    })),
    receiving_firms_owe_total_pence: owedInAll,
    sending_firm_bears_pence: linked ? model['linked_sending_firm_bears'](...later) : model['sending_firm_bears'](...first, chosen),
  };
  if (linked) {
    answer.linked_claims = {
      maximum_left_pence: model['maximum_left'](maximum, ...before),
      reimbursed_across_linked_claims_pence: model['paid_across'](...later),
      excess_across_linked_claims_pence: before[1],
      earlier_claims_above_the_maximum: model['earlier_claims_over_the_maximum'](maximum, ...before),
      earlier_excess_above_the_maximum_excess: model['earlier_excess_over_the_limit'](maximumExcess, before[1]),
    };
  }

  if (input.recovered_funds !== undefined) {
    const rf = copyOwn(input.recovered_funds, ['amount_pence', 'when'], 'recovered_funds');
    const recovered = whole(rf.amount_pence, 'recovered_funds.amount_pence');
    const when = rf.when;
    if (when !== BEFORE && when !== AFTER) refuse(`recovered_funds.when must be ${BEFORE} or ${AFTER}`);
    // Money recovered from payments that are not reimbursable is outside these rules.
    if (recovered > value) refuse('recovered_funds.amount_pence is more than the reimbursable payments of the claim');
    // Rules 6.2 and 6.3 turn on whether the victim has been paid what the rules require
    // (README.md, reading 30; the CHAPS page, reading 8). The module says what is answered.
    const soFar = figure(input.paid_to_victim_pence, 'paid_to_victim_pence');
    if (when === AFTER && !model['rule_6_3_applies'](soFar, required)) {
      refuse('money recovered after the victim was paid is not worked out while paid_to_victim_pence is less than '
        + 'the rules require: rule 6.3 shares it only once the sending firm has paid the reimbursable amount. If the victim has had only part, '
        + 'enter it as before_the_victim_was_paid (rule 6.2)');
    }
    if (when === BEFORE && !model['within_the_loss'](soFar, required, recovered, value)) {
      refuse('recovered_funds.amount_pence and paid_to_victim_pence together are more than the reimbursable payments '
        + 'of the claim: rule 6.2 sends what is recovered to the victim, and the rules do not say who has the part '
        + 'beyond those payments. If paid_to_victim_pence already counts the money recovered, leave it out');
    }
    // Rule 6.3 is written for one receiving firm. How the money is shared when a claim has
    // several is not settled by the texts this rule reads, so it is not answered.
    if (when === AFTER && firms.length !== 1) {
      refuse('money recovered after the victim was paid is worked out only for a claim with one receiving firm');
    }
    answer.recovered_funds = recovery(model, when === AFTER, recovered, required, owedInAll);
  }

  const beside = (actual, ruled) => ({
    agrees: model['agrees'](actual, ruled),
    more_pence: model['more_than'](actual, ruled),
    less_pence: model['less_than'](actual, ruled),
  });
  if (input.paid_to_victim_pence !== undefined) {
    answer.paid_to_victim = beside(whole(input.paid_to_victim_pence, 'paid_to_victim_pence'), required);
  }
  if (input.claimed_from_receiving_firms_pence !== undefined) {
    const claims = each(input.claimed_from_receiving_firms_pence, 'claimed_from_receiving_firms_pence', MOST_PAYMENTS);
    const byFirm = new Map();
    for (let i = 0; i < claims.length; i += 1) {
      const claim = copyOwn(claims[i], ['receiving_firm', 'claimed_pence'], 'a sum claimed from a receiving firm');
      if (!firmSet.has(claim.receiving_firm)) {
        refuse(`claimed_from_receiving_firms_pence[${i}].receiving_firm is not a receiving firm of this claim`);
      }
      whole(claim.claimed_pence, `claimed_from_receiving_firms_pence[${i}].claimed_pence`);
      if (byFirm.has(claim.receiving_firm)) {
        refuse('claimed_from_receiving_firms_pence must name each receiving firm of the claim once');
      }
      byFirm.set(claim.receiving_firm, claim.claimed_pence);
    }
    // One entry for each receiving firm of the claim: a firm left out is not read as nothing claimed.
    if (byFirm.size !== firms.length) {
      refuse('claimed_from_receiving_firms_pence must name each receiving firm of the claim once');
    }
    // What the victim was paid, as the module takes it: given, or left out.
    const paid = figure(input.paid_to_victim_pence, 'paid_to_victim_pence');
    const paidShort = model['paid_short'](paid, required);
    answer.claimed_from_receiving_firms = firms.map((name, i) => {
      const claimed = byFirm.get(name);
      return {
        receiving_firm: name,
        agrees: model['claim_agrees'](paid, required, claimed, owed[i]),
        ...(paidShort
          ? short(model, { paid, required, claimed, owes: owed[i], sent: sent[i], value })
          : { more_pence: model['more_than'](claimed, owed[i]), less_pence: model['less_than'](claimed, owed[i]) }),
      };
    });
  }
  return answer;
}

const pounds = pence => `£${(pence / 100).toFixed(2)}`;

// Run from the command line: `node run_model.mjs examples.json` or JSON on standard input.
// Each wrapper passes its own address, so this runs only for the file node was asked to run.
export async function commandLine(address, assess) {
  if (globalThis.process?.argv?.[1]) {
    const { readFileSync, realpathSync } = await import('node:fs');
    const { fileURLToPath } = await import('node:url');
    // Both paths are resolved, so a link to the file runs it too, even where node keeps the
    // link's path; a first argument that is not a file (as when a wrapper is imported from
    // `node -e`) means it is not being run.
    const real = path => {
      try {
        return realpathSync(path);
      } catch {
        return null;
      }
    };
    const self = real(fileURLToPath(address));
    if (self === null || self !== real(process.argv[1])) return;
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
await commandLine(import.meta.url, assess);
