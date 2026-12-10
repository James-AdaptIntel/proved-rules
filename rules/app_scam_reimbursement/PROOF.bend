# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve; the arithmetic they need is in ../../base/NAT.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../../base/DATE.bend as D
import ../../base/NAT.bend as N
import ../../base/BOOL.bend as B

# Dates
# -----

def Laws.the_months_of_a_year_are_counted_in_order(year, month, gap):
  Equal.trans(Bool,
    Nat.is_lt(Nat.add(Nat.mul(year, 12n), month), Nat.add(Nat.mul(year, 12n), 1n+Nat.add(month, gap))),
    Nat.is_lt(month, 1n+Nat.add(month, gap)), True{},
    N.Nat.lt_cancel_add(Nat.mul(year, 12n), month, 1n+Nat.add(month, gap)),
    N.Nat.lt_succ_add(month, gap))

# Thirteen months into a year is not after the start of any month of a later year.
law a_later_year_starts_after_thirteen_months:
  for +year: Nat
  for +gap: Nat
  for +later_month: Nat
  {Nat.is_le(Nat.add(Nat.mul(year, 12n), 13n), Nat.add(Nat.mul(1n+Nat.add(year, gap), 12n), 1n+later_month)) == True{} : Bool}

def a_later_year_starts_after_thirteen_months(year, gap, later_month):
  %N.Nat.add_comm(13n, Nat.mul(year, 12n)) :
    {Nat.is_le(_, Nat.add(Nat.mul(1n+Nat.add(year, gap), 12n), 1n+later_month)) == True{} : Bool}
  %Equal.sym(Nat, Nat.add(Nat.mul(Nat.add(year, gap), 12n), 1n+later_month), 1n+Nat.add(Nat.mul(Nat.add(year, gap), 12n), later_month),
    N.Nat.add_succ_r(Nat.mul(Nat.add(year, gap), 12n), later_month)) :
    {Nat.is_le(Nat.add(13n, Nat.mul(year, 12n)), Nat.add(12n, _)) == True{} : Bool}
  %Equal.sym(Nat, Nat.mul(Nat.add(year, gap), 12n), Nat.add(Nat.mul(year, 12n), Nat.mul(gap, 12n)), N.Nat.mul_add_r(year, gap, 12n)) :
    {Nat.is_le(Nat.mul(year, 12n), Nat.add(_, later_month)) == True{} : Bool}
  N.Nat.le_add_right(Nat.mul(year, 12n), Nat.add(Nat.mul(year, 12n), Nat.mul(gap, 12n)), later_month,
    N.Nat.le_add_right(Nat.mul(year, 12n), Nat.mul(year, 12n), Nat.mul(gap, 12n), N.Nat.le_refl(Nat.mul(year, 12n))))

def Laws.every_month_of_an_earlier_year_is_counted_first(year, month, gap, later_month, h):
  N.Nat.lt_le_trans(
    Nat.add(Nat.mul(year, 12n), month),
    Nat.add(Nat.mul(year, 12n), 13n),
    Nat.add(Nat.mul(1n+Nat.add(year, gap), 12n), 1n+later_month),
    Equal.trans(Bool,
      Nat.is_lt(Nat.add(Nat.mul(year, 12n), month), Nat.add(Nat.mul(year, 12n), 13n)),
      Nat.is_lt(month, 13n), True{},
      N.Nat.lt_cancel_add(Nat.mul(year, 12n), month, 13n),
      Equal.trans(Bool, Nat.is_lt(month, 13n), Nat.is_le(1n+month, 13n), True{},
        Equal.sym(Bool, Nat.is_le(1n+month, 13n), Nat.is_lt(month, 13n), N.Nat.lt_is_succ_le(month, 13n)),
        h)),
    a_later_year_starts_after_thirteen_months(year, gap, later_month))

def Laws.thirteen_months_after_a_month_before_december(year, month, h):
  Equal.cong(Nat, Nat, x => Nat.add(12n, x), Nat.add(Nat.mul(year, 12n), 1n+month), 1n+Nat.add(Nat.mul(year, 12n), month),
    N.Nat.add_succ_r(Nat.mul(year, 12n), month))

def Laws.thirteen_months_after_december(year):
  %N.Nat.add_comm(1n, Nat.mul(year, 12n)) :
    {Nat.add(24n, _) == Nat.add(13n, Nat.add(Nat.mul(year, 12n), 12n)) : Nat}
  %N.Nat.add_comm(12n, Nat.mul(year, 12n)) :
    {Nat.add(24n, Nat.add(1n, Nat.mul(year, 12n))) == Nat.add(13n, _) : Nat}
  {==}

# The time limit
# --------------

def Laws.in_the_thirteenth_month_the_day_of_the_month_decides(reported_year, reported_month, reported_day, year, month, day, h):
  %Equal.sym(Nat, M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month)), h) :
    {Bool.or(Nat.is_lt(_, Nat.add(13n, M.months(year, month))), Bool.and(Nat.is_eq(_, Nat.add(13n, M.months(year, month))), Nat.is_le(reported_day, day))) == Nat.is_le(reported_day, day) : Bool}
  %Equal.sym(Bool, Nat.is_lt(Nat.add(13n, M.months(year, month)), Nat.add(13n, M.months(year, month))), False{}, N.Nat.lt_irrefl(Nat.add(13n, M.months(year, month)))) :
    {Bool.or(_, Bool.and(Nat.is_eq(Nat.add(13n, M.months(year, month)), Nat.add(13n, M.months(year, month))), Nat.is_le(reported_day, day))) == Nat.is_le(reported_day, day) : Bool}
  %Equal.sym(Bool, Nat.is_eq(Nat.add(13n, M.months(year, month)), Nat.add(13n, M.months(year, month))), True{}, N.Nat.is_eq_refl(Nat.add(13n, M.months(year, month)))) :
    {Bool.and(_, Nat.is_le(reported_day, day)) == Nat.is_le(reported_day, day) : Bool}
  {==}

def Laws.before_the_thirteenth_month_a_report_is_in_time(reported_year, reported_month, reported_day, year, month, day, h):
  %Equal.sym(Bool, Nat.is_lt(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))), True{}, h) :
    {Bool.or(_, Bool.and(Nat.is_eq(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))), Nat.is_le(reported_day, day))) == True{} : Bool}
  {==}

def Laws.after_the_thirteenth_month_a_report_is_late(reported_year, reported_month, reported_day, year, month, day, h):
  %Equal.sym(Bool, Nat.is_lt(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))), False{},
    N.Nat.le_gives_not_lt(Nat.add(13n, M.months(year, month)), M.months(reported_year, reported_month),
      N.Nat.lt_to_le(Nat.add(13n, M.months(year, month)), M.months(reported_year, reported_month), h))) :
    {Bool.or(_, Bool.and(Nat.is_eq(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))), Nat.is_le(reported_day, day))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(M.months(reported_year, reported_month), Nat.add(13n, M.months(year, month))), False{},
    N.Nat.lt_gives_not_eq(Nat.add(13n, M.months(year, month)), M.months(reported_year, reported_month), h)) :
    {Bool.and(_, Nat.is_le(reported_day, day)) == False{} : Bool}
  {==}

# Three months that are the same two by two are the same.
law the_same_month:
  for +m1: Nat
  for +m2: Nat
  for +m3: Nat
  for e12: {m1 == m2 : Nat}
  for e23: {m2 == m3 : Nat}
  {Nat.is_eq(m1, m3) == True{} : Bool}

def the_same_month(m1, m2, m3, e12, e23):
  %Equal.trans(Nat, m1, m2, m3, e12, e23) : {Nat.is_eq(m1, _) == True{} : Bool}
  N.Nat.is_eq_refl(m1)

# Not-after carries on: a day not after a second, itself not after a third, is not after
# the third. c1 says whether the first month is before the second, and c2
# whether the second is before the third.
law not_after_carries_on_either_way:
  for +c1: Bool
  for +c2: Bool
  for +m1: Nat
  for +d1: Nat
  for +m2: Nat
  for +d2: Nat
  for +m3: Nat
  for +d3: Nat
  for e1: {Nat.is_lt(m1, m2) == c1 : Bool}
  for e2: {Nat.is_lt(m2, m3) == c2 : Bool}
  for +h12: {Bool.or(c1, Bool.and(Nat.is_eq(m1, m2), Nat.is_le(d1, d2))) == True{} : Bool}
  for +h23: {Bool.or(c2, Bool.and(Nat.is_eq(m2, m3), Nat.is_le(d2, d3))) == True{} : Bool}
  {M.not_after(m1, d1, m3, d3) == True{} : Bool}

def not_after_carries_on_either_way(c1, c2, m1, d1, m2, d2, m3, d3, e1, e2, h12, h23):
  match c1:
    case True{}:
      match c2:
        case True{}:
          %Equal.sym(Bool, Nat.is_lt(m1, m3), True{}, N.Nat.lt_le_trans(m1, m2, m3, e1, N.Nat.lt_to_le(m2, m3, e2))) :
            {Bool.or(_, Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3))) == True{} : Bool}
          {==}
        case False{}:
          %N.Nat.is_eq_true(m2, m3, B.Bool.and_l(Nat.is_eq(m2, m3), Nat.is_le(d2, d3), h23)) :
            {Bool.or(Nat.is_lt(m1, _), Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3))) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(m1, m2), True{}, e1) :
            {Bool.or(_, Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3))) == True{} : Bool}
          {==}
    case False{}:
      match c2:
        case True{}:
          %Equal.sym(Nat, m1, m2, N.Nat.is_eq_true(m1, m2, B.Bool.and_l(Nat.is_eq(m1, m2), Nat.is_le(d1, d2), h12))) :
            {Bool.or(Nat.is_lt(_, m3), Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3))) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(m2, m3), True{}, e2) :
            {Bool.or(_, Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3))) == True{} : Bool}
          {==}
        case False{}:
          B.Bool.or_r(Nat.is_lt(m1, m3), Bool.and(Nat.is_eq(m1, m3), Nat.is_le(d1, d3)),
            B.Bool.and_true(Nat.is_eq(m1, m3), Nat.is_le(d1, d3),
              the_same_month(m1, m2, m3,
                N.Nat.is_eq_true(m1, m2, B.Bool.and_l(Nat.is_eq(m1, m2), Nat.is_le(d1, d2), h12)),
                N.Nat.is_eq_true(m2, m3, B.Bool.and_l(Nat.is_eq(m2, m3), Nat.is_le(d2, d3), h23))),
              N.Nat.le_trans(d1, d2, d3,
                B.Bool.and_r(Nat.is_eq(m1, m2), Nat.is_le(d1, d2), h12),
                B.Bool.and_r(Nat.is_eq(m2, m3), Nat.is_le(d2, d3), h23))))

law not_after_carries_on:
  for +m1: Nat
  for +d1: Nat
  for +m2: Nat
  for +d2: Nat
  for +m3: Nat
  for +d3: Nat
  for h12: {M.not_after(m1, d1, m2, d2) == True{} : Bool}
  for h23: {M.not_after(m2, d2, m3, d3) == True{} : Bool}
  {M.not_after(m1, d1, m3, d3) == True{} : Bool}

def not_after_carries_on(m1, d1, m2, d2, m3, d3, h12, h23):
  not_after_carries_on_either_way(Nat.is_lt(m1, m2), Nat.is_lt(m2, m3), m1, d1, m2, d2, m3, d3, {==}, {==}, h12, h23)

# Of two days, one is not after the other. c says whether the first month is before the
# second, and q whether the two months are the same.
law one_is_not_after_the_other_either_way:
  for +c: Bool
  for +q: Bool
  for +m1: Nat
  for +d1: Nat
  for +m2: Nat
  for +d2: Nat
  for ec: {Nat.is_lt(m1, m2) == c : Bool}
  for eq: {Nat.is_eq(m1, m2) == q : Bool}
  for h: {Bool.or(c, Bool.and(q, Nat.is_le(d1, d2))) == False{} : Bool}
  {M.not_after(m2, d2, m1, d1) == True{} : Bool}

def one_is_not_after_the_other_either_way(c, q, m1, d1, m2, d2, ec, eq, h):
  match c:
    case True{}:
      Empty.absurd({M.not_after(m2, d2, m1, d1) == True{} : Bool}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h)))
    case False{}:
      match q:
        case True{}:
          B.Bool.or_r(Nat.is_lt(m2, m1), Bool.and(Nat.is_eq(m2, m1), Nat.is_le(d2, d1)),
            B.Bool.and_true(Nat.is_eq(m2, m1), Nat.is_le(d2, d1),
              the_same_month(m2, m1, m1, Equal.sym(Nat, m1, m2, N.Nat.is_eq_true(m1, m2, eq)), {==}),
              N.Nat.lt_to_le(d2, d1, N.Nat.not_le_gives_lt(d2, d1, h))))
        case False{}:
          %Equal.sym(Bool, Nat.is_lt(m2, m1), True{},
            N.Nat.le_not_eq_gives_lt(m2, m1, N.Nat.not_lt_gives_le(m1, m2, ec), eq)) :
            {Bool.or(_, Bool.and(Nat.is_eq(m2, m1), Nat.is_le(d2, d1))) == True{} : Bool}
          {==}

law one_is_not_after_the_other:
  for +a: D.Date
  for +b: D.Date
  for h: {M.no_later(a, b) == False{} : Bool}
  {M.no_later(b, a) == True{} : Bool}

def one_is_not_after_the_other(a, b, h):
  match a:
    case D.Date{year_a, month_a, day_a}:
      match b:
        case D.Date{year_b, month_b, day_b}:
          one_is_not_after_the_other_either_way(
            Nat.is_lt(M.months(year_a, month_a), M.months(year_b, month_b)),
            Nat.is_eq(M.months(year_a, month_a), M.months(year_b, month_b)),
            M.months(year_a, month_a), day_a, M.months(year_b, month_b), day_b, {==}, {==}, h)

# A report within thirteen months of a day is within thirteen months of any later day.
law within_carries_to_a_later_day:
  for +r: D.Date
  for +a: D.Date
  for +b: D.Date
  for h1: {M.within(r, a) == True{} : Bool}
  for h2: {M.no_later(a, b) == True{} : Bool}
  {M.within(r, b) == True{} : Bool}

def within_carries_to_a_later_day(r, a, b, h1, h2):
  match r:
    case D.Date{year_r, month_r, day_r}:
      match a:
        case D.Date{year_a, month_a, day_a}:
          match b:
            case D.Date{year_b, month_b, day_b}:
              not_after_carries_on(M.months(year_r, month_r), day_r, Nat.add(13n, M.months(year_a, month_a)), day_a, Nat.add(13n, M.months(year_b, month_b)), day_b, h1, h2)

# So a report is within thirteen months of the later of two days exactly when it is within
# thirteen months of one of them. p and q stand for the answers for the first and second.
law within_the_later_when_the_second_is_later:
  for +p: Bool
  for +r: D.Date
  for +a: D.Date
  for +b: D.Date
  for e: {M.within(r, a) == p : Bool}
  for hab: {M.no_later(a, b) == True{} : Bool}
  {M.within(r, b) == Bool.or(p, M.within(r, b)) : Bool}

def within_the_later_when_the_second_is_later(p, r, a, b, e, hab):
  match p:
    case True{}:
      within_carries_to_a_later_day(r, a, b, e, hab)
    case False{}:
      {==}

law within_the_later_when_the_first_is_later:
  for +q: Bool
  for +r: D.Date
  for +a: D.Date
  for +b: D.Date
  for e: {M.within(r, b) == q : Bool}
  for hba: {M.no_later(b, a) == True{} : Bool}
  {M.within(r, a) == Bool.or(M.within(r, a), q) : Bool}

def within_the_later_when_the_first_is_later(q, r, a, b, e, hba):
  match q:
    case True{}:
      Equal.sym(Bool, Bool.or(M.within(r, a), True{}), M.within(r, a),
        Equal.trans(Bool, Bool.or(M.within(r, a), True{}), True{}, M.within(r, a),
          B.Bool.or_true_r(M.within(r, a)),
          Equal.sym(Bool, M.within(r, a), True{}, within_carries_to_a_later_day(r, b, a, e, hba))))
    case False{}:
      Equal.sym(Bool, Bool.or(M.within(r, a), False{}), M.within(r, a), B.Bool.or_false_r(M.within(r, a)))

law within_the_later_either_way:
  for +c: Bool
  for +r: D.Date
  for +a: D.Date
  for +b: D.Date
  for e: {M.no_later(a, b) == c : Bool}
  {M.within(r, M.the_later(c, a, b)) == Bool.or(M.within(r, a), M.within(r, b)) : Bool}

def within_the_later_either_way(c, r, a, b, e):
  match c:
    case True{}:
      within_the_later_when_the_second_is_later(M.within(r, a), r, a, b, {==}, e)
    case False{}:
      within_the_later_when_the_first_is_later(M.within(r, b), r, a, b, {==}, one_is_not_after_the_other(a, b, e))

law within_the_later:
  for +r: D.Date
  for +a: D.Date
  for +b: D.Date
  {M.within(r, M.later(a, b)) == Bool.or(M.within(r, a), M.within(r, b)) : Bool}

def within_the_later(r, a, b):
  within_the_later_either_way(M.no_later(a, b), r, a, b, {==})

# A report is within thirteen months of the final payment exactly when it is within
# thirteen months of the first day given or of one of the payments that follow.
law within_the_limit_of_the_last:
  for +reported: D.Date
  for +rest: +List<M.Payment>
  for +first: D.Date
  {M.within(reported, M.last_of(rest, first)) == Bool.or(M.within(reported, first), Laws.within_of_one(reported, rest)) : Bool}

def within_the_limit_of_the_last(reported, rest, first):
  match rest:
    case Nil{}:
      Equal.sym(Bool, Bool.or(M.within(reported, first), False{}), M.within(reported, first), B.Bool.or_false_r(M.within(reported, first)))
    case p <> more:
      Equal.trans(Bool,
        M.within(reported, M.later(first, M.last_of(more, M.made_on(p)))),
        Bool.or(M.within(reported, first), M.within(reported, M.last_of(more, M.made_on(p)))),
        Bool.or(M.within(reported, first), Bool.or(M.within(reported, M.made_on(p)), Laws.within_of_one(reported, more))),
        within_the_later(reported, first, M.last_of(more, M.made_on(p))),
        Equal.cong(Bool, Bool, x => Bool.or(M.within(reported, first), x),
          M.within(reported, M.last_of(more, M.made_on(p))),
          Bool.or(M.within(reported, M.made_on(p)), Laws.within_of_one(reported, more)),
          within_the_limit_of_the_last(reported, more, M.made_on(p))))

def Laws.time_runs_from_the_final_payment(reported, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      within_the_limit_of_the_last(reported, rest, M.made_on(p))

# The start
# ---------

def Laws.a_day_in_an_earlier_year_is_before_the_start(year, month, day, h):
  %Equal.sym(Bool, Nat.is_lt(year, 2024n), True{}, h) :
    {Bool.or(_, Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n), Bool.and(Nat.is_eq(month, 10n), Nat.is_lt(day, 7n))))) == True{} : Bool}
  {==}

def Laws.a_day_in_2024_before_october_is_before_the_start(month, day, h):
  %Equal.sym(Bool, Nat.is_lt(month, 10n), True{}, h) :
    {Bool.or(_, Bool.and(Nat.is_eq(month, 10n), Nat.is_lt(day, 7n))) == True{} : Bool}
  {==}

def Laws.a_day_in_october_2024_before_the_7th_is_before_the_start(day, h):
  h

def Laws.the_7th_of_october_2024_and_after_is_not_before_the_start(days_after_the_7th):
  match days_after_the_7th:
    case 0n:
      {==}
    case 1n+more:
      {==}

def Laws.a_day_later_in_2024_is_not_before_the_start(months_after_november, day):
  {==}

def Laws.a_day_in_a_later_year_is_not_before_the_start(years_after_2025, month, day):
  {==}

# The figures on file
# -------------------

def Laws.the_figures_on_file_cover_the_7th_of_october_2024_and_after(days_after_the_7th):
  match days_after_the_7th:
    case 0n:
      {==}
    case 1n+more:
      {==}

def Laws.the_figures_on_file_cover_any_day_of_november_or_december_2024(months_after_november, day):
  {==}

def Laws.the_figures_on_file_cover_any_day_of_a_later_year(years_after_2025, month, day):
  {==}

def Laws.no_figures_are_on_file_for_a_claim_reported_in_an_earlier_year(year, month, day, h):
  %Equal.sym(Bool, Nat.is_lt(2024n, year), False{}, N.Nat.le_gives_not_lt(year, 2024n, N.Nat.lt_to_le(year, 2024n, h))) :
    {Bool.or(_, Bool.and(Nat.is_eq(2024n, year), Bool.or(Nat.is_lt(10n, month), Bool.and(Nat.is_eq(10n, month), Nat.is_le(7n, day))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(2024n, year), False{}, N.Nat.lt_gives_not_eq(year, 2024n, h)) :
    {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(10n, month), Bool.and(Nat.is_eq(10n, month), Nat.is_le(7n, day))))) == False{} : Bool}
  {==}

def Laws.no_figures_are_on_file_for_a_claim_reported_in_2024_before_october(month, day, h):
  %Equal.sym(Bool, Nat.is_lt(10n, month), False{}, N.Nat.le_gives_not_lt(month, 10n, N.Nat.lt_to_le(month, 10n, h))) :
    {Bool.or(_, Bool.and(Nat.is_eq(10n, month), Nat.is_le(7n, day))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(10n, month), False{}, N.Nat.lt_gives_not_eq(month, 10n, h)) :
    {Bool.or(False{}, Bool.and(_, Nat.is_le(7n, day))) == False{} : Bool}
  {==}

def Laws.no_figures_are_on_file_for_a_claim_reported_in_october_2024_before_the_7th(day, h):
  %Equal.sym(Bool, Nat.is_le(7n, day), False{}, N.Nat.lt_gives_not_le(day, 7n, h)) :
    {_ == False{} : Bool}
  {==}

def Laws.the_figures_on_file_begin_on_the_7th_of_october_2024():
  {==}

def Laws.a_pound_is_a_hundred_pence():
  {==}

def Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h):
  %Equal.sym(Bool, M.figures_cover(reported), True{}, h) :
    {M.on_file_if(_, Nat.mul(85n, Nat.mul(M.a_thousand(), pound))) == Nat.mul(85n, Nat.mul(1000n, pound)) : Nat}
  {==}

def Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h):
  %Equal.sym(Bool, M.figures_cover(reported), True{}, h) :
    {M.on_file_if(_, Nat.mul(100n, pound)) == Nat.mul(100n, pound) : Nat}
  {==}

def Laws.a_maximum_given_is_the_maximum_used(reported, given, pound):
  {==}

def Laws.a_maximum_excess_given_is_the_maximum_excess_used(reported, given, pound):
  {==}

def Laws.a_figure_given_is_known_on_any_day(reported, given):
  {==}

def Laws.a_maximum_left_out_is_the_maximum_given_as_on_file(reported, pound, h):
  Equal.trans(Nat, M.maximum_used(reported, M.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
    M.maximum_used(reported, M.Given{Nat.mul(85n, Nat.mul(1000n, pound))}, pound),
    Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h),
    {==})

def Laws.a_maximum_excess_left_out_is_the_maximum_excess_given_as_on_file(reported, pound, h):
  Equal.trans(Nat, M.maximum_excess_used(reported, M.Omitted{}, pound), Nat.mul(100n, pound),
    M.maximum_excess_used(reported, M.Given{Nat.mul(100n, pound)}, pound),
    Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h),
    {==})

def Laws.with_the_figures_left_out_the_victim_is_paid_what_the_figures_on_file_give(reported, payments, chosen, pound, h):
  Equal.trans(Nat,
    M.to_victim(reported, payments, M.maximum_used(reported, M.Omitted{}, pound), M.maximum_excess_used(reported, M.Omitted{}, pound), chosen),
    M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), M.maximum_excess_used(reported, M.Omitted{}, pound), chosen),
    M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound), chosen),
    Equal.cong(Nat, Nat, x => M.to_victim(reported, payments, x, M.maximum_excess_used(reported, M.Omitted{}, pound), chosen),
      M.maximum_used(reported, M.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
      Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h)),
    Equal.cong(Nat, Nat, x => M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), x, chosen),
      M.maximum_excess_used(reported, M.Omitted{}, pound), Nat.mul(100n, pound),
      Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h)))

def Laws.with_the_figures_left_out_each_firm_owes_what_the_figures_on_file_give(reported, payments, pound, h):
  Equal.trans(+List<Nat>,
    M.firms_owe(reported, payments, M.maximum_used(reported, M.Omitted{}, pound), M.maximum_excess_used(reported, M.Omitted{}, pound)),
    M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), M.maximum_excess_used(reported, M.Omitted{}, pound)),
    M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound)),
    Equal.cong(Nat, +List<Nat>, x => M.firms_owe(reported, payments, x, M.maximum_excess_used(reported, M.Omitted{}, pound)),
      M.maximum_used(reported, M.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
      Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h)),
    Equal.cong(Nat, +List<Nat>, x => M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), x),
      M.maximum_excess_used(reported, M.Omitted{}, pound), Nat.mul(100n, pound),
      Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h)))

def Laws.a_figure_left_out_is_refused_where_none_is_on_file(reported, h):
  %Equal.sym(Bool, M.figures_cover(reported), False{}, h) :
    {M.known(M.Omitted{}, _) == False{} : Bool}
  {==}

def Laws.a_figure_left_out_is_refused_for_a_claim_reported_on_6_october_2024():
  {==}

def Laws.a_figure_left_out_is_used_for_a_claim_reported_on_7_october_2024():
  {==}

# Each payment
# ------------

def Laws.with_no_ground_found_a_payment_is_reimbursable(lifted, made, pence, firm, vulnerable, impact, affected, h):
  %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
  {==}

def Laws.gross_negligence_refuses_a_payment(timely, made, pence, firm, party, dishonest, dispute, unlawful, impact, affected):
  {==}

def Laws.but_not_a_payment_made_while_the_victim_was_vulnerable(lifted, made, pence, firm, negligent, impact, affected, h):
  match lifted:
    case True{}:
      match negligent:
        case True{}:
          %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
          {==}
        case False{}:
          %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
          {==}
    case False{}:
      match negligent:
        case True{}:
          %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
          {==}
        case False{}:
          %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
          {==}

def Laws.nor_any_payment_once_the_exception_is_lifted(made, pence, firm, negligent, vulnerable, impact, affected, h):
  match negligent:
    case True{}:
      %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, M.before_the_start(made), False{}, h) : {Bool.not(_) == True{} : Bool}
      {==}

def Laws.one_payment_made_while_vulnerable_with_material_impact_lifts_the_exception(before, made, pence, firm, negligent, party, dishonest, dispute, unlawful, affected, after):
  match before:
    case Nil{}:
      {==}
    case b <> more:
      B.Bool.or_r(M.lifts(b),
        M.lifted(Laws.followed(more, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, True{}, True{}, affected}} <> after)),
        Laws.one_payment_made_while_vulnerable_with_material_impact_lifts_the_exception(more, made, pence, firm, negligent, party, dishonest, dispute, unlawful, affected, after))

def Laws.a_payment_without_material_impact_lifts_nothing(made, pence, firm, negligent, party, dishonest, dispute, unlawful, vulnerable, affected, rest):
  match vulnerable:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.a_payment_made_while_not_vulnerable_lifts_nothing(made, pence, firm, negligent, party, dishonest, dispute, unlawful, impact, affected, rest):
  {==}

def Laws.being_party_to_the_fraud_refuses_a_payment(lifted, timely, made, pence, firm, negligent, dishonest, dispute, unlawful, vulnerable, impact, affected):
  B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
    Bool.or(True{}, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))))),
    {==})

def Laws.claiming_dishonestly_refuses_a_payment(lifted, timely, made, pence, firm, negligent, party, dispute, unlawful, vulnerable, impact, affected):
  B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
    Bool.or(party, Bool.or(True{}, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))))),
    B.Bool.or_r(party, Bool.or(True{}, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made))))), {==}))

def Laws.a_private_civil_dispute_refuses_a_payment(lifted, timely, made, pence, firm, negligent, party, dishonest, unlawful, vulnerable, impact, affected):
  B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
    Bool.or(party, Bool.or(dishonest, Bool.or(True{}, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))))),
    B.Bool.or_r(party, Bool.or(dishonest, Bool.or(True{}, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made))))),
      B.Bool.or_r(dishonest, Bool.or(True{}, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))), {==})))

def Laws.an_unlawful_purpose_refuses_a_payment(lifted, timely, made, pence, firm, negligent, party, dishonest, dispute, vulnerable, impact, affected):
  B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
    Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(True{}, Bool.or(Bool.not(timely), M.before_the_start(made)))))),
    B.Bool.or_r(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(True{}, Bool.or(Bool.not(timely), M.before_the_start(made))))),
      B.Bool.or_r(dishonest, Bool.or(dispute, Bool.or(True{}, Bool.or(Bool.not(timely), M.before_the_start(made)))),
        B.Bool.or_r(dispute, Bool.or(True{}, Bool.or(Bool.not(timely), M.before_the_start(made))), {==}))))

def Laws.no_payment_of_a_late_claim_is_reimbursable(lifted, payment):
  match payment:
    case M.Payment{made, pence, firm, found}:
      match found:
        case M.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
            Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(True{}, M.before_the_start(made)))))),
            B.Bool.or_r(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(True{}, M.before_the_start(made))))),
              B.Bool.or_r(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(True{}, M.before_the_start(made)))),
                B.Bool.or_r(dispute, Bool.or(unlawful, Bool.or(True{}, M.before_the_start(made))),
                  B.Bool.or_r(unlawful, Bool.or(True{}, M.before_the_start(made)), {==})))))

def Laws.a_payment_before_the_start_is_not_reimbursable(lifted, timely, made, pence, firm, found, h):
  match found:
    case M.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
      B.Bool.not_or_r(Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))),
        Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))))),
        B.Bool.or_r(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made))))),
          B.Bool.or_r(dishonest, Bool.or(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)))),
            B.Bool.or_r(dispute, Bool.or(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made))),
              B.Bool.or_r(unlawful, Bool.or(Bool.not(timely), M.before_the_start(made)),
                B.Bool.or_r(Bool.not(timely), M.before_the_start(made), h))))))

def Laws.each_ground_is_named_for_its_own_test(lifted, timely, made, pence, firm, negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected):
  match lifted:
    case True{}:
      match negligent:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      {==}

# What each firm was sent
# -----------------------

# Adding an amount to one firm's figure adds it to that firm's figure and to no other.
law an_amount_goes_to_its_own_firm:
  for +to: Nat
  for +pence: Nat
  for +sent: +List<Nat>
  for +place: Nat
  {Laws.entry(M.add_to(to, pence, sent), place) == Nat.add(Laws.if_to(Nat.is_eq(to, place), pence), Laws.entry(sent, place)) : Nat}

def an_amount_goes_to_its_own_firm(to, pence, sent, place):
  match to:
    case 0n:
      match sent:
        case Nil{}:
          match place:
            case 0n:
              Equal.sym(Nat, Nat.add(pence, 0n), pence, N.Nat.add_zero_r(pence))
            case 1n+b:
              {==}
        case s <> rest:
          match place:
            case 0n:
              {==}
            case 1n+b:
              {==}
    case 1n+f:
      match sent:
        case Nil{}:
          match place:
            case 0n:
              {==}
            case 1n+b:
              an_amount_goes_to_its_own_firm(f, pence, Nil{}, b)
        case s <> rest:
          match place:
            case 0n:
              {==}
            case 1n+b:
              an_amount_goes_to_its_own_firm(f, pence, rest, b)

def Laws.each_firms_figure_is_the_reimbursable_payments_sent_to_it(firm, lifted, timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      match p:
        case M.Payment{made, pence, to, found}:
          Equal.trans(Nat,
            Laws.entry(M.add_to(to, M.counted(lifted, timely, M.Payment{made, pence, to, found}), M.tally(lifted, timely, rest)), firm),
            Nat.add(Laws.if_to(Nat.is_eq(to, firm), M.counted(lifted, timely, M.Payment{made, pence, to, found})), Laws.entry(M.tally(lifted, timely, rest), firm)),
            Nat.add(Laws.if_to(Nat.is_eq(to, firm), M.counted(lifted, timely, M.Payment{made, pence, to, found})), Laws.sent_to(firm, lifted, timely, rest)),
            an_amount_goes_to_its_own_firm(to, M.counted(lifted, timely, M.Payment{made, pence, to, found}), M.tally(lifted, timely, rest), firm),
            Equal.cong(Nat, Nat, x => Nat.add(Laws.if_to(Nat.is_eq(to, firm), M.counted(lifted, timely, M.Payment{made, pence, to, found})), x),
              Laws.entry(M.tally(lifted, timely, rest), firm), Laws.sent_to(firm, lifted, timely, rest),
              Laws.each_firms_figure_is_the_reimbursable_payments_sent_to_it(firm, lifted, timely, rest)))

# Adding an amount to one firm's figure adds it to the total.
law an_amount_added_is_added_to_the_total:
  for +to: Nat
  for +pence: Nat
  for +sent: +List<Nat>
  {M.total(M.add_to(to, pence, sent)) == Nat.add(pence, M.total(sent)) : Nat}

def an_amount_added_is_added_to_the_total(to, pence, sent):
  match to:
    case 0n:
      match sent:
        case Nil{}:
          {==}
        case s <> rest:
          N.Nat.add_assoc(pence, s, M.total(rest))
    case 1n+f:
      match sent:
        case Nil{}:
          an_amount_added_is_added_to_the_total(f, pence, Nil{})
        case s <> rest:
          Equal.trans(Nat,
            Nat.add(s, M.total(M.add_to(f, pence, rest))),
            Nat.add(s, Nat.add(pence, M.total(rest))),
            Nat.add(pence, Nat.add(s, M.total(rest))),
            Equal.cong(Nat, Nat, x => Nat.add(s, x), M.total(M.add_to(f, pence, rest)), Nat.add(pence, M.total(rest)),
              an_amount_added_is_added_to_the_total(f, pence, rest)),
            N.Nat.add_swap(s, pence, M.total(rest)))

def Laws.the_firms_figures_add_up_to_the_reimbursable_payments(lifted, timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      match p:
        case M.Payment{made, pence, to, found}:
          Equal.trans(Nat,
            M.total(M.add_to(to, M.counted(lifted, timely, M.Payment{made, pence, to, found}), M.tally(lifted, timely, rest))),
            Nat.add(M.counted(lifted, timely, M.Payment{made, pence, to, found}), M.total(M.tally(lifted, timely, rest))),
            Nat.add(M.counted(lifted, timely, M.Payment{made, pence, to, found}), Laws.worth(lifted, timely, rest)),
            an_amount_added_is_added_to_the_total(to, M.counted(lifted, timely, M.Payment{made, pence, to, found}), M.tally(lifted, timely, rest)),
            Equal.cong(Nat, Nat, x => Nat.add(M.counted(lifted, timely, M.Payment{made, pence, to, found}), x),
              M.total(M.tally(lifted, timely, rest)), Laws.worth(lifted, timely, rest),
              Laws.the_firms_figures_add_up_to_the_reimbursable_payments(lifted, timely, rest)))

# No payment counts in a claim reported late.
law nothing_counts_when_late:
  for +lifted: Bool
  for +payments: +List<M.Payment>
  {Laws.worth(lifted, False{}, payments) == 0n : Nat}

def nothing_counts_when_late(lifted, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      match p:
        case M.Payment{made, pence, to, found}:
          %Equal.sym(Bool, M.reimbursable(lifted, False{}, M.Payment{made, pence, to, found}), False{},
            Laws.no_payment_of_a_late_claim_is_reimbursable(lifted, M.Payment{made, pence, to, found})) :
            {Nat.add(M.if_so(_, pence), Laws.worth(lifted, False{}, rest)) == 0n : Nat}
          nothing_counts_when_late(lifted, rest)

law a_late_claim_is_worth_nothing:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for h: {Laws.within_of_one(reported, payments) == False{} : Bool}
  {Laws.worth(M.lifted(payments), M.in_time(reported, payments), payments) == 0n : Nat}

def a_late_claim_is_worth_nothing(reported, payments, h):
  %Equal.sym(Bool, M.in_time(reported, payments), False{},
    Equal.trans(Bool, M.in_time(reported, payments), Laws.within_of_one(reported, payments), False{},
      Laws.time_runs_from_the_final_payment(reported, payments), h)) :
    {Laws.worth(M.lifted(payments), _, payments) == 0n : Nat}
  nothing_counts_when_late(M.lifted(payments), payments)

def Laws.the_reimbursable_payments_of_a_claim(reported, payments):
  Laws.the_firms_figures_add_up_to_the_reimbursable_payments(M.lifted(payments), M.in_time(reported, payments), payments)

def Laws.what_each_firm_was_sent_on_a_claim(firm, reported, payments):
  Laws.each_firms_figure_is_the_reimbursable_payments_sent_to_it(firm, M.lifted(payments), M.in_time(reported, payments), payments)

def Laws.a_claim_reported_late_has_nothing_reimbursable(reported, payments, h):
  Equal.trans(Nat, M.value(reported, payments), Laws.worth(M.lifted(payments), M.in_time(reported, payments), payments), 0n,
    Laws.the_reimbursable_payments_of_a_claim(reported, payments),
    a_late_claim_is_worth_nothing(reported, payments, h))

# (a + b) + (c + d) is (a + c) + (b + d).
law two_sums_crossed:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +d: Nat
  {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}

def two_sums_crossed(a, b, c, d):
  Equal.trans(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(Nat.add(a, c), Nat.add(b, d)),
    N.Nat.add_assoc(a, b, Nat.add(c, d)),
    Equal.trans(Nat, Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(a, Nat.add(c, Nat.add(b, d))), Nat.add(Nat.add(a, c), Nat.add(b, d)),
      Equal.cong(Nat, Nat, x => Nat.add(a, x), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)), N.Nat.add_swap(b, c, d)),
      Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))), N.Nat.add_assoc(a, c, Nat.add(b, d)))))

# A payment counts in full on one side or the other.
def Laws.a_reimbursable_payment_counts_in_full(lifted, timely, made, pence, firm, found, h):
  %Equal.sym(Bool, M.reimbursable(lifted, timely, M.Payment{made, pence, firm, found}), True{}, h) :
    {M.if_so(_, pence) == pence : Nat}
  {==}

def Laws.a_payment_that_is_not_reimbursable_counts_for_nothing(lifted, timely, made, pence, firm, found, h):
  %Equal.sym(Bool, M.reimbursable(lifted, timely, M.Payment{made, pence, firm, found}), False{}, h) :
    {M.if_so(_, pence) == 0n : Nat}
  {==}

law counted_or_not:
  for +ok: Bool
  for +pence: Nat
  {Nat.add(M.if_so(ok, pence), M.if_so(Bool.not(ok), pence)) == pence : Nat}

def counted_or_not(ok, pence):
  match ok:
    case True{}:
      N.Nat.add_zero_r(pence)
    case False{}:
      {==}

law reimbursable_or_not:
  for +lifted: Bool
  for +timely: Bool
  for +payments: +List<M.Payment>
  {Nat.add(Laws.worth(lifted, timely, payments), M.refused(lifted, timely, payments)) == M.claimed(payments) : Nat}

def reimbursable_or_not(lifted, timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      match p:
        case M.Payment{made, pence, to, found}:
          Equal.trans(Nat,
            Nat.add(Nat.add(M.if_so(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence), Laws.worth(lifted, timely, rest)),
                    Nat.add(M.if_so(Bool.not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found})), pence), M.refused(lifted, timely, rest))),
            Nat.add(Nat.add(M.if_so(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence), M.if_so(Bool.not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found})), pence)),
                    Nat.add(Laws.worth(lifted, timely, rest), M.refused(lifted, timely, rest))),
            Nat.add(pence, M.claimed(rest)),
            two_sums_crossed(M.if_so(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence), Laws.worth(lifted, timely, rest),
              M.if_so(Bool.not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found})), pence), M.refused(lifted, timely, rest)),
            Equal.trans(Nat,
              Nat.add(Nat.add(M.if_so(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence), M.if_so(Bool.not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found})), pence)),
                      Nat.add(Laws.worth(lifted, timely, rest), M.refused(lifted, timely, rest))),
              Nat.add(pence, Nat.add(Laws.worth(lifted, timely, rest), M.refused(lifted, timely, rest))),
              Nat.add(pence, M.claimed(rest)),
              Equal.cong(Nat, Nat, x => Nat.add(x, Nat.add(Laws.worth(lifted, timely, rest), M.refused(lifted, timely, rest))),
                Nat.add(M.if_so(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence), M.if_so(Bool.not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found})), pence)),
                pence,
                counted_or_not(M.reimbursable(lifted, timely, M.Payment{made, pence, to, found}), pence)),
              Equal.cong(Nat, Nat, x => Nat.add(pence, x),
                Nat.add(Laws.worth(lifted, timely, rest), M.refused(lifted, timely, rest)), M.claimed(rest),
                reimbursable_or_not(lifted, timely, rest))))

def Laws.every_penny_claimed_is_reimbursable_or_not(reported, payments):
  Equal.trans(Nat,
    Nat.add(M.total(M.tally(M.lifted(payments), M.in_time(reported, payments), payments)), M.refused(M.lifted(payments), M.in_time(reported, payments), payments)),
    Nat.add(Laws.worth(M.lifted(payments), M.in_time(reported, payments), payments), M.refused(M.lifted(payments), M.in_time(reported, payments), payments)),
    M.claimed(payments),
    Equal.cong(Nat, Nat, x => Nat.add(x, M.refused(M.lifted(payments), M.in_time(reported, payments), payments)),
      M.total(M.tally(M.lifted(payments), M.in_time(reported, payments), payments)),
      Laws.worth(M.lifted(payments), M.in_time(reported, payments), payments),
      Laws.the_firms_figures_add_up_to_the_reimbursable_payments(M.lifted(payments), M.in_time(reported, payments), payments)),
    reimbursable_or_not(M.lifted(payments), M.in_time(reported, payments), payments))

# The order of the payments
# -------------------------

# Each fact about a claim is built up payment by payment. Taking one payment out of the
# list and putting it first leaves each as it was, so any reordering does.

# Whether the exception is lifted.
law lifted_with_one_taken_out:
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Bool.or(M.lifts(Laws.taken_payment(rest, pick, p)), M.lifted(Laws.left_payments(rest, pick, p))) == Bool.or(M.lifts(p), M.lifted(rest)) : Bool}

def lifted_with_one_taken_out(rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Bool,
            Bool.or(M.lifts(Laws.taken_payment(more, q, r)), Bool.or(M.lifts(p), M.lifted(Laws.left_payments(more, q, r)))),
            Bool.or(M.lifts(p), Bool.or(M.lifts(Laws.taken_payment(more, q, r)), M.lifted(Laws.left_payments(more, q, r)))),
            Bool.or(M.lifts(p), Bool.or(M.lifts(r), M.lifted(more))),
            B.Bool.or_swap(M.lifts(Laws.taken_payment(more, q, r)), M.lifts(p), M.lifted(Laws.left_payments(more, q, r))),
            Equal.cong(Bool, Bool, y => Bool.or(M.lifts(p), y),
              Bool.or(M.lifts(Laws.taken_payment(more, q, r)), M.lifted(Laws.left_payments(more, q, r))), Bool.or(M.lifts(r), M.lifted(more)),
              lifted_with_one_taken_out(more, q, r)))

law lifted_however_listed:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.lifted(Laws.relisted(picks, payments)) == M.lifted(payments) : Bool}

def lifted_however_listed(picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Bool,
            Bool.or(M.lifts(Laws.taken_payment(rest, pick, p)), M.lifted(Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Bool.or(M.lifts(Laws.taken_payment(rest, pick, p)), M.lifted(Laws.left_payments(rest, pick, p))),
            Bool.or(M.lifts(p), M.lifted(rest)),
            Equal.cong(Bool, Bool, y => Bool.or(M.lifts(Laws.taken_payment(rest, pick, p)), y),
              M.lifted(Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.lifted(Laws.left_payments(rest, pick, p)),
              lifted_however_listed(later, Laws.left_payments(rest, pick, p))),
            lifted_with_one_taken_out(rest, pick, p))

# Whether the excess is barred.
law barred_with_one_taken_out:
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Bool.or(M.bars(Laws.taken_payment(rest, pick, p)), M.barred(Laws.left_payments(rest, pick, p))) == Bool.or(M.bars(p), M.barred(rest)) : Bool}

def barred_with_one_taken_out(rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Bool,
            Bool.or(M.bars(Laws.taken_payment(more, q, r)), Bool.or(M.bars(p), M.barred(Laws.left_payments(more, q, r)))),
            Bool.or(M.bars(p), Bool.or(M.bars(Laws.taken_payment(more, q, r)), M.barred(Laws.left_payments(more, q, r)))),
            Bool.or(M.bars(p), Bool.or(M.bars(r), M.barred(more))),
            B.Bool.or_swap(M.bars(Laws.taken_payment(more, q, r)), M.bars(p), M.barred(Laws.left_payments(more, q, r))),
            Equal.cong(Bool, Bool, y => Bool.or(M.bars(p), y),
              Bool.or(M.bars(Laws.taken_payment(more, q, r)), M.barred(Laws.left_payments(more, q, r))), Bool.or(M.bars(r), M.barred(more)),
              barred_with_one_taken_out(more, q, r)))

law barred_however_listed:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.barred(Laws.relisted(picks, payments)) == M.barred(payments) : Bool}

def barred_however_listed(picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Bool,
            Bool.or(M.bars(Laws.taken_payment(rest, pick, p)), M.barred(Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Bool.or(M.bars(Laws.taken_payment(rest, pick, p)), M.barred(Laws.left_payments(rest, pick, p))),
            Bool.or(M.bars(p), M.barred(rest)),
            Equal.cong(Bool, Bool, y => Bool.or(M.bars(Laws.taken_payment(rest, pick, p)), y),
              M.barred(Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.barred(Laws.left_payments(rest, pick, p)),
              barred_however_listed(later, Laws.left_payments(rest, pick, p))),
            barred_with_one_taken_out(rest, pick, p))

# Whether the report is within thirteen months of one of the payments.
law within_with_one_taken_out:
  for +reported: D.Date
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Bool.or(M.within(reported, M.made_on(Laws.taken_payment(rest, pick, p))), Laws.within_of_one(reported, Laws.left_payments(rest, pick, p))) == Bool.or(M.within(reported, M.made_on(p)), Laws.within_of_one(reported, rest)) : Bool}

def within_with_one_taken_out(reported, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Bool,
            Bool.or(M.within(reported, M.made_on(Laws.taken_payment(more, q, r))), Bool.or(M.within(reported, M.made_on(p)), Laws.within_of_one(reported, Laws.left_payments(more, q, r)))),
            Bool.or(M.within(reported, M.made_on(p)), Bool.or(M.within(reported, M.made_on(Laws.taken_payment(more, q, r))), Laws.within_of_one(reported, Laws.left_payments(more, q, r)))),
            Bool.or(M.within(reported, M.made_on(p)), Bool.or(M.within(reported, M.made_on(r)), Laws.within_of_one(reported, more))),
            B.Bool.or_swap(M.within(reported, M.made_on(Laws.taken_payment(more, q, r))), M.within(reported, M.made_on(p)), Laws.within_of_one(reported, Laws.left_payments(more, q, r))),
            Equal.cong(Bool, Bool, y => Bool.or(M.within(reported, M.made_on(p)), y),
              Bool.or(M.within(reported, M.made_on(Laws.taken_payment(more, q, r))), Laws.within_of_one(reported, Laws.left_payments(more, q, r))), Bool.or(M.within(reported, M.made_on(r)), Laws.within_of_one(reported, more)),
              within_with_one_taken_out(reported, more, q, r)))

law within_however_listed:
  for +reported: D.Date
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {Laws.within_of_one(reported, Laws.relisted(picks, payments)) == Laws.within_of_one(reported, payments) : Bool}

def within_however_listed(reported, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Bool,
            Bool.or(M.within(reported, M.made_on(Laws.taken_payment(rest, pick, p))), Laws.within_of_one(reported, Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Bool.or(M.within(reported, M.made_on(Laws.taken_payment(rest, pick, p))), Laws.within_of_one(reported, Laws.left_payments(rest, pick, p))),
            Bool.or(M.within(reported, M.made_on(p)), Laws.within_of_one(reported, rest)),
            Equal.cong(Bool, Bool, y => Bool.or(M.within(reported, M.made_on(Laws.taken_payment(rest, pick, p))), y),
              Laws.within_of_one(reported, Laws.relisted(later, Laws.left_payments(rest, pick, p))), Laws.within_of_one(reported, Laws.left_payments(rest, pick, p)),
              within_however_listed(reported, later, Laws.left_payments(rest, pick, p))),
            within_with_one_taken_out(reported, rest, pick, p))

# Everything claimed.
law claimed_with_one_taken_out:
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Nat.add(M.pence_of(Laws.taken_payment(rest, pick, p)), M.claimed(Laws.left_payments(rest, pick, p))) == Nat.add(M.pence_of(p), M.claimed(rest)) : Nat}

def claimed_with_one_taken_out(rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Nat,
            Nat.add(M.pence_of(Laws.taken_payment(more, q, r)), Nat.add(M.pence_of(p), M.claimed(Laws.left_payments(more, q, r)))),
            Nat.add(M.pence_of(p), Nat.add(M.pence_of(Laws.taken_payment(more, q, r)), M.claimed(Laws.left_payments(more, q, r)))),
            Nat.add(M.pence_of(p), Nat.add(M.pence_of(r), M.claimed(more))),
            N.Nat.add_swap(M.pence_of(Laws.taken_payment(more, q, r)), M.pence_of(p), M.claimed(Laws.left_payments(more, q, r))),
            Equal.cong(Nat, Nat, y => Nat.add(M.pence_of(p), y),
              Nat.add(M.pence_of(Laws.taken_payment(more, q, r)), M.claimed(Laws.left_payments(more, q, r))), Nat.add(M.pence_of(r), M.claimed(more)),
              claimed_with_one_taken_out(more, q, r)))

law claimed_however_listed:
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.claimed(Laws.relisted(picks, payments)) == M.claimed(payments) : Nat}

def claimed_however_listed(picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Nat,
            Nat.add(M.pence_of(Laws.taken_payment(rest, pick, p)), M.claimed(Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Nat.add(M.pence_of(Laws.taken_payment(rest, pick, p)), M.claimed(Laws.left_payments(rest, pick, p))),
            Nat.add(M.pence_of(p), M.claimed(rest)),
            Equal.cong(Nat, Nat, y => Nat.add(M.pence_of(Laws.taken_payment(rest, pick, p)), y),
              M.claimed(Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.claimed(Laws.left_payments(rest, pick, p)),
              claimed_however_listed(later, Laws.left_payments(rest, pick, p))),
            claimed_with_one_taken_out(rest, pick, p))

# The payments that are not reimbursable.
law refused_with_one_taken_out:
  for +lifted: Bool
  for +timely: Bool
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(rest, pick, p)), M.refused(lifted, timely, Laws.left_payments(rest, pick, p))) == Nat.add(M.uncounted(lifted, timely, p), M.refused(lifted, timely, rest)) : Nat}

def refused_with_one_taken_out(lifted, timely, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Nat,
            Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(more, q, r)), Nat.add(M.uncounted(lifted, timely, p), M.refused(lifted, timely, Laws.left_payments(more, q, r)))),
            Nat.add(M.uncounted(lifted, timely, p), Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(more, q, r)), M.refused(lifted, timely, Laws.left_payments(more, q, r)))),
            Nat.add(M.uncounted(lifted, timely, p), Nat.add(M.uncounted(lifted, timely, r), M.refused(lifted, timely, more))),
            N.Nat.add_swap(M.uncounted(lifted, timely, Laws.taken_payment(more, q, r)), M.uncounted(lifted, timely, p), M.refused(lifted, timely, Laws.left_payments(more, q, r))),
            Equal.cong(Nat, Nat, y => Nat.add(M.uncounted(lifted, timely, p), y),
              Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(more, q, r)), M.refused(lifted, timely, Laws.left_payments(more, q, r))), Nat.add(M.uncounted(lifted, timely, r), M.refused(lifted, timely, more)),
              refused_with_one_taken_out(lifted, timely, more, q, r)))

law refused_however_listed:
  for +lifted: Bool
  for +timely: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.refused(lifted, timely, Laws.relisted(picks, payments)) == M.refused(lifted, timely, payments) : Nat}

def refused_however_listed(lifted, timely, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Nat,
            Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(rest, pick, p)), M.refused(lifted, timely, Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(rest, pick, p)), M.refused(lifted, timely, Laws.left_payments(rest, pick, p))),
            Nat.add(M.uncounted(lifted, timely, p), M.refused(lifted, timely, rest)),
            Equal.cong(Nat, Nat, y => Nat.add(M.uncounted(lifted, timely, Laws.taken_payment(rest, pick, p)), y),
              M.refused(lifted, timely, Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.refused(lifted, timely, Laws.left_payments(rest, pick, p)),
              refused_however_listed(lifted, timely, later, Laws.left_payments(rest, pick, p))),
            refused_with_one_taken_out(lifted, timely, rest, pick, p))

# Two amounts added to the firms' figures can be added in either order.
law two_amounts_added_in_either_order:
  for +f: Nat
  for +c: Nat
  for +g: Nat
  for +d: Nat
  for +sent: +List<Nat>
  {M.add_to(f, c, M.add_to(g, d, sent)) == M.add_to(g, d, M.add_to(f, c, sent)) : +List<Nat>}

def two_amounts_added_in_either_order(f, c, g, d, sent):
  match f:
    case 0n:
      match g:
        case 0n:
          match sent:
            case Nil{}:
              %N.Nat.add_comm(c, d) : {Nat.add(c, d) <> Nil{} == _ <> Nil{} : +List<Nat>}
              {==}
            case s <> rest:
              %N.Nat.add_swap(c, d, s) : {Nat.add(c, Nat.add(d, s)) <> rest == _ <> rest : +List<Nat>}
              {==}
        case 1n+gp:
          match sent:
            case Nil{}:
              %Equal.sym(Nat, Nat.add(c, 0n), c, N.Nat.add_zero_r(c)) : {_ <> M.add_to(gp, d, Nil{}) == c <> M.add_to(gp, d, Nil{}) : +List<Nat>}
              {==}
            case s <> rest:
              {==}
    case 1n+fp:
      match g:
        case 0n:
          match sent:
            case Nil{}:
              %Equal.sym(Nat, Nat.add(d, 0n), d, N.Nat.add_zero_r(d)) : {d <> M.add_to(fp, c, Nil{}) == _ <> M.add_to(fp, c, Nil{}) : +List<Nat>}
              {==}
            case s <> rest:
              {==}
        case 1n+gp:
          match sent:
            case Nil{}:
              %two_amounts_added_in_either_order(fp, c, gp, d, Nil{}) :
                {0n <> M.add_to(fp, c, M.add_to(gp, d, Nil{})) == 0n <> _ : +List<Nat>}
              {==}
            case s <> rest:
              %two_amounts_added_in_either_order(fp, c, gp, d, rest) :
                {s <> M.add_to(fp, c, M.add_to(gp, d, rest)) == s <> _ : +List<Nat>}
              {==}

# What each firm was sent.
law tally_with_one_taken_out:
  for +lifted: Bool
  for +timely: Bool
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {M.tally(lifted, timely, Laws.taken_payment(rest, pick, p) <> Laws.left_payments(rest, pick, p)) == M.tally(lifted, timely, p <> rest) : +List<Nat>}

def tally_with_one_taken_out(lifted, timely, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          %tally_with_one_taken_out(lifted, timely, more, q, r) :
            {M.add_to(M.firm_of(Laws.taken_payment(more, q, r)), M.counted(lifted, timely, Laws.taken_payment(more, q, r)),
               M.add_to(M.firm_of(p), M.counted(lifted, timely, p), M.tally(lifted, timely, Laws.left_payments(more, q, r))))
              == M.add_to(M.firm_of(p), M.counted(lifted, timely, p), _) : +List<Nat>}
          %two_amounts_added_in_either_order(
            M.firm_of(Laws.taken_payment(more, q, r)), M.counted(lifted, timely, Laws.taken_payment(more, q, r)),
            M.firm_of(p), M.counted(lifted, timely, p),
            M.tally(lifted, timely, Laws.left_payments(more, q, r))) :
            {M.add_to(M.firm_of(Laws.taken_payment(more, q, r)), M.counted(lifted, timely, Laws.taken_payment(more, q, r)),
               M.add_to(M.firm_of(p), M.counted(lifted, timely, p), M.tally(lifted, timely, Laws.left_payments(more, q, r))))
              == _ : +List<Nat>}
          {==}

law tally_however_listed:
  for +lifted: Bool
  for +timely: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.tally(lifted, timely, Laws.relisted(picks, payments)) == M.tally(lifted, timely, payments) : +List<Nat>}

def tally_however_listed(lifted, timely, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          %tally_with_one_taken_out(lifted, timely, rest, pick, p) :
            {M.tally(lifted, timely, Laws.taken_payment(rest, pick, p) <> Laws.relisted(later, Laws.left_payments(rest, pick, p))) == _ : +List<Nat>}
          %tally_however_listed(lifted, timely, later, Laws.left_payments(rest, pick, p)) :
            {M.add_to(M.firm_of(Laws.taken_payment(rest, pick, p)), M.counted(lifted, timely, Laws.taken_payment(rest, pick, p)), M.tally(lifted, timely, Laws.relisted(later, Laws.left_payments(rest, pick, p))))
              == M.add_to(M.firm_of(Laws.taken_payment(rest, pick, p)), M.counted(lifted, timely, Laws.taken_payment(rest, pick, p)), _) : +List<Nat>}
          {==}

def Laws.however_the_payments_are_listed_the_exception_is_lifted_or_not_as_before(picks, payments):
  lifted_however_listed(picks, payments)

def Laws.however_the_payments_are_listed_the_excess_is_barred_or_not_as_before(picks, payments):
  barred_however_listed(picks, payments)

def Laws.however_the_payments_are_listed_the_claim_is_in_time_or_not_as_before(reported, picks, payments):
  Equal.trans(Bool, M.in_time(reported, Laws.relisted(picks, payments)), Laws.within_of_one(reported, Laws.relisted(picks, payments)), M.in_time(reported, payments),
    Laws.time_runs_from_the_final_payment(reported, Laws.relisted(picks, payments)),
    Equal.trans(Bool, Laws.within_of_one(reported, Laws.relisted(picks, payments)), Laws.within_of_one(reported, payments), M.in_time(reported, payments),
      within_however_listed(reported, picks, payments),
      Equal.sym(Bool, M.in_time(reported, payments), Laws.within_of_one(reported, payments), Laws.time_runs_from_the_final_payment(reported, payments))))

def Laws.however_the_payments_are_listed_each_firm_was_sent_the_same(reported, picks, payments):
  %Equal.sym(Bool, M.lifted(Laws.relisted(picks, payments)), M.lifted(payments), lifted_however_listed(picks, payments)) :
    {M.tally(_, M.in_time(reported, Laws.relisted(picks, payments)), Laws.relisted(picks, payments)) == M.sent(reported, payments) : +List<Nat>}
  %Equal.sym(Bool, M.in_time(reported, Laws.relisted(picks, payments)), M.in_time(reported, payments),
    Laws.however_the_payments_are_listed_the_claim_is_in_time_or_not_as_before(reported, picks, payments)) :
    {M.tally(M.lifted(payments), _, Laws.relisted(picks, payments)) == M.sent(reported, payments) : +List<Nat>}
  tally_however_listed(M.lifted(payments), M.in_time(reported, payments), picks, payments)

def Laws.however_the_payments_are_listed_the_same_is_claimed(picks, payments):
  claimed_however_listed(picks, payments)

def Laws.however_the_payments_are_listed_the_same_is_not_reimbursable(reported, picks, payments):
  %Equal.sym(Bool, M.lifted(Laws.relisted(picks, payments)), M.lifted(payments), lifted_however_listed(picks, payments)) :
    {M.refused(_, M.in_time(reported, Laws.relisted(picks, payments)), Laws.relisted(picks, payments)) == M.not_reimbursable(reported, payments) : Nat}
  %Equal.sym(Bool, M.in_time(reported, Laws.relisted(picks, payments)), M.in_time(reported, payments),
    Laws.however_the_payments_are_listed_the_claim_is_in_time_or_not_as_before(reported, picks, payments)) :
    {M.refused(M.lifted(payments), _, Laws.relisted(picks, payments)) == M.not_reimbursable(reported, payments) : Nat}
  refused_however_listed(M.lifted(payments), M.in_time(reported, payments), picks, payments)

# The amount
# ----------

def Laws.never_more_than_the_maximum(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
    Nat.min(M.value(reported, payments), maximum), maximum,
    N.Nat.sub_le(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
    N.Nat.min_le_r(M.value(reported, payments), maximum))

def Laws.never_more_than_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
    Nat.min(M.value(reported, payments), maximum), M.value(reported, payments),
    N.Nat.sub_le(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
    N.Nat.min_le_l(M.value(reported, payments), maximum))

law allowed_is_within_the_maximum_excess:
  for barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_allowed(barred, maximum_excess, chosen), maximum_excess) == True{} : Bool}

def allowed_is_within_the_maximum_excess(barred, maximum_excess, chosen):
  match barred:
    case True{}:
      N.Nat.zero_le(maximum_excess)
    case False{}:
      N.Nat.min_le_r(chosen, maximum_excess)

def Laws.the_excess_is_never_more_than_the_maximum_excess(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.min(M.excess_allowed(M.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)),
    M.excess_allowed(M.barred(payments), maximum_excess, chosen), maximum_excess,
    N.Nat.min_le_l(M.excess_allowed(M.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)),
    allowed_is_within_the_maximum_excess(M.barred(payments), maximum_excess, chosen))

def Laws.one_payment_made_while_vulnerable_and_affected_bars_the_excess(before, made, pence, firm, negligent, party, dishonest, dispute, unlawful, impact, after):
  match before:
    case Nil{}:
      {==}
    case b <> more:
      B.Bool.or_r(M.bars(b),
        M.barred(Laws.followed(more, M.Payment{made, pence, firm, M.Found{negligent, party, dishonest, dispute, unlawful, True{}, impact, True{}}} <> after)),
        Laws.one_payment_made_while_vulnerable_and_affected_bars_the_excess(more, made, pence, firm, negligent, party, dishonest, dispute, unlawful, impact, after))

def Laws.a_payment_where_vulnerability_did_not_affect_the_victim_bars_nothing(made, pence, firm, negligent, party, dishonest, dispute, unlawful, vulnerable, impact, rest):
  match vulnerable:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.a_payment_made_while_not_vulnerable_bars_nothing(made, pence, firm, negligent, party, dishonest, dispute, unlawful, impact, affected, rest):
  {==}

def Laws.where_the_excess_is_barred_none_is_taken(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(Bool, M.barred(payments), True{}, h) :
    {Nat.min(M.excess_allowed(_, maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)) == 0n : Nat}
  {==}

def Laws.where_the_excess_is_barred_the_reimbursable_payments_are_paid_up_to_the_maximum(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(Bool, M.barred(payments), True{}, h) :
    {Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(_, maximum_excess, chosen)) == Nat.min(M.value(reported, payments), maximum) : Nat}
  N.Nat.sub_zero(Nat.min(M.value(reported, payments), maximum))

def Laws.the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen):
  Equal.trans(Nat,
    Nat.add(Nat.add(Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
                    Nat.min(M.excess_allowed(M.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum))),
            Nat.sub(M.value(reported, payments), maximum)),
    Nat.add(Nat.min(M.value(reported, payments), maximum), Nat.sub(M.value(reported, payments), maximum)),
    M.value(reported, payments),
    Equal.cong(Nat, Nat, x => Nat.add(x, Nat.sub(M.value(reported, payments), maximum)),
      Nat.add(Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)),
              Nat.min(M.excess_allowed(M.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum))),
      Nat.min(M.value(reported, payments), maximum),
      N.Nat.sub_add_min(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen))),
    N.Nat.min_add_sub(M.value(reported, payments), maximum))

def Laws.at_or_above_the_maximum_the_excess_comes_off_the_maximum(reported, payments, maximum, maximum_excess, chosen, b, h):
  %Equal.sym(Bool, M.barred(payments), False{}, b) :
    {Nat.sub(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(_, maximum_excess, chosen)) == Nat.sub(maximum, Nat.min(chosen, maximum_excess)) : Nat}
  Equal.cong(Nat, Nat, x => Nat.sub(x, Nat.min(chosen, maximum_excess)), Nat.min(M.value(reported, payments), maximum), maximum,
    N.Nat.min_when_ge(M.value(reported, payments), maximum, h))

law no_excess_chosen_none_allowed:
  for barred: Bool
  for maximum_excess: Nat
  {M.excess_allowed(barred, maximum_excess, 0n) == 0n : Nat}

def no_excess_chosen_none_allowed(barred, maximum_excess):
  match barred:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.within_the_maximum_with_no_excess_the_whole_of_the_reimbursable_payments(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(Nat, M.excess_allowed(M.barred(payments), maximum_excess, 0n), 0n, no_excess_chosen_none_allowed(M.barred(payments), maximum_excess)) :
    {Nat.sub(Nat.min(M.value(reported, payments), maximum), _) == M.value(reported, payments) : Nat}
  Equal.trans(Nat, Nat.sub(Nat.min(M.value(reported, payments), maximum), 0n), Nat.min(M.value(reported, payments), maximum), M.value(reported, payments),
    N.Nat.sub_zero(Nat.min(M.value(reported, payments), maximum)), N.Nat.min_when_le(M.value(reported, payments), maximum, h))

def Laws.more_in_reimbursable_payments_never_gives_less(barred, maximum, maximum_excess, chosen, smaller, bigger, h):
  N.Nat.sub_le_mono(
    Nat.min(M.total(smaller), maximum),
    Nat.min(M.total(bigger), maximum),
    M.excess_allowed(barred, maximum_excess, chosen),
    N.Nat.min_le_mono(M.total(smaller), M.total(bigger), maximum, h))

law a_bigger_choice_allows_no_less:
  for barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  for +extra: Nat
  {Nat.is_le(M.excess_allowed(barred, maximum_excess, chosen), M.excess_allowed(barred, maximum_excess, Nat.add(chosen, extra))) == True{} : Bool}

def a_bigger_choice_allows_no_less(barred, maximum_excess, chosen, extra):
  match barred:
    case True{}:
      {==}
    case False{}:
      N.Nat.min_le_mono(chosen, Nat.add(chosen, extra), maximum_excess, N.Nat.le_add_right(chosen, chosen, extra, N.Nat.le_refl(chosen)))

def Laws.a_bigger_excess_never_gives_more(reported, payments, maximum, maximum_excess, chosen, extra):
  N.Nat.sub_le_anti(Nat.min(M.value(reported, payments), maximum),
    M.excess_allowed(M.barred(payments), maximum_excess, chosen),
    M.excess_allowed(M.barred(payments), maximum_excess, Nat.add(chosen, extra)),
    a_bigger_choice_allows_no_less(M.barred(payments), maximum_excess, chosen, extra))

def Laws.with_nothing_reimbursable_nothing_is_paid(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(Nat, M.value(reported, payments), 0n, h) :
    {Nat.sub(Nat.min(_, maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen)) == 0n : Nat}
  {==}

def Laws.with_nothing_reimbursable_no_excess_is_taken(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(Nat, M.value(reported, payments), 0n, h) :
    {Nat.min(M.excess_allowed(M.barred(payments), maximum_excess, chosen), Nat.min(_, maximum)) == 0n : Nat}
  N.Nat.min_zero_r(M.excess_allowed(M.barred(payments), maximum_excess, chosen))

# A claim worth nothing draws no contribution.
law worth_nothing:
  for +base: Nat
  for +sent: +List<Nat>
  {M.total(M.contributions(base, 0n, sent)) == 0n : Nat}

def worth_nothing(base, sent):
  match sent:
    case Nil{}:
      {==}
    case s <> rest:
      worth_nothing(base, rest)

def Laws.with_nothing_reimbursable_no_firm_owes_anything(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(Nat, M.value(reported, payments), 0n, h) :
    {M.total(M.contributions(M.shared(M.barred(payments), maximum, maximum_excess, _), _, M.sent(reported, payments))) == 0n : Nat}
  worth_nothing(M.shared(M.barred(payments), maximum, maximum_excess, 0n), M.sent(reported, payments))

def Laws.with_nothing_reimbursable_nothing_is_above_the_maximum(reported, payments, maximum, h):
  %Equal.sym(Nat, M.value(reported, payments), 0n, h) : {Nat.sub(_, maximum) == 0n : Nat}
  {==}

# Where the firm's own figures break the rules
# --------------------------------------------

law the_part_not_and_the_part_allowed:
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(Nat.sub(chosen, Nat.min(chosen, maximum_excess)), Nat.min(chosen, maximum_excess)) == chosen : Nat}

def the_part_not_and_the_part_allowed(maximum_excess, chosen):
  %N.Nat.min_when_le(Nat.min(chosen, maximum_excess), chosen, N.Nat.min_le_l(chosen, maximum_excess)) :
    {Nat.add(Nat.sub(chosen, Nat.min(chosen, maximum_excess)), _) == chosen : Nat}
  N.Nat.sub_add_min(chosen, Nat.min(chosen, maximum_excess))

def Laws.the_excess_entered_is_the_part_allowed_and_the_part_not(barred, maximum_excess, chosen):
  match barred:
    case True{}:
      N.Nat.sub_zero(chosen)
    case False{}:
      Equal.trans(Nat,
        Nat.add(Nat.min(chosen, maximum_excess), Nat.sub(chosen, Nat.min(chosen, maximum_excess))),
        Nat.add(Nat.sub(chosen, Nat.min(chosen, maximum_excess)), Nat.min(chosen, maximum_excess)),
        chosen,
        N.Nat.add_comm(Nat.min(chosen, maximum_excess), Nat.sub(chosen, Nat.min(chosen, maximum_excess))),
        the_part_not_and_the_part_allowed(maximum_excess, chosen))

def Laws.with_neither_warning_the_excess_entered_is_allowed_in_full(barred, maximum_excess, chosen, h1, h2):
  match barred:
    case True{}:
      match chosen:
        case 0n:
          {==}
        case 1n+c:
          Empty.absurd({0n == 1n+c : Nat}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case False{}:
      N.Nat.min_when_le(chosen, maximum_excess, N.Nat.not_lt_gives_le(maximum_excess, chosen, h1))

def Laws.an_excess_above_the_maximum_excess_is_cut_down_to_it(barred, maximum_excess, chosen, h):
  match barred:
    case True{}:
      Empty.absurd({0n == maximum_excess : Nat}, B.Bool.false_is_not_true(h))
    case False{}:
      N.Nat.min_when_ge(chosen, maximum_excess, N.Nat.lt_to_le(maximum_excess, chosen, h))

def Laws.an_excess_where_it_is_barred_is_not_allowed_at_all(barred, maximum_excess, chosen, h):
  match barred:
    case True{}:
      N.Nat.sub_zero(chosen)
    case False{}:
      Empty.absurd({Nat.sub(chosen, Nat.min(chosen, maximum_excess)) == chosen : Nat}, B.Bool.false_is_not_true(h))

def Laws.a_figure_and_its_shortfall_are_the_ruled_figure_and_the_overshoot(actual, ruled):
  %N.Nat.sub_add_min(ruled, actual) :
    {Nat.add(actual, Nat.sub(ruled, actual)) == Nat.add(_, Nat.sub(actual, ruled)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(Nat.sub(ruled, actual), Nat.min(actual, ruled)), Nat.sub(actual, ruled)),
    Nat.add(Nat.sub(ruled, actual), Nat.add(Nat.min(actual, ruled), Nat.sub(actual, ruled))),
    N.Nat.add_assoc(Nat.sub(ruled, actual), Nat.min(actual, ruled), Nat.sub(actual, ruled))) :
    {Nat.add(actual, Nat.sub(ruled, actual)) == _ : Nat}
  %Equal.sym(Nat, Nat.add(Nat.min(actual, ruled), Nat.sub(actual, ruled)), actual, N.Nat.min_add_sub(actual, ruled)) :
    {Nat.add(actual, Nat.sub(ruled, actual)) == Nat.add(Nat.sub(ruled, actual), _) : Nat}
  N.Nat.add_comm(actual, Nat.sub(ruled, actual))

def Laws.a_figure_that_agrees_is_the_ruled_figure(actual, ruled, h):
  N.Nat.is_eq_true(actual, ruled, h)

def Laws.a_figure_that_does_not_agree_is_over_or_short(actual, ruled, h):
  match actual ruled:
    case 0n 0n:
      Empty.absurd({Nat.is_lt(0n, 0n) == True{} : Bool}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h)))
    case 0n 1n+r:
      {==}
    case 1n+a 0n:
      {==}
    case 1n+a 1n+r:
      Laws.a_figure_that_does_not_agree_is_over_or_short(a, r, h)

# A claim on a receiving firm where the victim was paid short
# ----------------------------------------------------------

def Laws.no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short(paid, required, claimed, owes, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), True{}, h) :
    {Bool.and(Bool.not(_), Nat.is_eq(claimed, owes)) == False{} : Bool}
  {==}

def Laws.with_the_victim_paid_in_full_a_claim_is_set_beside_the_contribution(paid, required, claimed, owes, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), False{}, h) :
    {Bool.and(Bool.not(_), Nat.is_eq(claimed, owes)) == Nat.is_eq(claimed, owes) : Bool}
  {==}

def Laws.with_nothing_said_of_what_was_paid_a_claim_is_set_beside_the_contribution(required, claimed, owes):
  %Equal.sym(Bool, Nat.is_lt(required, required), False{}, N.Nat.lt_irrefl(required)) :
    {Bool.and(Bool.not(_), Nat.is_eq(claimed, owes)) == Nat.is_eq(claimed, owes) : Bool}
  {==}

# Twice the cap is no more than the lower of what was paid and what was required.
law twice_the_cap_is_no_more_than_the_lower:
  for +lower: Nat
  for +owes: Nat
  {Nat.is_le(Nat.mul(2n, Nat.min(Nat.div(lower, 2n), owes)), lower) == True{} : Bool}

def twice_the_cap_is_no_more_than_the_lower(lower, owes):
  N.Nat.le_trans(Nat.mul(2n, Nat.min(Nat.div(lower, 2n), owes)), Nat.mul(2n, Nat.div(lower, 2n)), lower,
    Equal.trans(Bool, Nat.is_le(Nat.mul(2n, Nat.min(Nat.div(lower, 2n), owes)), Nat.mul(2n, Nat.div(lower, 2n))),
      Nat.is_le(Nat.min(Nat.div(lower, 2n), owes), Nat.div(lower, 2n)), True{},
      N.Nat.le_cancel_mul(1n, Nat.min(Nat.div(lower, 2n), owes), Nat.div(lower, 2n)),
      N.Nat.min_le_l(Nat.div(lower, 2n), owes)),
    N.Nat.twice_half_le(lower))

def Laws.the_cap_is_never_more_than_half_of_what_was_paid(paid, required, owes):
  N.Nat.le_trans(Nat.mul(2n, Nat.min(Nat.div(Nat.min(paid, required), 2n), owes)), Nat.min(paid, required), paid,
    twice_the_cap_is_no_more_than_the_lower(Nat.min(paid, required), owes), N.Nat.min_le_l(paid, required))

def Laws.the_cap_is_never_more_than_half_of_what_was_required(paid, required, owes):
  N.Nat.le_trans(Nat.mul(2n, Nat.min(Nat.div(Nat.min(paid, required), 2n), owes)), Nat.min(paid, required), required,
    twice_the_cap_is_no_more_than_the_lower(Nat.min(paid, required), owes), N.Nat.min_le_r(paid, required))

def Laws.the_cap_is_never_more_than_the_contribution_on_full_payment(paid, required, owes):
  N.Nat.min_le_r(Nat.div(Nat.min(paid, required), 2n), owes)

def Laws.while_the_victim_is_short_the_cap_is_half_of_what_was_paid_or_the_contribution_if_lower(paid, required, owes, h):
  %Equal.sym(Nat, Nat.min(paid, required), paid, N.Nat.min_when_le(paid, required, N.Nat.lt_to_le(paid, required, h))) :
    {Nat.min(Nat.div(_, 2n), owes) == Nat.min(Nat.div(paid, 2n), owes) : Nat}
  {==}

def Laws.a_firm_sent_all_the_reimbursable_payments_has_a_settled_cap(paid, required, value, owes):
  %Equal.sym(Nat, Nat.sub(value, value), 0n, N.Nat.sub_same(value)) :
    {Nat.is_eq(M.cap_on(Nat.sub(Nat.min(paid, value), _), owes), M.cap_on(Nat.min(paid, value), owes)) == True{} : Bool}
  %Equal.sym(Nat, Nat.sub(Nat.min(paid, value), 0n), Nat.min(paid, value), N.Nat.sub_zero(Nat.min(paid, value))) :
    {Nat.is_eq(M.cap_on(_, owes), M.cap_on(Nat.min(paid, value), owes)) == True{} : Bool}
  N.Nat.is_eq_refl(M.cap_on(Nat.min(paid, value), owes))

def Laws.with_nothing_paid_every_cap_is_settled(required, sent, value, owes):
  match value:
    case 0n:
      N.Nat.is_eq_refl(M.cap_on(0n, owes))
    case 1n+v:
      N.Nat.is_eq_refl(M.cap_on(0n, owes))

def Laws.a_firm_that_owes_nothing_on_full_payment_has_a_settled_cap(paid, required, sent, value):
  %Equal.sym(Nat, M.cap_on(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), 0n), 0n, N.Nat.min_zero_r(Nat.div(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), 2n))) :
    {Nat.is_eq(_, M.cap_on(Nat.min(paid, value), 0n)) == True{} : Bool}
  %Equal.sym(Nat, M.cap_on(Nat.min(paid, value), 0n), 0n, N.Nat.min_zero_r(Nat.div(Nat.min(paid, value), 2n))) :
    {Nat.is_eq(0n, _) == True{} : Bool}
  {==}

# Two numbers each within the other are the same number.
law within_each_other_is_equal:
  for +a: Nat
  for +b: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_le(b, a) == True{} : Bool}
  {a == b : Nat}

def within_each_other_is_equal(a, b, h1, h2):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      Empty.absurd({0n == 1n+bp : Nat}, B.Bool.false_is_not_true(h2))
    case 1n+ap 0n:
      Empty.absurd({1n+ap == 0n : Nat}, B.Bool.false_is_not_true(h1))
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, ap, bp, within_each_other_is_equal(ap, bp, h1, h2))

# A larger share never gives a smaller cap.
law cap_on_grows_with_the_share:
  for +a: Nat
  for +b: Nat
  for +owes: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(M.cap_on(a, owes), M.cap_on(b, owes)) == True{} : Bool}

def cap_on_grows_with_the_share(a, b, owes, h):
  N.Nat.min_le_mono(Nat.div(a, 2n), Nat.div(b, 2n), owes,
    N.Nat.le_half(Nat.div(a, 2n), b, N.Nat.le_trans(Nat.mul(2n, Nat.div(a, 2n)), a, b, N.Nat.twice_half_le(a), h)))

# A share between two that give the same cap gives it too.
law between_two_equal_caps:
  for +low: Nat
  for +high: Nat
  for +share: Nat
  for +owes: Nat
  for e: {M.cap_on(low, owes) == M.cap_on(high, owes) : Nat}
  for h2: {Nat.is_le(low, share) == True{} : Bool}
  for h3: {Nat.is_le(share, high) == True{} : Bool}
  {M.cap_on(share, owes) == M.cap_on(high, owes) : Nat}

def between_two_equal_caps(low, high, share, owes, e, h2, h3):
  within_each_other_is_equal(M.cap_on(share, owes), M.cap_on(high, owes),
    cap_on_grows_with_the_share(share, high, owes, h3),
    Equal.trans(Bool, Nat.is_le(M.cap_on(high, owes), M.cap_on(share, owes)), Nat.is_le(M.cap_on(low, owes), M.cap_on(share, owes)), True{},
      Equal.cong(Nat, Bool, x => Nat.is_le(x, M.cap_on(share, owes)), M.cap_on(high, owes), M.cap_on(low, owes),
        Equal.sym(Nat, M.cap_on(low, owes), M.cap_on(high, owes), e)),
      cap_on_grows_with_the_share(low, share, owes, h2)))

def Laws.where_a_cap_is_settled_every_way_of_sharing_what_was_paid_gives_the_same_one(paid, required, sent, value, owes, share, h1, h2, h3):
  between_two_equal_caps(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), Nat.min(paid, value), share, owes,
    N.Nat.is_eq_true(M.cap_on(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), owes), M.cap_on(Nat.min(paid, value), owes), h1),
    h2, h3)

def Laws.the_cap_given_is_the_one_the_whole_payment_gives(paid, required, value, owes, h1, h2):
  %Equal.sym(Nat, Nat.min(paid, required), paid, N.Nat.min_when_le(paid, required, N.Nat.lt_to_le(paid, required, h1))) :
    {M.cap_on(_, owes) == M.cap_on(Nat.min(paid, value), owes) : Nat}
  %Equal.sym(Nat, Nat.min(paid, value), paid, N.Nat.min_when_le(paid, value, N.Nat.le_trans(paid, required, value, N.Nat.lt_to_le(paid, required, h1), h2))) :
    {M.cap_on(paid, owes) == M.cap_on(_, owes) : Nat}
  {==}

# A number below another is not equal to it.
law below_is_not_equal:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_eq(a, b) == False{} : Bool}

def below_is_not_equal(a, b, h):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_eq(0n, 0n) == False{} : Bool}, B.Bool.false_is_not_true(h))
    case 0n 1n+bp:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_eq(1n+ap, 0n) == False{} : Bool}, B.Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      below_is_not_equal(ap, bp, h)

def Laws.where_the_sharing_would_change_the_cap_none_is_settled(paid, required, sent, value, owes, h):
  below_is_not_equal(M.cap_on(Nat.sub(Nat.min(paid, value), Nat.sub(value, sent)), owes), M.cap_on(Nat.min(paid, value), owes), h)

# The receiving firms' contributions
# ----------------------------------

def Laws.what_is_shared_is_the_lower_of_the_two_each_less_the_maximum_excess(maximum, maximum_excess, value):
  %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
    {Nat.sub(Nat.min(value, maximum), _) == Nat.min(Nat.sub(value, maximum_excess), Nat.sub(maximum, maximum_excess)) : Nat}
  N.Nat.sub_min(value, maximum, maximum_excess)

def Laws.where_the_excess_is_barred_what_is_shared_is_what_is_paid(maximum, maximum_excess, value):
  N.Nat.sub_zero(Nat.min(value, maximum))

def Laws.where_the_excess_is_barred_the_firms_share_the_payments_up_to_the_maximum(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(Bool, M.barred(payments), True{}, h) :
    {M.contributions(M.shared(_, maximum, maximum_excess, M.value(reported, payments)), M.value(reported, payments), M.sent(reported, payments))
      == M.contributions(Nat.min(M.value(reported, payments), maximum), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(Nat.min(M.value(reported, payments), maximum), 0n), Nat.min(M.value(reported, payments), maximum), N.Nat.sub_zero(Nat.min(M.value(reported, payments), maximum))) :
    {M.contributions(_, M.value(reported, payments), M.sent(reported, payments))
      == M.contributions(Nat.min(M.value(reported, payments), maximum), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}
  {==}

def Laws.on_any_other_claim_the_firms_share_it_less_the_maximum_excess(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(Bool, M.barred(payments), False{}, h) :
    {M.contributions(M.shared(_, maximum, maximum_excess, M.value(reported, payments)), M.value(reported, payments), M.sent(reported, payments))
      == M.contributions(Nat.sub(Nat.min(M.value(reported, payments), maximum), maximum_excess), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}
  %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
    {M.contributions(Nat.sub(Nat.min(M.value(reported, payments), maximum), _), M.value(reported, payments), M.sent(reported, payments))
      == M.contributions(Nat.sub(Nat.min(M.value(reported, payments), maximum), maximum_excess), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}
  {==}

def Laws.every_firm_wherever_listed_gets_its_own_contribution(base, value, before, s, after):
  match before:
    case Nil{}:
      {==}
    case b <> more:
      %Laws.every_firm_wherever_listed_gets_its_own_contribution(base, value, more, s, after) :
        {M.contribution(base, value, b) <> M.contributions(base, value, Laws.joined(more, s <> after))
          == M.contribution(base, value, b) <> _ : +List<Nat>}
      {==}

# What is left over after each step is less than the divisor ...
law what_is_left_over_is_less_than_the_divisor:
  for +steps: Nat
  for +b: Nat
  for +s: Nat
  for +dp: Nat
  {Nat.is_le(M.left_over(steps, b, s, 1n+dp), dp) == True{} : Bool}

def what_is_left_over_is_less_than_the_divisor(steps, b, s, dp):
  match steps:
    case 0n:
      N.Nat.mod_small(Nat.mul(b, s), dp)
    case 1n+f:
      N.Nat.mod_small(Nat.add(Nat.mul(M.left_over(f, Nat.div(b, 2n), s, 1n+dp), 2n), Nat.mul(Nat.mod(b, 2n), s)), dp)

# ... and the times the divisor goes, with what is left over, make up the whole product.
law nothing_is_lost_on_the_way:
  for +steps: Nat
  for +b: Nat
  for +s: Nat
  for +dp: Nat
  {Nat.add(Nat.mul(M.times_over(steps, b, s, 1n+dp), 1n+dp), M.left_over(steps, b, s, 1n+dp)) == Nat.mul(b, s) : Nat}

def nothing_is_lost_on_the_way(steps, b, s, dp):
  match steps:
    case 0n:
      N.Nat.div_mod(Nat.mul(b, s), dp)
    case 1n+f:
      %N.Nat.mul_comm(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)) :
        {Nat.add(Nat.mul(Nat.add(_, Nat.div(Nat.add(Nat.mul(M.left_over(f, Nat.div(b, 2n), s, 1n+dp), 2n), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)), 1n+dp), Nat.mod(Nat.add(Nat.mul(M.left_over(f, Nat.div(b, 2n), s, 1n+dp), 2n), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)) == Nat.mul(b, s) : Nat}
      %N.Nat.mul_comm(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)) :
        {Nat.add(Nat.mul(Nat.add(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.div(Nat.add(_, Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)), 1n+dp), Nat.mod(Nat.add(_, Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)) == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)), 1n+dp), Nat.add(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), Nat.mul(Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp)),
        N.Nat.mul_add_r(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp)) :
        {Nat.add(_, Nat.mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)) == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), Nat.mul(Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp)), Nat.mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)),
        Nat.add(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), Nat.add(Nat.mul(Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp), Nat.mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp))),
        N.Nat.add_assoc(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), Nat.mul(Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp), Nat.mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp))) :
        {_ == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp), 1n+dp), Nat.mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), 1n+dp)), Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), N.Nat.div_mod(Nat.add(Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)), dp)) :
        {Nat.add(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), _) == Nat.mul(b, s) : Nat}
      %N.Nat.add_assoc(Nat.mul(Nat.mul(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp)), 1n+dp), Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.mod(b, 2n), s)) :
        {_ == Nat.mul(b, s) : Nat}
      %N.Nat.mul_assoc(2n, M.times_over(f, Nat.div(b, 2n), s, 1n+dp), 1n+dp) :
        {Nat.add(Nat.add(_, Nat.mul(2n, M.left_over(f, Nat.div(b, 2n), s, 1n+dp))), Nat.mul(Nat.mod(b, 2n), s)) == Nat.mul(b, s) : Nat}
      %N.Nat.mul_add_l(2n, Nat.mul(M.times_over(f, Nat.div(b, 2n), s, 1n+dp), 1n+dp), M.left_over(f, Nat.div(b, 2n), s, 1n+dp)) :
        {Nat.add(_, Nat.mul(Nat.mod(b, 2n), s)) == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(M.times_over(f, Nat.div(b, 2n), s, 1n+dp), 1n+dp), M.left_over(f, Nat.div(b, 2n), s, 1n+dp)), Nat.mul(Nat.div(b, 2n), s), nothing_is_lost_on_the_way(f, Nat.div(b, 2n), s, dp)) :
        {Nat.add(Nat.mul(2n, _), Nat.mul(Nat.mod(b, 2n), s)) == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.mul(2n, Nat.mul(Nat.div(b, 2n), s)), Nat.mul(Nat.mul(2n, Nat.div(b, 2n)), s), N.Nat.mul_assoc(2n, Nat.div(b, 2n), s)) :
        {Nat.add(_, Nat.mul(Nat.mod(b, 2n), s)) == Nat.mul(b, s) : Nat}
      %N.Nat.mul_add_r(Nat.mul(2n, Nat.div(b, 2n)), Nat.mod(b, 2n), s) :
        {_ == Nat.mul(b, s) : Nat}
      %N.Nat.mul_comm(Nat.div(b, 2n), 2n) :
        {Nat.mul(Nat.add(_, Nat.mod(b, 2n)), s) == Nat.mul(b, s) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(b, 2n), 2n), Nat.mod(b, 2n)), b, N.Nat.div_mod(b, 1n)) :
        {Nat.mul(_, s) == Nat.mul(b, s) : Nat}
      {==}

# So, whatever the number of steps, the answer is the plain sum: a whole-number division
# has one answer (N.Nat.div_is).
law step_by_step_is_the_plain_sum:
  for +steps: Nat
  for +b: Nat
  for +s: Nat
  for +dp: Nat
  {M.times_over(steps, b, s, 1n+dp) == Nat.div(Nat.mul(b, s), 1n+dp) : Nat}

def step_by_step_is_the_plain_sum(steps, b, s, dp):
  N.Nat.div_is(Nat.mul(b, s), M.times_over(steps, b, s, 1n+dp), M.left_over(steps, b, s, 1n+dp), dp,
    nothing_is_lost_on_the_way(steps, b, s, dp), what_is_left_over_is_less_than_the_divisor(steps, b, s, dp))

# The same, with the divisor written as rule 5.5 has it: twice the reimbursable payments.
law step_by_step_is_the_proportion_of_half:
  for +steps: Nat
  for +base: Nat
  for +value: Nat
  for +sent: Nat
  {M.times_over(steps, base, sent, Nat.mul(2n, 1n+value)) == Nat.div(Nat.mul(base, sent), Nat.mul(2n, 1n+value)) : Nat}

def step_by_step_is_the_proportion_of_half(steps, base, value, sent):
  step_by_step_is_the_plain_sum(steps, base, sent, Nat.add(value, Nat.add(1n+value, 0n)))

def Laws.worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same(base, value, sent):
  step_by_step_is_the_proportion_of_half(48n, base, value, sent)

def Laws.no_firm_is_asked_for_more_than_its_proportion_of_half(base, value, sent):
  match value:
    case 0n:
      N.Nat.zero_le(Nat.mul(base, sent))
    case 1n+v:
      %Equal.sym(Nat, M.contribution(base, 1n+v, sent), Laws.plain(base, 1n+v, sent),
        Laws.worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same(base, v, sent)) :
        {Nat.is_le(Nat.mul(_, Nat.mul(2n, 1n+v)), Nat.mul(base, sent)) == True{} : Bool}
      N.Nat.div_not_more(Nat.mul(base, sent), Nat.add(v, Nat.add(1n+v, 0n)))

def Laws.nor_for_a_whole_penny_less(base, value, sent):
  %Equal.sym(Nat, M.contribution(base, 1n+value, sent), Laws.plain(base, 1n+value, sent),
    Laws.worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same(base, value, sent)) :
    {Nat.is_lt(Nat.mul(base, sent), Nat.mul(1n+_, Nat.mul(2n, 1n+value))) == True{} : Bool}
  N.Nat.div_not_one_fewer(Nat.mul(base, sent), Nat.add(value, Nat.add(1n+value, 0n)))

# Half of an amount shared, times twice a value, with the odd penny times that value, is
# the amount times the value ...
law half_times_twice:
  for +base: Nat
  for +w: Nat
  {Nat.add(Nat.mul(Nat.div(base, 2n), Nat.mul(2n, w)), Nat.mul(Nat.mod(base, 2n), w)) == Nat.mul(base, w) : Nat}

def half_times_twice(base, w):
  %Equal.sym(Nat, Nat.mul(Nat.div(base, 2n), Nat.mul(2n, w)), Nat.mul(Nat.mul(Nat.div(base, 2n), 2n), w), N.Nat.mul_assoc(Nat.div(base, 2n), 2n, w)) :
    {Nat.add(_, Nat.mul(Nat.mod(base, 2n), w)) == Nat.mul(base, w) : Nat}
  %N.Nat.mul_add_r(Nat.mul(Nat.div(base, 2n), 2n), Nat.mod(base, 2n), w) :
    {_ == Nat.mul(base, w) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.mul(Nat.div(base, 2n), 2n), Nat.mod(base, 2n)), base, N.Nat.div_mod(base, 1n)) :
    {Nat.mul(_, w) == Nat.mul(base, w) : Nat}
  {==}

law at_most_once:
  for +m: Nat
  for +v: Nat
  for h: {Nat.is_le(m, 1n) == True{} : Bool}
  {Nat.is_le(Nat.mul(m, 1n+v), Nat.mul(1n, 1n+v)) == True{} : Bool}

def at_most_once(m, v, h):
  %N.Nat.mul_comm(1n+v, m) : {Nat.is_le(_, Nat.mul(1n, 1n+v)) == True{} : Bool}
  %N.Nat.mul_comm(1n+v, 1n) : {Nat.is_le(Nat.mul(1n+v, m), _) == True{} : Bool}
  Equal.trans(Bool, Nat.is_le(Nat.mul(1n+v, m), Nat.mul(1n+v, 1n)), Nat.is_le(m, 1n), True{}, N.Nat.le_cancel_mul(v, m, 1n), h)

# ... and the odd penny times the value is less than twice the value.
law the_odd_penny_is_small:
  for +base: Nat
  for +v: Nat
  {Nat.is_le(Nat.mul(Nat.mod(base, 2n), 1n+v), Nat.add(v, Nat.add(1n+v, 0n))) == True{} : Bool}

def the_odd_penny_is_small(base, v):
  N.Nat.le_trans(Nat.mul(Nat.mod(base, 2n), 1n+v), Nat.mul(1n, 1n+v), Nat.add(v, Nat.add(1n+v, 0n)),
    at_most_once(Nat.mod(base, 2n), v, N.Nat.mod_small(base, 1n)),
    N.Nat.le_add_left(Nat.add(1n+v, 0n), v, Nat.add(1n+v, 0n), N.Nat.le_refl(Nat.add(1n+v, 0n))))

def Laws.a_firm_sent_the_whole_claim_owes_half(base, value):
  Equal.trans(Nat, M.contribution(base, 1n+value, 1n+value), Laws.plain(base, 1n+value, 1n+value), Nat.div(base, 2n),
    Laws.worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same(base, value, 1n+value),
    Equal.sym(Nat, Nat.div(base, 2n), Nat.div(Nat.mul(base, 1n+value), Nat.mul(2n, 1n+value)),
      N.Nat.div_is(Nat.mul(base, 1n+value), Nat.div(base, 2n), Nat.mul(Nat.mod(base, 2n), 1n+value), Nat.add(value, Nat.add(1n+value, 0n)),
        half_times_twice(base, 1n+value), the_odd_penny_is_small(base, value))))

# From c * (2 * w) <= base * w, with w at least 1: 2 * c <= base.
law halves:
  for +c: Nat
  for +base: Nat
  for +v: Nat
  for h: {Nat.is_le(Nat.mul(c, Nat.mul(2n, 1n+v)), Nat.mul(base, 1n+v)) == True{} : Bool}
  {Nat.is_le(Nat.mul(2n, c), base) == True{} : Bool}

def halves(c, base, v, h):
  %N.Nat.le_cancel_mul(v, Nat.mul(2n, c), base) : {_ == True{} : Bool}
  %N.Nat.two_shuffle(c, 1n+v) : {Nat.is_le(_, Nat.mul(1n+v, base)) == True{} : Bool}
  %N.Nat.mul_comm(base, 1n+v) : {Nat.is_le(Nat.mul(c, Nat.mul(2n, 1n+v)), _) == True{} : Bool}
  h

# The contributions together, times twice the value used, are not more than what is shared
# times what was sent.
law together:
  for +base: Nat
  for +value: Nat
  for +sent: +List<Nat>
  {Nat.is_le(Nat.mul(M.total(M.contributions(base, value, sent)), Nat.mul(2n, value)), Nat.mul(base, M.total(sent))) == True{} : Bool}

def together(base, value, sent):
  match sent:
    case Nil{}:
      N.Nat.zero_le(Nat.mul(base, 0n))
    case s <> rest:
      %Equal.sym(Nat,
        Nat.mul(Nat.add(M.contribution(base, value, s), M.total(M.contributions(base, value, rest))), Nat.mul(2n, value)),
        Nat.add(Nat.mul(M.contribution(base, value, s), Nat.mul(2n, value)), Nat.mul(M.total(M.contributions(base, value, rest)), Nat.mul(2n, value))),
        N.Nat.mul_add_r(M.contribution(base, value, s), M.total(M.contributions(base, value, rest)), Nat.mul(2n, value))) :
        {Nat.is_le(_, Nat.mul(base, Nat.add(s, M.total(rest)))) == True{} : Bool}
      %Equal.sym(Nat,
        Nat.mul(base, Nat.add(s, M.total(rest))),
        Nat.add(Nat.mul(base, s), Nat.mul(base, M.total(rest))),
        N.Nat.mul_add_l(base, s, M.total(rest))) :
        {Nat.is_le(Nat.add(Nat.mul(M.contribution(base, value, s), Nat.mul(2n, value)), Nat.mul(M.total(M.contributions(base, value, rest)), Nat.mul(2n, value))), _) == True{} : Bool}
      N.Nat.add_le_add(
        Nat.mul(M.contribution(base, value, s), Nat.mul(2n, value)), Nat.mul(base, s),
        Nat.mul(M.total(M.contributions(base, value, rest)), Nat.mul(2n, value)), Nat.mul(base, M.total(rest)),
        Laws.no_firm_is_asked_for_more_than_its_proportion_of_half(base, value, s),
        together(base, value, rest))

law carried:
  for +x: Nat
  for +base: Nat
  for +t: Nat
  for +w: Nat
  for e: {t == w : Nat}
  for h: {Nat.is_le(x, Nat.mul(base, t)) == True{} : Bool}
  {Nat.is_le(x, Nat.mul(base, w)) == True{} : Bool}

def carried(x, base, t, w, e, h):
  %e : {Nat.is_le(x, Nat.mul(base, _)) == True{} : Bool}
  h

# Where the value used is the value of the claim, the contributions together are not more
# than half of what is shared.
law no_more_than_half:
  for +base: Nat
  for +sent: +List<Nat>
  for +value: Nat
  for e: {M.total(sent) == value : Nat}
  {Nat.is_le(Nat.mul(2n, M.total(M.contributions(base, value, sent))), base) == True{} : Bool}

def no_more_than_half(base, sent, value, e):
  match value:
    case 0n:
      %Equal.sym(Nat, M.total(M.contributions(base, 0n, sent)), 0n, worth_nothing(base, sent)) :
        {Nat.is_le(Nat.mul(2n, _), base) == True{} : Bool}
      N.Nat.zero_le(base)
    case 1n+v:
      halves(M.total(M.contributions(base, 1n+v, sent)), base, v,
        carried(Nat.mul(M.total(M.contributions(base, 1n+v, sent)), Nat.mul(2n, 1n+v)), base, M.total(sent), 1n+v, e,
          together(base, 1n+v, sent)))

law most_excess_shares_least:
  for barred: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_allowed(barred, maximum_excess, chosen), M.excess_allowed(barred, maximum_excess, maximum_excess)) == True{} : Bool}

def most_excess_shares_least(barred, maximum_excess, chosen):
  match barred:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
        {Nat.is_le(Nat.min(chosen, maximum_excess), _) == True{} : Bool}
      N.Nat.min_le_r(chosen, maximum_excess)

# For any list of what was sent to each firm: the firms together owe no more than half of
# what the sending firm must pay ...
law the_firms_owe_no_more_than_half_the_payment:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(Nat.mul(2n, M.total(M.owed(barred, maximum, maximum_excess, sent))), M.required(barred, maximum, maximum_excess, chosen, sent)) == True{} : Bool}

def the_firms_owe_no_more_than_half_the_payment(barred, maximum, maximum_excess, chosen, sent):
  N.Nat.le_trans(
    Nat.mul(2n, M.total(M.contributions(M.shared(barred, maximum, maximum_excess, M.total(sent)), M.total(sent), sent))),
    M.shared(barred, maximum, maximum_excess, M.total(sent)),
    M.amount(barred, maximum, maximum_excess, chosen, M.total(sent)),
    no_more_than_half(M.shared(barred, maximum, maximum_excess, M.total(sent)), sent, M.total(sent), {==}),
    N.Nat.sub_le_anti(Nat.min(M.total(sent), maximum),
      M.excess_allowed(barred, maximum_excess, chosen),
      M.excess_allowed(barred, maximum_excess, maximum_excess),
      most_excess_shares_least(barred, maximum_excess, chosen)))

def Laws.the_sending_firm_bears_at_least_half(reported, payments, maximum, maximum_excess, chosen):
  the_firms_owe_no_more_than_half_the_payment(M.barred(payments), maximum, maximum_excess, chosen, M.sent(reported, payments))

# ... so no more than the payment ...
law the_firms_owe_no_more_than_the_payment:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.total(M.owed(barred, maximum, maximum_excess, sent)), M.required(barred, maximum, maximum_excess, chosen, sent)) == True{} : Bool}

def the_firms_owe_no_more_than_the_payment(barred, maximum, maximum_excess, chosen, sent):
  N.Nat.le_trans(
    M.total(M.owed(barred, maximum, maximum_excess, sent)),
    Nat.mul(2n, M.total(M.owed(barred, maximum, maximum_excess, sent))),
    M.required(barred, maximum, maximum_excess, chosen, sent),
    N.Nat.le_add_right(
      M.total(M.owed(barred, maximum, maximum_excess, sent)),
      M.total(M.owed(barred, maximum, maximum_excess, sent)),
      Nat.add(M.total(M.owed(barred, maximum, maximum_excess, sent)), 0n),
      N.Nat.le_refl(M.total(M.owed(barred, maximum, maximum_excess, sent)))),
    the_firms_owe_no_more_than_half_the_payment(barred, maximum, maximum_excess, chosen, sent))

# ... and what they owe, with what is left, is the payment.
law owed_and_borne_make_the_payment:
  for +barred: Bool
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.add(M.borne(barred, maximum, maximum_excess, chosen, sent), M.total(M.owed(barred, maximum, maximum_excess, sent)))
    == M.required(barred, maximum, maximum_excess, chosen, sent) : Nat}

def owed_and_borne_make_the_payment(barred, maximum, maximum_excess, chosen, sent):
  %N.Nat.min_when_le(
    M.total(M.owed(barred, maximum, maximum_excess, sent)),
    M.required(barred, maximum, maximum_excess, chosen, sent),
    the_firms_owe_no_more_than_the_payment(barred, maximum, maximum_excess, chosen, sent)) :
    {Nat.add(Nat.sub(M.required(barred, maximum, maximum_excess, chosen, sent), M.total(M.owed(barred, maximum, maximum_excess, sent))), _)
      == M.required(barred, maximum, maximum_excess, chosen, sent) : Nat}
  N.Nat.sub_add_min(M.required(barred, maximum, maximum_excess, chosen, sent), M.total(M.owed(barred, maximum, maximum_excess, sent)))

def Laws.what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment(reported, payments, maximum, maximum_excess, chosen):
  owed_and_borne_make_the_payment(M.barred(payments), maximum, maximum_excess, chosen, M.sent(reported, payments))

# Reordering
# ----------

# Taking one entry out of a list leaves the total as it was ...
law taking_one_out_keeps_the_total:
  for +rest: +List<Nat>
  for +pick: Nat
  for +x: Nat
  {Nat.add(Laws.taken_from(rest, pick, x), M.total(Laws.left_from(rest, pick, x))) == Nat.add(x, M.total(rest)) : Nat}

def taking_one_out_keeps_the_total(rest, pick, x):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+p:
          Equal.trans(Nat,
            Nat.add(Laws.taken_from(more, p, r), Nat.add(x, M.total(Laws.left_from(more, p, r)))),
            Nat.add(x, Nat.add(Laws.taken_from(more, p, r), M.total(Laws.left_from(more, p, r)))),
            Nat.add(x, Nat.add(r, M.total(more))),
            N.Nat.add_swap(Laws.taken_from(more, p, r), x, M.total(Laws.left_from(more, p, r))),
            Equal.cong(Nat, Nat, y => Nat.add(x, y),
              Nat.add(Laws.taken_from(more, p, r), M.total(Laws.left_from(more, p, r))), Nat.add(r, M.total(more)),
              taking_one_out_keeps_the_total(more, p, r)))

# ... so any reordering does.
law a_reordering_keeps_the_total:
  for +picks: +List<Nat>
  for +xs: +List<Nat>
  {M.total(Laws.reordered(picks, xs)) == M.total(xs) : Nat}

def a_reordering_keeps_the_total(picks, xs):
  match picks:
    case Nil{}:
      {==}
    case p <> later:
      match xs:
        case Nil{}:
          {==}
        case x <> rest:
          Equal.trans(Nat,
            Nat.add(Laws.taken_from(rest, p, x), M.total(Laws.reordered(later, Laws.left_from(rest, p, x)))),
            Nat.add(Laws.taken_from(rest, p, x), M.total(Laws.left_from(rest, p, x))),
            Nat.add(x, M.total(rest)),
            Equal.cong(Nat, Nat, y => Nat.add(Laws.taken_from(rest, p, x), y),
              M.total(Laws.reordered(later, Laws.left_from(rest, p, x))), M.total(Laws.left_from(rest, p, x)),
              a_reordering_keeps_the_total(later, Laws.left_from(rest, p, x))),
            taking_one_out_keeps_the_total(rest, p, x))

# The contribution for the entry taken out is the entry taken out of the contributions ...
law the_one_taken_keeps_its_contribution:
  for +base: Nat
  for +value: Nat
  for +rest: +List<Nat>
  for +pick: Nat
  for +x: Nat
  {M.contribution(base, value, Laws.taken_from(rest, pick, x))
    == Laws.taken_from(M.contributions(base, value, rest), pick, M.contribution(base, value, x)) : Nat}

def the_one_taken_keeps_its_contribution(base, value, rest, pick, x):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+p:
          the_one_taken_keeps_its_contribution(base, value, more, p, r)

# ... and the contributions for those left are those left of the contributions.
law those_left_keep_their_contributions:
  for +base: Nat
  for +value: Nat
  for +rest: +List<Nat>
  for +pick: Nat
  for +x: Nat
  {M.contributions(base, value, Laws.left_from(rest, pick, x))
    == Laws.left_from(M.contributions(base, value, rest), pick, M.contribution(base, value, x)) : +List<Nat>}

def those_left_keep_their_contributions(base, value, rest, pick, x):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+p:
          %those_left_keep_their_contributions(base, value, more, p, r) :
            {M.contribution(base, value, x) <> M.contributions(base, value, Laws.left_from(more, p, r))
              == M.contribution(base, value, x) <> _ : +List<Nat>}
          {==}

# For a given amount to share and a given value, a reordering of the firms' figures
# reorders their contributions the same way.
law reordered_alike:
  for +base: Nat
  for +value: Nat
  for +picks: +List<Nat>
  for +xs: +List<Nat>
  {M.contributions(base, value, Laws.reordered(picks, xs)) == Laws.reordered(picks, M.contributions(base, value, xs)) : +List<Nat>}

def reordered_alike(base, value, picks, xs):
  match picks:
    case Nil{}:
      {==}
    case p <> later:
      match xs:
        case Nil{}:
          {==}
        case x <> rest:
          %the_one_taken_keeps_its_contribution(base, value, rest, p, x) :
            {M.contribution(base, value, Laws.taken_from(rest, p, x)) <> M.contributions(base, value, Laws.reordered(later, Laws.left_from(rest, p, x)))
              == _ <> Laws.reordered(later, Laws.left_from(M.contributions(base, value, rest), p, M.contribution(base, value, x))) : +List<Nat>}
          %those_left_keep_their_contributions(base, value, rest, p, x) :
            {M.contribution(base, value, Laws.taken_from(rest, p, x)) <> M.contributions(base, value, Laws.reordered(later, Laws.left_from(rest, p, x)))
              == M.contribution(base, value, Laws.taken_from(rest, p, x)) <> Laws.reordered(later, _) : +List<Nat>}
          %reordered_alike(base, value, later, Laws.left_from(rest, p, x)) :
            {M.contribution(base, value, Laws.taken_from(rest, p, x)) <> M.contributions(base, value, Laws.reordered(later, Laws.left_from(rest, p, x)))
              == M.contribution(base, value, Laws.taken_from(rest, p, x)) <> _ : +List<Nat>}
          {==}

def Laws.however_the_firms_are_ordered_each_keeps_its_contribution(barred, maximum, maximum_excess, picks, sent):
  %Equal.sym(Nat, M.total(Laws.reordered(picks, sent)), M.total(sent), a_reordering_keeps_the_total(picks, sent)) :
    {M.contributions(M.shared(barred, maximum, maximum_excess, _), _, Laws.reordered(picks, sent))
      == Laws.reordered(picks, M.owed(barred, maximum, maximum_excess, sent)) : +List<Nat>}
  reordered_alike(M.shared(barred, maximum, maximum_excess, M.total(sent)), M.total(sent), picks, sent)

def Laws.however_the_firms_are_ordered_the_payment_is_the_same(barred, maximum, maximum_excess, chosen, picks, sent):
  Equal.cong(Nat, Nat, x => M.amount(barred, maximum, maximum_excess, chosen, x), M.total(Laws.reordered(picks, sent)), M.total(sent),
    a_reordering_keeps_the_total(picks, sent))

# Turning two neighbours round leaves the value of the claim as it was ...
law the_same_value:
  for +before: +List<Nat>
  for +a: Nat
  for +b: Nat
  for +after: +List<Nat>
  {M.total(Laws.joined(before, b <> a <> after)) == M.total(Laws.joined(before, a <> b <> after)) : Nat}

def the_same_value(before, a, b, after):
  match before:
    case Nil{}:
      N.Nat.add_swap(b, a, M.total(after))
    case x <> more:
      %the_same_value(more, a, b, after) :
        {Nat.add(x, M.total(Laws.joined(more, b <> a <> after))) == Nat.add(x, _) : Nat}
      {==}

# ... and, for a given amount to share and a given value, turns the same two contributions
# round.
law turned_round:
  for +base: Nat
  for +value: Nat
  for +before: +List<Nat>
  for +a: Nat
  for +b: Nat
  for +after: +List<Nat>
  {M.contributions(base, value, Laws.joined(before, b <> a <> after))
    == Laws.swapped_after(before, M.contributions(base, value, Laws.joined(before, a <> b <> after))) : +List<Nat>}

def turned_round(base, value, before, a, b, after):
  match before:
    case Nil{}:
      {==}
    case x <> more:
      %turned_round(base, value, more, a, b, after) :
        {M.contribution(base, value, x) <> M.contributions(base, value, Laws.joined(more, b <> a <> after))
          == M.contribution(base, value, x) <> _ : +List<Nat>}
      {==}

def Laws.turning_two_firms_round_turns_their_contributions_round(barred, maximum, maximum_excess, before, a, b, after):
  %Equal.sym(Nat, M.total(Laws.joined(before, b <> a <> after)), M.total(Laws.joined(before, a <> b <> after)), the_same_value(before, a, b, after)) :
    {M.contributions(M.shared(barred, maximum, maximum_excess, _), _, Laws.joined(before, b <> a <> after))
      == Laws.swapped_after(before, M.owed(barred, maximum, maximum_excess, Laws.joined(before, a <> b <> after))) : +List<Nat>}
  turned_round(M.shared(barred, maximum, maximum_excess, M.total(Laws.joined(before, a <> b <> after))),
    M.total(Laws.joined(before, a <> b <> after)), before, a, b, after)

# Linked claims, rule 4.4
# -----------------------

def Laws.what_is_paid_and_the_excess_taken_are_the_payments_up_to_the_maximum(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.sub_add_min(Nat.min(M.value(reported, payments), maximum), M.excess_allowed(M.barred(payments), maximum_excess, chosen))

def Laws.a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess(reported, payments, maximum, paid_before, excess_before):
  N.Nat.sub_zero(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))

def Laws.no_excess_is_allowed_on_a_linked_claim(chosen):
  {==}

def Laws.no_excess_is_taken_on_a_linked_claim(reported, payments, maximum, paid_before, excess_before):
  {==}

def Laws.an_excess_entered_on_a_linked_claim_is_not_allowed_at_all(chosen):
  N.Nat.sub_zero(chosen)

def Laws.an_excess_entered_on_a_linked_claim_is_flagged(chosen):
  {==}

def Laws.a_linked_claim_with_no_excess_entered_is_not_flagged():
  {==}

def Laws.a_claim_that_is_not_linked_is_not_flagged(chosen):
  {==}

def Laws.on_a_linked_claim_no_warning_of_an_excess_above_the_maximum_excess_is_given(barred, maximum_excess, chosen):
  {==}

def Laws.on_a_claim_that_is_not_linked_the_warning_is_the_one_for_a_single_claim(barred, maximum_excess, chosen):
  {==}

# What is paid on a linked claim is within what is left of the maximum.
law a_linked_claim_is_within_what_is_left:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.is_le(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), Nat.sub(maximum, Nat.add(paid_before, excess_before))) == True{} : Bool}

def a_linked_claim_is_within_what_is_left(reported, payments, maximum, paid_before, excess_before):
  N.Nat.le_trans(
    Nat.sub(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))), 0n),
    Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
    Nat.sub(maximum, Nat.add(paid_before, excess_before)),
    N.Nat.sub_le(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))), 0n),
    N.Nat.min_le_r(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))

def Laws.a_linked_claim_keeps_the_claims_within_the_one_maximum(reported, payments, maximum, paid_before, excess_before, h):
  %N.Nat.add_right_swap(paid_before, excess_before, M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)) :
    {Nat.is_le(_, maximum) == True{} : Bool}
  %N.Nat.add_then_sub(maximum, Nat.add(paid_before, excess_before), h) :
    {Nat.is_le(Nat.add(Nat.add(paid_before, excess_before), M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)), _) == True{} : Bool}
  Equal.trans(Bool,
    Nat.is_le(Nat.add(Nat.add(paid_before, excess_before), M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)),
              Nat.add(Nat.add(paid_before, excess_before), Nat.sub(maximum, Nat.add(paid_before, excess_before)))),
    Nat.is_le(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
    True{},
    N.Nat.le_cancel_add(Nat.add(paid_before, excess_before), M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
    a_linked_claim_is_within_what_is_left(reported, payments, maximum, paid_before, excess_before))

def Laws.linked_claims_are_paid_as_their_payments_together_up_to_one_maximum(reported, payments, maximum, paid_before, excess_before, h):
  %Equal.sym(Nat, Nat.sub(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))), 0n),
      Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
      N.Nat.sub_zero(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))) :
    {Nat.add(Nat.add(paid_before, excess_before), _)
      == Nat.min(Nat.add(Nat.add(paid_before, excess_before), M.value(reported, payments)), maximum) : Nat}
  %N.Nat.add_then_sub(maximum, Nat.add(paid_before, excess_before), h) :
    {Nat.add(Nat.add(paid_before, excess_before), Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))
      == Nat.min(Nat.add(Nat.add(paid_before, excess_before), M.value(reported, payments)), _) : Nat}
  Equal.sym(Nat,
    Nat.min(Nat.add(Nat.add(paid_before, excess_before), M.value(reported, payments)), Nat.add(Nat.add(paid_before, excess_before), Nat.sub(maximum, Nat.add(paid_before, excess_before)))),
    Nat.add(Nat.add(paid_before, excess_before), Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before)))),
    N.Nat.min_add_same(Nat.add(paid_before, excess_before), M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))

def Laws.every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum(reported, payments, maximum, paid_before, excess_before):
  %Equal.sym(Nat, Nat.sub(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))), 0n),
      Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
      N.Nat.sub_zero(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))) :
    {Nat.add(_, Nat.sub(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before)))) == M.value(reported, payments) : Nat}
  N.Nat.min_add_sub(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before)))

def Laws.on_a_linked_claim_the_firms_share_what_is_paid(reported, payments, maximum, paid_before, excess_before):
  {==}

def Laws.on_a_linked_claim_too_the_sending_firm_bears_at_least_half(reported, payments, maximum, paid_before, excess_before):
  the_firms_owe_no_more_than_half_the_payment(True{}, M.maximum_left(maximum, paid_before, excess_before), 0n, 0n, M.sent(reported, payments))

def Laws.on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment(reported, payments, maximum, paid_before, excess_before):
  owed_and_borne_make_the_payment(True{}, M.maximum_left(maximum, paid_before, excess_before), 0n, 0n, M.sent(reported, payments))

def Laws.earlier_claims_within_the_maximum_are_not_flagged(maximum, paid_before, excess_before, h):
  N.Nat.le_gives_not_lt(Nat.add(paid_before, excess_before), maximum, h)

def Laws.earlier_claims_beyond_the_maximum_are_flagged(maximum, paid_before, excess_before, h):
  N.Nat.not_le_gives_lt(maximum, Nat.add(paid_before, excess_before), h)

def Laws.an_earlier_excess_within_the_maximum_excess_is_not_flagged(maximum_excess, excess_before, h):
  N.Nat.le_gives_not_lt(excess_before, maximum_excess, h)

def Laws.an_earlier_excess_beyond_the_maximum_excess_is_flagged(maximum_excess, excess_before, h):
  N.Nat.not_le_gives_lt(maximum_excess, excess_before, h)

def Laws.however_many_claims_are_linked_they_stay_within_the_one_maximum(claims, maximum, paid, excess, h):
  match claims:
    case Nil{}:
      h
    case c <> rest:
      match c:
        case Laws.Claim{+reported, +payments}:
          Laws.however_many_claims_are_linked_they_stay_within_the_one_maximum(rest, maximum, M.paid_across(reported, payments, maximum, paid, excess), excess,
            Laws.a_linked_claim_keeps_the_claims_within_the_one_maximum(reported, payments, maximum, paid, excess, h))

# A first claim is itself within the maximum, the excess taken on it included.
law a_first_claim_is_within_the_maximum:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen)), maximum) == True{} : Bool}

def a_first_claim_is_within_the_maximum(reported, payments, maximum, maximum_excess, chosen):
  %Equal.sym(Nat,
      Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen)),
      Nat.min(M.value(reported, payments), maximum),
      Laws.what_is_paid_and_the_excess_taken_are_the_payments_up_to_the_maximum(reported, payments, maximum, maximum_excess, chosen)) :
    {Nat.is_le(_, maximum) == True{} : Bool}
  N.Nat.min_le_r(M.value(reported, payments), maximum)

def Laws.from_the_first_claim_on_linked_claims_stay_within_one_maximum(reported, payments, maximum, maximum_excess, chosen, claims):
  Laws.however_many_claims_are_linked_they_stay_within_the_one_maximum(claims, maximum,
    M.to_victim(reported, payments, maximum, maximum_excess, chosen),
    M.excess_taken(reported, payments, maximum, maximum_excess, chosen),
    a_first_claim_is_within_the_maximum(reported, payments, maximum, maximum_excess, chosen))

# Money recovered, rules 6.2 and 6.3
# ----------------------------------

def Laws.before_the_victim_is_paid_all_that_is_recovered_goes_to_the_victim(recovered, required, contribution):
  Equal.trans(Nat, Nat.sub(Nat.sub(recovered, 0n), 0n), Nat.sub(recovered, 0n), recovered,
    N.Nat.sub_zero(Nat.sub(recovered, 0n)),
    N.Nat.sub_zero(recovered))

def Laws.before_the_victim_is_paid_nothing_goes_to_the_sending_firm(recovered, required, contribution):
  {==}

def Laws.before_the_victim_is_paid_nothing_goes_to_the_receiving_firm(recovered, contribution):
  {==}

# The receiving firm's part is within what was recovered.
law the_receiving_firms_part_is_within_what_was_recovered:
  for +recovered: Nat
  for +contribution: Nat
  {Nat.is_le(Nat.min(Nat.div(recovered, 2n), contribution), recovered) == True{} : Bool}

def the_receiving_firms_part_is_within_what_was_recovered(recovered, contribution):
  N.Nat.le_trans(Nat.min(Nat.div(recovered, 2n), contribution), Nat.div(recovered, 2n), recovered,
    N.Nat.min_le_l(Nat.div(recovered, 2n), contribution),
    N.Nat.half_le(recovered))

def Laws.nothing_recovered_is_lost_or_made(paid, recovered, required, contribution):
  match paid:
    case False{}:
      Laws.before_the_victim_is_paid_all_that_is_recovered_goes_to_the_victim(recovered, required, contribution)
    case True{}:
      %Equal.sym(Nat,
          Nat.add(Nat.min(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)),
                  Nat.sub(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.min(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)))),
          Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)),
          N.Nat.add_then_sub(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)),
            Nat.min(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)),
            N.Nat.min_le_l(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)))) :
        {Nat.add(Nat.min(Nat.div(recovered, 2n), contribution), _) == recovered : Nat}
      N.Nat.add_then_sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution), the_receiving_firms_part_is_within_what_was_recovered(recovered, contribution))

def Laws.the_receiving_firm_never_gets_back_more_than_it_paid(paid, recovered, contribution):
  match paid:
    case False{}:
      N.Nat.zero_le(contribution)
    case True{}:
      N.Nat.min_le_r(Nat.div(recovered, 2n), contribution)

def Laws.the_sending_firm_never_gets_back_more_than_it_bore(paid, recovered, required, contribution):
  match paid:
    case False{}:
      N.Nat.zero_le(Nat.sub(required, contribution))
    case True{}:
      N.Nat.min_le_r(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution))

def Laws.while_half_is_within_its_contribution_the_receiving_firm_gets_half(recovered, contribution, h):
  N.Nat.min_when_le(Nat.div(recovered, 2n), contribution, N.Nat.half_le_when(recovered, contribution, h))

def Laws.beyond_that_the_receiving_firm_has_its_contribution_back(recovered, contribution, h):
  N.Nat.min_when_ge(Nat.div(recovered, 2n), contribution, N.Nat.le_half(contribution, recovered, h))

# A contribution that is no more than half of what was paid is within what the sending
# firm bore.
law the_contribution_is_within_what_the_sending_firm_bore:
  for +required: Nat
  for +contribution: Nat
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {Nat.is_le(contribution, Nat.sub(required, contribution)) == True{} : Bool}

def the_contribution_is_within_what_the_sending_firm_bore(required, contribution, h2):
  %Equal.trans(Nat, Nat.sub(Nat.mul(2n, contribution), contribution), Nat.add(contribution, 0n), contribution,
      N.Nat.sub_add_same(contribution, Nat.add(contribution, 0n)),
      N.Nat.add_zero_r(contribution)) :
    {Nat.is_le(_, Nat.sub(required, contribution)) == True{} : Bool}
  N.Nat.sub_le_mono(Nat.mul(2n, contribution), required, contribution, h2)

# Until all that was paid is recovered, what is left after the receiving firm's part is
# within what the sending firm bore.
law the_rest_is_within_what_the_sending_firm_bore_either_way:
  for +b: Bool
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for +e: {Nat.is_le(contribution, Nat.div(recovered, 2n)) == b : Bool}
  for h1: {Nat.is_le(recovered, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {Nat.is_le(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)) == True{} : Bool}

def the_rest_is_within_what_the_sending_firm_bore_either_way(b, recovered, required, contribution, e, h1, h2):
  match b:
    case True{}:
      %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), contribution, N.Nat.min_when_ge(Nat.div(recovered, 2n), contribution, e)) :
        {Nat.is_le(Nat.sub(recovered, _), Nat.sub(required, contribution)) == True{} : Bool}
      N.Nat.sub_le_mono(recovered, required, contribution, h1)
    case False{}:
      %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), Nat.div(recovered, 2n),
          N.Nat.min_when_le(Nat.div(recovered, 2n), contribution, N.Nat.lt_to_le(Nat.div(recovered, 2n), contribution, N.Nat.not_le_gives_lt(Nat.div(recovered, 2n), contribution, e)))) :
        {Nat.is_le(Nat.sub(recovered, _), Nat.sub(required, contribution)) == True{} : Bool}
      N.Nat.le_trans(Nat.sub(recovered, Nat.div(recovered, 2n)), contribution, Nat.sub(required, contribution),
        N.Nat.rest_after_half(recovered, contribution, N.Nat.not_le_gives_lt(Nat.div(recovered, 2n), contribution, e)),
        the_contribution_is_within_what_the_sending_firm_bore(required, contribution, h2))

law the_rest_is_within_what_the_sending_firm_bore:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h1: {Nat.is_le(recovered, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {Nat.is_le(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)) == True{} : Bool}

def the_rest_is_within_what_the_sending_firm_bore(recovered, required, contribution, h1, h2):
  the_rest_is_within_what_the_sending_firm_bore_either_way(Nat.is_le(contribution, Nat.div(recovered, 2n)), recovered, required, contribution, {==}, h1, h2)

def Laws.until_all_that_was_paid_is_recovered_the_sending_firm_gets_the_rest(recovered, required, contribution, h1, h2):
  N.Nat.min_when_le(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution),
    the_rest_is_within_what_the_sending_firm_bore(recovered, required, contribution, h1, h2))

def Laws.until_all_that_was_paid_is_recovered_nothing_goes_to_the_victim(recovered, required, contribution, h1, h2):
  %Equal.sym(Nat,
      Nat.min(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution)),
      Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)),
      N.Nat.min_when_le(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), Nat.sub(required, contribution),
        the_rest_is_within_what_the_sending_firm_bore(recovered, required, contribution, h1, h2))) :
    {Nat.sub(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)), _) == 0n : Nat}
  N.Nat.sub_same(Nat.sub(recovered, Nat.min(Nat.div(recovered, 2n), contribution)))

# Once all that was paid is recovered, the receiving firm has its contribution back.
law once_all_is_recovered_the_receiving_firm_has_its_contribution:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h1: {Nat.is_le(required, recovered) == True{} : Bool}
  for h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  {Nat.min(Nat.div(recovered, 2n), contribution) == contribution : Nat}

def once_all_is_recovered_the_receiving_firm_has_its_contribution(recovered, required, contribution, h1, h2):
  N.Nat.min_when_ge(Nat.div(recovered, 2n), contribution,
    N.Nat.le_half(contribution, recovered, N.Nat.le_trans(Nat.mul(2n, contribution), required, recovered, h2, h1)))

def Laws.once_all_that_was_paid_is_recovered_the_sending_firm_has_back_what_it_bore(recovered, required, contribution, h1, h2):
  %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), contribution,
      once_all_is_recovered_the_receiving_firm_has_its_contribution(recovered, required, contribution, h1, h2)) :
    {Nat.min(Nat.sub(recovered, _), Nat.sub(required, contribution)) == Nat.sub(required, contribution) : Nat}
  N.Nat.min_when_ge(Nat.sub(recovered, contribution), Nat.sub(required, contribution),
    N.Nat.sub_le_mono(required, recovered, contribution, h1))

def Laws.and_the_remainder_goes_to_the_victim(recovered, required, contribution, h1, h2):
  %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), contribution,
      once_all_is_recovered_the_receiving_firm_has_its_contribution(recovered, required, contribution, h1, h2)) :
    {Nat.sub(Nat.sub(recovered, _), Nat.min(Nat.sub(recovered, _), Nat.sub(required, contribution))) == Nat.sub(recovered, required) : Nat}
  %Equal.sym(Nat, Nat.min(Nat.sub(recovered, contribution), Nat.sub(required, contribution)), Nat.sub(required, contribution),
      N.Nat.min_when_ge(Nat.sub(recovered, contribution), Nat.sub(required, contribution),
        N.Nat.sub_le_mono(required, recovered, contribution, h1))) :
    {Nat.sub(Nat.sub(recovered, contribution), _) == Nat.sub(recovered, required) : Nat}
  N.Nat.sub_sub_cancel(contribution, required, recovered,
    N.Nat.le_trans(contribution, Nat.mul(2n, contribution), required, N.Nat.le_twice(contribution), h2))

# What the victim was paid and what comes back to the victim are within the reimbursable
# payments, whether or not all that was paid has been recovered.
law paid_and_back_are_within_the_payments_either_way:
  for +b: Bool
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for +value: Nat
  for +e: {Nat.is_le(recovered, required) == b : Bool}
  for +h2: {Nat.is_le(Nat.mul(2n, contribution), required) == True{} : Bool}
  for hq: {Nat.is_le(required, value) == True{} : Bool}
  for hr: {Nat.is_le(recovered, value) == True{} : Bool}
  {Nat.is_le(Nat.add(required, M.returned_to_victim(True{}, recovered, required, contribution)), value) == True{} : Bool}

def paid_and_back_are_within_the_payments_either_way(b, recovered, required, contribution, value, e, h2, hq, hr):
  match b:
    case True{}:
      %Equal.sym(Nat, M.returned_to_victim(True{}, recovered, required, contribution), 0n,
          Laws.until_all_that_was_paid_is_recovered_nothing_goes_to_the_victim(recovered, required, contribution, e, h2)) :
        {Nat.is_le(Nat.add(required, _), value) == True{} : Bool}
      %Equal.sym(Nat, Nat.add(required, 0n), required, N.Nat.add_zero_r(required)) :
        {Nat.is_le(_, value) == True{} : Bool}
      hq
    case False{}:
      %Equal.sym(Nat, M.returned_to_victim(True{}, recovered, required, contribution), Nat.sub(recovered, required),
          Laws.and_the_remainder_goes_to_the_victim(recovered, required, contribution,
            N.Nat.lt_to_le(required, recovered, N.Nat.not_le_gives_lt(required, recovered, e)), h2)) :
        {Nat.is_le(Nat.add(required, _), value) == True{} : Bool}
      %Equal.sym(Nat, Nat.add(required, Nat.sub(recovered, required)), recovered,
          N.Nat.add_then_sub(recovered, required, N.Nat.lt_to_le(required, recovered, N.Nat.not_le_gives_lt(required, recovered, e)))) :
        {Nat.is_le(_, value) == True{} : Bool}
      hr

def Laws.with_what_comes_back_the_victim_never_has_more_than_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen, recovered, h):
  paid_and_back_are_within_the_payments_either_way(
    Nat.is_le(recovered, M.to_victim(reported, payments, maximum, maximum_excess, chosen)),
    recovered,
    M.to_victim(reported, payments, maximum, maximum_excess, chosen),
    M.firms_owe_in_all(reported, payments, maximum, maximum_excess),
    M.value(reported, payments),
    {==},
    Laws.the_sending_firm_bears_at_least_half(reported, payments, maximum, maximum_excess, chosen),
    Laws.never_more_than_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen),
    h)

# What a linked claim pays is within the reimbursable payments: with what is above the
# maximum it makes them.
law a_linked_claim_pays_no_more_than_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<M.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.is_le(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.value(reported, payments)) == True{} : Bool}

def a_linked_claim_pays_no_more_than_the_reimbursable_payments(reported, payments, maximum, paid_before, excess_before):
  %Equal.sym(Nat, M.value(reported, payments), Nat.add(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_over_maximum(reported, payments, maximum, paid_before, excess_before)),
      Equal.sym(Nat, Nat.add(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_over_maximum(reported, payments, maximum, paid_before, excess_before)), M.value(reported, payments),
        Laws.every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum(reported, payments, maximum, paid_before, excess_before))) :
    {Nat.is_le(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), _) == True{} : Bool}
  N.Nat.le_add_right(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_over_maximum(reported, payments, maximum, paid_before, excess_before), N.Nat.le_refl(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)))

def Laws.on_a_linked_claim_too_with_what_comes_back_the_victim_never_has_more_than_the_reimbursable_payments(reported, payments, maximum, paid_before, excess_before, recovered, h):
  paid_and_back_are_within_the_payments_either_way(
    Nat.is_le(recovered, M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)),
    recovered,
    M.linked_to_victim(reported, payments, maximum, paid_before, excess_before),
    M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before),
    M.value(reported, payments),
    {==},
    Laws.on_a_linked_claim_too_the_sending_firm_bears_at_least_half(reported, payments, maximum, paid_before, excess_before),
    a_linked_claim_pays_no_more_than_the_reimbursable_payments(reported, payments, maximum, paid_before, excess_before),
    h)

# Money recovered where the victim was paid short
# -----------------------------------------------

def Laws.rule_6_3_does_not_apply_while_the_victim_is_paid_short(paid, required, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

def Laws.with_the_victim_paid_in_full_rule_6_3_applies(paid, required, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), False{}, h) : {Bool.not(_) == True{} : Bool}
  {==}

def Laws.with_nothing_said_of_what_was_paid_rule_6_3_applies(required):
  %Equal.sym(Bool, Nat.is_lt(required, required), False{}, N.Nat.lt_irrefl(required)) : {Bool.not(_) == True{} : Bool}
  {==}

# While the victim is short, the question is whether the two together are within the loss.
law within_the_loss_while_short:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.within_the_loss(M.Given{paid}, required, recovered, value) == Nat.is_le(Nat.add(paid, recovered), value) : Bool}

def within_the_loss_while_short(paid, required, recovered, value, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), True{}, h) :
    {M.within_if_short(_, paid, recovered, value) == Nat.is_le(Nat.add(paid, recovered), value) : Bool}
  {==}

def Laws.money_back_to_a_victim_paid_in_part_never_passes_what_they_lost(paid, required, recovered, value, h1, h2):
  Equal.trans(Bool, Nat.is_le(Nat.add(paid, recovered), value), M.within_the_loss(M.Given{paid}, required, recovered, value), True{},
    Equal.sym(Bool, M.within_the_loss(M.Given{paid}, required, recovered, value), Nat.is_le(Nat.add(paid, recovered), value),
      within_the_loss_while_short(paid, required, recovered, value, h1)),
    h2)

def Laws.past_what_a_victim_paid_in_part_lost_nothing_is_answered(paid, required, recovered, value, h1, h2):
  Equal.trans(Bool, M.within_the_loss(M.Given{paid}, required, recovered, value), Nat.is_le(Nat.add(paid, recovered), value), False{},
    within_the_loss_while_short(paid, required, recovered, value, h1),
    N.Nat.lt_gives_not_le(value, Nat.add(paid, recovered), h2))

def Laws.up_to_what_a_victim_paid_in_part_lost_money_back_is_answered(paid, required, recovered, value, h1, h2):
  Equal.trans(Bool, M.within_the_loss(M.Given{paid}, required, recovered, value), Nat.is_le(Nat.add(paid, recovered), value), True{},
    within_the_loss_while_short(paid, required, recovered, value, h1),
    h2)

def Laws.with_nothing_paid_all_that_may_be_recovered_goes_back_to_the_victim(required, recovered, value, h):
  match required:
    case 0n:
      {==}
    case 1n+r:
      h

def Laws.with_the_victim_paid_in_full_the_loss_is_not_asked_about(paid, required, recovered, value, h):
  %Equal.sym(Bool, Nat.is_lt(paid, required), False{}, h) :
    {M.within_if_short(_, paid, recovered, value) == True{} : Bool}
  {==}

def Laws.with_nothing_said_of_what_was_paid_the_loss_is_not_asked_about(required, recovered, value):
  %Equal.sym(Bool, Nat.is_lt(required, required), False{}, N.Nat.lt_irrefl(required)) :
    {M.within_if_short(_, required, recovered, value) == True{} : Bool}
  {==}

# The worked cases
# ----------------

def Laws.the_regulators_table_with_no_excess():
  {==}

def Laws.the_regulators_table_with_an_excess_of_50():
  {==}

def Laws.the_regulators_table_with_an_excess_of_100():
  {==}

def Laws.the_regulators_table_receiving_firm():
  {==}

def Laws.the_same_scam_with_a_vulnerable_victim():
  {==}

def Laws.the_same_scam_with_a_vulnerable_victim_receiving_firm():
  {==}

def Laws.two_firms_and_a_vulnerable_victim():
  {==}

def Laws.two_firms_and_another_victim():
  {==}

def Laws.reimbursable_payments_just_above_the_maximum():
  {==}

def Laws.the_part_just_above_the_maximum():
  {==}

def Laws.a_claim_smaller_than_the_excess():
  {==}

def Laws.the_excess_taken_from_a_claim_smaller_than_it():
  {==}

def Laws.a_claim_smaller_than_the_excess_for_a_vulnerable_victim():
  {==}

def Laws.only_the_reimbursable_payments_count():
  {==}

def Laws.only_the_reimbursable_payments_are_shared():
  {==}

def Laws.the_payment_that_is_not_reimbursable_is_set_apart():
  {==}

def Laws.a_part_reimbursable_claim_is_paid_on_its_reimbursable_payments():
  {==}

def Laws.a_firm_sent_only_a_payment_that_is_not_reimbursable_owes_nothing():
  {==}

def Laws.the_end_of_february_is_in_time_for_the_30th_of_january():
  {==}

def Laws.the_1st_of_march_is_late_for_the_30th_of_january():
  {==}

def Laws.the_31st_of_january_is_in_time_for_the_31st_of_december():
  {==}

def Laws.the_1st_of_february_is_late_for_the_31st_of_december():
  {==}

def Laws.the_later_payment_sets_the_limit():
  {==}

def Laws.the_day_after_the_limit_is_late():
  {==}

def Laws.a_late_claim_is_paid_nothing():
  {==}

def Laws.a_late_claim_counts_nothing_as_above_the_maximum():
  {==}

def Laws.the_payment_on_the_6th_of_october_2024_is_not_reimbursable():
  {==}

def Laws.the_payment_on_the_7th_of_october_2024_is_paid():
  {==}

def Laws.vulnerable_at_one_payment_saves_that_payment():
  {==}

def Laws.and_the_excess_may_still_be_taken():
  {==}

def Laws.material_impact_at_one_payment_saves_them_all():
  {==}

def Laws.the_grounds_for_one_payment_by_name():
  {==}

def Laws.a_linked_claim_is_paid_what_is_left_of_the_maximum():
  {==}

def Laws.the_receiving_firm_of_a_linked_claim_owes_half_of_what_is_paid_on_it():
  {==}

def Laws.a_claim_linked_to_one_smaller_than_the_excess_is_paid_in_full():
  {==}

def Laws.three_linked_claims_are_paid_up_to_the_one_maximum():
  {==}

def Laws.everything_recovered_returns_the_excess_to_the_victim():
  {==}

def Laws.half_recovered_is_shared_between_the_firms():
  {==}

def Laws.an_odd_amount_recovered_leaves_the_odd_unit_with_the_sending_firm():
  {==}

def Laws.with_no_excess_taken_the_sending_firm_gets_what_the_receiving_firm_cannot():
  {==}

def Laws.with_no_excess_taken_everything_recovered_goes_to_the_firms():
  {==}

def Laws.recovered_before_the_victim_is_paid():
  {==}

def Laws.having_paid_900_of_1000_a_claim_of_500_does_not_agree():
  {==}

def Laws.and_the_cap_on_that_claim_is_450():
  {==}

def Laws.having_paid_900_of_1000_rule_6_3_does_not_apply():
  {==}

def Laws.having_paid_900_of_1000_a_further_100_recovered_is_answered():
  {==}

def Laws.having_paid_900_of_1000_all_1000_recovered_is_not_answered():
  {==}
