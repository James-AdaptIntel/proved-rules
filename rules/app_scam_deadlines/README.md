# The time limits for reimbursing a push payment scam, written down and proved

When a person reports an authorised push payment (APP) scam made over Faster Payments,
their bank or payment firm (the **sending firm**) has five business days to reimburse
them. It may stop the clock while it waits for information it has asked for, but it must
close the claim by the 35th business day. The firm that received the money (the
**receiving firm**) then has five business days to pay its share. This folder counts
those days: give it the day of the report and the days on which information was asked for
and received, and it gives the day by which the victim must be paid. The agent supplies
the facts of the claim; the rule supplies the published figures, here the UK bank holidays,
and runs the clock.

It is a companion to [`app_scam_reimbursement`](../app_scam_reimbursement/), which works
out how much is paid. This rule works out by when.

**This is not advice about anyone's claim.** It counts days from the dates you give. It
does not decide whether the firm was entitled to stop the clock, and it says nothing about
what follows when a time limit is missed. No payments lawyer or other specialist has
checked the reading. **One reading matters more than the rest:** the rules pause the clock
at a point in time and count in whole days, and they do not say in so many words whether
the day a request is sent and the day its answer arrives are counted. The reading taken is
set out under [Readings taken](#readings-taken-and-the-other-readings); another reading
can move the answer by a business day for each request.

## Sources

Read on 9 December 2026. [`sources.json`](sources.json) records the day each was read and
the SHA-256 of what was read. Every passage in double quotation marks on this page, in
[`rule.json`](rule.json), in [`examples.json`](examples.json) and in the comments of the
`.bend` files is a quotation from one of these sources, and
[`check_quotations.py`](../../check_quotations.py) checks each of them against the source
texts word for word. The sources themselves are not copied here; read them at the links.

- [Pay.UK, Faster Payments Scheme rules, Schedule 4: FPS reimbursement rules](https://www.wearepay.uk/wp-content/uploads/2024/12/FPS-Reimbursement-Rules-Schedule-4-v4.0.pdf),
  version 4.0, dated 1 May 2026 (**rule** below). © Pay.UK; quoted here only in short
  passages.
- [Payment Systems Regulator, Specific Requirement 1](https://www.psr.org.uk/media/xenefhgp/amended-specific-requirement-1-july-2024-corrected.pdf)
  (July 2024, corrected; **SR1** below), the legal instrument the Pay.UK rules carry out.
- The regulator's
  [consolidated policy statement PS25/5](https://www.psr.org.uk/media/rhelv4op/ps25-5-app-scams-reimbursement-consolidated-policy-statement-may-2025.pdf)
  (May 2025), paragraphs 3.27 to 3.29, and its
  [APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/).
  Policy, not legal instruments.
- [GOV.UK, UK bank holidays](https://www.gov.uk/bank-holidays), the official list, with
  the same list [as data](https://www.gov.uk/bank-holidays.json). The rule holds this
  list as it stood on 9 December 2026, to 31 December 2029, and uses it when no list of
  bank holidays is given.

## The rule in six steps

1. **A business day** is "any day (period of 24 hours beginning at midnight) that is not a
   Saturday or Sunday, or a bank holiday in any part of the United Kingdom". Saturdays and
   Sundays are worked out from the date. Bank holidays are the list the rule holds, or the
   list you give in its place.
2. **The clock is stopped** on a day if, at the end of that day, the firm has sent a
   request for information and has not received the answer. Where several requests "are
   all open in parallel, the clock remains stopped until the final response is received"
   (rule 4.9(i)).
3. **A day counts** if it is a business day and the clock is not stopped on it.
4. **The 35th business day** after the report is found by counting every business day,
   whether or not the clock was stopped. The firm "must complete the assessment, decide
   whether the FPS APP scam claim is to be reimbursed or not and close the claim before
   the end of the 35th Business day following the reporting" (rule 4.9).
5. **The time limit for paying the victim** is the fifth day that counts after the report
   (rule 3.3, with rules 4.5 to 4.8), if that day comes on or before the 35th business
   day. If it does not, the time limit is the 35th business day.
6. **The receiving firm** "must pay the Reimbursable Contribution Amount to the Sending PSP
   within five Business days following the notification" (rule 5.7): the fifth business
   day after the day it was notified. Stopping the clock on the claim does not move it.

The day of the report, and the day of the notification, are not themselves counted.

## What to enter

| Fact | What it is |
|---|---|
| `reported_on` | The day the victim reported the claim to the sending firm. Not before 7 October 2024. |
| `bank_holidays` | Optional. Leave it out and the rule uses the bank holidays it holds: England and Wales, Scotland and Northern Ireland together, from 7 October 2024 to 31 December 2029. Give a list and it is used in its place, even an empty one. |
| `information_requests` | Optional. For each request: `requested_on`, and `answered_on` if the answer has been received. |
| `paid_on` | Optional. The day the victim was paid, to be set beside the time limit. |
| `contribution` | Optional. `notified_on`, the day the receiving firm was told its contribution is payable, and optionally `paid_on`. Not before the victim was paid: see reading 9. |

Dates are written YYYY-MM-DD. [`rule.json`](rule.json) describes every fact and every part
of the answer.

**The bank holidays.** Leave `bank_holidays` out and the rule counts with the list it
holds: GOV.UK's three lists, for England and Wales, for Scotland and for Northern Ireland,
taken together, from 7 October 2024 to 31 December 2029 (69 different days). The
definition counts a bank holiday "in any part of the United Kingdom", so 2 January and St
Andrew's Day (Scotland), and St Patrick's Day and the July holiday for the Battle of the
Boyne (Northern Ireland), are not business days for a claim anywhere in the country. Every
answer has a `bank_holidays_used`, which says `given` or `on_file`; with the list on file
it also names the file, the day it was read, its SHA-256 and the last day it covers. A
claim whose 35th business day, or whose contribution day, would fall after 31 December
2029 is **refused**, not counted on without holidays: the rule says which day would fall
past the list and asks for `bank_holidays`. Give a list and it is used as it is, in place
of the list on file, even an empty one, and nothing is refused for the end of the list on
file. Give your own for a day made a bank holiday at short notice after the list was read,
or for a claim the list does not reach; take it from
[gov.uk/bank-holidays](https://www.gov.uk/bank-holidays) with England and Wales, Scotland
and Northern Ireland together, and a weekday left off it is counted as a business day.

## What is proved

`bend PROOF.bend` checks 68 claims, written in [`LAWS.bend`](LAWS.bend). 31 hold for every
date, every list of bank holidays and every set of requests. 31 are particular dates
worked through, and 6 are fixed facts (nought is not a day found; what is on the list on
file and its last day, in five claims). The general ones, in plain words:

### The calendar and business days

The claims about the calendar itself, and about what a business day is, are not stated
here. The model takes its dates from [`base/DATE.bend`](../../base/DATE.bend), shared with
the other rules that count days, and the claims about it are in
[`base/LAWS.bend`](../../base/LAWS.bend), proved in [`base/PROOF.bend`](../../base/PROOF.bend)
and checked with `python3 check.py base`. In plain words, they say that the day after any
day of the calendar is a day of the calendar and falls on the next day of the week; that
any number of days on falls on the day of the week that many days on; that the model's
way of moving the day of the week on by one for a year of 365 days and two for a leap year
gives the same day as counting on through every day of the year; that a Saturday is never
a business day, and nor is a Sunday, whatever list is given; that a day on the list of bank
holidays is never a business day; and that a day that is neither is. This rule's proofs
use them.

### Stopping the clock

- A day on which the clock is stopped does not count. With no request, every business day
  counts.
- The day a request is sent is stopped, if the request is still waiting or is answered on
  a later day. The day of the answer is not stopped by it, and nor is any day after. A
  request answered the same day stops nothing.
- With several requests, the clock is stopped on a day whenever one of them stops it,
  wherever that one is in the list. A request that does not stop the day makes no
  difference, and with no request the clock is not stopped. So the clock is stopped on a
  day exactly when one of the requests stops it.

### Counting

- The count looks at each day after the report in turn, each with its own day of the
  week, and at as many days as it was asked to.
- The day it finds does count, it is the one wanted (the fifth, or the 35th) and not an
  earlier or later one, and it is never past the last day looked at.
- A day is found whenever enough of the days looked at count.

### The time limits

- The fifth counted day is not looked for past the 35th business day.
- The time limit is never after the 35th business day.
- If a fifth counted day comes by then, it is the time limit. If none does, the 35th
  business day is the time limit.
- Something done on the last day of a time limit is done in time.

### Stopping the clock and bank holidays never bring a day forward

- Another request for information, added to any others, never brings the time limit
  forward. The time limit stays where it was or moves later, whatever the request's dates
  and whether or not it was answered.
- Another bank holiday never brings the 35th business day forward. If the 35th business
  day is found with the holiday listed, it is found without it too, and is no later.
- The same holds for the time limit itself, whatever requests were made, and for the
  receiving firm's five business days after it is notified.

### The bank holidays on file

The list the rule holds is checked against four groups of dates, written beside the model
in a different shape and generated from the same GOV.UK file: the 32 days that are bank
holidays in every part, the 17 in Scotland only, the 10 in England and Wales and Northern
Ireland but not Scotland, and the 10 in Northern Ireland only. These are fixed facts, proved
by computation (the whole proof takes about 17 seconds).

- Every bank holiday of England and Wales, every one of Scotland and every one of Northern
  Ireland is on the list on file.
- Nothing else is on it: every day on it is a bank holiday in at least one part.
- It covers every day of every year up to 2029 and no day of any year after.
- Counting to a day that the list does not cover gives no answer, and counting to a day it
  covers leaves the count as it was. (`close_days_on_file` and `contribution_days_on_file`
  are the 35th business day and the receiving firm's fifth, counted with the list on
  file and refused past its end.)
- At the edges, worked by hand: a claim reported on Wednesday 7 November 2029 has its 35th
  business day on Monday 31 December 2029, the last day the list covers, and is answered; a
  claim reported the next day would reach 1 January 2030 and gets no answer. A receiving
  firm notified on Thursday 20 December 2029 must pay by Monday 31 December 2029; one
  notified on 21 December gets no answer.
- Each part's own bank holidays are counted: a claim reported on Thursday 27 November 2025
  has its fifth business day on Friday 5 December 2025 (St Andrew's Day, Monday 1
  December, Scotland only); one reported on Friday 14 March 2025 on Monday 24 March (St
  Patrick's Day, Northern Ireland only); and one reported on Friday 11 July 2025 on
  Monday 21 July (the Battle of the Boyne holiday on Monday 14 July, Northern Ireland only).

The model looks for the 35th business day, and for the receiving firm's fifth, in the 366
days after the report or the notification, and refuses a claim where it is not found. The
claims about bank holidays are therefore made for the days that are found, which is every
claim the rule answers.

Proved means each claim follows from the model for every case it covers. It does not show
that the model reads the rules correctly; that is what the readings below and a
specialist's review are for.

**Tested as well as proved.** That stopping the clock and adding a bank holiday never bring
a day forward was tested on thousands of made-up claims before it was proved, and
[`test_model.py`](test_model.py) still runs those tests. The leap year rule and the
lengths of the months are part of the model, not something proved about it: the tests
check the model's calendar against the calendar of the Python language: every day to the
end of 2031, and the ends of February and of the year in every year to 2199.

## What writing it down brought out

- **A bank holiday in one part of the United Kingdom moves the time limit everywhere.** A
  claim reported on Thursday 27 November 2025 has until Friday 5 December, not Thursday
  4 December, because Monday 1 December was a bank holiday in Scotland. The words are
  plain; the consequence is easy to miss when a firm's own calendar holds only the
  holidays of the place it works in.
- **The pause is described as a moment and the limit is counted in days.** SR1 paragraph
  5.5 says the timescale "is paused at the point when the sending PSP sends its request
  for information" and "resumes as soon as the sending PSP receives a response". A
  business day is a whole day. Neither text says what becomes of the part-days at either
  end. See reading 3.
- **The 35 business days run whether or not the clock is stopped.** A firm that asks for
  information on the second business day and gets it more than six weeks later has no
  further days: the 35th business day is the limit however few days have been counted.
  The regulator has said it will consult on "the treatment of claims that cannot be
  resolved within 35 business days".
- **The 35th business day is a limit on paying, not only on deciding.** Rule 4.9 speaks of
  closing the claim, and rule 4.13 says that to close it the victim must have been
  reimbursed for any reimbursable payments. So we take the 35th business day as the last
  day for payment where the clock was stopped for long enough.

## Readings taken, and the other readings

1. **The day of the report is not counted.** The first business day is the first one
   after it. Rule 4.9 counts the 35 from the day "following the reporting", and rule 5.7
   counts the receiving firm's five "following the notification". Rule 3.3 says "within
   five Business days of the Victim reporting", which we read the same way. *Other
   reading:* the day of the report is the first of the five, which would make every time
   limit for paying the victim one business day earlier.
2. **Whole days.** The time of day of a report, a request or an answer is not asked for. A
   claim reported at any hour of a day is counted from that day.
3. **A day is not counted if the clock is stopped at the end of it.** So the day a request
   is sent is not counted, the day its answer is received is counted, and a request
   answered the same day stops nothing. *Other readings:* (a) neither the day of the
   request nor the day of the answer is counted, which can make the time limit up to one
   business day later for each request; (b) both are counted, which can make it up to one
   business day earlier for each request answered on a later day; (c) the pause is
   measured in hours and minutes and added to the five days, which needs times of day
   that this rule does not ask for and gives an answer within one business day of this
   one for each request.
   The difference is nothing where the day in question is a Saturday, a Sunday or a bank
   holiday, where another request already stops it, or where the 35th business day is the
   limit. The sources read do not choose between these. This is the reading a specialist most
   needs to look at.
   One case shows what turns on it. A firm asks for information on the day of the report
   and has the answer the next day. On the reading taken, that request stops no day at
   all: the day of the report is not one of the five (reading 1), and by the end of the
   next day the clock is running again. A claim reported on Thursday 3 April 2025 has
   until Thursday 10 April, with that request or without it. On reading (a) the day of the
   answer is not counted either, and the limit is Friday 11 April. A request made and
   answered within two days either costs the victim a day or it does not, and a payments
   specialist should say which.
4. **The clock runs again only when nothing is outstanding.** Rule 4.8 says the five days
   continue "from such time as the Sending PSP has received all information requested",
   and rule 4.9(i) keeps the clock stopped while requests are open in parallel. So a day
   is stopped when any request stops it. The five days continue from where they were;
   they do not begin again.
5. **The time limit is the earlier of the fifth counted day and the 35th business day.**
   See the last point of the section above. *Other reading:* that the 35th business day
   limits only the assessment, and payment may follow it. Rule 4.13 is why we do not take
   that reading.
6. **Stopping the clock does not move the receiving firm's five business days.** Rules 4.5
   to 4.9 speak of the timescale in rule 3.3, the sending firm's.
7. **A bank holiday is a day on the list used, and the list the rule holds is the bank
   holidays of every part of the United Kingdom together.** The definition of a Business
   day was checked word for word: it counts a day that is not a Saturday or Sunday, "or a
   bank holiday in any part of the United Kingdom". It names no part and does not tie a
   claim to the part where the victim or the firm is, so the bank holidays of England and
   Wales, Scotland and Northern Ireland all count, for every claim. The list on file is
   GOV.UK's three lists, taken together. *Other reading:* only the holidays of the part
   where the claim is made would count; the words do not say so, and the rule would need a
   fact it does not ask for. The rule does not decide what a bank holiday is beyond the
   list; whether another public holiday counts is left to you, by giving your own list with
   it on or not.
8. **The five business days run from the victim's report.** Rule 3.3 and SR1 paragraph 5.1
   count them from the report, and SR1 is the legal instrument. Rule 4.14 says the
   account must be credited "by no later than the end of the fifth Business day" (subject
   to stopping the clock) "following the notification of the reported FPS APP scam claim
   under clause 4.1", and rule 4.1 is the sending firm's notice to the receiving firm, due
   "within two Business hours of the FPS APP scam claim being reported". Business hours
   are 9am to 5pm on a business day, so that notice can fall on the business day after
   the report. *Other reading:* rule 4.14 taken alone, which can make the time limit one
   business day later. For the claim reported on Saturday 5 April 2025 in the table
   below, this rule gives Friday 11 April; counted from a notice given on Monday 7 April
   it would be Monday 14 April. The 35th business day is counted from the report on
   either reading (rule 4.9).
9. **The receiving firm's five business days run only from a notice given once the victim
   has been paid.** Rule 5.1 says the contribution "shall become payable" when the sending
   firm has paid the victim, and rule 5.9(1) says a request for it must not be made where
   its date and time precede the sending firm's "confirmation that the Victim has been
   reimbursed". SR1 paragraph 5.13 says the same. So a notice dated before the day given
   for paying the victim is refused: it would start no time limit, and the rule would
   otherwise show the receiving firm as late on money it did not yet owe. A notice on the
   day the victim was paid is answered, since the rule counts whole days (reading 2). Where
   no day of payment is given, the rule cannot check this, and takes the notice as given.
   The rule does not check either that the notice came after the receiving firm's three
   business days to respond (rule 4.2), since whether every receiving firm had already
   responded is not among its facts.

## What is left out

- Whether the firm was entitled to stop the clock: the six purposes in rule 4.6, and
  whether a request was sent and answered when you say.
- The other periods in the rules: the two business hours for telling the receiving firm
  of a reported claim (rule 4.1), the receiving firm's three business days to respond
  (rules 4.2 and 4.11), its time to answer a request (rule 4.7), the one business day for
  notifying the receiving firm that its contribution is payable (rule 4.11), the timings
  for money recovered (rules 6.4 and 6.5), and the 13 months for reporting a claim, which
  is in [`app_scam_reimbursement`](../app_scam_reimbursement/).
- What follows when a time limit is missed.
- CHAPS. The Bank of England's CHAPS reimbursement rules set the same periods in the same
  clause numbers. This rule was written from the Faster Payments wording and has not been
  set against the CHAPS wording clause by clause.
- Reports before 7 October 2024, and dates after 31 December 2199. With a list of your own,
  no bank holiday after that day can be given, so a claim whose 35th business day, or
  whose contribution, would fall after it is refused.
- Bank holidays after 31 December 2029, and any bank holiday added or moved after 9
  December 2026, when the list on file was read. A claim that would need them is refused
  unless you give `bank_holidays`. A day made a bank holiday at short notice after the
  list was read is not on it: give the list yourself, with that day on it.

[`rule.json`](rule.json) has the full list.

## What may change

The regulator's
[APP scams policy roadmap](https://www.psr.org.uk/our-work/app-scams/app-scams-policy-roadmap/)
plans a formal consultation for December 2026, and says of it: "this includes the treatment
of claims that cannot be resolved within 35 business days". The 35 business day limit, and
with it step 5 above, is therefore the part of this rule most likely to change.

**When the rule is read again.** `review_by` in [`rule.json`](rule.json) is 31 May 2027. That
is before the list on file runs short: a claim reported from mid-November 2029 would be
refused for want of bank holidays. The Monday source check
([`check_quotations.py`](../../check_quotations.py), run weekly) reads the GOV.UK file again
and flags any change to its hash, which is what a bank holiday added or moved looks like.
**To refresh the list:** take the three lists from the new file, rewrite the dates of
`england_and_wales`, `scotland` and `northern_ireland` in `MODEL.bend` and the four
groups in `LAWS.bend` (each is generated from the file, not typed), change
`last_year_on_file` if the file now runs further, run `python3 check_quotations.py
rules/app_scam_deadlines --record` from the top of the library to write the new day and
hash to `sources.json`, put the same day and hash in `run_model.mjs` and `test_model.py`
(the test fails until they match), run `./build.sh`, and run the checks.

## Use it

`run_model.mjs` exports `assess` (and the same function as `run`), which a web page can
import with `app_scam_deadlines.mjs` beside it.

```js
assess({
  reported_on: '2025-04-03',
  bank_holidays: ['2025-04-18', '2025-04-21', '2025-05-05', '2025-05-26'], // or leave it out
  information_requests: [{ requested_on: '2025-04-07', answered_on: '2025-04-15' }],
  paid_on: '2025-04-23',
  contribution: { notified_on: '2025-04-22', paid_on: '2025-04-29' },
})
// { bank_holidays_used: { source: 'given' }, thirty_fifth_business_day: '2025-05-28', fifth_counted_day: '2025-04-22',
//   time_limit: '2025-04-22', time_limit_is_the_fifth_counted_day: true,
//   paid_within_the_time_limit: false,
//   contribution: { due_by: '2025-04-29', paid_in_time: true } }
```

With `bank_holidays` left out, the same claim is counted with the list on file and the
answer says so: `bank_holidays_used: { source: 'on_file', list: 'https://www.gov.uk/bank-holidays.json',
read_on: '2026-12-09', sha256: '...', covers_to: '2029-12-31' }`. The list given here is
only the four England and Wales holidays that matter to that claim.

The claim was reported on Thursday 3 April 2025. Friday 4 April counts. The request went
on Monday 7 April and was answered on Tuesday 15 April, so the days from the 7th to the
14th do not count and the 15th does. The counted days are 4, 15, 16 and 17 April and,
after Good Friday and Easter Monday, Tuesday 22 April. The victim was paid a day after
that.

`assess` refuses, with a message, anything it cannot answer: a fact missing or of the
wrong kind, a date that is not a day of the calendar, a report before 7 October 2024, a
claim that leaves the bank holidays out and whose 35th business day, or whose contribution
day, would fall after 31 December 2029, the last day the list on file covers, a request dated before the report or answered before it was sent,
a payment dated before the report, a contribution notified before the day the victim was
paid, a list of bank holidays so long that no 35th business
day comes within a year, or an answer that would fall after 31 December 2199. These refusals are the runner's own checks, not proved
claims.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.40, Node, and for `--verdict`, Lean 4. The proofs
use the lemmas and the calendar in [`../../base/`](../../base/), which must sit beside
`rules/`. The model needs `../../base/DATE.bend`.

```bash
bend PROOF.bend
```

```bash
bend PROOF.bend --verdict
```

```bash
node run_model.mjs examples.json
```

The first checks every claim, the second re-checks with a kernel itself proved correct in
Lean, the third prints the worked examples. After changing `MODEL.bend`, run `./build.sh`.

## Worked examples

[`examples.json`](examples.json) has 36 cases with the days counted out by hand. We found
no worked example that counts days in the sources listed above, so all 36 are invented
claims. A case that gives no bank holidays uses the list on file, England and Wales,
Scotland and Northern Ireland together, as GOV.UK listed them on 9 December 2026; three
cases give a list of their own. A few:

| Case | Pay the victim by | 35th business day |
|---|---|---|
| Reported Thursday 3 April 2025, clock never stopped | Thursday 10 April 2025 | Wednesday 28 May 2025 |
| Reported Saturday 5 April 2025 | Friday 11 April 2025 | Thursday 29 May 2025 |
| Reported Thursday 17 April 2025, the day before Good Friday | Monday 28 April 2025 | Wednesday 11 June 2025 |
| Reported Thursday 27 November 2025 (St Andrew's Day bank holiday in Scotland) | Friday 5 December 2025 | Thursday 22 January 2026 |
| Reported Monday 22 December 2025 | Wednesday 31 December 2025 | Friday 13 February 2026 |
| Reported Friday 14 March 2025 (St Patrick's Day bank holiday in Northern Ireland only) | Monday 24 March 2025 | Thursday 8 May 2025 |
| Reported Thursday 27 November 2025, an empty list of bank holidays given | Thursday 4 December 2025 | Thursday 15 January 2026 |
| Reported Wednesday 7 November 2029 | Wednesday 14 November 2029 | Monday 31 December 2029 |
| Reported 3 April 2025; information asked for on 7 April, received on 15 April | Tuesday 22 April 2025 | Wednesday 28 May 2025 |
| Reported 3 April 2025; information asked for that day, received on 4 April | Thursday 10 April 2025 | Wednesday 28 May 2025 |
| The request of 7 April never answered | Wednesday 28 May 2025 | Wednesday 28 May 2025 |
| The same request answered on Friday 23 May | Wednesday 28 May 2025 | Wednesday 28 May 2025 |

A receiving firm notified on Tuesday 22 April 2025 must pay by Tuesday 29 April 2025; one
notified on Monday 22 December 2025 by Wednesday 31 December 2025; one notified on
Thursday 20 December 2029 by Monday 31 December 2029, the last day the list on file
covers.

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/app_scam_deadlines
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

Puts 45 deliberate mistakes into copies of the model (February given 28 days every year,
every fourth year a leap year, the
day of the request counted, the day of the answer not counted, only the first request
stopping the clock, two requests open at once cancelling each other, the clock stopped on
every day once any request is made, only the first bank holiday of the list looked at, four
business days for five, 34 for 35, the fifth counted day looked for past the 35th
business day, the later of the two limits taken, the last day of a time limit counted as
late, Scotland's or Northern Ireland's bank holidays left out of the list on file, Christmas
Day 2025 dropped from it, a date moved by a day, the list taken to cover 2030, the end of
the list checked a day too late, and so on). All 45 are refused by the proofs **and** change at least one worked
example. Refused means a proof as written no longer checks against the changed model, at
a place the checker names. Each mistake also names the claim it is said to make false, and the check shows that
this claim's proof, checked on its own with only the proofs it rests on, is refused. That
shows the proof written for the claim no longer checks; that the claim is false, and not
only that its proof stopped fitting, is still a person's reading. This
tests the claims and examples against the model, not the reading of the rules.

[`test_model.py`](test_model.py) works every answer out again in Python with that
language's own calendar and compares: on the worked examples, on 3,000 made-up claims, and
on a claim reported on each day from 7 October 2024 to the end of 2031, and on claims
reported around the end of February and the end of December of every year from then to
2199. It also checks, on
made-up claims, that stopping the clock never brings the time limit forward, that another
bank holiday never does, that the order of the lists makes no difference, and that the
runner refuses what it should. For the list on file it checks that the built module holds
exactly the union of the three GOV.UK lists (written out again in the test), that the
address, the day and the hash the answer names are the ones in `sources.json`, that leaving
the list out gives the answer of giving the list on file, that every report day to the end
of 2030 is answered or refused as the calendar says (the last answered is 7 November 2029),
and that a list given is never refused for the end of the list on file. The refusals past
the end of the list on file are tested and not worked examples, because a worked example
holds an answer.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The calendar, business days, stopping the clock, the time limits and the bank holidays on file |
| `LAWS.bend` | What is claimed |
| `PROOF.bend` | The proofs |
| `app_scam_deadlines.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied to its source by hash |
| `run_model.mjs` | The input and output shape above |
| `rule.json` | What the rule answers, its sources and what it leaves out, for programs to read |
| `sources.json` | The day each source was read and its SHA-256 |
| `examples.json` | Hand-worked cases |
| `test_model.py`, `mistakes.py`, `build.sh` | The tests; the planted mistakes, which the library's `mutation_check.py` runs; rebuild |
| [`reviews/`](reviews/) | An outside review of the rule against its sources and an audit of the code, with what was done about each finding |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 31 challenges: 26 changed, 4 held, 1 open. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
