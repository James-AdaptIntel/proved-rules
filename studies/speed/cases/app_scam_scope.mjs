// Made-up Faster Payments scam claims, for timing the rule app_scam_scope over many claims
// (../speed.mjs). Seeded, so the same seed and size give the same claims. The figures it
// gives are of no interest: only how long the rule takes.
//
// The facts are those rules/app_scam_scope/rule.json takes. The rule's page says to run it
// twice: first without grounds, then with app_scam_reimbursement's grounds for each payment
// in scope. Both runs are drawn here. For the second, the generator gives grounds to the
// payments the page's five steps put in scope (the payer is a Consumer; the payment is an
// FPS APP scam payment; it was made on or after 7 October 2024), and to no other: the rule
// refuses grounds given for a payment it finds out of scope, so a mismatch shows as a refusal.
import { addDays, checkSeedAndSize, dayNumber, drawing } from '../draw.mjs';

export const ASSUMPTIONS = {
  claim_date: {
    label: 'The latest payment of a claim: uniform by day from 7 October 2024 to 30 November 2026.',
    from: '2024-10-07', to: '2026-11-30',
  },
  payments: {
    label: 'Payments in a claim: 1 for 45%, 2 for 20%, 3 for 12%, and 4 to 8 for the rest, uniform. The first is the latest; each other made 0 to 60 days before it, uniform, and one in twenty of those before 7 October 2024 where the claim allows (1 to 30 days before it).',
    shares: [[1, 0.45], [2, 0.20], [3, 0.12]], rest_from: 4, rest_to: 8,
    days_before_most: 60, before_scheme_share: 0.05, scheme_start: '2024-10-07',
  },
  payer: {
    label: 'Payer: an individual for 94%; a microenterprise for 3.5% (0 to 9 persons, turnover and balance sheet each from €10,000 to €1.9 million, log scale); a larger enterprise for 1% (10 to 49 persons, turnover and balance sheet each from €2.1 million to €10 million); a charity with income from £5,000 to £999,999 for 1%, and from £1 million to £20 million for 0.4% (log scale); a firm that takes part in Faster Payments for 0.1%.',
    kinds: [['individual', 0.94], ['microenterprise', 0.035], ['larger_enterprise', 0.01], ['small_charity', 0.01], ['large_charity', 0.004], ['participant', 0.001]],
    micro_persons_most: 9, micro_from_euro_cents: 1_000_000, micro_to_euro_cents: 190_000_000,
    larger_persons_from: 10, larger_persons_to: 49, larger_from_euro_cents: 210_000_000, larger_to_euro_cents: 1_000_000_000,
    small_charity_from_pence: 500_000, small_charity_to_pence: 99_999_999,
    large_charity_from_pence: 100_000_000, large_charity_to_pence: 2_000_000_000,
  },
  payment_facts: {
    label: 'Each payment alone: not through Faster Payments 3%; not executed in the UK 0.5%; not authorised by the payer 1%; not taken as an APP scam 2%. Paid from an account the payer does not hold 0.2%, held outside the UK 0.2%, provided by a credit union 1% or National Savings 0.3%. Paid into an account the payer controls 4% (a move to the payer\'s own account elsewhere), held outside the UK 1%, not provided to a service user 1%, provided by a credit union 0.5%.',
    not_faster_payments: 0.03, not_executed_in_the_uk: 0.005, not_authorised: 0.01, not_app_scam: 0.02,
    sending_not_held_by_payer: 0.002, sending_not_in_uk: 0.002, sending_credit_union: 0.01, sending_national_savings_bank: 0.003,
    receiving_controlled_by_payer: 0.04, receiving_not_in_uk: 0.01, receiving_not_to_a_service_user: 0.01, receiving_credit_union: 0.005,
  },
  second_run: {
    label: 'Run with grounds: half the claims that have a payment in scope, as the second of the two runs the rule\'s page asks for. Each payment in scope then has no ground for 92%; otherwise one of the consumer standard of caution 40%, a private civil dispute 30%, party to the fraud 10%, claiming dishonestly 10%, an unlawful purpose 10%. One claim in a hundred is reported late, and every payment in scope has that ground too.',
    share: 0.5, none_share: 0.92,
    one_ground: [['consumer_standard_of_caution', 0.4], ['private_civil_dispute', 0.3], ['party_to_the_fraud', 0.1], ['claiming_dishonestly', 0.1], ['unlawful_purpose', 0.1]],
    reported_late_share: 0.01,
  },
};

function payerOf(draw) {
  const P = ASSUMPTIONS.payer;
  const kind = draw.weighted(P.kinds);
  switch (kind) {
    case 'individual':
      return { payer: { service_user: true, individual: true }, consumer: true };
    case 'microenterprise':
      return {
        payer: {
          service_user: true, individual: false,
          enterprise: {
            persons_employed: draw.between(0, P.micro_persons_most),
            annual_turnover_euro_cents: draw.logBetween(P.micro_from_euro_cents, P.micro_to_euro_cents),
            annual_balance_sheet_euro_cents: draw.logBetween(P.micro_from_euro_cents, P.micro_to_euro_cents),
          },
        },
        consumer: true,
      };
    case 'larger_enterprise':
      return {
        payer: {
          service_user: true, individual: false,
          enterprise: {
            persons_employed: draw.between(P.larger_persons_from, P.larger_persons_to),
            annual_turnover_euro_cents: draw.logBetween(P.larger_from_euro_cents, P.larger_to_euro_cents),
            annual_balance_sheet_euro_cents: draw.logBetween(P.larger_from_euro_cents, P.larger_to_euro_cents),
          },
        },
        consumer: false,
      };
    case 'small_charity':
      return { payer: { service_user: true, individual: false, charity: { annual_income_pence: draw.logBetween(P.small_charity_from_pence, P.small_charity_to_pence) } }, consumer: true };
    case 'large_charity':
      return { payer: { service_user: true, individual: false, charity: { annual_income_pence: draw.logBetween(P.large_charity_from_pence, P.large_charity_to_pence) } }, consumer: false };
    default:
      return { payer: { service_user: false, individual: false }, consumer: false };
  }
}

const provider = (draw, creditUnion, nationalSavings = 0) =>
  draw.chance(creditUnion) ? 'credit_union' : draw.chance(nationalSavings) ? 'national_savings_bank' : 'another_firm';

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  const A = ASSUMPTIONS;
  const F = A.payment_facts;
  const draw = drawing(seed);
  const schemeStart = dayNumber(A.payments.scheme_start);
  const claims = [];
  for (let i = 0; i < size; i++) {
    const { payer, consumer } = payerOf(draw);
    const latest = draw.dayBetween(A.claim_date.from, A.claim_date.to);
    const count = draw.weighted([...A.payments.shares, [null, 1]]) ?? draw.between(A.payments.rest_from, A.payments.rest_to);
    const payments = [];
    const inScope = [];
    for (let k = 0; k < count; k++) {
      let made = k === 0 ? latest : addDays(latest, -draw.between(0, A.payments.days_before_most));
      if (k > 0 && draw.chance(A.payments.before_scheme_share) && dayNumber(made) >= schemeStart) {
        made = addDays(A.payments.scheme_start, -draw.between(1, 30));
      }
      const payment = {
        made_on: made,
        through_faster_payments: !draw.chance(F.not_faster_payments),
        executed_in_the_uk: !draw.chance(F.not_executed_in_the_uk),
        authorised_by_the_payer: !draw.chance(F.not_authorised),
        app_scam: !draw.chance(F.not_app_scam),
        sending_account: {
          held_by_the_payer: !draw.chance(F.sending_not_held_by_payer),
          held_in_the_uk: !draw.chance(F.sending_not_in_uk),
          provided_by: provider(draw, F.sending_credit_union, F.sending_national_savings_bank),
        },
        receiving_account: {
          controlled_by_the_payer: draw.chance(F.receiving_controlled_by_payer),
          held_in_the_uk: !draw.chance(F.receiving_not_in_uk),
          provided_to_a_service_user: !draw.chance(F.receiving_not_to_a_service_user),
          provided_by: provider(draw, F.receiving_credit_union),
        },
      };
      const s = payment.sending_account;
      const r = payment.receiving_account;
      inScope.push(consumer && dayNumber(made) >= schemeStart
        && payment.through_faster_payments && payment.executed_in_the_uk && payment.authorised_by_the_payer && payment.app_scam
        && s.held_by_the_payer && s.held_in_the_uk && s.provided_by === 'another_firm'
        && !r.controlled_by_the_payer && r.held_in_the_uk && r.provided_to_a_service_user && r.provided_by === 'another_firm');
      payments.push(payment);
    }
    // The second run, with the reimbursement rule's grounds for each payment in scope.
    const S = A.second_run;
    const withGrounds = draw.chance(S.share);
    const late = draw.chance(S.reported_late_share);
    if (withGrounds && inScope.some(Boolean)) {
      payments.forEach((payment, k) => {
        if (!inScope[k]) return;
        const grounds = draw.chance(S.none_share) ? [] : [draw.weighted(S.one_ground)];
        if (late) grounds.push('reported_late');
        payment.grounds_for_refusal = grounds;
      });
    }
    claims.push({ id: `S${String(i + 1).padStart(6, '0')}`, payer, payments });
  }
  return claims;
}
