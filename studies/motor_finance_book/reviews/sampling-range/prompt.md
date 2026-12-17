# Independent audit: the sampling range in a browser tool that runs a rule over a synthetic book

You are an independent reviewer. The authors (a different model family from you) built a tool on a public web page. A visitor sets the shape of a book of UK motor finance agreements in a few numbers. The page makes a synthetic book of that shape from a seed, runs a deterministic rule (`assess`, not attached; treat it as a fixed function from one agreement's facts to an answer in pence, or a refusal) over every agreement under eight scenarios, and shows totals scaled to "per 1,000 agreements" or to a size the visitor types. Because the default run is 1,000 to 10,000 made-up agreements, the page also shows a range, "give or take £X", and says what that range means.

Your job is narrow: **is the range worked out correctly, and does the page say truthfully what it means?** A finance director may read these figures. Assume they will take every sentence at its word.

## What is attached

- `scenarios.mjs`: the scenarios, the totals, and `spreadOf`, which works the standard error the range comes from.
- `book.mjs`: how each synthetic agreement is drawn from the seed and the shape.
- `book-view.mjs`: every figure and sentence the page shows, as pure functions (`rangeText`, `rangeSentence`, `answeredText`, `rowsFor`, `viewModel`, the rounding).
- `book-run.mjs`: how the page puts a run together.
- `motor_book_browser.test.mjs`: the authors' tests, including the two on the range.
- `tool-output-as-rendered.txt`: the text a visitor sees for the default run, per 1,000 and scaled to 120,000.
- `repeated-runs.txt`: the authors' own check: many books of the default shape from different seeds, each with its figure and stated standard error, and how often one book's range holds the pooled figure and another book's figure. Check the arithmetic and the reading of it; do not take it on trust.

## Questions, in order of weight

1. **The working.** Is `spreadOf` a correct standard error of the mean per agreement, with refused agreements and agreements with no figure counted as nothing, as the totals count them? Is the paired working for a scenario's change correct? Is leaving out a scenario that gives no figure for some agreements the right call, and is it applied consistently with what the table then shows?
2. **Independence.** From `book.mjs`: are the agreements of one book independent, identically distributed draws, so that a standard error of this kind applies? Look for anything planted at fixed positions or fixed counts, anything shared across agreements, and any way the seed or the index makes draws depend on each other. Say which way any departure moves the true spread against the stated one.
3. **The sentence.** The page says: "give or take £X: a different book of this shape would give a figure in that range about 19 times in 20." Work out, for each of these readings, how often it is true, and say which reading an ordinary reader would take:
   - the long-run figure for this shape (a book without limit) lies in the range;
   - a second synthetic run of the same size, from another seed, shows a figure in the range;
   - an actual book of exactly the number of agreements the figure is stated for (1,000 in run A; 120,000 in run B) would total a figure in the range.
   Do this for run A (per 1,000, from 4,000 run) and run B (scaled to 120,000 from 4,000 run), and for the "Quicker" setting of 1,000 run. Give the coverage as a number in each case. If the sentence is false or ambiguous in any of them, give the smallest rewording that is true in all, in plain words a non-statistician can read.
4. **The normal approximation.** Per-agreement figures are many noughts and a spread of positive amounts. At 1,000, 4,000 and 10,000 agreements, is "2 standard errors, about 19 in 20" sound, including for a scenario's change? At what size or shape does it stop being sound, and can the form produce such a shape (a very small share of agreements with a figure, for instance)? `rangeText` shows nothing when the range rounds below 50p or the standard error is 0: can that hide a case where the page should say the sample is too small to tell?
5. **Rounding and counts.** Totals are shown to 3 significant figures, ranges to 2, counts to 3. Find any pair of figures on the page that a reader would expect to add up or agree and that do not (the rendered text has "answered 953 and refused 48" of every 1,000, and "answered 114,000 and refused 5,700" of 120,000). Is a percent change shown without a range a problem? Is "47% of it" safe?
6. **What the range is not.** The page says the range "is about the sample of made-up agreements, not about the rule or any lender's book", and the column is headed "How far the sample can be trusted". Could a reader still take the range for the uncertainty in a real book's redress? Is there a sentence that should be there and is not? Is anything said about the range that is stronger than the working supports?
7. **The tests.** Do the two tests on the range test the claim the page makes? Name the weakest and what a test that could fail would look like.

## Rules for your reply

- Work strictly from the attached files. If you need something that is not attached (the rule's `assess`, for instance), name it, mark any finding that depends on it **blocked**, and carry on with the rest. Never abandon the audit.
- For each finding give: what the page or code says (quoted exactly, with the file and function), what is wrong, a concrete input or reading that shows it, and the smallest change.
- Split code findings into **Valid-input findings** (a shape the form accepts) and **Refusal findings** (an exact malformed input), each with the exact input.
- Do the sums. Where you state a coverage, show the working in a line or two.
- No style advice, no feature requests. Order findings highest impact first.
- Include a section **Leads (unverified, from memory)** for anything you suspect but cannot show from the files. It may be empty.
- End with **The five hardest points checked**, even if you found faults.
