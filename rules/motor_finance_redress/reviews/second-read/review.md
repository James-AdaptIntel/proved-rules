[The second reader's report, as received, except that a closing line naming two scratch folders on the author's machine is left out.]

## Findings

1. **Gap (high confidence).** Where: README "Unfairness, loss and the remedy" (the bullet "Where the lender rebuts… no unfair relationship, no remedy and £0"); reviews/README source 1 ("Proved"); LAWS.bend `a_rebutted_unfair_relationship_gives_no_redress` (around line 1111). The claims prove £0 and no remedy. No claim reads the answer's `Info.unfair` field at all, so "no unfair relationship" is not proved. Evidence: I changed `info_from` in a scratch copy to `Info{high, very, rel, und, unfair(und), loss(…)}`, which reports `unfair_relationship: true` despite the rebuttal. `bend PROOF.bend` then printed ALL PROOFS CHECK. Only `test_the_unfairness_rebuttal` catches it. Fix: add a claim that `Info.unfair` is false under the rebuttal, wired to `assess_with`, plus a planted mistake. Otherwise say this part is tested.

2. **Gap (medium; a legal reading).** Where: README step 5 and Readings; rule.json `unfairness_rebuttal_shown`. Nothing says what happens when a rebuttal condition (5.3.14R) applies to one undisclosed arrangement but not another. 5.3.15R then leaves the presumption standing, and the model still counts the "explained" arrangement both for the commission repayment remedy (5.4.3R) and for the bar on the loss rebuttal (5.3.22R(4)). This is the source reviewer's own example (a rebutted tie beside a very high commission) and it changes the answer. The all-or-nothing reason in the record covers the unfairness finding, not the remedy. Fix: add a numbered reading. Tell users to enter `false` in that case and not to list the arrangement in `adequately_disclosed`.

3. **Gap (record overstates).** Where: README "Does the check catch mistakes?" ("the rounding of each figure the wrong way"); code 15 / challenges.json 36. The compensatory interest is never planted rounding the wrong way, and neither is the monthly payment. Evidence: in a scratch copy I set `bump`'s True branch to `0n`. The proofs refuse it (at `half_case`) and 23 worked examples change (80079 becomes 80078; 152409 becomes 152408). So it is catchable, but it is not planted and the record does not list it as left out. Fix: plant it (and payment rounding), or narrow the wording.

4. **Improvement.** Where: LAWS.bend `by_year_outside_2017_to_2020_gives_no_figure_unless_the_apr_is_minimal`, which is stated for `Conred5` only. For CONRED 6 under `by_year`, only "no multiplier" is proved (`the_by_year_multiplier_is_missing_in_conred_6`). Nothing states that the hybrid then gives no figure. Source 4's record says "for every year". Fix: state the claim for any scope.

5. **Improvement.** Where: MODEL.bend:12. It still says the direction of 1 July 2026 "suspends the calculation rules". In fact most of CONRED 5 and 6 are suspended, including the liability rules, with effect from 29 June. Source 14 is recorded "All fixed".

6. **Improvement.** Where: reviews/README code 12 and challenge 33 ("each can leave a case with no figure"). For `55_and_26` this happens only together with `by_year`. Example: *Johnson* facts dated 2015-07-29 with `by_year` give £2,404.32 under 39% and 10%, and no figure under 55% and 26%. The reason the stronger claim fails still stands; only the wording is loose.

7. **Improvement.** `by_year_with_a_minimal_apr_gives_nothing` is a special case of the older claim `an_apr_at_or_below_the_5th_percentile_gives_nothing`, but it counts among the 225.

## Under each heading

- **A.** Findings 1 and 3 above. Nothing else.
- **B.** The reasons for code 9, 17, 20 and 23 and source 7 are sound. I checked that check.py and CI rebuild, verify and test, and that the library's schema reader has no `uniqueItems`. Code 15 is finding 3.
- **C.** Findings 1, 4 and 7. I read mistakes 41, 47, 63–68, 73 and 74 against their claims; each makes its claim false.
- **D1. The £25,000 rule.** It is correct. Rounding up to whole thousands is the same as testing pence ≤ k × 100,000, and that equivalence is proved.
  - £25,000.00 on 5 April 2008 is a scheme case.
  - £25,000.01 and £25,999.99 are refused as `not_a_regulated_agreement`, adapted vehicle or not.
  - On 6 April 2008, £38,000 is in and £38,000.01 is above the limit, unless the vehicle is adapted.
- **D2.** The effect is right. One gap each: finding 1 (not proved) and finding 2 (a partial rebuttal is left unsaid).
- **D3.** README, `caution` and `applies_in` match the retained list and the order (effective 29 June, released 1 July).
- **D4.** Correct against Consumer Voice ground 3 and Table 11.
- **D5.** Nothing else, apart from finding 1.
- **D6.** Correct.
- **D7.** Nothing gets through wrongly or is refused wrongly. I tried getters, a Proxy, null prototype, class instances, Map, Date, repeated, sparse and typed arrays, `__proto__`, −0 (accepted as 0, which is harmless) and the edge dates.

## Confirmed

Sources 1 (bar finding 1), 2, 3, 4 (bar finding 4), 5, 6, 8, 9, 10, 11, 12, 13 and 14 (bar MODEL.bend:12). Code 1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18 (recorded as open), 19, 20, 21, 22 and 23. Counts: 225 claims (132 general, 93 single), 73 worked examples, 74 planted mistakes and 23 threshold cases all match the files.

## Things I could not check

- `--verdict`, the full mutation_check.py and the full test run.
- The PS26/3 "our 2021 ban" passage and the *Johnson* paragraph numbers.
- The 2,000 random cases.
