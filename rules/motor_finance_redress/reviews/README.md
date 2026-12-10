# Outside reviews

This rule was read by a second model from a different maker (Google Gemini 4 Neon,
`google/gemini-4-neon`, called through OpenRouter on 9 December 2026), twice: once against
its sources, and once as a code audit. The reviewer was told the proofs already passed and
was asked to look for what a proof cannot show: where the rule parts from the wording,
where a claim says less than its plain-words sentence, where the code or the tests do less
than they say, and what a reader is not told. A confirming pass by the same model gave no
reply, and a second reader of the authors' own (Claude Opus) read the changes instead.

Every finding was then checked against the sources or by running the code before anything
was changed. Where a finding was not taken, or taken only in part, that is said below.
Every finding is also an entry in [`challenges.json`](../challenges.json) (11 to 44).

Each folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the changes below, so they will not always match the files here.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`sources/`](sources/) | The rule, its claims, its page, its wrapper and its examples against the two FCA instruments, the policy statement, the Upper Tribunal's order and directions, the FCA's list of the rules kept in force, two FCA pages, the four statements of grounds and *Johnson* | $1.79 |
| [`code/`](code/) | The model, the claims, the wrapper, the description, the examples, the tests, the planted mistakes and the library's check of them, and the build script | $1.39 |
| [`code/continuation/`](code/continuation/) | The same files, asked for what the first reply did not reach | $1.20 |
| [`confirm/`](confirm/) | The files after the changes below, with this record of them: asked three times, no reply (below) | $5.73 |
| [`second-read/`](second-read/) | The same, read by a second reader of the authors' own (Claude Opus), which could run the code | none outside |

The first reply to the code audit stopped at its length limit in the middle of finding 17.
The same files were sent again with that reply, asking only for further findings, numbered
from 18, and the parts of the audit it had not reached. `code/continuation/review.md` is
that reply, and it is complete.

The source texts sent with the review against the sources are not reproduced here. Every
source can be read at the address in this rule's [README](../README.md). Two of the
excerpts sent were cut wrongly: the one from the policy statement's first technical annex
stopped before Table 11, and the one from the policy statement had no passage with the
words "our 2021 ban". The reviewer said so (finding 7 below). That was a fault in what was
sent, not in the rule, and the confirming pass was sent the right excerpts.

## Against the sources: what was done with each finding

1. **The lender's rebuttal of the presumption of unfairness (CONRED 5.3.14R, 5.3.15R) was
   not modelled or mentioned.** Right. A new fact, `unfairness_rebuttal_shown`, says the
   lender has rebutted the presumption for every arrangement not adequately disclosed;
   5.3.15R lets a rebuttal stand only where one applies to each failure, so it is all or
   nothing. With it there is no unfair relationship and £0. Proved, with two planted
   mistakes and two worked examples.
2. **An agreement made before 6 April 2008 with credit over £25,000 was not regulated, so
   is not a motor finance agreement (the Note to the table in CONRED 6.1.18R).** Right, and
   the most serious finding: a worked example paid £3,074.63 on £40,000 of credit in
   January 2008. Such an agreement is now not a scheme case, with the reason
   `not_a_regulated_agreement`, whether or not the vehicle was adapted. Proved, with two
   planted mistakes and five worked examples at and around the edges.
3. **The page said interest counts the last day and not the first; the model counts the
   first.** Right about the page. CONRED 5.4.34R does not say which end counts and the
   total of days is the same, so the model is kept and the page corrected, with what the
   other choice changes.
4. **`by_year` outside 2017 to 2020 gives £0, not no figure, where the APR is at or below
   the 5th percentile, and its claims were too narrow.** Right. The page and `rule.json`
   say so, and claims now prove both for every year.
5. **What is in force during the suspension was overstated.** Right. The page and
   `rule.json` now say most of the scheme is suspended, and which parts of CONRED 5.2 the
   Tribunal's list keeps, with the footnotes that narrow two of them.
6. **Four claims on the page were wider than those proved.** Right. Each is now proved as
   stated, or the page is narrowed; the walk through the calendar is proved on single
   spans and tested on all others, and the page says so.
7. **`by_year` is an illustration, not what Consumer Voice ground 3 asks for; and the
   annex excerpt lacked Table 11.** Right on the first: four switches are now called
   illustrations, and ground 3 is described in its own words. The second was a fault in
   the packet, above.
8. **Rounding each payment moves D by more than a few pence.** Right. The page now says by
   how much, up to about £1.20 over 120 months, and gives the £592 example's figures.
9. **"Half of C plus D" reads as C/2 + D.** Right. Reworded everywhere.
10. **The command the page gives for printing the worked examples stopped at the first.**
    Right. Fixed, with a test.
11. **Two worked examples misstated a citation or a rule.** Right. Both corrected.
12. **Things that change real answers were not on the page.** Right on each: balloon
    payments, missed payments, the further conditions taken as decided, the interest worked
    out again once the consumer accepts (5.4.38R(1)), the definition of the lowest rate
    (5.2.19R(5)), and the rule's own words for the payments made (5.4.21R).
13. **The grounds say more than the switches show.** Right. Mercedes-Benz ground 3, the
    removed rebuttal Consumer Voice challenges, and the narrower outcomes several grounds
    ask for are now described or listed as left out.
14. **Smaller faults on the page, in comments and in `rule.json`.** All fixed.

## The code audit: what was done with each finding

1. **The command for the worked examples stopped at the first.** As finding 10 above.
2. **The wrapper read each fact more than once, so an input that answers differently each
   time could pass a check with one value and reach the model with another.** Right. Each
   fact is read once into a copy, with a test that builds such an input.
3. **`by_year` outside 2017 to 2020.** As finding 4 above.
4. **Planted mistake 41 did not make its claim false.** Right. It now names a claim it does
   make false.
5. **Planted mistake 47 did not make its claim false.** Right, as 4. Every other mistake
   was then read against its claim; three more needed a new claim after the other changes.
6. **The test of every year's limits skipped CONRED 6 in 2014 and asserted no outcome.**
   Right. Fixed.
7. **An unfilled placeholder on the page.** Right. Filled.
8. **`rule.json` allowed three disclosed arrangements; the wrapper took any number.**
   Right. The wrapper refuses one named twice. The library's reader of `rule.json` has no
   rule for repeats, so the wrapper's check is what enforces it.
9. **The walk through the calendar was not proved, a claim tested unused code, and the
   interest divisor was not pinned.** Right. The unused code is gone; the walk is proved
   on single spans whatever the rates, with a planted mistake. Taken in part: the interest
   divisor, 10,000 × 365 × 366, is too large for the checker to compare, so it is a
   definition, read, and the page says so.
10. **The remedy was proved over a function the answer never used, and the figures were
    not tied to the answer.** Right. The unused function is gone; the remedy, the hybrid
    figures, cap 3 and the reasons a case is not a scheme case are proved over the answer
    itself, with planted mistakes.
11. **No limit could not be told from a limit of nothing before 6 April 2008.** Right. Two
    claims now tell them apart, with a planted mistake.
12. **The switch comparisons pass wherever either side has no figure.** Right. For
    `every_case` and `eight_percent` a stronger comparison is proved: wherever the rules as
    made give a figure, so does the switch, and never a smaller one. For `55_and_26` and
    `by_year` that does not hold: `by_year` gives no figure in a hybrid case outside 2017
    to 2020, and with `by_year` set, `55_and_26` can turn a commission repayment case into
    a hybrid one with no figure. The page says their comparisons hold wherever both give
    one.
13. **Quashing the redress rules was not proved to change nothing for agreements that are
    not scheme cases.** Right. Proved for every answer where the rules as made find no
    loss.
14. **The rounding up to pounds and thousands was checked on four values.** Right. Proved
    for every figure.
15. **Kinds of mistake not planted.** Taken in part. Eleven planted mistakes were added.
    Mistakes in the payment's settings (34 bits, 48 steps, the digit base) are refused by
    the proofs, but the payment never reaches its limit within the wrapper's range, so they
    change no answer and the check, which needs a worked example to change, cannot count
    them.
16. **Refusals and switch combinations untested, and a loose assertion.** Right. All
    added or tightened; every refusal was already made.
17. **The build script does not run the second checker or the tests.** Not taken. The
    library's check, run on every push, rebuilds each module from `MODEL.bend`, compares
    it with the committed one, runs the proofs with the second checker and runs the tests.
18. **`mutation_check.py` reads names in the comment before a proof as part of the proof
    before it.** Right, and a fault in the library's shared code. It is fixed in a separate
    change to `mutation_check.py` (pull request 17, now merged), which changes no result
    for this rule.
19. **The wrapper took a `Date`, a `Map` or a regular expression as readings, and could
    crash when imported.** Right. Anything but a plain object is refused, with tests, and
    the import is fixed.
20. **No claim pinned the payment's own settings.** Taken in part. 48 steps, 34 bits and
    the digit base are pinned. The rate divisor, 120,000,000, is too large for the checker
    to compare; it is a definition, read, and the page says so.
21. **Worked examples missing for Table 11's 2020 figure, cap 3 at £0 and partial
    disclosure, and no test of the hybrid at the largest commission.** Right. Four
    examples and 24 test cases were added.
22. **Stale names and notes.** Right. Fixed.
23. **The answer works out figures it then discards.** Not taken. The wrapper answers about
    600 agreements a second, and the claims are stated over the stage that decides, with
    the figures as its arguments. Working them out only where needed would change the shape
    every claim is stated over, for speed no use of the rule needs.

## The confirming pass

The changed files were sent to the same model with this record, asking whether each change
does what the record says and what the changes may have broken. It was sent three times and
gave no reply: each time it spent the provider's limit of 65,536 tokens thinking and wrote
nothing. Asking for more tokens, and then for a limit on its thinking, made no difference,
and the attempts were stopped at $5.73. [`confirm/no-reply.md`](confirm/no-reply.md) gives
the three tries.

## A second reading

The same request was then given to a second reader of the authors' own (Claude Opus),
which could run the code and try planted mistakes of its own. It is not from a different
maker, as the outside review is, so it is kept apart from that review. Its report is in
[`second-read/`](second-read/). It confirmed every change in the record but the ones
below, found the counts on the page right, and found no input the wrapper takes or refuses
wrongly. Each finding is an entry in [`challenges.json`](../challenges.json) (45 to 51).

1. **"No unfair relationship" under the rebuttal was not proved.** Right: the claims proved
   £0 and no remedy, and a model that reported an unfair relationship anyway passed every
   proof. Two claims now prove that the answer reports no unfair relationship where the
   rebuttal is shown, on every path of the answer, and a planted mistake that reports one
   is refused.
2. **Nothing said what happens where a condition for rebuttal applies to some failures and
   not others.** Right. The page now sets it out as reading 13 and `rule.json` says the
   same: the fact is false, the relationship unfair, and every undisclosed arrangement
   still counts for the remedy, with what the other reading would change.
3. **The page said each figure's rounding is planted the wrong way; the interest and the
   payment were not.** Right. Both are now planted rounding down in place of half up;
   each is refused and changes more than 30 worked examples.
4. **The claim about `by_year` outside 2017 to 2020 was stated for CONRED 5 only.** Right.
   A claim now proves it for any scheme and year without a multiplier, and another for
   CONRED 6 in every year.
5. **A comment in `MODEL.bend` still said only the calculation rules are suspended.**
   Right. Corrected.
6. **The record said `55_and_26` can leave a case with no figure; it can only with
   `by_year` set.** Right. The wording here and in the challenge record is corrected, with
   the reviewer's example: the facts of *Johnson* dated 29 July 2015 under `by_year` give
   £2,404.32 under 39% and 10%, and no figure under 55% and 26%.
7. **One claim was a special case of another, and was counted.** Right. It is removed.

The rule now has 228 claims (135 that hold in every case and 93 about a single case), 73
worked examples and 77 planted mistakes.

## Testing the assumptions: DeepSeek and Gemini

On 10 December 2026 two models from other makers, DeepSeek V4.1 Flash and Google Gemini 4
Neon, were each asked to test every assumption in the rule. The request names commit
`72f6caf`, the rule as pull request 24 merged it; that commit is `b85b517` on `main` now,
with the same files. Neither could run the code, so each finding
was treated as a claim to test, and was checked against the sources or by running the rule
before anything changed. Pull request 28 had been merged in between, and each was checked
against that too.

| Folder | Reviewer |
|---|---|
| [`assumptions-deepseek/`](assumptions-deepseek/) | DeepSeek V4.1 Flash |
| [`assumptions-gemini/`](assumptions-gemini/) | Google Gemini 4 Neon |

Each finding is an entry in [`challenges.json`](../challenges.json) (60 to 81). Two more,
found by running the rule over a made-up book of agreements, are 82 and 83.

### DeepSeek: what was done with each finding

1. **`scheme_1` quashed gives "not a scheme case" with no reason.** Partly right. The figure
   fields were right and `no_figure_because` gave the reason. The page and `rule.json` now
   say what is blank under the switch.
2. **£0 below the 5th percentile is applied to hybrid cases only.** Partly right: it was a
   choice the page had not stated. Now reading 23, with the other reading's £0 in place of
   £3,597.78.
3. **Two agreements for one vehicle are not added up.** Right, and left out. Now named.
4. **Cap 3's interest runs from the day of the agreement.** Not taken. CONRED 5.4.21R(2)(b)
   and 5.4.34R(2)(a) say it does.
5. **Commission repayment asks for the commission itself to be undisclosed.** Not taken on
   the figure: CONRED 5.4.3R(1) asks for it. Reading 8 now gives the other reading,
   £2,703.25 in place of £1,594.72.
6. **No number is traced to its source for a program to read.** Open.
7. **Nothing pins the day interest runs from.** Partly right: changing it broke a proof, but
   no claim said it. Two claims now do.
8. **No charge for credit with an APR above nothing is accepted.** Right. Refused.
9. **Only one reason for "not a scheme case" is given.** Right. `rule.json` states the order.
10. **A refusal could come with no message.** Not taken. Each of the model's six has one.
11. **`scheme_1` quashed gives no figure where the rules as made give £0.** Not taken. It is
    meant and proved.
12. **A blank flag under `liability_rules` quashed reads as a finding.** Partly right. The
    page and `rule.json` say it is not one.

### Gemini: what was done with each finding

1. **A part settlement that cut the instalments could not be entered.** Right. Fixed: the
   case gets £1,038.53.
2. **With no schedule, settlement figures and instalments use different monthly rates.**
   Partly right: the rule follows the words of both sources. Reading 17 gives the other
   reading, £1,743.30 in place of £1,589.54.
3. **A fee paid at signing could not be entered.** Right. `fee_paid_at_signing_pence`: the
   case gets £199.65.
4. **One date for the settlement figure and for the interest.** Partly right. `paid_date`.
5. **`rule.json` misstated when cap 3 is missing.** Right. Corrected.
6. **No charge for credit with an APR above nothing.** As DeepSeek 8.
7. **Section 95A(2) compensation, and regulation 4(2).** Partly right. What to give as the
   sum paid is now said, and reading 18 gives the regulation 4(2) figure.
8. **`figures_on_file` is empty.** As DeepSeek 6.
9. **Searches, day counts, the £1 tolerance and the settings have no claim.** Partly right:
   the settings had claims already. The rest now have claims and planted mistakes.
10. **A missing attribution, and a test written as "differs from".** Right on the first. The
    second is kept: the runner refuses the only input that would show it.

Their tables of assumptions raise nothing beyond these findings. Gemini's five hardest cases
are its findings 1 to 3 and two long agreements, which match the rule to the penny:
£4,117.80 and £3,403.61.

## Found on a made-up book

Running the rule over a book of made-up agreements, one schedule setting at a time, turned
up two things.

1. **`contract_rate` `twelfth` refused most contracts, the page's own example among them.**
   Right. With that setting a schedule may now fit at either monthly rate.
2. **`part_settlement` `instalment_only` lowers some figures.** As readings 18 and 20 have
   it. Reading 18 now says so, with a case.
