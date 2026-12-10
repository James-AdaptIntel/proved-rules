# Outside reviews

This rule was read by a second model from a different maker (Google Gemini 4 Neon,
`google/gemini-4-neon`, called through OpenRouter on 9 December 2026), twice: once against
its sources, and once as a code audit. The reviewer was told the proofs already passed and
was asked to look for what a proof cannot show: where the rule parts from the wording,
where a claim says less than its plain-words sentence, where the code or the tests do less
than they say, and what a reader is not told.

Every finding was then checked against the sources or by running the code before anything
was changed. Where a finding was not taken, or taken only in part, that is said below.
Every finding is also an entry in [`challenges.json`](../challenges.json).

Each folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the changes below, so they will not always match the files here.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`sources/`](sources/) | The rule, its claims, its page, its wrapper and its examples against the Bank of England's CHAPS reimbursement rules and explanatory notes, Specific Direction 21, the regulator's policy statement and the Faster Payments reimbursement rules | $0.42 |
| [`code/`](code/) | This rule's layer over the Faster Payments model, the claims and proofs, the wrapper, the tests and the planted-mistakes check | $0.48 |
| [`confirm/`](confirm/) | The files after the changes below, with this record of them: whether each change does what the record says, and what the changes may have broken | $0.46 |

The request for the confirming pass was sent twice. The first was cut off at our end a
minute after it was sent and no reply was kept; `confirm/` holds the second.

The source texts sent with the review against the sources are not reproduced here. Pay.UK's
rules are its copyright, and every source can be read at the address in this rule's
[README](../README.md).

## Against the sources: what was done with each finding

1. **A clause of the Faster Payments rules that does not exist.** Right. The table of the
   two texts cited rule 3.11(7) of the Faster Payments rules for 7 October 2024. That rule
   has six tests and the date is in 3.11(6). Corrected.
2. **The page claimed one figure more than was proved.** Right. Where the exception is
   lifted from the claim, the page said all four figures are the Faster Payments figures;
   three were proved, and what is not reimbursable was not. Taken: the fourth claim is
   added and proved, with a planted mistake that makes it false.
3. **Faster Payments clause numbers in `rule.json`.** Right. The two dates now cite the
   CHAPS clauses.

The reviewer read the two texts clause by clause for a claim made wholly of CHAPS payments
and found no other difference in wording that changes the working. It recomputed both
tables on the page and 16 of the worked examples and found them right, and checked every
quotation on the page.

## The code audit: what was done with each finding

1. **Four functions for linked claims that no claim and no planted mistake touched.**
   Right: a mistake in the part above the maximum, in what each firm owes, in what the
   firms owe in all or in what the sending firm bears on a linked claim would have passed
   the proofs. Taken. Four claims are added, the same four the Faster Payments rule proves
   for its own answers, with four planted mistakes.
2. **A warning given on a linked claim that belongs to other claims.** Right. Fixed in the
   Faster Payments model this rule is a layer over, where the claim and the planted mistake
   for it are; this rule's module was rebuilt.
3. **Descriptions in `rule.json` out of step.** Right in all three parts. The clause
   numbers are corrected; a receiving firm's label may not be blank, and that is now said;
   and the description of money recovered now says nothing goes to either firm before the
   victim is paid.
4. **A test did less than its description.** Right. The test of linked claims lowered the
   maximum in nearly every made-up scam where it said about half. It now does what it says.
5. **A wrong count in a description, and refusals not tested.** Taken. The description is
   corrected, and the tests now try nothing at all in place of a claim, numbers that are
   not numbers of pence, and an amount one above the largest in four fields.
6. **`build.sh` does not run the second checker.** True of that file. A note in it now
   says where the second check happens: the library's check reruns the proofs with the
   second checker and rebuilds the module to compare it byte for byte.

The reviewer read all 15 planted mistakes then in the list against the claims they name
and agreed that each makes its claim false, and recomputed all 22 worked examples.

## The confirming pass

The reviewer was then sent the changed files with the record above and both sets of rules,
and asked whether each change does what the record says, and whether the changes broke
anything. It found nothing wrong. It checked the clause numbers now on the page and in
`rule.json` against both texts, agreed that the five new claims say what the page says and
that each of the five new planted mistakes makes its claim false, and found the counts on
the page right. The limit of 1,000 payments was added to the input shape in `rule.json`
after a finding of the same pass on the Faster Payments rule.

## A review of the payment scam rules' code

A second outside review, of the code behind the three payment scam rules, was passed on by
James on 9 December 2026. It is kept as it was received in
[`reviews/scam-rules-code/review.md`](../../../reviews/scam-rules-code/review.md) at the
top of the repository; which model wrote it is not recorded. Four of its findings are
about this rule as well as the Faster Payments rule, and each was done the same way in
both. What was done is set out in
[the Faster Payments rule's record](../../app_scam_reimbursement/reviews/README.md#a-review-of-the-payment-scam-rules-code),
and each is an entry in [`challenges.json`](../challenges.json):

1. **The size every claim is answered up to (1.1).** The refusal and `rule.json` now count
   every payment, reimbursable or not, and on a linked claim the earlier claims'
   figures. Both of the reviewer's claims are refused with the new words, and a test
   answers claims at that size.
2. **The flag for an excess entered where none is allowed, on a linked claim (1.2).**
   `rule.json` now says what the flag means and how to tell whether any excess entered is
   not allowed.
3. **Money recovered on a linked claim (2.1).** Now among what is left out in
   `rule.json`.
4. **The two wrappers are nearly the same (3.1).** Done afterwards, as a change of its own:
   this rule's `run_model.mjs` now gives the Faster Payments rule's wrapper this rule's
   model and its way of sharing money recovered after the victim was paid. How it was shown
   to change no answer is in the Faster Payments rule's record.

## A third review of the payment scam rules

A third outside review, of whether the three payment scam rules are sound enough for firms
to rely on, was passed on by James on 9 December 2026. It is kept as it was received in
[`reviews/scam-rules-finance/review.md`](../../../reviews/scam-rules-finance/review.md) at
the top of the repository. This project did not send for it, so there is no prompt and no
cost to record, and which model wrote it is not recorded. Three of its findings are about
this rule. Each was checked by running the rule or reading the scheme rules before
anything was changed, and each is an entry in [`challenges.json`](../challenges.json)
(22 to 24). The numbers in brackets are the review's own.

1. **Linked claims are not always paid as one claim would be (1.1).** Right for this rule
   too, which reads linked claims as the Faster Payments rule does. The docstring of the
   linked-claims test now says what the test checks, reading 1 points to the Faster
   Payments page's new table of the cases where they differ, and a new test runs each of
   its seven rows through this rule: every figure is the same.
2. **Partial recoveries and hybrid claims (3.3).** Kept out, with the reasons on the page
   (reading 3 and What is left out): the CHAPS rules send the reader to Pay.UK's Best
   Practice Guidance, which is not published.
3. **A victim paid less than required (3.4).** Confirmed: the comparison of what was claimed
   from each receiving firm is the same code as the Faster Payments rule's, and shows a
   claim of the full contribution as agreeing. `rule.json` now says so. Open: the fix is
   to be made once, for both rules, in the wrapper they now share, with the Faster Payments
   rule's reading of how a shortfall is shared among several receiving firms.

The review's note on rule 6.3 (2.3) is about the Faster Payments text. This rule's clause
6.3 already names clause 5.6, and the rule follows it, so nothing changed here.

## A check of the commercial plan

A check of the commercial plan for the payment scam rules, passed on by James on 9 December
2026, found one thing that applies here as it does to the Faster Payments rule: the Maximum
Reimbursement Amount and the Maximum Claim Excess were required inputs, though Annex A
writes both figures in, and the figures on file in `rule.json` were never used. It is
challenge 25. What was done is set out in
[the Faster Payments rule's record](../../app_scam_reimbursement/reviews/README.md#a-check-of-the-commercial-plan),
and done the same way here.

**What was checked.** The figures against Annex A: the Maximum Reimbursement Amount is "for
a CHAPS APP scam claim and any linked claim(s), £85,000." and the Maximum Claim Excess is
"for a CHAPS APP Scam Claim, £100.", and Annex A says "7 October 2024 is the effective date
for this Annex A". Rule 3.4 says a claim "is deemed to be made when the Victim reports", so
the day of the report is read as the day that decides, as under the Faster Payments rule.
The quotation check finds every passage word for word.

**What was done.**

1. Both figures are optional. Left out, the rule uses the figure written into Annex A for
   a claim reported on or after 7 October 2024; left out for an earlier claim, the claim
   is refused; a figure given is used in place of the one on file.
2. The CHAPS model has its own period and figures, quoting Annex A, and shares the choice
   between a figure given and one left out with the Faster Payments model.
3. Every answer says which figure was used for each, whether given or on file, and the day
   the figures begin (`figures_used`).
4. Twenty claims were added, over the CHAPS functions: the period and its edges, the two
   figures, a figure given winning, a figure left out giving exactly the answer the figure
   on file would give, and the refusal. Seven mistakes were planted and eight worked
   examples added. The new reading (6) says why the day of the report decides.
5. A change to Annex A across linked claims is not covered, and the page says so.

The rule now has 66 claims (51 that hold in every case and 15 about a single case), 30
worked examples and 27 planted mistakes.

## A claim where the victim was paid short

An outside review of 10 December 2026, passed on by James, put one case under the Faster
Payments rule, which this rule shared: a sending firm required to pay £1,000 had paid
£900 and claimed £500 from the receiving firm, and the answer showed the claim as
agreeing ([challenge 24](../challenges.json)).

**The check against the sources.** Rule 5.1 of Annex A makes the contribution payable
only once the sending firm has paid the victim. Annex A and the Specific Direction give
no figure for a victim paid in part. The Faster Payments rule sets such a claim beside a
cap from the requirement on Faster Payments; this rule does not carry that figure across
(reading 7). The quotation check finds every passage word for word.

**What was done.**

1. No claim on a receiving firm agrees while the victim has been paid less than required.
   The entry says `not_yet_payable` and why, with no figure.
2. Four claims were added (three that hold in every case and one about the case put),
   with two worked examples and two planted mistakes, among them one that puts the old
   comparison back.

**The change read by a second model.** Google Gemini 4 Neon read the change to the two
payment scam rules on 10 December 2026. The prompts, the replies and the cost are with
the [Faster Payments rule](../../app_scam_reimbursement/reviews/). For this rule it
found that rule 5.1 also needs the claim data of clause 5.3, that the page's account of
the wrapper was out of date, and that no worked example had a linked claim paid short.
All three were right and are changed ([challenges 26 to 28](../challenges.json)).

The rule now has 70 claims (54 that hold in every case and 16 about a single case), 33
worked examples and 29 planted mistakes.

## Money recovered where the victim was paid short

Found on 10 December 2026, after the comparison of claims had been put right: with
`paid_to_victim_pence` at £900 of a required £1,000, all £1,000 recovered afterwards was
still shared as for payment in full, nothing to the victim and £500 to each firm
([challenge 29](../challenges.json)).

**The check against the sources.** Rule 6.2 applies while the sending firm has not paid the
Reimbursable Amount to the victim and rule 6.3 once it has; rule 5.1 makes the
contribution payable only then. So a victim paid £900 of £1,000 has not been paid, and
nothing in rule 6.3 shares money with the firms. Rule 6.2 sends the money to the victim,
and says nothing of a part already paid. Every passage quoted is in the sources, word for
word, by the library's quotation check.

**What was done.**

1. Money entered as recovered after the victim was paid is refused while the figure given
   for what was paid is less than required.
2. Money entered as recovered before goes to the victim while it and what was paid are no
   more than the reimbursable payments, and is refused past that (reading 8).
3. Nine claims were added (eight that hold in every case and one about the case put),
   with two worked examples and two planted mistakes.
4. A planted mistake cannot show that dropping a refusal is caught by a worked example,
   since the examples are all claims that are answered. That is held by the claims and by
   the tests, which send claims the rule must refuse.

The rule now has 79 claims (62 that hold in every case and 17 about a single case), 35
worked examples and 31 planted mistakes.

**The change read by a second model.** Google Gemini 4 Neon read the change to the two
rules together, against the sources and as a code audit. The prompts and replies are with
the Faster Payments rule, in
[`recovered-short-sources/`](../../app_scam_reimbursement/reviews/recovered-short-sources/)
and [`recovered-short-code/`](../../app_scam_reimbursement/reviews/recovered-short-code/).
All four findings apply to this rule too, and all led to a change
([challenges 30 to 33](../challenges.json)).
