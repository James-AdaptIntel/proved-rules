# Proofs of LAWS.bend over DATE.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve. The arithmetic and Boolean lemmas they need are in NAT.bend and BOOL.bend.

import Base
import ./LAWS.bend as Laws
import ./DATE.bend as D
import ./NAT.bend as N
import ./BOOL.bend as B

# Comparing one part of a date, then the next
# -------------------------------------------

# The order of two dates, part by part: the year is earlier, or it is the same and the rest
# is earlier. D.earlier is this, with the month and day as the rest of the year, and the
# day as the rest of the month.
def lex(+x: Nat, +y: Nat, r: Bool) -> Bool:
  Bool.or(Nat.is_lt(x, y), Bool.and(Nat.is_eq(x, y), r))

# With the same first part, the order is the order of the rest.
law lex_of_the_same_part:
  for +x: Nat
  for r: Bool
  {lex(x, x, r) == r : Bool}

def lex_of_the_same_part(x, r):
  %Equal.sym(Bool, Nat.is_lt(x, x), False{}, N.Nat.lt_irrefl(x)) : {Bool.or(_, Bool.and(Nat.is_eq(x, x), r)) == r : Bool}
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, N.Nat.is_eq_refl(x)) : {Bool.or(False{}, Bool.and(_, r)) == r : Bool}
  {==}

def Laws.no_day_is_before_itself(date):
  match date:
    case D.Date{year, month, day}:
      Equal.trans(Bool, lex(year, year, lex(month, month, Nat.is_lt(day, day))), lex(month, month, Nat.is_lt(day, day)), False{},
        lex_of_the_same_part(year, lex(month, month, Nat.is_lt(day, day))),
        Equal.trans(Bool, lex(month, month, Nat.is_lt(day, day)), Nat.is_lt(day, day), False{},
          lex_of_the_same_part(month, Nat.is_lt(day, day)),
          N.Nat.lt_irrefl(day)))

def Laws.every_day_is_no_later_than_itself(date):
  %Equal.sym(Bool, D.earlier(date, date), False{}, Laws.no_day_is_before_itself(date)) : {Bool.not(_) == True{} : Bool}
  {==}

# Equal parts at the first and second place are equal at the first and third.
law the_same_part:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for e12: {a == b : Nat}
  for e23: {b == c : Nat}
  {Nat.is_eq(a, c) == True{} : Bool}

def the_same_part(a, b, c, e12, e23):
  %Equal.trans(Nat, a, b, c, e12, e23) : {Nat.is_eq(a, _) == True{} : Bool}
  N.Nat.is_eq_refl(a)

# Part by part, an earlier day of an earlier day is earlier. c1 says whether the first
# part of the first pair is below that of the second, and c2 the second against the third;
# hr says that when the rest of the first pair is below that of the second and that is below
# the third, the rest of the first is below the third.
law lex_carries_on_either_way:
  for +c1: Bool
  for +c2: Bool
  for +x1: Nat
  for +x2: Nat
  for +x3: Nat
  for +r12: Bool
  for +r23: Bool
  for +r13: Bool
  for e1: {Nat.is_lt(x1, x2) == c1 : Bool}
  for e2: {Nat.is_lt(x2, x3) == c2 : Bool}
  for +h12: {Bool.or(c1, Bool.and(Nat.is_eq(x1, x2), r12)) == True{} : Bool}
  for +h23: {Bool.or(c2, Bool.and(Nat.is_eq(x2, x3), r23)) == True{} : Bool}
  for hr: {r12 == True{} : Bool} -> {r23 == True{} : Bool} -> {r13 == True{} : Bool}
  {lex(x1, x3, r13) == True{} : Bool}

def lex_carries_on_either_way(c1, c2, x1, x2, x3, r12, r23, r13, e1, e2, h12, h23, hr):
  match c1:
    case True{}:
      match c2:
        case True{}:
          %Equal.sym(Bool, Nat.is_lt(x1, x3), True{}, N.Nat.lt_le_trans(x1, x2, x3, e1, N.Nat.lt_to_le(x2, x3, e2))) :
            {Bool.or(_, Bool.and(Nat.is_eq(x1, x3), r13)) == True{} : Bool}
          {==}
        case False{}:
          %N.Nat.is_eq_true(x2, x3, B.Bool.and_l(Nat.is_eq(x2, x3), r23, h23)) :
            {Bool.or(Nat.is_lt(x1, _), Bool.and(Nat.is_eq(x1, x3), r13)) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(x1, x2), True{}, e1) :
            {Bool.or(_, Bool.and(Nat.is_eq(x1, x3), r13)) == True{} : Bool}
          {==}
    case False{}:
      match c2:
        case True{}:
          %Equal.sym(Nat, x1, x2, N.Nat.is_eq_true(x1, x2, B.Bool.and_l(Nat.is_eq(x1, x2), r12, h12))) :
            {Bool.or(Nat.is_lt(_, x3), Bool.and(Nat.is_eq(x1, x3), r13)) == True{} : Bool}
          %Equal.sym(Bool, Nat.is_lt(x2, x3), True{}, e2) :
            {Bool.or(_, Bool.and(Nat.is_eq(x1, x3), r13)) == True{} : Bool}
          {==}
        case False{}:
          B.Bool.or_r(Nat.is_lt(x1, x3), Bool.and(Nat.is_eq(x1, x3), r13),
            B.Bool.and_true(Nat.is_eq(x1, x3), r13,
              the_same_part(x1, x2, x3,
                N.Nat.is_eq_true(x1, x2, B.Bool.and_l(Nat.is_eq(x1, x2), r12, h12)),
                N.Nat.is_eq_true(x2, x3, B.Bool.and_l(Nat.is_eq(x2, x3), r23, h23))),
              hr(B.Bool.and_r(Nat.is_eq(x1, x2), r12, h12), B.Bool.and_r(Nat.is_eq(x2, x3), r23, h23))))

law lex_carries_on:
  for +x1: Nat
  for +x2: Nat
  for +x3: Nat
  for +r12: Bool
  for +r23: Bool
  for +r13: Bool
  for +h12: {lex(x1, x2, r12) == True{} : Bool}
  for +h23: {lex(x2, x3, r23) == True{} : Bool}
  for hr: {r12 == True{} : Bool} -> {r23 == True{} : Bool} -> {r13 == True{} : Bool}
  {lex(x1, x3, r13) == True{} : Bool}

def lex_carries_on(x1, x2, x3, r12, r23, r13, h12, h23, hr):
  lex_carries_on_either_way(Nat.is_lt(x1, x2), Nat.is_lt(x2, x3), x1, x2, x3, r12, r23, r13, {==}, {==}, h12, h23, hr)

def Laws.a_day_before_an_earlier_day_is_before(a, b, c, h1, h2):
  match a:
    case D.Date{ya, ma, da}:
      match b:
        case D.Date{yb, mb, db}:
          match c:
            case D.Date{yc, mc, dc}:
              lex_carries_on(ya, yb, yc, lex(ma, mb, Nat.is_lt(da, db)), lex(mb, mc, Nat.is_lt(db, dc)), lex(ma, mc, Nat.is_lt(da, dc)), h1, h2,
                hm => hn => lex_carries_on(ma, mb, mc, Nat.is_lt(da, db), Nat.is_lt(db, dc), Nat.is_lt(da, dc), hm, hn,
                  hd => he => N.Nat.lt_le_trans(da, db, dc, hd, N.Nat.lt_to_le(db, dc, he))))

# Of the day before a day and the days either side of it
# ------------------------------------------------------

# A number at least as small as one that is below a third is below the third. (c is the
# answer to whether the third is at most the first.)
law the_lower_of_two_is_below_the_third_either_way:
  for +q: Bool
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for e: {Nat.is_le(c, b) == q : Bool}
  for h1: {Nat.is_le(b, a) == True{} : Bool}
  for h2: {Nat.is_lt(a, c) == True{} : Bool}
  {Nat.is_lt(b, c) == True{} : Bool}

def the_lower_of_two_is_below_the_third_either_way(q, a, b, c, e, h1, h2):
  match q:
    case True{}:
      Empty.absurd({Nat.is_lt(b, c) == True{} : Bool},
        B.Bool.false_is_not_true(Equal.trans(Bool, False{}, Nat.is_le(c, a), True{},
          Equal.sym(Bool, Nat.is_le(c, a), False{}, N.Nat.lt_gives_not_le(a, c, h2)),
          N.Nat.le_trans(c, b, a, e, h1))))
    case False{}:
      N.Nat.not_le_gives_lt(b, c, e)

# A number below another is below a third or has it below the other: a < c gives a < b or
# b < c. (q is the answer to whether a < b.)
law below_goes_through_a_third_either_way:
  for +q: Bool
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for e: {Nat.is_lt(a, b) == q : Bool}
  for h: {Nat.is_lt(a, c) == True{} : Bool}
  {Bool.or(Nat.is_lt(a, b), Nat.is_lt(b, c)) == True{} : Bool}

def below_goes_through_a_third_either_way(q, a, b, c, e, h):
  match q:
    case True{}:
      B.Bool.or_l(Nat.is_lt(a, b), Nat.is_lt(b, c), e)
    case False{}:
      B.Bool.or_r(Nat.is_lt(a, b), Nat.is_lt(b, c),
        the_lower_of_two_is_below_the_third_either_way(Nat.is_le(c, b), a, b, c, {==}, N.Nat.not_lt_gives_le(a, b, e), h))

law below_goes_through_a_third:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h: {Nat.is_lt(a, c) == True{} : Bool}
  {Bool.or(Nat.is_lt(a, b), Nat.is_lt(b, c)) == True{} : Bool}

def below_goes_through_a_third(a, b, c, h):
  below_goes_through_a_third_either_way(Nat.is_lt(a, b), a, b, c, {==}, h)

# A number that is not below another or above it, with the two ends equal, is the same as
# both: m is not above p (not p < m) and not below q (not m < q), and p is q.
law the_middle_is_the_end:
  for +p: Nat
  for +m: Nat
  for +q: Nat
  for eu: {Nat.is_lt(p, m) == False{} : Bool}
  for ev: {Nat.is_lt(m, q) == False{} : Bool}
  for hpq: {Nat.is_eq(p, q) == True{} : Bool}
  {m == p : Nat}

def the_middle_is_the_end(p, m, q, eu, ev, hpq):
  N.Nat.le_both_ways(m, p, N.Nat.not_lt_gives_le(p, m, eu),
    Equal.trans(Bool, Nat.is_le(p, m), Nat.is_le(q, m), True{},
      Equal.cong(Nat, Bool, x => Nat.is_le(x, m), p, q, N.Nat.is_eq_true(p, q, hpq)),
      N.Nat.not_lt_gives_le(m, q, ev)))

law the_same_middle:
  for +p: Nat
  for +m: Nat
  for +q: Nat
  for eu: {Nat.is_lt(p, m) == False{} : Bool}
  for ev: {Nat.is_lt(m, q) == False{} : Bool}
  for hpq: {Nat.is_eq(p, q) == True{} : Bool}
  {Nat.is_eq(p, m) == True{} : Bool}

def the_same_middle(p, m, q, eu, ev, hpq):
  the_same_part(p, p, m, {==}, Equal.sym(Nat, m, p, the_middle_is_the_end(p, m, q, eu, ev, hpq)))

law the_same_middle_after:
  for +p: Nat
  for +m: Nat
  for +q: Nat
  for eu: {Nat.is_lt(p, m) == False{} : Bool}
  for ev: {Nat.is_lt(m, q) == False{} : Bool}
  for +hpq: {Nat.is_eq(p, q) == True{} : Bool}
  {Nat.is_eq(m, q) == True{} : Bool}

def the_same_middle_after(p, m, q, eu, ev, hpq):
  the_same_part(m, p, q, the_middle_is_the_end(p, m, q, eu, ev, hpq), N.Nat.is_eq_true(p, q, hpq))

# Part by part, an earlier day is earlier than a day, or has that day earlier than the
# other. c, u and v say whether p < q, p < m and m < q; hr says that the rest of the first
# pair being below the rest of the third gives it below the rest of the second, or the
# rest of the second below the rest of the third.
law lex_goes_through_a_third_either_way:
  for +c: Bool
  for +u: Bool
  for +v: Bool
  for +p: Nat
  for +m: Nat
  for +q: Nat
  for +r_pq: Bool
  for +r_pm: Bool
  for +r_mq: Bool
  for ec: {Nat.is_lt(p, q) == c : Bool}
  for +eu: {Nat.is_lt(p, m) == u : Bool}
  for +ev: {Nat.is_lt(m, q) == v : Bool}
  for +h: {Bool.or(c, Bool.and(Nat.is_eq(p, q), r_pq)) == True{} : Bool}
  for hr: {r_pq == True{} : Bool} -> {Bool.or(r_pm, r_mq) == True{} : Bool}
  {Bool.or(lex(p, m, r_pm), lex(m, q, r_mq)) == True{} : Bool}

def lex_goes_through_a_third_either_way(c, u, v, p, m, q, r_pq, r_pm, r_mq, ec, eu, ev, h, hr):
  match c:
    case True{}:
      match u:
        case True{}:
          B.Bool.or_l(lex(p, m, r_pm), lex(m, q, r_mq), B.Bool.or_l(Nat.is_lt(p, m), Bool.and(Nat.is_eq(p, m), r_pm), eu))
        case False{}:
          B.Bool.or_r(lex(p, m, r_pm), lex(m, q, r_mq),
            B.Bool.or_l(Nat.is_lt(m, q), Bool.and(Nat.is_eq(m, q), r_mq),
              B.Bool.or_false_l(Nat.is_lt(p, m), Nat.is_lt(m, q), eu, below_goes_through_a_third(p, m, q, ec))))
    case False{}:
      match u:
        case True{}:
          B.Bool.or_l(lex(p, m, r_pm), lex(m, q, r_mq), B.Bool.or_l(Nat.is_lt(p, m), Bool.and(Nat.is_eq(p, m), r_pm), eu))
        case False{}:
          match v:
            case True{}:
              B.Bool.or_r(lex(p, m, r_pm), lex(m, q, r_mq), B.Bool.or_l(Nat.is_lt(m, q), Bool.and(Nat.is_eq(m, q), r_mq), ev))
            case False{}:
              %Equal.sym(Bool, Nat.is_lt(p, m), False{}, eu) :
                {Bool.or(Bool.or(_, Bool.and(Nat.is_eq(p, m), r_pm)), lex(m, q, r_mq)) == True{} : Bool}
              %Equal.sym(Bool, Nat.is_lt(m, q), False{}, ev) :
                {Bool.or(Bool.or(False{}, Bool.and(Nat.is_eq(p, m), r_pm)), Bool.or(_, Bool.and(Nat.is_eq(m, q), r_mq))) == True{} : Bool}
              %Equal.sym(Bool, Nat.is_eq(p, m), True{}, the_same_middle(p, m, q, eu, ev, B.Bool.and_l(Nat.is_eq(p, q), r_pq, h))) :
                {Bool.or(Bool.or(False{}, Bool.and(_, r_pm)), Bool.or(False{}, Bool.and(Nat.is_eq(m, q), r_mq))) == True{} : Bool}
              %Equal.sym(Bool, Nat.is_eq(m, q), True{}, the_same_middle_after(p, m, q, eu, ev, B.Bool.and_l(Nat.is_eq(p, q), r_pq, h))) :
                {Bool.or(Bool.or(False{}, Bool.and(True{}, r_pm)), Bool.or(False{}, Bool.and(_, r_mq))) == True{} : Bool}
              hr(B.Bool.and_r(Nat.is_eq(p, q), r_pq, h))

law lex_goes_through_a_third:
  for +p: Nat
  for +m: Nat
  for +q: Nat
  for +r_pq: Bool
  for +r_pm: Bool
  for +r_mq: Bool
  for +h: {lex(p, q, r_pq) == True{} : Bool}
  for hr: {r_pq == True{} : Bool} -> {Bool.or(r_pm, r_mq) == True{} : Bool}
  {Bool.or(lex(p, m, r_pm), lex(m, q, r_mq)) == True{} : Bool}

def lex_goes_through_a_third(p, m, q, r_pq, r_pm, r_mq, h, hr):
  lex_goes_through_a_third_either_way(Nat.is_lt(p, q), Nat.is_lt(p, m), Nat.is_lt(m, q), p, m, q, r_pq, r_pm, r_mq, {==}, {==}, {==}, h, hr)

# A day before another is before a third day, or has it before the other.
law an_earlier_day_has_any_day_either_side:
  for +a: D.Date
  for +b: D.Date
  for +c: D.Date
  for h: {D.earlier(a, c) == True{} : Bool}
  {Bool.or(D.earlier(a, b), D.earlier(b, c)) == True{} : Bool}

def an_earlier_day_has_any_day_either_side(a, b, c, h):
  match a:
    case D.Date{ya, ma, da}:
      match b:
        case D.Date{yb, mb, db}:
          match c:
            case D.Date{yc, mc, dc}:
              lex_goes_through_a_third(ya, yb, yc, lex(ma, mc, Nat.is_lt(da, dc)), lex(ma, mb, Nat.is_lt(da, db)), lex(mb, mc, Nat.is_lt(db, dc)), h,
                hm => lex_goes_through_a_third(ma, mb, mc, Nat.is_lt(da, dc), Nat.is_lt(da, db), Nat.is_lt(db, dc), hm,
                  hd => below_goes_through_a_third(da, db, dc, hd)))

law no_later_carries_on_either_way:
  for +q: Bool
  for +a: D.Date
  for +b: D.Date
  for +c: D.Date
  for e: {D.earlier(c, a) == q : Bool}
  for h1: {D.no_later(a, b) == True{} : Bool}
  for h2: {D.no_later(b, c) == True{} : Bool}
  {D.no_later(a, c) == True{} : Bool}

def no_later_carries_on_either_way(q, a, b, c, e, h1, h2):
  match q:
    case True{}:
      Empty.absurd({D.no_later(a, c) == True{} : Bool},
        B.Bool.false_is_not_true(Equal.trans(Bool, False{}, D.earlier(b, a), True{},
          Equal.sym(Bool, D.earlier(b, a), False{}, B.Bool.not_true(D.earlier(b, a), h1)),
          B.Bool.or_false_l(D.earlier(c, b), D.earlier(b, a), B.Bool.not_true(D.earlier(c, b), h2), an_earlier_day_has_any_day_either_side(c, b, a, e)))))
    case False{}:
      %Equal.sym(Bool, D.earlier(c, a), False{}, e) : {Bool.not(_) == True{} : Bool}
      {==}

def Laws.no_later_carries_on(a, b, c, h1, h2):
  no_later_carries_on_either_way(D.earlier(c, a), a, b, c, {==}, h1, h2)

law of_two_days_one_is_no_later_either_way:
  for q: Bool
  for r: Bool
  for +a: D.Date
  for +b: D.Date
  for e1: {D.earlier(a, b) == q : Bool}
  for e2: {D.earlier(b, a) == r : Bool}
  {Bool.or(D.no_later(a, b), D.no_later(b, a)) == True{} : Bool}

def of_two_days_one_is_no_later_either_way(q, r, a, b, e1, e2):
  match q r:
    case True{} True{}:
      Empty.absurd({Bool.or(D.no_later(a, b), D.no_later(b, a)) == True{} : Bool},
        B.Bool.false_is_not_true(Equal.trans(Bool, False{}, D.earlier(a, a), True{},
          Equal.sym(Bool, D.earlier(a, a), False{}, Laws.no_day_is_before_itself(a)),
          Laws.a_day_before_an_earlier_day_is_before(a, b, a, e1, e2))))
    case True{} False{}:
      %Equal.sym(Bool, D.earlier(b, a), False{}, e2) : {Bool.or(Bool.not(_), D.no_later(b, a)) == True{} : Bool}
      {==}
    case False{} True{}:
      %Equal.sym(Bool, D.earlier(a, b), False{}, e1) : {Bool.or(D.no_later(a, b), Bool.not(_)) == True{} : Bool}
      B.Bool.or_r(D.no_later(a, b), Bool.not(False{}), {==})
    case False{} False{}:
      %Equal.sym(Bool, D.earlier(a, b), False{}, e1) : {Bool.or(D.no_later(a, b), Bool.not(_)) == True{} : Bool}
      B.Bool.or_r(D.no_later(a, b), Bool.not(False{}), {==})

def Laws.of_two_days_one_is_no_later(a, b):
  of_two_days_one_is_no_later_either_way(D.earlier(a, b), D.earlier(b, a), a, b, {==}, {==})

# The calendar
# ------------

law every_month_has_a_day:
  for +month: Nat
  for +leap: Bool
  {Nat.is_le(1n, D.month_length(month, leap)) == True{} : Bool}

def every_month_has_a_day(month, leap):
  match month:
    case 0n:
      {==}
    case 1n+a:
      match a:
        case 0n:
          match leap:
            case True{}:
              {==}
            case False{}:
              {==}
        case 1n+b:
          match b:
            case 0n:
              {==}
            case 1n+c:
              match c:
                case 0n:
                  {==}
                case 1n+d:
                  match d:
                    case 0n:
                      {==}
                    case 1n+e:
                      match e:
                        case 0n:
                          {==}
                        case 1n+f:
                          match f:
                            case 0n:
                              {==}
                            case 1n+g:
                              match g:
                                case 0n:
                                  {==}
                                case 1n+h:
                                  match h:
                                    case 0n:
                                      {==}
                                    case 1n+i:
                                      match i:
                                        case 0n:
                                          {==}
                                        case 1n+j:
                                          match j:
                                            case 0n:
                                              {==}
                                            case 1n+k:
                                              {==}

# The three ways a day ends: within its month, at the end of a month, at the end of the
# year. a says whether the month has more days and b whether the year has more months.
# A year of 365 days moves the day of the week on as one day does, and a leap year as two
# days do, whatever the day: the day after any number is a day of the week, and the days
# of the week come round every seven.
law a_year_moves_the_day_on:
  for +leap: Bool
  for +weekday: Nat
  {D.shift(D.year_shift(leap), weekday) == D.shift(D.days_before_month(12n, leap), weekday) : Nat}

def a_year_moves_the_day_on(leap, weekday):
  match leap:
    case True{}:
      match weekday:
        case 0n:
          {==}
        case 1n+a:
          match a:
            case 0n:
              {==}
            case 1n+b:
              match b:
                case 0n:
                  {==}
                case 1n+c:
                  match c:
                    case 0n:
                      {==}
                    case 1n+d:
                      match d:
                        case 0n:
                          {==}
                        case 1n+e:
                          match e:
                            case 0n:
                              {==}
                            case 1n+f:
                              {==}
    case False{}:
      match weekday:
        case 0n:
          {==}
        case 1n+a:
          match a:
            case 0n:
              {==}
            case 1n+b:
              match b:
                case 0n:
                  {==}
                case 1n+c:
                  match c:
                    case 0n:
                      {==}
                    case 1n+d:
                      match d:
                        case 0n:
                          {==}
                        case 1n+e:
                          match e:
                            case 0n:
                              {==}
                            case 1n+f:
                              {==}

# Counting on from the day after is the day after counting on ...
law the_day_after_counted_on:
  for +days: Nat
  for +weekday: Nat
  {D.shift(days, D.next(weekday)) == D.next(D.shift(days, weekday)) : Nat}

def the_day_after_counted_on(days, weekday):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.cong(Nat, Nat, x => D.next(x), D.shift(fewer, D.next(weekday)), D.next(D.shift(fewer, weekday)), the_day_after_counted_on(fewer, weekday))

# ... so the model's count of days on is the claims' count, a day at a time.
law counted_on_either_way:
  for +days: Nat
  for +weekday: Nat
  {D.shift(days, weekday) == Laws.on(days, weekday) : Nat}

def counted_on_either_way(days, weekday):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.trans(Nat, D.next(D.shift(fewer, weekday)), D.shift(fewer, D.next(weekday)), Laws.on(fewer, D.next(weekday)),
        Equal.sym(Nat, D.shift(fewer, D.next(weekday)), D.next(D.shift(fewer, weekday)), the_day_after_counted_on(fewer, weekday)),
        counted_on_either_way(fewer, D.next(weekday)))

def Laws.a_year_on_is_every_day_of_it_counted(year):
  Equal.trans(Nat, D.shift(D.year_shift(D.leap(year)), D.eve(year)), D.shift(D.days_before_month(12n, D.leap(year)), D.eve(year)), Laws.on(D.days_before_month(12n, D.leap(year)), D.eve(year)),
    a_year_moves_the_day_on(D.leap(year), D.eve(year)),
    counted_on_either_way(D.days_before_month(12n, D.leap(year)), D.eve(year)))

def Laws.a_year_has_365_days():
  {==}

def Laws.a_leap_year_has_366_days():
  {==}

law the_next_day.either:
  for +a: Bool
  for +b: Bool
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for ea: {Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))) == a : Bool}
  for eb: {Nat.is_lt(month, 12n) == b : Bool}
  for h1: {Nat.is_le(1n, month) == True{} : Bool}
  for h2: {Nat.is_le(month, 12n) == True{} : Bool}
  for h4: {Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))) == True{} : Bool}
  {D.weekday(D.roll(a, b, year, month, day)) == D.next(D.weekday(D.Date{year, month, day})) : Nat}

def the_next_day.either(a, b, year, month, day, ea, eb, h1, h2, h4):
  match a:
    case True{}:
      {==}
    case False{}:
      match b:
        case True{}:
          match month:
            case 0n:
              Empty.absurd({D.weekday(D.Date{year, 1n, 1n}) == D.next(D.weekday(D.Date{year, 0n, day})) : Nat}, B.Bool.false_is_not_true(h1))
            case 1n+m:
              %Equal.sym(Nat, day, D.month_length(m, D.leap(year)), N.Nat.le_both_ways(day, D.month_length(m, D.leap(year)), h4, N.Nat.not_lt_gives_le(day, D.month_length(m, D.leap(year)), ea))) :
                {D.weekday(D.Date{year, 2n+m, 1n}) == D.next(D.weekday(D.Date{year, 1n+m, _})) : Nat}
              {==}
        case False{}:
          %Equal.sym(Nat, day, D.month_length(D.from_zero(month), D.leap(year)), N.Nat.le_both_ways(day, D.month_length(D.from_zero(month), D.leap(year)), h4, N.Nat.not_lt_gives_le(day, D.month_length(D.from_zero(month), D.leap(year)), ea))) :
            {D.weekday(D.Date{1n+year, 1n, 1n}) == D.next(D.weekday(D.Date{year, month, _})) : Nat}
          %Equal.sym(Nat, month, 12n, N.Nat.le_both_ways(month, 12n, h2, N.Nat.not_lt_gives_le(month, 12n, eb))) :
            {D.weekday(D.Date{1n+year, 1n, 1n}) == D.next(D.weekday(D.Date{year, _, D.month_length(D.from_zero(_), D.leap(year))})) : Nat}
          Equal.cong(Nat, Nat, x => D.next(x), D.shift(D.year_shift(D.leap(year)), D.eve(year)), D.shift(D.days_before_month(12n, D.leap(year)), D.eve(year)),
            a_year_moves_the_day_on(D.leap(year), D.eve(year)))

def Laws.the_day_after_is_the_next_day_of_the_week(date, h):
  match date:
    case D.Date{year, month, day}:
      the_next_day.either(Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))), Nat.is_lt(month, 12n), year, month, day, {==}, {==},
        B.Bool.and_l(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))))), h),
        B.Bool.and_l(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year)))),
          B.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))))), h)),
        B.Bool.and_r(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))),
          B.Bool.and_r(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year)))),
            B.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))))), h))))

# The same three ways, for the day after being a day of the calendar.
law the_next_day.is_a_day:
  for +a: Bool
  for +b: Bool
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for ea: {Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))) == a : Bool}
  for eb: {Nat.is_lt(month, 12n) == b : Bool}
  for h1: {Nat.is_le(1n, month) == True{} : Bool}
  for h2: {Nat.is_le(month, 12n) == True{} : Bool}
  {D.real(D.roll(a, b, year, month, day)) == True{} : Bool}

def the_next_day.is_a_day(a, b, year, month, day, ea, eb, h1, h2):
  match a:
    case True{}:
      B.Bool.and_true(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, D.month_length(D.from_zero(month), D.leap(year))))), h1,
        B.Bool.and_true(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, D.month_length(D.from_zero(month), D.leap(year)))), h2,
          B.Bool.and_true(Nat.is_le(1n, 1n+day), Nat.is_le(1n+day, D.month_length(D.from_zero(month), D.leap(year))), N.Nat.zero_le(day),
            Equal.trans(Bool, Nat.is_le(1n+day, D.month_length(D.from_zero(month), D.leap(year))), Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))), True{}, N.Nat.lt_is_succ_le(day, D.month_length(D.from_zero(month), D.leap(year))), ea))))
    case False{}:
      match b:
        case True{}:
          B.Bool.and_true(Nat.is_le(1n, 1n+month), Bool.and(Nat.is_le(1n+month, 12n), Bool.and(Nat.is_le(1n, 1n), Nat.is_le(1n, D.month_length(month, D.leap(year))))), N.Nat.zero_le(month),
            B.Bool.and_true(Nat.is_le(1n+month, 12n), Bool.and(Nat.is_le(1n, 1n), Nat.is_le(1n, D.month_length(month, D.leap(year)))),
              Equal.trans(Bool, Nat.is_le(1n+month, 12n), Nat.is_lt(month, 12n), True{}, N.Nat.lt_is_succ_le(month, 12n), eb),
              every_month_has_a_day(month, D.leap(year))))
        case False{}:
          {==}

def Laws.the_day_after_is_a_day_of_the_calendar(date, h):
  match date:
    case D.Date{year, month, day}:
      the_next_day.is_a_day(Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))), Nat.is_lt(month, 12n), year, month, day, {==}, {==},
        B.Bool.and_l(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))))), h),
        B.Bool.and_l(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year)))),
          B.Bool.and_r(Nat.is_le(1n, month), Bool.and(Nat.is_le(month, 12n), Bool.and(Nat.is_le(1n, day), Nat.is_le(day, D.month_length(D.from_zero(month), D.leap(year))))), h)))

def Laws.any_number_of_days_on_the_day_of_the_week_is_the_calendars(days, date, h):
  match days:
    case 0n:
      {==}
    case 1n+fewer:
      Equal.trans(Nat,
        D.weekday(D.ahead(fewer, D.tomorrow(date))),
        Laws.on(fewer, D.weekday(D.tomorrow(date))),
        Laws.on(fewer, D.next(D.weekday(date))),
        Laws.any_number_of_days_on_the_day_of_the_week_is_the_calendars(fewer, D.tomorrow(date), Laws.the_day_after_is_a_day_of_the_calendar(date, h)),
        Equal.cong(Nat, Nat, x => Laws.on(fewer, x), D.weekday(D.tomorrow(date)), D.next(D.weekday(date)), Laws.the_day_after_is_the_next_day_of_the_week(date, h)))

def Laws.after_sunday_comes_monday():
  {==}


# Later days
# ----------

law the_day_after_is_later_whichever_way:
  for a: Bool
  for b: Bool
  for +year: Nat
  for +month: Nat
  for +day: Nat
  {D.earlier(D.Date{year, month, day}, D.roll(a, b, year, month, day)) == True{} : Bool}

def the_day_after_is_later_whichever_way(a, b, year, month, day):
  match a:
    case True{}:
      Equal.trans(Bool, lex(year, year, lex(month, month, Nat.is_lt(day, 1n+day))), lex(month, month, Nat.is_lt(day, 1n+day)), True{},
        lex_of_the_same_part(year, lex(month, month, Nat.is_lt(day, 1n+day))),
        Equal.trans(Bool, lex(month, month, Nat.is_lt(day, 1n+day)), Nat.is_lt(day, 1n+day), True{},
          lex_of_the_same_part(month, Nat.is_lt(day, 1n+day)),
          N.Nat.lt_succ(day)))
    case False{}:
      match b:
        case True{}:
          Equal.trans(Bool, lex(year, year, lex(month, 1n+month, Nat.is_lt(day, 1n))), lex(month, 1n+month, Nat.is_lt(day, 1n)), True{},
            lex_of_the_same_part(year, lex(month, 1n+month, Nat.is_lt(day, 1n))),
            B.Bool.or_l(Nat.is_lt(month, 1n+month), Bool.and(Nat.is_eq(month, 1n+month), Nat.is_lt(day, 1n)), N.Nat.lt_succ(month)))
        case False{}:
          B.Bool.or_l(Nat.is_lt(year, 1n+year), Bool.and(Nat.is_eq(year, 1n+year), lex(month, 1n, Nat.is_lt(day, 1n))), N.Nat.lt_succ(year))

def Laws.the_day_after_is_later(date):
  match date:
    case D.Date{year, month, day}:
      the_day_after_is_later_whichever_way(Nat.is_lt(day, D.month_length(D.from_zero(month), D.leap(year))), Nat.is_lt(month, 12n), year, month, day)

def Laws.any_number_of_days_on_is_later(n, date, h):
  match n:
    case 0n:
      Laws.the_day_after_is_later(date)
    case 1n+fewer:
      Laws.a_day_before_an_earlier_day_is_before(date, D.tomorrow(date), D.ahead(1n+fewer, D.tomorrow(date)),
        Laws.the_day_after_is_later(date),
        Laws.any_number_of_days_on_is_later(fewer, D.tomorrow(date), Laws.the_day_after_is_a_day_of_the_calendar(date, h)))

# Leap years in general, and the months a leap year leaves alone
# ---------------------------------------------------------------

law or_the_other_way_round:
  for +a: Bool
  for +b: Bool
  {Bool.or(a, b) == Bool.or(b, a) : Bool}

def or_the_other_way_round(a, b):
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} False{}:
      {==}
    case True{} True{}:
      {==}

def Laws.a_leap_year_is_one_divided_by_4_and_not_by_100_or_by_400(year):
  or_the_other_way_round(Nat.is_eq(Nat.mod(year, 400n), 0n), Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))))

def Laws.a_month_other_than_february_is_as_long_in_a_leap_year(month, h):
  match month:
    case 0n:
      {==}
    case 1n+a:
      match a:
        case 0n:
          Empty.absurd({D.month_length(1n, True{}) == D.month_length(1n, False{}) : Nat}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h)))
        case 1n+b:
          match b:
            case 0n:
              {==}
            case 1n+c:
              match c:
                case 0n:
                  {==}
                case 1n+d:
                  match d:
                    case 0n:
                      {==}
                    case 1n+e:
                      match e:
                        case 0n:
                          {==}
                        case 1n+f:
                          match f:
                            case 0n:
                              {==}
                            case 1n+g:
                              match g:
                                case 0n:
                                  {==}
                                case 1n+h:
                                  match h:
                                    case 0n:
                                      {==}
                                    case 1n+i:
                                      match i:
                                        case 0n:
                                          {==}
                                        case 1n+j:
                                          match j:
                                            case 0n:
                                              {==}
                                            case 1n+k:
                                              {==}

# The parts the calendar is made of
# ---------------------------------

def Laws.counting_on_no_days_leaves_the_day_of_the_week(weekday):
  {==}

def Laws.three_days_after_a_friday_is_a_monday():
  {==}

def Laws.february_is_one_day_longer_in_a_leap_year():
  {==}

def Laws.february_of_an_ordinary_year_has_28_days():
  {==}

def Laws.january_is_month_0():
  {==}

def Laws.december_is_month_11():
  {==}

def Laws.an_ordinary_year_moves_the_day_of_the_week_on_by_1():
  {==}

def Laws.a_leap_year_moves_the_day_of_the_week_on_by_2():
  {==}

def Laws.rolling_on_within_a_month_adds_a_day():
  {==}

def Laws.rolling_on_from_the_end_of_a_month_begins_the_next():
  {==}

def Laws.rolling_on_from_the_end_of_a_year_begins_the_next():
  {==}

# Business days
# -------------

def Laws.a_day_from_monday_to_friday_is_not_a_weekend_day(weekday, h):
  match weekday:
    case 0n:
      {==}
    case 1n+a:
      match a:
        case 0n:
          {==}
        case 1n+b:
          match b:
            case 0n:
              {==}
            case 1n+c:
              match c:
                case 0n:
                  {==}
                case 1n+d:
                  match d:
                    case 0n:
                      {==}
                    case 1n+e:
                      Empty.absurd({D.weekend(5n+e) == False{} : Bool}, B.Bool.false_is_not_true(h))

def Laws.saturday_is_a_weekend_day():
  {==}

def Laws.sunday_is_a_weekend_day():
  {==}

def Laws.a_date_is_the_same_as_itself(date):
  match date:
    case D.Date{year, month, day}:
      B.Bool.and_true(Nat.is_eq(year, year), Bool.and(Nat.is_eq(month, month), Nat.is_eq(day, day)), N.Nat.is_eq_refl(year),
        B.Bool.and_true(Nat.is_eq(month, month), Nat.is_eq(day, day), N.Nat.is_eq_refl(month), N.Nat.is_eq_refl(day)))

def Laws.a_date_of_another_year_is_not_the_same():
  {==}

def Laws.a_date_of_another_month_is_not_the_same():
  {==}

def Laws.a_date_of_another_day_is_not_the_same():
  {==}

def Laws.nothing_is_listed_in_an_empty_list(date):
  {==}

def Laws.a_date_in_the_list_is_listed(date, before, after):
  match before:
    case Nil{}:
      %Equal.sym(Bool, D.same(date, date), True{}, Laws.a_date_is_the_same_as_itself(date)) :
        {Bool.or(_, D.listed(date, after)) == True{} : Bool}
      {==}
    case d <> rest:
      B.Bool.or_r(D.same(date, d), D.listed(date, Laws.joined(rest, date <> after)), Laws.a_date_in_the_list_is_listed(date, rest, after))

def Laws.a_date_not_in_the_list_is_not_listed():
  {==}

def Laws.a_saturday_is_never_a_business_day(date, holidays):
  {==}

def Laws.a_sunday_is_never_a_business_day(date, holidays):
  {==}

def Laws.a_listed_bank_holiday_is_never_a_business_day(weekday, date, before, after):
  B.Bool.not_or_r(D.weekend(weekday), D.listed(date, Laws.joined(before, date <> after)), Laws.a_date_in_the_list_is_listed(date, before, after))

def Laws.a_day_that_is_neither_is_a_business_day(weekday, date, holidays, h1, h2):
  %Equal.sym(Bool, D.weekend(weekday), False{}, h1) :
    {Bool.not(Bool.or(_, D.listed(date, holidays))) == True{} : Bool}
  %Equal.sym(Bool, D.listed(date, holidays), False{}, h2) :
    {Bool.not(Bool.or(False{}, _)) == True{} : Bool}
  {==}

# Finding a day
# -------------

def Laws.nothing_found_stays_nothing():
  {==}

def Laws.a_day_found_is_one_more_day_on(found):
  {==}

def Laws.no_day_is_found_in_an_empty_list(wanted):
  {==}

def Laws.a_day_that_does_not_count_moves_the_place_on(rest, wanted):
  {==}

def Laws.the_first_day_counting_is_the_first_day_found(rest):
  {==}

def Laws.the_second_counting_day_of_the_four_is_the_fourth():
  {==}

def Laws.no_day_is_found_when_too_few_count():
  {==}

# The calendar, case by case
# --------------------------

def Laws.january_has_31_days():
  {==}

def Laws.february_has_28_days():
  {==}

def Laws.march_has_31_days():
  {==}

def Laws.april_has_30_days():
  {==}

def Laws.may_has_31_days():
  {==}

def Laws.june_has_30_days():
  {==}

def Laws.july_has_31_days():
  {==}

def Laws.august_has_31_days():
  {==}

def Laws.september_has_30_days():
  {==}

def Laws.october_has_31_days():
  {==}

def Laws.november_has_30_days():
  {==}

def Laws.december_has_31_days():
  {==}

def Laws.february_has_29_days_in_a_leap_year():
  {==}

def Laws.the_year_2000_is_a_leap_year():
  {==}

def Laws.the_year_2024_is_a_leap_year():
  {==}

def Laws.the_year_2025_is_not_a_leap_year():
  {==}

def Laws.the_year_2028_is_a_leap_year():
  {==}

def Laws.the_year_2100_is_not_a_leap_year():
  {==}

def Laws.the_year_2400_is_a_leap_year():
  {==}

def Laws.the_year_2024_written_in_full_is_a_leap_year():
  {==}

def Laws.the_year_2100_written_in_full_is_not_a_leap_year():
  {==}

def Laws.the_year_2400_written_in_full_is_a_leap_year():
  {==}

def Laws.the_31st_of_january_is_a_day():
  {==}

def Laws.the_31st_of_april_is_not_a_day():
  {==}

def Laws.the_29th_of_february_2024_is_a_day():
  {==}

def Laws.the_29th_of_february_2025_is_not_a_day():
  {==}

def Laws.the_29th_of_february_2000_is_a_day():
  {==}

def Laws.the_29th_of_february_2100_is_not_a_day():
  {==}

def Laws.the_31st_of_december_is_a_day():
  {==}

def Laws.month_0_is_not_a_month():
  {==}

def Laws.month_13_is_not_a_month():
  {==}

def Laws.day_0_is_not_a_day():
  {==}

def Laws.the_first_day_of_2000_was_a_saturday():
  {==}

def Laws.the_rules_for_reimbursing_scam_victims_began_on_a_monday():
  {==}

def Laws.the_31st_of_december_2025_is_a_wednesday():
  {==}

def Laws.the_29th_of_february_2028_is_a_tuesday():
  {==}

def Laws.the_12th_of_march_is_before_the_13th():
  {==}

def Laws.the_31st_of_december_is_before_the_1st_of_january():
  {==}

def Laws.the_1st_of_january_is_not_before_the_31st_of_december_before():
  {==}

def Laws.a_later_day_of_an_earlier_month_is_before_an_earlier_day_of_a_later_month():
  {==}

def Laws.the_same_day_is_no_later_than_itself():
  {==}

def Laws.the_13th_is_not_no_later_than_the_12th():
  {==}

def Laws.the_day_after_28_february_2024():
  {==}

def Laws.the_day_after_28_february_2025():
  {==}

def Laws.the_day_after_28_february_2100():
  {==}

def Laws.the_day_after_30_april():
  {==}

def Laws.the_day_after_31_december_2025():
  {==}

def Laws.the_day_after_31_december_2099():
  {==}

def Laws.thirty_days_after_the_1st_of_april_is_the_1st_of_may():
  {==}

def Laws.three_hundred_and_sixty_five_days_after_the_1st_of_march_2024_is_the_1st_of_march_2025():
  {==}
