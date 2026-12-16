| Finding | Verdict | Reason |
|---|---|---|
| 1. Prediction coverage | Partly resolved | Correct target now identified, but the new final sentence is false as written. |
| 2. Repeated runs | Partly resolved | The evidence supports the revised target, not the assertion about any one book. |
| 3. Sparse changes | Partly resolved | Sensible screen, correctly applied to observed changes; 30 does not establish coverage. |
| 4. Real-book interpretation | Partly resolved | Stronger disclaimer, but the headline still makes an unsupported prediction. |
| 5. Denominator | Not resolved | Calculation remains correct; the distinction between generated and answered denominators remains implicit. |
| 6. Missing base figure | Partly resolved | Change range suppressed correctly; the potentially invalid monetary change remains. |
| 7. Independence | Resolved | No change required; distinct seeds used, subject to the original simulation assumption. |
| 8. Counts and rounding | Partly resolved | Complementary counts reconcile, but forced minimum and double rounding introduce errors. |
| 9. Percentages and shares | Not resolved | Sample percentages remain defensible; the scope of the pound margins remains unidentified. |

## 2. Is the new sentence true?

**First half:** approximately defensible for sufficiently well-behaved results, not established universally.

The target is now correct. Changing the scale does not change the underlying confidence coverage before rounding. However, the evidence does not establish approximately 95% coverage for every permitted shape passing the screen, at any of the three run sizes.

**Second half:** false as written at every combination.

| Agreements run | Blank (1,000) | Scale 10 | Scale 120,000 |
|---:|---|---|---|
| 1,000 | False | False | False |
| 4,000 | False | False | False |
| 10,000 | False | False | False |

“Any one book would differ by more” can reasonably mean that another book would fall outside the stated range. The supplied check actually puts 517 of 840 separate 1,000-agreement books **inside** the 4,000-run range.

Even interpreting it as a comparison of typical variability requires care. At scale 120,000, a new book's own variation about the long-run figure is smaller than the simulation error of any of the three run sizes. The uncertainty in its difference from the simulation estimate is larger, but that is a different statement.

**Smallest safe replacement:**

> Give or take £X: this is an approximate sampling margin for the long-run average result of books of this shape. It is not a prediction for any one book.

If retaining the frequency claim:

> Where the approximation holds, ranges calculated this way contain the long-run average about 19 times in 20. This is not a prediction for any one book.

## 3. The 30-moved screen

| Case | Assessment |
|---|---|
| Base | Counts strictly positive contributions, as documented. |
| Change | Correctly counts nonzero paired differences, including decreases. |
| 1–29 moved | Numerical range withheld; explanatory text supplied. |
| Exactly 30 | Eligible for a range, subject to the existing SE and monetary checks. |
| Zero moved | Correctly says “No change in this sample” for a comparable change. |
| Nonzero movements cancelling exactly | Correctly distinguishes zero aggregate change from zero agreements moving. |
| Headline | Correctly avoids appending the coverage sentence to the insufficient-count explanation. |

One wording defect: the base explanation counts agreements “with a figure”, whereas `v > 0` counts agreements **with a positive figure**. A calculated zero is still a figure.

The threshold screens frequency, not concentration. Thirty movements, one overwhelmingly larger than the other 29, can still give an unreliable normal approximation. Screening on observed movements also means coverage among displayed ranges needs separate validation.

**Blocked:** No repeated-run results conditional on passing the screen, distribution of individual contributions, or `assess` implementation. The unconditional public frequency claim remains stronger than the evidence.

## 4. Counts

**Not safe across the accepted domain.**

Using published defaults, seed `2026`, run `4000`, and the refusal breakdown inferred in the first review:

| Scale | Underlying scaled refusals | Displayed answered | Displayed refused |
|---:|---:|---:|---:|
| 1 | 0.0475 | 0 | 1 |
| 10 | 0.475 | 9 | 1 |
| 2,200 | 104.5 | 2,090 | 110 |

At scale 1, the page implies a 100% refusal rate while displaying a positive monetary total. At 10, it implies 10% rather than 4.75%.

At 2,200, direct rounding of 104.5 to two significant figures gives **100**, not 110. The intermediate integer rounding creates the discrepancy.

The supplied 400-run, scale-10 rendering independently demonstrates the small-scale problem.

A minimum scale of 100 would remove these particular small-scale examples but not the double-rounding defect or the general problem of forcing rare refusals to one.

## 5. New faults introduced

The offending lines are:

> `const refused = Math.max(1, sig(Math.round(scaled(base.refused, run, unit)), 2));`

Forced minimum and double rounding, as above. Round directly to the intended precision; where a positive scaled count is below one, report the proportion or fractional estimate rather than forcing an integer.

> `Any one book would differ by more.`

Unsupported universal assertion. The revised `spreadOf` comment repeats it.

> `tooFewText(spread[s.key], 'with a figure')`

Misidentifies the base screen's numerator.

> `Running more agreements narrows it`

True as a general tendency, not guaranteed for an individual rerun: the estimated standard deviation can increase as more agreements are sampled.

## 6. Tests

**Blocked:** The supplied diff contains no test-file changes; neither the revised suite nor its execution results are attached.  
The renderings demonstrate some branches, not threshold boundaries or calibration.  
Require tests for 0/29/30 movements, cancellation, missing base figures, headline suppression and count-rounding boundaries.  
Validate coverage among displayed ranges across supported shapes and run sizes, using an independent reference.

**Leads (unverified, from memory):** none
