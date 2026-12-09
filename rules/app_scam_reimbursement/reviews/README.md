# Outside reviews

**These two reviews read the first version of this rule**, which took one set of findings
for a whole claim. The rule has since been reworked around each payment: the dates, the
13 months and 7 October 2024 are worked out, there are three vulnerability facts, and the
firm's own figures can be set beside the rules'. The numbers of claims, examples and
planted mistakes given below are those of the first version. A fresh review of the
reworked rule is to be recorded here before it is published.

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
| [`sources/`](sources/) | The rule, its claims, its page and its examples against the Faster Payments reimbursement rules, Specific Requirement 1, the regulator's notices and its policy statements | $1.19 |
| [`code/`](code/) | The model, the claims and proofs, the built module, the wrapper, the tests and the planted-mistakes check | $0.42 |

The costs are for the replies kept here. The reviewer's first two replies, one to each
request, came back empty: it spent its whole allowance of 40,000 tokens thinking and wrote
nothing. Those two cost a further $1.52, so the reviews cost $3.13 in all. The first
review's reply stopped at its length limit part-way through, and the rest was asked for in
a follow-up; both parts are in `sources/review.md`.

The source texts sent with the first review are not reproduced here. Pay.UK's rules are its
copyright, and every source can be read at the address in this rule's
[README](../README.md).

## Against the sources: what was done with each finding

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

## The code audit: what was done with each finding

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
