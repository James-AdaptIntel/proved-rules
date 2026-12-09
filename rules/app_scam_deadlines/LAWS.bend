# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# rules, is in README.md.
#
# The rules' fixed numbers are written out here, not borrowed from the model. Years are
# counted from 2000, as in the model: M.Date{25n, 4n, 3n} is 3 April 2025. Days of the
# week are numbered from Monday, 0n, to Sunday, 6n.

import Base
import ./MODEL.bend as M

# The calendar
# ------------

# A day of the calendar: a month from 1 to 12 and a day from 1 to the length of that month.
def valid(date: M.Date) -> Bool:
  match date:
    case M.Date{+year, +month, +day}:
      Bool.and(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, M.month_length(M.from_zero(month), M.leap(year))))))

# The day of the week a number of days on, a day at a time.
def on(days: Nat, weekday: Nat) -> Nat:
  match days:
    case 0n:
      weekday
    case 1n+fewer:
      on(fewer, M.next(weekday))

# The day after any day of the calendar falls on the next day of the week. This holds at
# the end of a month, at the end of February in a leap year or not, and at the end of a
# year, for every year from 2000 on.
law the_day_after_is_the_next_day_of_the_week:
  for +date: M.Date
  for +h: {valid(date) == True{} : Bool}
  {M.weekday(M.tomorrow(date)) == M.next(M.weekday(date)) : Nat}

# ... the day after a day of the calendar is a day of the calendar ...
law the_day_after_is_a_day_of_the_calendar:
  for +date: M.Date
  for +h: {valid(date) == True{} : Bool}
  {valid(M.tomorrow(date)) == True{} : Bool}

# ... so any number of days on, the day of the week worked out from the calendar is the
# one reached by counting on a day at a time. The count of business days below moves a
# day at a time, and this is why its Saturdays and Sundays are the calendar's.
law any_number_of_days_on_the_day_of_the_week_is_the_calendars:
  for +days: Nat
  for +date: M.Date
  for +h: {valid(date) == True{} : Bool}
  {M.weekday(M.ahead(days, date)) == on(days, M.weekday(date)) : Nat}

# After Sunday comes Monday.
law after_sunday_comes_monday:
  {M.next(6n) == 0n : Nat}

# The model does not count through a whole year a day at a time. It moves the day of the
# week on by one for a year of 365 days and by two for a leap year. That is the same
# thing: counting on from one 31 December, a day at a time through every day of the year
# that follows, reaches the day of the week the model gives for the next 31 December ...
law a_year_on_is_every_day_of_it_counted:
  for +year: Nat
  {M.eve(1n+year) == on(M.before(12n, M.leap(year)), M.eve(year)) : Nat}

# ... and the days of a year are 365, or 366 in a leap year.
law a_year_has_365_days:
  {M.before(12n, False{}) == 365n : Nat}

law a_leap_year_has_366_days:
  {M.before(12n, True{}) == 366n : Nat}

# Business days
# -------------

def joined(before: +List<M.Date>, after: +List<M.Date>) -> +List<M.Date>:
  match before:
    case Nil{}:
      after
    case d <> rest:
      d <> joined(rest, after)

# "that is not a Saturday or Sunday": neither is ever a business day, whatever is listed.
law a_saturday_is_never_a_business_day:
  for +date: M.Date
  for +holidays: +List<M.Date>
  {M.business(5n, date, holidays) == False{} : Bool}

law a_sunday_is_never_a_business_day:
  for +date: M.Date
  for +holidays: +List<M.Date>
  {M.business(6n, date, holidays) == False{} : Bool}

# "or a bank holiday in any part of the United Kingdom": a date in the list given, wherever
# in the list it is, is never a business day.
law a_listed_bank_holiday_is_never_a_business_day:
  for +weekday: Nat
  for +date: M.Date
  for +before: +List<M.Date>
  for +after: +List<M.Date>
  {M.business(weekday, date, joined(before, date <> after)) == False{} : Bool}

# Every other day is a business day.
law a_day_that_is_neither_is_a_business_day:
  for +weekday: Nat
  for +date: M.Date
  for +holidays: +List<M.Date>
  for h1: {M.weekend(weekday) == False{} : Bool}
  for h2: {M.listed(date, holidays) == False{} : Bool}
  {M.business(weekday, date, holidays) == True{} : Bool}

# Stopping the clock
# ------------------

def together(before: +List<M.Pause>, after: +List<M.Pause>) -> +List<M.Pause>:
  match before:
    case Nil{}:
      after
    case p <> rest:
      p <> together(rest, after)

# A day on which the clock is stopped does not count towards the five business days.
law a_day_on_which_the_clock_is_stopped_does_not_count:
  for +weekday: Nat
  for +date: M.Date
  for +holidays: +List<M.Date>
  for +pauses: +List<M.Pause>
  for h: {M.stopped(date, pauses) == True{} : Bool}
  {M.counts(weekday, date, holidays, pauses) == False{} : Bool}

# With no request for information, the days that count are the business days.
law with_no_request_every_business_day_counts:
  for +weekday: Nat
  for +date: M.Date
  for +holidays: +List<M.Date>
  {M.counts(weekday, date, holidays, []) == M.business(weekday, date, holidays) : Bool}

# The reading of which days a request stops. The day the request is made is not counted,
# while the firm is still waiting ...
law the_day_of_a_request_still_waiting_is_stopped:
  for +day: M.Date
  for +answered: M.Date
  {M.stopped_by(day, M.Pause{day, True{}, answered}) == True{} : Bool}

# ... or when the answer came on a later day.
law the_day_of_a_request_answered_later_is_stopped:
  for +day: M.Date
  for +answered: M.Date
  for h: {M.earlier(day, answered) == True{} : Bool}
  {M.stopped_by(day, M.Pause{day, False{}, answered}) == True{} : Bool}

# The day the answer comes is not stopped by that request.
law the_day_of_the_answer_is_not_stopped:
  for +requested: M.Date
  for +answered: M.Date
  {M.stopped_by(answered, M.Pause{requested, False{}, answered}) == False{} : Bool}

# No day from the day of the answer on is stopped by that request. So a request made on
# the day of the report and answered the next day stops no day of the count, which begins
# the day after the report: see reading 3 in README.md.
law no_day_from_the_answer_on_is_stopped:
  for +date: M.Date
  for +requested: M.Date
  for +answered: M.Date
  for h: {M.no_later(answered, date) == True{} : Bool}
  {M.stopped_by(date, M.Pause{requested, False{}, answered}) == False{} : Bool}

# A request answered the day it was made stops no day.
law a_request_answered_the_same_day_stops_nothing:
  for +date: M.Date
  for +day: M.Date
  {M.stopped_by(date, M.Pause{day, False{}, day}) == False{} : Bool}

# Rule 4.9(i): with several requests the clock is stopped while any one of them stops it,
# wherever that one is in the list.
law the_clock_is_stopped_while_any_request_stops_it:
  for +date: M.Date
  for +before: +List<M.Pause>
  for +pause: M.Pause
  for +after: +List<M.Pause>
  for h: {M.stopped_by(date, pause) == True{} : Bool}
  {M.stopped(date, together(before, pause <> after)) == True{} : Bool}

# ... and only while one does. A request that does not stop a day makes no difference to
# whether the clock is stopped on it, wherever it is in the list ...
law a_request_that_does_not_stop_a_day_changes_nothing:
  for +date: M.Date
  for +before: +List<M.Pause>
  for +pause: M.Pause
  for +after: +List<M.Pause>
  for h: {M.stopped_by(date, pause) == False{} : Bool}
  {M.stopped(date, together(before, pause <> after)) == M.stopped(date, together(before, after)) : Bool}

# ... and with no request at all the clock is not stopped. Together: the clock is stopped
# on a day exactly when one of the requests stops it.
law with_no_request_the_clock_is_not_stopped:
  for +date: M.Date
  {M.stopped(date, []) == False{} : Bool}

# Counting the days
# -----------------

def at(flags: +List<Bool>, place: Nat) -> Bool:
  match flags:
    case Nil{}:
      False{}
    case flag <> rest:
      match place:
        case 0n:
          flag
        case 1n+earlier:
          at(rest, earlier)

def one_if(flag: Bool) -> Nat:
  match flag:
    case True{}:
      1n
    case False{}:
      0n

# How many of the first so many days count.
def counted(days: Nat, flags: +List<Bool>) -> Nat:
  match days:
    case 0n:
      0n
    case 1n+fewer:
      match flags:
        case Nil{}:
          0n
        case flag <> rest:
          Nat.add(one_if(flag), counted(fewer, rest))

def length(flags: +List<Bool>) -> Nat:
  match flags:
    case Nil{}:
      0n
    case flag <> rest:
      1n+length(rest)

# The list of days the count runs over is the calendar's: the entry for each day says
# whether that day counts, with its own date and its own day of the week.
law each_day_of_the_count_is_its_own_day:
  for +days: Nat
  for +date: M.Date
  for +weekday: Nat
  for +holidays: +List<M.Date>
  for +pauses: +List<M.Pause>
  for +place: Nat
  for h: {Nat.is_lt(place, days) == True{} : Bool}
  {at(M.flags(days, date, weekday, holidays, pauses), place)
    == M.counts(on(1n+place, weekday), M.ahead(1n+place, date), holidays, pauses) : Bool}

law the_count_runs_over_as_many_days_as_asked:
  for +days: Nat
  for +date: M.Date
  for +weekday: Nat
  for +holidays: +List<M.Date>
  for +pauses: +List<M.Pause>
  {length(M.flags(days, date, weekday, holidays, pauses)) == days : Nat}

# When a day is found for the fifth time, or the 35th, or any number: that day counts ...
law the_day_found_counts:
  for +flags: +List<Bool>
  for +wanted: Nat
  for +place: Nat
  for h: {M.nth(flags, wanted) == 1n+place : Nat}
  {at(flags, place) == True{} : Bool}

# ... and of the days up to and including it, exactly the number wanted count. So it is
# the fifth day that counts, or the 35th, and not a day before or after.
law the_day_found_is_the_one_wanted:
  for +flags: +List<Bool>
  for +wanted: Nat
  for +place: Nat
  for h: {M.nth(flags, wanted) == 1n+place : Nat}
  {counted(1n+place, flags) == wanted : Nat}

# A day is found whenever enough days count: if at least as many of the days looked at
# count as are wanted, the count does not come back with no day.
law a_day_is_found_when_enough_days_count:
  for +flags: +List<Bool>
  for +wanted: Nat
  for h: {Nat.is_le(1n+wanted, counted(length(flags), flags)) == True{} : Bool}
  {M.found(M.nth(flags, 1n+wanted)) == True{} : Bool}

# No day is found past the days looked at.
law no_day_is_found_past_the_days_looked_at:
  for +flags: +List<Bool>
  for +wanted: Nat
  {Nat.is_le(M.nth(flags, wanted), length(flags)) == True{} : Bool}

# The time limits
# ---------------

# The fifth counted day is looked for no further than the 35th business day ...
law the_fifth_counted_day_is_not_looked_for_past_the_35th_business_day:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +pauses: +List<M.Pause>
  {Nat.is_le(M.pay_days(reported, holidays, pauses), M.close_days(reported, holidays)) == True{} : Bool}

# ... and the time limit is never after the 35th business day, however often and for
# however long the clock is stopped (rule 4.9).
law the_time_limit_is_never_after_the_35th_business_day:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +pauses: +List<M.Pause>
  {Nat.is_le(M.limit_days(reported, holidays, pauses), M.close_days(reported, holidays)) == True{} : Bool}

# Where the fifth counted day comes by then, it is the time limit ...
law a_fifth_counted_day_by_then_is_the_time_limit:
  for +pay: Nat
  for +close: Nat
  for h: {Nat.is_le(1n+pay, close) == True{} : Bool}
  {M.either(1n+pay, close) == 1n+pay : Nat}

# ... and where it does not, the 35th business day is.
law with_no_fifth_counted_day_by_then_the_35th_business_day_is_the_time_limit:
  for +close: Nat
  {M.either(0n, close) == close : Nat}

# Something done on the last day of a time limit is done in time, whatever the limit.
law done_on_the_last_day_is_in_time:
  for +days: Nat
  for +start: M.Date
  {M.in_time(M.ahead(days, start), days, start) == True{} : Bool}

# No day found is written as nought, and nought is not a day found.
law nought_is_no_day_found:
  {M.found(0n) == False{} : Bool}

# Stopping the clock and bank holidays never bring a day forward
# ---------------------------------------------------------------

# Asking for more information never brings the time limit forward. Another request, added
# to any others, leaves the time limit where it was or puts it later.
law another_request_never_brings_the_time_limit_forward:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +pause: M.Pause
  for +pauses: +List<M.Pause>
  {Nat.is_le(M.limit_days(reported, holidays, pauses), M.limit_days(reported, holidays, pause <> pauses)) == True{} : Bool}

# Nor does another bank holiday. Say the 35th business day is found with one more bank
# holiday listed. Without that holiday it is no later ...
law another_bank_holiday_never_brings_the_35th_business_day_forward:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +holiday: M.Date
  for h: {M.found(M.close_days(reported, holiday <> holidays)) == True{} : Bool}
  {Nat.is_le(M.close_days(reported, holidays), M.close_days(reported, holiday <> holidays)) == True{} : Bool}

# ... and it is found without it too.
law another_bank_holiday_never_brings_the_35th_business_day_forward_is_found_without_it:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +holiday: M.Date
  for h: {M.found(M.close_days(reported, holiday <> holidays)) == True{} : Bool}
  {M.found(M.close_days(reported, holidays)) == True{} : Bool}

# ... and the time limit is no later without it, whatever requests were made. The 35th
# business day has to be found, as the claim is refused without it.
law another_bank_holiday_never_brings_the_time_limit_forward:
  for +reported: M.Date
  for +holidays: +List<M.Date>
  for +holiday: M.Date
  for +pauses: +List<M.Pause>
  for +h: {M.found(M.close_days(reported, holiday <> holidays)) == True{} : Bool}
  {Nat.is_le(M.limit_days(reported, holidays, pauses), M.limit_days(reported, holiday <> holidays, pauses)) == True{} : Bool}

# The same for the receiving firm's five business days: no later without the holiday ...
law another_bank_holiday_never_brings_the_contributions_day_forward:
  for +notified: M.Date
  for +holidays: +List<M.Date>
  for +holiday: M.Date
  for h: {M.found(M.contribution_days(notified, holiday <> holidays)) == True{} : Bool}
  {Nat.is_le(M.contribution_days(notified, holidays), M.contribution_days(notified, holiday <> holidays)) == True{} : Bool}

# ... and found without it.
law another_bank_holiday_never_brings_the_contributions_day_forward_is_found_without_it:
  for +notified: M.Date
  for +holidays: +List<M.Date>
  for +holiday: M.Date
  for h: {M.found(M.contribution_days(notified, holiday <> holidays)) == True{} : Bool}
  {M.found(M.contribution_days(notified, holidays)) == True{} : Bool}

# Worked cases
# ------------

# 7 October 2024, the day the rules began, was a Monday. 1 January 2000 was a Saturday.
# 29 February 2028 will be a Tuesday. 1 March 2100, after a February of 28 days, will be a
# Monday.
law the_rules_began_on_a_monday:
  {M.weekday(M.Date{24n, 10n, 7n}) == 0n : Nat}

law the_first_day_of_2000_was_a_saturday:
  {M.weekday(M.Date{0n, 1n, 1n}) == 5n : Nat}

law leap_day_2028_is_a_tuesday:
  {M.weekday(M.Date{28n, 2n, 29n}) == 1n : Nat}

law the_first_of_march_2100_is_a_monday:
  {M.weekday(M.Date{100n, 3n, 1n}) == 0n : Nat}

# The day after 28 February is the 29th in 2024 and 1 March in 2025 and in 2100. The day
# after 31 December 2025 is 1 January 2026.
law the_day_after_28_february_2024:
  {M.tomorrow(M.Date{24n, 2n, 28n}) == M.Date{24n, 2n, 29n} : M.Date}

law the_day_after_28_february_2025:
  {M.tomorrow(M.Date{25n, 2n, 28n}) == M.Date{25n, 3n, 1n} : M.Date}

law the_day_after_28_february_2100:
  {M.tomorrow(M.Date{100n, 2n, 28n}) == M.Date{100n, 3n, 1n} : M.Date}

law the_day_after_31_december_2025:
  {M.tomorrow(M.Date{25n, 12n, 31n}) == M.Date{26n, 1n, 1n} : M.Date}

# The bank holidays of spring 2025 in England and Wales: 18 and 21 April, 5 and 26 May.
def spring_2025() -> +List<M.Date>:
  [M.Date{25n, 4n, 18n}, M.Date{25n, 4n, 21n}, M.Date{25n, 5n, 5n}, M.Date{25n, 5n, 26n}]

# A claim reported on Thursday 3 April 2025, the clock never stopped: the fifth business
# day is 7 days on, Thursday 10 April ...
law five_business_days_from_a_thursday:
  {M.pay_days(M.Date{25n, 4n, 3n}, spring_2025(), []) == 7n : Nat}

# ... and the 35th business day is 55 days on, Wednesday 28 May 2025.
law thirty_five_business_days_across_easter_and_two_may_holidays:
  {M.close_days(M.Date{25n, 4n, 3n}, spring_2025()) == 55n : Nat}

law fifty_five_days_after_3_april_2025:
  {M.ahead(55n, M.Date{25n, 4n, 3n}) == M.Date{25n, 5n, 28n} : M.Date}

# The same claim with information asked for on Monday 7 April and received on Tuesday 15
# April. The days from the 7th to the 14th are not counted, the 15th is, and the fifth
# counted day is 19 days on, Tuesday 22 April, after the Easter holidays.
law a_request_moves_the_fifth_counted_day:
  {M.limit_days(M.Date{25n, 4n, 3n}, spring_2025(), [M.Pause{M.Date{25n, 4n, 7n}, False{}, M.Date{25n, 4n, 15n}}]) == 19n : Nat}

# The same claim with information asked for on the day of the report, Thursday 3 April,
# and received the next day, Friday 4 April. No day is stopped: the fifth counted day is 7
# days on, as it is with no request at all.
law a_request_on_the_day_of_the_report_answered_the_next_day_moves_nothing:
  {M.limit_days(M.Date{25n, 4n, 3n}, spring_2025(), [M.Pause{M.Date{25n, 4n, 3n}, False{}, M.Date{25n, 4n, 4n}}]) == 7n : Nat}

# With that request never answered, no fifth counted day comes, and the time limit is the
# 35th business day.
law a_request_never_answered_leaves_the_35th_business_day:
  {M.limit_days(M.Date{25n, 4n, 3n}, spring_2025(), [M.Pause{M.Date{25n, 4n, 7n}, True{}, M.Date{25n, 4n, 7n}}]) == 55n : Nat}

# "in any part of the United Kingdom": a claim reported on Thursday 27 November 2025.
# Monday 1 December 2025 is a bank holiday in Scotland only. With it listed the fifth
# business day is 8 days on, Friday 5 December; without it, 7 days on.
law a_bank_holiday_in_one_part_of_the_united_kingdom_is_not_a_business_day:
  {M.pay_days(M.Date{25n, 11n, 27n}, [M.Date{25n, 12n, 1n}], []) == 8n : Nat}

law and_without_it_the_day_is_one_sooner:
  {M.pay_days(M.Date{25n, 11n, 27n}, [], []) == 7n : Nat}

# Rule 5.7: a receiving firm notified on Monday 22 December 2025, with 25 and 26 December
# and 1 and 2 January listed: the fifth business day is 9 days on, Wednesday 31 December.
law a_contribution_notified_before_christmas:
  {M.contribution_days(M.Date{25n, 12n, 22n}, [M.Date{25n, 12n, 25n}, M.Date{25n, 12n, 26n}, M.Date{26n, 1n, 1n}, M.Date{26n, 1n, 2n}]) == 9n : Nat}

# Rule 3.3: a claim reported on 3 April 2025 with a time limit 7 days on. Paid on 10 April
# is in time; paid on 11 April is not.
law paid_on_the_fifth_business_day:
  {M.in_time(M.Date{25n, 4n, 10n}, 7n, M.Date{25n, 4n, 3n}) == True{} : Bool}

law paid_the_day_after:
  {M.in_time(M.Date{25n, 4n, 11n}, 7n, M.Date{25n, 4n, 3n}) == False{} : Bool}

# The bank holidays on file
# -------------------------

# The model holds one list for each part of the United Kingdom. Here the same dates are
# written in four groups, by who has them: every part, Scotland only, England and Wales and
# Northern Ireland but not Scotland, and Northern Ireland only. Both are generated from the
# GOV.UK file the model names (https://www.gov.uk/bank-holidays.json, read on 9 December
# 2026), for 7 October 2024 to 31 December 2029. England and Wales have the first and third
# groups, Scotland the first and second, and Northern Ireland the first, third and fourth.

def every_part() -> +List<M.Date>:
  [
   M.Date{24n, 12n, 25n}, M.Date{24n, 12n, 26n},
   M.Date{25n, 1n, 1n}, M.Date{25n, 4n, 18n}, M.Date{25n, 5n, 5n}, M.Date{25n, 5n, 26n}, M.Date{25n, 12n, 25n}, M.Date{25n, 12n, 26n},
   M.Date{26n, 1n, 1n}, M.Date{26n, 4n, 3n}, M.Date{26n, 5n, 4n}, M.Date{26n, 5n, 25n}, M.Date{26n, 12n, 25n}, M.Date{26n, 12n, 28n},
   M.Date{27n, 1n, 1n}, M.Date{27n, 3n, 26n}, M.Date{27n, 5n, 3n}, M.Date{27n, 5n, 31n}, M.Date{27n, 12n, 27n}, M.Date{27n, 12n, 28n},
   M.Date{28n, 1n, 3n}, M.Date{28n, 4n, 14n}, M.Date{28n, 5n, 1n}, M.Date{28n, 5n, 29n}, M.Date{28n, 12n, 25n}, M.Date{28n, 12n, 26n},
   M.Date{29n, 1n, 1n}, M.Date{29n, 3n, 30n}, M.Date{29n, 5n, 7n}, M.Date{29n, 5n, 28n}, M.Date{29n, 12n, 25n}, M.Date{29n, 12n, 26n}
  ]

def scotland_only() -> +List<M.Date>:
  [
   M.Date{24n, 12n, 2n},
   M.Date{25n, 1n, 2n}, M.Date{25n, 8n, 4n}, M.Date{25n, 12n, 1n},
   M.Date{26n, 1n, 2n}, M.Date{26n, 6n, 15n}, M.Date{26n, 8n, 3n}, M.Date{26n, 11n, 30n},
   M.Date{27n, 1n, 4n}, M.Date{27n, 8n, 2n}, M.Date{27n, 11n, 30n},
   M.Date{28n, 1n, 4n}, M.Date{28n, 8n, 7n}, M.Date{28n, 11n, 30n},
   M.Date{29n, 1n, 2n}, M.Date{29n, 8n, 6n}, M.Date{29n, 11n, 30n}
  ]

def england_wales_and_northern_ireland() -> +List<M.Date>:
  [
   M.Date{25n, 4n, 21n}, M.Date{25n, 8n, 25n},
   M.Date{26n, 4n, 6n}, M.Date{26n, 8n, 31n},
   M.Date{27n, 3n, 29n}, M.Date{27n, 8n, 30n},
   M.Date{28n, 4n, 17n}, M.Date{28n, 8n, 28n},
   M.Date{29n, 4n, 2n}, M.Date{29n, 8n, 27n}
  ]

def northern_ireland_only() -> +List<M.Date>:
  [
   M.Date{25n, 3n, 17n}, M.Date{25n, 7n, 14n},
   M.Date{26n, 3n, 17n}, M.Date{26n, 7n, 13n},
   M.Date{27n, 3n, 17n}, M.Date{27n, 7n, 12n},
   M.Date{28n, 3n, 17n}, M.Date{28n, 7n, 12n},
   M.Date{29n, 3n, 19n}, M.Date{29n, 7n, 12n}
  ]

# The membership test of this file, written here and not borrowed from the model.
def the_same_day(a: M.Date, b: M.Date) -> Bool:
  match a:
    case M.Date{year_a, month_a, day_a}:
      match b:
        case M.Date{year_b, month_b, day_b}:
          Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))

def among(+date: M.Date, group: +List<M.Date>) -> Bool:
  match group:
    case Nil{}:
      False{}
    case first <> rest:
      Bool.or(the_same_day(date, first), among(date, rest))

# Is every day of a group in a list?
def all_of(group: +List<M.Date>, +list: +List<M.Date>) -> Bool:
  match group:
    case Nil{}:
      True{}
    case first <> rest:
      Bool.and(among(first, list), all_of(rest, list))

# Is every day of a list in one of the four groups?
def each_in_a_group(list: +List<M.Date>) -> Bool:
  match list:
    case Nil{}:
      True{}
    case +first <> rest:
      Bool.and(Bool.or(among(first, every_part()), Bool.or(among(first, scotland_only()), Bool.or(among(first, england_wales_and_northern_ireland()), among(first, northern_ireland_only())))), each_in_a_group(rest))

# Every bank holiday of England and Wales is on the list the rule holds ...
law every_england_and_wales_bank_holiday_is_on_the_list_on_file:
  {Bool.and(all_of(every_part(), M.holidays_on_file()), all_of(england_wales_and_northern_ireland(), M.holidays_on_file())) == True{} : Bool}

# ... every one of Scotland ...
law every_scottish_bank_holiday_is_on_the_list_on_file:
  {Bool.and(all_of(every_part(), M.holidays_on_file()), all_of(scotland_only(), M.holidays_on_file())) == True{} : Bool}

# ... every one of Northern Ireland ...
law every_northern_ireland_bank_holiday_is_on_the_list_on_file:
  {Bool.and(all_of(every_part(), M.holidays_on_file()), Bool.and(all_of(england_wales_and_northern_ireland(), M.holidays_on_file()), all_of(northern_ireland_only(), M.holidays_on_file()))) == True{} : Bool}

# ... and no day is on the list that is a bank holiday in none of them.
law nothing_else_is_on_the_list_on_file:
  {each_in_a_group(M.holidays_on_file()) == True{} : Bool}

# The list covers every day of a year up to 2029, counted from 2000 as everywhere here: 29n.
law the_list_covers_every_day_of_a_year_up_to_2029:
  for +year: Nat
  for month: Nat
  for day: Nat
  for h: {Nat.is_le(year, 29n) == True{} : Bool}
  {M.covered_by_the_list(M.Date{year, month, day}) == True{} : Bool}

# ... and no day of a year after it.
law the_list_covers_no_day_of_a_year_after_2029:
  for +k: Nat
  for month: Nat
  for day: Nat
  {M.covered_by_the_list(M.Date{Nat.add(30n, k), month, day}) == False{} : Bool}

# The last day on file is 31 December 2029.
law the_last_day_on_file_is_31_december_2029:
  {M.last_day_on_file() == M.Date{29n, 12n, 31n} : M.Date}

# Counting to a day the list does not cover gives no answer ...
law past_the_end_of_the_list_there_is_no_answer:
  for +days: Nat
  for +start: M.Date
  for h: {M.covered_by_the_list(M.ahead(days, start)) == False{} : Bool}
  {M.within_the_list(days, start) == 0n : Nat}

# ... and counting to a day it does cover leaves the count as it was.
law within_the_list_the_count_is_unchanged:
  for +days: Nat
  for +start: M.Date
  for h: {M.covered_by_the_list(M.ahead(days, start)) == True{} : Bool}
  {M.within_the_list(days, start) == days : Nat}

# At the edge. A claim reported on Wednesday 7 November 2029: the 35th business day after
# it, leaving out the Saturdays and Sundays and the bank holidays of Friday 30 November (St
# Andrew's Day, Scotland) and of 25 and 26 December, is Monday 31 December 2029, 54 days
# on. That is the last day
# the list covers, and the count with the list on file is answered ...
law the_35th_business_day_after_7_november_2029_is_answered:
  {M.close_days_on_file(M.Date{29n, 11n, 7n}) == 54n : Nat}

law the_54th_day_after_7_november_2029_is_31_december_2029:
  {M.ahead(54n, M.Date{29n, 11n, 7n}) == M.Date{29n, 12n, 31n} : M.Date}

# ... and it is the count with the list on file, which has nothing to add.
law the_35th_business_day_after_7_november_2029_is_counted_with_the_list_on_file:
  {M.close_days(M.Date{29n, 11n, 7n}, M.holidays_on_file()) == 54n : Nat}

# Reported a day later, on Thursday 8 November 2029, the 35th business day would be
# Tuesday 1 January 2030, also 54 days on. That day is after the list, which holds no bank
# holiday for 2030, so there is no answer.
law the_35th_business_day_after_8_november_2029_is_refused:
  {M.close_days_on_file(M.Date{29n, 11n, 8n}) == 0n : Nat}

law the_35th_business_day_after_8_november_2029_is_found_without_the_check:
  {M.close_days(M.Date{29n, 11n, 8n}, M.holidays_on_file()) == 54n : Nat}

# The receiving firm: notified on Thursday 20 December 2029, its fifth business day is
# Monday 31 December 2029, 11 days on (21, 24, 27, 28 and 31 December, after 25 and 26
# December). Answered ...
law the_contributions_fifth_day_after_20_december_2029_is_answered:
  {M.contribution_days_on_file(M.Date{29n, 12n, 20n}) == 11n : Nat}

law the_contributions_fifth_day_after_20_december_2029_is_counted_with_the_list_on_file:
  {M.contribution_days(M.Date{29n, 12n, 20n}, M.holidays_on_file()) == 11n : Nat}

# ... and notified on Friday 21 December 2029, it would be Tuesday 1 January 2030, 11 days
# on again: no answer.
law the_contributions_fifth_day_after_21_december_2029_is_refused:
  {M.contribution_days_on_file(M.Date{29n, 12n, 21n}) == 0n : Nat}

law the_contributions_fifth_day_after_21_december_2029_is_found_without_the_check:
  {M.contribution_days(M.Date{29n, 12n, 21n}, M.holidays_on_file()) == 11n : Nat}

# Each part's own bank holidays are on the list. A claim reported on Thursday 27 November
# 2025: Monday 1 December is St Andrew's Day, a bank holiday in Scotland only, so the fifth
# business day is Friday 5 December, 8 days on, not Thursday 4 December ...
law the_list_on_file_counts_st_andrews_day:
  {M.pay_days(M.Date{25n, 11n, 27n}, M.holidays_on_file(), []) == 8n : Nat}

# ... one reported on Friday 14 March 2025: Monday 17 March is St Patrick's Day, a bank
# holiday in Northern Ireland only, so the fifth business day is Monday 24 March (18, 19,
# 20, 21 and 24 March), 10 days on, and not Friday 21 March, 7 days on ...
law the_list_on_file_counts_st_patricks_day:
  {M.pay_days(M.Date{25n, 3n, 14n}, M.holidays_on_file(), []) == 10n : Nat}

# ... and one reported on Friday 11 July 2025: Monday 14 July is the bank holiday for the
# Battle of the Boyne (the 12th falls on a Saturday), Northern Ireland only, so the fifth
# business day is Monday 21 July, 10 days on, and not Friday 18 July, 7 days on.
law the_list_on_file_counts_the_battle_of_the_boyne_holiday:
  {M.pay_days(M.Date{25n, 7n, 11n}, M.holidays_on_file(), []) == 10n : Nat}
