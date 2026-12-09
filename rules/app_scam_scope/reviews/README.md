# Outside reviews

Two rounds of review are recorded here. The second, set out first, was by Google Gemini 4
Neon (`google/gemini-4-neon`, called through OpenRouter's chat completions API on 9
December 2026, with reasoning effort high): once against the rule's sources and once as a
code audit, and then a confirming review of the changes. The first, by Google Gemini 4
Carbon, was a code audit of the first version of the rule, and is kept beneath it.

Each reviewer is a model from a different maker. It was told the proofs already passed and
was asked to look for what a proof cannot show: where the rule parts from the wording,
where a claim says less than its plain-words sentence, where the code or the tests do less
than they say, and what a reader is not told. Every finding was then checked against the
sources or by running the code before anything was changed. Where a finding was not taken,
or taken only in part, that is said below. Every finding is also an entry in
[`challenges.json`](../challenges.json).

Each folder holds `prompt.md` (what was asked, and the list of files sent) and `review.md`
(the reply, as received). The reviews quote file and line numbers, and counts of claims,
examples and mistakes, from the work as it stood when it was sent, before the changes
below, so they will not always match the files here.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`sources/`](sources/) | The rule's page, model, claims, rule.json, worked examples and wrapper against Pay.UK's rules, SD20, SR1, the CDRS, Pay.UK's compliance monitoring regime, PS25/5, PS23/3, the regulator's clarifications, roadmap and dashboard, sent in full | $1.41 |
| [`code/`](code/) | The page, the model, the claims, the proofs, the wrapper, the tests, the planted mistakes, rule.json and the worked examples | $1.40, and $1.40 for a second run |
| [`confirm/`](confirm/) | The files after the changes below, with this record of them, in three parts: the reading against Pay.UK's rules, SD20, the CDRS and PS25/5; the claims and the planted mistakes; and the wrapper, its description, the tests and the worked examples | $2.72 for the three |
| [`first-code/`](first-code/) | The first version of the rule: the model, the claims and proofs, the wrapper, the tests, the worked examples and the planted mistakes (Gemini 4 Carbon) | $1.50 |

**The code audit stopped at the reviewer's length limit, twice.** Gemini 4 Neon writes at
most 65,536 tokens in one reply, its reasoning included, and on this rule it spent about
59,000 of them reasoning before it began to write. Its first reply, in `code/review.md`,
stops part-way through its ninth finding. The same request was sent again with a larger
allowance, but the limit is the model's own, and the second reply, in
`code/review-second-run.md`, stops part-way through its ninth finding too. The second reply
finds most of what the first found, in another order, and adds three points: the
start-date test's random days repeated (taken under 4 below), each payment's grounds were
read twice (10) and the proof file was long (11). Both are kept as received. The confirming review was split into three parts, each with
only the files it needed, and each part finished.

An earlier attempt at the review against the sources, with Gemini 4 Carbon through the
library's review tool, spent its $1.55 allowance reasoning and returned nothing; two
shorter attempts with it were stopped by hand after about $0.25 between them. The review
against the sources was then made with Gemini 4 Neon, and finished.

The source texts sent with the review against the sources are not reproduced here. Pay.UK's
rules are its copyright, and every source can be read at the address in this rule's
[README](../README.md).

## Against the sources: what was done with each finding

1. **A civil dispute, and a payer party to the fraud, were answered as not an APP scam.**
   Right, and the most important finding of the round. Reading 11 told callers to answer
   `app_scam` for whether the payer was deceived, which for a civil dispute gives code
   `vii` and takes the payment out of scope. But rule 3.11 tests a civil dispute, the payer
   being party to the fraud and a dishonest claim of a payment that is already an FPS APP
   scam payment, and the CDRS gives them codes `v` and `x`. Taken: `app_scam` now asks
   whether the firm takes the payment as part of an APP scam claim to be assessed, and the
   three are grounds found in that assessment. The definition of an APP scam points the
   other way, and which reading is taken moves the 13 months, which rule 3.11 counts from
   "the final FPS APP scam payment of the claim". Reading 11 now gives both and asks a
   specialist to look at it, and the page and `rule.json` warn of it.
2. **SD20's Consumer is a service user, and the rule did not ask it.** Right: "Consumer,
   for the purposes of this direction, refers to service users of PSPs", and a service user
   "is not a participant in that payment system". Taken: the payer has a fact of its own,
   `service_user`, with a claim, a worked example and a planted mistake. The account paid
   from is the payer's, so whether it is provided to a service user is the same question;
   that test of the account was taken out, and the payment now has thirteen tests, not
   fourteen. Reading 2 says so, with the other reading.
3. **Rule 3.10 parts from the definition in more places than reading 1 said.** Right: rule
   3.10(5) asks that the payment went to the account in the payer's payment order, rule
   3.10(1) that the payer holds the account "as a Consumer", and rule 3.10(4) that the
   receiving firm is in the UK. Taken: reading 1 lists all six places and how each is taken;
   `app_scam` now includes rule 3.10(5); reading 3 is on the capacity in which the account
   is held; reading 6 on the receiving firm.
4. **Code `vii` was given by different tests in readings 14 and 15.** Right. An account
   the payer controls was code `vii` because an APP scam is a transfer "to a relevant
   account not controlled by the consumer", yet an account that was not a relevant account
   at all had no code. Taken: every failure of the definition that has no code of its own
   is now code `vii`, so no failure is left without a code. Reading 15 now quotes PS25/5
   4.9 in full and gives the other reading.
5. **Two sentences under "What is proved" said more than their claims.** Right. Reworded.
6. **Nothing said that a payment outside this requirement may be refunded another way.**
   Right. The page and `rule.json` now say so, in PS25/5's words.
7. **PS25/5's answers on virtual accounts, on where the payer and the recipient live, on
   accounts with no record of each customer's money and on indirect participants were not
   given.** Right. Readings 2, 4 and 6 and the descriptions of the accounts now give them.
   Each quotation is checked against PS25/5 by `check_quotations.py`.
8. **A caller could answer for a director or employee instead of the account holder.**
   Right. The page and `rule.json` now say the payer is the customer who holds the account
   paid from.
9. **The split of each sum into whole millions is not proved, and the page did not say
   so.** Right. The sentence on the wrapper's own checks now names it.
10. **Smaller points.** A repeated "metric 2.3"; a worked example named as paying abroad
    whose payment was not executed in the UK (renamed); PS25/5's chapter 4 not listed;
    standard A does count claims rejected for the consumer standard of caution (metric
    5.1); reading 4 named only credit unions and not SD20's own requirement that the
    account paid into be a relevant account; the dashboard counts a claim with a
    reimbursable payment as reimbursable (reading 17); the dashboard leaves out transfers
    within one firm; the footnote on victim beneficiaries; and `made_on` is the day the
    payment was executed. All right, and all taken.

The reviewer also worked sixteen of the worked examples by hand and agreed with them, apart
from the points above, and checked against the texts the money limits, the start date,
reporting standards A and B, readings 4, 6, 13, 16 and 17, and the versions, dates and
clause numbers the page gives.

## The code audit: what was done with each finding

Numbered as in the first reply; the second reply's own points come last.

1. **Nothing said how two payments' codes are put together.** Right: a version that
   cancels a code two payments share passed every claim and every worked example. Taken:
   ten claims, one for each code, say a code of two sets together is given exactly when
   either gives it; a worked example has two payments that share code `i`; a planted
   mistake cancels a shared code and is refused.
2. **The wrapper crashed when imported where node's first argument is not a file, and did
   nothing when run through a link.** Right, the second only where node keeps the link's
   path (`--preserve-symlinks-main`): by default node follows the link and the wrapper
   ran. Taken: both paths are resolved, and a first argument that is not a file means the
   file is not being run as a command. Four other wrappers shared the old pattern, and five
   rules failed the same way (`chaps_scam_reimbursement` runs through
   `app_scam_reimbursement`'s); they were fixed afterwards, and the library's
   `tests/wrappers.test.mjs` now tests both cases for every rule.
3. **A payer that is both an enterprise and a charity, failing both, was unconstrained.**
   Right. Taken: two claims, two worked examples and a planted mistake.
4. **The start-date test reported each payment on the day it was made.** Right, so a rule
   that tested the day of the report would have passed. Taken: every day from 1 December
   2023 to 31 July 2025, and three far off, each reported ten days after it was paid.
5. **The names test ignored the order in which each helper binds the places.** Right.
   Taken.
6. **Gaps in the worked examples and the planted mistakes.** Right. Taken: worked examples
   for an earlier year and an earlier month, and for party to the fraud and claiming
   dishonestly each alone; thirteen more planted mistakes; and the three mistakes at the
   money limits recast as the boundary errors a person would make. All 40 are caught.
7. **Inherited facts were read, and the year 0000 was taken.** Right. Taken: only an
   object's own facts are read, and the year 0000 is refused. The first review had raised
   the year 0000 and it was held then (challenge 11); with a second reviewer raising it, it
   is changed.
8. **The random test did not show it reaches everything, and bad inputs were missing.**
   Right. Taken: the random test counts each test, code, ground, kind of firm and kind of
   payer, and checks each is reached at least 20 times; the refusal tests cover the kinds
   of bad input named.
9. **Smaller points.** A test cited reading 3 for reading 9; `rule.json`'s description of
   `reimbursable`, and no `maxItems` or `uniqueItems` on the grounds; three particular
   claims said "rejected" where they proved only the codes; the order of the wrapper's
   checks gave the wrong message for seven grounds and for null grounds. All right, and
   taken; each of the three particular claims now has a claim about its outcome beside it.
   The schema now says at most six grounds. `uniqueItems` is not among the keywords the
   library's schema checker enforces, so it is not used: the description says no ground may
   be repeated, and the wrapper refuses a repeat.
10. **(Second reply.) Each payment's grounds were read twice.** Right. Taken: read once,
    with a test.
11. **(Second reply.) The proof that one failed test fails a payment was thirteen nested
    ladders, and the relisting is proved twice.** Taken in part: three small lemmas,
    chained, replace the ladders, and `PROOF.bend` is about 330 lines shorter. The two
    relisting proofs are written by one function of the proof generator, so they cannot
    drift apart, and are left.

## The confirming review: what was done with each finding

Each part was sent the files as changed and this record, and asked whether each finding in
its scope was done as the record says, and what the changes got wrong or missed. Each
folder under [`confirm/`](confirm/) holds that part's prompt and reply. The parts found
earlier findings done, except where they say "in part" (findings 1 and 10 against the
sources, and finding 8 of the code audit); what was left of those is in the findings
below.

**The reading against the sources** ([`confirm/reading/`](confirm/reading/), $0.89):

1. **The record test was lost from the account paid from.** Right. When the account
   paid from stopped being asked whether it is provided to a service user, PS25/5's test
   that there be at least a record, for each consumer, of the money passing through it went
   with it. Taken: it is asked with `held_by_the_payer`, and reading 2 says how the two parts
   of "provided to a service user" are asked, with the other reading. No claim or answer
   changes: a payment failing it is out of scope with code `vii` either way.
2. **`rule.json` said an individual is a Consumer whatever their business.** Right: only an
   individual who is a service user is. Corrected there, for the charity, and in the first
   worked example's working.
3. **An excluded sending firm is not a firm SD20 directs, and reports nothing.** Right,
   and taken in part: code `vii` is kept, and reading 15 now quotes SD20 10.1 and says that
   for such a payment no firm reports under the CDRS, so the code is only what such a claim
   would be given if it were reported.
4. **Reading 11 left out the payer party to the fraud, and a third reading.** Right.
   Reading 11 now names both, says that `app_scam_reimbursement` counts the 13 months from
   the latest payment it is given, gives a third reading (codes `v` and `x` without setting
   the limit), says how to take the definition's reading instead, and separates a dishonest
   claim, a fault of the claim, from the two that are faults of the payment. `app_scam` in
   `rule.json` and on the page now begins with the question to answer, with two cases where
   it is `false`; `in_scope` says the payment is taken to be an FPS APP scam payment; the
   caution warns of the 13 months.
5. **Step 5 still said "where the CDRS names one".** Right. Corrected.
6. **Nothing said a code is not a duty to report.** Right. A paragraph under the codes
   table, the caution and the descriptions of the codes now say that metric 2.3 counts
   claims "deemed ‘in-scope’ for assessment", that firms need not report issues
   unambiguously out of scope, and that `vii` for a failure the CDRS names no code for is
   this rule's reading.
7. **Smaller points.** Reading 6 on virtual accounts was stronger than PS25/5 (now "can
   be", when the identifier is issued in the UK and the other tests are met); the list of
   sources did not name paragraph 4.5; a finding under "What writing it down brought out"
   named only credit unions. All corrected.

**The claims and the planted mistakes** ([`confirm/claims/`](confirm/claims/), $0.96).
The reviewer found that the ten claims on putting codes together, with the rest, leave no
other way of combining them, and that every kind of payer is fixed by the claims.

1. **One plain-words sentence was stronger than its claims.** Right: the sentence on a
   payer that is both an enterprise and a charity failing both did not say the payer is
   not an individual. Corrected.
2. **Three plausible mistakes were not planted.** Right. Planted: an enterprise's or a
   charity's figures looked at without asking whether the payer is one, the test of an
   account the payer controls turned round, and the year left out of the test for a day
   before October 2024. All caught.
3. **Two planted mistakes were the review's own witnesses, not a person's mistakes.**
   Right. Both are kept, with a comment saying why, and two a person would make are added:
   the second payment's code `vii` dropped when two payments' codes are put together, and a
   charity tested as a charity only, with a new worked example (a firm of nine that is also
   a charity with an income of two million pounds, a Consumer as a microenterprise). All 46
   planted mistakes are caught.

**The wrapper, its description and the tests** ([`confirm/wrapper/`](confirm/wrapper/),
$0.86). The reviewer worked by hand the nine worked examples that give code `vii` and the
six new ones, and agreed with all of them.

1. **`rule.json`'s description of code `vii` named an account paid from that is not
   provided to a service user.** Right: a payer who is not a service user gives `vi`.
   Corrected, with the model's comment.
2. **Other facts than the grounds were still read more than once.** Right, so a getter
   could pass one check and fail the next. Taken: each object's own facts are read once
   into a plain copy, and a test shows eight getters each read exactly once.
3. **Tests the record named were missing.** Right: seven and eight grounds, grounds that
   are not a list where the other payment has none, the names every object has from
   `Object.prototype`, and the kinds of payer in the coverage count. All added.
4. **The message said no more than 7 grounds.** Right. It now says 6.
5. **Lists were copied with `Array.from`, which walks them their own way.** Right. Taken:
   copied slot by slot, with tests.
6. **Smaller points.** A random day thrown away, a stale comment, and no test of running
   through a link or importing from `node -e`. All corrected or added. The two
   command-line tests added here were later replaced by `tests/wrappers.test.mjs`, which
   tests every rule's wrapper, and through a link keeps the link's path, the case that
   failed.

## The first review (Gemini 4 Carbon): what was done with each finding

This review read the first version of the rule, with fourteen tests and no `service_user`.

1. **No claim described the list of tests a payment failed.** Right, and the most useful
   finding of that review. The answer's `outside_scope_because` is that list, and two of
   its places could have been swapped with every proof still checking. Taken: a claim for
   each place says what it holds, each failed exactly when the fact it names fails, and a
   planted mistake that swaps two places is refused. Bend cannot read a field of a record
   by its name, so the names the answer prints stay outside the proofs; a test holds the
   model's field names to the places the claims speak of.
2. **The credit union claim would still hold with credit unions let in.** Right: no code
   was also what a claim going on to be assessed got. Taken: a claim that nothing is in
   scope for that payment is beside it.
3. **A ground that is not a string could make the wrapper throw the wrong kind of error.**
   Right: a BigInt broke the code that writes the message. Taken: it is refused first, in
   plain words, with a test.
4. **A payment made before the start, given the ground `before_7_october_2024`, was refused
   with a message saying it was in scope.** Right. Taken: grounds are read only once every
   payment given them is known to be in scope, with a test of the message.
5. **A list with a hundred million empty slots was copied before its length was checked.**
   Right. Taken: lengths are checked first, for the payments and for each payment's grounds,
   with tests.
6. **The year 0000 is taken as a date.** Held then: the answer was right, and
   `app_scam_reimbursement` reads dates the same way. Changed in the second round (code
   finding 7 above).
7. **The claims ask whether some payment is in scope or reimbursable in the same way as the
   model.** Taken in part. Two claims say it with the payment named at its place in the
   claim, without that helper. That no payment is in scope is still asked of the payments
   one by one, as the model does, and the page says so.
8. **Nothing checked the grounds taken against those `app_scam_reimbursement` gives.**
   Right. Taken: a test compares them with that rule's description of its answer.
9. **No worked example reached five of the tests or two of the three excluded kinds of
   firm.** Right, so planted mistakes there could not change an example. Taken: six worked
   examples, and six planted mistakes aimed at them, all caught.
10. **The page said thirteen claims where there were fourteen.** Right. Corrected. (The
    second round's change to thirteen tests has since made it thirteen again.)

That reviewer's run went one cent over the $1.50 limit set for it; its reply is complete.
