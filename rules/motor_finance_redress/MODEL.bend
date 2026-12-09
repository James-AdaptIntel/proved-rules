# Motor finance commission redress: for one motor finance agreement, is it a case for the
# FCA's consumer redress scheme (CONRED 5 for agreements from 1 April 2014 to 1 November
# 2024, CONRED 6 for 6 April 2007 to 31 March 2014), which relevant arrangements did it
# have, is an unfair relationship causing loss presumed, which remedy applies, and what is
# the redress in pence on a given redress date?
#
# The rules are the FCA's Motor Finance Commission Consumer Redress Scheme (2014-2024)
# Instrument 2026 (FCA 2026/19, CONRED 5) and Motor Finance Commission Consumer Redress Scheme
# (2007-2014) Instrument 2026 (FCA 2026/20, CONRED 6), and Technical Annex 1 to PS26/3 (Table 11).
# A CONRED 6 agreement made before 6 April 2008 with credit over 25 thousand pounds is not a
# regulated agreement, so not a motor finance agreement (Note to the table in 6.1.18R).
# The Upper Tribunal's order of 1 July 2026 suspends most of CONRED 5 and 6, with effect from
# 29 June 2026, until it decides four challenges (hearing 16 February to 3 March 2027); its list
# of retained rules keeps the definitions and scope (5.1) and parts of 5.2 (see README.md).
# This model computes what
# the rules as made give, and what they give under each reading a challenge asks for
# (`Readings`). README.md quotes the wording beside each part. This is not advice about
# anyone's claim.
#
# Money is in whole pence. Years are written in full (2014n). No figure here is a
# floating-point number: every figure is a whole-number sum, and a number too large for
# the machine's whole numbers is held as a list of base-4096 digits (`Big`).
#
# Large constants are built from small numbers in named functions, so that the proofs never
# have to write them out.

import Base

# The calendar
# ------------

# A leap year: every fourth year, but not the hundredth, except the four hundredth.
# The days in a month, counted from January as 0.
# The days of a year that come before a month: before(1n, leap) is January's 31.
# The day of the year, 1 for 1 January.
# Is a strictly before b?
# A date a number of months on, on the same day of the month, or the last day of a month
# that has no such day. The months are counted from the first date, not one from the next.
# CONRED 6 applies to agreements from 6 April 2007 to 31 March 2014, CONRED 5 from 1 April
# 2014 to 1 November 2024. Any other agreement is in neither.
# The entry of a list, counted from 0; a default if there is none.
# The credit limit of CONRED 5 table 5.1.18R, in thousands of pounds, by year entered into.
# The credit limit of CONRED 6 table 6.1.18R, in thousands of pounds: none before 6 April
# 2008, then by year entered into (2008: from 6 April).
# Round a number of pence up to whole units of m pence.
# Is the total amount of credit within the limit?
# The 5th percentile APR by year entered into, in hundredths of a percent (basis points):
# CONRED 5 table 5.4.7R and CONRED 6 table 6.4.7R.
# Rule 5.4.6R: no redress where the APR is no more than the 5th percentile.
# Commission of £150 or less (CONRED 5), £120 or less (CONRED 6) is excluded (5.2.19R).
# High commission: 39% of the total charge for credit and 10% of the total amount of
# credit; or, under the challenged reading, 55% and 26%.
# Very high commission: 50% of the total charge for credit and 22.5% of the credit.
# The relevant arrangements that were not adequately disclosed (5.3.10R).
# 5.3.8R: an unfair relationship is presumed where some relevant arrangement was not
# adequately disclosed.
# 5.3.21R and 5.3.22R: loss is presumed; the lender can rebut it, but never where the
# undisclosed arrangement includes a discretionary commission arrangement (5.3.22R(4)).
# Commission repayment where the high commission arrangement was undisclosed and the
# commission is very high, and the tie or the discretionary commission arrangement was
# undisclosed. Under the challenged reading, in every case.
# The simple rate for each year from 2007 to 2028, in hundredths of a percent.
# The challenged reading: 8% a year for every year.
# What one year's days add: days in the year, each counted over the year's length, so that
# a segment of a year adds rate x days x (366 if the year has 365 days, else 365), in
# units of 1/K pence, K = 10000 x 365 x 366.
# The days of a segment of a calendar year, and their sum over years: steps is the number
# of year ends crossed from year y (day of year os) to the end date's day of year oe.
# The interest units for a principal from s to e: nothing if e is not after s.
# For the payments k = 0 to n-1, each from its date (the first payment date moved on k
# months) to the redress date.
# K = 10000 x 365 x 366, and twice it.
# base x sent / divisor, a fraction dropped, worked out a binary digit of base at a time
# so that no number on the way is much larger than the answer.
# Interest on a principal over a sum of units, rounded half up once: the whole units of
# 1/(2K) in 2 x principal x units, and one more if the rest is at least K.
# M(P, x, n) = round half up of P x (d + x)^n / S, S = sum for k = 1 to n of d^k x
# (d + x)^(n-k), where x/d is the monthly rate and d = 120,000,000. Numbers too large for
# the machine are lists of digits in base 4096, least significant first.
# The digits of a number.
# m x a + e + c, digit by digit.
# Compare two numbers from their top digits down.
# The powers and the sum: (q^k, T_k) with T_0 = 0 and T_(k+1) = d T_k + q^k, so that
# S = d T_n.
# The bit of the quotient worth 2^j: m with it added if m x s with it still comes to no
# more than n.
# The greatest m below 2^k with m x (2s) no more than n, found a bit at a time from the top.
# The monthly payment for credit p at monthly rate x/d over n payments.
# Technical Annex 1 Table 11: the APR adjustment by year, 24.2%, 19.3%, 14.8% and 11.1%
# for 2017 to 2020, as the multiplier (in thousandths) of the market adjusted rate.
# The multiplier in thousandths: 0.83 (CONRED 5), 0.79 (CONRED 6), or by year from
# Table 11 (none for CONRED 6 or for any year other than 2017 to 2020).
# No year-by-year figure exists for the years before 2014, which are all CONRED 6.
# The market adjusted rate numerator; with a discretionary commission arrangement, the
# lowest rate the broker could select if that is higher (5.4.9R(3)).
# Cap 3, 5.4.21R: payments made less the total amount of credit, with interest.
# What n payments each short by `diff` come to, with interest on each from its date.
# The figures: a is the payment at the APR, b at the adjusted rate, e at the 5th
# percentile; c the commission repayment remedy.
# 5.4.6R, then the by-year multiplier, then the figures.
# The order of decision. (a) neither scheme; (b) scheme 1 quashed and CONRED 6; (c) no
# commission or credit above the limit; (d) liability rules quashed; (e) no loss; (f)
# redress rules quashed; (g) commission repayment; (h) hybrid.
# Each reading is False for the rules as made and True for the challenged reading:
# scheme 1 quashed, the liability rules quashed, the redress rules quashed, high
# commission at 55% and 26%, the commission repayment for every case, year-varying APR
# adjustments, 8% interest.
# CONRED 6 applies to agreements from 6 April 2007 to 31 March 2014, so those before 1
# April 2014 and not before 6 April 2007; CONRED 5 to 1 April 2014 to 1 November 2024, so
# those before 2 November 2024 and not before 1 April 2014. Any other agreement is in
# neither.
# The commission repayment remedy, 5.4.4R: the total amount of commission payable and
# compensatory interest on it.
# The scheme as a number: 0 for neither, 5 for CONRED 5, 6 for CONRED 6.
# Which remedy applies is settled by the remedy rule alone: the minimal cost of credit
# test belongs to the hybrid remedy and never decides a commission repayment case.
# How interest is worked out: the number of halving steps and the year constant less one.
# The proofs hold for any of both; the rule's are in cfg().
type Date is Data:
  Date{year: Nat, month: Nat, day: Nat}

def leap(+year: Nat) -> Bool:
  Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))))

def february(leap: Bool) -> Nat:
  match leap:
    case True{}:
      29n
    case False{}:
      28n

def earlier(a: Date, b: Date) -> Bool:
  match a:
    case Date{+year_a, +month_a, day_a}:
      match b:
        case Date{+year_b, +month_b, day_b}:
          Bool.or(Nat.is_lt(year_a, year_b), Bool.and(Nat.is_eq(year_a, year_b), Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))))

def from_zero(month: Nat) -> Nat:
  match month:
    case 0n:
      0n
    case 1n+earlier:
      earlier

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

def before(+month: Nat, +leap: Bool) -> Nat:
  match month:
    case 0n:
      0n
    case 1n+earlier:
      Nat.add(month_length(earlier, leap), before(earlier, leap))

def ordinal(date: Date) -> Nat:
  match date:
    case Date{+year, month, day}:
      Nat.add(day, before(from_zero(month), leap(year)))

def year_length(leap: Bool) -> Nat:
  match leap:
    case True{}:
      366n
    case False{}:
      365n

def no_later(+a: Date, +b: Date) -> Bool:
  Bool.not(earlier(b, a))

def add_months_in(+month: Nat, +year: Nat, day: Nat) -> Date:
  Date{year, 1n+month, Nat.min(day, month_length(month, leap(year)))}

def add_months_to(+total: Nat, year: Nat, day: Nat) -> Date:
  add_months_in(Nat.mod(total, 12n), Nat.add(year, Nat.div(total, 12n)), day)

def add_months(d: Date, k: Nat) -> Date:
  match d:
    case Date{year, month, day}:
      add_months_to(Nat.add(from_zero(month), k), year, day)

# Which scheme
# ------------

type Scheme is Data:
  Outside{}
  Conred5{}
  Conred6{}

def choose(before_2014: Bool, before_2007: Bool, before_2024: Bool) -> Scheme:
  match before_2014:
    case True{}:
      match before_2007:
        case True{}:
          Outside{}
        case False{}:
          Conred6{}
    case False{}:
      match before_2024:
        case True{}:
          Conred5{}
        case False{}:
          Outside{}

def scheme_tag(s: Scheme) -> Nat:
  match s:
    case Outside{}:
      0n
    case Conred5{}:
      5n
    case Conred6{}:
      6n

def scheme(+d: Date) -> Scheme:
  choose(earlier(d, Date{2014n, 4n, 1n}), earlier(d, Date{2007n, 4n, 6n}), earlier(d, Date{2024n, 11n, 2n}))

# Money tables
# ------------

type Opt is Data:
  Nope{}
  Has{value: Nat}

def at(idx: Nat, xs: +List<Nat>, dflt: Nat) -> Nat:
  match idx:
    case 0n:
      match xs:
        case Nil{}:
          dflt
        case h <> t:
          h
    case 1n+j:
      match xs:
        case Nil{}:
          dflt
        case h <> t:
          at(j, t, dflt)

def cap5(year: Nat) -> Nat:
  at(Nat.sub(year, 2014n), 56n <> 60n <> 61n <> 65n <> 68n <> 70n <> 73n <> 75n <> 80n <> 82n <> 82n <> Nil{}, 0n)

def cap6(year: Nat) -> Nat:
  at(Nat.sub(year, 2008n), 38n <> 39n <> 43n <> 45n <> 47n <> 51n <> 56n <> Nil{}, 0n)

def ceil_div(+a: Nat, +m: Nat) -> Nat:
  Nat.div(Nat.add(a, Nat.sub(m, 1n)), m)

def pounds_up(c: Nat) -> Nat:
  ceil_div(c, 100n)

def thousands(p: Nat) -> Nat:
  ceil_div(pounds_up(p), 1000n)

type Cap is Data:
  NoCap{}
  Cap{thousands: Nat}

def cap6_from(before_2008: Bool, d: Date) -> Cap:
  match before_2008:
    case True{}:
      NoCap{}
    case False{}:
      match d:
        case Date{year, month, day}:
          Cap{cap6(year)}

def cap_value(c: Cap) -> Nat:
  match c:
    case NoCap{}:
      0n
    case Cap{k}:
      k

def cap_of(scope: Scheme, +d: Date) -> Cap:
  match scope:
    case Outside{}:
      NoCap{}
    case Conred5{}:
      match d:
        case Date{year, month, day}:
          Cap{cap5(year)}
    case Conred6{}:
      cap6_from(earlier(d, Date{2008n, 4n, 6n}), d)

# Before 6 April 2008 a CONRED 6 agreement for credit over 25 thousand pounds was not a regulated
# agreement, so not a motor finance agreement at all (the note to the table in 6.1.18R): an
# adapted vehicle cannot rescue it.
def not_regulated(scope: Scheme, d: Date, credit: Nat) -> Bool:
  match scope:
    case Outside{}:
      False{}
    case Conred5{}:
      False{}
    case Conred6{}:
      Bool.and(earlier(d, Date{2008n, 4n, 6n}), Bool.not(Nat.is_le(thousands(credit), 25n)))

def credit_ok(adapted: Bool, cap: Cap, credit: Nat) -> Bool:
  match adapted:
    case True{}:
      True{}
    case False{}:
      match cap:
        case NoCap{}:
          True{}
        case Cap{k}:
          Nat.is_le(thousands(credit), k)

def p5(scope: Scheme, year: Nat) -> Nat:
  match scope:
    case Outside{}:
      0n
    case Conred5{}:
      at(Nat.sub(year, 2014n), 420n <> 426n <> 290n <> 320n <> 292n <> 390n <> 390n <> 310n <> 390n <> 491n <> 390n <> Nil{}, 0n)
    case Conred6{}:
      at(Nat.sub(year, 2007n), 690n <> 590n <> 590n <> 566n <> 490n <> 473n <> 480n <> 420n <> Nil{}, 0n)

def minimal(scope: Scheme, year: Nat, +apr: Nat) -> Bool:
  Nat.is_le(apr, p5(scope, year))

# Commission figures
# ------------------

def de_minimis(scope: Scheme, comm: Nat) -> Bool:
  match scope:
    case Outside{}:
      Nat.is_le(pounds_up(comm), 150n)
    case Conred5{}:
      Nat.is_le(pounds_up(comm), 150n)
    case Conred6{}:
      Nat.is_le(pounds_up(comm), 120n)

def high(high55: Bool, +c: Nat, +tcc: Nat, +tac: Nat) -> Bool:
  match high55:
    case False{}:
      Bool.and(Nat.is_le(Nat.mul(39n, tcc), Nat.mul(100n, c)), Nat.is_le(tac, Nat.mul(10n, c)))
    case True{}:
      Bool.and(Nat.is_le(Nat.mul(55n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(26n, tac), Nat.mul(100n, c)))

def very_high(+c: Nat, +tcc: Nat, +tac: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.mul(50n, tcc), Nat.mul(100n, c)), Nat.is_le(Nat.mul(225n, tac), Nat.mul(1000n, c)))

# Relevant arrangements, 5.2.19R
# ------------------------------

type Dca is Data:
  NoDca{}
  HasDca{rate: Nat, lowest: Nat}

type Rel is Data:
  Rel{dca: Bool, high: Bool, tied: Bool}

def excluded(scope: Scheme, comm: Nat, apr: Nat) -> Bool:
  Bool.or(de_minimis(scope, comm), Nat.is_eq(apr, 0n))

def dca_candidate(excl: Bool, dca: Dca) -> Bool:
  match dca:
    case NoDca{}:
      False{}
    case HasDca{rate, lowest}:
      Bool.and(Bool.not(excl), Bool.not(Nat.is_eq(rate, lowest)))

def relevant(+excl: Bool, high: Bool, dca: Dca, tied: Bool, exception: Bool) -> Rel:
  Rel{dca_candidate(excl, dca), Bool.and(Bool.not(excl), high), Bool.and(Bool.not(excl), Bool.and(tied, Bool.not(exception)))}

def undisclosed(rel: Rel, d_dca: Bool, d_high: Bool, d_tied: Bool) -> Rel:
  match rel:
    case Rel{dca, high, tied}:
      Rel{Bool.and(dca, Bool.not(d_dca)), Bool.and(high, Bool.not(d_high)), Bool.and(tied, Bool.not(d_tied))}

def unfair(und: Rel) -> Bool:
  match und:
    case Rel{dca, high, tied}:
      Bool.or(dca, Bool.or(high, tied))

def loss(unfair: Bool, rebut: Bool, undisclosed_dca: Bool) -> Bool:
  Bool.and(unfair, Bool.not(Bool.and(rebut, Bool.not(undisclosed_dca))))

def dca_of(rel: Rel) -> Bool:
  match rel:
    case Rel{dca, high, tied}:
      dca

type Info is Data:
  Info{high: Bool, very: Bool, rel: Rel, und: Rel, unfair: Bool, loss: Bool}

def no_info() -> Info:
  Info{False{}, False{}, Rel{False{}, False{}, False{}}, Rel{False{}, False{}, False{}}, False{}, False{}}

def not_rebutted(unfair_rebut: Bool, und: Rel) -> Bool:
  Bool.and(unfair(und), Bool.not(unfair_rebut))

def info_from(high: Bool, very: Bool, rel: Rel, +und: Rel, +unfair_rebut: Bool, rebut: Bool) -> Info:
  Info{high, very, rel, und, not_rebutted(unfair_rebut, und), loss(not_rebutted(unfair_rebut, und), rebut, dca_of(und))}

# The remedy, 5.4.3R
# ------------------

def info_of(high: Bool, very: Bool, +rel: Rel, d_dca: Bool, d_high: Bool, d_tied: Bool, unfair_rebut: Bool, rebut: Bool) -> Info:
  info_from(high, very, rel, undisclosed(rel, d_dca, d_high, d_tied), unfair_rebut, rebut)

type Remedy is Data:
  NoRemedy{}
  CommissionRepayment{}
  Hybrid{}

def repayment(every: Bool, und: Rel, very: Bool) -> Bool:
  match und:
    case Rel{dca, high, tied}:
      Bool.or(every, Bool.and(high, Bool.and(very, Bool.or(tied, dca))))

# Compensatory interest, 5.4.34R and 5.4.35R
# ------------------------------------------

def rep(n: Nat, +v: Nat, rest: +List<Nat>) -> +List<Nat>:
  match n:
    case 0n:
      rest
    case 1n+k:
      v <> rep(k, v, rest)

def rates() -> +List<Nat>:
  651n <> 568n <> rep(14n, 300n, 568n <> 611n <> 525n <> 449n <> 440n <> 460n <> Nil{})

def rates_eight() -> +List<Nat>:
  rep(22n, 800n, Nil{})

def table(eight: Bool) -> +List<Nat>:
  match eight:
    case True{}:
      rates_eight()
    case False{}:
      rates()

def head(tbl: +List<Nat>) -> Nat:
  match tbl:
    case Nil{}:
      0n
    case r <> rest:
      r

def tail(tbl: +List<Nat>) -> +List<Nat>:
  match tbl:
    case Nil{}:
      Nil{}
    case r <> rest:
      rest

def skip(n: Nat, tbl: +List<Nat>) -> +List<Nat>:
  match n:
    case 0n:
      tbl
    case 1n+j:
      skip(j, tail(tbl))

def factor(leap: Bool) -> Nat:
  match leap:
    case True{}:
      365n
    case False{}:
      366n

def segment(rate: Nat, days: Nat, leap: Bool) -> Nat:
  Nat.mul(Nat.mul(rate, days), factor(leap))

def walk(steps: Nat, +tbl: +List<Nat>, +y: Nat, +os: Nat, +oe: Nat) -> Nat:
  match steps:
    case 0n:
      segment(head(tbl), Nat.sub(oe, os), leap(y))
    case 1n+k:
      Nat.add(segment(head(tbl), Nat.add(Nat.sub(year_length(leap(y)), os), 1n), leap(y)), walk(k, tail(tbl), 1n+y, 1n, oe))

def between_dates(tbl: +List<Nat>, +s: Date, +e: Date) -> Nat:
  match s:
    case Date{+ys, ms, ds}:
      match e:
        case Date{+ye, me, de}:
          walk(Nat.sub(ye, ys), skip(Nat.sub(ys, 2007n), tbl), ys, ordinal(s), ordinal(e))

def between_if(lt: Bool, tbl: +List<Nat>, s: Date, e: Date) -> Nat:
  match lt:
    case False{}:
      0n
    case True{}:
      between_dates(tbl, s, e)

def between(tbl: +List<Nat>, +s: Date, +e: Date) -> Nat:
  between_if(earlier(s, e), tbl, s, e)

def over_payments(+n: Nat, +tbl: +List<Nat>, +first: Date, +r: Date) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+j:
      Nat.add(between(tbl, add_months(first, j), r), over_payments(j, tbl, first, r))

def kk_pred() -> Nat:
  Nat.sub(Nat.mul(Nat.mul(100n, 100n), Nat.mul(factor(False{}), factor(True{}))), 1n)

type Cfg is Data:
  Cfg{steps: Nat, kp: Nat, d: Nat, b: Nat, bits: Nat}

def base() -> Nat:
  Nat.mul(64n, 64n)

def dd() -> Nat:
  Nat.mul(Nat.mul(12n, 1000n), Nat.mul(100n, 100n))

def cfg() -> Cfg:
  Cfg{48n, kk_pred(), dd(), base(), 34n}

def left_over(steps: Nat, +base: Nat, +sent: Nat, +divisor: Nat) -> Nat:
  match steps:
    case 0n:
      Nat.mod(Nat.mul(base, sent), divisor)
    case 1n+fewer:
      Nat.mod(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor)

def times_over(+steps: Nat, +base: Nat, +sent: Nat, +divisor: Nat) -> Nat:
  match steps:
    case 0n:
      Nat.div(Nat.mul(base, sent), divisor)
    case 1n+fewer:
      Nat.add(Nat.mul(times_over(fewer, Nat.div(base, 2n), sent, divisor), 2n),
        Nat.div(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor))

def bump(up: Bool) -> Nat:
  match up:
    case True{}:
      1n
    case False{}:
      0n

def interest_div(+st: Nat, +k: Nat, +p: Nat, +g: Nat) -> Nat:
  Nat.add(times_over(st, p, Nat.mul(2n, g), Nat.add(k, k)), bump(Nat.is_le(k, left_over(st, p, Nat.mul(2n, g), Nat.add(k, k)))))

def interest(+cf: Cfg, +p: Nat, +g: Nat) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      interest_div(steps, 1n+kp, p, g)

# The payment, 5.4.10R(4) and (5), option 3
# -----------------------------------------

def spill(fuel: Nat, +c: Nat, +b: Nat) -> +List<Nat>:
  match fuel:
    case 0n:
      Nil{}
    case 1n+f:
      match c:
        case 0n:
          Nil{}
        case 1n+cp:
          Nat.mod(c, b) <> spill(f, Nat.div(c, b), b)

def muladd(a: +List<Nat>, +m: Nat, e: +List<Nat>, +c: Nat, +b: Nat) -> +List<Nat>:
  match a:
    case Nil{}:
      match e:
        case Nil{}:
          spill(c, c, b)
        case y <> ys:
          +t = Nat.add(y, c)
          Nat.mod(t, b) <> muladd(Nil{}, m, ys, Nat.div(t, b), b)
    case x <> xs:
      match e:
        case Nil{}:
          +t = Nat.add(Nat.mul(x, m), c)
          Nat.mod(t, b) <> muladd(xs, m, Nil{}, Nat.div(t, b), b)
        case y <> ys:
          +t = Nat.add(Nat.add(Nat.mul(x, m), y), c)
          Nat.mod(t, b) <> muladd(xs, m, ys, Nat.div(t, b), b)

def fin(t: Cmp, x: Nat, y: Nat) -> Cmp:
  match t:
    case LT{}:
      LT{}
    case EQ{}:
      Nat.cmp(x, y)
    case GT{}:
      GT{}

def cmp(+a: +List<Nat>, +b: +List<Nat>) -> Cmp:
  match a:
    case Nil{}:
      match b:
        case Nil{}:
          EQ{}
        case y <> ys:
          fin(cmp(Nil{}, ys), 0n, y)
    case x <> xs:
      match b:
        case Nil{}:
          fin(cmp(xs, Nil{}), x, 0n)
        case y <> ys:
          fin(cmp(xs, ys), x, y)

def no_more(a: +List<Nat>, b: +List<Nat>) -> Bool:
  Cmp.is_le(cmp(a, b))

type Pw is Data:
  Pw{power: +List<Nat>, sum: +List<Nat>}

def powers_step(pw: Pw, +q: Nat, +d: Nat, +b: Nat) -> Pw:
  match pw:
    case Pw{+power, sum}:
      Pw{muladd(power, q, Nil{}, 0n, b), muladd(sum, d, power, 0n, b)}

def powers(n: Nat, +q: Nat, +d: Nat, +b: Nat) -> Pw:
  match n:
    case 0n:
      Pw{1n <> Nil{}, Nil{}}
    case 1n+j:
      powers_step(powers(j, q, d, b), q, d, b)

def pow2(+k: Nat) -> Nat:
  match k:
    case 0n:
      1n
    case 1n+j:
      Nat.mul(2n, pow2(j))

def pick(up: Bool, +m0: Nat, m1: Nat) -> Nat:
  match up:
    case True{}:
      m1
    case False{}:
      m0

def next_m(+m: Nat, +j: Nat, +s: +List<Nat>, +n: +List<Nat>, +b: Nat) -> Nat:
  pick(no_more(muladd(s, Nat.mul(2n, Nat.add(m, pow2(j))), Nil{}, 0n, b), n), m, Nat.add(m, pow2(j)))

def quotient(+k: Nat, +m: Nat, +s: +List<Nat>, +n: +List<Nat>, +b: Nat) -> Nat:
  match k:
    case 0n:
      m
    case 1n+j:
      quotient(j, next_m(m, j, s, n, b), s, n, b)

def payment_from(+bits: Nat, +p: Nat, power: +List<Nat>, +s: +List<Nat>, +b: Nat) -> Nat:
  quotient(bits, 0n, s, muladd(power, Nat.mul(2n, p), s, 0n, b), b)

def payment_of(+bits: Nat, p: Nat, pw: Pw, +d: Nat, +b: Nat) -> Nat:
  match pw:
    case Pw{+power, sum}:
      payment_from(bits, p, power, muladd(sum, d, Nil{}, 0n, b), b)

def payment(+cf: Cfg, p: Nat, +x: Nat, n: Nat) -> Nat:
  match cf:
    case Cfg{steps, kp, +d, +b, bits}:
      payment_of(bits, p, powers(n, Nat.add(d, x), d, b), d, b)

# The adjustments, 5.4.9R to 5.4.14R
# -----------------------------------

def window(lo: Bool, hi: Bool, v: Nat) -> Opt:
  match lo:
    case False{}:
      Nope{}
    case True{}:
      match hi:
        case False{}:
          Nope{}
        case True{}:
          Has{v}

def table11(+year: Nat) -> Opt:
  window(Nat.is_le(2017n, year), Nat.is_le(year, 2020n), at(Nat.sub(year, 2017n), 758n <> 807n <> 852n <> 889n <> Nil{}, 0n))

def mult_flat(by_year: Bool, v: Nat) -> Opt:
  match by_year:
    case False{}:
      Has{v}
    case True{}:
      Nope{}

def mult(scope: Scheme, by_year: Bool, year: Nat) -> Opt:
  match scope:
    case Outside{}:
      mult_flat(by_year, 830n)
    case Conred5{}:
      match by_year:
        case False{}:
          Has{830n}
        case True{}:
          table11(year)
    case Conred6{}:
      mult_flat(by_year, 790n)

def adjusted(dca: Dca, apr: Nat, m: Nat) -> Nat:
  match dca:
    case NoDca{}:
      Nat.mul(apr, m)
    case HasDca{rate, lowest}:
      Nat.max(Nat.mul(apr, m), Nat.mul(1000n, lowest))

# The figures of the hybrid remedy
# --------------------------------

type Hy is Data:
  HyNone{}
  HyMin{}
  HyNo11{}
  HyFig{a: Nat, b: Nat, d: Nat, h: Nat, cap1: Nat, cap2: Nat, cap3: Opt, fig: Nat}

def cap3_from(cf: Cfg, +x: Nat, g_ac: Nat) -> Opt:
  Has{Nat.add(x, interest(cf, x, g_ac))}

def cap3_of(cf: Cfg, paid: Opt, tac: Nat, g_ac: Nat) -> Opt:
  match paid:
    case Nope{}:
      Nope{}
    case Has{t}:
      cap3_from(cf, Nat.sub(t, tac), g_ac)

def crr_from(+comm: Nat, i: Nat) -> Nat:
  Nat.add(comm, i)

def crr_amount(cf: Cfg, +comm: Nat, g_ac: Nat) -> Nat:
  crr_from(comm, interest(cf, comm, g_ac))

def lessen(m: Nat, cap3: Opt) -> Nat:
  match cap3:
    case Nope{}:
      m
    case Has{x}:
      Nat.min(m, x)

def shortfall_from(n: Nat, diff: Nat, i: Nat) -> Nat:
  Nat.add(Nat.mul(n, diff), i)

def shortfall(cf: Cfg, n: Nat, +diff: Nat, g_all: Nat) -> Nat:
  shortfall_from(n, diff, interest(cf, diff, g_all))

def figures_final(a: Nat, b: Nat, d: Nat, +h: Nat, +cap1: Nat, +cap2: Nat, +cap3: Opt) -> Hy:
  HyFig{a, b, d, h, cap1, cap2, cap3, lessen(Nat.min(h, Nat.min(cap1, cap2)), cap3)}

def figures_from(a: Nat, b: Nat, +d: Nat, +cap2: Nat, +c: Nat, cap3: Opt) -> Hy:
  figures_final(a, b, d, Nat.div(Nat.add(Nat.add(c, d), 1n), 2n), Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n), cap2, cap3)

def figures(+cf: Cfg, +a: Nat, +b: Nat, +e: Nat, +n: Nat, +c: Nat, +g_all: Nat, cap3: Opt) -> Hy:
  figures_from(a, b, shortfall(cf, n, Nat.sub(a, b), g_all), shortfall(cf, n, Nat.sub(a, e), g_all), c, cap3)

def hybrid(+cf: Cfg, minimal: Bool, mo: Opt, +scope: Scheme, +year: Nat, +dca: Dca, +apr: Nat, +p: Nat, +n: Nat, +c: Nat, +g_all: Nat, cap3: Opt) -> Hy:
  match minimal:
    case True{}:
      HyMin{}
    case False{}:
      match mo:
        case Nope{}:
          HyNo11{}
        case Has{m}:
          figures(cf, payment(cf, p, Nat.mul(apr, 1000n), n), payment(cf, p, adjusted(dca, apr, m), n), payment(cf, p, Nat.mul(p5(scope, year), 1000n), n), n, c, g_all, cap3)

# The answer
# ----------

type Why is Data:
  Scheme1{}
  Liability{}
  RedressRules{}
  Table11{}

type Res is Data:
  Pay{pence: Nat}
  NoFig{why: Why}

type Nc is Data:
  NcNone{}
  NcOutside{}
  NcNoCommission{}
  NcAboveLimit{}
  NcNotRegulated{}

type Ans is Data:
  Ans{scope: Scheme, scase: Bool, nc: Nc, info: Info, remedy: Remedy, c: Opt, hy: Hy, res: Res}

def nc_from(not_reg: Bool, no_comm: Bool, over: Bool) -> Nc:
  match not_reg:
    case True{}:
      NcNotRegulated{}
    case False{}:
      match no_comm:
        case True{}:
          NcNoCommission{}
        case False{}:
          match over:
            case True{}:
              NcAboveLimit{}
            case False{}:
              NcNone{}

def nc_of(scope: Scheme, not_reg: Bool, no_comm: Bool, over: Bool) -> Nc:
  match scope:
    case Outside{}:
      NcOutside{}
    case Conred5{}:
      nc_from(not_reg, no_comm, over)
    case Conred6{}:
      nc_from(not_reg, no_comm, over)

def fig_of(hy: Hy) -> Nat:
  match hy:
    case HyNone{}:
      0n
    case HyMin{}:
      0n
    case HyNo11{}:
      0n
    case HyFig{a, b, d, h, cap1, cap2, cap3, fig}:
      fig

def res_of(a: Ans) -> Res:
  match a:
    case Ans{scope, scase, nc, info, remedy, c, hy, res}:
      res

def hy_result(hy: Hy) -> Res:
  match hy:
    case HyNone{}:
      Pay{0n}
    case HyMin{}:
      Pay{0n}
    case HyNo11{}:
      NoFig{Table11{}}
    case HyFig{a, b, d, h, cap1, cap2, cap3, fig}:
      Pay{fig}

def after_f(crr: Bool, +scope: Scheme, +info: Info, +c: Nat, +hy: Hy) -> Ans:
  match crr:
    case True{}:
      Ans{scope, True{}, NcNone{}, info, CommissionRepayment{}, Has{c}, HyNone{}, Pay{c}}
    case False{}:
      Ans{scope, True{}, NcNone{}, info, Hybrid{}, Has{c}, hy, hy_result(hy)}

# The facts and the readings
# --------------------------

def after_e(loss: Bool, scope: Scheme, redq: Bool, info: Info, crr: Bool, c: Nat, hy: Hy) -> Ans:
  match loss:
    case False{}:
      Ans{scope, True{}, NcNone{}, info, NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case True{}:
      match redq:
        case True{}:
          Ans{scope, True{}, NcNone{}, info, NoRemedy{}, Nope{}, HyNone{}, NoFig{RedressRules{}}}
        case False{}:
          after_f(crr, scope, info, c, hy)

def after_d(scope: Scheme, redq: Bool, +info: Info, crr: Bool, c: Nat, hy: Hy) -> Ans:
  match info:
    case Info{high, very, rel, und, unfair, loss}:
      after_e(loss, scope, redq, Info{high, very, rel, und, unfair, loss}, crr, c, hy)

def after_c(scope: Scheme, liabq: Bool, redq: Bool, info: Info, crr: Bool, c: Nat, hy: Hy) -> Ans:
  match liabq:
    case True{}:
      Ans{scope, True{}, NcNone{}, no_info(), NoRemedy{}, Nope{}, HyNone{}, NoFig{Liability{}}}
    case False{}:
      after_d(scope, redq, info, crr, c, hy)

def after_b(+scope: Scheme, +nc: Nc, liabq: Bool, redq: Bool, info: Info, crr: Bool, c: Nat, hy: Hy) -> Ans:
  match nc:
    case NcOutside{}:
      Ans{scope, False{}, nc, no_info(), NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case NcNoCommission{}:
      Ans{scope, False{}, nc, no_info(), NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case NcAboveLimit{}:
      Ans{scope, False{}, nc, no_info(), NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case NcNotRegulated{}:
      Ans{scope, False{}, nc, no_info(), NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case NcNone{}:
      after_c(scope, liabq, redq, info, crr, c, hy)

def core(+scope: Scheme, +nc: Nc, s1q: Bool, liabq: Bool, redq: Bool, +info: Info, +crr: Bool, +c: Nat, hy: Hy) -> Ans:
  match scope:
    case Outside{}:
      Ans{scope, False{}, nc, no_info(), NoRemedy{}, Nope{}, HyNone{}, Pay{0n}}
    case Conred6{}:
      match s1q:
        case True{}:
          Ans{scope, False{}, NcNone{}, no_info(), NoRemedy{}, Nope{}, HyNone{}, NoFig{Scheme1{}}}
        case False{}:
          after_b(scope, nc, liabq, redq, info, crr, c, hy)
    case Conred5{}:
      after_b(scope, nc, liabq, redq, info, crr, c, hy)

type Facts is Data:
  Facts{agree: Date, first: Date, n: Nat, credit: Nat, tcc: Nat, comm: Nat, apr: Nat, dca: Dca, tied: Bool, exc: Bool, adapted: Bool, d_dca: Bool, d_high: Bool, d_tied: Bool, unfair_rebut: Bool, rebut: Bool, paid: Opt, redress: Date}

type Readings is Data:
  Readings{s1q: Bool, liabq: Bool, redq: Bool, high55: Bool, every: Bool, by_year: Bool, eight: Bool}

def year_of(d: Date) -> Nat:
  match d:
    case Date{year, month, day}:
      year

def crr_flag(scope: Scheme, year: Nat, apr: Nat, every: Bool, und: Rel, very: Bool) -> Bool:
  repayment(every, und, very)

def assess_final(+cf: Cfg, +scope: Scheme, +agree: Date, first: Date, +n: Nat, +credit: Nat, tcc: Nat, +comm: Nat, +apr: Nat, +dca: Dca, paid: Opt, +redr: Date, s1q: Bool, liabq: Bool, redq: Bool, by_year: Bool, +tbl: +List<Nat>, nc: Nc, info: Info, crr: Bool, +g_ac: Nat) -> Ans:
  core(scope, nc, s1q, liabq, redq, info, crr, crr_amount(cf, comm, g_ac),
    hybrid(cf, minimal(scope, year_of(agree), apr), mult(scope, by_year, year_of(agree)), scope, year_of(agree), dca, apr, credit, n, crr_amount(cf, comm, g_ac), over_payments(n, tbl, first, redr), cap3_of(cf, paid, credit, g_ac)))

def assess_figures(+cf: Cfg, +scope: Scheme, +agree: Date, first: Date, +n: Nat, +credit: Nat, tcc: Nat, +comm: Nat, +apr: Nat, +dca: Dca, paid: Opt, +redr: Date, s1q: Bool, liabq: Bool, redq: Bool, by_year: Bool, +eight: Bool, nc: Nc, info: Info, crr: Bool) -> Ans:
  assess_final(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, table(eight), nc, info, crr, between(table(eight), agree, redr))

def assess_info(+cf: Cfg, +scope: Scheme, +agree: Date, first: Date, +n: Nat, +credit: Nat, tcc: Nat, +comm: Nat, +apr: Nat, +dca: Dca, paid: Opt, +redr: Date, s1q: Bool, liabq: Bool, redq: Bool, every: Bool, by_year: Bool, +eight: Bool, nc: Nc, +info: Info) -> Ans:
  match info:
    case Info{high, +very, rel, +und, unfair, loss}:
      assess_figures(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, by_year, eight, nc, Info{high, very, rel, und, unfair, loss}, crr_flag(scope, year_of(agree), apr, every, und, very))

def assess_with(+cf: Cfg, +scope: Scheme, +agree: Date, first: Date, +n: Nat, +credit: Nat, +tcc: Nat, +comm: Nat, +apr: Nat, +dca: Dca, tied: Bool, exc: Bool, +adapted: Bool, d_dca: Bool, d_high: Bool, d_tied: Bool, unfair_rebut: Bool, rebut: Bool, paid: Opt, +redr: Date, s1q: Bool, liabq: Bool, redq: Bool, +high55: Bool, every: Bool, by_year: Bool, +eight: Bool) -> Ans:
  assess_info(cf, scope, agree, first, n, credit, tcc, comm, apr, dca, paid, redr, s1q, liabq, redq, every, by_year, eight,
    nc_of(scope, not_regulated(scope, agree, credit), Nat.is_eq(comm, 0n), Bool.not(credit_ok(adapted, cap_of(scope, agree), credit))),
    info_of(high(high55, comm, tcc, credit), very_high(comm, tcc, credit), relevant(excluded(scope, comm, apr), high(high55, comm, tcc, credit), dca, tied, exc), d_dca, d_high, d_tied, unfair_rebut, rebut))

def assess_cf(+cf: Cfg, facts: Facts, rd: Readings) -> Ans:
  match facts:
    case Facts{+agree, +first, +n, +credit, +tcc, +comm, +apr, +dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, +paid, +redr}:
      match rd:
        case Readings{s1q, liabq, redq, +high55, every, +by_year, +eight}:
          assess_with(cf, scheme(agree), agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redr, s1q, liabq, redq, high55, every, by_year, eight)

def assess(facts: Facts, rd: Readings) -> Ans:
  assess_cf(cfg(), facts, rd)
