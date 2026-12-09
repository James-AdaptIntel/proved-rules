"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/carers_allowance_earnings`` from the top of the library, which
says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # the line
    (
        "fraction of a penny not dropped",
        "Nat.is_le(Nat.mul(den, 1n+limit), num)",
        "Bool.not(Nat.is_le(num, Nat.mul(den, limit)))",
        "unlike_periods_do_not_reach_20p",
    ),
    ("earning exactly the limit counted as over", "Nat.mul(den, 1n+limit)", "Nat.mul(den, limit)", "exactly_the_limit_keeps_the_allowance"),
    # weeks a payment counts for
    (
        "a small one-off always counts for a week",
        "Nat.max(least, whole(pence, limit, limit))",
        "Nat.max(1n, whole(pence, limit, limit))",
        "a_one_off_catches_its_spread_weeks",
    ),
    (
        "a part week counted as a whole one",
        "Nat.max(least, whole(pence, limit, limit))",
        "Nat.max(least, 1n+whole(pence, limit, limit))",
        "the_bonus_apart_catches_one_week",
    ),
    (
        "a one-off divided by the limit, not the limit and a penny",
        "      1n+whole(p, limit, limit)",
        "      1n+whole(p, limit, Nat.sub(limit, 1n))",
        "spread_weeks_are_not_one_fewer",
    ),
    (
        "a month's salary counted in one week only",
        "    case Month{}:\n      Nat.max(1n, Nat.sub(next, due))",
        "    case Month{}:\n      1n",
        "a_monthly_salary_catches_every_week_until_the_next",
    ),
    # the weekly amount
    ("a few days' pay scaled up to a week", "Nat.is_le(days, 7n)", "Nat.is_le(days, 1n)", "a_week_or_less_is_not_scaled"),
    ("a month taken as four weeks", "Amount{Nat.mul(12n, pence), 52n}", "Amount{pence, 4n}", "monthly_is_times_12_over_52"),
    ("three months taken as twelve weeks", "Amount{Nat.mul(4n, pence), 52n}", "Amount{pence, 12n}", "three_monthly_is_times_4_over_52"),
    (
        "a year taken as 48 weeks",
        "    case Year{}:\n      Amount{pence, 52n}",
        "    case Year{}:\n      Amount{pence, 48n}",
        "yearly_is_over_52",
    ),
    (
        "a longer period taken as five days a week",
        "Amount{Nat.mul(7n, pence), days}",
        "Amount{Nat.mul(5n, pence), days}",
        "longer_than_a_week_is_times_7_over_days",
    ),
    (
        "a one-off not spread over its weeks",
        "Amount{pence, Nat.max(1n, weeks)}",
        "Amount{pence, 1n}",
        "a_one_off_catches_its_spread_weeks",
    ),
    # which weeks, and what adds to what
    ("a bonus shares weeks with the salary", "after_regular(pays, source, due)", "due", "a_one_off_waits_for_the_salary_weeks_to_end"),
    (
        "a bonus waits only for the first listed of two salaries to end",
        "            Nat.max(Nat.add(due, weeks_counted(period, pence, due, next)), so_far),",
        "            Nat.add(due, weeks_counted(period, pence, due, next)),",
        "a_one_off_waits_for_the_last_of_two_salaries_to_end",
    ),
    (
        "a bonus moved past a salary that does not cover its week",
        "Bool.and(Nat.is_eq(from, source), covers(due, weeks_counted(period, pence, due, next), week))",
        "Nat.is_eq(from, source)",
        "a_salary_that_does_not_cover_the_week_moves_nothing",
    ),
    (
        "a bonus waits for another employer's salary",
        "Nat.is_eq(from, source)",
        "Nat.is_le(0n, Nat.add(from, source))",
        "a_bonus_from_another_employer_is_not_moved",
    ),
    (
        "two regular payments from one employer both count",
        "keep(listed(source, taken), amount,",
        "keep(False{}, amount,",
        "a_second_regular_payment_adds_nothing",
    ),
    (
        "two employers capped as if one",
        "Bool.or(Nat.is_eq(source, s), listed(source, rest))",
        "Bool.or(Nat.is_le(0n, Nat.add(source, s)), listed(source, rest))",
        "two_employers_add_up",
    ),
    (
        "arrears capped like a second regular payment",
        "        case Arrears{}:\n          amount <> capped(rest, taken)",
        "        case Arrears{}:\n          keep(listed(source, taken), amount, capped(rest, source <> taken))",
        "arrears_are_added_to_the_regular_pay",
    ),
    ("only one of two employers counted", "Amount.add(a, total(b <> rest))", "a", "two_employers_add_up"),
    (
        "unlike fractions added wrongly",
        "Amount{Nat.add(Nat.mul(a, Nat.div(d, g)), Nat.mul(c, Nat.div(b, g))), Nat.mul(b, Nat.div(d, g))}",
        "Amount{Nat.add(a, c), Nat.mul(b, Nat.div(d, g))}",
        "a_tenth_and_a_fourteenth_are_put_over_seventy",
    ),
    (
        "the number dividing both periods found by dividing, not by the remainder",
        "common(fewer, 1n+less, Nat.mod(a, 1n+less))",
        "common(fewer, 1n+less, Nat.div(a, 1n+less))",
        "a_28th_and_a_35th_are_put_over_140",
    ),
    # averaging
    (
        "averaging allowed without the gateway",
        "Nat.is_le(2n, changes(amounts))",
        "Nat.is_le(0n, changes(amounts))",
        "one_lasting_change_does_not_open_averaging",
    ),
    (
        "one change enough to average",
        "Nat.is_le(2n, changes(amounts))",
        "Nat.is_le(1n, changes(amounts))",
        "one_lasting_change_does_not_open_averaging",
    ),
    (
        "part of a cycle allowed",
        "Bool.and(Nat.is_le(1n, cycle), Nat.is_eq(weeks, cycle))",
        "Nat.is_le(1n, cycle)",
        "only_a_whole_cycle_is_allowed",
    ),
    (
        "other periods allowed despite a cycle",
        "          Nat.is_eq(cycle, 0n)",
        "          Nat.is_le(0n, cycle)",
        "with_a_cycle_no_other_period",
    ),
    ("absent weeks kept in a cycle", "keep(Bool.and(drop, b), a,", "keep(False{}, a,", "in_a_cycle_other_absences_are_left_out"),
    ("absent weeks dropped from every average", "keep(Bool.and(drop, b), a,", "keep(b, a,", "outside_a_cycle_every_week_stays_in"),
    (
        "average divided by a week too many",
        "divide(total(kept), List.length(&2, Amount, kept))",
        "divide(total(kept), 1n+List.length(&2, Amount, kept))",
        "one_big_week_averaged",
    ),
    (
        "average applied to one week only",
        "value <> overwrite(more, 0n, n, value)",
        "value <> overwrite(more, 0n, 0n, value)",
        "one_period_is_all_or_nothing",
    ),
    (
        "a later average built on an earlier one",
        "current: +List<Amount>) -> +List<Amount>:\n  match steps:\n    case Nil{}:\n      current\n    case s <> rest:\n      apply_steps(rest, original, absent, apply_step(s, original, absent, current))",
        "+current: +List<Amount>) -> +List<Amount>:\n  match steps:\n    case Nil{}:\n      current\n    case s <> rest:\n      apply_steps(rest, original, absent, apply_step(s, current, absent, current))",
        "every_average_is_taken_from_the_figures_as_paid",
    ),
    (
        "the averaging period starts a week late",
        "use(window(original, absent, first, weeks, by_cycle)",
        "use(window(original, absent, 1n+first, weeks, by_cycle)",
        "one_period_is_all_or_nothing",
    ),
    # the following week and the money
    ("a disregarded week still counted", "Bool.and(Bool.not(d), over(l, a))", "over(l, a)", "a_disregarded_week_never_counts"),
    (
        "allowance lost once, however many weeks",
        "Nat.mul(count(answers), rate)",
        "Nat.mul(Nat.min(count(answers), 1n), rate)",
        "the_allowance_goes_for_each_week",
    ),
]


def as_worked(answer: dict) -> dict:
    """The answer in the terms the worked examples use: the weeks caught, counted from 1."""
    weeks = answer["treated_as_employed"]
    return {
        "caught_weeks": [week for week, caught in enumerate(weeks, 1) if caught],
        "allowance_lost_pence": answer["allowance_lost_pence"],
        "averaging_used": answer["averaging_used"],
    }
