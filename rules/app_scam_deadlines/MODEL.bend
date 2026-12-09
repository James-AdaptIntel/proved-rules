# The time limits for reimbursing the victim of an authorised push payment (APP) scam: the
# day by which the sending firm must pay the victim, the day by which it must close the
# claim however often it has stopped the clock, and the day by which a receiving firm must
# pay its contribution.
#
# The Faster Payments reimbursement rules (Pay.UK, Schedule 4, version 4.0, 1 May 2026;
# `rule` below), made under the Payment Systems Regulator's Specific Requirement 1 (July
# 2024; `SR1`). README.md quotes the wording beside each part, says which reading is taken
# and lists what is left out. This is not advice about anyone's claim.
#
# The rules count in business days. Saturdays and Sundays are worked out here from the
# calendar. The bank holidays are a list of dates: the one the caller gives, or, where none
# is given, the one on file at the end of this file. The days on which the sending firm
# asked for information and the days on which it was answered are facts given to the rule.

import Base

# The calendar
# ------------

# A date. Years are counted from 2000, so that the numbers stay small: the year 2025 is
# 25n. The month is 1 to 12 and the day is the day of the month.
type Date is Data:
  Date{year: Nat, month: Nat, day: Nat}

# The days of the week are numbered from Monday, 0, to Sunday, 6. The day after.
def next(weekday: Nat) -> Nat:
  match weekday:
    case 0n:
      1n
    case 1n+a:
      match a:
        case 0n:
          2n
        case 1n+b:
          match b:
            case 0n:
              3n
            case 1n+c:
              match c:
                case 0n:
                  4n
                case 1n+d:
                  match d:
                    case 0n:
                      5n
                    case 1n+e:
                      match e:
                        case 0n:
                          6n
                        case 1n+f:
                          0n

# The day of the week a number of days after one.
def shift(days: Nat, weekday: Nat) -> Nat:
  match days:
    case 0n:
      weekday
    case 1n+fewer:
      next(shift(fewer, weekday))

# A leap year: every fourth year, but not the hundredth, except the four hundredth. The
# year 2000 was a four hundredth year, so the same test works on years counted from it.
def leap(+year: Nat) -> Bool:
  Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))))

def february(leap: Bool) -> Nat:
  match leap:
    case True{}:
      29n
    case False{}:
      28n

# A month of the calendar, 1 to 12, counted from January as 0.
def from_zero(month: Nat) -> Nat:
  match month:
    case 0n:
      0n
    case 1n+earlier:
      earlier

# The days in a month. Months are counted here from January, 0, to December, 11.
def month_length(month: Nat, leap: Bool) -> Nat:
  match month:
    case 0n:
      31n
    case 1n+a:
      match a:
        case 0n:
          february(leap)
        case 1n+b:
          match b:
            case 0n:
              31n
            case 1n+c:
              match c:
                case 0n:
                  30n
                case 1n+d:
                  match d:
                    case 0n:
                      31n
                    case 1n+e:
                      match e:
                        case 0n:
                          30n
                        case 1n+f:
                          match f:
                            case 0n:
                              31n
                            case 1n+g:
                              match g:
                                case 0n:
                                  31n
                                case 1n+h:
                                  match h:
                                    case 0n:
                                      30n
                                    case 1n+i:
                                      match i:
                                        case 0n:
                                          31n
                                        case 1n+j:
                                          match j:
                                            case 0n:
                                              30n
                                            case 1n+k:
                                              31n

# The days of a year that come before a month: before(1n, leap) is January's 31.
def before(+month: Nat, +leap: Bool) -> Nat:
  match month:
    case 0n:
      0n
    case 1n+earlier:
      Nat.add(month_length(earlier, leap), before(earlier, leap))

# How far a year moves the day of the week on. The days of the week come round every seven
# days, and 365 is one more than 52 sevens: a year of 365 days moves it on by one day, and
# a leap year by two.
def year_shift(leap: Bool) -> Nat:
  match leap:
    case True{}:
      2n
    case False{}:
      1n

# The day of the week of the 31 December before a year. 31 December 1999 was a Friday, 4.
# Each year moves it on by one day or two. LAWS.bend holds this to the calendar: it is the
# day reached by counting on through every day of the year, a day at a time.
def eve(+years: Nat) -> Nat:
  match years:
    case 0n:
      4n
    case 1n+fewer:
      shift(year_shift(leap(fewer)), eve(fewer))

# The day of the week of a date: so many days after the 31 December before its year.
def weekday(date: Date) -> Nat:
  match date:
    case Date{+year, month, day}:
      shift(Nat.add(day, before(from_zero(month), leap(year))), eve(year))

# The day after a date: the next day of the month, or the first of the next month, or the
# first of January.
def roll(more_days: Bool, more_months: Bool, year: Nat, month: Nat, day: Nat) -> Date:
  match more_days:
    case True{}:
      Date{year, month, 1n+day}
    case False{}:
      match more_months:
        case True{}:
          Date{year, 1n+month, 1n}
        case False{}:
          Date{1n+year, 1n, 1n}

def tomorrow(date: Date) -> Date:
  match date:
    case Date{+year, +month, +day}:
      roll(Nat.is_lt(day, month_length(from_zero(month), leap(year))), Nat.is_lt(month, 12n), year, month, day)

# The date a number of days after one.
def ahead(days: Nat, date: Date) -> Date:
  match days:
    case 0n:
      date
    case 1n+fewer:
      ahead(fewer, tomorrow(date))

def same(a: Date, b: Date) -> Bool:
  match a:
    case Date{year_a, month_a, day_a}:
      match b:
        case Date{year_b, month_b, day_b}:
          Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))

# Is a strictly before b?
def earlier(a: Date, b: Date) -> Bool:
  match a:
    case Date{+year_a, +month_a, day_a}:
      match b:
        case Date{+year_b, +month_b, day_b}:
          Bool.or(Nat.is_lt(year_a, year_b), Bool.and(Nat.is_eq(year_a, year_b), Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))))

def no_later(+a: Date, +b: Date) -> Bool:
  Bool.not(earlier(b, a))

# Business days
# -------------

# "any day (period of 24 hours beginning at midnight) that is not a Saturday or Sunday, or
# a bank holiday in any part of the United Kingdom" (the rules' definition of a Business
# day). The bank holidays are the dates of the list it is given.
def weekend(weekday: Nat) -> Bool:
  Nat.is_le(5n, weekday)

def listed(+date: Date, holidays: +List<Date>) -> Bool:
  match holidays:
    case Nil{}:
      False{}
    case holiday <> rest:
      Bool.or(same(date, holiday), listed(date, rest))

def business(weekday: Nat, date: Date, holidays: +List<Date>) -> Bool:
  Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))

# Stopping the clock, rules 4.5 to 4.9
# ------------------------------------

# One request for information: the day the sending firm made it, whether it is still
# waiting for the answer, and (if it is not) the day the answer came.
type Pause is Data:
  Pause{requested: Date, waiting: Bool, answered: Date}

# SR1 5.5: the clock "is paused at the point when the sending PSP sends its request for
# information" and "resumes as soon as the sending PSP receives a response". The time
# limits are counted in whole days, so a reading is needed of which days a request stops.
# The reading here: a day is not counted if the clock is stopped at the end of it. So the
# day of the request is not counted, the day of the answer is, and a request answered the
# same day stops nothing.
def stopped_by(+date: Date, pause: Pause) -> Bool:
  match pause:
    case Pause{requested, waiting, answered}:
      Bool.and(no_later(requested, date), Bool.or(waiting, earlier(date, answered)))

# Rule 4.9(i): where requests "are all open in parallel, the clock remains stopped until
# the final response is received". The clock is stopped while any request stops it.
def stopped(+date: Date, pauses: +List<Pause>) -> Bool:
  match pauses:
    case Nil{}:
      False{}
    case pause <> rest:
      Bool.or(stopped_by(date, pause), stopped(date, rest))

# Does a day count towards the five business days? It must be a business day on which the
# clock is not stopped.
def counts(weekday: Nat, +date: Date, holidays: +List<Date>, pauses: +List<Pause>) -> Bool:
  Bool.and(business(weekday, date, holidays), Bool.not(stopped(date, pauses)))

# Counting the days
# -----------------

# For each of the days after a date, as many as `days`: does it count? The day itself is
# not in the list: a period that runs from the report of a claim starts the day after.
def flags(days: Nat, +date: Date, +weekday: Nat, +holidays: +List<Date>, +pauses: +List<Pause>) -> +List<Bool>:
  match days:
    case 0n:
      []
    case 1n+fewer:
      counts(next(weekday), tomorrow(date), holidays, pauses) <> flags(fewer, tomorrow(date), next(weekday), holidays, pauses)

# One more day, when a day has been found; 0n says none has, and stays 0n.
def after(found: Nat) -> Nat:
  match found:
    case 0n:
      0n
    case 1n+days:
      2n+days

# How many days on is the day that counts for the `wanted`-th time? 1n is the first day
# of the list. 0n says there is none in the list.
def nth(flags: +List<Bool>, wanted: Nat) -> Nat:
  match flags:
    case Nil{}:
      0n
    case flag <> rest:
      match flag:
        case False{}:
          after(nth(rest, wanted))
        case True{}:
          match wanted:
            case 0n:
              0n
            case 1n+more:
              match more:
                case 0n:
                  1n
                case 1n+others:
                  after(nth(rest, 1n+others))

# The time limits
# ---------------

# Rule 4.9: the sending firm "must complete the assessment, decide whether the FPS APP
# scam claim is to be reimbursed or not and close the claim before the end of the 35th
# Business day following the reporting". How many days after the report that day is.
# Stopping the clock does not move it. It is looked for in the 366 days after the report;
# 0n says it is not among them.
def close_days(+reported: Date, holidays: +List<Date>) -> Nat:
  nth(flags(366n, reported, weekday(reported), holidays, []), 35n)

# Rule 3.3: the sending firm "must pay the Reimbursable Amount ... to the Victim within
# five Business days of the Victim reporting", unless it stops the clock. How many days
# after the report the fifth day that counts is. It is looked for up to the day by which
# the claim must be closed; 0n says the fifth such day does not come by then.
def pay_days(+reported: Date, +holidays: +List<Date>, pauses: +List<Pause>) -> Nat:
  nth(flags(close_days(reported, holidays), reported, weekday(reported), holidays, pauses), 5n)

# The time limit for the claim: the fifth counted day if it comes by the 35th business
# day, and the 35th business day if it does not.
def either(pay: Nat, +close: Nat) -> Nat:
  match pay:
    case 0n:
      close
    case 1n+days:
      Nat.min(1n+days, close)

def limit_days(+reported: Date, +holidays: +List<Date>, pauses: +List<Pause>) -> Nat:
  either(pay_days(reported, holidays, pauses), close_days(reported, holidays))

# Rule 5.7: the receiving firm "must pay the Reimbursable Contribution Amount to the
# Sending PSP within five Business days following the notification". How many days after
# the notification the fifth business day is.
def contribution_days(+notified: Date, holidays: +List<Date>) -> Nat:
  nth(flags(366n, notified, weekday(notified), holidays, []), 5n)

# Was a day found?
def found(days: Nat) -> Bool:
  Nat.is_lt(0n, days)

# Was something done on a day in time for a limit so many days after a start?
def in_time(done: Date, +days: Nat, start: Date) -> Bool:
  no_later(done, ahead(days, start))

# The bank holidays on file
# -------------------------

# The rules count a business day as "any day (period of 24 hours beginning at midnight)
# that is not a Saturday or Sunday, or a bank holiday in any part of the United Kingdom".
# So the bank holidays of England and Wales, of Scotland and of Northern Ireland all count,
# for every claim, wherever it is made.
#
# The three lists below are GOV.UK's official lists as data (https://www.gov.uk/bank-holidays.json,
# read on 9 December 2026, SHA-256 d699abfad684b428392302cd9f3fd32f3550ff11ede9e6870954e5ea9046dd2c;
# recorded in sources.json). Each is that division's dates from 7 October 2024, the day the
# rules began, to 31 December 2029, the last day the file covers, generated from the file and
# not typed. They are the bank holidays the rule uses when none are given. A list given in
# their place is used instead, even an empty one. README.md says how to refresh them.

def england_and_wales() -> +List<Date>:
  [
   Date{24n, 12n, 25n}, Date{24n, 12n, 26n},
   Date{25n, 1n, 1n}, Date{25n, 4n, 18n}, Date{25n, 4n, 21n}, Date{25n, 5n, 5n}, Date{25n, 5n, 26n}, Date{25n, 8n, 25n}, Date{25n, 12n, 25n}, Date{25n, 12n, 26n},
   Date{26n, 1n, 1n}, Date{26n, 4n, 3n}, Date{26n, 4n, 6n}, Date{26n, 5n, 4n}, Date{26n, 5n, 25n}, Date{26n, 8n, 31n}, Date{26n, 12n, 25n}, Date{26n, 12n, 28n},
   Date{27n, 1n, 1n}, Date{27n, 3n, 26n}, Date{27n, 3n, 29n}, Date{27n, 5n, 3n}, Date{27n, 5n, 31n}, Date{27n, 8n, 30n}, Date{27n, 12n, 27n}, Date{27n, 12n, 28n},
   Date{28n, 1n, 3n}, Date{28n, 4n, 14n}, Date{28n, 4n, 17n}, Date{28n, 5n, 1n}, Date{28n, 5n, 29n}, Date{28n, 8n, 28n}, Date{28n, 12n, 25n}, Date{28n, 12n, 26n},
   Date{29n, 1n, 1n}, Date{29n, 3n, 30n}, Date{29n, 4n, 2n}, Date{29n, 5n, 7n}, Date{29n, 5n, 28n}, Date{29n, 8n, 27n}, Date{29n, 12n, 25n}, Date{29n, 12n, 26n}
  ]

def scotland() -> +List<Date>:
  [
   Date{24n, 12n, 2n}, Date{24n, 12n, 25n}, Date{24n, 12n, 26n},
   Date{25n, 1n, 1n}, Date{25n, 1n, 2n}, Date{25n, 4n, 18n}, Date{25n, 5n, 5n}, Date{25n, 5n, 26n}, Date{25n, 8n, 4n}, Date{25n, 12n, 1n}, Date{25n, 12n, 25n}, Date{25n, 12n, 26n},
   Date{26n, 1n, 1n}, Date{26n, 1n, 2n}, Date{26n, 4n, 3n}, Date{26n, 5n, 4n}, Date{26n, 5n, 25n}, Date{26n, 6n, 15n}, Date{26n, 8n, 3n}, Date{26n, 11n, 30n}, Date{26n, 12n, 25n}, Date{26n, 12n, 28n},
   Date{27n, 1n, 1n}, Date{27n, 1n, 4n}, Date{27n, 3n, 26n}, Date{27n, 5n, 3n}, Date{27n, 5n, 31n}, Date{27n, 8n, 2n}, Date{27n, 11n, 30n}, Date{27n, 12n, 27n}, Date{27n, 12n, 28n},
   Date{28n, 1n, 3n}, Date{28n, 1n, 4n}, Date{28n, 4n, 14n}, Date{28n, 5n, 1n}, Date{28n, 5n, 29n}, Date{28n, 8n, 7n}, Date{28n, 11n, 30n}, Date{28n, 12n, 25n}, Date{28n, 12n, 26n},
   Date{29n, 1n, 1n}, Date{29n, 1n, 2n}, Date{29n, 3n, 30n}, Date{29n, 5n, 7n}, Date{29n, 5n, 28n}, Date{29n, 8n, 6n}, Date{29n, 11n, 30n}, Date{29n, 12n, 25n}, Date{29n, 12n, 26n}
  ]

def northern_ireland() -> +List<Date>:
  [
   Date{24n, 12n, 25n}, Date{24n, 12n, 26n},
   Date{25n, 1n, 1n}, Date{25n, 3n, 17n}, Date{25n, 4n, 18n}, Date{25n, 4n, 21n}, Date{25n, 5n, 5n}, Date{25n, 5n, 26n}, Date{25n, 7n, 14n}, Date{25n, 8n, 25n}, Date{25n, 12n, 25n}, Date{25n, 12n, 26n},
   Date{26n, 1n, 1n}, Date{26n, 3n, 17n}, Date{26n, 4n, 3n}, Date{26n, 4n, 6n}, Date{26n, 5n, 4n}, Date{26n, 5n, 25n}, Date{26n, 7n, 13n}, Date{26n, 8n, 31n}, Date{26n, 12n, 25n}, Date{26n, 12n, 28n},
   Date{27n, 1n, 1n}, Date{27n, 3n, 17n}, Date{27n, 3n, 26n}, Date{27n, 3n, 29n}, Date{27n, 5n, 3n}, Date{27n, 5n, 31n}, Date{27n, 7n, 12n}, Date{27n, 8n, 30n}, Date{27n, 12n, 27n}, Date{27n, 12n, 28n},
   Date{28n, 1n, 3n}, Date{28n, 3n, 17n}, Date{28n, 4n, 14n}, Date{28n, 4n, 17n}, Date{28n, 5n, 1n}, Date{28n, 5n, 29n}, Date{28n, 7n, 12n}, Date{28n, 8n, 28n}, Date{28n, 12n, 25n}, Date{28n, 12n, 26n},
   Date{29n, 1n, 1n}, Date{29n, 3n, 19n}, Date{29n, 3n, 30n}, Date{29n, 4n, 2n}, Date{29n, 5n, 7n}, Date{29n, 5n, 28n}, Date{29n, 7n, 12n}, Date{29n, 8n, 27n}, Date{29n, 12n, 25n}, Date{29n, 12n, 26n}
  ]

def put_together(before: +List<Date>, after: +List<Date>) -> +List<Date>:
  match before:
    case Nil{}:
      after
    case date <> rest:
      date <> put_together(rest, after)

# Every part of the United Kingdom together, as the definition counts them. To leave a
# part out, take its list out of this one place. A date on more than one list is listed
# more than once, which changes nothing.
def holidays_on_file() -> +List<Date>:
  put_together(england_and_wales(), put_together(scotland(), northern_ireland()))

# The lists cover every day of a year up to this one, counted from 2000: 31 December 2029.
def last_year_on_file() -> Nat:
  29n

def last_day_on_file() -> Date:
  Date{last_year_on_file(), 12n, 31n}

def covered_by_the_list(day: Date) -> Bool:
  match day:
    case Date{+year, month, date}:
      Nat.is_le(year, last_year_on_file())

# The days found, when the day they lead to is one the list covers; 0n, the answer for no
# day found, when it is not. A day counted to past the end of the list has not been counted
# with its bank holidays, so no answer is given for it.
def kept(covered: Bool, days: Nat) -> Nat:
  match covered:
    case True{}:
      days
    case False{}:
      0n

def within_the_list(+days: Nat, start: Date) -> Nat:
  kept(covered_by_the_list(ahead(days, start)), days)

# The 35th business day, and the receiving firm's fifth, counted with the list on file.
def close_days_on_file(+reported: Date) -> Nat:
  within_the_list(close_days(reported, holidays_on_file()), reported)

def contribution_days_on_file(+notified: Date) -> Nat:
  within_the_list(contribution_days(notified, holidays_on_file()), notified)
