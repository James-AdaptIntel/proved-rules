# Design under audit: a proved model of the Carer's Allowance earnings limit and averaging

Status: design only. Nothing is built. A proof engineer has just started from this design. Findings will change it.

## Purpose
A small machine-checked model, in the Bend 2 proof language (dependently typed; proofs rechecked by a kernel verified in Lean), of how weekly earnings are determined for the Carer's Allowance earnings limit, published beside an existing proved model of section 12 of the Copyright, Designs and Patents Act 1988. Readers are non-specialists, including welfare advisers. It is a demonstration, not a decision tool and not legal advice.

Background: DWP is reassessing about 230,900 Carer's Allowance cases because, from April 2015 to September 2025, its guidance on averaging irregularly fluctuating earnings "did not accurately reflect the statutory position" (DWP management information, October 2026). The independent Sayce review (chapters 3 and 5 are in the packet) found the regulation leaves wide discretion, tribunals have read it differently, and the unpublished 2020 operational guidance narrowed averaging until staff said it never or virtually never happened.

## The constraint that shapes the model
Regulation 8(3) of the Computation of Earnings Regulations 1996 is a discretion ("may be modified"), not a formula. The model therefore does NOT claim the regulation yields one answer. The averaging method is an explicit input standing for the decision-maker's choice. Claims are divided into what holds for every permitted choice and what depends on the choice. The model will not claim the guidance was unlawful. The 2020 guidance text is unpublished; if it is modelled at all it is modelled as "the practice the review describes" (no averaging: each pay period assessed on its own) and labelled so.

## Proposed model
- Money in whole pence, natural numbers. No division anywhere: comparisons are done by cross-multiplying. A monthly payment a is over the limit L when 12a > 52L; a payment for a period of n days when 7a > nL; a block of k weeks averaged is over when its total > kL. "Exact comparison, no rounding" is recorded as a reading choice.
- Regulation 8(1) conversions: week; month (x12/52); three months (x4/52); year (/52); any other period (x7/days).
- Averaging methods as input: none; one complete cycle of k weeks (reg 8(3)(a)); a period of n weeks, five by default (reg 8(3)(b)); a year, as in the First-tier Tribunal case at review para 3.5.8.
- Averaging is modelled over fixed consecutive blocks: the history is cut into blocks of k weeks, and every week in a block is given the block's average.
- The gainful-employment test in regulation 8(1) of the Invalid Care Allowance Regulations 1976 with its one-week lag: a person is treated as gainfully employed on every day of a week if earnings in the immediately preceding week exceeded the limit (£204 from 6 April 2026). "Exceeded" is read strictly: exactly £204 is within the limit.
- Input is a history: a list of weekly net earnings figures, or a list of payments each with an amount and a pay period. Output: entitlement per week, number of weeks lost, and allowance lost at a given weekly rate.
- Out of scope, and stated as such: how net earnings are computed (deductions under reg 10, allowable expenses, review chapter 4); self-employed earners; the other entitlement conditions for Carer's Allowance; recoverability of overpayments; civil penalties.

## Claims proposed for proof (each for all inputs unless it says "there is")
Fixed by the statute whatever the discretion:
1. If earnings are at or under the limit in every week, the carer is entitled in every week under every method.
2. If earnings are over the limit in every week, the carer is entitled in no week under every method.
3. Cliff edge: going over by any amount loses the whole week's allowance; the amount lost does not depend on the size of the excess.
4. Earning more can leave a carer worse off: total income (earnings plus allowance) is not monotone in earnings; characterise exactly when an extra payment e reduces total income. For a monthly-paid carer, one payment that tips the month loses the allowance for every week of the period (the review's example at 3.5.18: a £200 bonus, about £300 lost).
5. The regulation 8(1) conversions agree where they should (a constant weekly wage paid weekly, four-weekly or yearly gives the same result) and the model says where they do not (a calendar month is treated as 52/12 weeks).

About the discretion:
6. Averaging over a block is all-or-nothing within the block: block total at or under k times the limit gives entitlement in all k weeks, otherwise in none. So averaging can rescue weeks and averaging can cost weeks (one large week can lose five). Both shown by example.
7. The 4-4-5 pay calendar (review 3.5.12): for a steady weekly wage w at or under the limit, cycle averaging gives entitlement every week; treating each pay packet as "a month" under 8(1)(b)(i) puts the five-week packet over the limit whenever 60w > 52L, although no week's earnings exceeded the limit.
8. Range of outcomes: there is one earnings history for which the permitted methods give anything from no weeks lost to many; the count is proved for each method.
9. For a fixed method and period the result depends only on the history, and not on the order in which weeks inside an averaging block are listed.
Optional: with a taper at rate t in place of the cliff edge (the government says it is exploring one), total income is monotone in earnings exactly when t is at most 100 per cent.

## Worked examples planned
The 4-4-5 pattern; the NHS £200 bonus (3.5.18); a pay-rise arrears lump sum (3.5.17); the year-averaging tribunal case (3.5.8); the carer over "by an average of 48p a week" (3.9.5); boundary cases at exactly the limit and one penny over.

## Points the designer already doubts
a. Regulation 6(2) decides the period over which a payment is "taken into account", and regulation 7 the date it is treated as paid. The design above works from a ready-made weekly history and does not model 6 or 7. In particular 6(2)(b) spreads a payment not made in respect of a period over a number of weeks found by dividing net earnings by (limit + 1p + disregards). The design's treatment of a one-off bonus (claim 4 and the NHS example) may therefore be wrong.
b. Whether averaging under 8(3) is properly modelled as fixed consecutive blocks, or should be a moving period, or a single period chosen once and then applied forward.
c. Whether a decision-maker may average where the result is worse for the claimant, so whether "averaging can cost weeks" describes something that can lawfully happen.
d. Whether the one-week lag interacts with regulation 7's "benefit week" so that the model's weeks are the wrong unit.
e. Whether "exact comparison, no rounding" is right, or some provision rounds weekly amounts.
