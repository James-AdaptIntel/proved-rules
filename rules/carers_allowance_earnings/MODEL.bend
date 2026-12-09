# Carer's Allowance: in which weeks is a carer treated as gainfully employed because of
# what they earned?
#
# The Social Security Benefit (Computation of Earnings) Regulations 1996 ("1996"),
# regulations 5 to 8, and the Social Security (Invalid Care Allowance) Regulations 1976
# ("1976"), regulation 8. README.md quotes the wording beside each part, lists what is left
# out and says which reading is taken. This is one condition of entitlement, not the whole
# of it, and not advice about anyone's claim.
#
# Money is in whole pence of net earnings. Time is in benefit weeks, numbered from 0, the
# week before the first week assessed. Nothing is rounded along the way: a weekly amount is
# kept as an exact fraction, and every comparison is cross-multiplied.

import Base

# Payments
# --------

# What a payment is paid in respect of. Days{n}, Month, ThreeMonths and Year are the cases
# of 1996 regulation 8(1). NoPeriod is a payment not "payable in respect of a period"
# (regulation 6(2)(b)); `limit` is the earnings limit used to spread it, and `least` is the
# fewest weeks it counts for: 0 reads the formula literally, 1 is the other reading.
type Period is Data:
  Days{days: Nat}
  Month{}
  ThreeMonths{}
  Year{}
  NoPeriod{limit: Nat, least: Nat}

# Regular: earnings normally derived from the employment, paid regularly. OneOff: earnings
# of another kind, such as "any bonus or commission" (regulation 9(1)(a)). Arrears: back pay
# paid beside the regular pay; it counts in its own weeks, neither capped by regulation 8(2)
# nor moved by regulation 6(3), as in the DWP guide's example (15757).
type Sort is Data:
  Regular{}
  OneOff{}
  Arrears{}

# One payment. due: the benefit week in which it is due to be paid, which is when it is
# treated as paid (regulation 7(b)). next: the benefit week in which the next regular
# payment from that source is due; not used for a payment with no period. source: a number
# naming the employer.
type Pay is Data:
  Pay{pence: Nat, due: Nat, next: Nat, source: Nat, kind: Sort, period: Period}

# A weekly amount: num / den pence.
type Amount is Data:
  Amount{num: Nat, den: Nat}

# The test
# --------

# "have exceeded" the limit. 1996 regulation 5 drops a fraction of a penny when that helps
# the claimant, so the figure exceeds the limit only when it reaches the next whole penny.
def over(limit: Nat, amount: Amount) -> Bool:
  match amount:
    case Amount{num, den}:
      Nat.is_le(Nat.mul(den, 1n+limit), num)

# Regulation 6(2): the weeks a payment counts for
# ------------------------------------------------

# How many whole (limit + 1p) there are in `pence`, "less any fraction". `room` is what the
# unit being filled still needs, less one.
def whole(pence: Nat, +limit: Nat, room: Nat) -> Nat:
  match pence room:
    case 0n _:
      0n
    case 1n+p 0n:
      1n+whole(p, limit, limit)
    case 1n+p 1n+r:
      whole(p, limit, r)

# 6(2)(a): from the week it is treated as paid to the week before the next one, and at
# least one week. 6(2)(b): pence / (limit + 1p) weeks.
def weeks_counted(period: Period, +pence: Nat, due: Nat, next: Nat) -> Nat:
  match period:
    case NoPeriod{+limit, least}:
      Nat.max(least, whole(pence, limit, limit))
    case Days{days}:
      Nat.max(1n, Nat.sub(next, due))
    case Month{}:
      Nat.max(1n, Nat.sub(next, due))
    case ThreeMonths{}:
      Nat.max(1n, Nat.sub(next, due))
    case Year{}:
      Nat.max(1n, Nat.sub(next, due))

# Regulation 8(1): the weekly amount
# ----------------------------------

def days_amount(is_a_week_or_less: Bool, pence: Nat, days: Nat) -> Amount:
  match is_a_week_or_less:
    case True{}:
      Amount{pence, 1n}
    case False{}:
      Amount{Nat.mul(7n, pence), days}

# `weeks` matters only to a payment with no period, which regulation 8(1) does not
# describe: it is spread evenly over those weeks, as in the DWP guide's example (15429).
def weekly(period: Period, pence: Nat, weeks: Nat) -> Amount:
  match period:
    case Days{+days}:
      days_amount(Nat.is_le(days, 7n), pence, days)
    case Month{}:
      Amount{Nat.mul(12n, pence), 52n}
    case ThreeMonths{}:
      Amount{Nat.mul(4n, pence), 52n}
    case Year{}:
      Amount{pence, 52n}
    case NoPeriod{limit, least}:
      Amount{pence, Nat.max(1n, weeks)}

def Pay.weeks(p: Pay) -> Nat:
  match p:
    case Pay{+pence, due, next, source, kind, period}:
      weeks_counted(period, pence, due, next)

def Pay.weekly(p: Pay) -> Amount:
  match p:
    case Pay{+pence, due, next, source, kind, +period}:
      weekly(period, pence, weeks_counted(period, pence, due, next))

# Regulation 6(3): different kinds from one source do not share weeks
# -------------------------------------------------------------------

def covers(+first: Nat, weeks: Nat, +week: Nat) -> Bool:
  Bool.and(Nat.is_le(first, week), Nat.is_lt(week, Nat.add(first, weeks)))

# The week after the regular payment's weeks, if this regular payment from `source` covers
# `week` and that is later than `so_far`; otherwise `so_far`.
def after_one(p: Pay, source: Nat, +week: Nat, +so_far: Nat) -> Nat:
  match p:
    case Pay{+pence, +due, +next, from, kind, +period}:
      match kind:
        case Regular{}:
          Bool.pick(Nat, Bool.and(Nat.is_eq(from, source), covers(due, weeks_counted(period, pence, due, next), week)),
            Nat.max(Nat.add(due, weeks_counted(period, pence, due, next)), so_far),
            so_far)
        case OneOff{}:
          so_far
        case Arrears{}:
          so_far

# Where a one-off payment due in `week` starts to count: after the regular pay it would
# overlap. Where more than one regular payment from the source covers that week, after the
# last of them to end. A regular payment that does not cover the week moves nothing.
def after_regular(pays: +List<Pay>, +source: Nat, +week: Nat) -> Nat:
  match pays:
    case Nil{}:
      week
    case p <> rest:
      after_one(p, source, week, after_regular(rest, source, week))

def Pay.first_week(p: Pay, pays: +List<Pay>) -> Nat:
  match p:
    case Pay{pence, due, next, source, kind, period}:
      match kind:
        case Regular{}:
          due
        case OneOff{}:
          after_regular(pays, source, due)
        case Arrears{}:
          due

# The calendar
# ------------

# What one payment puts in one week.
type Entry is Data:
  Entry{source: Nat, kind: Sort, amount: Amount}

def Pay.entry(+p: Pay) -> Entry:
  match p:
    case Pay{pence, due, next, source, kind, period}:
      Entry{source, kind, Pay.weekly(p)}

# Adds the entry to `weeks` cells, starting `first` cells along. Cells past the end of the
# calendar are not recorded.
def place(cells: +List<+List<Entry>>, first: Nat, weeks: Nat, +entry: Entry) -> +List<+List<Entry>>:
  match cells first weeks:
    case Nil{} _ _:
      Nil{}
    case c <> cs 1n+f n:
      c <> place(cs, f, n, entry)
    case c <> cs 0n 1n+n:
      List.append(&2, Entry, c, entry <> Nil{}) <> place(cs, 0n, n, entry)
    case c <> cs 0n 0n:
      c <> cs

# Payments are listed in the order they are treated as paid.
def calendar(pays: +List<Pay>, +every: +List<Pay>, cells: +List<+List<Entry>>) -> +List<+List<Entry>>:
  match pays:
    case Nil{}:
      cells
    case +p <> rest:
      calendar(rest, every, place(cells, Pay.first_week(p, every), Pay.weeks(p), Pay.entry(p)))

def blank(weeks: Nat) -> +List<+List<Entry>>:
  match weeks:
    case 0n:
      Nil{}
    case 1n+w:
      Nil{} <> blank(w)

# Regulation 8(2): two regular payments in one week
# --------------------------------------------------

def listed(+source: Nat, sources: +List<Nat>) -> Bool:
  match sources:
    case Nil{}:
      False{}
    case s <> rest:
      Bool.or(Nat.is_eq(source, s), listed(source, rest))

def keep(drop: Bool, amount: Amount, rest: +List<Amount>) -> +List<Amount>:
  match drop:
    case True{}:
      rest
    case False{}:
      amount <> rest

# "shall not exceed the weekly amount ... of the payment which ... is treated as paid
# first": a later regular payment from the same source adds nothing in that week.
def capped(entries: +List<Entry>, +taken: +List<Nat>) -> +List<Amount>:
  match entries:
    case Nil{}:
      Nil{}
    case Entry{+source, kind, amount} <> rest:
      match kind:
        case Regular{}:
          keep(listed(source, taken), amount, capped(rest, source <> taken))
        case OneOff{}:
          amount <> capped(rest, taken)
        case Arrears{}:
          amount <> capped(rest, taken)

# Adding weekly amounts
# ---------------------

# A number that divides both `a` and `b`: the greatest, found by dividing and keeping the
# remainder, a step at a time. If `steps` ran out it would answer 1, which divides
# everything; 100 steps are more than any two numbers this module can hold need.
def common(steps: Nat, +a: Nat, +b: Nat) -> Nat:
  match steps:
    case 0n:
      1n
    case 1n+fewer:
      match b:
        case 0n:
          a
        case 1n+less:
          common(fewer, 1n+less, Nat.mod(a, 1n+less))

# a/b + c/d over b * d / g, where g divides both b and d.
def add_over(+g: Nat, a: Nat, +b: Nat, c: Nat, +d: Nat) -> Amount:
  Amount{Nat.add(Nat.mul(a, Nat.div(d, g)), Nat.mul(c, Nat.div(b, g))), Nat.mul(b, Nat.div(d, g))}

# Where one denominator divides the other, the larger is kept. Otherwise the sum is put
# over the smallest number both divide, so that the figures stay as small as they can.
def add_by(second_fits: Bool, first_fits: Bool, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Amount:
  match second_fits first_fits:
    case True{} _:
      Amount{Nat.add(a, Nat.mul(c, Nat.div(b, d))), b}
    case False{} True{}:
      Amount{Nat.add(Nat.mul(a, Nat.div(d, b)), c), d}
    case False{} False{}:
      add_over(common(100n, b, d), a, b, c, d)

def Amount.add(x: Amount, y: Amount) -> Amount:
  match x y:
    case Amount{a, +b} Amount{c, +d}:
      add_by(Nat.is_eq(Nat.mod(b, d), 0n), Nat.is_eq(Nat.mod(d, b), 0n), a, b, c, d)

def total(amounts: +List<Amount>) -> Amount:
  match amounts:
    case Nil{}:
      Amount{0n, 1n}
    case a <> Nil{}:
      a
    case a <> b <> rest:
      Amount.add(a, total(b <> rest))

# Earnings from different sources add up, after regulation 8(2).
def week_amount(cell: +List<Entry>) -> Amount:
  total(capped(cell, Nil{}))

def week_amounts(cells: +List<+List<Entry>>) -> +List<Amount>:
  match cells:
    case Nil{}:
      Nil{}
    case c <> cs:
      week_amount(c) <> week_amounts(cs)

# The weekly earnings in weeks 0 to `weeks` - 1, before any averaging.
def earnings(+pays: +List<Pay>, weeks: Nat) -> +List<Amount>:
  week_amounts(calendar(pays, pays, blank(weeks)))

# Regulation 8(3): averaging
# --------------------------

# The decision-maker's findings of fact. not_every_week: "a claimant's regular pattern of
# work is such that he does not work every week". cycle: the length in weeks of a
# recognisable cycle of work, or 0 if there is none.
type Facts is Data:
  Facts{not_every_week: Bool, cycle: Nat}

# The decision-maker's choice, one piece at a time: average the `weeks` weeks from `first`,
# and use that figure for the `apply_weeks` weeks from `apply_first`. by_cycle says whether
# this is regulation 8(3)(a) (one complete cycle) or 8(3)(b) (any other period).
type Step is Data:
  Step{by_cycle: Bool, first: Nat, weeks: Nat, apply_first: Nat, apply_weeks: Nat}

def same(x: Amount, y: Amount) -> Bool:
  match x y:
    case Amount{a, b} Amount{c, d}:
      Nat.is_eq(Nat.mul(a, d), Nat.mul(c, b))

def changes(amounts: +List<Amount>) -> Nat:
  match amounts:
    case Nil{}:
      0n
    case a <> Nil{}:
      0n
    case a <> +b <> rest:
      Nat.add(Bool.pick(Nat, same(a, b), 0n, 1n), changes(b <> rest))

# "fluctuates and has changed more than once, or ... does not work every week"
def gateway(facts: Facts, amounts: +List<Amount>) -> Bool:
  match facts:
    case Facts{not_every_week, cycle}:
      Bool.or(not_every_week, Nat.is_le(2n, changes(amounts)))

# (a) needs a recognisable cycle and takes exactly one; (b) is "in any other case".
def permitted_step(+cycle: Nat, step: Step) -> Bool:
  match step:
    case Step{by_cycle, first, weeks, apply_first, apply_weeks}:
      match by_cycle:
        case True{}:
          Bool.and(Nat.is_le(1n, cycle), Nat.is_eq(weeks, cycle))
        case False{}:
          Nat.is_eq(cycle, 0n)

def permitted_steps(+cycle: Nat, steps: +List<Step>) -> Bool:
  match steps:
    case Nil{}:
      True{}
    case s <> rest:
      Bool.and(permitted_step(cycle, s), permitted_steps(cycle, rest))

# The weeks to be averaged must all be among the weeks given: `window` would otherwise take
# only the part it has, and part of a cycle is not "one complete cycle".
def within(step: Step, available: Nat) -> Bool:
  match step:
    case Step{by_cycle, first, weeks, apply_first, apply_weeks}:
      Nat.is_le(Nat.add(first, weeks), available)

def all_within(steps: +List<Step>, +available: Nat) -> Bool:
  match steps:
    case Nil{}:
      True{}
    case s <> rest:
      Bool.and(within(s, available), all_within(rest, available))

def permitted(facts: Facts, +steps: +List<Step>, +amounts: +List<Amount>) -> Bool:
  match facts:
    case Facts{not_every_week, +cycle}:
      Bool.and(gateway(Facts{not_every_week, cycle}, amounts),
        Bool.and(all_within(steps, List.length(&2, Amount, amounts)), permitted_steps(cycle, steps)))

# The amounts of the weeks to be averaged. Under (a), `drop` is true and the weeks marked
# as other absences are left out.
def window(amounts: +List<Amount>, absent: +List<Bool>, first: Nat, weeks: Nat, +drop: Bool) -> +List<Amount>:
  match amounts absent first weeks:
    case a <> more b <> others 1n+f n:
      window(more, others, f, n, drop)
    case a <> more b <> others 0n 1n+n:
      keep(Bool.and(drop, b), a, window(more, others, 0n, n, drop))
    case _ _ _ _:
      Nil{}

def divide(amount: Amount, by: Nat) -> Amount:
  match amount:
    case Amount{num, den}:
      Amount{num, Nat.mul(den, by)}

# Average weekly earnings over the weeks given.
def mean(+kept: +List<Amount>) -> Amount:
  divide(total(kept), List.length(&2, Amount, kept))

# Gives `weeks` weeks from `first` the same figure.
def overwrite(amounts: +List<Amount>, first: Nat, weeks: Nat, +value: Amount) -> +List<Amount>:
  match amounts first weeks:
    case Nil{} _ _:
      Nil{}
    case a <> more 1n+f n:
      a <> overwrite(more, f, n, value)
    case a <> more 0n 1n+n:
      value <> overwrite(more, 0n, n, value)
    case a <> more 0n 0n:
      a <> more

# With no week left to average, a step changes nothing.
def use(kept: +List<Amount>, apply_first: Nat, apply_weeks: Nat, current: +List<Amount>) -> +List<Amount>:
  match kept:
    case Nil{}:
      current
    case k <> rest:
      overwrite(current, apply_first, apply_weeks, mean(k <> rest))

def apply_step(step: Step, original: +List<Amount>, absent: +List<Bool>, current: +List<Amount>) -> +List<Amount>:
  match step:
    case Step{by_cycle, first, weeks, apply_first, apply_weeks}:
      use(window(original, absent, first, weeks, by_cycle), apply_first, apply_weeks, current)

# Every average is taken from the figures before averaging.
def apply_steps(steps: +List<Step>, +original: +List<Amount>, +absent: +List<Bool>, current: +List<Amount>) -> +List<Amount>:
  match steps:
    case Nil{}:
      current
    case s <> rest:
      apply_steps(rest, original, absent, apply_step(s, original, absent, current))

def averaged_if(allowed: Bool, steps: +List<Step>, +amounts: +List<Amount>, absent: +List<Bool>) -> +List<Amount>:
  match allowed:
    case True{}:
      apply_steps(steps, amounts, absent, amounts)
    case False{}:
      amounts

# A choice the regulation does not allow changes nothing.
def averaged(facts: Facts, +steps: +List<Step>, absent: +List<Bool>, +amounts: +List<Amount>) -> +List<Amount>:
  averaged_if(permitted(facts, steps, amounts), steps, amounts, absent)

# 1976 regulation 8: the following week
# --------------------------------------

# For each week from week 1: is the carer treated as gainfully employed in it? `limits`
# gives the limit applied to it; `amounts` and `disregarded` are about the week before.
# disregarded: a week whose earnings are ignored under 1976 regulation 8(2)(a).
def judge(limits: +List<Nat>, amounts: +List<Amount>, disregarded: +List<Bool>) -> +List<Bool>:
  match limits amounts disregarded:
    case l <> ls a <> more d <> ds:
      Bool.and(Bool.not(d), over(l, a)) <> judge(ls, more, ds)
    case _ _ _:
      Nil{}

# One limit for each week assessed. `absent` and `disregarded` have one entry for each week
# of earnings, from week 0, the same number as `limits`.
def treated_as_employed(+limits: +List<Nat>, disregarded: +List<Bool>, absent: +List<Bool>, facts: Facts, steps: +List<Step>, pays: +List<Pay>) -> +List<Bool>:
  judge(limits, averaged(facts, steps, absent, earnings(pays, List.length(&2, Nat, limits))), disregarded)

def count(answers: +List<Bool>) -> Nat:
  match answers:
    case Nil{}:
      0n
    case True{} <> rest:
      1n+count(rest)
    case False{} <> rest:
      count(rest)

# The allowance not payable at `rate` pence a week.
def allowance_lost(rate: Nat, answers: +List<Bool>) -> Nat:
  Nat.mul(count(answers), rate)

def Week.allowance(rate: Nat, is_over: Bool) -> Nat:
  match is_over:
    case True{}:
      0n
    case False{}:
      rate

# Earnings plus allowance where one week's pay is judged on its own.
def week_income(rate: Nat, limit: Nat, +pence: Nat) -> Nat:
  Nat.add(pence, Week.allowance(rate, over(limit, Amount{pence, 1n})))
