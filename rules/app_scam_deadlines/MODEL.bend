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
import ../../base/DATE.bend as D

# The calendar
# ------------

# The date, the order of two dates, the day of the week, the next day, and business days
# are in base/DATE.bend, shared with the other rules. Years are counted from 2000 here, as
# that file's weekday needs: the year 2025 is 25n.

# The date a number of days after one.
def ahead(days: Nat, date: D.Date) -> D.Date:
  D.ahead(days, date)

# Stopping the clock, rules 4.5 to 4.9
# ------------------------------------

# One request for information: the day the sending firm made it, whether it is still
# waiting for the answer, and (if it is not) the day the answer came.
type Pause is Data:
  Pause{requested: D.Date, waiting: Bool, answered: D.Date}

# SR1 5.5: the clock "is paused at the point when the sending PSP sends its request for
# information" and "resumes as soon as the sending PSP receives a response". The time
# limits are counted in whole days, so a reading is needed of which days a request stops.
# The reading here: a day is not counted if the clock is stopped at the end of it. So the
# day of the request is not counted, the day of the answer is, and a request answered the
# same day stops nothing.
def stopped_by(+date: D.Date, pause: Pause) -> Bool:
  match pause:
    case Pause{requested, waiting, answered}:
      Bool.and(D.no_later(requested, date), Bool.or(waiting, D.earlier(date, answered)))

# Rule 4.9(i): where requests "are all open in parallel, the clock remains stopped until
# the final response is received". The clock is stopped while any request stops it.
def stopped(+date: D.Date, pauses: +List<Pause>) -> Bool:
  match pauses:
    case Nil{}:
      False{}
    case pause <> rest:
      Bool.or(stopped_by(date, pause), stopped(date, rest))

# Does a day count towards the five business days? It must be a business day on which the
# clock is not stopped.
def counts(weekday: Nat, +date: D.Date, holidays: +List<D.Date>, pauses: +List<Pause>) -> Bool:
  Bool.and(D.business(weekday, date, holidays), Bool.not(stopped(date, pauses)))

# Counting the days
# -----------------

# For each of the days after a date, as many as `days`: does it count? The day itself is
# not in the list: a period that runs from the report of a claim starts the day after.
def flags(days: Nat, +date: D.Date, +weekday: Nat, +holidays: +List<D.Date>, +pauses: +List<Pause>) -> +List<Bool>:
  match days:
    case 0n:
      []
    case 1n+fewer:
      counts(D.next(weekday), D.tomorrow(date), holidays, pauses) <> flags(fewer, D.tomorrow(date), D.next(weekday), holidays, pauses)


# The time limits
# ---------------

# Rule 4.9: the sending firm "must complete the assessment, decide whether the FPS APP
# scam claim is to be reimbursed or not and close the claim before the end of the 35th
# Business day following the reporting". How many days after the report that day is.
# Stopping the clock does not move it. It is looked for in the 366 days after the report;
# 0n says it is not among them.
def close_days(+reported: D.Date, holidays: +List<D.Date>) -> Nat:
  D.nth(flags(366n, reported, D.weekday(reported), holidays, []), 35n)

# Rule 3.3: the sending firm "must pay the Reimbursable Amount ... to the Victim within
# five Business days of the Victim reporting", unless it stops the clock. How many days
# after the report the fifth day that counts is. It is looked for up to the day by which
# the claim must be closed; 0n says the fifth such day does not come by then.
def pay_days(+reported: D.Date, +holidays: +List<D.Date>, pauses: +List<Pause>) -> Nat:
  D.nth(flags(close_days(reported, holidays), reported, D.weekday(reported), holidays, pauses), 5n)

# The time limit for the claim: the fifth counted day if it comes by the 35th business
# day, and the 35th business day if it does not.
def either(pay: Nat, +close: Nat) -> Nat:
  match pay:
    case 0n:
      close
    case 1n+days:
      Nat.min(1n+days, close)

def limit_days(+reported: D.Date, +holidays: +List<D.Date>, pauses: +List<Pause>) -> Nat:
  either(pay_days(reported, holidays, pauses), close_days(reported, holidays))

# Rule 5.7: the receiving firm "must pay the Reimbursable Contribution Amount to the
# Sending PSP within five Business days following the notification". How many days after
# the notification the fifth business day is.
def contribution_days(+notified: D.Date, holidays: +List<D.Date>) -> Nat:
  D.nth(flags(366n, notified, D.weekday(notified), holidays, []), 5n)

# Was a day found?
def found(days: Nat) -> Bool:
  Nat.is_lt(0n, days)

# Was something done on a day in time for a limit so many days after a start?
def in_time(done: D.Date, +days: Nat, start: D.Date) -> Bool:
  D.no_later(done, D.ahead(days, start))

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

def england_and_wales() -> +List<D.Date>:
  [
   D.Date{24n, 12n, 25n}, D.Date{24n, 12n, 26n},
   D.Date{25n, 1n, 1n}, D.Date{25n, 4n, 18n}, D.Date{25n, 4n, 21n}, D.Date{25n, 5n, 5n}, D.Date{25n, 5n, 26n}, D.Date{25n, 8n, 25n}, D.Date{25n, 12n, 25n}, D.Date{25n, 12n, 26n},
   D.Date{26n, 1n, 1n}, D.Date{26n, 4n, 3n}, D.Date{26n, 4n, 6n}, D.Date{26n, 5n, 4n}, D.Date{26n, 5n, 25n}, D.Date{26n, 8n, 31n}, D.Date{26n, 12n, 25n}, D.Date{26n, 12n, 28n},
   D.Date{27n, 1n, 1n}, D.Date{27n, 3n, 26n}, D.Date{27n, 3n, 29n}, D.Date{27n, 5n, 3n}, D.Date{27n, 5n, 31n}, D.Date{27n, 8n, 30n}, D.Date{27n, 12n, 27n}, D.Date{27n, 12n, 28n},
   D.Date{28n, 1n, 3n}, D.Date{28n, 4n, 14n}, D.Date{28n, 4n, 17n}, D.Date{28n, 5n, 1n}, D.Date{28n, 5n, 29n}, D.Date{28n, 8n, 28n}, D.Date{28n, 12n, 25n}, D.Date{28n, 12n, 26n},
   D.Date{29n, 1n, 1n}, D.Date{29n, 3n, 30n}, D.Date{29n, 4n, 2n}, D.Date{29n, 5n, 7n}, D.Date{29n, 5n, 28n}, D.Date{29n, 8n, 27n}, D.Date{29n, 12n, 25n}, D.Date{29n, 12n, 26n}
  ]

def scotland() -> +List<D.Date>:
  [
   D.Date{24n, 12n, 2n}, D.Date{24n, 12n, 25n}, D.Date{24n, 12n, 26n},
   D.Date{25n, 1n, 1n}, D.Date{25n, 1n, 2n}, D.Date{25n, 4n, 18n}, D.Date{25n, 5n, 5n}, D.Date{25n, 5n, 26n}, D.Date{25n, 8n, 4n}, D.Date{25n, 12n, 1n}, D.Date{25n, 12n, 25n}, D.Date{25n, 12n, 26n},
   D.Date{26n, 1n, 1n}, D.Date{26n, 1n, 2n}, D.Date{26n, 4n, 3n}, D.Date{26n, 5n, 4n}, D.Date{26n, 5n, 25n}, D.Date{26n, 6n, 15n}, D.Date{26n, 8n, 3n}, D.Date{26n, 11n, 30n}, D.Date{26n, 12n, 25n}, D.Date{26n, 12n, 28n},
   D.Date{27n, 1n, 1n}, D.Date{27n, 1n, 4n}, D.Date{27n, 3n, 26n}, D.Date{27n, 5n, 3n}, D.Date{27n, 5n, 31n}, D.Date{27n, 8n, 2n}, D.Date{27n, 11n, 30n}, D.Date{27n, 12n, 27n}, D.Date{27n, 12n, 28n},
   D.Date{28n, 1n, 3n}, D.Date{28n, 1n, 4n}, D.Date{28n, 4n, 14n}, D.Date{28n, 5n, 1n}, D.Date{28n, 5n, 29n}, D.Date{28n, 8n, 7n}, D.Date{28n, 11n, 30n}, D.Date{28n, 12n, 25n}, D.Date{28n, 12n, 26n},
   D.Date{29n, 1n, 1n}, D.Date{29n, 1n, 2n}, D.Date{29n, 3n, 30n}, D.Date{29n, 5n, 7n}, D.Date{29n, 5n, 28n}, D.Date{29n, 8n, 6n}, D.Date{29n, 11n, 30n}, D.Date{29n, 12n, 25n}, D.Date{29n, 12n, 26n}
  ]

def northern_ireland() -> +List<D.Date>:
  [
   D.Date{24n, 12n, 25n}, D.Date{24n, 12n, 26n},
   D.Date{25n, 1n, 1n}, D.Date{25n, 3n, 17n}, D.Date{25n, 4n, 18n}, D.Date{25n, 4n, 21n}, D.Date{25n, 5n, 5n}, D.Date{25n, 5n, 26n}, D.Date{25n, 7n, 14n}, D.Date{25n, 8n, 25n}, D.Date{25n, 12n, 25n}, D.Date{25n, 12n, 26n},
   D.Date{26n, 1n, 1n}, D.Date{26n, 3n, 17n}, D.Date{26n, 4n, 3n}, D.Date{26n, 4n, 6n}, D.Date{26n, 5n, 4n}, D.Date{26n, 5n, 25n}, D.Date{26n, 7n, 13n}, D.Date{26n, 8n, 31n}, D.Date{26n, 12n, 25n}, D.Date{26n, 12n, 28n},
   D.Date{27n, 1n, 1n}, D.Date{27n, 3n, 17n}, D.Date{27n, 3n, 26n}, D.Date{27n, 3n, 29n}, D.Date{27n, 5n, 3n}, D.Date{27n, 5n, 31n}, D.Date{27n, 7n, 12n}, D.Date{27n, 8n, 30n}, D.Date{27n, 12n, 27n}, D.Date{27n, 12n, 28n},
   D.Date{28n, 1n, 3n}, D.Date{28n, 3n, 17n}, D.Date{28n, 4n, 14n}, D.Date{28n, 4n, 17n}, D.Date{28n, 5n, 1n}, D.Date{28n, 5n, 29n}, D.Date{28n, 7n, 12n}, D.Date{28n, 8n, 28n}, D.Date{28n, 12n, 25n}, D.Date{28n, 12n, 26n},
   D.Date{29n, 1n, 1n}, D.Date{29n, 3n, 19n}, D.Date{29n, 3n, 30n}, D.Date{29n, 4n, 2n}, D.Date{29n, 5n, 7n}, D.Date{29n, 5n, 28n}, D.Date{29n, 7n, 12n}, D.Date{29n, 8n, 27n}, D.Date{29n, 12n, 25n}, D.Date{29n, 12n, 26n}
  ]

def put_together(before: +List<D.Date>, after: +List<D.Date>) -> +List<D.Date>:
  match before:
    case Nil{}:
      after
    case date <> rest:
      date <> put_together(rest, after)

# Every part of the United Kingdom together, as the definition counts them. To leave a
# part out, take its list out of this one place. A date on more than one list is listed
# more than once, which changes nothing.
def holidays_on_file() -> +List<D.Date>:
  put_together(england_and_wales(), put_together(scotland(), northern_ireland()))

# The lists cover every day of a year up to this one, counted from 2000: 31 December 2029.
def last_year_on_file() -> Nat:
  29n

def last_day_on_file() -> D.Date:
  D.Date{last_year_on_file(), 12n, 31n}

def covered_by_the_list(day: D.Date) -> Bool:
  match day:
    case D.Date{+year, month, date}:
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

def within_the_list(+days: Nat, start: D.Date) -> Nat:
  kept(covered_by_the_list(D.ahead(days, start)), days)

# The 35th business day, and the receiving firm's fifth, counted with the list on file.
def close_days_on_file(+reported: D.Date) -> Nat:
  within_the_list(close_days(reported, holidays_on_file()), reported)

def contribution_days_on_file(+notified: D.Date) -> Nat:
  within_the_list(contribution_days(notified, holidays_on_file()), notified)
