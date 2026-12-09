# Outside reviews

Each piece was read against the law by a second model from a different maker (Google
Gemini 4 Neon, `google/gemini-4-neon`, called through OpenRouter on 8 December 2026). The
reviewer was told the proofs already passed and was asked to look for what a proof cannot
show: where the rule parts from the wording, where a claim says less than its plain-words
sentence, and what a reader is not told.

Every finding was then checked against the code and the wording before anything was
changed. Some were wrong, and those are marked.

Each folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the fixes below, so they will not always match the files here.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`design/`](design/) | The design for the earnings model (`DESIGN.md`), before anything was built | $0.45 |
| [`code/`](code/) | The earnings model as built: code, claims and method | $0.80 |

## Carer's Allowance, the design: what was done

The first finding changed the design. The draft left out regulations 6 and 7 of the 1996
Regulations (which weeks a payment belongs to) and so got the number of weeks wrong for
monthly pay and for a one-off bonus. The model as built starts from those two regulations.
The second review, below, went back over all eight findings from this one.

## Carer's Allowance, as built: what was done with each finding

1. **Disregarded weeks feeding an average.** The claim is narrowed and both readings are
   stated. The behaviour is unchanged.
2. **Averaging periods running past the weeks supplied.** Taken. The model now declines to
   average them and the runner refuses them.
3. **Which limit is used to spread a one-off.** Taken. It is the limit in force when the
   payment is due.
4. **Claims shown as general that were not.** Taken in part. The claims on the conditions
   for averaging, whole cycles, absences and the allowance are now general, and the page
   says which claims are about one step. The claims about the cliff and the row on a rise
   in the limit stay as they were: they were checked and say what the page says.
5. **Care charges, and which figure to enter.** Taken in the wording. They are still not
   worked out by the program.
6. **Sources not in what was sent.** The guide was re-read in its current copy.
7. **Behaviours not stated.** Taken. Two one-offs moved into the same weeks are now
   refused.
8. **Exact fractions outgrowing JavaScript numbers.** The built module stops and does not
   answer wrongly, and the runner reports a `RangeError`.
9. **Method.** Planted mistakes added for the order of averaging and where a period
   starts. A change of work pattern part-way and leaving out an unusually high week remain
   unmodelled, and the page says so.
10. **Safeguards for a public calculator.** Not a matter for the model. They were carried
    into the design of the calculator page.
11. **Rounding in two working notes.** Taken.

## The review of all five rules: what was done with each finding

An outside review that went through all five rules was passed on by James on 9 December
2026. It is kept as it was received in
[`reviews/all-rules/review.md`](../../../reviews/all-rules/review.md) at the top of the
repository. This project did not send for it, so there is no prompt and no cost to record,
and which model wrote it is not recorded. Four of its findings are about this rule. Each
was checked by running the code before anything was changed, and each is an entry in
[`challenges.json`](../challenges.json). The numbers in brackets are the review's own.

1. **Adding weekly amounts can outgrow the numbers JavaScript holds (3.1).** Right, and a
   realistic case was found before anything was changed: a monthly salary beside a second
   job paid for runs of 10, 14, 9 and 11 days, averaged over 13 weeks, was refused as too
   large to work out exactly. Simpler mixes (a month, two runs and a one-off over five
   weeks; a 4-4-5 pattern beside a monthly job) were answered. Taken. Where neither period
   divides into the other, the sum is now put over the smallest number both divide, and
   the case is answered: at £716.04 a month no week is lost, and at £716.05 all 13 are.
   Both are worked examples. Two claims about single sums and two planted mistakes were
   added, and the test against Python's exact fractions now covers periods that share a
   divisor and checks the number the model finds to divide both. The refusal stays for
   figures that are still too large. That the adding is exact remains tested, not proved.
2. **Two regular payments from one employer that both cover the week a one-off is due in
   (3.2).** Right. Payments covering weeks 0 to 4 and 2 to 7 with a £300 bonus due in week
   3 put the bonus in week 5, beside the second payment. Taken. The bonus now starts after
   the last of the covering payments to end, in week 8. Two claims proved for every case
   were added (it waits for the later of two; a regular payment that does not cover the
   week moves nothing), with a worked example, two planted mistakes and a sentence under
   "Overlaps". A one-off is still not moved a second time, and the runner's two refusals
   work as before.
3. **The test for averaging compares exact figures, before rounding (3.3).** True: months
   of £866.67, £866.68 and £866.67 all come to £200.00 a week and a fraction, and count as
   two changes. Kept as it is. Regulation 5 rounds whichever way helps the claimant, and
   which way that is cannot be known before the average is taken. The gateway reading now
   says this and names the other reading, and the case is a worked example.
4. **Moving the week of a limit change also moves the limit a one-off is spread by
   (3.4).** Right. A £400 one-off due in the week the limit rises from £196 to £204 is one
   week of £400 with the rise entered in that week, and two weeks of £200 with it entered
   a week later. No new input was added, because `spread_limit_pence` already holds the
   spread still. The reading now says so, and three worked examples show the rise entered
   in each week and the spread held.

The rule now has 58 claims (42 that hold in every case and 16 about a single case), 78
worked examples and 34 planted mistakes.

## A second review of the code: what was done with each finding

A second outside review of this rule's code, passed on by James on 9 December 2026, is kept
as it was received in [`second-outside/review.md`](second-outside/review.md). It read the
rule as it stood at commit `ae4c6c1`. This project did not send for it, so there is no
prompt and no cost to record, and which model wrote it is not recorded. Every finding was
reproduced by running the code before anything was changed, and each is an entry in
[`challenges.json`](../challenges.json) (17 to 24). The numbers in brackets are the review's
own.

1. **Spreading a payment with no period a penny at a time (1.1).** Right: a £200 bonus
   spread by a limit of 0 ran out of call stack, and a £1 million one-off took 348 ms.
   Taken. `whole` is now Bend's own division, which the built module runs as one step. The
   claims about it (13 and 15) are proved from lemmas about that division, copied into
   `NAT.bend` from `app_scam_reimbursement`, where they were first proved; the proofs that
   counted out the old `whole` are gone. Both cases now take under a millisecond, and a
   test runs them. The largest amount the module takes, spread at 1p a week, is refused at
   once as too large to compare exactly.
2. **Limit changes checked only when they fell within the weeks assessed (1.2).** Right.
   Every change is now checked first, and `from_week` must be a whole number of at least 0.
   The review suggested 1; 0 is kept because a one-off due in week 0 is spread by the limit
   in force that week.
3. **Facts a payment's period does not use were ignored (2.1).** Taken: refused.
4. **No bounds on weeks, lists or numbers (2.2).** Right: 10,000 weeks ran out of call
   stack, and Node ran out at 4,000 weeks with an average. Taken: `weeks` and every list at
   most 1,000 and every number at most 2^48 − 1, in the runner and in `rule.json`, as in
   the scam rules.
5. **Facts the input does not have were accepted when `assess` was called directly
   (2.3).** Taken, at every level.
6. **Where the rule applies (2.4).** Taken: `applies_in` says England and Wales, and the
   page names Scotland and Northern Ireland among what is left out.
7. **An average applied past the weeks supplied (3, first point).** Taken: refused.
8. **Whether averaging is open is worked out twice (3, second point).** True and kept. The
   runner calls `averaged`, the function the claims are about, and the second pass is a
   scan of at most 1,000 weeks.

The review's last point, that the calculator page on the website still gave the old counts
of claims and worked examples, is about the website, not this repository, and is dealt with
there.

The rule still has 58 claims, 78 worked examples and 34 planted mistakes.

## The copyright wrapper review, applied here

The review of the copyright rule's wrapper and `rule.json`
([`reviews/cdpa-wrapper/review.md`](../../../reviews/cdpa-wrapper/review.md) at the top of
the repository) asked whether a runner imported on its own checks its facts as the library
does. James asked for the same to be done here. Every point was already met by the work
above except one, which is challenge 25: called directly, an optional fact given as `null`
(`source`, `kind`, `least_weeks`, `spread_limit_pence`, `facts.cycle_weeks`,
`facts.not_every_week`, `averaging`, `limit_changes`) was read as its default and answered,
where the library refuses it. The runner now refuses a fact given as `null` or `undefined`:
an optional fact is left out or given.
