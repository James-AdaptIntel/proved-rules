# Dates, shared by every rule that works with them: the Date type, the order of two dates,
# the calendar (leap years, the length of a month, the day of the week, the next day) and
# business days counted forward with a list of bank holidays the caller supplies. Nothing
# here is about any one rule. A function is added here only when two rules need it, or when
# it is plainly part of the calendar.
#
# The year of a Date is counted as the rule that builds it counts it. The order, leap years,
# the length of a month and the next day give the same answers whether the year 2025 is
# written 2025n or, counted from 2000, 25n, because a leap year is decided by the year's
# remainders modulo 400, 100 and 4, and 2000 is a multiple of 400. The day of the week is
# the exception: it takes years counted from 2000 (see weekday below). LAWS.bend states the
# claims and PROOF.bend proves them.

import Base

# The calendar
# ------------

# A date: the year, the month (1 to 12) and the day of the month. A rule that counts years
# from 2000, so that the numbers stay small, writes the year 2025 as 25n; one that writes
# years in full writes 2025n.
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

# The days of a year that come before a month: days_before_month(1n, leap) is January's 31.
def days_before_month(+month: Nat, +leap: Bool) -> Nat:
  match month:
    case 0n:
      0n
    case 1n+earlier:
      Nat.add(month_length(earlier, leap), days_before_month(earlier, leap))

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

# The day of the week of a date: so many days after the 31 December before its year. The
# year is counted from 2000 here: the year 2025 is 25n.
def weekday(date: Date) -> Nat:
  match date:
    case Date{+year, month, day}:
      shift(Nat.add(day, days_before_month(from_zero(month), leap(year))), eve(year))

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

# A day of the calendar: a month from 1 to 12 and a day from 1 to the length of that month.
def real(date: Date) -> Bool:
  match date:
    case Date{+year, +month, +day}:
      Bool.and(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, month_length(from_zero(month), leap(year))))))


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


# Finding a day
# -------------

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
