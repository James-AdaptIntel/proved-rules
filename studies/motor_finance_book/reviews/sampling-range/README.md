# Outside review: the sampling range the page shows

The motor finance page on provedrules.com runs this study in a browser on a synthetic book of a
shape the visitor sets, and shows a range, "give or take £X", beside each figure. On 15 December
2026 an outside model, OpenAI GPT-6.3 Astra (`openai/gpt-6.3-astra`, through OpenRouter), was
asked whether that range is worked out correctly and whether the page says truthfully what it
means. It was sent `scenarios.mjs`, `book.mjs`, the page's own code for its figures and
sentences, the tests, the text of a default run as rendered, and the repeated runs below. It
could not run the code and was not sent the rule's `assess`.

| File | What it is |
|---|---|
| [`prompt.md`](prompt.md) | The questions, as sent |
| [`review.md`](review.md) | The reply, as received. It was cut off at the length limit part way through its ninth finding, so its view of the tests in that pass was never received |
| [`confirm/prompt.md`](confirm/prompt.md), [`confirm/review.md`](confirm/review.md) | The confirming pass on the changes, as sent and as received |
| [`repeated-runs.txt`](repeated-runs.txt) | 60 books of 1,000 agreements, default shape, seeds 1 to 60: how often a book's range holds the pooled figure, another book's figure, and a separate book of 1,000 |
| [`repeated-runs-second-shape.txt`](repeated-runs-second-shape.txt) | The same for a second shape, for the four rows the page gives a range for |
| [`repeated-runs.jsonl`](repeated-runs.jsonl), [`repeated-runs-second-shape.jsonl`](repeated-runs-second-shape.jsonl) | Each book's mean and standard error, as `spreadOf` returned them |
| [`coverage.mjs`](coverage.mjs), [`coverage-second-shape.mjs`](coverage-second-shape.mjs), [`analyse.py`](analyse.py) | What made them |

The two passes cost about $0.55 and $0.18.

## What the review found

The standard error is worked correctly. The sentence about it was not true as a reader would
take it. The page said "a different book of this shape would give a figure in that range about
19 times in 20". The range is a range for the long-run average for the shape. Measured on the
60 books, for the rules as made:

| What the range is taken to hold | How often it did |
|---|---|
| The figure pooled over all 60 books | 56 of 60 books (93%) |
| Another book of 1,000 from a different seed | 82% of pairs |
| A separate book of 1,000, against the range of a run of 4,000 (the page's default view) | 517 of 840 (62%) |

The measurement was made before the review was sent, and the review's own working gives 95%,
84% and 63%. On a second shape (agreements of 2014 to 2021, 70% on PCP, commission from 20% to
50% of the charge), run after the confirming pass asked what the claim had been measured on,
the pooled figure lay inside a book's range in 56 to 59 of 60 books for the rules as made and
the three disputed points the page gives a range for.

## What was done with each finding

1. **The sentence claimed more than the range holds.** Right. Now: "the average over many
   books of this shape lies within that range of this figure about 19 times in 20. It is not a
   forecast for any one book." A first rewording ended "Any one book would differ by more"; the
   confirming pass found that could be read as saying another book falls outside the range,
   which most do not, and it was taken out.
2. **The repeated runs contradict the sentence.** Right, and answered with 1. The reviewer's
   limits on the check stand: the pooled figure is not independent of the books tested, the
   pairs are not independent trials, and 60 books cannot show exact calibration.
3. **Two standard errors are not a 19 in 20 range where a change moves few agreements.**
   Right. Two open readings that move 13 and 26 agreements in 10,000 on the published book
   held the pooled figure in 70% and 67% of books. `spreadOf` now returns `moved`, and below
   30 moved the page gives no range and says there are too few. The 30 is a screen, not a proof
   of coverage; it counts how many agreements moved, not how unequal their amounts are.
4. **A reader could still take the range for the uncertainty in a real book.** Right in part.
   The note under the table now says that running more agreements tends to narrow the range
   and tells you nothing more about a real book or about the agreements the rule refuses. The
   column heading was left as it was.
5. **The working is right; say what the denominator is.** Held. The page says beside the total
   how many of every 1,000 agreements were answered and how many refused, and that the totals
   are for the agreements answered.
6. **A change needs a figure on both sides.** Right. Where the rules as made give no figure
   for some agreement, no change and no range is shown. On the published book that does not
   happen.
7. **The agreements are independent only as far as the generator is.** Held: nothing to
   change. Each agreement has its own stream from the seed and its index, and nothing is
   planted at fixed positions or in fixed counts. The repeated runs use different seeds.
8. **Counts and rounding.** Right. "Answered 953 and refused 48" of every 1,000 did not add
   up. The refused count is now rounded once, to 2 significant figures, and the answered count
   is the size less that. The note now says what is rounded to what, and that figures rounded
   each on their own may not add up exactly. The scale box takes sizes from 100.
9. **Percents and the share before April 2014.** Held: the review found them safe as
   descriptions of the sample. The note now says that a disputed point's range is the range of
   its change, not of its total.

Not checked by a further pass: the last round of small edits (the sentence's ending, the
single rounding, the smallest scale, the words of the headline's screen, the row in 6 and the
note in 9). They were checked by the authors and by the tests.
