# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve; the arithmetic they need is in NAT.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ./NAT.bend as N

# One week's earnings
# -------------------

# For a weekly figure of whole pence the test is plain "more than the limit".
law week_test:
  for +limit: Nat
  for +pence: Nat
  {M.over(limit, M.Amount{pence, 1n}) == Nat.is_lt(limit, pence) : Bool}

def week_test(limit, pence):
  %Equal.sym(Nat, Nat.add(limit, 0n), limit, N.Nat.add_zero_r(limit)) : {Nat.is_le(1n+_, pence) == Nat.is_lt(limit, pence) : Bool}
  N.Nat.lt_is_succ_le(limit, pence)

def Laws.exceeded_is_strict(limit, pence):
  week_test(limit, pence)

law income:
  for +rate: Nat
  for +limit: Nat
  for +pence: Nat
  for +answer: Bool
  for e: {Nat.is_lt(limit, pence) == answer : Bool}
  {M.week_income(rate, limit, pence) == Nat.add(pence, M.Week.allowance(rate, answer)) : Nat}

def income(rate, limit, pence, answer, e):
  %e : {M.week_income(rate, limit, pence) == Nat.add(pence, M.Week.allowance(rate, _)) : Nat}
  %week_test(limit, pence) : {M.week_income(rate, limit, pence) == Nat.add(pence, M.Week.allowance(rate, _)) : Nat}
  {==}

def Laws.any_excess_loses_the_whole_allowance(rate, limit, excess):
  Equal.trans(Nat,
    M.week_income(rate, limit, 1n+Nat.add(limit, excess)),
    Nat.add(1n+Nat.add(limit, excess), 0n),
    1n+Nat.add(limit, excess),
    income(rate, limit, 1n+Nat.add(limit, excess), True{}, N.Nat.lt_succ_add(limit, excess)),
    N.Nat.add_zero_r(1n+Nat.add(limit, excess)))

def Laws.exactly_the_limit_keeps_the_allowance(rate, limit):
  income(rate, limit, limit, False{}, N.Nat.le_gives_not_lt(limit, limit, N.Nat.le_refl(limit)))

law worse_case:
  for +rate: Nat
  for +pence: Nat
  for +extra: Nat
  for +answer: Bool
  {Nat.is_lt(Nat.add(Nat.add(pence, extra), M.Week.allowance(rate, answer)), Nat.add(pence, rate))
    == Bool.and(answer, Nat.is_lt(extra, rate)) : Bool}

def worse_case(rate, pence, extra, answer):
  match answer:
    case True{}:
      %Equal.sym(Nat, Nat.add(Nat.add(pence, extra), 0n), Nat.add(pence, extra), N.Nat.add_zero_r(Nat.add(pence, extra))) :
        {Nat.is_lt(_, Nat.add(pence, rate)) == Nat.is_lt(extra, rate) : Bool}
      N.Nat.lt_cancel_add(pence, extra, rate)
    case False{}:
      N.Nat.le_gives_not_lt(Nat.add(pence, rate), Nat.add(Nat.add(pence, extra), rate),
        N.Nat.add_le_add(pence, Nat.add(pence, extra), rate, rate,
          N.Nat.le_add_right(pence, pence, extra, N.Nat.le_refl(pence)), N.Nat.le_refl(rate)))

def Laws.worse_off_exactly_when(rate, limit, pence, extra, h):
  %Equal.sym(Nat, M.week_income(rate, limit, pence), Nat.add(pence, rate),
    income(rate, limit, pence, False{}, N.Nat.le_gives_not_lt(pence, limit, h))) :
    {Nat.is_lt(M.week_income(rate, limit, Nat.add(pence, extra)), _)
      == Bool.and(Nat.is_lt(limit, Nat.add(pence, extra)), Nat.is_lt(extra, rate)) : Bool}
  %Equal.sym(Nat, M.week_income(rate, limit, Nat.add(pence, extra)), Nat.add(Nat.add(pence, extra), M.Week.allowance(rate, Nat.is_lt(limit, Nat.add(pence, extra)))),
    income(rate, limit, Nat.add(pence, extra), Nat.is_lt(limit, Nat.add(pence, extra)), {==})) :
    {Nat.is_lt(_, Nat.add(pence, rate)) == Bool.and(Nat.is_lt(limit, Nat.add(pence, extra)), Nat.is_lt(extra, rate)) : Bool}
  worse_case(rate, pence, extra, Nat.is_lt(limit, Nat.add(pence, extra)))

law still_over:
  for +limit: Nat
  for +pence: Nat
  for +extra: Nat
  for h: {Nat.is_lt(limit, pence) == True{} : Bool}
  {Nat.is_lt(limit, Nat.add(pence, extra)) == True{} : Bool}

def still_over(limit, pence, extra, h):
  %N.Nat.lt_is_succ_le(limit, Nat.add(pence, extra)) : {_ == True{} : Bool}
  N.Nat.le_add_right(1n+limit, pence, extra,
    Equal.trans(Bool, Nat.is_le(1n+limit, pence), Nat.is_lt(limit, pence), True{}, N.Nat.lt_is_succ_le(limit, pence), h))

def Laws.already_over_a_rise_never_costs(rate, limit, pence, extra, h):
  +over = h
  %Equal.sym(Nat, M.week_income(rate, limit, pence), Nat.add(pence, 0n), income(rate, limit, pence, True{}, over)) :
    {Nat.is_lt(M.week_income(rate, limit, Nat.add(pence, extra)), _) == False{} : Bool}
  %Equal.sym(Nat, M.week_income(rate, limit, Nat.add(pence, extra)), Nat.add(Nat.add(pence, extra), 0n),
    income(rate, limit, Nat.add(pence, extra), True{}, still_over(limit, pence, extra, over))) :
    {Nat.is_lt(_, Nat.add(pence, 0n)) == False{} : Bool}
  N.Nat.le_gives_not_lt(Nat.add(pence, 0n), Nat.add(Nat.add(pence, extra), 0n),
    N.Nat.add_le_add(pence, Nat.add(pence, extra), 0n, 0n,
      N.Nat.le_add_right(pence, pence, extra, N.Nat.le_refl(pence)), {==}))

# The limit going up
# ------------------

def Laws.between_old_and_new_limit_the_old_one_catches(old, pence, h):
  Equal.trans(Bool, M.over(old, M.Amount{pence, 1n}), Nat.is_lt(old, pence), True{}, week_test(old, pence), h)

def Laws.between_old_and_new_limit_the_new_one_does_not(new, pence, h):
  Equal.trans(Bool, M.over(new, M.Amount{pence, 1n}), Nat.is_lt(new, pence), False{}, week_test(new, pence),
    N.Nat.le_gives_not_lt(pence, new, h))

# Pay periods
# -----------

def Laws.a_week_or_less_is_not_scaled(days, pence, weeks, h):
  %Equal.sym(Bool, Nat.is_le(days, 7n), True{}, h) : {M.days_amount(_, pence, days) == M.Amount{pence, 1n} : M.Amount}
  {==}

# m weeks' wages within the limit, over m times the length, are not over.
law steady_is_within:
  for +m: Nat
  for +limit: Nat
  for +wage: Nat
  for h: {Nat.is_le(wage, limit) == True{} : Bool}
  {Nat.is_le(Nat.mul(1n+m, 1n+limit), Nat.mul(1n+m, wage)) == False{} : Bool}

def steady_is_within(m, limit, wage, h):
  Equal.trans(Bool,
    Nat.is_le(Nat.mul(1n+m, 1n+limit), Nat.mul(1n+m, wage)), Nat.is_le(1n+limit, wage), False{},
    N.Nat.le_cancel_mul(m, 1n+limit, wage),
    Equal.trans(Bool, Nat.is_le(1n+limit, wage), Nat.is_lt(limit, wage), False{},
      N.Nat.lt_is_succ_le(limit, wage), N.Nat.le_gives_not_lt(wage, limit, h)))

def Laws.a_28_day_pay_is_never_over(limit, wage, weeks, h):
  %Equal.sym(Nat, Nat.mul(7n, Nat.mul(4n, wage)), Nat.mul(28n, wage), N.Nat.mul_assoc(7n, 4n, wage)) :
    {Nat.is_le(Nat.mul(28n, 1n+limit), _) == False{} : Bool}
  steady_is_within(27n, limit, wage, h)

def Laws.a_35_day_pay_is_never_over(limit, wage, weeks, h):
  %Equal.sym(Nat, Nat.mul(7n, Nat.mul(5n, wage)), Nat.mul(35n, wage), N.Nat.mul_assoc(7n, 5n, wage)) :
    {Nat.is_le(Nat.mul(35n, 1n+limit), _) == False{} : Bool}
  steady_is_within(34n, limit, wage, h)

def Laws.five_weeks_pay_as_a_month(limit, wage, weeks):
  %Equal.sym(Nat, Nat.mul(12n, Nat.mul(5n, wage)), Nat.mul(60n, wage), N.Nat.mul_assoc(12n, 5n, wage)) :
    {Nat.is_le(Nat.mul(52n, 1n+limit), _) == Nat.is_le(Nat.mul(52n, 1n+limit), Nat.mul(60n, wage)) : Bool}
  {==}

# The calendar for one payment
# ----------------------------

def zeros(weeks: Nat) -> +List<M.Amount>:
  match weeks:
    case 0n:
      Nil{}
    case 1n+w:
      M.Amount{0n, 1n} <> zeros(w)

# `before` empty weeks, `held` weeks of x, `after` empty weeks.
def shape(before: Nat, held: Nat, after: Nat, +x: M.Amount) -> +List<M.Amount>:
  match before held:
    case 1n+b _:
      M.Amount{0n, 1n} <> shape(b, held, after, x)
    case 0n 1n+k:
      x <> shape(0n, k, after, x)
    case 0n 0n:
      zeros(after)

law blank_is_zeros:
  for +weeks: Nat
  {M.week_amounts(M.blank(weeks)) == zeros(weeks) : +List<M.Amount>}

def blank_is_zeros(weeks):
  match weeks:
    case 0n:
      {==}
    case 1n+w:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => M.Amount{0n, 1n} <> r, M.week_amounts(M.blank(w)), zeros(w), blank_is_zeros(w))

law placed:
  for +before: Nat
  for +held: Nat
  for +after: Nat
  for +entry: M.Entry
  {M.week_amounts(M.place(M.blank(Nat.add(before, Nat.add(held, after))), before, held, entry))
    == shape(before, held, after, M.week_amount([entry])) : +List<M.Amount>}

def placed(before, held, after, entry):
  match before held after:
    case 1n+b _ _:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => M.Amount{0n, 1n} <> r,
        M.week_amounts(M.place(M.blank(Nat.add(b, Nat.add(held, after))), b, held, entry)),
        shape(b, held, after, M.week_amount([entry])),
        placed(b, held, after, entry))
    case 0n 1n+k _:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => M.week_amount([entry]) <> r,
        M.week_amounts(M.place(M.blank(Nat.add(k, after)), 0n, k, entry)),
        shape(0n, k, after, M.week_amount([entry])),
        placed(0n, k, after, entry))
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+a:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => M.Amount{0n, 1n} <> r, M.week_amounts(M.blank(a)), zeros(a), blank_is_zeros(a))

law caught_zeros:
  for +limit: Nat
  for +weeks: Nat
  {M.count(M.judge(Laws.same_limit(weeks, limit), zeros(weeks), Laws.no_marks(weeks))) == 0n : Nat}

def caught_zeros(limit, weeks):
  match weeks:
    case 0n:
      {==}
    case 1n+w:
      caught_zeros(limit, w)

law caught_shape:
  for +limit: Nat
  for +before: Nat
  for +held: Nat
  for +after: Nat
  for +x: M.Amount
  for +answer: Bool
  for +e: {M.over(limit, x) == answer : Bool}
  {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit), shape(before, held, after, x), Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
    == Laws.lost_if(answer, held) : Nat}

law lost_none:
  for +answer: Bool
  {0n == Laws.lost_if(answer, 0n) : Nat}

def lost_none(answer):
  match answer:
    case True{}:
      {==}
    case False{}:
      {==}

def caught_shape(limit, before, held, after, x, answer, e):
  match before held answer:
    case 1n+b _ _:
      caught_shape(limit, b, held, after, x, answer, e)
    case 0n 0n _:
      Equal.trans(Nat, M.count(M.judge(Laws.same_limit(after, limit), zeros(after), Laws.no_marks(after))), 0n, Laws.lost_if(answer, 0n),
        caught_zeros(limit, after), lost_none(answer))
    case 0n 1n+k True{}:
      %Equal.sym(Bool, M.over(limit, x), True{}, e) :
        {M.count(_ <> M.judge(Laws.same_limit(Nat.add(k, after), limit), shape(0n, k, after, x), Laws.no_marks(Nat.add(k, after)))) == 1n+k : Nat}
      Equal.cong(Nat, Nat, n => 1n+n,
        M.count(M.judge(Laws.same_limit(Nat.add(k, after), limit), shape(0n, k, after, x), Laws.no_marks(Nat.add(k, after)))), k,
        caught_shape(limit, 0n, k, after, x, True{}, e))
    case 0n 1n+k False{}:
      %Equal.sym(Bool, M.over(limit, x), False{}, e) :
        {M.count(_ <> M.judge(Laws.same_limit(Nat.add(k, after), limit), shape(0n, k, after, x), Laws.no_marks(Nat.add(k, after)))) == 0n : Nat}
      caught_shape(limit, 0n, k, after, x, False{}, e)

law length_same_limit:
  for +weeks: Nat
  for +limit: Nat
  {List.length(&2, Nat, Laws.same_limit(weeks, limit)) == weeks : Nat}

def length_same_limit(weeks, limit):
  match weeks:
    case 0n:
      {==}
    case 1n+w:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Nat, Laws.same_limit(w, limit)), w, length_same_limit(w, limit))

# Choosing no step changes nothing, whether or not averaging is open.
law no_steps:
  for +allowed: Bool
  for +amounts: +List<M.Amount>
  for +absent: +List<Bool>
  {M.averaged_if(allowed, Nil{}, amounts, absent) == amounts : +List<M.Amount>}

def no_steps(allowed, amounts, absent):
  match allowed:
    case True{}:
      {==}
    case False{}:
      {==}

# One payment, not averaged: the weeks caught are the weeks it is placed in, if it is over.
law one_payment:
  for +limit: Nat
  for +pay: M.Pay
  for +before: Nat
  for +held: Nat
  for +after: Nat
  for +x: M.Amount
  for hf: {M.Pay.first_week(pay, [pay]) == before : Nat}
  for hw: {M.Pay.weeks(pay) == held : Nat}
  for hx: {M.week_amount([M.Pay.entry(pay)]) == x : M.Amount}
  {Laws.caught(limit, Nat.add(before, Nat.add(held, after)), Laws.no_facts(), Nil{}, [pay])
    == Laws.lost_if(M.over(limit, x), held) : Nat}

def one_payment(limit, pay, before, held, after, x, hf, hw, hx):
  %Equal.sym(Nat, List.length(&2, Nat, Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit)), Nat.add(before, Nat.add(held, after)), length_same_limit(Nat.add(before, Nat.add(held, after)), limit)) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit),
        M.averaged(Laws.no_facts(), Nil{}, Laws.no_marks(Nat.add(before, Nat.add(held, after))), M.earnings([pay], _)),
        Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  %Equal.sym(+List<M.Amount>,
    M.averaged(Laws.no_facts(), Nil{}, Laws.no_marks(Nat.add(before, Nat.add(held, after))), M.earnings([pay], Nat.add(before, Nat.add(held, after)))),
    M.earnings([pay], Nat.add(before, Nat.add(held, after))),
    no_steps(M.permitted(Laws.no_facts(), Nil{}, M.earnings([pay], Nat.add(before, Nat.add(held, after)))), M.earnings([pay], Nat.add(before, Nat.add(held, after))), Laws.no_marks(Nat.add(before, Nat.add(held, after))))) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit), _, Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  %Equal.sym(Nat, M.Pay.first_week(pay, [pay]), before, hf) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit),
        M.week_amounts(M.place(M.blank(Nat.add(before, Nat.add(held, after))), _, M.Pay.weeks(pay), M.Pay.entry(pay))),
        Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  %Equal.sym(Nat, M.Pay.weeks(pay), held, hw) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit),
        M.week_amounts(M.place(M.blank(Nat.add(before, Nat.add(held, after))), before, _, M.Pay.entry(pay))),
        Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  %Equal.sym(+List<M.Amount>,
    M.week_amounts(M.place(M.blank(Nat.add(before, Nat.add(held, after))), before, held, M.Pay.entry(pay))),
    shape(before, held, after, M.week_amount([M.Pay.entry(pay)])),
    placed(before, held, after, M.Pay.entry(pay))) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit), _, Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  %Equal.sym(M.Amount, M.week_amount([M.Pay.entry(pay)]), x, hx) :
    {M.count(M.judge(Laws.same_limit(Nat.add(before, Nat.add(held, after)), limit), shape(before, held, after, _), Laws.no_marks(Nat.add(before, Nat.add(held, after)))))
      == Laws.lost_if(M.over(limit, x), held) : Nat}
  caught_shape(limit, before, held, after, x, M.over(limit, x), {==})

# A salary due in one week and next due `1+extra` weeks later counts for that many.
law gap:
  for +due: Nat
  for +weeks: Nat
  {Nat.sub(Nat.add(due, weeks), due) == weeks : Nat}

def gap(due, weeks):
  match due weeks:
    case 0n 0n:
      {==}
    case 0n 1n+w:
      {==}
    case 1n+d _:
      gap(d, weeks)

law at_least_one:
  for +n: Nat
  {Nat.max(1n, 1n+n) == 1n+n : Nat}

def at_least_one(n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

law salary_weeks:
  for +due: Nat
  for +extra: Nat
  {Nat.max(1n, Nat.sub(Nat.add(due, 1n+extra), due)) == 1n+extra : Nat}

def salary_weeks(due, extra):
  %Equal.sym(Nat, Nat.sub(Nat.add(due, 1n+extra), due), 1n+extra, gap(due, 1n+extra)) : {Nat.max(1n, _) == 1n+extra : Nat}
  at_least_one(extra)

def Laws.a_monthly_salary_catches_every_week_until_the_next(limit, pence, due, extra, after):
  one_payment(limit, Laws.month_salary(pence, due, 1n+extra), due, 1n+extra, after, M.Amount{Nat.mul(12n, pence), 52n},
    {==}, salary_weeks(due, extra), {==})

def Laws.the_same_money_added_to_a_month(limit, salary, bonus, due, extra, after, h):
  Equal.trans(Nat,
    Laws.caught(limit, Nat.add(due, Nat.add(1n+extra, after)), Laws.no_facts(), Nil{}, [Laws.month_salary(Nat.add(salary, bonus), due, 1n+extra)]),
    Laws.lost_if(M.over(limit, M.Amount{Nat.mul(12n, Nat.add(salary, bonus)), 52n}), 1n+extra),
    1n+extra,
    Laws.a_monthly_salary_catches_every_week_until_the_next(limit, Nat.add(salary, bonus), due, extra, after),
    Equal.cong(Bool, Nat, y => Laws.lost_if(y, 1n+extra), M.over(limit, M.Amount{Nat.mul(12n, Nat.add(salary, bonus)), 52n}), True{}, h))

# A payment with no period
# ------------------------

law comm:
  for +a: Nat
  for +b: Nat
  {Nat.add(a, b) == Nat.add(b, a) : Nat}

def comm(a, b):
  match a:
    case 0n:
      Equal.sym(Nat, Nat.add(b, 0n), b, N.Nat.add_zero_r(b))
    case 1n+p:
      %Equal.sym(Nat, Nat.add(b, 1n+p), 1n+Nat.add(b, p), N.Nat.add_succ_r(b, p)) : {1n+Nat.add(p, b) == _ : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(p, b), Nat.add(b, p), comm(p, b))

law one_less:
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(1n+a, b) == True{} : Bool}
  {Nat.is_le(a, b) == True{} : Bool}

def one_less(a, b, h):
  N.Nat.lt_to_le(a, b, Equal.trans(Bool, Nat.is_lt(a, b), Nat.is_le(1n+a, b), True{},
    Equal.sym(Bool, Nat.is_le(1n+a, b), Nat.is_lt(a, b), N.Nat.lt_is_succ_le(a, b)), h))

# The weeks, times the unit, never pass the money (with the part-filled unit counted).
law not_more:
  for +pence: Nat
  for +limit: Nat
  for +room: Nat
  for +h: {Nat.is_le(room, limit) == True{} : Bool}
  {Nat.is_le(Nat.add(Nat.mul(M.whole(pence, limit, room), 1n+limit), room), Nat.add(pence, limit)) == True{} : Bool}

def not_more(pence, limit, room, h):
  match pence room:
    case 0n _:
      h
    case 1n+p 0n:
      %Equal.sym(Nat, Nat.add(Nat.mul(1n+M.whole(p, limit, limit), 1n+limit), 0n), Nat.mul(1n+M.whole(p, limit, limit), 1n+limit), N.Nat.add_zero_r(Nat.mul(1n+M.whole(p, limit, limit), 1n+limit))) :
        {Nat.is_le(_, 1n+Nat.add(p, limit)) == True{} : Bool}
      %comm(Nat.mul(M.whole(p, limit, limit), 1n+limit), limit) : {Nat.is_le(_, Nat.add(p, limit)) == True{} : Bool}
      not_more(p, limit, limit, N.Nat.le_refl(limit))
    case 1n+p 1n+r:
      %Equal.sym(Nat, Nat.add(Nat.mul(M.whole(p, limit, r), 1n+limit), 1n+r), 1n+Nat.add(Nat.mul(M.whole(p, limit, r), 1n+limit), r), N.Nat.add_succ_r(Nat.mul(M.whole(p, limit, r), 1n+limit), r)) :
        {Nat.is_le(_, 1n+Nat.add(p, limit)) == True{} : Bool}
      not_more(p, limit, r, one_less(r, limit, h))

law flip:
  for +u: Nat
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_le(Nat.add(a, u), Nat.add(b, u)) == True{} : Bool}
  {Nat.is_le(Nat.add(u, a), Nat.add(u, b)) == True{} : Bool}

def flip(u, a, b, h):
  %comm(a, u) : {Nat.is_le(_, Nat.add(u, b)) == True{} : Bool}
  %comm(b, u) : {Nat.is_le(Nat.add(a, u), _) == True{} : Bool}
  h

def Laws.spread_weeks_are_not_more_than_the_money(pence, limit):
  Equal.trans(Bool,
    Nat.is_le(Nat.mul(M.whole(pence, limit, limit), 1n+limit), pence),
    Nat.is_le(Nat.add(limit, Nat.mul(M.whole(pence, limit, limit), 1n+limit)), Nat.add(limit, pence)),
    True{},
    Equal.sym(Bool,
      Nat.is_le(Nat.add(limit, Nat.mul(M.whole(pence, limit, limit), 1n+limit)), Nat.add(limit, pence)),
      Nat.is_le(Nat.mul(M.whole(pence, limit, limit), 1n+limit), pence),
      N.Nat.le_cancel_add(limit, Nat.mul(M.whole(pence, limit, limit), 1n+limit), pence)),
    flip(limit, Nat.mul(M.whole(pence, limit, limit), 1n+limit), pence, not_more(pence, limit, limit, N.Nat.le_refl(limit))))

law beyond:
  for +a: Nat
  for +r: Nat
  {Nat.is_lt(a, Nat.add(1n+Nat.add(a, 0n), r)) == True{} : Bool}

def beyond(a, r):
  match a:
    case 0n:
      {==}
    case 1n+p:
      beyond(p, r)

law flip_lt:
  for +u: Nat
  for +a: Nat
  for +b: Nat
  for h: {Nat.is_lt(Nat.add(a, u), Nat.add(b, u)) == True{} : Bool}
  {Nat.is_lt(Nat.add(u, a), Nat.add(u, b)) == True{} : Bool}

def flip_lt(u, a, b, h):
  %comm(a, u) : {Nat.is_lt(_, Nat.add(u, b)) == True{} : Bool}
  %comm(b, u) : {Nat.is_lt(Nat.add(a, u), _) == True{} : Bool}
  h

law not_fewer:
  for +pence: Nat
  for +limit: Nat
  for +room: Nat
  {Nat.is_lt(Nat.add(pence, limit), Nat.add(Nat.mul(1n+M.whole(pence, limit, room), 1n+limit), room)) == True{} : Bool}

def not_fewer(pence, limit, room):
  match pence room:
    case 0n _:
      beyond(limit, room)
    case 1n+p 0n:
      %Equal.sym(Nat, Nat.add(Nat.mul(2n+M.whole(p, limit, limit), 1n+limit), 0n), Nat.mul(2n+M.whole(p, limit, limit), 1n+limit), N.Nat.add_zero_r(Nat.mul(2n+M.whole(p, limit, limit), 1n+limit))) :
        {Nat.is_lt(1n+Nat.add(p, limit), _) == True{} : Bool}
      %comm(Nat.mul(1n+M.whole(p, limit, limit), 1n+limit), limit) : {Nat.is_lt(Nat.add(p, limit), _) == True{} : Bool}
      not_fewer(p, limit, limit)
    case 1n+p 1n+r:
      %Equal.sym(Nat, Nat.add(Nat.mul(1n+M.whole(p, limit, r), 1n+limit), 1n+r), 1n+Nat.add(Nat.mul(1n+M.whole(p, limit, r), 1n+limit), r), N.Nat.add_succ_r(Nat.mul(1n+M.whole(p, limit, r), 1n+limit), r)) :
        {Nat.is_lt(1n+Nat.add(p, limit), _) == True{} : Bool}
      not_fewer(p, limit, r)

def Laws.spread_weeks_are_not_one_fewer(pence, limit):
  Equal.trans(Bool,
    Nat.is_lt(pence, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit)),
    Nat.is_lt(Nat.add(limit, pence), Nat.add(limit, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit))),
    True{},
    Equal.sym(Bool,
      Nat.is_lt(Nat.add(limit, pence), Nat.add(limit, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit))),
      Nat.is_lt(pence, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit)),
      N.Nat.lt_cancel_add(limit, pence, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit))),
    flip_lt(limit, pence, Nat.mul(1n+M.whole(pence, limit, limit), 1n+limit), not_fewer(pence, limit, limit)))

law small_is_none:
  for +pence: Nat
  for +limit: Nat
  for +room: Nat
  for h: {Nat.is_le(pence, room) == True{} : Bool}
  {M.whole(pence, limit, room) == 0n : Nat}

def small_is_none(pence, limit, room, h):
  match pence room:
    case 0n _:
      {==}
    case 1n+p 0n:
      Empty.absurd({M.whole(1n+p, limit, 0n) == 0n : Nat}, N.Bool.false_is_not_true(h))
    case 1n+p 1n+r:
      small_is_none(p, limit, r, h)

def Laws.a_small_one_off_counts_for_no_week(limit, pence, h):
  small_is_none(pence, limit, limit, h)

law at_least_none:
  for +n: Nat
  {Nat.max(0n, n) == n : Nat}

def at_least_none(n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

# Spread over k weeks, with k times the unit not passing the money, every week is over.
law spread_is_over:
  for +limit: Nat
  for +pence: Nat
  for +k: Nat
  for h: {Nat.is_le(Nat.mul(k, 1n+limit), pence) == True{} : Bool}
  {Laws.lost_if(M.over(limit, M.Amount{pence, Nat.max(1n, k)}), k) == k : Nat}

def spread_is_over(limit, pence, k, h):
  match k:
    case 0n:
      Equal.sym(Nat, 0n, Laws.lost_if(M.over(limit, M.Amount{pence, 1n}), 0n), lost_none(M.over(limit, M.Amount{pence, 1n})))
    case 1n+j:
      %Equal.sym(Nat, Nat.max(1n, 1n+j), 1n+j, at_least_one(j)) : {Laws.lost_if(M.over(limit, M.Amount{pence, _}), 1n+j) == 1n+j : Nat}
      %Equal.sym(Bool, Nat.is_le(Nat.mul(1n+j, 1n+limit), pence), True{}, h) : {Laws.lost_if(_, 1n+j) == 1n+j : Nat}
      {==}

law spread_amount:
  for +limit: Nat
  for +pence: Nat
  for +due: Nat
  {M.week_amount([M.Pay.entry(Laws.one_off(pence, due, limit))]) == M.Amount{pence, Nat.max(1n, M.whole(pence, limit, limit))} : M.Amount}

def spread_amount(limit, pence, due):
  %at_least_none(M.whole(pence, limit, limit)) :
    {M.Amount{pence, Nat.max(1n, Nat.max(0n, M.whole(pence, limit, limit)))} == M.Amount{pence, Nat.max(1n, _)} : M.Amount}
  {==}

def Laws.a_one_off_catches_its_spread_weeks(limit, pence, due, after):
  Equal.trans(Nat,
    Laws.caught(limit, Nat.add(due, Nat.add(M.whole(pence, limit, limit), after)), Laws.no_facts(), Nil{}, [Laws.one_off(pence, due, limit)]),
    Laws.lost_if(M.over(limit, M.Amount{pence, Nat.max(1n, M.whole(pence, limit, limit))}), M.whole(pence, limit, limit)),
    M.whole(pence, limit, limit),
    one_payment(limit, Laws.one_off(pence, due, limit), due, M.whole(pence, limit, limit), after, M.Amount{pence, Nat.max(1n, M.whole(pence, limit, limit))},
      {==}, at_least_none(M.whole(pence, limit, limit)), spread_amount(limit, pence, due)),
    spread_is_over(limit, pence, M.whole(pence, limit, limit), Laws.spread_weeks_are_not_more_than_the_money(pence, limit)))

# The later of a week and a week before it is the later one.
law the_later_week_is_kept:
  for +later: Nat
  for +week: Nat
  for h: {Nat.is_lt(week, later) == True{} : Bool}
  {Nat.max(later, week) == later : Nat}

def the_later_week_is_kept(later, week, h):
  match later week:
    case 0n 0n:
      Empty.absurd({Nat.max(0n, 0n) == 0n : Nat}, N.Bool.false_is_not_true(h))
    case 0n 1n+w:
      Empty.absurd({Nat.max(0n, 1n+w) == 0n : Nat}, N.Bool.false_is_not_true(h))
    case 1n+l 0n:
      {==}
    case 1n+l 1n+w:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.max(l, w), l, the_later_week_is_kept(l, w, h))

# One salary and where a one-off has got to so far: if the salary's weeks cover the week
# the one-off is due, the one-off starts no sooner than they end ...
law a_salary_that_covers_the_week:
  for +pence: Nat
  for +due: Nat
  for +extra: Nat
  for +week: Nat
  for +so_far: Nat
  for h: {M.covers(due, 1n+extra, week) == True{} : Bool}
  {M.after_one(Laws.month_salary(pence, due, 1n+extra), 0n, week, so_far) == Nat.max(Nat.add(due, 1n+extra), so_far) : Nat}

def a_salary_that_covers_the_week(pence, due, extra, week, so_far, h):
  %Equal.sym(Nat, Nat.max(1n, Nat.sub(Nat.add(due, 1n+extra), due)), 1n+extra, salary_weeks(due, extra)) :
    {Bool.pick(Nat, M.covers(due, _, week), Nat.max(Nat.add(due, _), so_far), so_far) == Nat.max(Nat.add(due, 1n+extra), so_far) : Nat}
  %Equal.sym(Bool, M.covers(due, 1n+extra, week), True{}, h) :
    {Bool.pick(Nat, _, Nat.max(Nat.add(due, 1n+extra), so_far), so_far) == Nat.max(Nat.add(due, 1n+extra), so_far) : Nat}
  {==}

# ... and if they do not, it stays where it was.
law a_salary_that_does_not_cover_the_week:
  for +pence: Nat
  for +due: Nat
  for +extra: Nat
  for +week: Nat
  for +so_far: Nat
  for h: {M.covers(due, 1n+extra, week) == False{} : Bool}
  {M.after_one(Laws.month_salary(pence, due, 1n+extra), 0n, week, so_far) == so_far : Nat}

def a_salary_that_does_not_cover_the_week(pence, due, extra, week, so_far, h):
  %Equal.sym(Nat, Nat.max(1n, Nat.sub(Nat.add(due, 1n+extra), due)), 1n+extra, salary_weeks(due, extra)) :
    {Bool.pick(Nat, M.covers(due, _, week), Nat.max(Nat.add(due, _), so_far), so_far) == so_far : Nat}
  %Equal.sym(Bool, M.covers(due, 1n+extra, week), False{}, h) :
    {Bool.pick(Nat, _, Nat.max(Nat.add(due, 1n+extra), so_far), so_far) == so_far : Nat}
  {==}

# The two halves of "covers" arrive as Booleans, the second with its defining equation.
law covered_gives_the_end:
  for +from_due: Bool
  for +before_end: Bool
  for +end: Nat
  for +week: Nat
  for e: {Nat.is_lt(week, end) == before_end : Bool}
  for h: {Bool.and(from_due, before_end) == True{} : Bool}
  {Bool.pick(Nat, Bool.and(from_due, before_end), Nat.max(end, week), week) == end : Nat}

def covered_gives_the_end(from_due, before_end, end, week, e, h):
  match from_due before_end:
    case True{} True{}:
      the_later_week_is_kept(end, week, e)
    case True{} False{}:
      Empty.absurd({week == end : Nat}, N.Bool.false_is_not_true(h))
    case False{} _:
      Empty.absurd({week == end : Nat}, N.Bool.false_is_not_true(h))

def Laws.a_one_off_waits_for_the_salary_weeks_to_end(pence, bonus, limit, due, extra, week, h):
  %Equal.sym(Nat, Nat.max(1n, Nat.sub(Nat.add(due, 1n+extra), due)), 1n+extra, salary_weeks(due, extra)) :
    {Bool.pick(Nat, M.covers(due, _, week), Nat.max(Nat.add(due, _), week), week) == Nat.add(due, 1n+extra) : Nat}
  covered_gives_the_end(Nat.is_le(due, week), Nat.is_lt(week, Nat.add(due, 1n+extra)), Nat.add(due, 1n+extra), week, {==}, h)

def Laws.a_one_off_waits_for_the_last_of_two_salaries_to_end(first, second, bonus, limit, due_a, extra_a, due_b, extra_b, week, ha, hb):
  %Equal.sym(Nat, M.after_one(Laws.month_salary(second, due_b, 1n+extra_b), 0n, week, week), Nat.add(due_b, 1n+extra_b),
    Laws.a_one_off_waits_for_the_salary_weeks_to_end(second, bonus, limit, due_b, extra_b, week, hb)) :
    {M.after_one(Laws.month_salary(first, due_a, 1n+extra_a), 0n, week, _) == Nat.max(Nat.add(due_a, 1n+extra_a), Nat.add(due_b, 1n+extra_b)) : Nat}
  a_salary_that_covers_the_week(first, due_a, extra_a, week, Nat.add(due_b, 1n+extra_b), ha)

def Laws.a_salary_that_does_not_cover_the_week_moves_nothing(first, second, bonus, limit, due_a, extra_a, due_b, extra_b, week, ha, hb):
  %Equal.sym(Nat, M.after_one(Laws.month_salary(second, due_b, 1n+extra_b), 0n, week, week), week,
    a_salary_that_does_not_cover_the_week(second, due_b, extra_b, week, week, hb)) :
    {M.after_one(Laws.month_salary(first, due_a, 1n+extra_a), 0n, week, _) == Nat.add(due_a, 1n+extra_a) : Nat}
  Laws.a_one_off_waits_for_the_salary_weeks_to_end(first, bonus, limit, due_a, extra_a, week, ha)

# Regulation 8(2)
# ---------------

law is_itself:
  for +n: Nat
  {Nat.is_eq(n, n) == True{} : Bool}

def is_itself(n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      is_itself(m)

def Laws.a_second_regular_payment_adds_nothing(source, first, second):
  %Equal.sym(Bool, Nat.is_eq(source, source), True{}, is_itself(source)) :
    {M.total(first <> M.keep(Bool.or(_, False{}), second, Nil{})) == first : M.Amount}
  {==}

# Averaging
# ---------

def Laws.without_the_gateway_nothing_is_averaged(facts, steps, absent, amounts, h):
  match facts:
    case M.Facts{+irregular, +cycle}:
      %Equal.sym(Bool, M.gateway(M.Facts{irregular, cycle}, amounts), False{}, h) :
        {M.averaged_if(Bool.and(_, Bool.and(M.all_within(steps, List.length(&2, M.Amount, amounts)), M.permitted_steps(cycle, steps))), steps, amounts, absent)
          == amounts : +List<M.Amount>}
      {==}

law window_all:
  for +xs: +List<M.Amount>
  {M.window(xs, Laws.no_marks(List.length(&2, M.Amount, xs)), 0n, List.length(&2, M.Amount, xs), False{}) == xs : +List<M.Amount>}

def window_all(xs):
  match xs:
    case Nil{}:
      {==}
    case +a <> +more:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => a <> r,
        M.window(more, Laws.no_marks(List.length(&2, M.Amount, more)), 0n, List.length(&2, M.Amount, more), False{}), more,
        window_all(more))

def copies(n: Nat, +v: M.Amount) -> +List<M.Amount>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      v <> copies(m, v)

law overwrite_all:
  for +xs: +List<M.Amount>
  for +v: M.Amount
  {M.overwrite(xs, 0n, List.length(&2, M.Amount, xs), v) == copies(List.length(&2, M.Amount, xs), v) : +List<M.Amount>}

def overwrite_all(xs, v):
  match xs:
    case Nil{}:
      {==}
    case +a <> +more:
      Equal.cong(+List<M.Amount>, +List<M.Amount>, r => v <> r,
        M.overwrite(more, 0n, List.length(&2, M.Amount, more), v), copies(List.length(&2, M.Amount, more), v),
        overwrite_all(more, v))

law caught_copies:
  for +limit: Nat
  for +n: Nat
  for +v: M.Amount
  for +answer: Bool
  for +e: {M.over(limit, v) == answer : Bool}
  {M.count(M.judge(Laws.same_limit(n, limit), copies(n, v), Laws.no_marks(n))) == Laws.lost_if(answer, n) : Nat}

def caught_copies(limit, n, v, answer, e):
  match n answer:
    case 0n _:
      lost_none(answer)
    case 1n+m True{}:
      %Equal.sym(Bool, M.over(limit, v), True{}, e) :
        {M.count(_ <> M.judge(Laws.same_limit(m, limit), copies(m, v), Laws.no_marks(m))) == 1n+m : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, M.count(M.judge(Laws.same_limit(m, limit), copies(m, v), Laws.no_marks(m))), m,
        caught_copies(limit, m, v, True{}, e))
    case 1n+m False{}:
      %Equal.sym(Bool, M.over(limit, v), False{}, e) :
        {M.count(_ <> M.judge(Laws.same_limit(m, limit), copies(m, v), Laws.no_marks(m))) == 0n : Nat}
      caught_copies(limit, m, v, False{}, e)

def Laws.one_period_is_all_or_nothing(limit, amount, others, h):
  %Equal.sym(Bool, Nat.is_le(List.length(&2, M.Amount, amount <> others), List.length(&2, M.Amount, amount <> others)), True{},
    N.Nat.le_refl(List.length(&2, M.Amount, amount <> others))) :
    {M.count(M.judge(Laws.same_limit(List.length(&2, M.Amount, amount <> others), limit),
        M.averaged_if(Bool.and(M.gateway(Laws.no_facts(), amount <> others), Bool.and(Bool.and(_, True{}), True{})),
          [M.Step{False{}, 0n, List.length(&2, M.Amount, amount <> others), 0n, List.length(&2, M.Amount, amount <> others)}],
          amount <> others, Laws.no_marks(List.length(&2, M.Amount, amount <> others))),
        Laws.no_marks(List.length(&2, M.Amount, amount <> others))))
      == Laws.lost_if(M.over(limit, M.mean(amount <> others)), List.length(&2, M.Amount, amount <> others)) : Nat}
  %Equal.sym(Bool, M.gateway(Laws.no_facts(), amount <> others), True{}, h) :
    {M.count(M.judge(Laws.same_limit(List.length(&2, M.Amount, amount <> others), limit),
        M.averaged_if(Bool.and(_, True{}),
          [M.Step{False{}, 0n, List.length(&2, M.Amount, amount <> others), 0n, List.length(&2, M.Amount, amount <> others)}],
          amount <> others, Laws.no_marks(List.length(&2, M.Amount, amount <> others))),
        Laws.no_marks(List.length(&2, M.Amount, amount <> others))))
      == Laws.lost_if(M.over(limit, M.mean(amount <> others)), List.length(&2, M.Amount, amount <> others)) : Nat}
  %Equal.sym(+List<M.Amount>,
    M.window(amount <> others, Laws.no_marks(List.length(&2, M.Amount, amount <> others)), 0n, List.length(&2, M.Amount, amount <> others), False{}),
    amount <> others,
    window_all(amount <> others)) :
    {M.count(M.judge(Laws.same_limit(List.length(&2, M.Amount, amount <> others), limit),
        M.use(_, 0n, List.length(&2, M.Amount, amount <> others), amount <> others),
        Laws.no_marks(List.length(&2, M.Amount, amount <> others))))
      == Laws.lost_if(M.over(limit, M.mean(amount <> others)), List.length(&2, M.Amount, amount <> others)) : Nat}
  %Equal.sym(+List<M.Amount>,
    M.overwrite(amount <> others, 0n, List.length(&2, M.Amount, amount <> others), M.mean(amount <> others)),
    copies(List.length(&2, M.Amount, amount <> others), M.mean(amount <> others)),
    overwrite_all(amount <> others, M.mean(amount <> others))) :
    {M.count(M.judge(Laws.same_limit(List.length(&2, M.Amount, amount <> others), limit), _, Laws.no_marks(List.length(&2, M.Amount, amount <> others))))
      == Laws.lost_if(M.over(limit, M.mean(amount <> others)), List.length(&2, M.Amount, amount <> others)) : Nat}
  caught_copies(limit, List.length(&2, M.Amount, amount <> others), M.mean(amount <> others), M.over(limit, M.mean(amount <> others)), {==})

law le_trans:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {Nat.is_le(a, b) == True{} : Bool}
  for h2: {Nat.is_le(b, c) == True{} : Bool}
  {Nat.is_le(a, c) == True{} : Bool}

def le_trans(a, b, c, h1, h2):
  match a b c:
    case 0n _ _:
      N.Nat.zero_le(c)
    case 1n+x 0n _:
      Empty.absurd({Nat.is_le(1n+x, c) == True{} : Bool}, N.Bool.false_is_not_true(h1))
    case 1n+x 1n+y 0n:
      Empty.absurd({Nat.is_le(1n+x, 0n) == True{} : Bool}, N.Bool.false_is_not_true(h2))
    case 1n+x 1n+y 1n+z:
      le_trans(x, y, z, h1, h2)

law mul_le_left:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h: {Nat.is_le(a, b) == True{} : Bool}
  {Nat.is_le(Nat.mul(a, c), Nat.mul(b, c)) == True{} : Bool}

def mul_le_left(a, b, c, h):
  match a b:
    case 0n _:
      N.Nat.zero_le(Nat.mul(b, c))
    case 1n+x 0n:
      Empty.absurd({Nat.is_le(Nat.mul(1n+x, c), 0n) == True{} : Bool}, N.Bool.false_is_not_true(h))
    case 1n+x 1n+y:
      Equal.trans(Bool, Nat.is_le(Nat.add(c, Nat.mul(x, c)), Nat.add(c, Nat.mul(y, c))), Nat.is_le(Nat.mul(x, c), Nat.mul(y, c)), True{},
        N.Nat.le_cancel_add(c, Nat.mul(x, c), Nat.mul(y, c)), mul_le_left(x, y, c, h))

law mul_le_right:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for +h: {Nat.is_le(b, c) == True{} : Bool}
  {Nat.is_le(Nat.mul(a, b), Nat.mul(a, c)) == True{} : Bool}

def mul_le_right(a, b, c, h):
  match a:
    case 0n:
      {==}
    case 1n+x:
      N.Nat.add_le_add(b, c, Nat.mul(x, b), Nat.mul(x, c), h, mul_le_right(x, b, c, h))

def Laws.leaving_a_week_out_never_lowers_the_average(limit, num, den, fewer, more, hle, hover):
  le_trans(Nat.mul(Nat.mul(den, fewer), 1n+limit), Nat.mul(Nat.mul(den, more), 1n+limit), num,
    mul_le_left(Nat.mul(den, fewer), Nat.mul(den, more), 1n+limit, mul_le_right(den, fewer, more, hle)),
    hover)

# Settled by working them out
# ---------------------------

def Laws.the_bonus_apart_catches_one_week():
  {==}

def Laws.the_bonus_in_the_month_catches_four():
  {==}

def Laws.a_little_high_unaveraged():
  {==}

def Laws.a_little_high_averaged():
  {==}

def Laws.one_big_week_unaveraged():
  {==}

def Laws.one_big_week_averaged():
  {==}

def Laws.ten_weeks_unaveraged():
  {==}

def Laws.ten_weeks_in_pairs():
  {==}

def Laws.ten_weeks_in_fives():
  {==}

def Laws.ten_weeks_all_together():
  {==}

def Laws.ten_weeks_looking_back_five():
  {==}

# Settled by the definitions themselves
# -------------------------------------

def Laws.the_week_before_decides(limit, limits, amount, amounts, flags):
  {==}

def Laws.a_disregarded_week_never_counts(limit, limits, amount, amounts, flags):
  {==}

def Laws.monthly_is_times_12_over_52(limit, pence, weeks):
  {==}

def Laws.three_monthly_is_times_4_over_52(limit, pence, weeks):
  {==}

def Laws.yearly_is_over_52(limit, pence, weeks):
  {==}

def Laws.longer_than_a_week_is_times_7_over_days(limit, more, pence, weeks):
  {==}

def Laws.two_employers_add_up(first, second):
  {==}

def Laws.with_a_cycle_no_other_period(cycle, first, weeks, from, span):
  {==}

def Laws.without_a_cycle_no_cycle_average(first, weeks, from, span):
  {==}

def Laws.unlike_periods_reach_19p():
  {==}

def Laws.unlike_periods_do_not_reach_20p():
  {==}

def Laws.a_tenth_and_a_fourteenth_are_put_over_seventy():
  {==}

def Laws.a_28th_and_a_35th_are_put_over_140():
  {==}

def Laws.a_bonus_from_another_employer_is_not_moved(salary, bonus, limit, week, due, extra):
  {==}

def Laws.arrears_are_added_to_the_regular_pay(source, regular, back):
  {==}

def Laws.two_changes_open_averaging():
  {==}

# Whole cycles, and periods within the weeks given
# ------------------------------------------------

law and_false:
  for a: Bool
  {Bool.and(a, False{}) == False{} : Bool}

def and_false(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.only_a_whole_cycle_is_allowed(cycle, first, weeks, from, span, h):
  %Equal.sym(Bool, Nat.is_eq(weeks, cycle), False{}, h) :
    {Bool.and(Nat.is_le(1n, cycle), _) == False{} : Bool}
  and_false(Nat.is_le(1n, cycle))

def Laws.a_period_running_past_the_weeks_given_is_not_averaged(facts, by_cycle, first, weeks, from, span, absent, amounts, h):
  match facts:
    case M.Facts{+irregular, +cycle}:
      %Equal.sym(Bool, Nat.is_le(Nat.add(first, weeks), List.length(&2, M.Amount, amounts)), False{},
        N.Nat.lt_gives_not_le(List.length(&2, M.Amount, amounts), Nat.add(first, weeks), h)) :
        {M.averaged_if(Bool.and(M.gateway(M.Facts{irregular, cycle}, amounts),
            Bool.and(Bool.and(_, True{}), M.permitted_steps(cycle, [M.Step{by_cycle, first, weeks, from, span}]))),
          [M.Step{by_cycle, first, weeks, from, span}], amounts, absent) == amounts : +List<M.Amount>}
      %Equal.sym(Bool, Bool.and(M.gateway(M.Facts{irregular, cycle}, amounts), False{}), False{},
        and_false(M.gateway(M.Facts{irregular, cycle}, amounts))) :
        {M.averaged_if(_, [M.Step{by_cycle, first, weeks, from, span}], amounts, absent) == amounts : +List<M.Amount>}
      {==}

# One lasting change
# ------------------

law same_itself:
  for +a: M.Amount
  {M.same(a, a) == True{} : Bool}

def same_itself(a):
  match a:
    case M.Amount{+num, +den}:
      is_itself(Nat.mul(num, den))

law steady:
  for +x: M.Amount
  for +n: Nat
  {M.changes(List.replicate(M.Amount, n, x)) == 0n : Nat}

def steady(x, n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      match m:
        case 0n:
          {==}
        case 1n+k:
          %Equal.sym(Bool, M.same(x, x), True{}, same_itself(x)) :
            {Nat.add(Bool.pick(Nat, _, 0n, 1n), M.changes(List.replicate(M.Amount, 1n+k, x))) == 0n : Nat}
          steady(x, 1n+k)

law one_step_is_less_than_two:
  for b: Bool
  {Nat.is_le(2n, Nat.add(Bool.pick(Nat, b, 0n, 1n), 0n)) == False{} : Bool}

def one_step_is_less_than_two(b):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

law lasting:
  for +earlier: M.Amount
  for +later: M.Amount
  for +first: Nat
  for +rest: Nat
  {Nat.is_le(2n, M.changes(List.append(&2, M.Amount, List.replicate(M.Amount, first, earlier), List.replicate(M.Amount, rest, later))))
    == False{} : Bool}

def lasting(earlier, later, first, rest):
  match first:
    case 0n:
      %Equal.sym(Nat, M.changes(List.replicate(M.Amount, rest, later)), 0n, steady(later, rest)) :
        {Nat.is_le(2n, _) == False{} : Bool}
      {==}
    case 1n+p:
      match p:
        case 0n:
          match rest:
            case 0n:
              {==}
            case 1n+k:
              %Equal.sym(Nat, M.changes(List.replicate(M.Amount, 1n+k, later)), 0n, steady(later, 1n+k)) :
                {Nat.is_le(2n, Nat.add(Bool.pick(Nat, M.same(earlier, later), 0n, 1n), _)) == False{} : Bool}
              one_step_is_less_than_two(M.same(earlier, later))
        case 1n+q:
          %Equal.sym(Bool, M.same(earlier, earlier), True{}, same_itself(earlier)) :
            {Nat.is_le(2n, Nat.add(Bool.pick(Nat, _, 0n, 1n),
              M.changes(List.append(&2, M.Amount, List.replicate(M.Amount, 1n+q, earlier), List.replicate(M.Amount, rest, later))))) == False{} : Bool}
          lasting(earlier, later, 1n+q, rest)

def Laws.one_lasting_change_does_not_open_averaging(earlier, later, first, rest):
  lasting(earlier, later, first, rest)

# Absences
# --------

law kept_as_left_out:
  for b: Bool
  for +a: M.Amount
  for +rest: +List<M.Amount>
  {M.keep(b, a, rest) == Laws.left_out(b, a, rest) : +List<M.Amount>}

def kept_as_left_out(b, a, rest):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.in_a_cycle_other_absences_are_left_out(amounts, absent):
  match amounts absent:
    case a <> more b <> others:
      %Laws.in_a_cycle_other_absences_are_left_out(more, others) :
        {M.keep(b, a, M.window(more, others, 0n, List.length(&2, M.Amount, more), True{})) == Laws.left_out(b, a, _) : +List<M.Amount>}
      kept_as_left_out(b, a, M.window(more, others, 0n, List.length(&2, M.Amount, more), True{}))
    case Nil{} Nil{}:
      {==}
    case Nil{} b <> others:
      {==}
    case a <> more Nil{}:
      {==}

def Laws.outside_a_cycle_every_week_stays_in(amounts, absent):
  match amounts absent:
    case a <> more b <> others:
      %Laws.outside_a_cycle_every_week_stays_in(more, others) :
        {a <> M.window(more, others, 0n, List.length(&2, M.Amount, more), False{}) == a <> _ : +List<M.Amount>}
      {==}
    case Nil{} Nil{}:
      {==}
    case Nil{} b <> others:
      {==}
    case a <> more Nil{}:
      {==}

# The money
# ---------

def Laws.the_allowance_goes_for_each_week(rate, answers):
  match answers:
    case Nil{}:
      {==}
    case True{} <> rest:
      %Laws.the_allowance_goes_for_each_week(rate, rest) :
        {Nat.mul(1n+M.count(rest), rate) == Nat.add(rate, _) : Nat}
      {==}
    case False{} <> rest:
      Laws.the_allowance_goes_for_each_week(rate, rest)

def Laws.every_average_is_taken_from_the_figures_as_paid(one, two, paid, absent, current):
  {==}
