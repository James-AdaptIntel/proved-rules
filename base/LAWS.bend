# The claims about DATE.bend. Each is open here; PROOF.bend fills every one, and `bend
# PROOF.bend` is the gate. A rule that imports DATE.bend may rest on every claim here.
#
# The numbers are written out here, not borrowed from the model. Years are counted from 2000
# where a claim is about the day of the week (D.Date{25n, 4n, 3n} is 3 April 2025) and are
# any number where it is not. Days of the week are numbered from Monday, 0n, to Sunday, 6n.

import Base
import ./DATE.bend as D

# The order of dates
# ------------------

# No day is before itself ...
law no_day_is_before_itself:
  for +date: D.Date
  {D.earlier(date, date) == False{} : Bool}

# ... so every day is no later than itself.
law every_day_is_no_later_than_itself:
  for +date: D.Date
  {D.no_later(date, date) == True{} : Bool}

# A day before a day that is before a third is before the third.
law a_day_before_an_earlier_day_is_before:
  for +a: D.Date
  for +b: D.Date
  for +c: D.Date
  for h1: {D.earlier(a, b) == True{} : Bool}
  for h2: {D.earlier(b, c) == True{} : Bool}
  {D.earlier(a, c) == True{} : Bool}

# A day no later than a day that is no later than a third is no later than the third ...
law no_later_carries_on:
  for +a: D.Date
  for +b: D.Date
  for +c: D.Date
  for h1: {D.no_later(a, b) == True{} : Bool}
  for h2: {D.no_later(b, c) == True{} : Bool}
  {D.no_later(a, c) == True{} : Bool}

# ... and of any two days, one is no later than the other, so the days are in a line.
law of_two_days_one_is_no_later:
  for +a: D.Date
  for +b: D.Date
  {Bool.or(D.no_later(a, b), D.no_later(b, a)) == True{} : Bool}

# The calendar
# ------------

# The day of the week a number of days on, a day at a time.
def on(days: Nat, weekday: Nat) -> Nat:
  match days:
    case 0n:
      weekday
    case 1n+fewer:
      on(fewer, D.next(weekday))

# The day after any day of the calendar falls on the next day of the week. This holds at
# the end of a month, at the end of February in a leap year or not, and at the end of a
# year, for every year from 2000 on.
law the_day_after_is_the_next_day_of_the_week:
  for +date: D.Date
  for +h: {D.real(date) == True{} : Bool}
  {D.weekday(D.tomorrow(date)) == D.next(D.weekday(date)) : Nat}

# ... the day after a day of the calendar is a day of the calendar ...
law the_day_after_is_a_day_of_the_calendar:
  for +date: D.Date
  for +h: {D.real(date) == True{} : Bool}
  {D.real(D.tomorrow(date)) == True{} : Bool}

# ... so any number of days on, the day of the week worked out from the calendar is the
# one reached by counting on a day at a time. A rule that counts day by day, as the count of
# business days in app_scam_deadlines does, then gets the calendar's Saturdays and Sundays.
law any_number_of_days_on_the_day_of_the_week_is_the_calendars:
  for +days: Nat
  for +date: D.Date
  for +h: {D.real(date) == True{} : Bool}
  {D.weekday(D.ahead(days, date)) == on(days, D.weekday(date)) : Nat}

# After Sunday comes Monday.
law after_sunday_comes_monday:
  {D.next(6n) == 0n : Nat}

# The model does not count through a whole year a day at a time. It moves the day of the
# week on by one for a year of 365 days and by two for a leap year. That is the same
# thing: counting on from one 31 December, a day at a time through every day of the year
# that follows, reaches the day of the week the model gives for the next 31 December ...
law a_year_on_is_every_day_of_it_counted:
  for +year: Nat
  {D.eve(1n+year) == on(D.days_before_month(12n, D.leap(year)), D.eve(year)) : Nat}

# ... and the days of a year are 365, or 366 in a leap year.
law a_year_has_365_days:
  {D.days_before_month(12n, False{}) == 365n : Nat}

law a_leap_year_has_366_days:
  {D.days_before_month(12n, True{}) == 366n : Nat}

# A year is a leap year when four divides it and a hundred does not, or when four hundred
# does: for every year, counted from 2000 or in full.
law a_leap_year_is_one_divided_by_4_and_not_by_100_or_by_400:
  for +year: Nat
  {D.leap(year) == Bool.or(Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))), Nat.is_eq(Nat.mod(year, 400n), 0n)) : Bool}

# Only February is longer in a leap year: every other month is as long as in any other year.
law a_month_other_than_february_is_as_long_in_a_leap_year:
  for +month: Nat
  for h: {Nat.is_eq(month, 1n) == False{} : Bool}
  {D.month_length(month, True{}) == D.month_length(month, False{}) : Nat}


# The day after any day is later than it, at the end of a month and a year as at any other
# time ...
law the_day_after_is_later:
  for +date: D.Date
  {D.earlier(date, D.tomorrow(date)) == True{} : Bool}

# ... so any number of days on, from a day of the calendar, is later than the day itself.
law any_number_of_days_on_is_later:
  for +n: Nat
  for +date: D.Date
  for +h: {D.real(date) == True{} : Bool}
  {D.earlier(date, D.ahead(1n+n, date)) == True{} : Bool}

# The parts the calendar is made of
# ---------------------------------

law counting_on_no_days_leaves_the_day_of_the_week:
  for +weekday: Nat
  {D.shift(0n, weekday) == weekday : Nat}

law three_days_after_a_friday_is_a_monday:
  {D.shift(3n, 4n) == 0n : Nat}

law february_is_one_day_longer_in_a_leap_year:
  {Nat.add(D.february(False{}), 1n) == D.february(True{}) : Nat}

law february_of_an_ordinary_year_has_28_days:
  {D.february(False{}) == 28n : Nat}

law january_is_month_0:
  {D.from_zero(1n) == 0n : Nat}

law december_is_month_11:
  {D.from_zero(12n) == 11n : Nat}

law an_ordinary_year_moves_the_day_of_the_week_on_by_1:
  {D.year_shift(False{}) == 1n : Nat}

law a_leap_year_moves_the_day_of_the_week_on_by_2:
  {D.year_shift(True{}) == 2n : Nat}

law rolling_on_within_a_month_adds_a_day:
  {D.roll(True{}, True{}, 25n, 4n, 3n) == D.Date{25n, 4n, 4n} : D.Date}

law rolling_on_from_the_end_of_a_month_begins_the_next:
  {D.roll(False{}, True{}, 25n, 4n, 30n) == D.Date{25n, 5n, 1n} : D.Date}

law rolling_on_from_the_end_of_a_year_begins_the_next:
  {D.roll(False{}, False{}, 25n, 12n, 31n) == D.Date{26n, 1n, 1n} : D.Date}

# Business days
# -------------

# A weekday, Monday to Friday, is not on the weekend: Saturday and Sunday are.
law a_day_from_monday_to_friday_is_not_a_weekend_day:
  for +weekday: Nat
  for h: {Nat.is_le(weekday, 4n) == True{} : Bool}
  {D.weekend(weekday) == False{} : Bool}

law saturday_is_a_weekend_day:
  {D.weekend(5n) == True{} : Bool}

law sunday_is_a_weekend_day:
  {D.weekend(6n) == True{} : Bool}

# A date is the same as itself, and as no date that differs from it in the year, the month or
# the day.
law a_date_is_the_same_as_itself:
  for +date: D.Date
  {D.same(date, date) == True{} : Bool}

law a_date_of_another_year_is_not_the_same:
  {D.same(D.Date{25n, 4n, 3n}, D.Date{26n, 4n, 3n}) == False{} : Bool}

law a_date_of_another_month_is_not_the_same:
  {D.same(D.Date{25n, 4n, 3n}, D.Date{25n, 5n, 3n}) == False{} : Bool}

law a_date_of_another_day_is_not_the_same:
  {D.same(D.Date{25n, 4n, 3n}, D.Date{25n, 4n, 4n}) == False{} : Bool}

# Nothing is in an empty list; a date in a list, wherever in it, is listed; a date that is
# not in it is not.
law nothing_is_listed_in_an_empty_list:
  for +date: D.Date
  {D.listed(date, []) == False{} : Bool}

def joined(before: +List<D.Date>, after: +List<D.Date>) -> +List<D.Date>:
  match before:
    case Nil{}:
      after
    case d <> rest:
      d <> joined(rest, after)

law a_date_in_the_list_is_listed:
  for +date: D.Date
  for +before: +List<D.Date>
  for +after: +List<D.Date>
  {D.listed(date, joined(before, date <> after)) == True{} : Bool}

law a_date_not_in_the_list_is_not_listed:
  {D.listed(D.Date{25n, 4n, 3n}, [D.Date{25n, 4n, 4n}, D.Date{26n, 4n, 3n}, D.Date{25n, 5n, 3n}]) == False{} : Bool}

# "that is not a Saturday or Sunday": neither is ever a business day, whatever is listed.
law a_saturday_is_never_a_business_day:
  for +date: D.Date
  for +holidays: +List<D.Date>
  {D.business(5n, date, holidays) == False{} : Bool}

law a_sunday_is_never_a_business_day:
  for +date: D.Date
  for +holidays: +List<D.Date>
  {D.business(6n, date, holidays) == False{} : Bool}

# "or a bank holiday in any part of the United Kingdom": a date in the list given, wherever
# in the list it is, is never a business day.
law a_listed_bank_holiday_is_never_a_business_day:
  for +weekday: Nat
  for +date: D.Date
  for +before: +List<D.Date>
  for +after: +List<D.Date>
  {D.business(weekday, date, joined(before, date <> after)) == False{} : Bool}

# Every other day is a business day.
law a_day_that_is_neither_is_a_business_day:
  for +weekday: Nat
  for +date: D.Date
  for +holidays: +List<D.Date>
  for h1: {D.weekend(weekday) == False{} : Bool}
  for h2: {D.listed(date, holidays) == False{} : Bool}
  {D.business(weekday, date, holidays) == True{} : Bool}

# Finding a day
# -------------

# One more day, when a day has been found; nothing found stays nothing.
law nothing_found_stays_nothing:
  {D.after(0n) == 0n : Nat}

law a_day_found_is_one_more_day_on:
  for +found: Nat
  {D.after(1n+found) == 2n+found : Nat}

# The day that counts for the wanted time, in a list of days that do and do not count: none
# in an empty list, a day that does not count only moves the place on, and the first day of
# the list is the first one that counts if it counts.
law no_day_is_found_in_an_empty_list:
  for +wanted: Nat
  {D.nth([], wanted) == 0n : Nat}

law a_day_that_does_not_count_moves_the_place_on:
  for +rest: +List<Bool>
  for +wanted: Nat
  {D.nth(False{} <> rest, wanted) == D.after(D.nth(rest, wanted)) : Nat}

law the_first_day_counting_is_the_first_day_found:
  for +rest: +List<Bool>
  {D.nth(True{} <> rest, 1n) == 1n : Nat}

law the_second_counting_day_of_the_four_is_the_fourth:
  {D.nth([False{}, True{}, False{}, True{}], 2n) == 4n : Nat}

law no_day_is_found_when_too_few_count:
  {D.nth([False{}, True{}, False{}], 2n) == 0n : Nat}

# The calendar, case by case
# --------------------------

# The days in each month, January to December, and in February in a leap year. Months are
# counted here from January, 0n.
law january_has_31_days:
  {D.month_length(0n, False{}) == 31n : Nat}

law february_has_28_days:
  {D.month_length(1n, False{}) == 28n : Nat}

law march_has_31_days:
  {D.month_length(2n, False{}) == 31n : Nat}

law april_has_30_days:
  {D.month_length(3n, False{}) == 30n : Nat}

law may_has_31_days:
  {D.month_length(4n, False{}) == 31n : Nat}

law june_has_30_days:
  {D.month_length(5n, False{}) == 30n : Nat}

law july_has_31_days:
  {D.month_length(6n, False{}) == 31n : Nat}

law august_has_31_days:
  {D.month_length(7n, False{}) == 31n : Nat}

law september_has_30_days:
  {D.month_length(8n, False{}) == 30n : Nat}

law october_has_31_days:
  {D.month_length(9n, False{}) == 31n : Nat}

law november_has_30_days:
  {D.month_length(10n, False{}) == 30n : Nat}

law december_has_31_days:
  {D.month_length(11n, False{}) == 31n : Nat}

law february_has_29_days_in_a_leap_year:
  {D.month_length(1n, True{}) == 29n : Nat}

# A year is a leap year when four divides it, but not a hundred, except when four hundred does. Years are
# counted from 2000 here, so the year 2024 is 24n.
law the_year_2000_is_a_leap_year:
  {D.leap(0n) == True{} : Bool}

law the_year_2024_is_a_leap_year:
  {D.leap(24n) == True{} : Bool}

law the_year_2025_is_not_a_leap_year:
  {D.leap(25n) == False{} : Bool}

law the_year_2028_is_a_leap_year:
  {D.leap(28n) == True{} : Bool}

law the_year_2100_is_not_a_leap_year:
  {D.leap(100n) == False{} : Bool}

law the_year_2400_is_a_leap_year:
  {D.leap(400n) == True{} : Bool}

# A year counted in full gives the same answer, which is why the rules that write 2025n and the ones that
# write 25n can share the calendar.
law the_year_2024_written_in_full_is_a_leap_year:
  {D.leap(2024n) == True{} : Bool}

law the_year_2100_written_in_full_is_not_a_leap_year:
  {D.leap(2100n) == False{} : Bool}

law the_year_2400_written_in_full_is_a_leap_year:
  {D.leap(2400n) == True{} : Bool}

# Which days are days of the calendar. A date counted from 2000: D.Date{25n, 2n, 28n} is 28 February 2025.
law the_31st_of_january_is_a_day:
  {D.real(D.Date{25n, 1n, 31n}) == True{} : Bool}

law the_31st_of_april_is_not_a_day:
  {D.real(D.Date{25n, 4n, 31n}) == False{} : Bool}

law the_29th_of_february_2024_is_a_day:
  {D.real(D.Date{24n, 2n, 29n}) == True{} : Bool}

law the_29th_of_february_2025_is_not_a_day:
  {D.real(D.Date{25n, 2n, 29n}) == False{} : Bool}

law the_29th_of_february_2000_is_a_day:
  {D.real(D.Date{0n, 2n, 29n}) == True{} : Bool}

law the_29th_of_february_2100_is_not_a_day:
  {D.real(D.Date{100n, 2n, 29n}) == False{} : Bool}

law the_31st_of_december_is_a_day:
  {D.real(D.Date{25n, 12n, 31n}) == True{} : Bool}

law month_0_is_not_a_month:
  {D.real(D.Date{25n, 0n, 1n}) == False{} : Bool}

law month_13_is_not_a_month:
  {D.real(D.Date{25n, 13n, 1n}) == False{} : Bool}

law day_0_is_not_a_day:
  {D.real(D.Date{25n, 6n, 0n}) == False{} : Bool}

# The day of the week of dates written out: Monday is 0n and Sunday is 6n.
law the_first_day_of_2000_was_a_saturday:
  {D.weekday(D.Date{0n, 1n, 1n}) == 5n : Nat}

law the_rules_for_reimbursing_scam_victims_began_on_a_monday:
  {D.weekday(D.Date{24n, 10n, 7n}) == 0n : Nat}

law the_31st_of_december_2025_is_a_wednesday:
  {D.weekday(D.Date{25n, 12n, 31n}) == 2n : Nat}

law the_29th_of_february_2028_is_a_tuesday:
  {D.weekday(D.Date{28n, 2n, 29n}) == 1n : Nat}

# The order, case by case.
law the_12th_of_march_is_before_the_13th:
  {D.earlier(D.Date{25n, 3n, 12n}, D.Date{25n, 3n, 13n}) == True{} : Bool}

law the_31st_of_december_is_before_the_1st_of_january:
  {D.earlier(D.Date{25n, 12n, 31n}, D.Date{26n, 1n, 1n}) == True{} : Bool}

law the_1st_of_january_is_not_before_the_31st_of_december_before:
  {D.earlier(D.Date{26n, 1n, 1n}, D.Date{25n, 12n, 31n}) == False{} : Bool}

law a_later_day_of_an_earlier_month_is_before_an_earlier_day_of_a_later_month:
  {D.earlier(D.Date{25n, 3n, 31n}, D.Date{25n, 4n, 1n}) == True{} : Bool}

law the_same_day_is_no_later_than_itself:
  {D.no_later(D.Date{25n, 3n, 12n}, D.Date{25n, 3n, 12n}) == True{} : Bool}

law the_13th_is_not_no_later_than_the_12th:
  {D.no_later(D.Date{25n, 3n, 13n}, D.Date{25n, 3n, 12n}) == False{} : Bool}

# The next day, case by case.
law the_day_after_28_february_2024:
  {D.tomorrow(D.Date{24n, 2n, 28n}) == D.Date{24n, 2n, 29n} : D.Date}

law the_day_after_28_february_2025:
  {D.tomorrow(D.Date{25n, 2n, 28n}) == D.Date{25n, 3n, 1n} : D.Date}

law the_day_after_28_february_2100:
  {D.tomorrow(D.Date{100n, 2n, 28n}) == D.Date{100n, 3n, 1n} : D.Date}

law the_day_after_30_april:
  {D.tomorrow(D.Date{25n, 4n, 30n}) == D.Date{25n, 5n, 1n} : D.Date}

law the_day_after_31_december_2025:
  {D.tomorrow(D.Date{25n, 12n, 31n}) == D.Date{26n, 1n, 1n} : D.Date}

law the_day_after_31_december_2099:
  {D.tomorrow(D.Date{99n, 12n, 31n}) == D.Date{100n, 1n, 1n} : D.Date}

law thirty_days_after_the_1st_of_april_is_the_1st_of_may:
  {D.ahead(30n, D.Date{25n, 4n, 1n}) == D.Date{25n, 5n, 1n} : D.Date}

law three_hundred_and_sixty_five_days_after_the_1st_of_march_2024_is_the_1st_of_march_2025:
  {D.ahead(365n, D.Date{24n, 3n, 1n}) == D.Date{25n, 3n, 1n} : D.Date}
