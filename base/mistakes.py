"""The mistakes planted in the shared date model to show that its claims catch them.

Run them with ``python3 mutation_check.py base`` from the top of the library, which says what
"caught" means. Each one changes DATE.bend, and the claim it names is one of LAWS.bend. A
rule that imports DATE.bend plants mistakes in the same file from its own mistakes.py, and
names a claim of its own.
"""

# Each planted mistake: its name, the text of DATE.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # Leap years
    (
        "every fourth year a leap year, whatever the century",
        "Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n)))",
        "Nat.is_eq(Nat.mod(year, 4n), 0n)",
        "the_year_2100_is_not_a_leap_year",
    ),
    (
        "every fourth hundredth year read as an ordinary century",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), ",
        "Bool.or(False{}, ",
        "the_year_2000_is_a_leap_year",
    ),
    (
        "February in a leap year of 28 days",
        "    case True{}:\n      29n",
        "    case True{}:\n      28n",
        "february_has_29_days_in_a_leap_year",
    ),
    (
        "December of 30 days",
        "                                            case 1n+k:\n                                              31n",
        "                                            case 1n+k:\n                                              30n",
        "december_has_31_days",
    ),
    (
        "November of 31 days",
        "                                            case 0n:\n                                              30n",
        "                                            case 0n:\n                                              31n",
        "november_has_30_days",
    ),
    (
        "a leap year moves the day of the week on by one",
        "    case True{}:\n      2n\n    case False{}:\n      1n",
        "    case True{}:\n      1n\n    case False{}:\n      1n",
        "a_year_on_is_every_day_of_it_counted",
    ),
    (
        "a year of 365 days left out of the count to a month",
        "Nat.add(month_length(earlier, leap), days_before_month(earlier, leap))",
        "month_length(earlier, leap)",
        "a_year_has_365_days",
    ),
    # The day of the week
    (
        "31 December 1999 a Thursday",
        "    case 0n:\n      4n\n    case 1n+fewer:\n      shift(",
        "    case 0n:\n      3n\n    case 1n+fewer:\n      shift(",
        "the_first_day_of_2000_was_a_saturday",
    ),
    (
        "Monday after Sunday left out",
        "                        case 1n+f:\n                          0n",
        "                        case 1n+f:\n                          1n",
        "after_sunday_comes_monday",
    ),
    # The next day
    (
        "the 1st of the next month written as the 2nd",
        "Date{year, 1n+month, 1n}",
        "Date{year, 1n+month, 2n}",
        "the_day_after_30_april",
    ),
    (
        "the 1st of the next year written as the 2nd",
        "Date{1n+year, 1n, 1n}",
        "Date{1n+year, 1n, 2n}",
        "the_day_after_31_december_2025",
    ),
    (
        "the last day of a month taken as having a next day in the month",
        "roll(Nat.is_lt(day, month_length(from_zero(month), leap(year))),",
        "roll(Nat.is_le(day, month_length(from_zero(month), leap(year))),",
        "the_day_after_28_february_2025",
    ),
    (
        "counting on a number of days without moving the date",
        "      ahead(fewer, tomorrow(date))",
        "      ahead(fewer, date)",
        "thirty_days_after_the_1st_of_april_is_the_1st_of_may",
    ),
    # A day of the calendar
    (
        "the last day of a month not a day of the calendar",
        "Bool.and(Nat.is_le(1n, day), Nat.is_le(day, month_length(from_zero(month), leap(year))))",
        "Bool.and(Nat.is_le(1n, day), Nat.is_lt(day, month_length(from_zero(month), leap(year))))",
        "the_31st_of_january_is_a_day",
    ),
    (
        "a day 0 of a month a day of the calendar",
        "Bool.and(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day),",
        "Bool.and(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(0n, day),",
        "day_0_is_not_a_day",
    ),
    # The order of dates
    (
        "the year compared the wrong way round",
        "Bool.or(Nat.is_lt(year_a, year_b),",
        "Bool.or(Nat.is_lt(year_b, year_a),",
        "the_31st_of_december_is_before_the_1st_of_january",
    ),
    (
        "dates of the same year compared without the month",
        "Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b))",
        "a_later_day_of_an_earlier_month_is_before_an_earlier_day_of_a_later_month",
    ),
    (
        "a day before itself",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b))",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_le(day_a, day_b))",
        "no_day_is_before_itself",
    ),
    (
        "no later than read the wrong way round",
        "Bool.not(earlier(b, a))",
        "Bool.not(earlier(a, b))",
        "the_13th_is_not_no_later_than_the_12th",
    ),
    # Leap years in general, and the months a leap year leaves alone
    (
        "every two hundredth year a leap year",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), ",
        "Bool.or(Nat.is_eq(Nat.mod(year, 200n), 0n), ",
        "a_leap_year_is_one_divided_by_4_and_not_by_100_or_by_400",
    ),
    (
        "April and May swapped in a leap year, which still make 366 days",
        "                  30n\n                case 1n+d:\n                  match d:\n                    case 0n:\n                      31n\n",
        "                  match leap:\n                    case True{}:\n                      31n\n                    case False{}:\n                      30n\n                case 1n+d:\n                  match d:\n                    case 0n:\n                      match leap:\n                        case True{}:\n                          30n\n                        case False{}:\n                          31n\n",
        "a_month_other_than_february_is_as_long_in_a_leap_year",
    ),
    # Business days
    (
        "Saturday taken for a day of the working week",
        "  Nat.is_le(5n, weekday)",
        "  Nat.is_le(6n, weekday)",
        "saturday_is_a_weekend_day",
    ),
    (
        "Friday taken for a day of the weekend",
        "  Nat.is_le(5n, weekday)",
        "  Nat.is_le(4n, weekday)",
        "a_day_from_monday_to_friday_is_not_a_weekend_day",
    ),
    (
        "only Saturday taken for a day of the weekend",
        "  Nat.is_le(5n, weekday)",
        "  Nat.is_eq(5n, weekday)",
        "sunday_is_a_weekend_day",
    ),
    (
        "the year left out in telling two dates apart",
        "Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b))",
        "a_date_of_another_year_is_not_the_same",
    ),
    (
        "the month left out in telling two dates apart",
        "Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))",
        "Bool.and(Nat.is_eq(year_a, year_b), Nat.is_eq(day_a, day_b))",
        "a_date_of_another_month_is_not_the_same",
    ),
    (
        "the day left out in telling two dates apart",
        "Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))",
        "Bool.and(Nat.is_eq(year_a, year_b), Nat.is_eq(month_a, month_b))",
        "a_date_of_another_day_is_not_the_same",
    ),
    (
        "a date said to be in an empty list",
        "    case Nil{}:\n      False{}\n    case holiday <> rest:",
        "    case Nil{}:\n      True{}\n    case holiday <> rest:",
        "nothing_is_listed_in_an_empty_list",
    ),
    (
        "only the first date of a list looked at",
        "Bool.or(same(date, holiday), listed(date, rest))",
        "same(date, holiday)",
        "a_date_in_the_list_is_listed",
    ),
    (
        "every date of a list taken to match",
        "Bool.or(same(date, holiday), listed(date, rest))",
        "Bool.or(Bool.not(same(date, holiday)), listed(date, rest))",
        "a_date_not_in_the_list_is_not_listed",
    ),
    (
        "Saturday a business day",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "Bool.not(listed(date, holidays))",
        "a_saturday_is_never_a_business_day",
    ),
    (
        "Sunday a business day when no day is listed",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "Bool.not(Bool.and(weekend(weekday), listed(date, holidays)))",
        "a_sunday_is_never_a_business_day",
    ),
    (
        "bank holidays not looked at",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "Bool.not(weekend(weekday))",
        "a_listed_bank_holiday_is_never_a_business_day",
    ),
    (
        "no day a business day",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "False{}",
        "a_day_that_is_neither_is_a_business_day",
    ),
    # Finding a day
    (
        "nothing found taken for a day found",
        "match found:\n    case 0n:\n      0n",
        "match found:\n    case 0n:\n      1n",
        "nothing_found_stays_nothing",
    ),
    (
        "a day found one day too soon",
        "    case 1n+days:\n      2n+days",
        "    case 1n+days:\n      1n+days",
        "a_day_found_is_one_more_day_on",
    ),
    (
        "a day in an empty list found",
        "    case Nil{}:\n      0n\n    case flag <> rest:\n      match flag:",
        "    case Nil{}:\n      1n\n    case flag <> rest:\n      match flag:",
        "no_day_is_found_in_an_empty_list",
    ),
    (
        "a day that does not count passed over without moving the place on",
        "        case False{}:\n          after(nth(rest, wanted))",
        "        case False{}:\n          nth(rest, wanted)",
        "a_day_that_does_not_count_moves_the_place_on",
    ),
    (
        "the first day found as the second",
        "            case 0n:\n              0n\n            case 1n+more:\n              match more:\n                case 0n:\n                  1n",
        "            case 0n:\n              0n\n            case 1n+more:\n              match more:\n                case 0n:\n                  2n",
        "the_first_day_counting_is_the_first_day_found",
    ),
    (
        "a day that does not count after the first not moving the place on",
        "                  after(nth(rest, 1n+others))",
        "                  nth(rest, 1n+others)",
        "the_second_counting_day_of_the_four_is_the_fourth",
    ),
]
