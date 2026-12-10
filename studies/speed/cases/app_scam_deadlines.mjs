// Made-up push payment scam claims' dates, for timing the rule app_scam_deadlines over many
// claims (../speed.mjs). Seeded, so the same seed and size give the same claims. The
// figures it gives are of no interest: only how long the rule takes.
//
// The facts are those rules/app_scam_deadlines/rule.json takes. The bank holidays are always
// left to the list the rule holds, which reaches past every day drawn here.
import { addDays, checkSeedAndSize, drawing } from '../draw.mjs';

export const ASSUMPTIONS = {
  reported_on: {
    label: 'Reported: uniform by day from 7 October 2024 to 30 November 2026. The bank holidays are the list the rule holds.',
    from: '2024-10-07', to: '2026-11-30',
  },
  information_requests: {
    label: 'Requests for information that stop the clock: none for 65% of claims, 1 for 25%, 2 for 8%, 3 for 2%. Each sent 0 to 10 days after the report, uniform; answered 0 to 14 days after it was sent, uniform, except that one in ten has had no answer.',
    counts: [[0, 0.65], [1, 0.25], [2, 0.08], [3, 0.02]],
    sent_days_after_report_most: 10, answered_days_after_sent_most: 14, unanswered_share: 0.10,
  },
  paid_on: {
    label: 'Victim paid: for 85% of claims; of those, 0 to 9 days after the report for 80%, and 10 to 45 days after for the rest, uniform. The rest are not paid yet, or not to be paid.',
    paid_share: 0.85, soon_share: 0.80, soon_most: 9, late_from: 10, late_to: 45,
  },
  contribution: {
    label: 'Receiving firm\'s contribution: for 60% of the claims paid, notified 0 to 5 days after the victim was paid, uniform; the receiving firm has paid for 80% of those, 0 to 12 days after the notice, uniform.',
    share_of_paid: 0.60, notified_days_after_paid_most: 5, paid_share: 0.80, paid_days_after_notice_most: 12,
  },
};

export function makeCases(seed, size) {
  checkSeedAndSize(seed, size);
  const A = ASSUMPTIONS;
  const draw = drawing(seed);
  const claims = [];
  for (let i = 0; i < size; i++) {
    const reported = draw.dayBetween(A.reported_on.from, A.reported_on.to);
    const claim = { id: `D${String(i + 1).padStart(6, '0')}`, reported_on: reported };

    const R = A.information_requests;
    const requests = draw.weighted(R.counts);
    if (requests > 0) {
      claim.information_requests = Array.from({ length: requests }, () => {
        const sent = addDays(reported, draw.between(0, R.sent_days_after_report_most));
        const answered = addDays(sent, draw.between(0, R.answered_days_after_sent_most));
        return draw.chance(R.unanswered_share) ? { requested_on: sent } : { requested_on: sent, answered_on: answered };
      });
    }

    const P = A.paid_on;
    if (draw.chance(P.paid_share)) {
      const days = draw.chance(P.soon_share) ? draw.between(0, P.soon_most) : draw.between(P.late_from, P.late_to);
      claim.paid_on = addDays(reported, days);
      const C = A.contribution;
      if (draw.chance(C.share_of_paid)) {
        const notified = addDays(claim.paid_on, draw.between(0, C.notified_days_after_paid_most));
        claim.contribution = { notified_on: notified };
        if (draw.chance(C.paid_share)) claim.contribution.paid_on = addDays(notified, draw.between(0, C.paid_days_after_notice_most));
      }
    }
    claims.push(claim);
  }
  return claims;
}
