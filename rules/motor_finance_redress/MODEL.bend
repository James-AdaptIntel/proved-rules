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
# 29 June 2026, until further order or the final determination of four challenges (listed for
# hearing 16 February to 3 March 2027; on 15 December 2026 the FCA said it would no longer
# defend them); its list of retained rules keeps the definitions and scope (5.1) and parts of 5.2 (see README.md).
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

# Options 1 and 2, and early settlement
# =====================================
# Everything above answers from the facts alone (option 3, `assess`) and is unchanged. What
# follows takes a payment schedule and early settlements and ends in the same decision tree
# (`core`) and the same caps (`figures_from`). It has two layers:
#
#   the core    works D and cap 2 over a list of lines (date, paid, at the adjusted rate, at
#               the 5th percentile), whatever made them;
#   the builders make the lines: from the formula (option 3), from the contract (option 2),
#               from the contract and the actual payments (option 1), with early settlement.
#
# The wrapper calls `scheduled` and lays its answer out. It works out nothing.

def million() -> Nat:
  Nat.mul(1000n, 1000n)

def ten_million() -> Nat:
  Nat.mul(10n, million())

def billion() -> Nat:
  Nat.mul(1000n, million())

# A figure that can be below nothing, as two of which one is nothing.
type Signed is Data:
  Signed{up: Nat, down: Nat}

def signed(+x: Nat, +y: Nat) -> Signed:
  Signed{Nat.sub(x, y), Nat.sub(y, x)}

def signed_sub(a: Signed, b: Signed) -> Signed:
  match a:
    case Signed{au, ad}:
      match b:
        case Signed{bu, bd}:
          signed(Nat.add(au, bd), Nat.add(ad, bu))

# The core: interest kept exact over any number of lines, and rounded once
# -----------------------------------------------------------------------

# Whole units of the divisor, and what is left over.
type Carry is Data:
  Carry{whole: Nat, left: Nat}

# times_over and left_over in one walk of the binary digits.
type Qr is Data:
  Qr{quot: Nat, rem: Nat}

def next_digit(qr: Qr, +bit: Nat, +sent: Nat, +dv: Nat) -> Qr:
  match qr:
    case Qr{quot, rem}:
      +t = Nat.add(Nat.mul(rem, 2n), Nat.mul(bit, sent))
      Qr{Nat.add(Nat.mul(quot, 2n), Nat.div(t, dv)), Nat.mod(t, dv)}

def both(steps: Nat, +base: Nat, +sent: Nat, +dv: Nat) -> Qr:
  match steps:
    case 0n:
      Qr{Nat.div(Nat.mul(base, sent), dv), Nat.mod(Nat.mul(base, sent), dv)}
    case 1n+fewer:
      next_digit(both(fewer, Nat.div(base, 2n), sent, dv), Nat.mod(base, 2n), sent, dv)

def add_qr(c: Carry, qr: Qr, +dv: Nat) -> Carry:
  match c:
    case Carry{whole, left}:
      match qr:
        case Qr{quot, rem}:
          +t = Nat.add(left, rem)
          Carry{Nat.add(whole, Nat.add(quot, Nat.div(t, dv))), Nat.mod(t, dv)}

# Add the interest on p over g units: p x 2g divided by dv, twice the year constant.
def gather(+st: Nat, +dv: Nat, c: Carry, +p: Nat, +g: Nat) -> Carry:
  add_qr(c, both(st, p, Nat.mul(2n, g), dv), dv)

# What one payment is short by against another, below nothing: left out when such a
# differential counts as nothing.
def short(floor_nil: Bool, paid: Nat, other: Nat) -> Nat:
  match floor_nil:
    case True{}:
      0n
    case False{}:
      Nat.sub(other, paid)

# The differentials above and below nothing, and the exact interest on each.
type Tally is Data:
  Tally{up: Nat, down: Nat, int_up: Carry, int_down: Carry}

def nothing() -> Tally:
  Tally{0n, 0n, Carry{0n, 0n}, Carry{0n, 0n}}

def tally_add(+st: Nat, +dv: Nat, t: Tally, +up: Nat, +down: Nat, +g: Nat) -> Tally:
  match t:
    case Tally{tu, td, iu, id}:
      Tally{Nat.add(tu, up), Nat.add(td, down), gather(st, dv, iu, up, g), gather(st, dv, id, down, g)}

# One payment set against another, dated.
type Gap is Data:
  Gap{date: Date, paid: Nat, other: Nat}

def tally_of(+st: Nat, +dv: Nat, +tbl: +List<Nat>, +redr: Date, +floor_nil: Bool, gaps: +List<Gap>, t: Tally) -> Tally:
  match gaps:
    case Nil{}:
      t
    case gap <> rest:
      match gap:
        case Gap{date, +paid, +other}:
          tally_of(st, dv, tbl, redr, floor_nil, rest, tally_add(st, dv, t, Nat.sub(paid, other), short(floor_nil, paid, other), between(tbl, date, redr)))

# The interest above less the interest below, rounded half up once (floor of x + 1/2): k is
# the year constant, half of the divisor the remainders are in.
def round_pair(ge: Bool, +k: Nat, wu: Nat, +lu: Nat, +wd: Nat, +ld: Nat) -> Signed:
  match ge:
    case True{}:
      signed(Nat.add(wu, bump(Nat.is_le(k, Nat.sub(lu, ld)))), wd)
    case False{}:
      signed(Nat.add(wu, bump(Nat.is_le(Nat.sub(ld, lu), k))), Nat.add(wd, 1n))

def rounded_net(+k: Nat, up: Carry, down: Carry) -> Signed:
  match up:
    case Carry{wu, +lu}:
      match down:
        case Carry{wd, +ld}:
          round_pair(Nat.is_le(ld, lu), k, wu, lu, wd, ld)

def int_of(+k: Nat, t: Tally) -> Signed:
  match t:
    case Tally{up, down, iu, id}:
      rounded_net(k, iu, id)

def diff_of(t: Tally) -> Signed:
  match t:
    case Tally{up, down, iu, id}:
      signed(up, down)

# The differentials and their interest together, never below nothing.
def net_up(up: Nat, down: Nat, i: Signed) -> Nat:
  match i:
    case Signed{iu, id}:
      Nat.sub(Nat.add(up, iu), Nat.add(down, id))

def net_of(+k: Nat, t: Tally) -> Nat:
  match t:
    case Tally{up, down, iu, id}:
      net_up(up, down, rounded_net(k, iu, id))

# A line of a schedule: its day, what was paid, and the same payment at the market adjusted
# APR and at the 5th percentile APR.
type Line is Data:
  Line{date: Date, paid: Nat, adjusted: Nat, low: Nat}

def against_adjusted(lines: +List<Line>) -> +List<Gap>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{date, paid, adjusted, low}:
          Gap{date, paid, adjusted} <> against_adjusted(rest)

def against_low(lines: +List<Line>) -> +List<Gap>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{date, paid, adjusted, low}:
          Gap{date, paid, low} <> against_low(rest)

# One row of the working. A row's interest is the rounded running total after it less the
# rounded running total before it, so the rows add up to the totals.
type Fig is Data:
  Fig{date: Date, paid: Nat, adjusted: Nat, diff: Signed, interest: Signed, low: Nat, cap_diff: Signed, cap_interest: Signed}

def figs(+st: Nat, +k: Nat, +tbl: +List<Nat>, +redr: Date, +floor_nil: Bool, lines: +List<Line>, +ta: Tally, +tl: Tally) -> +List<Fig>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{+date, +paid, +adjusted, +low}:
          +na = tally_add(st, Nat.add(k, k), ta, Nat.sub(paid, adjusted), short(floor_nil, paid, adjusted), between(tbl, date, redr))
          +nl = tally_add(st, Nat.add(k, k), tl, Nat.sub(paid, low), short(floor_nil, paid, low), between(tbl, date, redr))
          Fig{date, paid, adjusted, signed(Nat.sub(paid, adjusted), short(floor_nil, paid, adjusted)), signed_sub(int_of(k, na), int_of(k, ta)), low, signed(Nat.sub(paid, low), short(floor_nil, paid, low)), signed_sub(int_of(k, nl), int_of(k, tl))} <> figs(st, k, tbl, redr, floor_nil, rest, na, nl)

# The contract, the payments and the settlements
# ----------------------------------------------

# What actually happened to an instalment. A missed one is a payment of nothing, dated the
# day it fell due.
type Paid is Data:
  Unpaid{}
  Paid{date: Date, pence: Nat}

# One instalment of the contract: when it falls due, how much, how much of that does not
# turn on the rate (a balloon, a fee), what was paid, and, for a rework the lender gives,
# the instalment at the adjusted rate and at the 5th percentile.
type Row is Data:
  Row{due: Date, pence: Nat, fixed: Nat, paid: Paid, given_b: Nat, given_e: Nat}

# A settlement: its day, whether it was in full, the sum actually paid if known, and the day
# that sum was paid. The day is the one regulations 5 and 6 give, and the balance is worked
# to it; interest on the money runs from the day it was paid.
type Settle is Data:
  Settle{date: Date, full: Bool, paid: Opt, paid_on: Date}

# The choices of `schedule_readings`, True being the second value of each, and the fee the
# customer paid at signing, which is in no instalment (nothing where there was none).
type Setting is Data:
  Setting{given: Bool, twelfth: Bool, part_alone: Bool, floor_nil: Bool, so_far: Bool, fee: Nat}

def fee_of(st: Setting) -> Nat:
  match st:
    case Setting{given, twelfth, part_alone, floor_nil, so_far, fee}:
      fee

def value_of(o: Opt) -> Nat:
  match o:
    case Nope{}:
      0n
    case Has{v}:
      v

def known(o: Opt) -> Bool:
  match o:
    case Nope{}:
      False{}
    case Has{v}:
      True{}

def was_paid(p: Paid) -> Bool:
  match p:
    case Unpaid{}:
      False{}
    case Paid{date, pence}:
      True{}

def paid_pence(p: Paid) -> Nat:
  match p:
    case Unpaid{}:
      0n
    case Paid{date, pence}:
      pence

def join(xs: +List<Line>, ys: +List<Line>) -> +List<Line>:
  match xs:
    case Nil{}:
      ys
    case x <> rest:
      x <> join(rest, ys)

def many(rows: +List<Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      1n+many(rest)

def keep_row(on: Bool, row: Row, rest: +List<Row>) -> +List<Row>:
  match on:
    case True{}:
      row <> rest
    case False{}:
      rest

# The instalments due on or before a day.
def up_to(+s: Date, rows: +List<Row>) -> +List<Row>:
  match rows:
    case Nil{}:
      Nil{}
    case row <> rest:
      match row:
        case Row{+due, pence, fixed, paid, gb, ge}:
          keep_row(no_later(due, s), Row{due, pence, fixed, paid, gb, ge}, up_to(s, rest))

# Option 3's instalments as rows: n level payments a month apart, with the formula's figures
# at the other two rates given.
def formula_rows(fuel: Nat, +k: Nat, +first: Date, +a: Nat, +b: Nat, +e: Nat) -> +List<Row>:
  match fuel:
    case 0n:
      Nil{}
    case 1n+f:
      Row{add_months(first, k), a, 0n, Unpaid{}, b, e} <> formula_rows(f, 1n+k, first, a, b, e)

# An instalment at another rate: the lender's figure, or the new level instalment (where
# this one has a part that turns on the rate) and the fixed part.
def reworked(given: Bool, +pence: Nat, +fixed: Nat, level: Nat, own: Nat) -> Nat:
  match given:
    case True{}:
      own
    case False{}:
      Nat.add(pick(Nat.is_lt(fixed, pence), 0n, level), fixed)

# Option 2 (and option 3): the contract's payment, on the day it falls due.
def contract_line(+given: Bool, row: Row, +rb: Nat, +re: Nat) -> Line:
  match row:
    case Row{due, +pence, +fixed, paid, gb, ge}:
      Line{due, pence, reworked(given, pence, fixed, rb, gb), reworked(given, pence, fixed, re, ge)}

# Option 1: what was paid, on the day it was paid; a payment still to come as the contract
# has it. The payment at the adjusted rate is never more than the payment made (5.4.12R(2)).
def actual_line(paid: Paid, due: Date, +pence: Nat, ab: Nat, ae: Nat) -> Line:
  match paid:
    case Unpaid{}:
      Line{due, pence, Nat.min(ab, pence), ae}
    case Paid{date, +got}:
      Line{date, got, Nat.min(ab, got), ae}

def option_line(actual: Bool, +given: Bool, row: Row, +rb: Nat, +re: Nat) -> Line:
  match actual:
    case False{}:
      contract_line(given, row, rb, re)
    case True{}:
      match row:
        case Row{due, +pence, +fixed, paid, gb, ge}:
          actual_line(paid, due, pence, reworked(given, pence, fixed, rb, gb), reworked(given, pence, fixed, re, ge))

def schedule_lines(+actual: Bool, +given: Bool, rows: +List<Row>, +rb: Nat, +re: Nat) -> +List<Line>:
  match rows:
    case Nil{}:
      Nil{}
    case row <> rest:
      option_line(actual, given, row, rb, re) <> schedule_lines(actual, given, rest, rb, re)

# A part settlement is a line of its own: the same sum at the other rates, or none.
def part_line(alone: Bool, date: Date, +sum: Nat) -> Line:
  match alone:
    case False{}:
      Line{date, sum, sum, sum}
    case True{}:
      Line{date, sum, 0n, 0n}

def keep_line(on: Bool, line: Line, rest: +List<Line>) -> +List<Line>:
  match on:
    case True{}:
      line <> rest
    case False{}:
      rest

# The part settlements dated before a day, as lines.
def parts_before(+d: Date, +alone: Bool, settles: +List<Settle>) -> +List<Line>:
  match settles:
    case Nil{}:
      Nil{}
    case settle <> rest:
      match settle:
        case Settle{+date, full, paid, paid_on}:
          keep_line(Bool.and(Bool.not(full), earlier(date, d)), part_line(alone, date, value_of(paid)), parts_before(d, alone, rest))

def keep_settle(on: Bool, settle: Settle, rest: +List<Settle>) -> +List<Settle>:
  match on:
    case True{}:
      settle <> rest
    case False{}:
      rest

def settles_from(+d: Date, settles: +List<Settle>) -> +List<Settle>:
  match settles:
    case Nil{}:
      Nil{}
    case settle <> rest:
      match settle:
        case Settle{+date, full, paid, paid_on}:
          keep_settle(Bool.not(earlier(date, d)), Settle{date, full, paid, paid_on}, settles_from(d, rest))

def all_parts(+alone: Bool, settles: +List<Settle>) -> +List<Line>:
  match settles:
    case Nil{}:
      Nil{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          keep_line(Bool.not(full), part_line(alone, date, value_of(paid)), all_parts(alone, rest))

def due_of(row: Row) -> Date:
  match row:
    case Row{due, pence, fixed, paid, gb, ge}:
      due

# The lines in instalment order, each part settlement before the first instalment due after
# it.
def merged(+actual: Bool, +given: Bool, +alone: Bool, rows: +List<Row>, +settles: +List<Settle>, +rb: Nat, +re: Nat) -> +List<Line>:
  match rows:
    case Nil{}:
      all_parts(alone, settles)
    case +row <> rest:
      join(parts_before(due_of(row), alone, settles),
        option_line(actual, given, row, rb, re) <> merged(actual, given, alone, rest, settles_from(due_of(row), settles), rb, re))

# Working a contract again, 5.4.11R(2)
# ------------------------------------
# The level instalment R at another rate x/d, the fixed parts held: R is the credit less the
# present value of the fixed parts, over the present value of one penny on each row that has
# a part turning on the rate. With q = d + x, over q^N: the powers q^N, d^k, and the two
# sums, built row by row.

type Bank is Data:
  Bank{power: +List<Nat>, dpow: +List<Nat>, ones: +List<Nat>, held: +List<Nat>}

def list_if(on: Bool, xs: +List<Nat>) -> +List<Nat>:
  match on:
    case True{}:
      xs
    case False{}:
      Nil{}

def bank_step(bk: Bank, +q: Nat, +d: Nat, +turns: Bool, +fixed: Nat, +b: Nat) -> Bank:
  match bk:
    case Bank{power, dpow, ones, held}:
      +next = muladd(dpow, d, Nil{}, 0n, b)
      Bank{muladd(power, q, Nil{}, 0n, b), next, muladd(ones, q, list_if(turns, next), 0n, b), muladd(held, q, muladd(next, fixed, Nil{}, 0n, b), 0n, b)}

def bank(rows: +List<Row>, bk: Bank, +q: Nat, +d: Nat, +b: Nat) -> Bank:
  match rows:
    case Nil{}:
      bk
    case row <> rest:
      match row:
        case Row{due, pence, +fixed, paid, gb, ge}:
          bank(rest, bank_step(bk, q, d, Nat.is_lt(fixed, pence), fixed, b), q, d, b)

# The time from the agreement to a day: whole months, then the days left over.
type Lead is Data:
  Lead{months: Nat, over: Nat}

def months_of(lead: Lead) -> Nat:
  match lead:
    case Lead{months, over}:
      months

def over_of(lead: Lead) -> Nat:
  match lead:
    case Lead{months, over}:
      over

# A first period of one or more months and no days over.
def whole_only(lead: Lead) -> Bool:
  match lead:
    case Lead{months, over}:
      Bool.and(Nat.is_eq(over, 0n), Nat.is_le(1n, months))

# The months gone before the step that reaches the first instalment: all but the last of a
# first period of whole months, and all of them where days are left over.
def empty_of(+lead: Lead) -> Nat:
  Nat.sub(months_of(lead), pick(whole_only(lead), 0n, 1n))

# `n` whole months with no instalment in them, then the first instalment reached by a step of
# fq/fd, and the rest a month of q/d apart.
def bank_empty(n: Nat, bk: Bank, +q: Nat, +d: Nat, +b: Nat) -> Bank:
  match n:
    case 0n:
      bk
    case 1n+j:
      bank_empty(j, bank_step(bk, q, d, False{}, 0n, b), q, d, b)

def bank_first(rows: +List<Row>, bk: Bank, +fq: Nat, +fd: Nat, +q: Nat, +d: Nat, +b: Nat) -> Bank:
  match rows:
    case Nil{}:
      bk
    case row <> rest:
      match row:
        case Row{due, pence, +fixed, paid, gb, ge}:
          bank(rest, bank_step(bk, fq, fd, Nat.is_lt(fixed, pence), fixed, b), q, d, b)

# The greatest m below 2^k with m x (2s) + f no more than n.
def next_over(+m: Nat, +j: Nat, +s: +List<Nat>, +f: +List<Nat>, +n: +List<Nat>, +b: Nat) -> Nat:
  pick(no_more(muladd(s, Nat.mul(2n, Nat.add(m, pow2(j))), f, 0n, b), n), m, Nat.add(m, pow2(j)))

def over_quotient(+k: Nat, +m: Nat, +s: +List<Nat>, +f: +List<Nat>, +n: +List<Nat>, +b: Nat) -> Nat:
  match k:
    case 0n:
      m
    case 1n+j:
      over_quotient(j, next_over(m, j, s, f, n, b), s, f, n, b)

# The same search, but none where the answer is 2 to the bits or more: it never stops short.
def search_if(too_big: Bool, +bits: Nat, +s: +List<Nat>, +f: +List<Nat>, +n: +List<Nat>, +b: Nat) -> Opt:
  match too_big:
    case True{}:
      Nope{}
    case False{}:
      Has{over_quotient(bits, 0n, s, f, n, b)}

def bounded(+s: +List<Nat>, +f: +List<Nat>, +n: +List<Nat>, +bits: Nat, +b: Nat) -> Opt:
  search_if(no_more(muladd(s, Nat.mul(2n, pow2(bits)), f, 0n, b), n), bits, s, f, n, b)

# (1 + x/d)^(12 x days/365), by the binomial theorem: the size of the last term, the common
# divisor k! x 365^k x d^k, and the terms added and taken away.
type Series is Data:
  Series{last: +List<Nat>, den: +List<Nat>, up: +List<Nat>, down: +List<Nat>}

def series_one() -> Series:
  Series{1n <> Nil{}, 1n <> Nil{}, 1n <> Nil{}, Nil{}}

# Term k is the one before it times x x a over d x m, with m = 365k.
def series_step(st: Series, +x: Nat, +d: Nat, +a: Nat, +m: Nat, +off: Bool, +b: Nat) -> Series:
  match st:
    case Series{last, den, up, down}:
      +next = muladd(muladd(last, x, Nil{}, 0n, b), a, Nil{}, 0n, b)
      Series{next, muladd(muladd(den, d, Nil{}, 0n, b), m, Nil{}, 0n, b), muladd(muladd(up, d, Nil{}, 0n, b), m, list_if(Bool.not(off), next), 0n, b), muladd(muladd(down, d, Nil{}, 0n, b), m, list_if(off, next), 0n, b)}

# The terms after the first power: for k = j + 1, a = 365j - 12 x days, and they are taken
# away and added in turn.
def series(fuel: Nat, +j: Nat, +off: Bool, st: Series, +x: Nat, +d: Nat, +p: Nat, +b: Nat) -> Series:
  match fuel:
    case 0n:
      st
    case 1n+f:
      series(f, 1n+j, Bool.not(off), series_step(st, x, d, Nat.sub(Nat.mul(j, 365n), p), Nat.mul(1n+j, 365n), off, b), x, d, p, b)

# What the terms come to, in parts of `unit`, cut down.
def series_close(st: Series, +unit: Nat, +bits: Nat, +b: Nat) -> Opt:
  match st:
    case Series{last, den, up, down}:
      bounded(den, muladd(down, Nat.mul(2n, unit), Nil{}, 0n, b), muladd(up, Nat.mul(2n, unit), Nil{}, 0n, b), bits, b)

# What a sum grows by over `over` days at x/d a month, a year being 365 days: twelve terms of
# the series, in parts of `unit`.
def day_factor(+x: Nat, +d: Nat, +over: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Nat:
  value_of(series_close(series(11n, 1n, True{}, series_step(series_one(), x, d, Nat.mul(12n, over), 365n, False{}, b), x, d, Nat.mul(12n, over), b), unit, bits, b))

# The step that reaches the first instalment, and its divisor: a month like any other where
# the first period is whole months, and the days left over where it is not.
def first_q(whole: Bool, +x: Nat, +d: Nat, +over: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Nat:
  match whole:
    case True{}:
      Nat.add(d, x)
    case False{}:
      day_factor(x, d, over, unit, bits, b)

def first_d(whole: Bool, +d: Nat, +unit: Nat) -> Nat:
  match whole:
    case True{}:
      d
    case False{}:
      unit

def level_if(held_fits: Bool, +bits: Nat, +p: Nat, +power: +List<Nat>, +ones: +List<Nat>, +held: +List<Nat>, +b: Nat) -> Opt:
  match held_fits:
    case False{}:
      Nope{}
    case True{}:
      bounded(ones, muladd(held, 2n, Nil{}, 0n, b), muladd(power, Nat.mul(2n, p), ones, 0n, b), bits, b)

# None where the fixed parts alone are worth more than the credit, or the instalment would be
# 2 to the 34 pence or more.
def level_from(bk: Bank, +bits: Nat, +p: Nat, +b: Nat) -> Opt:
  match bk:
    case Bank{+power, dpow, +ones, +held}:
      level_if(no_more(held, muladd(power, p, Nil{}, 0n, b)), bits, p, power, ones, held, b)

def level_at(+cf: Cfg, +p: Nat, +x: Nat, +d: Nat, +unit: Nat, +lead: Lead, rows: +List<Row>) -> Opt:
  match cf:
    case Cfg{steps, kp, dd, +b, +bits}:
      level_from(bank_first(rows, bank_empty(empty_of(lead), Bank{1n <> Nil{}, 1n <> Nil{}, Nil{}, Nil{}}, Nat.add(d, x), d, b), first_q(whole_only(lead), x, d, over_of(lead), unit, bits, b), first_d(whole_only(lead), d, unit), Nat.add(d, x), d, b), bits, p, b)

# The monthly rate equivalent to a yearly rate of x ten-millionths, in millionths to the
# nearest: the greatest i with (2 x 10^6 + 2i - 1)^12 x 10^7 no more than
# (10^7 + x) x (2 x 10^6)^12.
def pow_big(n: Nat, +q: Nat, +b: Nat) -> +List<Nat>:
  match n:
    case 0n:
      1n <> Nil{}
    case 1n+j:
      muladd(pow_big(j, q, b), q, Nil{}, 0n, b)

# The two units, a million and ten million, are passed in: a claim about the search then
# holds for whatever they are, and its proof never has to write them out.
def rate_fits(+i: Nat, +x: Nat, +m: Nat, +tm: Nat, +b: Nat) -> Bool:
  no_more(muladd(pow_big(12n, Nat.sub(Nat.add(Nat.mul(2n, m), Nat.mul(2n, i)), 1n), b), tm, Nil{}, 0n, b),
    muladd(pow_big(12n, Nat.mul(2n, m), b), Nat.add(tm, x), Nil{}, 0n, b))

def rate_search(+k: Nat, +i: Nat, +x: Nat, +m: Nat, +tm: Nat, +b: Nat) -> Nat:
  match k:
    case 0n:
      i
    case 1n+j:
      +up = Nat.add(i, pow2(j))
      rate_search(j, pick(rate_fits(up, x, m, tm, b), i, up), x, m, tm, b)

# The divisors of a month's rate: millionths for the equivalent, and the setup's divisor (a
# twelfth of ten-millionths). Both are read through the setup, so a proof about which is used
# need not expand them.
def month_of(cf: Cfg) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      million()

def twelfth_of(cf: Cfg) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      d

# The unit of the factors, and the setup's bits and base, read through the setup in the same way.
def unit_of(cf: Cfg) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      billion()

def bits_of(cf: Cfg) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      bits

def base_of(cf: Cfg) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      b

# The monthly rate equivalent to a yearly rate of x ten-millionths: the search above, to 17
# bits, past any APR the rule takes.
def rate_bits() -> Nat:
  17n

def monthly(cf: Cfg, +x: Nat) -> Nat:
  match cf:
    case Cfg{steps, kp, d, b, bits}:
      rate_search(rate_bits(), 0n, x, million(), ten_million(), b)

# The level instalment of a contract worked again at a yearly rate of x ten-millionths: at
# the monthly rate equivalent to it, or at a twelfth of it.
def level_rework(twelfth: Bool, +cf: Cfg, +p: Nat, +x: Nat, lead: Lead, rows: +List<Row>) -> Opt:
  match twelfth:
    case True{}:
      level_at(cf, p, x, twelfth_of(cf), unit_of(cf), lead, rows)
    case False{}:
      level_at(cf, p, monthly(cf, x), month_of(cf), unit_of(cf), lead, rows)

# Which contracts can be worked again: every part that turns on the rate the same, except
# that the last may be up to a pound away.
def has_turning(rows: +List<Row>) -> Bool:
  match rows:
    case Nil{}:
      False{}
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, gb, ge}:
          Bool.or(Nat.is_lt(fixed, pence), has_turning(rest))

def first_turning(rows: +List<Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case Row{due, +pence, +fixed, paid, gb, ge}:
          pick(Nat.is_lt(fixed, pence), first_turning(rest), Nat.sub(pence, fixed))

def near(+x: Nat, +y: Nat) -> Bool:
  Bool.and(Nat.is_le(Nat.sub(x, y), 100n), Nat.is_le(Nat.sub(y, x), 100n))

def level_here(turns: Bool, later: Bool, +part: Nat, +c: Nat, rest: Bool) -> Bool:
  match turns:
    case False{}:
      rest
    case True{}:
      match later:
        case True{}:
          Bool.and(Nat.is_eq(part, c), rest)
        case False{}:
          Bool.and(near(part, c), rest)

def level_ok(+c: Nat, rows: +List<Row>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case row <> +rest:
      match row:
        case Row{due, +pence, +fixed, paid, gb, ge}:
          level_here(Nat.is_lt(fixed, pence), has_turning(rest), Nat.sub(pence, fixed), c, level_ok(c, rest))

# Early settlement: regulation 4 of the Consumer Credit (Early Settlement) Regulations 2004
# ----------------------------------------------------------------------------------------

# The days from one day to a later one.
def days_from(steps: Nat, +y: Nat, os: Nat, +oe: Nat) -> Nat:
  match steps:
    case 0n:
      Nat.sub(oe, os)
    case 1n+k:
      Nat.add(Nat.sub(year_length(leap(y)), os), days_from(k, 1n+y, 0n, oe))

def days(+s: Date, +e: Date) -> Nat:
  match s:
    case Date{+ys, ms, ds}:
      match e:
        case Date{ye, me, de}:
          days_from(Nat.sub(ye, ys), ys, ordinal(s), ordinal(e))

# Where a day falls among the instalments: how many are due on or before it, the last of
# those dates (the day of the agreement if there is none) and the next.
type Spot is Data:
  Spot{before: Nat, from: Date, to: Date}

def spot_pick(past: Bool, further: Spot, here: Spot) -> Spot:
  match past:
    case True{}:
      further
    case False{}:
      here

def spot(rows: +List<Row>, +u: Date, +from: Date, +n: Nat) -> Spot:
  match rows:
    case Nil{}:
      Spot{n, from, from}
    case row <> rest:
      match row:
        case Row{+due, pence, fixed, paid, gb, ge}:
          spot_pick(no_later(due, u), spot(rest, u, due, 1n+n), Spot{n, from, due})

def spot_days(sp: Spot, u: Date) -> Nat:
  match sp:
    case Spot{before, from, to}:
      days(from, u)

def spot_length(sp: Spot) -> Nat:
  match sp:
    case Spot{before, from, to}:
      days(from, to)

def spot_before(sp: Spot) -> Nat:
  match sp:
    case Spot{before, from, to}:
      before

# (1 + i millionths)^(e / len) cut to nine decimal places: the greatest f with
# f^len x 10^(6e) no more than (10^6 + i)^e x 10^(9 len).
def times_big(n: Nat, +m: Nat, xs: +List<Nat>, +b: Nat) -> +List<Nat>:
  match n:
    case 0n:
      xs
    case 1n+j:
      times_big(j, m, muladd(xs, m, Nil{}, 0n, b), b)

def factor_fits(+f: Nat, +e: Nat, +len: Nat, +right: +List<Nat>, +m: Nat, +b: Nat) -> Bool:
  no_more(times_big(e, m, pow_big(len, f, b), b), right)

# `one` is the factor's unit, a thousand million, and `m` a million.
def factor_search(+k: Nat, +delta: Nat, +one: Nat, +e: Nat, +len: Nat, +right: +List<Nat>, +m: Nat, +b: Nat) -> Nat:
  match k:
    case 0n:
      Nat.add(one, delta)
    case 1n+j:
      +up = Nat.add(delta, pow2(j))
      factor_search(j, pick(factor_fits(Nat.add(one, up), e, len, right, m, b), delta, up), one, e, len, right, m, b)

# The bits a factor for part of a month is searched to, above one.
def part_bits() -> Nat:
  26n

def factor_if(none: Bool, +i: Nat, +e: Nat, +len: Nat, +b: Nat) -> Nat:
  match none:
    case True{}:
      billion()
    case False{}:
      factor_search(part_bits(), 0n, billion(), e, len, times_big(len, billion(), pow_big(e, Nat.add(million(), i), b), b), million(), b)

def part_factor(+i: Nat, +e: Nat, +len: Nat) -> Nat:
  factor_if(Nat.is_eq(e, 0n), i, e, len, base())

def paid_column(lines: +List<Line>) -> +List<Nat>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{date, paid, adjusted, low}:
          paid <> paid_column(rest)

def adjusted_column(lines: +List<Line>) -> +List<Nat>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{date, paid, adjusted, low}:
          adjusted <> adjusted_column(rest)

def low_column(lines: +List<Line>) -> +List<Nat>:
  match lines:
    case Nil{}:
      Nil{}
    case line <> rest:
      match line:
        case Line{date, paid, adjusted, low}:
          low <> low_column(rest)

# A part settlement in a balance: the instalments due before it, the sum, and the factor of
# the days of that month gone by then.
type Part is Data:
  Part{at: Nat, sum: Nat, factor: Nat}

# The calendar months from one date's month to a later one's.
def months_apart(a: Date, b: Date) -> Nat:
  match a:
    case Date{year_a, month_a, day_a}:
      match b:
        case Date{year_b, month_b, day_b}:
          Nat.sub(Nat.add(Nat.mul(Nat.sub(year_b, year_a), 12n), month_b), month_a)

# The most months of m or one fewer that are not past the day, and the days after them.
def lead_back(+agree: Date, +date: Date, +m: Nat) -> Lead:
  +k = pick(no_later(add_months(agree, m), date), Nat.sub(m, 1n), m)
  Lead{k, days(add_months(agree, k), date)}

def lead_of(+agree: Date, +date: Date) -> Lead:
  lead_back(agree, date, months_apart(agree, date))

# The first period of a schedule: from the agreement to the first row.
def lead_rows(agree: Date, rows: +List<Row>) -> Lead:
  match rows:
    case Nil{}:
      Lead{1n, 0n}
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, given_b, given_e}:
          lead_of(agree, due)

# Where a day falls for a balance: the steps gone before it, and the factor, in
# thousand-millionths, for the part of a step gone by.
type Place is Data:
  Place{steps: Nat, factor: Nat}

# A day before the first payment, `w` whole months and `over` days after the agreement. In one
# of the first period's whole months its part is its days over that month's days; after them,
# its days over 365.
def early_factor(in_month: Bool, +agree: Date, +w: Nat, +over: Nat, +i: Nat, +cf: Cfg) -> Nat:
  match in_month:
    case True{}:
      part_factor(i, over, days(add_months(agree, w), add_months(agree, 1n+w)))
    case False{}:
      day_factor(i, month_of(cf), over, unit_of(cf), bits_of(cf), base_of(cf))

def early_place(gone: Lead, +agree: Date, +months: Nat, +i: Nat, +cf: Cfg) -> Place:
  match gone:
    case Lead{+w, over}:
      Place{w, early_factor(Nat.is_lt(w, months), agree, w, over, i, cf)}

# From the first payment on, a day is after the empty months, the instalments due, and part of
# the way to the next.
def place_of(sp: Spot, +agree: Date, +date: Date, +lead: Lead, +i: Nat, +cf: Cfg) -> Place:
  match sp:
    case Spot{before, +from, to}:
      match before:
        case 0n:
          early_place(lead_of(agree, date), agree, months_of(lead), i, cf)
        case 1n+j:
          Place{Nat.add(empty_of(lead), 1n+j), part_factor(i, days(from, date), days(from, to))}

def part_at(pl: Place, sum: Nat) -> Part:
  match pl:
    case Place{steps, factor}:
      Part{steps, sum, factor}

def keep_part(full: Bool, part: Part, rest: +List<Part>) -> +List<Part>:
  match full:
    case True{}:
      rest
    case False{}:
      part <> rest

def parts_of(settles: +List<Settle>, +agree: Date, +rows: +List<Row>, +i: Nat, +cf: Cfg) -> +List<Part>:
  match settles:
    case Nil{}:
      Nil{}
    case settle <> rest:
      match settle:
        case Settle{+date, full, paid, paid_on}:
          keep_part(full, part_at(place_of(spot(rows, date, agree, 0n), agree, date, lead_rows(agree, rows), i, cf), value_of(paid)), parts_of(rest, agree, rows, i, cf))

# The credit grown and the sums repaid grown, over one denominator.
type Books is Data:
  Books{credit: +List<Nat>, paid: +List<Nat>, den: +List<Nat>}

# Take off a sum divided by its factor: the factor goes into the denominator, so nothing is
# rounded.
def book_part(on: Bool, bk: Books, +p: Nat, +f: Nat, +unit: Nat, +b: Nat) -> Books:
  match on:
    case False{}:
      bk
    case True{}:
      match bk:
        case Books{credit, paid, +den}:
          Books{muladd(credit, f, Nil{}, 0n, b), muladd(paid, f, muladd(muladd(den, p, Nil{}, 0n, b), unit, Nil{}, 0n, b), 0n, b), muladd(den, f, Nil{}, 0n, b)}

def book_parts(parts: +List<Part>, +k: Nat, bk: Books, +unit: Nat, +b: Nat) -> Books:
  match parts:
    case Nil{}:
      bk
    case part <> rest:
      match part:
        case Part{at, sum, factor}:
          book_parts(rest, k, book_part(Nat.is_eq(at, k), bk, sum, factor, unit, b), unit, b)

# One month at q/d, with the instalment h repaid at its end.
def book_month(bk: Books, +q: Nat, +d: Nat, +h: Nat, +b: Nat) -> Books:
  match bk:
    case Books{credit, paid, den}:
      +next = muladd(den, d, Nil{}, 0n, b)
      Books{muladd(credit, q, Nil{}, 0n, b), muladd(paid, q, muladd(next, h, Nil{}, 0n, b), 0n, b), next}

# The instalments after the first k, in order, each followed by the part sums of its month.
def books(amounts: +List<Nat>, +parts: +List<Part>, +k: Nat, bk: Books, +q: Nat, +d: Nat, +unit: Nat, +b: Nat) -> Books:
  match amounts:
    case Nil{}:
      bk
    case h <> rest:
      books(rest, parts, 1n+k, book_parts(parts, 1n+k, book_month(bk, q, d, h, b), unit, b), q, d, unit, b)

# `n` whole months with no instalment in them, then the first instalment reached by a step of
# fq/fd, and the rest a month of q/d apart.
def book_empty(n: Nat, +parts: +List<Part>, +k: Nat, bk: Books, +q: Nat, +d: Nat, +unit: Nat, +b: Nat) -> Books:
  match n:
    case 0n:
      bk
    case 1n+j:
      book_empty(j, parts, 1n+k, book_parts(parts, 1n+k, book_month(bk, q, d, 0n, b), unit, b), q, d, unit, b)

def books_first(amounts: +List<Nat>, +parts: +List<Part>, +k: Nat, bk: Books, +fq: Nat, +fd: Nat, +q: Nat, +d: Nat, +unit: Nat, +b: Nat) -> Books:
  match amounts:
    case Nil{}:
      bk
    case h <> rest:
      books(rest, parts, 1n+k, book_parts(parts, 1n+k, book_month(bk, fq, fd, h, b), unit, b), q, d, unit, b)

# What is owed, carried on by the factor f (in thousand-millionths) for the part month after
# the last instalment, rounded half up once and never below nothing.
def owed_close(bk: Books, +f: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Opt:
  match bk:
    case Books{credit, paid, den}:
      +s = muladd(den, unit, Nil{}, 0n, b)
      bounded(s, muladd(paid, Nat.mul(2n, f), Nil{}, 0n, b), muladd(credit, Nat.mul(2n, f), s, 0n, b), bits, b)

# What is owed on p pence after `empty` months, these instalments and part sums: the first
# instalment reached by a step of fq/fd and each later one by a month of q/d, with factors in
# parts of `unit`; a figure of 2 to the `bits` or more is not given.
def owed_in(+p: Nat, +q: Nat, +d: Nat, +empty: Nat, +fq: Nat, +fd: Nat, amounts: +List<Nat>, +parts: +List<Part>, +f: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Opt:
  owed_close(books_first(amounts, parts, empty, book_empty(empty, parts, 0n, book_parts(parts, 0n, Books{muladd(1n <> Nil{}, p, Nil{}, 0n, b), Nil{}, 1n <> Nil{}}, unit, b), q, d, unit, b), fq, fd, q, d, unit, b), f, unit, bits, b)

# The option and the settlements
# ------------------------------

def any_settle(settles: +List<Settle>) -> Bool:
  match settles:
    case Nil{}:
      False{}
    case settle <> rest:
      True{}

def any_part(settles: +List<Settle>) -> Bool:
  match settles:
    case Nil{}:
      False{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          Bool.or(Bool.not(full), any_part(rest))

def all_sums(settles: +List<Settle>) -> Bool:
  match settles:
    case Nil{}:
      True{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          Bool.and(known(paid), all_sums(rest))

def any_sum(settles: +List<Settle>) -> Bool:
  match settles:
    case Nil{}:
      False{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          Bool.or(known(paid), any_sum(rest))

def sums(settles: +List<Settle>) -> Nat:
  match settles:
    case Nil{}:
      0n
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          Nat.add(value_of(paid), sums(rest))

# The full settlement, if there is one.
type Full is Data:
  NoFull{}
  Full{date: Date, paid: Opt, paid_on: Date}

def full_pick(full: Bool, date: Date, paid: Opt, paid_on: Date, rest: Full) -> Full:
  match full:
    case True{}:
      Full{date, paid, paid_on}
    case False{}:
      rest

def full_of(settles: +List<Settle>) -> Full:
  match settles:
    case Nil{}:
      NoFull{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          full_pick(full, date, paid, paid_on, full_of(rest))

def is_full(f: Full) -> Bool:
  match f:
    case NoFull{}:
      False{}
    case Full{date, paid, paid_on}:
      True{}

def cut_off(f: Full, redr: Date) -> Date:
  match f:
    case NoFull{}:
      redr
    case Full{date, paid, paid_on}:
      date

# Whether every instalment due on or before a day has its actual payment.
def all_paid_to(+cut: Date, rows: +List<Row>) -> Bool:
  match rows:
    case Nil{}:
      True{}
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, gb, ge}:
          Bool.and(Bool.or(Bool.not(no_later(due, cut)), was_paid(paid)), all_paid_to(cut, rest))

def any_paid(rows: +List<Row>) -> Bool:
  match rows:
    case Nil{}:
      False{}
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, gb, ge}:
          Bool.or(was_paid(paid), any_paid(rest))

def paid_total(rows: +List<Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, gb, ge}:
          Nat.add(paid_pence(paid), paid_total(rest))

# The instalments not yet paid that fall due after the redress date.
def still_due(+redr: Date, rows: +List<Row>) -> Nat:
  match rows:
    case Nil{}:
      0n
    case row <> rest:
      match row:
        case Row{due, pence, fixed, paid, gb, ge}:
          Nat.add(pick(Bool.and(earlier(redr, due), Bool.not(was_paid(paid))), 0n, pence), still_due(redr, rest))

# 5.4.10R(2) to (4): option 1 where there was an early settlement and every actual payment is
# known; option 2 where the contract's payments are known; option 3 otherwise.
def option_pick(contract: Bool, actual: Bool) -> Nat:
  match contract:
    case False{}:
      3n
    case True{}:
      match actual:
        case True{}:
          1n
        case False{}:
          2n

def has_rows(rows: +List<Row>) -> Bool:
  match rows:
    case Nil{}:
      False{}
    case row <> rest:
      True{}

def option_of(+rows: +List<Row>, +settles: +List<Settle>, +redr: Date) -> Nat:
  option_pick(has_rows(rows), Bool.and(any_settle(settles), Bool.and(all_sums(settles), all_paid_to(cut_off(full_of(settles), redr), rows))))

# Putting a schedule together
# ---------------------------

# Why no answer is given.
type Bad is Data:
  BadNone{}
  BadPart{}
  BadUneven{}
  BadFixed{}
  BadPeriod{}
  BadBalance{}
  BadTotal{}

# The full settlement as worked: its day, the instalments before it, the three figures and
# the three monthly rates in millionths.
type Settled is Data:
  NoSettled{}
  Settled{date: Date, before: Nat, paid: Nat, adjusted: Nat, low: Nat, rate: Nat, adjusted_rate: Nat, low_rate: Nat}

# The working of a hybrid figure.
type Work is Data:
  NoWork{}
  Work{monthly: Opt, other: Opt, rows: +List<Fig>, diff: Signed, interest: Signed, cap_diff: Signed, cap_interest: Signed, adjusted_apr: Nat, low_apr: Nat, settled: Settled, counted: Opt}

type Got is Data:
  Got{bad: Bad, hy: Hy, work: Work}

def refused(bad: Bad) -> Got:
  Got{bad, HyNone{}, NoWork{}}

# What every later step needs: the arithmetic, the settings, whether the working is wanted,
# whether the actual payments are used (option 1), and the facts. xa and xb are the APR and
# the market adjusted APR in ten-millionths; low the 5th percentile in basis points.
type Ctx is Data:
  Ctx{cf: Cfg, st: Setting, show: Bool, actual: Bool, agree: Date, redr: Date, credit: Nat, c: Nat, g_ac: Nat, tbl: +List<Nat>, paid: Opt, xa: Nat, xb: Nat, low: Nat, settles: +List<Settle>}

# The rows to be worked, how the other two rates' instalments are come by, and the two
# monthly instalments the answer shows.
type Prep is Data:
  Prep{bad: Bad, rows: +List<Row>, given: Bool, rb: Nat, re: Nat, monthly: Opt, other: Opt}

def prep_bad(bad: Bad) -> Prep:
  Prep{bad, Nil{}, True{}, 0n, 0n, Nope{}, Nope{}}

def prep_levels(b: Opt, e: Opt, rows: +List<Row>, monthly: Nat) -> Prep:
  match b:
    case Nope{}:
      prep_bad(BadFixed{})
    case Has{+rb}:
      match e:
        case Nope{}:
          prep_bad(BadFixed{})
        case Has{re}:
          Prep{BadNone{}, rows, False{}, rb, re, Has{monthly}, Has{rb}}

def prep_even(ok: Bool, +cf: Cfg, +twelfth: Bool, +credit: Nat, +xb: Nat, +xe: Nat, +lead: Lead, +rows: +List<Row>) -> Prep:
  match ok:
    case False{}:
      prep_bad(BadUneven{})
    case True{}:
      prep_levels(level_rework(twelfth, cf, credit, xb, lead, rows), level_rework(twelfth, cf, credit, xe, lead, rows), rows, first_turning(rows))

def prep_rows(given: Bool, cf: Cfg, twelfth: Bool, credit: Nat, xb: Nat, xe: Nat, agree: Date, +rows: +List<Row>) -> Prep:
  match given:
    case True{}:
      Prep{BadNone{}, rows, True{}, 0n, 0n, Nope{}, Nope{}}
    case False{}:
      prep_even(Bool.and(has_turning(rows), level_ok(first_turning(rows), rows)), cf, twelfth, credit, xb, xe, lead_rows(agree, rows), rows)

# The lines, and the settlement if there is one.
type Made is Data:
  Made{bad: Bad, lines: +List<Line>, settled: Settled}

def made_bad(bad: Bad) -> Made:
  Made{bad, Nil{}, NoSettled{}}

# The 92 days apply between instalments: before the first one the time is counted from the
# agreement by months and days.
def period_ok(+sp: Spot) -> Bool:
  Bool.or(Nat.is_eq(spot_before(sp), 0n), Nat.is_le(spot_length(sp), 92n))

def parts_ok(settles: +List<Settle>, +agree: Date, +rows: +List<Row>) -> Bool:
  match settles:
    case Nil{}:
      True{}
    case settle <> rest:
      match settle:
        case Settle{date, full, paid, paid_on}:
          Bool.and(Bool.or(full, period_ok(spot(rows, date, agree, 0n))), parts_ok(rest, agree, rows))

def counted_parts(alone: Bool, settles: +List<Settle>, agree: Date, rows: +List<Row>, i: Nat, cf: Cfg) -> +List<Part>:
  match alone:
    case True{}:
      Nil{}
    case False{}:
      parts_of(settles, agree, rows, i, cf)

def balance_with(pl: Place, +lead: Lead, credit: Nat, +i: Nat, column: +List<Nat>, parts: +List<Part>, +month: Nat, +unit: Nat, +bits: Nat, +b: Nat) -> Opt:
  match pl:
    case Place{steps, factor}:
      owed_in(credit, Nat.add(month, i), month, Nat.min(steps, empty_of(lead)), first_q(whole_only(lead), i, month, over_of(lead), unit, bits, b), first_d(whole_only(lead), month, unit), column, parts, factor, unit, bits, b)

# The balance on a day placed by `sp`, over one side's instalments and the part settlements
# counted in it.
def balance_on(+cf: Cfg, alone: Bool, settles: +List<Settle>, +agree: Date, +rows: +List<Row>, credit: Nat, +i: Nat, column: +List<Nat>, sp: Spot, date: Date) -> Opt:
  balance_with(place_of(sp, agree, date, lead_rows(agree, rows), i, cf), lead_rows(agree, rows), credit, i, column, counted_parts(alone, settles, agree, rows, i, cf), month_of(cf), unit_of(cf), bits_of(cf), base_of(cf))

def apr_side(actual: Bool, cf: Cfg, settles: +List<Settle>, agree: Date, rows: +List<Row>, credit: Nat, i: Nat, column: +List<Nat>, sp: Spot, date: Date) -> Opt:
  match actual:
    case True{}:
      Has{0n}
    case False{}:
      balance_on(cf, True{}, settles, agree, rows, credit, i, column, sp, date)

def full_line(actual: Bool, date: Date, paid: Opt, a: Nat, b: Nat, e: Nat) -> Line:
  match actual:
    case True{}:
      +got = value_of(paid)
      Line{date, got, Nat.min(b, got), e}
    case False{}:
      Line{date, a, b, e}

# `day` is the settlement's own; the line is dated the day its money was paid.
def full_made(+line: Line, day: Date, body: +List<Line>, before: Nat, ia: Nat, ib: Nat, ie: Nat) -> Made:
  match line:
    case Line{date, paid, adjusted, low}:
      Made{BadNone{}, join(body, Line{date, paid, adjusted, low} <> Nil{}), Settled{day, before, paid, adjusted, low, ia, ib, ie}}

def full_sides(a: Opt, b: Opt, e: Opt, actual: Bool, date: Date, paid: Opt, day: Date, body: +List<Line>, before: Nat, ia: Nat, ib: Nat, ie: Nat) -> Made:
  match a:
    case Nope{}:
      made_bad(BadBalance{})
    case Has{av}:
      match b:
        case Nope{}:
          made_bad(BadBalance{})
        case Has{bv}:
          match e:
            case Nope{}:
              made_bad(BadBalance{})
            case Has{ev}:
              full_made(full_line(actual, date, paid, av, bv, ev), day, body, before, ia, ib, ie)

def full_worked(+cf: Cfg, +actual: Bool, +alone: Bool, +settles: +List<Settle>, +agree: Date, +rows: +List<Row>, +credit: Nat, +date: Date, paid: Opt, paid_on: Date, +history: +List<Line>, body: +List<Line>, before: Nat, +sp: Spot, +ia: Nat, +ib: Nat, +ie: Nat) -> Made:
  full_sides(
    apr_side(actual, cf, settles, agree, rows, credit, ia, paid_column(history), sp, date),
    balance_on(cf, alone, settles, agree, rows, credit, ib, adjusted_column(history), sp, date),
    balance_on(cf, alone, settles, agree, rows, credit, ie, low_column(history), sp, date),
    actual, paid_on, paid, date, body, before, ia, ib, ie)

def full_if(ok: Bool, +cf: Cfg, +sp: Spot, +actual: Bool, +given: Bool, +alone: Bool, +settles: +List<Settle>, +agree: Date, +rows: +List<Row>, +credit: Nat, +date: Date, paid: Opt, paid_on: Date, +rb: Nat, +re: Nat, xa: Nat, xb: Nat, low: Nat) -> Made:
  match ok:
    case False{}:
      made_bad(BadPeriod{})
    case True{}:
      full_worked(cf, actual, alone, settles, agree, rows, credit, date, paid, paid_on,
        schedule_lines(actual, given, up_to(date, rows), rb, re),
        merged(actual, given, alone, up_to(date, rows), settles, rb, re),
        spot_before(sp), sp, monthly(cf, xa), monthly(cf, xb), monthly(cf, Nat.mul(low, 1000n)))

def full_at(+sp: Spot, cf: Cfg, actual: Bool, given: Bool, +alone: Bool, +settles: +List<Settle>, +agree: Date, +rows: +List<Row>, credit: Nat, date: Date, paid: Opt, paid_on: Date, rb: Nat, re: Nat, xa: Nat, xb: Nat, low: Nat) -> Made:
  full_if(Bool.and(period_ok(sp), Bool.or(alone, parts_ok(settles, agree, rows))), cf, sp, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low)

def made_from(full: Full, cf: Cfg, actual: Bool, given: Bool, +alone: Bool, +settles: +List<Settle>, +agree: Date, +rows: +List<Row>, credit: Nat, rb: Nat, re: Nat, xa: Nat, xb: Nat, low: Nat) -> Made:
  match full:
    case NoFull{}:
      Made{BadNone{}, merged(actual, given, alone, rows, settles, rb, re), NoSettled{}}
    case Full{+date, paid, paid_on}:
      full_at(spot(rows, date, agree, 0n), cf, actual, given, alone, settles, agree, rows, credit, date, paid, paid_on, rb, re, xa, xb, low)

# Cap 3's total: the one given, as it is; with none, under option 1, the actual payments and,
# for an agreement still running, the instalments yet to fall due.
def counted_of(paid: Opt, actual: Bool, so_far: Bool, redr: Date, +rows: +List<Row>, +settles: +List<Settle>) -> Opt:
  match paid:
    case Has{t}:
      Has{t}
    case Nope{}:
      match actual:
        case False{}:
          Nope{}
        case True{}:
          Has{Nat.add(Nat.add(paid_total(rows), sums(settles)), pick(Bool.or(so_far, is_full(full_of(settles))), still_due(redr, rows), 0n))}

def plus_opt(more: Nat, o: Opt) -> Opt:
  match o:
    case Nope{}:
      Nope{}
    case Has{t}:
      Has{Nat.add(more, t)}

# A fee paid at signing is one of the actual payments: it goes into the total counted
# where no total is given. A total given is taken as it is.
def with_fee(actual: Bool, paid: Opt, fee: Nat, counted: Opt) -> Opt:
  match actual:
    case False{}:
      counted
    case True{}:
      match paid:
        case Has{t}:
          counted
        case Nope{}:
          plus_opt(fee, counted)

def total_short(paid: Opt, actual: Bool, paid_sum: Nat) -> Bool:
  match paid:
    case Nope{}:
      False{}
    case Has{t}:
      Bool.and(actual, Nat.is_lt(t, paid_sum))

def working_rows(show: Bool, st: Nat, k: Nat, tbl: +List<Nat>, redr: Date, floor_nil: Bool, lines: +List<Line>) -> +List<Fig>:
  match show:
    case False{}:
      Nil{}
    case True{}:
      figs(st, k, tbl, redr, floor_nil, lines, nothing(), nothing())

def tallied(+k: Nat, +ta: Tally, +tl: Tally, rows: +List<Fig>, +monthly: Opt, +other: Opt, c: Nat, cf: Cfg, +counted: Opt, credit: Nat, g_ac: Nat, xb: Nat, low: Nat, settled: Settled) -> Got:
  Got{BadNone{}, figures_from(value_of(monthly), value_of(other), net_of(k, ta), net_of(k, tl), c, cap3_of(cf, counted, credit, g_ac)),
    Work{monthly, other, rows, diff_of(ta), int_of(k, ta), diff_of(tl), int_of(k, tl), xb, low, settled, counted}}

def summed(short_total: Bool, +cf: Cfg, +floor_nil: Bool, show: Bool, +tbl: +List<Nat>, +redr: Date, +lines: +List<Line>, monthly: Opt, other: Opt, c: Nat, counted: Opt, credit: Nat, g_ac: Nat, xb: Nat, low: Nat, settled: Settled) -> Got:
  match short_total:
    case True{}:
      refused(BadTotal{})
    case False{}:
      match cf:
        case Cfg{+steps, +kp, d, b, bits}:
          tallied(1n+kp,
            tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, floor_nil, against_adjusted(lines), nothing()),
            tally_of(steps, Nat.add(1n+kp, 1n+kp), tbl, redr, floor_nil, against_low(lines), nothing()),
            working_rows(show, steps, 1n+kp, tbl, redr, floor_nil, lines),
            monthly, other, c, Cfg{steps, kp, d, b, bits}, counted, credit, g_ac, xb, low, settled)

def of_made(made: Made, ctx: Ctx, +rows: +List<Row>, monthly: Opt, other: Opt) -> Got:
  match made:
    case Made{bad, lines, settled}:
      match bad:
        case BadNone{}:
          match ctx:
            case Ctx{cf, st, show, +actual, agree, +redr, credit, c, g_ac, tbl, +paid, xa, xb, low, +settles}:
              match st:
                case Setting{given, twelfth, part_alone, floor_nil, so_far, +fee}:
                  summed(total_short(paid, actual, Nat.add(fee, Nat.add(paid_total(rows), sums(settles)))), cf, floor_nil, show, tbl, redr, lines, monthly, other, c,
                    with_fee(actual, paid, fee, counted_of(paid, actual, so_far, redr, rows, settles)), credit, g_ac, xb, low, settled)
        case BadPart{}:
          refused(BadPart{})
        case BadUneven{}:
          refused(BadUneven{})
        case BadFixed{}:
          refused(BadFixed{})
        case BadPeriod{}:
          refused(BadPeriod{})
        case BadBalance{}:
          refused(BadBalance{})
        case BadTotal{}:
          refused(BadTotal{})

def part_alone_of(st: Setting) -> Bool:
  match st:
    case Setting{given, twelfth, part_alone, floor_nil, so_far, fee}:
      part_alone

def made_of(+ctx: Ctx, given: Bool, +rows: +List<Row>, rb: Nat, re: Nat) -> Made:
  match ctx:
    case Ctx{cf, +st, show, actual, agree, redr, credit, c, g_ac, tbl, paid, xa, xb, low, +settles}:
      made_from(full_of(settles), cf, actual, given, part_alone_of(st), settles, agree, rows, Nat.sub(credit, fee_of(st)), rb, re, xa, xb, low)

def of_prep(prep: Prep, +ctx: Ctx) -> Got:
  match prep:
    case Prep{bad, +rows, given, rb, re, monthly, other}:
      match bad:
        case BadNone{}:
          of_made(made_of(ctx, given, rows, rb, re), ctx, rows, monthly, other)
        case BadPart{}:
          refused(BadPart{})
        case BadUneven{}:
          refused(BadUneven{})
        case BadFixed{}:
          refused(BadFixed{})
        case BadPeriod{}:
          refused(BadPeriod{})
        case BadBalance{}:
          refused(BadBalance{})
        case BadTotal{}:
          refused(BadTotal{})

# Option 3 takes the formula's three instalments as given; options 1 and 2 work the
# contract again, or take the lender's figures.
def prep_option(formula: Bool, cf: Cfg, st: Setting, +n: Nat, +first: Date, credit: Nat, xb: Nat, xe: Nat, agree: Date, rows: +List<Row>, +a: Nat, +b: Nat) -> Prep:
  match formula:
    case True{}:
      Prep{BadNone{}, formula_rows(n, 0n, first, a, b, payment(cf, credit, xe, n)), True{}, 0n, 0n, Has{a}, Has{b}}
    case False{}:
      match st:
        case Setting{given, twelfth, part_alone, floor_nil, so_far, fee}:
          prep_rows(given, cf, twelfth, Nat.sub(credit, fee), xb, xe, agree, rows)

def fig_a(hy: Hy) -> Nat:
  match hy:
    case HyNone{}:
      0n
    case HyMin{}:
      0n
    case HyNo11{}:
      0n
    case HyFig{a, b, d, h, cap1, cap2, cap3, fig}:
      a

def fig_b(hy: Hy) -> Nat:
  match hy:
    case HyNone{}:
      0n
    case HyMin{}:
      0n
    case HyNo11{}:
      0n
    case HyFig{a, b, d, h, cap1, cap2, cap3, fig}:
      b

def is_fig(hy: Hy) -> Bool:
  match hy:
    case HyNone{}:
      False{}
    case HyMin{}:
      False{}
    case HyNo11{}:
      False{}
    case HyFig{a, b, d, h, cap1, cap2, cap3, fig}:
      True{}

def hy_of(a: Ans) -> Hy:
  match a:
    case Ans{scope, scase, nc, info, remedy, c, hy, res}:
      hy

def c_of(a: Ans) -> Opt:
  match a:
    case Ans{scope, scase, nc, info, remedy, c, hy, res}:
      c

def market_rate(dca: Dca, apr: Nat, mo: Opt) -> Nat:
  adjusted(dca, apr, value_of(mo))

# The hybrid figures over the schedule, for an agreement whose option 3 figures are `old`.
def work_out(+cf: Cfg, facts: Facts, rd: Readings, +option: Nat, +rows: +List<Row>, settles: +List<Settle>, +st: Setting, show: Bool, +old: Hy, c: Opt) -> Got:
  match facts:
    case Facts{+agree, +first, +n, +credit, tcc, +comm, +apr, +dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, +redr}:
      match rd:
        case Readings{s1q, liabq, redq, high55, every, by_year, +eight}:
          +xb = market_rate(dca, apr, mult(scheme(agree), by_year, year_of(agree)))
          +low = p5(scheme(agree), year_of(agree))
          of_prep(
            prep_option(Nat.is_eq(option, 3n), cf, st, n, first, credit, xb, Nat.mul(low, 1000n), agree, rows, fig_a(old), fig_b(old)),
            Ctx{cf, st, show, Nat.is_eq(option, 1n), agree, redr, credit, value_of(c), between(table(eight), agree, redr), table(eight), paid, Nat.mul(apr, 1000n), xb, low, settles})

# The answer over a schedule
# --------------------------

# `assess`'s answer with the schedule's hybrid figures in it, why none is given if none is,
# the working, the commission's interest, which of the four figures the redress is (1 the
# formula, 2 to 4 the caps) and the facts given but not used.
type Out is Data:
  Out{ans: Ans, option: Nat, bad: Bad, work: Work, comm_interest: Opt, limit: Nat, actual_unused: Bool, settlement_unused: Bool}

def with_hy(a: Ans, +hy: Hy) -> Ans:
  match a:
    case Ans{scope, scase, nc, info, remedy, c, old, res}:
      Ans{scope, scase, nc, info, remedy, c, hy, hy_result(hy)}

def apply_if(wanted: Bool, ans: Ans, hy: Hy) -> Ans:
  match wanted:
    case False{}:
      ans
    case True{}:
      with_hy(ans, hy)

def comm_interest_of(c: Opt, comm: Nat) -> Opt:
  match c:
    case Nope{}:
      Nope{}
    case Has{v}:
      Has{Nat.sub(v, comm)}

def limit_pick(formula: Bool, first: Bool, second: Bool) -> Nat:
  match formula:
    case True{}:
      1n
    case False{}:
      match first:
        case True{}:
          2n
        case False{}:
          match second:
            case True{}:
              3n
            case False{}:
              4n

def limit_of(hy: Hy) -> Nat:
  match hy:
    case HyNone{}:
      0n
    case HyMin{}:
      0n
    case HyNo11{}:
      0n
    case HyFig{a, b, d, h, cap1, cap2, cap3, +fig}:
      limit_pick(Nat.is_eq(h, fig), Nat.is_eq(cap1, fig), Nat.is_eq(cap2, fig))

def comm_of(facts: Facts) -> Nat:
  match facts:
    case Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redress}:
      comm

def redress_of(facts: Facts) -> Date:
  match facts:
    case Facts{agree, first, n, credit, tcc, comm, apr, dca, tied, exc, adapted, d_dca, d_high, d_tied, unfair_rebut, rebut, paid, redress}:
      redress

def finished(got: Got, +wanted: Bool, bad_part: Bool, +ans: Ans, +option: Nat, +comm: Nat, +actual_unused: Bool, +settlement_unused: Bool) -> Out:
  match got:
    case Got{bad, +hy, work}:
      match bad_part:
        case True{}:
          Out{ans, option, BadPart{}, NoWork{}, comm_interest_of(c_of(ans), comm), 0n, actual_unused, settlement_unused}
        case False{}:
          Out{apply_if(wanted, ans, hy), option, bad, work, comm_interest_of(c_of(ans), comm), limit_of(hy_of(apply_if(wanted, ans, hy))), actual_unused, settlement_unused}

def got_if(wanted: Bool, cf: Cfg, facts: Facts, rd: Readings, option: Nat, rows: +List<Row>, settles: +List<Settle>, st: Setting, show: Bool, old: Hy, c: Opt) -> Got:
  match wanted:
    case False{}:
      Got{BadNone{}, HyNone{}, NoWork{}}
    case True{}:
      work_out(cf, facts, rd, option, rows, settles, st, show, old, c)

def over_schedule(+ans: Ans, cf: Cfg, +facts: Facts, rd: Readings, +option: Nat, +bad_part: Bool, +rows: +List<Row>, +settles: +List<Settle>, st: Setting, show: Bool) -> Out:
  +wanted = Bool.and(is_fig(hy_of(ans)), Bool.not(bad_part))
  finished(
    got_if(wanted, cf, facts, rd, option, rows, settles, st, show, hy_of(ans), c_of(ans)),
    wanted, bad_part, ans, option, comm_of(facts),
    Bool.and(Nat.is_eq(option, 2n), any_paid(rows)),
    Bool.and(Bool.not(Nat.is_eq(option, 1n)), any_sum(settles)))

def by_option(+option: Nat, ans: Ans, cf: Cfg, facts: Facts, rd: Readings, rows: +List<Row>, +settles: +List<Settle>, st: Setting, show: Bool) -> Out:
  over_schedule(ans, cf, facts, rd, option, Bool.and(any_part(settles), Bool.not(Nat.is_eq(option, 1n))), rows, settles, st, show)

def scheduled_cf(+cf: Cfg, +facts: Facts, +rd: Readings, +rows: +List<Row>, +settles: +List<Settle>, st: Setting, show: Bool) -> Out:
  by_option(option_of(rows, settles, redress_of(facts)), assess_cf(cf, facts, rd), cf, facts, rd, rows, settles, st, show)

def scheduled(facts: Facts, rd: Readings, rows: +List<Row>, settles: +List<Settle>, st: Setting, show: Bool) -> Out:
  scheduled_cf(cfg(), facts, rd, rows, settles, st, show)
