// Made-up push payment scam claims for the rule app_scam_reimbursement, for timing it over
// many claims (../speed.mjs). Seeded, so the same seed and size give the same claims. The
// figures it gives are of no interest: only how long the rule takes.

export const ASSUMPTIONS = {
  reported_on: {
    label: 'Reported: uniform by day from 7 October 2024 to 30 November 2026.',
    from: '2024-10-07', to: '2026-11-30',
  },
  payments: {
    label: 'Payments in a claim: 1 for 45%, 2 for 20%, 3 for 12%, and 4 to 8 for the rest, uniform.',
    shares: [[1, 0.45], [2, 0.20], [3, 0.12]], rest_from: 4, rest_to: 8,
  },
  made_on: {
    label: 'Each payment made 0 to 60 days before the report, uniform; one in twenty before 7 October 2024 where the report allows, and so not reimbursable.',
    days_before_most: 60, before_scheme_share: 0.05, scheme_start: '2024-10-07',
  },
  amount: {
    label: 'Amount: from £10 to £50,000, spread evenly on a log scale, to the penny.',
    from_pence: 1_000, to_pence: 5_000_000,
  },
  receiving_firms: {
    label: 'Receiving firms: each payment goes to one of 1 to 3 firms for the claim, uniform.',
    most: 3,
  },
  findings: {
    label: 'Findings, each payment alone: gross negligence 3%, party to the fraud 0.5%, claiming dishonestly 0.5%, a private civil dispute 2%, an unlawful purpose 0.5%; vulnerable 10%, and of those, a material impact for half and an effect on the ability to protect themselves for 30%.',
    gross_negligence_shown: 0.03, victim_party_to_fraud: 0.005, claiming_dishonestly: 0.005,
    private_civil_dispute: 0.02, unlawful_purpose: 0.005, vulnerable_when_made: 0.10,
    vulnerability_material_impact_of_vulnerable: 0.5, vulnerability_affected_ability_of_vulnerable: 0.3,
  },
  excess: {
    label: 'Excess chosen: none for 60%, £100 for 40%. The maximum and the maximum excess are the ones the rule holds on file.',
    none_share: 0.6, chosen_pence: 10_000,
  },
};

// mulberry32: a small seeded generator, the same on every machine.
const generator = seed => {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
};

const DAY = 86_400_000;
const dayNumber = text => Date.parse(`${text}T00:00:00Z`) / DAY;
const dayText = number => new Date(number * DAY).toISOString().slice(0, 10);

export function makeCases(seed, size) {
  const random = generator(seed);
  const pick = n => Math.floor(random() * n);
  const chance = share => random() < share;
  const A = ASSUMPTIONS;
  const first = dayNumber(A.reported_on.from);
  const last = dayNumber(A.reported_on.to);
  const schemeStart = dayNumber(A.made_on.scheme_start);
  const claims = [];
  for (let i = 0; i < size; i++) {
    const reported = first + pick(last - first + 1);
    let count = 0;
    let roll = random();
    for (const [n, share] of A.payments.shares) {
      if (roll < share) { count = n; break; }
      roll -= share;
    }
    if (!count) count = A.payments.rest_from + pick(A.payments.rest_to - A.payments.rest_from + 1);
    const firms = 1 + pick(A.receiving_firms.most);
    const payments = [];
    for (let k = 0; k < count; k++) {
      let made = reported - pick(A.made_on.days_before_most + 1);
      if (chance(A.made_on.before_scheme_share) && made >= schemeStart) made = schemeStart - 1 - pick(30);
      const amount = Math.round(Math.exp(Math.log(A.amount.from_pence) + random() * Math.log(A.amount.to_pence / A.amount.from_pence)));
      const f = A.findings;
      const vulnerable = chance(f.vulnerable_when_made);
      payments.push({
        made_on: dayText(made),
        amount_pence: amount,
        receiving_firm: `Firm ${String.fromCharCode(65 + pick(firms))}`,
        gross_negligence_shown: chance(f.gross_negligence_shown),
        victim_party_to_fraud: chance(f.victim_party_to_fraud),
        claiming_dishonestly: chance(f.claiming_dishonestly),
        private_civil_dispute: chance(f.private_civil_dispute),
        unlawful_purpose: chance(f.unlawful_purpose),
        vulnerable_when_made: vulnerable,
        vulnerability_material_impact: vulnerable && chance(f.vulnerability_material_impact_of_vulnerable),
        vulnerability_affected_ability: vulnerable && chance(f.vulnerability_affected_ability_of_vulnerable),
      });
    }
    claims.push({
      id: `C${String(i + 1).padStart(6, '0')}`,
      reported_on: dayText(reported),
      payments,
      excess_chosen_pence: chance(A.excess.none_share) ? 0 : A.excess.chosen_pence,
    });
  }
  return claims;
}
