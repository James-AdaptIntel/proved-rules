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
| [`sources/`](sources/) | The rule, its claims, its page, its wrapper and its examples against the Faster Payments reimbursement rules, Specific Requirement 1, the regulator's policy statement and roadmap, and the GOV.UK list of bank holidays | $0.38 |
| [`code/`](code/) | The model, the claims and proofs, the built module, the wrapper, the tests and the planted-mistakes check | $0.43 |
| [`confirm/`](confirm/) | The files after the changes below, with this record of them: whether each change does what the record says, and what the changes may have broken | $0.37 |

The first reply to the code audit stopped at its length limit after a few lines, having
spent its allowance thinking. It is kept as `code/review-cut-off.md` and cost a further
$0.41. The request was sent again, unchanged, with a larger allowance; `code/review.md` is
that reply, and it is complete.

The source texts sent with the review against the sources are not reproduced here. Pay.UK's
rules are its copyright, and every source can be read at the address in this rule's
[README](../README.md).

## Against the sources: what was done with each finding

1. **The page said more than was proved about several requests.** Right. "Exactly when"
   was proved in one direction only. Taken: the other direction is now proved in two
   claims, with a planted mistake.
2. **"One business day for each request" is too strong.** Right. Where the day in question
   is a Saturday, a Sunday or a bank holiday, where another request already stops it, or
   where the 35th business day is the limit, another reading gives the same answer. The
   page now says up to one business day and names those cases.
3. **A wrong rule number in `rule.json`.** Right. The six purposes are in rule 4.6, not
   4.5. Corrected.
4. **Rule 4.14 was not mentioned.** Right, and the most useful finding of this review.
   Rule 4.14 says the victim's account must be credited by the end of the fifth business
   day following the notification of the claim under rule 4.1, which is the sending firm's
   notice to the receiving firm, due within two business hours of the report. That notice
   can fall on the business day after the report. The count from the victim's report is
   kept, because rule 3.3 and Specific Requirement 1, paragraph 5.1 count from it. The
   page now sets rule 4.14 out as reading 8, with the other reading and a worked case, and
   `rule.json` lists it under what is not covered.
5. **Two of the claims called particular dates are fixed facts.** Right. The page now
   gives the three kinds separately.
6. **Rule numbers missing from the list of periods left out.** Right. The page and
   `rule.json` now name rule 4.1, and rules 4.2 and 4.11 for the time to respond.

The reviewer recounted the eight rows of the page's table, the two contribution examples
and 13 of the worked examples by hand against the list of bank holidays, and found the
dates and days of the week right. It found the reading of the day a request is sent and
answered defensible and prominently stated; it remains the reading a specialist most needs
to look at.

## The code audit: what was done with each finding

1. **A planted mistake that did not make its claim false.** Right. With that mistake the
   count never finds a second or later day at all, so the claim it named still held; the
   proofs refused it only because a proof's wording stopped fitting. Taken, with finding 3:
   it now names a claim it does make false.
2. **A claim reported late in 2199 was answered with dates in 2200**, for which no bank
   holiday can be given. Right. An answer that would fall after 31 December 2199 is now
   refused.
3. **No claim said that the count finds a day.** Right. Added and proved: if at least as
   many of the days looked at count as are wanted, a day is found.
4. **What is proved about several requests**, found again from the code. As finding 1
   above.
5. **A wrong number in a test's description.** Right. Corrected.
6. **Refusals with no test.** Taken. Seventeen cases and four things that are not claims
   were added. All were already refused.
7. **The tests take the same reading as the model of the day a request is sent and
   answered.** True, and now said in the test file. The tests check the arithmetic under
   the reading, not the reading.
8. **Parts of the model with no planted mistake.** Taken. Three were added: the later of
   the two limits taken, a day taken to be before itself, and the 35th business day looked
   for in too few days. A mistake now counts as refused only when the checker reports a
   proof that fails at a named place.
9. **The wrapper works the 35th business day out more than once.** Not taken. The wrapper
   calls the function the claims are about, so what is proved of the time limit is proved
   of what the wrapper returns. The saving would be small.
10. **`build.sh` does not run the second checker, and the limits on the lists are in words
    only.** Both taken. A note in `build.sh` now says where the second check happens. The
    library's reader of `rule.json` was taught the most entries a list may have, with a
    test, and `rule.json` now gives the limits on both lists as well as stating them in
    words.

The reviewer read the other 28 planted mistakes against the claims they name and agreed
with each, and recounted 15 of the worked examples.

## The confirming pass

The reviewer was then sent the changed files with the record above and the two source
texts, and asked whether each change does what the record says, and whether the changes
broke anything. It found nothing wrong. It read reading 8 against rules 3.3, 4.1, 4.9 and
4.14 and found it fair, its quotations exact and its worked case right; agreed that the
new claims, with those already there, give both directions of "exactly when"; agreed that
each of the five new or renamed planted mistakes makes its claim false; and found the
counts on the page right. The list limits in `rule.json` (code audit, finding 10) were
added after this pass, so it saw them in words only.

## The review of all five rules: what was done with each finding

An outside review that went through all five rules was passed on by James on 9 December
2026. It is kept as it was received in
[`reviews/all-rules/review.md`](../../../reviews/all-rules/review.md) at the top of the
repository. This project did not send for it, so there is no prompt and no cost to record,
and which model wrote it is not recorded. Two of its findings are about this rule. Each was
checked by running the code before anything was changed, and each is an entry in
[`challenges.json`](../challenges.json). The numbers in brackets are the review's own.

1. **The day of the week is found by counting every day of every year since 2000 (2.1).**
   Right as to how it worked. The reviewer said this was slow for late dates and might run
   out of stack, so both were measured first. A claim reported in April 2025 took 0.68
   thousandths of a second and one reported in November 2199 took 4.8. The deepest claim
   ran in a stack of 130 KB, where Node's own is 984 KB, so no date the rule accepts was
   near the limit. Taken in part. A year is now stepped over in one move, one day on for a
   year of 365 days and two for a leap year, and a new claim, proved for every year, says
   that this gives the same day as counting on through each day of the year. Both claims
   now take about 0.1 thousandths of a second, and the rule's own tests take 8 seconds
   where they took 31. Two planted mistakes were added. The other half of the suggestion,
   finding the day by remainders, was not taken: it needs a further proof that the day
   stays between 0 and 6, for no gain that could be measured.
2. **A request made on the day of the report and answered the next day (2.2).** The
   reviewer asked for the case to be shown to a specialist, not changed. Checked by
   running it: for a claim reported on Thursday 3 April 2025, with information asked for
   that day and received on 4 April, the limit is Thursday 10 April, with the request or
   without it. Taken. The case is set out under reading 3 with the answer the other
   reading gives (Friday 11 April) and a sentence asking a payments specialist to say
   which is right. It is now a worked example and a claim about that one case, and a new
   claim proved for every date says that no day from the answer on is stopped.

The rule now has 52 claims (29 that hold in every case and 23 about a single case), 24
worked examples and 35 planted mistakes.

## A third review of the payment scam rules

A third outside review, of whether the three payment scam rules are sound enough for firms
to rely on, was passed on by James on 9 December 2026. It is kept as it was received in
[`reviews/scam-rules-finance/review.md`](../../../reviews/scam-rules-finance/review.md) at
the top of the repository. This project did not send for it, so there is no prompt and no
cost to record, and which model wrote it is not recorded. Four of its findings are about
this rule. Each was checked by running the rule or reading the scheme rules before
anything was changed, and each is an entry in [`challenges.json`](../challenges.json)
(26 to 29). The numbers in brackets are the review's own.

1. **A notice to the receiving firm dated before the victim was paid (1.3).** Right. Run
   with the reviewer's dates, the rule gave the receiving firm a day to pay on a notice
   sent six days before the victim was paid. The rule now refuses a notice dated before
   `paid_on` when both are given, citing rules 5.1 and 5.9(1). A notice on the day of the
   payment is answered. Two refused cases and a test of the day before, the same day and
   no payment date were added, and a new reading (9) sets out the rules and what is not
   checked, among it rule 4.2's three business days for the receiving firm to respond.
2. **The dates in the worked example of the receiving firm's five business days (1.3).** The
   dates are possible, so they are kept, and the working now gives the order of events:
   the victim paid on 10 April, before the assessment was finished, as rule 4.2 allows;
   the assessment finished on Thursday 17 April; the notice sent on Tuesday 22 April, the
   next business day after the Easter holidays, within rule 4.11(2)'s one business day.
3. **Prove that stopping the clock and bank holidays never bring a day forward (2.1).**
   Taken. Six claims are proved: another request never brings the time limit forward; and
   another bank holiday never brings forward the 35th business day, the time limit, or the
   receiving firm's fifth business day, each where the day is found with the holiday
   listed. The checker built on the Lean-proven kernel agrees. Four planted mistakes aimed
   at these claims are each refused. The tests that checked the two properties on made-up
   claims still run.
4. **The scheme's other time limits, and the CHAPS business days (3.1).** Agreed, and open.
   Each is a new day for the rule to give, with its own reading, proofs and examples, and
   the CHAPS days need the CHAPS definition read clause by clause.

The rule now has 58 claims (35 that hold in every case and 23 about a single case), 24
worked examples and 39 planted mistakes.

## A check of the commercial plan

A check of the commercial plan, passed on by James on 9 December 2026, found that the rule
asked for the bank holidays and held none. This project did not send for it, so there is
no prompt and no cost to record, and which model made it is not recorded. It is entry 30
in [`challenges.json`](../challenges.json).

**What was found.** `bank_holidays` was a required input. Leave a bank holiday off the list,
or give a list that stopped short, and the business-day clock was quietly wrong, with
nothing in the answer to show which list had been used. The rule asks for dates of a claim
and a calendar, and the calendar is a published figure the rule should hold.

**What was checked.** The definition of a Business day in the Faster Payments rules,
schedule 4, was read for the words that decide which holidays count: a day "that is not a
Saturday or Sunday, or a bank holiday in any part of the United Kingdom". It names no part
and ties no claim to a place, so the bank holidays of England and Wales, Scotland and
Northern Ireland all count, for every claim. The three lists were taken from GOV.UK's file
of bank holidays as data, read on 9 December 2026 (its hash is in `sources.json`), and
every date was generated from the file with a script and not typed: from 7 October 2024,
the day the rules began, to 31 December 2029, the last day the file covers, 42 days for
England and Wales, 49 for Scotland and 52 for Northern Ireland, 69 different days in all.

**What was done.**

1. The model holds the three lists and joins them (`holidays_on_file`, one place to edit to
   leave a part out). The wrapper uses that list when `bank_holidays` is left out; a list
   given is used instead, even an empty one, and nothing is refused for the end of the list
   on file.
2. Every answer says which list was used. With the list on file it names the file, the day
   it was read, its hash and the last day it covers. A test holds the three to
   `sources.json`, so refreshing one without the other fails.
3. A claim whose 35th business day, or the receiving firm's fifth, would fall after 31
   December 2029 is refused with the list on file. Counting on past the end of the list
   would count the days after it as business days with no bank holidays, which is the
   quiet error the check found.
4. Twenty-one claims are added and proved. Four say that the list on file holds every bank
   holiday of England and Wales, of Scotland and of Northern Ireland, and nothing else,
   against four groups of dates written apart from the model (every part, Scotland only,
   England and Wales with Northern Ireland, Northern Ireland only). Two say it covers every
   day of every year to 2029 and none after, and two that past its end there is no answer
   and within it the count is as it was. Single cases at the edges: the 35th business day
   of a claim reported on Wednesday 7 November 2029 is Monday 31 December 2029 and is
   answered, the next day's claim would reach 1 January 2030 and is not; a receiving firm
   notified on Thursday 20 December 2029 pays by 31 December, and one notified on the 21st
   gets no answer. And three that the list counts each part's own holidays: St Andrew's
   Day (Scotland), St Patrick's Day and the Battle of the Boyne holiday (Northern Ireland).
5. Ten planted mistakes are added, aimed at these claims: Scotland's list left out of the
   join, Northern Ireland's left out, Christmas Day 2025 dropped from every list, a date
   moved by a day, the list taken to cover 2030 or only to 2028, the end of the list checked
   a day too late (for the claim and for the receiving firm), and two on the count within
   the list. Five worked examples are added, two of which give a list of their own.
6. Two checks the brief asked for could not be made by a worked example. A worked example
   holds an answer, and the list's end is a refusal, so a mistake that differs from the
   rule only on a claim the rule refuses cannot change one. The end of the list checked on
   the day of the report, and the receiving firm's end not checked at all, are such
   mistakes. They are covered by the claims about the edges and by tests of the refusals,
   not by the planted-mistake check.

**What was not changed.** `figures_on_file` stays empty, since it holds numbers and the
bank holidays are dates. `review_by` stays 31 May 2027, before the list runs short.

The rule now has 79 claims (39 that hold in every case and 40 about a single case), 29
worked examples and 49 planted mistakes.
