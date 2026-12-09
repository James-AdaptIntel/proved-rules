"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/app_scam_deadlines`` from the top of the library, which
says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The calendar
    (
        "31 December 1999 taken for a Thursday",
        "def eve(+years: Nat) -> Nat:\n  match years:\n    case 0n:\n      4n",
        "def eve(+years: Nat) -> Nat:\n  match years:\n    case 0n:\n      3n",
        "the_first_day_of_2000_was_a_saturday",
    ),
    (
        "a leap year moving the day of the week on by one day",
        "    case True{}:\n      2n\n    case False{}:\n      1n",
        "    case True{}:\n      1n\n    case False{}:\n      1n",
        "a_year_on_is_every_day_of_it_counted",
    ),
    (
        "a year of 365 days moving the day of the week on by two days",
        "    case True{}:\n      2n\n    case False{}:\n      1n",
        "    case True{}:\n      2n\n    case False{}:\n      2n",
        "a_year_on_is_every_day_of_it_counted",
    ),
    (
        "January given 30 days",
        "    case 0n:\n      31n\n    case 1n+a:",
        "    case 0n:\n      30n\n    case 1n+a:",
        "the_rules_began_on_a_monday",
    ),
    (
        "February given 28 days every year",
        "    case True{}:\n      29n",
        "    case True{}:\n      28n",
        "the_day_after_28_february_2024",
    ),
    (
        "every fourth year a leap year",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))))",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Nat.is_eq(Nat.mod(year, 4n), 0n))",
        "the_day_after_28_february_2100",
    ),
    (
        "after the last day of a month, the first of the same month",
        "Date{year, 1n+month, 1n}",
        "Date{year, month, 1n}",
        "the_day_after_28_february_2025",
    ),
    (
        "after 31 December, 1 January of the same year",
        "Date{1n+year, 1n, 1n}",
        "Date{year, 1n, 1n}",
        "the_day_after_31_december_2025",
    ),
    (
        "a number of days on stands still",
        "ahead(fewer, tomorrow(date))",
        "ahead(fewer, date)",
        "fifty_five_days_after_3_april_2025",
    ),
    # Business days
    (
        "Saturday a business day",
        "Nat.is_le(5n, weekday)",
        "Nat.is_le(6n, weekday)",
        "a_saturday_is_never_a_business_day",
    ),
    (
        "Friday not a business day",
        "Nat.is_le(5n, weekday)",
        "Nat.is_le(4n, weekday)",
        "five_business_days_from_a_thursday",
    ),
    (
        "bank holidays not looked at",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "Bool.not(weekend(weekday))",
        "a_listed_bank_holiday_is_never_a_business_day",
    ),
    (
        "a bank holiday matched on the day of the month alone",
        "Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))",
        "Nat.is_eq(day_a, day_b)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    # Stopping the clock
    (
        "the day of the request counted",
        "Bool.and(no_later(requested, date), Bool.or(waiting, earlier(date, answered)))",
        "Bool.and(earlier(requested, date), Bool.or(waiting, earlier(date, answered)))",
        "the_day_of_a_request_still_waiting_is_stopped",
    ),
    (
        "the day of the answer not counted",
        "Bool.or(waiting, earlier(date, answered))",
        "Bool.or(waiting, no_later(date, answered))",
        "the_day_of_the_answer_is_not_stopped",
    ),
    (
        "a request still waiting stops nothing",
        "Bool.or(waiting, earlier(date, answered))",
        "earlier(date, answered)",
        "the_day_of_a_request_still_waiting_is_stopped",
    ),
    (
        "only the first request stops the clock",
        "Bool.or(stopped_by(date, pause), stopped(date, rest))",
        "stopped_by(date, pause)",
        "the_clock_is_stopped_while_any_request_stops_it",
    ),
    (
        "the clock stopped on every day once any request is made",
        "Bool.or(stopped_by(date, pause), stopped(date, rest))",
        "True{}",
        "a_request_that_does_not_stop_a_day_changes_nothing",
    ),
    (
        "a day counted though the clock is stopped",
        "Bool.and(business(weekday, date, holidays), Bool.not(stopped(date, pauses)))",
        "business(weekday, date, holidays)",
        "a_day_on_which_the_clock_is_stopped_does_not_count",
    ),
    # Counting the days
    (
        "the day of the report counted",
        "counts(next(weekday), tomorrow(date), holidays, pauses) <> flags(",
        "counts(weekday, date, holidays, pauses) <> flags(",
        "each_day_of_the_count_is_its_own_day",
    ),
    (
        "the day of the week not moved on",
        "flags(fewer, tomorrow(date), next(weekday), holidays, pauses)",
        "flags(fewer, tomorrow(date), weekday, holidays, pauses)",
        "each_day_of_the_count_is_its_own_day",
    ),
    (
        "a day that counts passed over",
        "after(nth(rest, 1n+others))",
        "after(nth(rest, 2n+others))",
        "a_day_is_found_when_enough_days_count",
    ),
    (
        "a later day found a day early",
        "      2n+days",
        "      1n+days",
        "the_day_found_counts",
    ),
    # The time limits
    (
        "four business days for five",
        "holidays, pauses), 5n)",
        "holidays, pauses), 4n)",
        "five_business_days_from_a_thursday",
    ),
    (
        "six business days for five",
        "holidays, pauses), 5n)",
        "holidays, pauses), 6n)",
        "five_business_days_from_a_thursday",
    ),
    (
        "34 business days for 35",
        "holidays, []), 35n)",
        "holidays, []), 34n)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "36 business days for 35",
        "holidays, []), 35n)",
        "holidays, []), 36n)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "the 35th business day looked for in only 40 days",
        "flags(366n, reported, weekday(reported), holidays, [])",
        "flags(40n, reported, weekday(reported), holidays, [])",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "the fifth counted day looked for past the 35th business day",
        "flags(close_days(reported, holidays), reported, weekday(reported), holidays, pauses)",
        "flags(366n, reported, weekday(reported), holidays, pauses)",
        "the_fifth_counted_day_is_not_looked_for_past_the_35th_business_day",
    ),
    (
        "the later of the fifth counted day and the 35th business day taken",
        "Nat.min(1n+days, close)",
        "Nat.max(1n+days, close)",
        "a_fifth_counted_day_by_then_is_the_time_limit",
    ),
    (
        "a day taken to be before itself",
        "Nat.is_lt(day_a, day_b)",
        "Nat.is_le(day_a, day_b)",
        "done_on_the_last_day_is_in_time",
    ),
    (
        "no time limit when the clock stays stopped",
        "    case 0n:\n      close\n",
        "    case 0n:\n      0n\n",
        "with_no_fifth_counted_day_by_then_the_35th_business_day_is_the_time_limit",
    ),
    (
        "four business days for the receiving firm",
        "holidays, []), 5n)",
        "holidays, []), 4n)",
        "a_contribution_notified_before_christmas",
    ),
    (
        "the last day of the time limit counted as late",
        "no_later(done, ahead(days, start))",
        "earlier(done, ahead(days, start))",
        "done_on_the_last_day_is_in_time",
    ),
    (
        "nought taken for a day found",
        "Nat.is_lt(0n, days)",
        "True{}",
        "nought_is_no_day_found",
    ),
    # Stopping the clock and bank holidays never bring a day forward
    (
        "two requests open at once cancelling each other",
        "    case pause <> rest:\n      Bool.or(stopped_by(date, pause), stopped(date, rest))",
        "    case +pause <> +rest:\n      Bool.and(Bool.or(stopped_by(date, pause), stopped(date, rest)), Bool.not(Bool.and(stopped_by(date, pause), stopped(date, rest))))",
        "another_request_never_brings_the_time_limit_forward",
    ),
    (
        "only the first bank holiday of the list looked at",
        "Bool.or(same(date, holiday), listed(date, rest))",
        "same(date, holiday)",
        "another_bank_holiday_never_brings_the_35th_business_day_forward",
    ),
    (
        "a time limit of one day when no fifth counted day comes",
        "    case 0n:\n      close\n",
        "    case 0n:\n      1n\n",
        "another_bank_holiday_never_brings_the_time_limit_forward",
    ),
    (
        "only the first bank holiday of the list looked at for the receiving firm",
        "def contribution_days(+notified: Date, holidays: +List<Date>) -> Nat:\n  nth(flags(366n, notified, weekday(notified), holidays, []), 5n)",
        "def first_only(holidays: +List<Date>) -> +List<Date>:\n  match holidays:\n    case Nil{}:\n      []\n    case holiday <> +rest:\n      [holiday]\n\ndef contribution_days(+notified: Date, holidays: +List<Date>) -> Nat:\n  nth(flags(366n, notified, weekday(notified), first_only(holidays), []), 5n)",
        "another_bank_holiday_never_brings_the_contributions_day_forward",
    ),
    # The bank holidays on file
    (
        "Scotland's bank holidays left out of the list on file",
        "put_together(england_and_wales(), put_together(scotland(), northern_ireland()))",
        "put_together(england_and_wales(), northern_ireland())",
        "every_scottish_bank_holiday_is_on_the_list_on_file",
    ),
    (
        "Northern Ireland's bank holidays left out of the list on file",
        "put_together(scotland(), northern_ireland())",
        "scotland()",
        "every_northern_ireland_bank_holiday_is_on_the_list_on_file",
    ),
    (
        "Christmas Day 2025 left out of every list on file",
        "def holidays_on_file() -> +List<Date>:\n  put_together(england_and_wales(), put_together(scotland(), northern_ireland()))",
        "def leave_out(same_day: Bool, first: Date, rest: +List<Date>) -> +List<Date>:\n  match same_day:\n    case True{}:\n      rest\n    case False{}:\n      first <> rest\n\ndef without(+day: Date, +list: +List<Date>) -> +List<Date>:\n  match list:\n    case Nil{}:\n      []\n    case +first <> rest:\n      leave_out(same(day, first), first, without(day, rest))\n\ndef holidays_on_file() -> +List<Date>:\n  without(Date{25n, 12n, 25n}, put_together(england_and_wales(), put_together(scotland(), northern_ireland())))",
        "every_england_and_wales_bank_holiday_is_on_the_list_on_file",
    ),
    (
        "St Andrew's Day 2025 listed a day early",
        "Date{25n, 12n, 1n}",
        "Date{25n, 11n, 30n}",
        "nothing_else_is_on_the_list_on_file",
    ),
    (
        "the list taken to cover 2030",
        "def last_year_on_file() -> Nat:\n  29n",
        "def last_year_on_file() -> Nat:\n  30n",
        "the_list_covers_no_day_of_a_year_after_2029",
    ),
    (
        "the list taken to cover only to 2028",
        "def last_year_on_file() -> Nat:\n  29n",
        "def last_year_on_file() -> Nat:\n  28n",
        "the_list_covers_every_day_of_a_year_up_to_2029",
    ),
    (
        "the end of the list checked a day after the day counted to",
        "kept(covered_by_the_list(ahead(days, start)), days)",
        "kept(covered_by_the_list(ahead(1n+days, start)), days)",
        "past_the_end_of_the_list_there_is_no_answer",
    ),
    (
        "the end of the list checked a day after the day counted to, for the receiving firm",
        "within_the_list(contribution_days(notified, holidays_on_file()), notified)",
        "kept(covered_by_the_list(ahead(1n+contribution_days(notified, holidays_on_file()), notified)), contribution_days(notified, holidays_on_file()))",
        "the_contributions_fifth_day_after_20_december_2029_is_answered",
    ),
    (
        "a count within the list given a day too many",
        "    case True{}:\n      days\n    case False{}:\n      0n",
        "    case True{}:\n      1n+days\n    case False{}:\n      0n",
        "within_the_list_the_count_is_unchanged",
    ),
    (
        "an answer given only past the end of the list",
        "    case True{}:\n      days\n    case False{}:\n      0n",
        "    case True{}:\n      0n\n    case False{}:\n      days",
        "past_the_end_of_the_list_there_is_no_answer",
    ),
]
