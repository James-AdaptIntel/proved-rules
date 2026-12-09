# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claim
# they serve; the arithmetic they need is in NAT.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ./NAT.bend as N

# The assessment
# --------------

def Laws.a_vulnerable_victim_is_not_refused_for_lack_of_caution(negligent):
  match negligent:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.gross_negligence_refuses_a_victim_who_was_not_vulnerable(fraud, dispute, unlawful, late):
  {==}

def Laws.with_no_ground_found_the_claim_is_reimbursable(vulnerable):
  match vulnerable:
    case True{}:
      {==}
    case False{}:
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

def Laws.two_firms_and_a_vulnerable_victim():
  {==}

def Laws.two_firms_and_another_victim():
  {==}

def Laws.a_refused_claim_above_the_maximum():
  {==}

def Laws.a_loss_just_above_the_maximum():
  {==}

def Laws.a_loss_smaller_than_the_excess():
  {==}

def Laws.a_loss_smaller_than_the_excess_for_a_vulnerable_victim():
  {==}

def Laws.fraud_by_the_victim_refuses_even_a_vulnerable_victim(vulnerable, negligent, dispute, unlawful, late):
  N.Bool.not_or_r(M.caution_exception(negligent, vulnerable), Bool.or(True{}, Bool.or(dispute, Bool.or(unlawful, late))), {==})

def Laws.a_private_civil_dispute_refuses(vulnerable, negligent, fraud, unlawful, late):
  N.Bool.not_or_r(M.caution_exception(negligent, vulnerable), Bool.or(fraud, Bool.or(True{}, Bool.or(unlawful, late))),
    N.Bool.or_r(fraud, Bool.or(True{}, Bool.or(unlawful, late)), {==}))

def Laws.an_unlawful_purpose_refuses(vulnerable, negligent, fraud, dispute, late):
  N.Bool.not_or_r(M.caution_exception(negligent, vulnerable), Bool.or(fraud, Bool.or(dispute, Bool.or(True{}, late))),
    N.Bool.or_r(fraud, Bool.or(dispute, Bool.or(True{}, late)),
      N.Bool.or_r(dispute, Bool.or(True{}, late), {==})))

def Laws.a_report_after_13_months_refuses(vulnerable, negligent, fraud, dispute, unlawful):
  N.Bool.not_or_r(M.caution_exception(negligent, vulnerable), Bool.or(fraud, Bool.or(dispute, Bool.or(unlawful, True{}))),
    N.Bool.or_r(fraud, Bool.or(dispute, Bool.or(unlawful, True{})),
      N.Bool.or_r(dispute, Bool.or(unlawful, True{}),
        N.Bool.or_r(unlawful, True{}, {==}))))

# A refused claim
# ---------------

def Laws.a_refused_claim_requires_nothing(found, maximum, maximum_excess, chosen, sent, h):
  match found:
    case M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Bool, M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), False{}, h) :
        {M.if_reimbursable(_, M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent))) == 0n : Nat}
      {==}

def Laws.a_refused_claim_takes_no_excess(found, maximum, maximum_excess, chosen, sent, h):
  match found:
    case M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Bool, M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), False{}, h) :
        {M.if_reimbursable(_, Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), M.capped(maximum, M.total(sent)))) == 0n : Nat}
      {==}

# With nothing to share, a contribution is nought ...
law nothing_to_share_out:
  for +whole: Bool
  for +value: Nat
  for +sent: Nat
  {M.proportion(whole, 0n, value, sent) == 0n : Nat}

def nothing_to_share_out(whole, value, sent):
  match whole:
    case True{}:
      N.Nat.div_zero(2n)
    case False{}:
      N.Nat.div_zero(Nat.mul(2n, value))

law nothing_to_share:
  for +value: Nat
  for +sent: Nat
  {M.contribution(0n, value, sent) == 0n : Nat}

def nothing_to_share(value, sent):
  match value:
    case 0n:
      {==}
    case 1n+v:
      nothing_to_share_out(Nat.is_eq(sent, 1n+v), 1n+v, sent)

# ... and so is every contribution.
law nothing_shared:
  for +value: Nat
  for +sent: +List<Nat>
  {M.total(M.contributions(0n, value, sent)) == 0n : Nat}

def nothing_shared(value, sent):
  match sent:
    case Nil{}:
      {==}
    case s <> rest:
      %Equal.sym(Nat, M.contribution(0n, value, s), 0n, nothing_to_share(value, s)) :
        {Nat.add(_, M.total(M.contributions(0n, value, rest))) == 0n : Nat}
      nothing_shared(value, rest)

def Laws.a_refused_claim_draws_no_contribution(found, maximum, maximum_excess, sent, h):
  match found:
    case M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Bool, M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), False{}, h) :
        {M.total(M.contributions(M.if_reimbursable(_, M.shared(vulnerable, maximum, maximum_excess, M.total(sent))), M.total(sent), sent)) == 0n : Nat}
      nothing_shared(M.total(sent), sent)

def Laws.a_refused_claim_counts_nothing_as_above_the_maximum(found, maximum, sent, h):
  %Equal.sym(Bool, M.reimbursable(found), False{}, h) :
    {M.if_reimbursable(_, M.above_maximum(maximum, M.total(sent))) == 0n : Nat}
  {==}

# The amount
# ----------

# What holds of an amount holds of it when it may also be nought.
law if_le:
  for ok: Bool
  for x: Nat
  for +y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(M.if_reimbursable(ok, x), y) == True{} : Bool}

def if_le(ok, x, y, h):
  match ok:
    case True{}:
      h
    case False{}:
      N.Nat.zero_le(y)

law if_mono:
  for ok: Bool
  for x: Nat
  for y: Nat
  for h: {Nat.is_le(x, y) == True{} : Bool}
  {Nat.is_le(M.if_reimbursable(ok, x), M.if_reimbursable(ok, y)) == True{} : Bool}

def if_mono(ok, x, y, h):
  match ok:
    case True{}:
      h
    case False{}:
      {==}

law if_nought:
  for ok: Bool
  {M.if_reimbursable(ok, 0n) == 0n : Nat}

def if_nought(ok):
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.never_more_than_the_maximum(found, maximum, maximum_excess, chosen, sent):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_le(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent)), maximum,
        N.Nat.le_trans(
          Nat.sub(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen)),
          Nat.min(M.total(sent), maximum), maximum,
          N.Nat.sub_le(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen)),
          N.Nat.min_le_r(M.total(sent), maximum)))

def Laws.never_more_than_the_loss(found, maximum, maximum_excess, chosen, sent):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_le(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent)), M.total(sent),
        N.Nat.le_trans(
          Nat.sub(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen)),
          Nat.min(M.total(sent), maximum), M.total(sent),
          N.Nat.sub_le(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen)),
          N.Nat.min_le_l(M.total(sent), maximum)))

law allowed_is_within_the_maximum_excess:
  for vulnerable: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_allowed(vulnerable, maximum_excess, chosen), maximum_excess) == True{} : Bool}

def allowed_is_within_the_maximum_excess(vulnerable, maximum_excess, chosen):
  match vulnerable:
    case True{}:
      N.Nat.zero_le(maximum_excess)
    case False{}:
      N.Nat.min_le_r(chosen, maximum_excess)

def Laws.the_excess_is_never_more_than_the_maximum_excess(found, maximum, maximum_excess, chosen, sent):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_le(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), M.capped(maximum, M.total(sent))), maximum_excess,
        N.Nat.le_trans(
          Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), M.capped(maximum, M.total(sent))),
          M.excess_allowed(vulnerable, maximum_excess, chosen), maximum_excess,
          N.Nat.min_le_l(M.excess_allowed(vulnerable, maximum_excess, chosen), M.capped(maximum, M.total(sent))),
          allowed_is_within_the_maximum_excess(vulnerable, maximum_excess, chosen)))

def Laws.a_vulnerable_victim_pays_no_excess(negligent, fraud, dispute, unlawful, late, maximum, maximum_excess, chosen, sent):
  if_nought(M.reimbursable(M.Found{True{}, negligent, fraud, dispute, unlawful, late}))

def Laws.a_vulnerable_victim_is_paid_the_loss_up_to_the_maximum(negligent, maximum, maximum_excess, chosen, sent):
  %Equal.sym(Bool, M.reimbursable(M.Found{True{}, negligent, False{}, False{}, False{}, False{}}), True{},
    Laws.a_vulnerable_victim_is_not_refused_for_lack_of_caution(negligent)) :
    {M.if_reimbursable(_, Nat.sub(Nat.min(M.total(sent), maximum), 0n)) == Nat.min(M.total(sent), maximum) : Nat}
  N.Nat.sub_zero(Nat.min(M.total(sent), maximum))

def Laws.the_payment_and_the_excess_make_the_loss_up_to_the_maximum(found, maximum, maximum_excess, chosen, sent, h):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Bool, M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), True{}, h) :
        {Nat.add(
            M.if_reimbursable(_, Nat.sub(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen))),
            M.if_reimbursable(_, Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), Nat.min(M.total(sent), maximum))))
          == Nat.min(M.total(sent), maximum) : Nat}
      N.Nat.sub_add_min(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen))

def Laws.up_to_the_maximum_and_above_it_make_the_loss(maximum, value):
  N.Nat.min_add_sub(value, maximum)

def Laws.the_payment_the_excess_and_the_part_above_the_maximum_make_the_loss(found, maximum, maximum_excess, chosen, sent, h):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Bool, M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), True{}, h) :
        {Nat.add(Nat.add(
            M.if_reimbursable(_, Nat.sub(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen))),
            M.if_reimbursable(_, Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), Nat.min(M.total(sent), maximum)))),
            M.if_reimbursable(_, Nat.sub(M.total(sent), maximum)))
          == M.total(sent) : Nat}
      %Equal.sym(Nat,
        Nat.add(Nat.sub(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen)),
                Nat.min(M.excess_allowed(vulnerable, maximum_excess, chosen), Nat.min(M.total(sent), maximum))),
        Nat.min(M.total(sent), maximum),
        N.Nat.sub_add_min(Nat.min(M.total(sent), maximum), M.excess_allowed(vulnerable, maximum_excess, chosen))) :
        {Nat.add(_, Nat.sub(M.total(sent), maximum)) == M.total(sent) : Nat}
      N.Nat.min_add_sub(M.total(sent), maximum)

def Laws.at_or_above_the_maximum_the_excess_comes_off_the_maximum(maximum, maximum_excess, chosen, sent, h):
  %Equal.sym(Nat, Nat.min(M.total(sent), maximum), maximum, N.Nat.min_when_ge(M.total(sent), maximum, h)) :
    {Nat.sub(_, Nat.min(chosen, maximum_excess)) == Nat.sub(maximum, Nat.min(chosen, maximum_excess)) : Nat}
  {==}

def Laws.within_the_maximum_with_no_excess_the_whole_loss(vulnerable, maximum, maximum_excess, sent, h):
  match vulnerable:
    case True{}:
      Equal.trans(Nat, Nat.sub(Nat.min(M.total(sent), maximum), 0n), Nat.min(M.total(sent), maximum), M.total(sent),
        N.Nat.sub_zero(Nat.min(M.total(sent), maximum)), N.Nat.min_when_le(M.total(sent), maximum, h))
    case False{}:
      Equal.trans(Nat, Nat.sub(Nat.min(M.total(sent), maximum), 0n), Nat.min(M.total(sent), maximum), M.total(sent),
        N.Nat.sub_zero(Nat.min(M.total(sent), maximum)), N.Nat.min_when_le(M.total(sent), maximum, h))

def Laws.a_bigger_loss_never_gives_less(found, maximum, maximum_excess, chosen, smaller, bigger, h):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_mono(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(smaller)),
        M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(bigger)),
        N.Nat.sub_le_mono(
          Nat.min(M.total(smaller), maximum),
          Nat.min(M.total(bigger), maximum),
          M.excess_allowed(vulnerable, maximum_excess, chosen),
          N.Nat.min_le_mono(M.total(smaller), M.total(bigger), maximum, h)))

law a_bigger_choice_allows_no_less:
  for vulnerable: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  for +extra: Nat
  {Nat.is_le(M.excess_allowed(vulnerable, maximum_excess, chosen), M.excess_allowed(vulnerable, maximum_excess, Nat.add(chosen, extra))) == True{} : Bool}

def a_bigger_choice_allows_no_less(vulnerable, maximum_excess, chosen, extra):
  match vulnerable:
    case True{}:
      {==}
    case False{}:
      N.Nat.min_le_mono(chosen, Nat.add(chosen, extra), maximum_excess, N.Nat.le_add_right(chosen, chosen, extra, N.Nat.le_refl(chosen)))

def Laws.a_bigger_excess_never_gives_more(found, maximum, maximum_excess, chosen, extra, sent):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_mono(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        M.amount(vulnerable, maximum, maximum_excess, Nat.add(chosen, extra), M.total(sent)),
        M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent)),
        N.Nat.sub_le_anti(Nat.min(M.total(sent), maximum),
          M.excess_allowed(vulnerable, maximum_excess, chosen),
          M.excess_allowed(vulnerable, maximum_excess, Nat.add(chosen, extra)),
          a_bigger_choice_allows_no_less(vulnerable, maximum_excess, chosen, extra)))

# The receiving firms' contributions
# ----------------------------------

def Laws.what_is_shared_is_the_lower_of_the_two_each_less_the_maximum_excess(maximum, maximum_excess, value):
  %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
    {Nat.sub(Nat.min(value, maximum), _) == Nat.min(Nat.sub(value, maximum_excess), Nat.sub(maximum, maximum_excess)) : Nat}
  N.Nat.sub_min(value, maximum, maximum_excess)

def Laws.a_vulnerable_victims_claim_is_shared_without_the_deduction(maximum, maximum_excess, value):
  N.Nat.sub_zero(Nat.min(value, maximum))

def Laws.a_vulnerable_victims_firms_share_the_loss_up_to_the_maximum(negligent, maximum, maximum_excess, sent):
  %Equal.sym(Bool, M.reimbursable(M.Found{True{}, negligent, False{}, False{}, False{}, False{}}), True{},
    Laws.a_vulnerable_victim_is_not_refused_for_lack_of_caution(negligent)) :
    {M.contributions(M.if_reimbursable(_, Nat.sub(Nat.min(M.total(sent), maximum), 0n)), M.total(sent), sent)
      == M.contributions(Nat.min(M.total(sent), maximum), M.total(sent), sent) : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(Nat.min(M.total(sent), maximum), 0n), Nat.min(M.total(sent), maximum), N.Nat.sub_zero(Nat.min(M.total(sent), maximum))) :
    {M.contributions(_, M.total(sent), sent) == M.contributions(Nat.min(M.total(sent), maximum), M.total(sent), sent) : +List<Nat>}
  {==}

def Laws.another_victims_firms_share_it_less_the_maximum_excess(maximum, maximum_excess, sent):
  %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
    {M.contributions(Nat.sub(Nat.min(M.total(sent), maximum), _), M.total(sent), sent)
      == M.contributions(Nat.sub(Nat.min(M.total(sent), maximum), maximum_excess), M.total(sent), sent) : +List<Nat>}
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

# From 2 * c <= base: c * (2 * w) <= base * w, with w at least 1.
law scaled_le:
  for +c: Nat
  for +base: Nat
  for +v: Nat
  for h: {Nat.is_le(Nat.mul(2n, c), base) == True{} : Bool}
  {Nat.is_le(Nat.mul(c, Nat.mul(2n, 1n+v)), Nat.mul(base, 1n+v)) == True{} : Bool}

def scaled_le(c, base, v, h):
  %Equal.sym(Nat, Nat.mul(c, Nat.mul(2n, 1n+v)), Nat.mul(1n+v, Nat.mul(2n, c)), N.Nat.two_shuffle(c, 1n+v)) :
    {Nat.is_le(_, Nat.mul(base, 1n+v)) == True{} : Bool}
  %Equal.sym(Nat, Nat.mul(base, 1n+v), Nat.mul(1n+v, base), N.Nat.mul_comm(base, 1n+v)) :
    {Nat.is_le(Nat.mul(1n+v, Nat.mul(2n, c)), _) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(Nat.mul(1n+v, Nat.mul(2n, c)), Nat.mul(1n+v, base)), Nat.is_le(Nat.mul(2n, c), base), N.Nat.le_cancel_mul(v, Nat.mul(2n, c), base)) :
    {_ == True{} : Bool}
  h

# From base < 2 * (c + 1): base * w < (c + 1) * (2 * w), with w at least 1.
law scaled_lt:
  for +c: Nat
  for +base: Nat
  for +v: Nat
  for h: {Nat.is_lt(base, Nat.mul(2n, 1n+c)) == True{} : Bool}
  {Nat.is_lt(Nat.mul(base, 1n+v), Nat.mul(1n+c, Nat.mul(2n, 1n+v))) == True{} : Bool}

def scaled_lt(c, base, v, h):
  %Equal.sym(Nat, Nat.mul(1n+c, Nat.mul(2n, 1n+v)), Nat.mul(1n+v, Nat.mul(2n, 1n+c)), N.Nat.two_shuffle(1n+c, 1n+v)) :
    {Nat.is_lt(Nat.mul(base, 1n+v), _) == True{} : Bool}
  %Equal.sym(Nat, Nat.mul(base, 1n+v), Nat.mul(1n+v, base), N.Nat.mul_comm(base, 1n+v)) :
    {Nat.is_lt(_, Nat.mul(1n+v, Nat.mul(2n, 1n+c))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(Nat.mul(1n+v, base), Nat.mul(1n+v, Nat.mul(2n, 1n+c))), Bool.not(Nat.is_le(Nat.mul(1n+v, Nat.mul(2n, 1n+c)), Nat.mul(1n+v, base))),
    N.Nat.lt_is_not_le(Nat.mul(1n+v, base), Nat.mul(1n+v, Nat.mul(2n, 1n+c)))) :
    {_ == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(Nat.mul(1n+v, Nat.mul(2n, 1n+c)), Nat.mul(1n+v, base)), Nat.is_le(Nat.mul(2n, 1n+c), base), N.Nat.le_cancel_mul(v, Nat.mul(2n, 1n+c), base)) :
    {Bool.not(_) == True{} : Bool}
  %N.Nat.lt_is_not_le(base, Nat.mul(2n, 1n+c)) : {_ == True{} : Bool}
  h

# Half of what is shared, a fraction dropped: twice it is not more than what is shared ...
law half_is_not_more:
  for +base: Nat
  {Nat.is_le(Nat.mul(2n, Nat.div(base, 2n)), base) == True{} : Bool}

def half_is_not_more(base):
  %N.Nat.mul_comm(Nat.div(base, 2n), 2n) : {Nat.is_le(_, base) == True{} : Bool}
  N.Nat.div_not_more(base, 1n)

# ... and twice one more than it is more than what is shared.
law half_is_not_one_fewer:
  for +base: Nat
  {Nat.is_lt(base, Nat.mul(2n, 1n+Nat.div(base, 2n))) == True{} : Bool}

def half_is_not_one_fewer(base):
  %N.Nat.mul_comm(1n+Nat.div(base, 2n), 2n) : {Nat.is_lt(base, _) == True{} : Bool}
  N.Nat.div_not_one_fewer(base, 1n)

# The two ways of working a contribution out both keep within the proportion of half.
# whole is the answer to "was this firm sent the whole claim?", and e says so.
law either_way_not_more:
  for +whole: Bool
  for +base: Nat
  for +v: Nat
  for +sent: Nat
  for e: {Nat.is_eq(sent, 1n+v) == whole : Bool}
  {Nat.is_le(Nat.mul(M.proportion(whole, base, 1n+v, sent), Nat.mul(2n, 1n+v)), Nat.mul(base, sent)) == True{} : Bool}

def either_way_not_more(whole, base, v, sent, e):
  match whole:
    case True{}:
      %Equal.sym(Nat, sent, 1n+v, N.Nat.is_eq_true(sent, 1n+v, e)) :
        {Nat.is_le(Nat.mul(Nat.div(base, 2n), Nat.mul(2n, 1n+v)), Nat.mul(base, _)) == True{} : Bool}
      scaled_le(Nat.div(base, 2n), base, v, half_is_not_more(base))
    case False{}:
      N.Nat.div_not_more(Nat.mul(base, sent), Nat.add(v, Nat.add(1n+v, 0n)))

law either_way_not_one_fewer:
  for +whole: Bool
  for +base: Nat
  for +v: Nat
  for +sent: Nat
  for e: {Nat.is_eq(sent, 1n+v) == whole : Bool}
  {Nat.is_lt(Nat.mul(base, sent), Nat.mul(1n+M.proportion(whole, base, 1n+v, sent), Nat.mul(2n, 1n+v))) == True{} : Bool}

def either_way_not_one_fewer(whole, base, v, sent, e):
  match whole:
    case True{}:
      %Equal.sym(Nat, sent, 1n+v, N.Nat.is_eq_true(sent, 1n+v, e)) :
        {Nat.is_lt(Nat.mul(base, _), Nat.mul(1n+Nat.div(base, 2n), Nat.mul(2n, 1n+v))) == True{} : Bool}
      scaled_lt(Nat.div(base, 2n), base, v, half_is_not_one_fewer(base))
    case False{}:
      N.Nat.div_not_one_fewer(Nat.mul(base, sent), Nat.add(v, Nat.add(1n+v, 0n)))

def Laws.no_firm_is_asked_for_more_than_its_proportion_of_half(base, value, sent):
  match value:
    case 0n:
      N.Nat.zero_le(Nat.mul(base, sent))
    case 1n+v:
      either_way_not_more(Nat.is_eq(sent, 1n+v), base, v, sent, {==})

def Laws.nor_for_a_whole_penny_less(base, value, sent):
  either_way_not_one_fewer(Nat.is_eq(sent, 1n+value), base, value, sent, {==})

def Laws.a_firm_sent_the_whole_claim_owes_half(base, value):
  %Equal.sym(Bool, Nat.is_eq(1n+value, 1n+value), True{}, N.Nat.is_eq_refl(1n+value)) :
    {M.proportion(_, base, 1n+value, 1n+value) == Nat.div(base, 2n) : Nat}
  {==}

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

# From base * w < (c + 1) * (2 * w), with w at least 1: base <= 2 * c + 1.
law odd_penny:
  for +c: Nat
  for +base: Nat
  for +v: Nat
  for h: {Nat.is_lt(Nat.mul(base, 1n+v), Nat.mul(1n+c, Nat.mul(2n, 1n+v))) == True{} : Bool}
  {Nat.is_le(base, 1n+Nat.mul(2n, c)) == True{} : Bool}

def odd_penny(c, base, v, h):
  %N.Nat.add_succ_r(c, Nat.add(c, 0n)) : {Nat.is_le(base, _) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(1n+base, Nat.mul(2n, 1n+c)), Nat.is_lt(base, Nat.mul(2n, 1n+c)), N.Nat.lt_is_succ_le(base, Nat.mul(2n, 1n+c))) :
    {_ == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(base, Nat.mul(2n, 1n+c)), Bool.not(Nat.is_le(Nat.mul(2n, 1n+c), base)), N.Nat.lt_is_not_le(base, Nat.mul(2n, 1n+c))) :
    {_ == True{} : Bool}
  %N.Nat.le_cancel_mul(v, Nat.mul(2n, 1n+c), base) : {Bool.not(_) == True{} : Bool}
  %N.Nat.lt_is_not_le(Nat.mul(1n+v, base), Nat.mul(1n+v, Nat.mul(2n, 1n+c))) : {_ == True{} : Bool}
  %N.Nat.mul_comm(base, 1n+v) : {Nat.is_lt(_, Nat.mul(1n+v, Nat.mul(2n, 1n+c))) == True{} : Bool}
  %N.Nat.two_shuffle(1n+c, 1n+v) : {Nat.is_lt(Nat.mul(base, 1n+v), _) == True{} : Bool}
  h

def Laws.one_receiving_firm_pays_no_more_than_half(base, value):
  halves(M.contribution(base, 1n+value, 1n+value), base, value,
    Laws.no_firm_is_asked_for_more_than_its_proportion_of_half(base, 1n+value, 1n+value))

def Laws.one_receiving_firm_pays_half_less_at_most_the_odd_penny(base, value):
  odd_penny(M.contribution(base, 1n+value, 1n+value), base, value,
    Laws.nor_for_a_whole_penny_less(base, value, 1n+value))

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
  for vulnerable: Bool
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_allowed(vulnerable, maximum_excess, chosen), M.excess_allowed(vulnerable, maximum_excess, maximum_excess)) == True{} : Bool}

def most_excess_shares_least(vulnerable, maximum_excess, chosen):
  match vulnerable:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, Nat.min(maximum_excess, maximum_excess), maximum_excess, N.Nat.min_same(maximum_excess)) :
        {Nat.is_le(Nat.min(chosen, maximum_excess), _) == True{} : Bool}
      N.Nat.min_le_r(chosen, maximum_excess)

def Laws.the_sending_firm_bears_at_least_half(found, maximum, maximum_excess, chosen, sent):
  match found:
    case M.Found{+vulnerable, +negligent, +fraud, +dispute, +unlawful, +late}:
      N.Nat.le_trans(
        Nat.mul(2n, M.total(M.contributions(
          M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.shared(vulnerable, maximum, maximum_excess, M.total(sent))),
          M.total(sent), sent))),
        M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.shared(vulnerable, maximum, maximum_excess, M.total(sent))),
        M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent))),
        no_more_than_half(
          M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.shared(vulnerable, maximum, maximum_excess, M.total(sent))),
          sent, M.total(sent), {==}),
        if_mono(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
          M.shared(vulnerable, maximum, maximum_excess, M.total(sent)),
          M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(sent)),
          N.Nat.sub_le_anti(Nat.min(M.total(sent), maximum),
            M.excess_allowed(vulnerable, maximum_excess, chosen),
            M.excess_allowed(vulnerable, maximum_excess, maximum_excess),
            most_excess_shares_least(vulnerable, maximum_excess, chosen))))

# The firms owe no more than the sending firm must pay.
law the_firms_owe_no_more_than_the_payment:
  for +found: M.Found
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for +sent: +List<Nat>
  {Nat.is_le(M.total(M.owed(found, maximum, maximum_excess, sent)), M.required(found, maximum, maximum_excess, chosen, sent)) == True{} : Bool}

def the_firms_owe_no_more_than_the_payment(found, maximum, maximum_excess, chosen, sent):
  N.Nat.le_trans(
    M.total(M.owed(found, maximum, maximum_excess, sent)),
    Nat.mul(2n, M.total(M.owed(found, maximum, maximum_excess, sent))),
    M.required(found, maximum, maximum_excess, chosen, sent),
    N.Nat.le_add_right(
      M.total(M.owed(found, maximum, maximum_excess, sent)),
      M.total(M.owed(found, maximum, maximum_excess, sent)),
      Nat.add(M.total(M.owed(found, maximum, maximum_excess, sent)), 0n),
      N.Nat.le_refl(M.total(M.owed(found, maximum, maximum_excess, sent)))),
    Laws.the_sending_firm_bears_at_least_half(found, maximum, maximum_excess, chosen, sent))

def Laws.what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment(found, maximum, maximum_excess, chosen, sent):
  %N.Nat.min_when_le(
    M.total(M.owed(found, maximum, maximum_excess, sent)),
    M.required(found, maximum, maximum_excess, chosen, sent),
    the_firms_owe_no_more_than_the_payment(found, maximum, maximum_excess, chosen, sent)) :
    {Nat.add(Nat.sub(M.required(found, maximum, maximum_excess, chosen, sent), M.total(M.owed(found, maximum, maximum_excess, sent))), _)
      == M.required(found, maximum, maximum_excess, chosen, sent) : Nat}
  N.Nat.sub_add_min(M.required(found, maximum, maximum_excess, chosen, sent), M.total(M.owed(found, maximum, maximum_excess, sent)))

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

def Laws.the_order_of_the_firms_makes_no_difference(found, maximum, maximum_excess, before, a, b, after):
  match found:
    case M.Found{+vulnerable, +negligent, +fraud, +dispute, +unlawful, +late}:
      %Equal.sym(Nat, M.total(Laws.joined(before, b <> a <> after)), M.total(Laws.joined(before, a <> b <> after)), the_same_value(before, a, b, after)) :
        {M.contributions(
            M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.shared(vulnerable, maximum, maximum_excess, _)),
            _, Laws.joined(before, b <> a <> after))
          == Laws.swapped_after(before, M.owed(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}, maximum, maximum_excess, Laws.joined(before, a <> b <> after))) : +List<Nat>}
      turned_round(
        M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.shared(vulnerable, maximum, maximum_excess, M.total(Laws.joined(before, a <> b <> after)))),
        M.total(Laws.joined(before, a <> b <> after)), before, a, b, after)

def Laws.the_order_of_the_firms_does_not_change_the_payment(found, maximum, maximum_excess, chosen, before, a, b, after):
  match found:
    case M.Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      %Equal.sym(Nat, M.total(Laws.joined(before, b <> a <> after)), M.total(Laws.joined(before, a <> b <> after)), the_same_value(before, a, b, after)) :
        {M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.amount(vulnerable, maximum, maximum_excess, chosen, _))
          == M.if_reimbursable(M.reimbursable(M.Found{vulnerable, negligent, fraud, dispute, unlawful, late}), M.amount(vulnerable, maximum, maximum_excess, chosen, M.total(Laws.joined(before, a <> b <> after)))) : Nat}
      {==}
