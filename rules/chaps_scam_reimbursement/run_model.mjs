// Runs a CHAPS claim through the module emitted from MODEL.bend.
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
// While paid_to_victim_pence is less than the rules require, no claim agrees.
// A claim linked to earlier claims for the same scam (rule 4.4) adds
//   earlier_linked_claims: {required_reimbursement_pence, excess_taken_pence}
// and money recovered from the payments (section 6) is given as
//   recovered_funds: {amount_pence, when}
// Every payment of the claim is a CHAPS payment: a claim that also holds Faster Payments
// is not worked out here (README.md says why).
// The answer is described in rule.json. Every figure and every yes or no in it comes from
// the module. The checks and the answer are the Faster Payments rule's wrapper, shared:
// this file gives it this rule's model, this rule's way of sharing money recovered after
// the victim was paid and its answer on a claim made while the victim was paid short, and
// does no working.
import built from './chaps_scam_reimbursement.mjs';
import { AFTER, NOT_YET_PAYABLE, claimRunner, commandLine, refuse } from '../app_scam_reimbursement/run_model.mjs';
export { expand } from '../app_scam_reimbursement/run_model.mjs';

// MODEL.bend is a layer over the Faster Payments model, and the module holds both. The
// functions of this rule come first; a function this rule does not change is the Faster
// Payments one.
const SHARED = '../app_scam_reimbursement/MODEL:';
const model = new Proxy(built, {
  get: (module, name) => module[name] ?? module[SHARED + name],
});

// Money recovered. Before the victim is paid it all goes to the victim (rule 6.2), as under
// the Faster Payments rules. After, rule 6.3 gives each firm back what it paid and the
// victim the remainder. It does not say how less than that is divided, so that is not
// answered.
const chapsRecovery = (model, paid, recovered, required, owedInAll) => {
  if (!paid) {
    return {
      to_victim_pence: model['returned_to_victim'](false, recovered, required, owedInAll),
      to_sending_firm_pence: model['returned_to_sending'](false, recovered, required, owedInAll),
      to_receiving_firm_pence: model['returned_to_receiving'](false, recovered, owedInAll),
    };
  }
  if (!model['all_paid_is_recovered'](recovered, required)) {
    refuse('money recovered after the victim was paid is worked out only when at least the required reimbursement has been recovered: '
      + 'the CHAPS rules do not say how a smaller sum is divided');
  }
  return {
    to_victim_pence: model['back_to_victim'](recovered, required),
    to_sending_firm_pence: model['back_to_sending'](required, owedInAll),
    to_receiving_firm_pence: model['back_to_receiving'](owedInAll),
  };
};

// A claim on a receiving firm while the victim has been paid less than the rules require:
// rule 5.1 makes nothing payable yet, and the CHAPS rules give no figure for a part payment.
const chapsShort = () => ({
  status: 'not_yet_payable',
  reason: `${NOT_YET_PAYABLE} The CHAPS rules give no figure for a victim paid in part.`,
});

export const assess = claimRunner(model, chapsRecovery, chapsShort);

// Every rule's wrapper exports `run(facts)`: the same call for every rule, returning an object.
export const run = assess;

await commandLine(import.meta.url, assess);
