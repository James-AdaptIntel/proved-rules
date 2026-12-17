# Confirming pass: the sampling range in the book tool, after the fixes

You reviewed this tool's sampling range earlier today. Your review is attached as received (it was cut off at the length limit in finding 9). Also attached: what the authors did with each finding, the changes as a diff, the default run as now rendered, the tool's own output on three further inputs, and the repeated-runs check you saw before.

**Keep the whole reply under 1,100 words. Start with the table. Do not restate the first review or show working that has not changed.**

1. A table: each of findings 1 to 9, one of *resolved / partly resolved / not resolved / made worse*, and at most one line of reason.
2. The new sentence: "give or take £X: the average over many books of this shape lies within that range of this figure about 19 times in 20. Any one book would differ by more." Is each half true for every size run (1,000, 4,000, 10,000) and every scale (blank, 10, 120,000)? Is there any reading a finance director could take that is false? If so, the smallest rewording.
3. The screen at 30 moved, in `spreadOf` and `rangeText`/`rowsFor`: any fault in how `moved` is counted or applied (base against change, the headline, a change of exactly nothing)? Is anything now said that is stronger than the working supports?
4. The counts: is "refused rounded to 2 significant figures, answered = size less refused" safe for every size the scale box accepts (whole numbers from 1 to 1,000,000,000)? Give the exact input for any case that misleads.
5. Any new fault the changes introduced. Quote the line.
6. What you would have said about the tests (question 7 of the first prompt), in at most four lines, given the test changes in the diff.

Work strictly from the attached files; name anything missing and mark what depends on it **blocked**. No style advice. End with one line: **Leads (unverified, from memory):** and any, or "none".
