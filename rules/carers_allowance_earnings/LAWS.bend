# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# regulations, is in README.md.
#
# The regulations' numbers (12, 52, 7 and the rest) are written out here, not borrowed from
# the model, so that a wrong number in the model cannot carry its own claim with it.
# Money is in pence, except in the single worked cases, which use whole pounds to keep the
# proof checker's numbers small. They sit well away from any boundary.

import Base
import ./MODEL.bend as M

# What the claims talk about
# --------------------------

def no_marks(weeks: Nat) -> +List<Bool>:
  List.replicate(Bool, weeks, False{})

def same_limit(weeks: Nat, limit: Nat) -> +List<Nat>:
  List.replicate(Nat, weeks, limit)

# Weeks, of the `weeks` assessed, in which the carer is treated as gainfully employed, with
# one limit throughout and no week disregarded or absent.
def caught(+limit: Nat, +weeks: Nat, facts: M.Facts, steps: +List<M.Step>, pays: +List<M.Pay>) -> Nat:
  M.count(M.treated_as_employed(same_limit(weeks, limit), no_marks(weeks), no_marks(weeks), facts, steps, pays))

def no_facts() -> M.Facts:
  M.Facts{False{}, 0n}

# All n weeks if over, none if not.
def lost_if(is_over: Bool, weeks: Nat) -> Nat:
  match is_over:
    case True{}:
      weeks
    case False{}:
      0n

# A month's salary due in week `due`, with the next one `weeks` benefit weeks later.
def month_salary(pence: Nat, +due: Nat, weeks: Nat) -> M.Pay:
  M.Pay{pence, due, Nat.add(due, weeks), 0n, M.Regular{}, M.Month{}}

# A payment not made in respect of a period, spread by the literal formula.
def one_off(pence: Nat, +due: Nat, limit: Nat) -> M.Pay:
  M.Pay{pence, due, due, 0n, M.OneOff{}, M.NoPeriod{limit, 0n}}

def week_pay(pence: Nat, +week: Nat) -> M.Pay:
  M.Pay{pence, week, 1n+week, 0n, M.Regular{}, M.Days{7n}}

# One payment of a week's pay in each week from `week`.
def weeks_of(amounts: +List<Nat>, +week: Nat) -> +List<M.Pay>:
  match amounts:
    case Nil{}:
      Nil{}
    case a <> rest:
      week_pay(a, week) <> weeks_of(rest, 1n+week)

# One week's earnings
# -------------------

# 1. "have exceeded": a week's pay is over the limit exactly when it is more than the limit.
law exceeded_is_strict:
  for +limit: Nat
  for +pence: Nat
  {M.over(limit, M.weekly(M.Days{7n}, pence, 1n)) == Nat.is_lt(limit, pence) : Bool}

# 2. Over by any amount at all leaves earnings alone: the whole allowance goes, however
# small the excess.
law any_excess_loses_the_whole_allowance:
  for +rate: Nat
  for +limit: Nat
  for +excess: Nat
  {M.week_income(rate, limit, 1n+Nat.add(limit, excess)) == 1n+Nat.add(limit, excess) : Nat}

law exactly_the_limit_keeps_the_allowance:
  for +rate: Nat
  for +limit: Nat
  {M.week_income(rate, limit, limit) == Nat.add(limit, rate) : Nat}

# 3. From a week's pay within the limit, an extra amount leaves earnings plus allowance
# lower exactly when it takes the pay over the limit and is less than the allowance.
law worse_off_exactly_when:
  for +rate: Nat
  for +limit: Nat
  for +pence: Nat
  for +extra: Nat
  for h: {Nat.is_le(pence, limit) == True{} : Bool}
  {Nat.is_lt(M.week_income(rate, limit, Nat.add(pence, extra)), M.week_income(rate, limit, pence))
    == Bool.and(Nat.is_lt(limit, Nat.add(pence, extra)), Nat.is_lt(extra, rate)) : Bool}

# 4. Already over the limit, a rise never costs anything.
law already_over_a_rise_never_costs:
  for +rate: Nat
  for +limit: Nat
  for +pence: Nat
  for +extra: Nat
  for h: {Nat.is_lt(limit, pence) == True{} : Bool}
  {Nat.is_lt(M.week_income(rate, limit, Nat.add(pence, extra)), M.week_income(rate, limit, pence)) == False{} : Bool}

# The following week, 1976 regulation 8
# -------------------------------------

# 5. The test of a week looks at the figure for the week before it, and at no later one.
# (An average, applied beforehand, may be built from later weeks.)
law the_week_before_decides:
  for +limit: Nat
  for +limits: +List<Nat>
  for +amount: M.Amount
  for +amounts: +List<M.Amount>
  for +flags: +List<Bool>
  {M.judge(limit <> limits, amount <> amounts, False{} <> flags)
    == M.over(limit, amount) <> M.judge(limits, amounts, flags) : +List<Bool>}

# 6. A disregarded week never catches the week after it, whatever its figure. This does not
# take its pay out of an average used for other weeks (README).
law a_disregarded_week_never_counts:
  for +limit: Nat
  for +limits: +List<Nat>
  for +amount: M.Amount
  for +amounts: +List<M.Amount>
  for +flags: +List<Bool>
  {M.judge(limit <> limits, amount <> amounts, True{} <> flags) == False{} <> M.judge(limits, amounts, flags) : +List<Bool>}

# 7. When the limit goes up, a wage between the old and new limits is over against the old
# one and not against the new one. Which applies to the first week of the new limit is a
# reading (README).
law between_old_and_new_limit_the_old_one_catches:
  for +old: Nat
  for +pence: Nat
  for h: {Nat.is_lt(old, pence) == True{} : Bool}
  {M.over(old, M.Amount{pence, 1n}) == True{} : Bool}

law between_old_and_new_limit_the_new_one_does_not:
  for +new: Nat
  for +pence: Nat
  for h: {Nat.is_le(pence, new) == True{} : Bool}
  {M.over(new, M.Amount{pence, 1n}) == False{} : Bool}

# Turning a pay period into a week, 1996 regulation 8(1)
# ------------------------------------------------------

# 8. "does not exceed a week": the payment itself, not scaled up.
law a_week_or_less_is_not_scaled:
  for +days: Nat
  for +pence: Nat
  for +weeks: Nat
  for h: {Nat.is_le(days, 7n) == True{} : Bool}
  {M.weekly(M.Days{days}, pence, weeks) == M.Amount{pence, 1n} : M.Amount}

# 9. "multiplying ... by 12 and dividing the product by 52", and the other three cases.
law monthly_is_times_12_over_52:
  for +limit: Nat
  for +pence: Nat
  for +weeks: Nat
  {M.over(limit, M.weekly(M.Month{}, pence, weeks)) == Nat.is_le(Nat.mul(52n, 1n+limit), Nat.mul(12n, pence)) : Bool}

law three_monthly_is_times_4_over_52:
  for +limit: Nat
  for +pence: Nat
  for +weeks: Nat
  {M.over(limit, M.weekly(M.ThreeMonths{}, pence, weeks)) == Nat.is_le(Nat.mul(52n, 1n+limit), Nat.mul(4n, pence)) : Bool}

law yearly_is_over_52:
  for +limit: Nat
  for +pence: Nat
  for +weeks: Nat
  {M.over(limit, M.weekly(M.Year{}, pence, weeks)) == Nat.is_le(Nat.mul(52n, 1n+limit), pence) : Bool}

law longer_than_a_week_is_times_7_over_days:
  for +limit: Nat
  for +more: Nat
  for +pence: Nat
  for +weeks: Nat
  {M.over(limit, M.weekly(M.Days{Nat.add(8n, more)}, pence, weeks))
    == Nat.is_le(Nat.mul(Nat.add(8n, more), 1n+limit), Nat.mul(7n, pence)) : Bool}

# 10. A steady weekly wage within the limit, paid as four weeks' or five weeks' money for
# 28 or 35 days, is never over.
law a_28_day_pay_is_never_over:
  for +limit: Nat
  for +wage: Nat
  for +weeks: Nat
  for h: {Nat.is_le(wage, limit) == True{} : Bool}
  {M.over(limit, M.weekly(M.Days{28n}, Nat.mul(4n, wage), weeks)) == False{} : Bool}

law a_35_day_pay_is_never_over:
  for +limit: Nat
  for +wage: Nat
  for +weeks: Nat
  for h: {Nat.is_le(wage, limit) == True{} : Bool}
  {M.over(limit, M.weekly(M.Days{35n}, Nat.mul(5n, wage), weeks)) == False{} : Bool}

# 11. The same five weeks' money treated as "a month" is over exactly when 60 wages reach
# 52 times the limit and a penny.
law five_weeks_pay_as_a_month:
  for +limit: Nat
  for +wage: Nat
  for +weeks: Nat
  {M.over(limit, M.weekly(M.Month{}, Nat.mul(5n, wage), weeks)) == Nat.is_le(Nat.mul(52n, 1n+limit), Nat.mul(60n, wage)) : Bool}

# Which weeks a payment counts for, 1996 regulations 6 and 7
# ----------------------------------------------------------

# 12. A month's salary counts in each benefit week until the next one: if it is over, that
# is how many weeks are caught, 4 or 5 according to how the paydays fall.
law a_monthly_salary_catches_every_week_until_the_next:
  for +limit: Nat
  for +pence: Nat
  for +due: Nat
  for +extra: Nat
  for +after: Nat
  {caught(limit, Nat.add(due, Nat.add(1n+extra, after)), no_facts(), Nil{}, [month_salary(pence, due, 1n+extra)])
    == lost_if(M.over(limit, M.Amount{Nat.mul(12n, pence), 52n}), 1n+extra) : Nat}

# 13. "less any fraction of a whole number": the number of weeks a payment with no period
# counts for is pence / (limit + 1p), rounded down.
law spread_weeks_are_not_more_than_the_money:
  for +pence: Nat
  for +limit: Nat
  {Nat.is_le(Nat.mul(M.whole(pence, limit, limit), 1n+limit), pence) == True{} : Bool}

law spread_weeks_are_not_one_fewer:
  for +pence: Nat
  for +limit: Nat
  {Nat.is_lt(pence, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit)) == True{} : Bool}

# 14. On its own, a payment with no period catches exactly that many weeks.
law a_one_off_catches_its_spread_weeks:
  for +limit: Nat
  for +pence: Nat
  for +due: Nat
  for +after: Nat
  {caught(limit, Nat.add(due, Nat.add(M.whole(pence, limit, limit), after)), no_facts(), Nil{}, [one_off(pence, due, limit)])
    == M.whole(pence, limit, limit) : Nat}

# 15. A one-off no bigger than the limit counts for no week at all, on the literal reading.
law a_small_one_off_counts_for_no_week:
  for +limit: Nat
  for +pence: Nat
  for h: {Nat.is_le(pence, limit) == True{} : Bool}
  {M.whole(pence, limit, limit) == 0n : Nat}

# 16. The same money added to a month's salary catches every week of that month.
law the_same_money_added_to_a_month:
  for +limit: Nat
  for +salary: Nat
  for +bonus: Nat
  for +due: Nat
  for +extra: Nat
  for +after: Nat
  for h: {Nat.is_le(Nat.mul(52n, 1n+limit), Nat.mul(12n, Nat.add(salary, bonus))) == True{} : Bool}
  {caught(limit, Nat.add(due, Nat.add(1n+extra, after)), no_facts(), Nil{}, [month_salary(Nat.add(salary, bonus), due, 1n+extra)])
    == 1n+extra : Nat}

# 17. Regulation 6(3): a one-off falling due inside a salary's weeks starts after them.
law a_one_off_waits_for_the_salary_weeks_to_end:
  for +pence: Nat
  for +bonus: Nat
  for +limit: Nat
  for +due: Nat
  for +extra: Nat
  for +week: Nat
  for h: {M.covers(due, 1n+extra, week) == True{} : Bool}
  {M.Pay.first_week(one_off(bonus, week, limit), [month_salary(pence, due, 1n+extra), one_off(bonus, week, limit)])
    == Nat.add(due, 1n+extra) : Nat}

# Where two regular payments from the employer both cover the week the one-off is due, it
# starts after the later of the two ends: it shares a week with neither.
law a_one_off_waits_for_the_last_of_two_salaries_to_end:
  for +first: Nat
  for +second: Nat
  for +bonus: Nat
  for +limit: Nat
  for +due_a: Nat
  for +extra_a: Nat
  for +due_b: Nat
  for +extra_b: Nat
  for +week: Nat
  for ha: {M.covers(due_a, 1n+extra_a, week) == True{} : Bool}
  for hb: {M.covers(due_b, 1n+extra_b, week) == True{} : Bool}
  {M.Pay.first_week(one_off(bonus, week, limit), [month_salary(first, due_a, 1n+extra_a), month_salary(second, due_b, 1n+extra_b), one_off(bonus, week, limit)])
    == Nat.max(Nat.add(due_a, 1n+extra_a), Nat.add(due_b, 1n+extra_b)) : Nat}

# A regular payment that does not cover the week the one-off is due moves nothing. So a
# one-off moved to the end of one salary's weeks is not moved again by the salary after it
# (the guide, 15431), and may share a week with that one.
law a_salary_that_does_not_cover_the_week_moves_nothing:
  for +first: Nat
  for +second: Nat
  for +bonus: Nat
  for +limit: Nat
  for +due_a: Nat
  for +extra_a: Nat
  for +due_b: Nat
  for +extra_b: Nat
  for +week: Nat
  for ha: {M.covers(due_a, 1n+extra_a, week) == True{} : Bool}
  for hb: {M.covers(due_b, 1n+extra_b, week) == False{} : Bool}
  {M.Pay.first_week(one_off(bonus, week, limit), [month_salary(first, due_a, 1n+extra_a), month_salary(second, due_b, 1n+extra_b), one_off(bonus, week, limit)])
    == Nat.add(due_a, 1n+extra_a) : Nat}

# 6(3) is about one source: another employer's salary moves nothing.
law a_bonus_from_another_employer_is_not_moved:
  for +salary: Nat
  for +bonus: Nat
  for +limit: Nat
  for +week: Nat
  for +due: Nat
  for +extra: Nat
  {M.Pay.first_week(M.Pay{bonus, week, week, 1n, M.OneOff{}, M.NoPeriod{limit, 0n}}, [month_salary(salary, due, extra)])
    == week : Nat}

# 18. A £200 bonus beside a £500 monthly salary, limit £128 (whole pounds): placed as
# regulations 6(2)(b) and 6(3) say, one week is caught; added to the month, four.
def bonus_apart() -> +List<M.Pay>:
  [month_salary(500n, 0n, 4n), one_off(200n, 0n, 128n), month_salary(500n, 4n, 5n)]

law the_bonus_apart_catches_one_week:
  {caught(128n, 9n, no_facts(), Nil{}, bonus_apart()) == 1n : Nat}

law the_bonus_in_the_month_catches_four:
  {caught(128n, 9n, no_facts(), Nil{}, [month_salary(700n, 0n, 4n), month_salary(500n, 4n, 5n)]) == 4n : Nat}

# Regulation 8(2): two regular payments in one week
# -------------------------------------------------

# 19. From one employer, the later one adds nothing in that week.
law a_second_regular_payment_adds_nothing:
  for +source: Nat
  for +first: M.Amount
  for +second: M.Amount
  {M.week_amount([M.Entry{source, M.Regular{}, first}, M.Entry{source, M.Regular{}, second}]) == first : M.Amount}

# 20. From two employers, they add up.
law two_employers_add_up:
  for +first: M.Amount
  for +second: M.Amount
  {M.week_amount([M.Entry{0n, M.Regular{}, first}, M.Entry{1n, M.Regular{}, second}]) == M.Amount.add(first, second) : M.Amount}

# The same where the two are paid for different kinds of period: 40p "a month" is 480/52 of
# a penny a week, 20p for 14 days is 10p, together 19p and a fraction.
def unlike_periods() -> +List<M.Pay>:
  [M.Pay{40n, 0n, 1n, 0n, M.Regular{}, M.Month{}}, M.Pay{20n, 0n, 1n, 1n, M.Regular{}, M.Days{14n}}]

law unlike_periods_reach_19p:
  {caught(18n, 1n, no_facts(), Nil{}, unlike_periods()) == 1n : Nat}

law unlike_periods_do_not_reach_20p:
  {caught(19n, 1n, no_facts(), Nil{}, unlike_periods()) == 0n : Nat}

# Where neither period divides into the other, the two are put over the smallest number both
# divide: a tenth and a fourteenth are 12 seventieths, a 28th and a 35th are 9 over 140.
law a_tenth_and_a_fourteenth_are_put_over_seventy:
  {M.Amount.add(M.Amount{1n, 10n}, M.Amount{1n, 14n}) == M.Amount{12n, 70n} : M.Amount}

law a_28th_and_a_35th_are_put_over_140:
  {M.Amount.add(M.Amount{1n, 28n}, M.Amount{1n, 35n}) == M.Amount{9n, 140n} : M.Amount}

# Back pay due beside the regular pay is added to it (the guide's reading, 15757).
law arrears_are_added_to_the_regular_pay:
  for +source: Nat
  for +regular: M.Amount
  for +back: M.Amount
  {M.week_amount([M.Entry{source, M.Regular{}, regular}, M.Entry{source, M.Arrears{}, back}])
    == M.Amount.add(regular, back) : M.Amount}

# Averaging, 1996 regulation 8(3)
# -------------------------------

# 21. Unless earnings have changed more than once, or the pattern is not working every
# week, nothing can be averaged.
law without_the_gateway_nothing_is_averaged:
  for +facts: M.Facts
  for +steps: +List<M.Step>
  for +absent: +List<Bool>
  for +amounts: +List<M.Amount>
  for h: {M.gateway(facts, amounts) == False{} : Bool}
  {M.averaged(facts, steps, absent, amounts) == amounts : +List<M.Amount>}

# One lasting change is not enough, whatever the two figures and however long each ran.
law one_lasting_change_does_not_open_averaging:
  for +earlier: M.Amount
  for +later: M.Amount
  for +first: Nat
  for +rest: Nat
  {M.gateway(no_facts(), List.append(&2, M.Amount, List.replicate(M.Amount, first, earlier), List.replicate(M.Amount, rest, later)))
    == False{} : Bool}

# Two changes are (one worked case).
law two_changes_open_averaging:
  {M.gateway(no_facts(), [M.Amount{180n, 1n}, M.Amount{210n, 1n}, M.Amount{180n, 1n}]) == True{} : Bool}

# 22. With a recognisable cycle, (b) is not open; without one, (a) is not.
law with_a_cycle_no_other_period:
  for +cycle: Nat
  for +first: Nat
  for +weeks: Nat
  for +from: Nat
  for +span: Nat
  {M.permitted_step(1n+cycle, M.Step{False{}, first, weeks, from, span}) == False{} : Bool}

law without_a_cycle_no_cycle_average:
  for +first: Nat
  for +weeks: Nat
  for +from: Nat
  for +span: Nat
  {M.permitted_step(0n, M.Step{True{}, first, weeks, from, span}) == False{} : Bool}

# (a) takes "one complete cycle": no other number of weeks will do.
law only_a_whole_cycle_is_allowed:
  for +cycle: Nat
  for +first: Nat
  for +weeks: Nat
  for +from: Nat
  for +span: Nat
  for h: {Nat.is_eq(weeks, cycle) == False{} : Bool}
  {M.permitted_step(cycle, M.Step{True{}, first, weeks, from, span}) == False{} : Bool}

# Nor will a period running past the weeks there are figures for: nothing is averaged.
law a_period_running_past_the_weeks_given_is_not_averaged:
  for +facts: M.Facts
  for +by_cycle: Bool
  for +first: Nat
  for +weeks: Nat
  for +from: Nat
  for +span: Nat
  for +absent: +List<Bool>
  for +amounts: +List<M.Amount>
  for h: {Nat.is_lt(List.length(&2, M.Amount, amounts), Nat.add(first, weeks)) == True{} : Bool}
  {M.averaged(facts, [M.Step{by_cycle, first, weeks, from, span}], absent, amounts) == amounts : +List<M.Amount>}

# (a) leaves "other absences" out of the cycle; (b) has no such words.
def left_out(away: Bool, amount: M.Amount, rest: +List<M.Amount>) -> +List<M.Amount>:
  match away:
    case True{}:
      rest
    case False{}:
      amount <> rest

def without_absences(amounts: +List<M.Amount>, absent: +List<Bool>) -> +List<M.Amount>:
  match amounts absent:
    case a <> more b <> others:
      left_out(b, a, without_absences(more, others))
    case _ _:
      Nil{}

def with_every_week(amounts: +List<M.Amount>, absent: +List<Bool>) -> +List<M.Amount>:
  match amounts absent:
    case a <> more b <> others:
      a <> with_every_week(more, others)
    case _ _:
      Nil{}

law in_a_cycle_other_absences_are_left_out:
  for +amounts: +List<M.Amount>
  for +absent: +List<Bool>
  {M.window(amounts, absent, 0n, List.length(&2, M.Amount, amounts), True{}) == without_absences(amounts, absent) : +List<M.Amount>}

law outside_a_cycle_every_week_stays_in:
  for +amounts: +List<M.Amount>
  for +absent: +List<Bool>
  {M.window(amounts, absent, 0n, List.length(&2, M.Amount, amounts), False{}) == with_every_week(amounts, absent) : +List<M.Amount>}

# 23. A period averaged and applied to itself is all or nothing.
law one_period_is_all_or_nothing:
  for +limit: Nat
  for +amount: M.Amount
  for +others: +List<M.Amount>
  for h: {M.gateway(no_facts(), amount <> others) == True{} : Bool}
  {M.count(M.judge(same_limit(List.length(&2, M.Amount, amount <> others), limit),
      M.averaged(no_facts(), [M.Step{False{}, 0n, List.length(&2, M.Amount, amount <> others), 0n, List.length(&2, M.Amount, amount <> others)}], no_marks(List.length(&2, M.Amount, amount <> others)), amount <> others),
      no_marks(List.length(&2, M.Amount, amount <> others))))
    == lost_if(M.over(limit, M.mean(amount <> others)), List.length(&2, M.Amount, amount <> others)) : Nat}

# 24. Leaving an absent week with no earnings out of a cycle never lowers the average: if
# the total over `more` weeks is over the limit, so is the same total over fewer.
law leaving_a_week_out_never_lowers_the_average:
  for +limit: Nat
  for +num: Nat
  for +den: Nat
  for +fewer: Nat
  for +more: Nat
  for hle: {Nat.is_le(fewer, more) == True{} : Bool}
  for hover: {M.over(limit, M.divide(M.Amount{num, den}, more)) == True{} : Bool}
  {M.over(limit, M.divide(M.Amount{num, den}, fewer)) == True{} : Bool}

# Every average is taken from the figures as paid, never from another average's result.
law every_average_is_taken_from_the_figures_as_paid:
  for +one: M.Step
  for +two: M.Step
  for +paid: +List<M.Amount>
  for +absent: +List<Bool>
  for +current: +List<M.Amount>
  {M.apply_steps([one, two], paid, absent, current) == M.apply_step(two, paid, absent, M.apply_step(one, paid, absent, current))
    : +List<M.Amount>}

# 25. Averaging can save weeks and can cost them (whole pounds, limit £204).
def one_step(first: Nat, weeks: Nat, apply_first: Nat, apply_weeks: Nat) -> M.Step:
  M.Step{False{}, first, weeks, apply_first, apply_weeks}

def a_little_high() -> +List<M.Pay>:
  weeks_of([220n, 180n, 200n, 180n, 180n], 0n)

def one_big_week() -> +List<M.Pay>:
  weeks_of([0n, 1100n, 0n, 0n, 0n], 0n)

law a_little_high_unaveraged:
  {caught(204n, 5n, no_facts(), Nil{}, a_little_high()) == 1n : Nat}

law a_little_high_averaged:
  {caught(204n, 5n, no_facts(), [one_step(0n, 5n, 0n, 5n)], a_little_high()) == 0n : Nat}

law one_big_week_unaveraged:
  {caught(204n, 5n, no_facts(), Nil{}, one_big_week()) == 1n : Nat}

law one_big_week_averaged:
  {caught(204n, 5n, no_facts(), [one_step(0n, 5n, 0n, 5n)], one_big_week()) == 5n : Nat}

# 26. One history treated five ways under (b), no averaging or one of four, losing from
# none of ten weeks to five.
def ten() -> +List<M.Pay>:
  weeks_of([500n, 0n, 0n, 0n, 0n, 260n, 260n, 260n, 260n, 0n], 0n)

law ten_weeks_unaveraged:
  {caught(204n, 10n, no_facts(), Nil{}, ten()) == 5n : Nat}

law ten_weeks_in_pairs:
  {caught(204n, 10n, no_facts(), [one_step(0n, 2n, 0n, 2n), one_step(2n, 2n, 2n, 2n), one_step(4n, 2n, 4n, 2n), one_step(6n, 2n, 6n, 2n), one_step(8n, 2n, 8n, 2n)], ten()) == 4n : Nat}

law ten_weeks_in_fives:
  {caught(204n, 10n, no_facts(), [one_step(0n, 5n, 0n, 5n), one_step(5n, 5n, 5n, 5n)], ten()) == 5n : Nat}

law ten_weeks_all_together:
  {caught(204n, 10n, no_facts(), [one_step(0n, 10n, 0n, 10n)], ten()) == 0n : Nat}

law ten_weeks_looking_back_five:
  {caught(204n, 10n, no_facts(), [one_step(0n, 5n, 5n, 5n)], ten()) == 1n : Nat}

# 27. The allowance goes once for each week caught.
def one_for_each(+rate: Nat, answers: +List<Bool>) -> Nat:
  match answers:
    case Nil{}:
      0n
    case True{} <> rest:
      Nat.add(rate, one_for_each(rate, rest))
    case False{} <> rest:
      one_for_each(rate, rest)

law the_allowance_goes_for_each_week:
  for +rate: Nat
  for +answers: +List<Bool>
  {M.allowance_lost(rate, answers) == one_for_each(rate, answers) : Nat}
