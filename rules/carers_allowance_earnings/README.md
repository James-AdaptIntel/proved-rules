# Carer's Allowance and earnings, written down and proved

Carer's Allowance has a weekly earnings limit (£204 from April 2026). Earn more than the
limit in one week and, for the next week, you are **treated as gainfully employed** and the
whole allowance for that week goes. The rules for turning real pay (monthly, four-weekly,
a bonus, back pay) into a figure for one week are in two sets of regulations. This folder
writes those rules down as a small program and proves statements about it.

**This is not advice about anyone's claim.** It covers one condition of entitlement, not
whether somebody qualifies, what they must repay, or how their case was or should be
decided. Where the wording can be read more than one way, the reading taken is listed
below.

Sources, read 8 December 2026, Crown copyright under the Open Government Licence v3.0:

- [Social Security Benefit (Computation of Earnings) Regulations 1996](https://www.legislation.gov.uk/uksi/1996/2745)
  ("1996" below), regulations 5 to 9.
- [Social Security (Invalid Care Allowance) Regulations 1976](https://www.legislation.gov.uk/uksi/1976/409/regulation/8)
  ("1976"), regulation 8. Invalid Care Allowance is Carer's Allowance's old name.
- [DWP Decision Makers' Guide, chapter 15](https://assets.publishing.service.gov.uk/media/69a04ed307d7bff3604d6dc3/dmgch15.pdf)
  ("the guide"; the copy dated February 2026). Guidance, not law.
- [Independent review of Carer's Allowance overpayments](https://www.gov.uk/government/publications/review-of-carers-allowance-overpayments/independent-review-of-carers-allowance-overpayments)
  ("the review").
- [Sayce review into Carer's Allowance earnings-related overpayments: reassessment exercise, management information to September 2026](https://www.gov.uk/government/publications/sayce-review-into-carers-allowance-earnings-related-overpayments-reassessment-exercise-management-information-to-september-2026/sayce-review-into-carers-allowance-earnings-related-overpayments-reassessment-exercise-management-information-to-september-2026).
  Context, not law: DWP's account of the guidance on averaging and the cases it is
  reassessing, quoted below.

## The rule in four steps

1. **Which weeks does a payment belong to?** (1996 regulations 6 and 7)
2. **How much is that per week?** (1996 regulation 8(1) and 8(2))
3. **May the weeks be averaged?** (1996 regulation 8(3)). This is a choice for whoever
   decides the case, so here it is something you tell the program, not something it works
   out.
4. **Is the week before over the limit?** (1976 regulation 8)

Time is counted in **benefit weeks**: week 0 is the week before the first week assessed.

## What figure to enter

**Not your take-home pay.** The regulations test *net earnings*, worked out their own way
(1996 reg 10), and this program does not work it out for you:

1. gross pay, less income tax, less Class 1 National Insurance, less **half** of what you
   pay into a pension (reg 10(4));
2. then less the amounts in Schedule 1 that are ignored, where they apply, and, for Carer's
   Allowance, what you pay for care so that you can work (Schedule 3), "up to a maximum" of
   50% of what is left (reg 10(3)).

So a carer who pays for replacement care can be within the limit on pay that looks over
it.

## What is proved

"Proved" means checked by machine for **every** amount, limit and date the statement
allows, not tested on samples. The statements about one particular pay history say so.
Several are about the single step they describe (what one week adds up to, where one
payment starts) and not a whole history; [`LAWS.bend`](LAWS.bend) has the exact
statements.

### One week's pay and the limit

| What follows | The wording |
|---|---|
| A week's pay is over exactly when it is more than the limit. £204.00 is not over; £204.01 is. | 1976 reg 8(1): "earnings in the immediately preceding week have exceeded" £204 |
| Over by any amount, the whole week's allowance goes. | 1976 reg 8(1): "shall be treated as gainfully employed on every day in a week" |
| Starting within the limit, a pay rise leaves you with less money in total **exactly when** it takes you over and is smaller than the allowance. At 2026 figures (£204 and £86.45), someone earning £204.00 is worse off at any wage from £204.01 to £290.44, and level again at £290.45. | the two together |
| Already over the limit, a rise never costs anything. | |

### The following week

| What follows | The wording |
|---|---|
| The test of a week looks at the week before it. (An average, if one is taken, may be built from other weeks.) | 1976 reg 8(1): "in the immediately preceding week" |
| A disregarded week never catches the week after it, however much was paid in it. For averages, see the readings below. | 1976 reg 8(2)(a): earnings are disregarded for any week which reg 4(2) "treated as a week in which that person satisfies" the caring conditions |
| When the limit rises, a wage between the old and new figures is over against one and not the other. | see "Which limit, the week the figure changes" below |

### Turning pay into a weekly figure

| What follows | The wording |
|---|---|
| Pay for a week or less is not scaled up: £100 for three days is £100 a week. | 1996 reg 8(1)(a): "does not exceed a week, the weekly amount shall be the amount of that payment" |
| A month's pay is × 12 ÷ 52; three months' × 4 ÷ 52; a year's ÷ 52; any other longer period × 7 ÷ days. | 1996 reg 8(1)(b)(i) to (iv) |
| Four weeks' money for 28 days, or five weeks' for 35, is never over if the weekly wage is within the limit. | reg 8(1)(b)(iv) |
| Five weeks' money treated as "a month" is over exactly when 60 weeks' wages reach 52 × (limit + 1p). At £204, a weekly wage of £176.81 counts as over. | reg 8(1)(b)(i) |

### Which weeks a payment counts for

| What follows | The wording |
|---|---|
| A monthly salary counts in every benefit week until the next one is due. If it is over, that is how many weeks are lost: 4 or 5, according to how the paydays fall. | 1996 reg 6(2)(a): "ending on the day before the date on which earnings of the same kind" would next be treated as paid; reg 7(b): "the first day of the benefit week in which the payment is due to be paid" |
| A payment not made for a period counts for (pay ÷ (limit + 1p)) weeks, rounded down, and catches exactly that many. | reg 6(2)(b): "the number (less any fraction of a whole number)" given by P ÷ (Q + R), where Q is "the relevant earnings limit plus one penny" |
| So a one-off no bigger than the limit counts for no week at all (on the literal reading). | the same |
| A bonus due inside a salary's weeks starts after them, not on top of them. A bonus from a different employer is not moved. | reg 6(3): "earnings not of the same kind are derived from the same source" and their periods overlap; reg 9(1)(a): "any bonus or commission" |
| Where two regular payments from one employer both cover the week a bonus is due in, the bonus starts after the last of them to end. A regular payment that does not cover that week moves nothing. | the same |
| The same money added into a month's salary, taking it over, catches every week of that month. | reg 8(1)(b)(i) |
| One history: £500 a month, a £200 bonus, a £128 limit. Placed as a one-off, one week is lost; added to the month, four. | |

### Two payments in one week

| What follows | The wording |
|---|---|
| A second regular payment from the same employer landing in the same week adds nothing. | 1996 reg 8(2): "shall not exceed the weekly amount" of the payment "treated as paid first" |
| Pay from two employers adds up, whatever the two figures. | |
| It still adds up where one is paid monthly and one for 14 days (one worked case). | |
| Where neither period divides into the other, the two are put over the smallest number both divide: a tenth and a fourteenth make 12 seventieths (two worked cases). | |
| Back pay due alongside the normal pay is added to it. | the guide's reading, 15757 |

### Averaging

1996 reg 8(3):

> Where the amount of the claimant's net earnings fluctuates and has changed more than
> once, or a claimant's regular pattern of work is such that he does not work every week,
> the application of the foregoing paragraphs may be modified so that the weekly amount of
> his earnings is determined by reference to his average weekly earnings (a) if there is a
> recognisable cycle of work, over the period of one complete cycle (including, where the
> cycle involves periods in which the claimant does no work, those periods but disregarding
> any other absences); (b) in any other case, over a period of five weeks or such other
> period as may, in the particular case, enable the claimant's average weekly earnings to
> be determined more accurately.

| What follows |
|---|
| Unless pay has changed more than once, or the pattern is not working every week, nothing can be averaged. One lasting change is not enough, whatever the two figures and however long each ran. |
| With a recognisable cycle, only one complete cycle may be used: no other number of weeks. Without a cycle, a "cycle" average is not open. |
| A period running past the weeks there are figures for is not averaged at all. |
| In a cycle, absences outside the pattern are left out of the average; otherwise every week stays in. |
| Every average is taken from the figures as paid, never from another average. |
| Average a period and apply it to that same period, and it is all or nothing: every week lost, or none. |
| Leaving an absent week with no pay out of a cycle can never help: if the average is over with it counted, it is over without it. |
| Averaging can save weeks and can cost them. Pay of £220, £180, £200, £180, £180: one week lost as paid, none averaged. Pay of £0, £1,100, £0, £0, £0: one week lost as paid, five averaged. |
| One ten-week history, treated five ways the program allows under (b) (no averaging, and four averagings), loses 5, 4, 5, 0 and 1 weeks. |

## What writing it down brought out

1. **The cliff.** There is no taper. A penny over costs the whole week's allowance.
2. **A £200 bonus can cost nothing, one week or a month.** The review (3.5.18) records a
   carer who was asked for "the full month back" after a one-off £200 NHS bonus. Read as
   a payment not made for a period, reg 6(2)(b) gives it no week at all at a £204 limit
   and one week at a £128 limit (the figure in the 2020/21 research the review quotes at
   3.6.17), and reg 6(3) puts that week after the salary's weeks. Of the treatments run
   here, adding the bonus into the month's pay is the one that loses a whole month. We do
   not know how that case was decided or what the payment was for in law.
3. **Monthly pay costs four weeks or five**, for the same salary, depending on how paydays
   fall against benefit weeks.
4. **What a pay run is "in respect of" matters.** The review (3.5.12) describes 4-4-5 pay
   patterns. As pay for 28 and 35 days, a £190 weekly wage is never over. Read as "a
   month" each, the five-week run is over (£219.23 a week).
5. **A longer month can tip it.** £28.80 a day is £201.60 in any seven days, but a 31-day
   month's £892.80 is £206.03 a week.
6. **Averaging does not always rescue.** For 4-4-5 runs each read as a month, averaging
   the weekly figures over the 13-week cycle gives 684/676 of the real wage. From £201.63
   a week the average is itself over, although the wage is not.
7. **Averaging is a real choice with a real spread**: the same ten weeks give anything
   from no weeks lost to five. The regulation says "may", and so does the guide (15452),
   which then says what period a decision maker "should" use. A Commissioner in
   CG/4941/2003 (review 3.5.7) said there may be no right answer.
8. **"exceeded", not "reached".** The review summarises the test as earnings "below" the
   limit (3.3.4). The regulation catches only earnings that have "exceeded" it, so exactly
   £204.00 is within.
9. **An old cross-reference.** 1976 reg 8(3) still points to the Computation of Earnings
   Regulations of 1974.

For context: DWP has since said that its guidance on averaging in place from April 2015 to
September 2025 "did not accurately reflect the statutory position" and is
[reassessing cases](https://www.gov.uk/government/publications/sayce-review-into-carers-allowance-earnings-related-overpayments-reassessment-exercise-management-information-to-september-2026/sayce-review-into-carers-allowance-earnings-related-overpayments-reassessment-exercise-management-information-to-september-2026).
Nothing here models that guidance. Asking for no averaging gives what we label *the
practice the review describes* for people treated as irregular earners (3.7.1: each week
assessed separately).

## Readings taken, and the other readings

- **Rounding.** 1996 reg 5: a fraction of a penny is "treated as a penny" if that helps the
  claimant, "otherwise it shall be disregarded". So a weekly figure is over only when it
  reaches the next whole penny: £884.04 a month (£204.0092 a week) is within, £884.05 is
  over. The guide (15013) rounds only at the end, as here, so pay from two jobs is added
  before rounding. Rounding each job's figure first would be another reading: two jobs
  paying £442.03 a month each are over as here (£204.0138), and £204.00 the other way.
- **Which limit, the week the figure changes.** 1976 reg 8(1) names one figure and applies
  it to "the immediately preceding week". Read literally, the new figure applies to the
  first week it is in force, although the pay tested is from the week before. The other
  reading judges that pay against the limit in force when it was earned. Both can be run:
  `limit_changes.from_week` is the first assessed week that uses the new figure. Moving
  `from_week` to run the other reading also moves the figure a one-off due in that week is
  spread by, because the spread uses the limit `from_week` gives for the week it is due. A
  £400 one-off due in the week of a rise from £196 to £204 is one week of £400 with the
  rise entered in that week, and two weeks of £200 with it entered a week later. To hold
  the spread still, give the one-off its own `spread_limit_pence`.
- **A one-off smaller than the limit.** The formula gives 0 weeks. Neither the regulation
  nor the guide says whether that means no week or one. Default: none (`least_weeks: 0`);
  `least_weeks: 1` runs the other reading.
- **Two regular payments from one employer in one week.** Reg 8(2) keeps the one "treated
  as paid first", but reg 7(b) treats both as paid on the same day. The program keeps the
  one listed first.
- **When the job ends.** A last payment counts up to the day pay "would, or would if the
  employment was continuing" next be paid (reg 6(2)(a)). Give that week as `next`.
- **How much a one-off is per week.** Reg 8(1) does not say. It is spread evenly over its
  weeks, as in the guide's example (15429), using the limit in force in the week it is due.
  Each such week is then over that limit. If the limit rises while it is still running, its
  weekly share can fall within the new one.
- **Disregards.** R in the reg 6(2)(b) formula is the total of the sums disregarded or
  deducted under reg 10(2) or (3), care charges among them. It is taken as nothing, so
  where there are such sums a one-off counts for fewer weeks than shown. Raising
  `spread_limit_pence` by R runs it.
- **Overlaps.** Reg 6(3) is modelled where a one-off falls due inside a regular payment's
  weeks: it starts when they end. Where more than one regular payment from the same
  employer covers the week it is due in, it starts when the last of them ends, so that it
  shares a week with none of them. It is not moved a second time (guide 15431), so it can
  then share a week with the next salary. Two one-offs moved into the same weeks are not
  modelled (the runner refuses them).
- **Back pay.** Paid late, it is treated as paid when it was due (guide 15758): enter that
  week. Due and paid with the normal pay, it counts in the same weeks, added on (guide
  15757). Read literally, reg 8(2) could instead cap it to nothing, and reg 8(1) could
  spread it over the months it was earned in; the second can be run by entering its days.
- **What "average weekly earnings" averages.** The weekly figures from reg 8(1), over the
  weeks of the period. The other reading divides the money received by the length of the
  pay periods; for the 4-4-5 case above that gives exactly the wage.
- **The gateway** is tested on the weekly figures for the weeks you supply: they must
  change at least twice, unless you say the pattern is not working every week. A week with
  no payment entered counts as £0, so enter all the pay for the weeks you assess, or gaps
  can look like changes. It sees only those weeks: £200, £220, £200 can be averaged (and
  then loses three weeks instead of one), while £200, £200, £220 cannot. The figures are
  compared exactly, before any rounding under reg 5: months of £866.67, £866.68 and
  £866.67 all come to £200.00 a week and a fraction, and count as two changes. The other
  reading compares them after rounding, and would find no change there. Reg 5 rounds
  whichever way helps the claimant, and which way that is cannot be known before the
  average is taken.
- **A disregarded week inside an average.** 1976 reg 8(2)(a) disregards that week's
  earnings "for the purposes of paragraph (1)". The program skips the test for the week
  after, but if you average over the disregarded week its pay is in the average. The other
  reading takes it out; entering no pay for that week shows part of the difference (the
  week still counts in the divisor).
- **Looking back or forward.** You say which weeks to average and which weeks the figure is
  used for, so both can be run (CG/2780/2012 and KR v SSWP [2023], review 3.5.5 and
  3.5.6). Every average is taken from the unaveraged figures; where two give the same week
  a figure, the later one listed wins. The program does not judge whether a period lets
  earnings be determined "more accurately".

## What is left out

- Whether someone qualifies at all; overpayments and recovery; appeals.
- Working out net earnings (reg 10: see "What figure to enter") and self-employment.
- A change of job or work pattern part-way: one set of `facts` covers all the weeks.
- The special payments of reg 9(1)(b) to (j) (pay in lieu, holiday pay and so on),
  reg 6(4) to (8) and reg 8(4).
- A one-off that starts before the regular pay it overlaps, and two one-offs moved into
  the same weeks (the runner refuses both).
- Leaving an unusually high week out of an average (guide 15456).
- Calendar dates: you say which benefit week each payment is due in.
- A taper, or any proposal for changing the rule.
- Scotland, where Carer Support Payment, a Scottish benefit, takes the place of Carer's
  Allowance, and Northern Ireland, which has its own regulations. This covers England and
  Wales.

## Use it

`run_model.mjs` exports `assess`, which a web page can import with
`carers_allowance_earnings.mjs` beside it. Money is whole pence.

```js
assess({
  limit_pence: 20400, weekly_rate_pence: 8645, weeks: 5,
  pays: [{ pence: 90000, due: 0, next: 5, period: 'month' }],
})
// { treated_as_employed: [true, true, true, true, true], weeks_lost: 5,
//   allowance_lost_pence: 43225, averaging_used: false,
//   earnings_pence: [20769, ...], assessed_pence: [20769, ...] }
```

| Input | Meaning |
|---|---|
| `limit_pence`, `weekly_rate_pence` | The earnings limit and the allowance |
| `weeks` | How many weeks to assess: weeks 1 to `weeks`, from pay in weeks 0 to `weeks` − 1 |
| `pays[]` | `pence` (see "What figure to enter"), `due` (week), `next` (week the next one is due, or would have been had the job gone on), `period`: `"days"` with `days`, `"month"`, `"three_months"`, `"year"`, or `"none"` (not for a period; no `next`; optional `least_weeks`, `spread_limit_pence`) |
| `pays[].source`, `.kind` | Employer number (default 0); `"regular"` (default), `"one_off"` or `"arrears"` |
| `facts` | `not_every_week`, `cycle_weeks` (0 or absent: no recognisable cycle) |
| `averaging[]` | `rule` `"cycle"` or `"other"`, `from_week`, `weeks`, `apply_from_week`, `apply_weeks` |
| `absent_weeks`, `disregarded_weeks` | Lists of week numbers |
| `limit_changes[]` | `from_week`, `limit_pence` |

In the answer, `treated_as_employed[i]` is about week `i + 1`. `averaging_used` is false
when none was asked for, or what was asked is not open under reg 8(3): then nothing is
averaged. `earnings_pence` and `assessed_pence` are the weekly figures before and after
averaging, with fractions of a penny dropped. Bad input throws `RangeError`, as does an
averaging period, or the weeks an average is applied to, running past the weeks supplied,
a cycle with every week marked absent, either unmodelled overlap, or figures too large to
add exactly. So does a fact the input does not have, or one its payment's period does not
use (`next` with `"none"`, `days` with any period but `"days"`, `spread_limit_pence` and
`least_weeks` with any but `"none"`). Every number must be at most 2^48 − 1, `weeks` at
most 1,000 and every list at most 1,000 long: the built module walks its lists one call
deep for each entry. These refusals are the
runner's own checks, not proved claims; the model itself also declines to average a period
running past the weeks.

## Run it

Needs [Bend](https://bend-lang.com) 2.0.40, Node, and for `--verdict`,
Lean 4.

```bash
bend PROOF.bend
```

```bash
bend PROOF.bend --verdict
```

```bash
node run_model.mjs examples.json
```

The first checks every claim (about 10 seconds here), the second re-checks with a kernel
itself proved correct in Lean (about 25 seconds), the third prints the worked examples.
After changing `MODEL.bend`, run `./build.sh`.

## Worked examples

[`examples.json`](examples.json) has 92 cases with answers worked out by hand: the
boundaries, the review's cases and each reading above. A few, at £204 and £86.45:

| Case | Weeks lost | Allowance |
|---|---|---|
| £204.00 in a week | 0 | £0.00 |
| £204.01 in a week | 1 | £86.45 |
| £900 a month, paydays five weeks apart | 5 | £432.25 |
| £200 bonus for no period | 0 | £0.00 |
| £204.48 every week for a year (made up: the review, 3.9.5, tells of a year over by an average of 48p a week) | 52 | £4,495.40, for £24.96 over |

## Does the check catch mistakes?

```bash
python3 mutation_check.py rules/carers_allowance_earnings
```

Run from the top of the library. The mistakes are listed in [`mistakes.py`](mistakes.py).

Puts 34 deliberate mistakes into copies of the model (a month as four weeks, averaging
without the gateway, a bonus sharing weeks with salary, and so on). All 34 are refused by
the proofs **and** change at least one worked example. Each mistake also names the claim it is said to make false, and the check shows that
this claim's proof, checked on its own with only the proofs it rests on, is refused. That
shows the proof written for the claim no longer checks; that the claim is false, and not
only that its proof stopped fitting, is still a person's reading. This tests the
claims and examples against the model, not the reading of the regulations.

One piece has no general proof: that adding two weekly fractions is exact. The sum is put
over the smallest number both periods divide, which keeps the figures small enough to
hold: a monthly salary beside a second job paid for runs of 10, 14, 9 and 11 days,
averaged over 13 weeks, was once refused as too large and is now answered. The test
[`test_model.py`](test_model.py) checks the adding, and the number found to divide both
periods, against Python's exact fractions.

## Files

| File | What it is |
|---|---|
| `MODEL.bend` | The rules |
| `LAWS.bend` | What is claimed |
| `PROOF.bend` | The proofs. The arithmetic they use is in `../../base/NAT.bend`, shared with the other rules |
| `carers_allowance_earnings.mjs` (+ `.sha256`) | The model as JavaScript, built by `bend`, tied to its source by hash |
| `run_model.mjs` | The input and output shape above |
| `examples.json` | Hand-worked cases |
| `mistakes.py`, `build.sh` | The planted mistakes, which the library's `mutation_check.py` runs; rebuild |
| [`reviews/design/`](reviews/design/) | An outside review of the design, made before it was built |
| [`reviews/code/`](reviews/code/) | An outside review of the code and claims. Taken: the findings on disregarded weeks, partial cycles, the limit used for a one-off, claims shown as general that were not, care charges, the guide's date and unstated behaviours. Not taken: advice for a public calculator (for whoever builds one). `reviews/README.md` goes through all eleven |
| [`reviews/README.md`](reviews/README.md) | Also what was done with the four findings of a later review of all five rules: adding weekly amounts, two overlapping regular payments, the gateway's exact comparison and the week of a limit change |

## Challenges

[`challenges.json`](challenges.json) records every attempt to find fault with this rule and
what came of it: 25 so far, of which 23 led to a change and 2 left the rule as
it was. To make one, see
[CHALLENGE_PROMPT.md](../../CHALLENGE_PROMPT.md). A challenge needs a concrete case: the
facts, the answer this rule gives, the answer the source gives, and the words that say so.
