# Outside reviews

Two rounds of review are recorded here. The second, set out first, read the rule as it
stood on 9 December 2026: worked payment by payment, with linked claims and money
recovered. The first read the first version of the rule and is kept beneath it.

## The second review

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
| [`sources/`](sources/) | The rule, its claims, its page, its wrapper and its examples against the Faster Payments reimbursement rules, Specific Requirement 1, the regulator's notices and its policy statements | $0.55 |
| [`code/`](code/) | The model, the claims, the built module, the wrapper, the tests, the planted-mistakes check and the quotation checker | $0.67 |
| [`confirm/`](confirm/) | The files after the changes below, with this record of them: whether each change does what the record says, and what the changes may have broken | $0.58 |

The code audit's reply stopped at its length limit part-way through its closing list of
what it found sound. Its nine findings and its check of the planted mistakes are complete.

The source texts sent with the review against the sources are not reproduced here. Pay.UK's
rules are its copyright, and every source can be read at the address in this rule's
[README](../README.md).

### Against the sources: what was done with each finding

1. **A warning given on a linked claim that belongs to other claims.** Right, and
   reproduced: a linked claim with £150 entered as the excess came back with the warning
   that the excess is above the maximum excess, though no excess at all may be taken on a
   linked claim. Taken. The warning is now worked out in the model and is never given on a
   linked claim, with two claims saying so, a planted mistake and a worked example.
2. **The working beside one worked example was a penny out.** Right. In the very large
   claim over three firms the second firm's share comes to £14,150.00 exactly; the working
   said £14,149.99. The expected answer was already right. The working is corrected.
3. **A worked example's name said the wrong thing.** Right. The firm's payment was short
   and its claim on the receiving firm was over; the name said both were short. Renamed.
4. **Money recovered after payment is refused when a second firm is named that owes
   nothing.** True, and kept. The facts do not say which firm the money came back from, so
   a claim that names more than one receiving firm is refused whatever each was sent. The
   page and `rule.json` now say that a firm sent only payments that are not reimbursable
   counts as one.

The reviewer also recomputed all 69 worked examples then in the file and both tables on
the page, and found the figures right.

### The code audit: what was done with each finding

1. **The warning on a linked claim**, found again from the code. As finding 1 above.
2. **Amounts above the largest the rule takes were let through in some fields.** Right,
   and reproduced: 281,474,976,710,656 pence was taken as the maximum and as an excess
   where the working never multiplies or adds it, and could come back in the answer.
   Taken. Every amount above 281,474,976,710,655 pence is now refused by name.
3. **The tests repeated the mistake in finding 1 and never checked the proved claim about
   it.** Right. The tests' own arithmetic is corrected, and every made-up claim is now
   checked: where the warning is given, the excess allowed is the maximum excess and the
   claim is not linked.
4. **The quotation checker was loose in three ways.** Taken in part. An ellipsis may now
   stand for no more than 600 characters, a source must have a web address, and a download
   is limited in size, each with a test. Not taken: looking for each quotation only in the
   source named beside it. The pages do not mark that in a form a program can read, so the
   checker still looks in all of the rule's sources.
5. **A claim of several thousand payments ran out of call stack.** Right, and reproduced
   with 10,000 payments. A claim may now list no more than 1,000 payments; a longer one is
   refused in plain words, and the page and `rule.json` say so.
6. **Refusals and odd labels not tested.** Taken. Numbers that are not numbers, a number
   past 2^53, nothing at all in place of a claim, and receiving firms labelled `__proto__`,
   `constructor` and the like are now tested. All were already handled correctly.
7. **`build.sh` does not run the second checker, and the hash record does not cover the
   claims and proofs.** True of those files. A note in `build.sh` now says where the second
   check happens. Nothing else was changed: the library's check reruns the proofs with the
   second checker and rebuilds the module from the model to compare it byte for byte.
8. **A test did less than its description.** Right. The test of linked claims lowered the
   maximum in nearly every made-up scam where it said about half. It now does what it says.
9. **Parts of the model with no planted mistake, and a loose test of "refused".** Taken.
   Planted mistakes were added for the year the rules began and for money sent to the
   sending firm before the victim is paid, each naming a claim that was already there. A
   mistake now counts as refused only when the checker reports a proof that fails at a
   named place, not whenever its success line is missing. Not taken: planting mistakes in
   the wrapper as well. This check is of the hold the proofs have on the model; the wrapper
   is held by the worked examples and the tests.

The reviewer read 22 of the 63 planted mistakes then in the list against the claims they
name, and agreed that each makes its claim false.

### The confirming pass

The reviewer was then sent the changed files with the record above and asked whether each
change does what the record says, and whether the changes broke anything. It traced the
change for every finding it could see in the files and found each right, recomputed the
two worked examples that changed, agreed that each of the three new planted mistakes makes
its claim false, and found the counts on the page right. It raised two gaps, both taken:

1. **The record said the limit on the size of a download has a test, and it had none.**
   Right. The test is added.
2. **The limit of 1,000 payments was in `rule.json` in words only.** Right. The library's
   reader of `rule.json` was taught the most entries a list may have, with a test, and
   `rule.json` now gives the limit there as well.

## The first review

**These two reviews read the first version of this rule**, which took one set of findings
for a whole claim. The numbers of claims, examples and planted mistakes given below are
those of the first version.

This rule was read by a second model from a different maker (Google Gemini 4 Neon,
`google/gemini-4-neon`, called through OpenRouter on 9 December 2026), twice: once against
its sources, and once as a code audit. The reviewer was told the proofs already passed and
was asked to look for what a proof cannot show: where the rule parts from the wording,
where a claim says less than its plain-words sentence, where the code or the tests do less
than they say, and what a reader is not told.

Every finding was then checked against the sources or by running the code before anything
was changed. Where a finding was wrong or was not taken, that is said below.

Each folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the changes below, so they will not always match the files here. The first review read the
rule before any of these changes; the code audit read it after the changes from the first.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`first-sources/`](first-sources/) | The rule, its claims, its page and its examples against the Faster Payments reimbursement rules, Specific Requirement 1, the regulator's notices and its policy statements | $1.19 |
| [`first-code/`](first-code/) | The model, the claims and proofs, the built module, the wrapper, the tests and the planted-mistakes check | $0.42 |

The costs are for the replies kept here. The reviewer's first two replies, one to each
request, came back empty: it spent its whole allowance of 40,000 tokens thinking and wrote
nothing. Those two cost a further $1.52, so the reviews cost $3.13 in all. The first
review's reply stopped at its length limit part-way through, and the rest was asked for in
a follow-up; both parts are in `first-sources/review.md`.

The source texts sent with the first review are not reproduced here. Pay.UK's rules are its
copyright, and every source can be read at the address in this rule's
[README](../README.md).

### Against the sources: what was done with each finding

1. **The claims about what the receiving firms owe were too weak.** Right, and checked by
   running it: a model that made the receiving firms' deduction for a vulnerable victim
   too was refused by the proofs only because one proof's wording stopped fitting. No
   claim was false of it. Taken. There are now claims about what the firms owe itself: it
   is the loss up to the maximum shared out for a vulnerable victim, and that less the
   maximum excess for anyone else; every firm's figure is its own contribution wherever it
   comes in the list; and three particular claims with a vulnerable victim or two firms.
   The planted-mistakes check now also requires each mistake to name a claim it makes
   false.
2. **A refused claim above the maximum still showed a part "above the maximum".** Right:
   a refused £100,000 claim showed £15,000 there. Taken. The figure is now worked out in
   the model and is nought on a refused claim, with a claim to that effect, a claim that on
   a reimbursable claim the payment, the excess and the part above the maximum make the
   loss, and a worked example.
3. **Four rows of "What is proved" said more than their claims.** Right. Two rows now say
   "on a reimbursable claim" or name the other grounds. The other two claims were made as
   general as their rows: a bigger loss never gives less however each loss is spread over
   the firms, and turning round any two neighbours in the list, wherever they are, turns
   their two figures round and changes nothing else.
4. **A large claim sent to one firm was refused.** Right: £400,000 to one firm got no
   answer. Taken for that case. A firm that was sent the whole claim now owes half of what
   is shared without anything being multiplied, with a proof that this is the same
   proportion of half, so a claim sent to one firm is answered at any size the built module
   can hold. A claim spread over several firms still has a limit, and the page now gives it
   exactly (the reviewer's two thresholds were checked and are right) and says no answer at
   all is given above it.
5. **"Victim beneficiary" cases.** Right: version 4.0 added a footnote to rule 4.11.1 as
   well as to rule 5.5, and `rule.json` did not list these cases. Both now do.
6. **Three wordings for "vulnerable".** Right: rule 4.15(iii) says "affected" where rule
   3.6 says "material impact". The page now sets out all three wordings and says the one
   yes or no is taken in the words of rule 3.6 and Specific Requirement 1 and serves all
   three purposes. The behaviour is unchanged.
7. **Things that change an answer and were not proved or stated.** Three parts. A claim
   worth nothing relied on how Bend divides by nought: the model now says outright that it
   has nothing to share. What the sending firm bears was worked out in the wrapper: it is
   now worked out in the model, with a claim that it and what the firms owe make the
   payment. The names of the grounds and the total of the firms' figures are still put
   together in the wrapper, and the page now says so. Making the wrapper refuse a fact it
   does not know was left at first, because all ten facts are required and a misspelt one
   is refused as missing; it was taken when the code audit raised it again (its finding
   2).
8. **Five small inaccuracies.** All five right and all fixed. The sentence about a bill
   before Parliament had no source on file and is gone. "Five grounds" now explains that
   rule 3.11 has six tests, two of which are one yes or no here. PS25/5 and the Consumer
   Standard of Caution Exception are in `rule.json`'s sources. The description of
   `excess_taken_pence` is complete. The examples no longer cite a reading by a number the
   page does not carry.
9. **The reading on Specific Requirement 1, paragraph 5.15.** The reviewer checked the
   £425 and £450 figures and the quotations and found them right and fairly put. Its one
   point is taken: the page now says the requirement is placed on the operator of Faster
   Payments and that Specific Direction 20 requires firms to comply with both it and the
   operator's rules.
10. **An excess above what is allowed is cut down without a warning.** Taken in the
    wording: the page and `rule.json` now say there is no warning and say to compare what
    was entered with `excess_taken_pence`. The behaviour is unchanged.
11. **What each kind of specialist would attack first.** A summary of the findings above,
    so nothing separate was changed. Two points it names stay as they are and are stated
    on the page: a claim where only some payments are reimbursable is not modelled, and the
    built module is tested against the model, not proved equal to it.

### The code audit: what was done with each finding

Each of the first five was reproduced by running the input the reviewer gave.

1. **A list of firms with a gap in it lost the gap.** Right: `[100000, , 200000]` was
   answered as two firms, and a list of nothing but gaps as no firms at all. Fixed: a gap
   is now read as a missing amount and refused.
2. **Something that is not a claim at all, and facts the rule does not know.** Right:
   `null` in place of a claim threw the wrong kind of error, and an extra fact was ignored
   although `rule.json` forbids one. Both are now refused with a `RangeError`.
3. **A second way to reach the size limit.** Right: when two or more firms are listed,
   twice the value of the claim must also fit, so a claim worth 140,737,488,355,328 pence
   or more is refused even if it is not reimbursable. The reviewer also checked the two
   thresholds on the page and found them exact. The page and `rule.json` now state this
   limit too, and a test holds it.
4. **The made-up claims in the tests never had an ordinary loss.** Right: every loss was
   nought, below the excess, at or next to the maximum, or above it. Losses between the
   excess and the maximum are now made as well.
5. **A function nothing used.** Right: the model had a small function that no claim, no
   example and no caller touched, so a mistake in it would have gone unseen. Removed.
6. **The hash test does not rebuild the module, and `build.sh` does not run the second
   checker.** True of those two files, and the test's description now says exactly what it
   compares. Nothing else was changed: the library's check rebuilds the module from
   `MODEL.bend` and compares it byte for byte, and reruns the proofs with the second
   checker, on every push.
7. **A placeholder in the page, and a date in December 2026.** Not taken. The placeholder
   was put into the copy that was sent, in place of the tally this review would change.
   The date is right: the sources were read on 8 December 2026.
8. **Refusals not tested, and one ground with no planted mistake.** Taken. The test of
   refused input now covers something that is not an object, a list with a gap, a list
   that is not an array, amounts that are not numbers, a missing finding and an unknown
   fact. A planted mistake for an unlawful purpose brings the number to 22.

The reviewer also read each of the 21 planted mistakes then in the list against the claim
it names, and agreed that each makes that claim false. It recomputed 18 of the worked
examples and found them right.

## The review of all five rules

An outside review that went through all five rules was passed on by James on 9 December
2026. It is kept as it was received in
[`reviews/all-rules/review.md`](../../../reviews/all-rules/review.md) at the top of the
repository. This project did not send for it, so there is no prompt and no cost to record,
and which model wrote it is not recorded. One of its findings is about this rule. It was
checked against the words quoted on the page and by running the code, and it is an entry in
[`challenges.json`](../challenges.json). The number in brackets is the review's own.

1. **An excluded payment extends the 13 months (4.1).** True of the model, and already the
   stated reading: the 13 months run from the latest payment listed, whether or not that
   payment is itself reimbursable. The reading is kept. Read again against the words
   quoted on the page: rules 3.8 and 3.11(6) speak of the final FPS APP scam payment of
   the claim, rule 3.11 calls a payment an FPS APP scam payment before it applies any of
   its tests, and rule 4.15 says Reimbursable where it means the payments that passed
   them. The source documents were not fetched again for this. What changed is the page
   and the examples. The reviewer's case is now worked through: £1,000 sent in November
   2024 and £500 in December 2025 that is the subject of a private civil dispute, reported
   in February 2026. The £500 is refused but sets the limit, so the £1,000 is reimbursable
   fifteen months after it was made. The reading now gives that case, says that on the
   other reading nothing would be reimbursable, and asks for a specialist to look at it.

The page's count of claims was also brought into step with the front page: 157 claims,
114 that hold in every case and 43 about a single case. It had said 115 and 42, counting
one claim with nothing left to vary (a linked claim with no excess entered) among the
general ones. The rule now has 71 worked examples.

## A review of the payment scam rules' code

A second outside review, of the code behind the three payment scam rules, was passed on by
James on 9 December 2026. It is kept as it was received in
[`reviews/scam-rules-code/review.md`](../../../reviews/scam-rules-code/review.md) at the
top of the repository. This project did not send for it, so there is no prompt and no cost
to record, and which model wrote it is not recorded. Six of its findings are about this
rule. Each was checked by running the code before anything was changed, and each is an
entry in [`challenges.json`](../challenges.json). The number in brackets is the review's
own.

1. **The size every claim is answered up to (1.1).** Right. The refusal said every claim
   whose reimbursable payments come to £562,949,953,421.31 or less is answered. The
   reviewer's two claims were refused below that: one with two payments of £2 trillion
   that are not reimbursable, one linked to earlier claims given as having required
   £2,814,749,767,106.55. Nothing was answered wrongly; the claims were refused. The size
   now counts every payment, reimbursable or not, and on a linked claim adds the earlier
   claims' required reimbursement and excess taken. The refusal, this page and `rule.json`
   say so, a test answers claims at that size and refuses the reviewer's two with the new
   words, and 3,000 made-up claims at that size, half of them linked, were all answered.
   The page had also said that only a claim spread over two or more receiving firms could
   be refused. The reviewer's claims each had one firm, so that was dropped.
2. **The flag for an excess entered where none is allowed, on a linked claim (1.2).**
   True of the code: on a linked claim for a victim who was not vulnerable, with an excess
   entered, the flag is false. The answer was right, since `excess_not_allowed_pence` gives
   the excess entered and `excess_entered_on_a_linked_claim` is true. `rule.json` now says
   that the flag is the bar for a vulnerable victim (rule 4.15(iii)), that a linked claim
   does not raise it on its own, and that `excess_not_allowed_pence` above 0 is how to tell
   whether any excess entered is not allowed. The name is kept, because programs may
   already read it.
3. **Money recovered on a linked claim (2.1).** Right. It is worked out against this
   claim only. Money recovered from an earlier claim's payments, or shared across the
   claims, is now among what is left out, here and in `rule.json`.
4. **The claim about what comes back, made only for a claim that is not linked (2.2).**
   Right. It is now made and proved for a linked claim too, reusing the proof of the
   first. A version made false on purpose was refused at that claim. The rule has 158
   claims, 115 for every case.
5. **The two wrappers are nearly the same (3.1).** True: 33 lines of about 310 differ, and
   the changes above had to make the same edits to both. Done afterwards, as a change of its
   own: this rule's `run_model.mjs` holds the checks and the answer for both rules, and the
   CHAPS rule's gives it the CHAPS model and the CHAPS way of sharing money recovered after
   the victim was paid. Before and after were compared on every worked example of both
   rules, 4,000 made-up claims and 386 claims aimed at money recovered, the CHAPS-only
   refusal and claims too large. Every answer and every refusal is the same, character for
   character, and so is what the command line prints.
6. **`times_over` does work in proportion to the square of its steps (3.2).** True.
   Measured: a claim of ten payments takes 0.08 ms with one receiving firm and 0.56 ms
   with ten. Proving the sharing again for that is not worth it, so it is left as it is.

## A third review of the payment scam rules

A third outside review, of whether the three payment scam rules are sound enough for firms
to rely on, was passed on by James on 9 December 2026. It is kept as it was received in
[`reviews/scam-rules-finance/review.md`](../../../reviews/scam-rules-finance/review.md) at
the top of the repository. This project did not send for it, so there is no prompt and no
cost to record, and which model wrote it is not recorded. Eight of its findings are about
this rule. Each was checked by running the rule or reading the scheme rules before
anything was changed, and each is an entry in [`challenges.json`](../challenges.json)
(55 to 62). The numbers in brackets are the review's own.

1. **Linked claims are not always paid as one claim would be (1.1).** Right. Run through
   the rule, all four of the reviewer's cases came out as stated. The page had said in
   three places that linked claims are paid as one claim holding all their payments would
   be. The claim proved is narrower: across linked claims, what the victim is paid and the
   one excess taken on the first claim come to their reimbursable payments together, up to
   the one maximum. The three passages now say that, and a new table, "Linked claims and
   one claim", sets out seven cases where the two differ, each tied to its reading. A new
   test checks every figure in it, here and in the CHAPS rule. The comment on the claim in
   `LAWS.bend` and the docstring of the linked-claims test were corrected too.
2. **A linked claim after a first claim with nothing reimbursable (1.2).** True of the
   rule: a £1,000 linked claim with the £100 excess chosen, after a first claim whose one
   payment was refused, is paid £1,000, where a claim not linked is paid £900. The reading
   that a linked claim takes no excess now names this case, gives the other reading, and
   leaves which is right to a payments specialist.
3. **Vulnerability on a later linked claim (1.2).** True: £50,000 with the excess, then a
   linked £40,000 made while the victim was vulnerable, come to £84,900, where one claim
   of £90,000 pays £85,000. A new reading says that vulnerability on a linked claim does
   not give back an excess taken on an earlier one, with the other reading and its figure.
4. **A claim about months held for numbers that are not months (2.2).** True. The claim
   now has the month numbered 1 to 11 as its hypothesis, as its comment said. The proof
   checks without change.
5. **Rule 6.3 names clause 5.5 only (2.3).** Right, checked against both texts. The reading
   on the receiving firm's limit now sets out that the Faster Payments rule names clause
   5.5 for both firms where the CHAPS clause adds clause 5.6, and that, read word for word,
   it would give back £500 where the firm paid £450. The figure the rule uses is unchanged.
6. **The regulator's reporting codes, and a rule for scope (3.2).** Not taken into this
   rule. Each payment's grounds for refusal are already named, and the codes about scope
   belong to a rule of its own.
7. **Pay.UK's Best Practice Guide (3.3).** Kept out, as before. Partial recoveries on a
   claim with several receiving firms, and claims mixing CHAPS and Faster Payments
   payments, are refused with a message until the guide can be read and cited.
8. **Paragraph 5.12 of SR1 when the victim was paid less than required (3.4).** Confirmed:
   with £1,000 required, £900 paid and £500 claimed, the claim is shown as agreeing, where
   paragraph 5.12 allows £450 at most. The page and `rule.json` now say so, with that
   example. Open: working out the paragraph 5.12 figure changes what the answer returns,
   with a reading of its own where there are several receiving firms: paragraph 5.12 takes
   what was paid that is attributable to each firm's payments, and does not say how a
   shortfall is shared among them. It is to be made once, for this rule and the CHAPS
   rule, in the wrapper the two rules now share.

The rule still has 158 claims, 115 for every case.

## A check of the commercial plan

A check of the commercial plan for the payment scam rules, passed on by James on 9 December
2026, found one thing about this rule: the maximum level of reimbursement and the maximum
claim excess were required inputs, and the figures on file in `rule.json` (8,500,000 and
10,000 pence from 7 October 2024) were never used. A caller who passed a wrong cap got a
correctly computed wrong answer from a rule that already held the published figures. It is
challenge 63.

**What was checked.** That the two notices say what the reading needs: each "comes into
force on 7 October 2024" and continues "until such time as it is varied or revoked", and
neither has been varied; and that the rules and SR1 apply the maximum and the excess to
each claim, not to each payment (rule 3.7, rule 4.15(i), SR1 paragraphs 4.4 and 5.20).
Every passage quoted in the new reading is in the sources, word for word, by the
library's quotation check. Which day decides, the report or the payment, is a choice the
texts do not make in terms, so it is written down as reading 27 with the other reading and
what it would change.

**What was done.**

1. Both figures are now optional. Left out, the rule uses the figure it holds on file for
   the day the claim was reported; left out for a claim reported before 7 October 2024,
   where none is on file, the claim is refused with a message that says so; a figure given
   is used in place of the one on file.
2. The figures, the day they begin and the choice between a figure given and one left out
   are in `MODEL.bend`, not in the wrapper, which only converts and checks. Money on file
   is written as pounds times the pence in a pound, so that each claim is proved for any
   number of pence in a pound and the checker never expands a figure of millions.
3. Every answer says which figure was used for each, whether given or on file, and for a
   figure on file the day the figures begin (`figures_used`).
4. Twenty claims were added: the period the figures cover and its edges, the two figures,
   a figure given winning, a figure left out giving exactly the answer the figure on file
   would give (for the amount paid and for what each receiving firm owes), and the
   refusal where none is on file. Ten mistakes were planted against them and nine worked
   examples added, among them £90,000 left to the figures on file and the same claim with
   a maximum of £50,000 given.
5. Claims linked to each other across a change to a figure are not covered, and the page
   and `rule.json` say so.

The rule now has 178 claims (131 that hold in every case and 47 about a single case), 80
worked examples and 76 planted mistakes.

## A claim where the victim was paid short

An outside review of 10 December 2026, passed on by James, put one case: a sending firm
required to pay £1,000 had paid £900 and claimed £500 from the one receiving firm, and
the answer showed the claim as agreeing. It is true, and the third review had found the
same ([challenge 62](../challenges.json)).

**The check against the sources.** Rule 5.1 makes the contribution payable only once the
sending firm has paid the victim, and SR1 paragraph 5.13 lets it be claimed only after
that. SR1 paragraph 5.12 takes 50% of the lower of what was paid and what was required,
which for one receiving firm gives a figure: £450 on the case put. Paragraph 5.15 taken
word for word would take a further £50 off; reading 28 sets that out. For several
receiving firms paragraph 5.12 does not say how a part payment is attributed among them
(reading 29). Every passage quoted is in the sources, word for word, by the library's
quotation check.

**What was done.**

1. No claim on a receiving firm agrees while the victim has been paid less than required.
   The entry says `not_yet_payable` or `not_settled`, and why.
2. Where one receiving firm was sent all the reimbursable payments, and wherever every
   way of sharing what was paid gives the same figure, the entry gives `cap_pence` and
   how far the claim is over or short of it. Where the way of sharing would change it, no
   figure is given.
3. Fifteen claims were added (thirteen that hold in every case and two about the case
   put), with eleven worked examples and eight planted mistakes, among them one that puts
   the old comparison back.
4. [Challenge 64](../challenges.json) records the part answered. Challenge 62 stays open
   for the figure where there are several receiving firms.

**The change read by a second model.** Google Gemini 4 Neon (`google/gemini-4-neon`,
through OpenRouter, 10 December 2026) read the change to this rule and to the CHAPS rule
twice. Neither reading found an answer or a figure wrong.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`short-paid-sources/`](short-paid-sources/) | The change against the rules, Specific Requirement 1, the Specific Direction and the policy statement | $0.86 |
| [`short-paid-code/`](short-paid-code/) | The models, claims, wrappers, planted mistakes, tests and examples | $0.89 |

1. A claim of nothing on a firm that owes nothing is marked as not agreeing while the
   victim is short. Kept: no entry agrees then, and `rule.json` says so (challenge 65).
2. Money recovered after payment is shared as though payment had been in full. Right,
   and older than this change; changed afterwards, as the next section says (challenge 66).
3. Rule 5.1 also needs the claim data of clause 5.3. Right: the wording and
   `not_covered` say so now (challenge 67).
4. The test did not show that a `not_settled` entry has two sharings that differ. Right:
   it does now (challenge 68).
5. No claim covers the cap when nothing is said of what was paid. Kept: the wrapper never
   asks for it then (challenge 69).
6. No worked example had three receiving firms paid short. Right: one was added
   (challenge 70).

The rule now has 193 claims (144 that hold in every case and 49 about a single case), 92
worked examples and 84 planted mistakes.

## Money recovered where the victim was paid short

Found on 10 December 2026, after the comparison of claims had been put right: with
`paid_to_victim_pence` at £900 of a required £1,000, all £1,000 recovered afterwards was
still shared as for payment in full, nothing to the victim and £500 to each firm
([challenge 66](../challenges.json)).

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
   more than the reimbursable payments, and is refused past that (reading 30).
3. Twelve claims were added (nine that hold in every case and three about the case put),
   with four worked examples and five planted mistakes.
4. A planted mistake cannot show that dropping a refusal is caught by a worked example,
   since the examples are all claims that are answered. That is held by the claims and by
   the tests, which send claims the rule must refuse.

The rule now has 205 claims (153 that hold in every case and 52 about a single case), 96
worked examples and 89 planted mistakes.

**The change read by a second model.** Google Gemini 4 Neon (`google/gemini-4-neon`,
through OpenRouter, 10 December 2026) read the change to this rule and to the CHAPS rule
twice. Neither reading found a reading or a worked figure wrong. The code audit found one
claim that was refused and should have been answered.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`recovered-short-sources/`](recovered-short-sources/) | The change against both sets of rules, Specific Requirement 1, the Specific Direction and part of the policy statement | $0.77 |
| [`recovered-short-code/`](recovered-short-code/) | The models, claims, wrappers, planted mistakes, tests and examples | $0.71 |

1. The description of `when` did not say that it takes in money that came back after a
   part payment. Right: it does now (challenge 71).
2. The refusal did not say how to enter such money. Right: it does now (challenge 72).
3. What was paid was added to what was recovered even for a victim paid in full, so the
   largest figure that can be entered was refused. Right: the sum is now worked only while
   the victim is short (challenge 73).
4. No test showed that the new refusals are `RangeError`s, or their order. Right: one was
   added (challenge 74).
