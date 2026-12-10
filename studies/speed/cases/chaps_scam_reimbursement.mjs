// Made-up push payment scam claims made only of CHAPS payments, for timing the rule
// chaps_scam_reimbursement over many claims (../speed.mjs). Seeded, so the same seed and size
// give the same claims. The figures it gives are of no interest: only how long the rule takes.
//
// The facts are those rules/chaps_scam_reimbursement/rule.json takes, and only the ones a
// firm must give: the maximum and the maximum excess are left to the figures on file, and
// what was paid, claimed, recovered or linked is left out.
import { addDays, checkSeedAndSize, dayNumber, drawing } from '../draw.mjs';

export const ASSUMPTIONS = {
  reported_on: {
    label: 'Reported: uniform by day from 7 October 2024 to 30 November 2026.',
    from: '2024-10-07', to: '2026-11-30',
  },
  payments: {
    label: 'Payments in a claim: 1 for 70%, 2 for 18%, 3 for 7%, and 4 to 6 for the rest, uniform. CHAPS is used for large, one-off payments.',
    shares: [[1, 0.70], [2, 0.18], [3, 0.07]], rest_from: 4, rest_to: 6,
  },
  made_on: {
    label: 'Each payment made 0 to 90 days before the report, uniform; one in thirty before 7 October 2024 where the report allows (1 to 30 days before it), and so not reimbursable.',
    days_before_most: 90, before_scheme_share: 1 / 30, scheme_start: '2024-10-07',
  },
  amount: {
    label: 'Amount: from £1,000 to £500,000, spread evenly on a log scale, to the penny: a house deposit or purchase, an investment, a business invoice.',
    from_pence: 100_000, to_pence: 50_000_000,
  },
  receiving_firms: {
    label: 'Receiving firms: each payment goes to one of 1 or 2 firms for the claim, one firm for 75% of claims.',
    one_share: 0.75,
  },
  findings: {
    label: 'Findings, each payment alone: gross negligence 4%, party to the fraud 0.5%, claiming dishonestly 0.5%, a private civil dispute 3%, an unlawful purpose 0.3%; vulnerable 8%, and of those, a material impact for half and an effect on the ability to protect themselves for 30%.',
    gross_negligence_shown: 0.04, victim_party_to_fraud: 0.005, claiming_dishonestly: 0.005,
    private_civil_dispute: 0.03, unlawful_purpose: 0.003, vulnerable_when_made: 0.08,
    vulnerability_material_impact_of_vulnerable: 0.5, vulnerability_affected_ability_of_vulnerable: 0.3,
  },
  excess: {
    label: 'Excess chosen: none for 60%, £100 for 40%. The maximum and the maximum excess are the ones the rule holds on file.',
    none_share: 0.6, chosen_pence: 10_000,
  },
};

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  const A = ASSUMPTIONS;
  const draw = drawing(seed);
  const schemeStart = dayNumber(A.made_on.scheme_start);
  const claims = [];
  for (let i = 0; i < size; i++) {
    const reported = draw.dayBetween(A.reported_on.from, A.reported_on.to);
    const count = draw.weighted([...A.payments.shares, [null, 1]]) ?? draw.between(A.payments.rest_from, A.payments.rest_to);
    const firms = draw.chance(A.receiving_firms.one_share) ? 1 : 2;
    const payments = [];
    for (let k = 0; k < count; k++) {
      let made = addDays(reported, -draw.between(0, A.made_on.days_before_most));
      if (draw.chance(A.made_on.before_scheme_share) && dayNumber(made) >= schemeStart) {
        made = addDays(A.made_on.scheme_start, -draw.between(1, 30));
      }
      const f = A.findings;
      const vulnerable = draw.chance(f.vulnerable_when_made);
      payments.push({
        made_on: made,
        amount_pence: draw.logBetween(A.amount.from_pence, A.amount.to_pence),
        receiving_firm: `Firm ${String.fromCharCode(65 + draw.between(0, firms - 1))}`,
        gross_negligence_shown: draw.chance(f.gross_negligence_shown),
        victim_party_to_fraud: draw.chance(f.victim_party_to_fraud),
        claiming_dishonestly: draw.chance(f.claiming_dishonestly),
        private_civil_dispute: draw.chance(f.private_civil_dispute),
        unlawful_purpose: draw.chance(f.unlawful_purpose),
        vulnerable_when_made: vulnerable,
        vulnerability_material_impact: vulnerable && draw.chance(f.vulnerability_material_impact_of_vulnerable),
        vulnerability_affected_ability: vulnerable && draw.chance(f.vulnerability_affected_ability_of_vulnerable),
      });
    }
    claims.push({
      id: `C${String(i + 1).padStart(6, '0')}`,
      reported_on: reported,
      payments,
      excess_chosen_pence: draw.chance(A.excess.none_share) ? 0 : A.excess.chosen_pence,
    });
  }
  return claims;
}
