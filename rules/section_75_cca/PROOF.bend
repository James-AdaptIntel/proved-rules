# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claims
# they serve. The Boolean and order lemmas are in ../app_scam_reimbursement/NAT.bend. Where
# a proof needs a fact more than once, which the claim as stated does not allow, it is
# proved first as held.<name>, with the same statement and reusable parameters.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../app_scam_reimbursement/NAT.bend as N

# Small facts
# -----------

law Bool.and_false_r:
  for a: Bool
  {Bool.and(a, False{}) == False{} : Bool}

def Bool.and_false_r(a):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# Numbers compared
# ----------------

law Nat.eq_refl:
  for n: Nat
  {Nat.is_eq(n, n) == True{} : Bool}

def Nat.eq_refl(n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      Nat.eq_refl(m)

law Nat.not_lt_itself:
  for n: Nat
  {Nat.is_lt(n, n) == False{} : Bool}

def Nat.not_lt_itself(n):
  match n:
    case 0n:
      {==}
    case 1n+m:
      Nat.not_lt_itself(m)

law Nat.lt_not_eq:
  for a: Nat
  for b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_eq(a, b) == False{} : Bool}

def Nat.lt_not_eq(a, b, h):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_eq(0n, 0n) == False{} : Bool}, N.Bool.false_is_not_true(h))
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      Nat.lt_not_eq(x, y, h)

law Nat.gt_not_eq:
  for a: Nat
  for b: Nat
  for h: {Nat.is_lt(b, a) == True{} : Bool}
  {Nat.is_eq(a, b) == False{} : Bool}

def Nat.gt_not_eq(a, b, h):
  match a b:
    case 0n 0n:
      Empty.absurd({Nat.is_eq(0n, 0n) == False{} : Bool}, N.Bool.false_is_not_true(h))
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      Nat.gt_not_eq(x, y, h)

law Nat.lt_not_gt:
  for a: Nat
  for b: Nat
  for h: {Nat.is_lt(a, b) == True{} : Bool}
  {Nat.is_lt(b, a) == False{} : Bool}

def Nat.lt_not_gt(a, b, h):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      Empty.absurd({Nat.is_lt(0n, 1n+x) == False{} : Bool}, N.Bool.false_is_not_true(h))
    case 1n+x 1n+y:
      Nat.lt_not_gt(x, y, h)

# Dates and sums
# --------------

def Laws.a_date_in_an_earlier_year_is_before(ya, ma, da, yb, mb, db, h):
  %Equal.sym(Bool, Nat.is_lt(ya, yb), True{}, h) : {Bool.or(_, Bool.and(Nat.is_eq(ya, yb), Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == True{} : Bool}
  {==}

def Laws.a_date_in_a_later_year_is_not_before(ya, ma, da, yb, mb, db, h):
  %Equal.sym(Bool, Nat.is_lt(ya, yb), False{}, Nat.lt_not_gt(yb, ya, h)) : {Bool.or(_, Bool.and(Nat.is_eq(ya, yb), Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(ya, yb), False{}, Nat.gt_not_eq(ya, yb, h)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == False{} : Bool}
  {==}

def Laws.an_earlier_month_of_the_same_year_is_before(y, ma, da, mb, db, h):
  %Equal.sym(Bool, Nat.is_lt(y, y), False{}, Nat.not_lt_itself(y)) : {Bool.or(_, Bool.and(Nat.is_eq(y, y), Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, Nat.eq_refl(y)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(ma, mb), True{}, h) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == True{} : Bool}
  {==}

def Laws.a_later_month_of_the_same_year_is_not_before(y, ma, da, mb, db, h):
  %Equal.sym(Bool, Nat.is_lt(y, y), False{}, Nat.not_lt_itself(y)) : {Bool.or(_, Bool.and(Nat.is_eq(y, y), Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, Nat.eq_refl(y)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(ma, mb), Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(ma, mb), False{}, Nat.lt_not_gt(mb, ma, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(ma, mb), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(ma, mb), False{}, Nat.gt_not_eq(ma, mb, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(da, db))))) == False{} : Bool}
  {==}

def Laws.an_earlier_day_of_the_same_month_is_before(y, m, da, db, h):
  %Equal.sym(Bool, Nat.is_lt(y, y), False{}, Nat.not_lt_itself(y)) : {Bool.or(_, Bool.and(Nat.is_eq(y, y), Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, Nat.eq_refl(y)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(m, m), False{}, Nat.not_lt_itself(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(m, m), True{}, Nat.eq_refl(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(da, db))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(da, db), True{}, h) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == True{} : Bool}
  {==}

def Laws.a_later_day_of_the_same_month_is_not_before(y, m, da, db, h):
  %Equal.sym(Bool, Nat.is_lt(y, y), False{}, Nat.not_lt_itself(y)) : {Bool.or(_, Bool.and(Nat.is_eq(y, y), Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, Nat.eq_refl(y)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(m, m), False{}, Nat.not_lt_itself(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(m, m), Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(m, m), True{}, Nat.eq_refl(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(da, db))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(da, db), False{}, Nat.lt_not_gt(db, da, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == False{} : Bool}
  {==}

def Laws.a_date_is_not_before_itself(y, m, d):
  %Equal.sym(Bool, Nat.is_lt(y, y), False{}, Nat.not_lt_itself(y)) : {Bool.or(_, Bool.and(Nat.is_eq(y, y), Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(d, d))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, Nat.eq_refl(y)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(m, m), Bool.and(Nat.is_eq(m, m), Nat.is_lt(d, d))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(m, m), False{}, Nat.not_lt_itself(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(m, m), Nat.is_lt(d, d))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(m, m), True{}, Nat.eq_refl(m)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(d, d))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(d, d), False{}, Nat.not_lt_itself(d)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == False{} : Bool}
  {==}

def Laws.more_thousands_is_more(ta, pa, ea, tb, pb, eb, h):
  %Equal.sym(Bool, Nat.is_lt(tb, ta), True{}, h) : {Bool.or(_, Bool.and(Nat.is_eq(ta, tb), Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == True{} : Bool}
  {==}

def Laws.fewer_thousands_is_not_more(ta, pa, ea, tb, pb, eb, h):
  %Equal.sym(Bool, Nat.is_lt(tb, ta), False{}, Nat.lt_not_gt(ta, tb, h)) : {Bool.or(_, Bool.and(Nat.is_eq(ta, tb), Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(ta, tb), False{}, Nat.lt_not_eq(ta, tb, h)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == False{} : Bool}
  {==}

def Laws.with_the_same_thousands_more_pounds_is_more(t, pa, ea, pb, eb, h):
  %Equal.sym(Bool, Nat.is_lt(t, t), False{}, Nat.not_lt_itself(t)) : {Bool.or(_, Bool.and(Nat.is_eq(t, t), Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(t, t), True{}, Nat.eq_refl(t)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(pb, pa), True{}, h) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == True{} : Bool}
  {==}

def Laws.with_the_same_thousands_fewer_pounds_is_not_more(t, pa, ea, pb, eb, h):
  %Equal.sym(Bool, Nat.is_lt(t, t), False{}, Nat.not_lt_itself(t)) : {Bool.or(_, Bool.and(Nat.is_eq(t, t), Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(t, t), True{}, Nat.eq_refl(t)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(pb, pa), Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(pb, pa), False{}, Nat.lt_not_gt(pa, pb, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(pa, pb), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(pa, pb), False{}, Nat.lt_not_eq(pa, pb, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(eb, ea))))) == False{} : Bool}
  {==}

def Laws.with_the_same_pounds_more_pence_is_more(t, p, ea, eb, h):
  %Equal.sym(Bool, Nat.is_lt(t, t), False{}, Nat.not_lt_itself(t)) : {Bool.or(_, Bool.and(Nat.is_eq(t, t), Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(t, t), True{}, Nat.eq_refl(t)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(p, p), False{}, Nat.not_lt_itself(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(p, p), True{}, Nat.eq_refl(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(eb, ea))))) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(eb, ea), True{}, h) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == True{} : Bool}
  {==}

def Laws.with_the_same_pounds_fewer_pence_is_not_more(t, p, ea, eb, h):
  %Equal.sym(Bool, Nat.is_lt(t, t), False{}, Nat.not_lt_itself(t)) : {Bool.or(_, Bool.and(Nat.is_eq(t, t), Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(t, t), True{}, Nat.eq_refl(t)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(p, p), False{}, Nat.not_lt_itself(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(p, p), Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(p, p), True{}, Nat.eq_refl(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(eb, ea))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(eb, ea), False{}, Nat.lt_not_gt(ea, eb, h)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == False{} : Bool}
  {==}

def Laws.a_sum_is_not_more_than_itself(t, p, e):
  %Equal.sym(Bool, Nat.is_lt(t, t), False{}, Nat.not_lt_itself(t)) : {Bool.or(_, Bool.and(Nat.is_eq(t, t), Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(e, e))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(t, t), True{}, Nat.eq_refl(t)) : {Bool.or(False{}, Bool.and(_, Bool.or(Nat.is_lt(p, p), Bool.and(Nat.is_eq(p, p), Nat.is_lt(e, e))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(p, p), False{}, Nat.not_lt_itself(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(_, Bool.and(Nat.is_eq(p, p), Nat.is_lt(e, e))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_eq(p, p), True{}, Nat.eq_refl(p)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(_, Nat.is_lt(e, e))))) == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(e, e), False{}, Nat.not_lt_itself(e)) : {Bool.or(False{}, Bool.and(True{}, Bool.or(False{}, Bool.and(True{}, _)))) == False{} : Bool}
  {==}

# Early application
# -----------------

def Laws.nothing_is_applied_early_unless_a_condition_was_met(made):
  {==}

def Laws.no_agreement_before_30_april_2010_is_applied_early(made, early, h):
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 4n, 30n}), True{}, h) : {Bool.and(early, Bool.and(Bool.not(_), M.before(made, M.Date{2011n, 2n, 1n}))) == False{} : Bool}
  Bool.and_false_r(early)

def Laws.no_agreement_from_1_february_2011_is_applied_early(made, early, h):
  %Equal.sym(Bool, M.before(made, M.Date{2011n, 2n, 1n}), False{}, h) : {Bool.and(early, Bool.and(Bool.not(M.before(made, M.Date{2010n, 4n, 30n})), _)) == False{} : Bool}
  %Equal.sym(Bool, Bool.and(Bool.not(M.before(made, M.Date{2010n, 4n, 30n})), False{}), False{}, Bool.and_false_r(Bool.not(M.before(made, M.Date{2010n, 4n, 30n})))) : {Bool.and(early, _) == False{} : Bool}
  Bool.and_false_r(early)

def Laws.every_agreement_between_those_days_can_be_applied_early(made, h1, h2):
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 4n, 30n}), False{}, h1) : {Bool.and(Bool.not(_), M.before(made, M.Date{2011n, 2n, 1n})) == True{} : Bool}
  h2

# Which agreements are answered, and from when each provision applies
# -----------------------------------------------------------------

def Laws.the_rule_answers_from_20_may_1985():
  {==}

def Laws.the_rule_does_not_answer_19_may_1985():
  {==}

def Laws.every_agreement_from_20_may_1985_is_answered(made, h):
  %Equal.sym(Bool, M.before(made, M.Date{1985n, 5n, 20n}), False{}, h) : {Bool.not(_) == True{} : Bool}
  {==}

def Laws.no_earlier_agreement_is_answered(made, h):
  %Equal.sym(Bool, M.before(made, M.Date{1985n, 5n, 20n}), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

def Laws.the_charge_card_words_reach_every_agreement_from_1_february_2011(made, early, h):
  %Equal.sym(Bool, M.before(made, M.Date{2011n, 2n, 1n}), False{}, h) : {Bool.or(Bool.not(_), M.applied_early(made, early)) == True{} : Bool}
  {==}

def Laws.without_early_application_the_charge_card_words_do_not_reach_an_earlier_agreement(made, h):
  %Equal.sym(Bool, M.before(made, M.Date{2011n, 2n, 1n}), True{}, h) : {Bool.or(Bool.not(_), M.applied_early(made, False{})) == False{} : Bool}
  {==}

def Laws.early_application_brings_in_an_agreement_of_30_april_2010():
  {==}

def Laws.early_application_does_not_reach_29_april_2010():
  {==}

def Laws.before_30_april_2010_no_early_application_brings_in_the_charge_card_words(made, early, h1, h2):
  %Equal.sym(Bool, M.before(made, M.Date{2011n, 2n, 1n}), True{}, h2) : {Bool.or(Bool.not(_), M.applied_early(made, early)) == False{} : Bool}
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 4n, 30n}), True{}, h1) : {Bool.and(early, Bool.and(Bool.not(_), M.before(made, M.Date{2011n, 2n, 1n}))) == False{} : Bool}
  Bool.and_false_r(early)

def Laws.before_30_april_2010_no_early_application_brings_in_section_75a(made, early, h1, h2):
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 6n, 11n}), True{}, h2) : {Bool.or(Bool.not(_), M.applied_early(made, early)) == False{} : Bool}
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 4n, 30n}), True{}, h1) : {Bool.and(early, Bool.and(Bool.not(_), M.before(made, M.Date{2011n, 2n, 1n}))) == False{} : Bool}
  Bool.and_false_r(early)

def Laws.section_75a_reaches_every_agreement_from_11_june_2010(made, early, h):
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 6n, 11n}), False{}, h) : {Bool.or(Bool.not(_), M.applied_early(made, early)) == True{} : Bool}
  {==}

def Laws.without_early_application_section_75a_does_not_reach_an_earlier_agreement(made, h):
  %Equal.sym(Bool, M.before(made, M.Date{2010n, 6n, 11n}), True{}, h) : {Bool.or(Bool.not(_), M.applied_early(made, False{})) == False{} : Bool}
  {==}

def Laws.section_75a_does_not_reach_10_june_2010_by_date_alone():
  {==}

def Laws.section_75a_reaches_10_june_2010_when_applied_early():
  {==}

# Section 12
# ----------

def Laws.the_creditors_own_sale_is_section_12_a(arrangements, knew):
  {==}

def Laws.credit_for_a_supplier_under_arrangements_made_before_is_section_12_b(knew):
  {==}

def Laws.credit_for_a_supplier_in_contemplation_of_arrangements_is_section_12_b(knew):
  {==}

def Laws.credit_for_a_supplier_with_no_arrangements_is_outside_section_12(knew):
  {==}

def Laws.unrestricted_credit_under_arrangements_made_before_and_known_is_section_12_c():
  {==}

def Laws.unrestricted_credit_without_the_knowledge_is_outside_section_12():
  {==}

def Laws.unrestricted_credit_with_only_expected_arrangements_is_outside_section_12(knew):
  {==}

def Laws.unrestricted_credit_with_no_arrangements_is_outside_section_12(knew):
  {==}

def Laws.refinancing_is_neither_section_12_b_nor_c(arrangements, knew):
  {==}

def Laws.arrangements_to_pay_suppliers_generally_are_disregarded(use, arrangements, current_account, knew):
  match use:
    case M.CreditorSells{}:
      {==}
    case M.PaysSupplier{}:
      {==}
    case M.FreeToUse{}:
      {==}
    case M.Refinances{}:
      {==}

def Laws.arrangements_to_move_money_from_a_current_account_are_disregarded(use, arrangements, general_payments, knew):
  match use:
    case M.CreditorSells{}:
      match general_payments:
        case True{}:
          {==}
        case False{}:
          {==}
    case M.PaysSupplier{}:
      match general_payments:
        case True{}:
          {==}
        case False{}:
          {==}
    case M.FreeToUse{}:
      match general_payments:
        case True{}:
          {==}
        case False{}:
          {==}
    case M.Refinances{}:
      match general_payments:
        case True{}:
          {==}
        case False{}:
          {==}

# Section 75(3)(c)
# ----------------

def Laws.credit_that_is_not_running_account_is_not_shut_out_by_3c(secured, periodic, months, one_payment):
  {==}

def Laws.an_agreement_without_payments_by_periods_is_not_shut_out_by_3c(secured, running, months, one_payment):
  match running:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.an_agreement_that_lets_a_period_be_repaid_in_instalments_is_not_shut_out_by_3c(secured, running, periodic, months):
  match running:
    case True{}:
      match periodic:
        case True{}:
          Bool.and_false_r(Bool.or(secured, Nat.is_le(months, 3n)))
        case False{}:
          {==}
    case False{}:
      {==}

def Laws.periods_of_three_months_or_fewer_shut_it_out(months, h):
  %Equal.sym(Bool, Nat.is_le(months, 3n), True{}, h) : {Bool.and(_, True{}) == True{} : Bool}
  {==}

def Laws.periods_of_four_months_or_more_do_not_shut_it_out_unless_secured(running, periodic, more, one_payment):
  match running:
    case True{}:
      match periodic:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      {==}

def Laws.where_secured_on_land_any_length_of_period_shuts_it_out(months):
  {==}

# Grounds: any one of them stops the claim, and with none of them it goes through
# ------------------------------------------------------------------------------

law none_stopped_by_1:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g1 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_1(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({M.none(M.Grounds{False{}, g2, g3, g4, g5, g6}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_stopped_by_2:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g2 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_2(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          Empty.absurd({M.none(M.Grounds{False{}, False{}, g3, g4, g5, g6}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_stopped_by_3:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g3 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_3(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              Empty.absurd({M.none(M.Grounds{False{}, False{}, False{}, g4, g5, g6}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_stopped_by_4:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g4 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_4(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  Empty.absurd({M.none(M.Grounds{False{}, False{}, False{}, False{}, g5, g6}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_stopped_by_5:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g5 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_5(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      Empty.absurd({M.none(M.Grounds{False{}, False{}, False{}, False{}, False{}, g6}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_stopped_by_6:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for h: {g6 == True{} : Bool}
  {M.none(M.Grounds{g1, g2, g3, g4, g5, g6}) == False{} : Bool}

def none_stopped_by_6(g1, g2, g3, g4, g5, g6, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          Empty.absurd({M.none(M.Grounds{False{}, False{}, False{}, False{}, False{}, False{}}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_1:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g1 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_1(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({M.none_a(M.GroundsA{False{}, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_2:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g2 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_2(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_3:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g3 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_3(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_4:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g4 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_4(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, g5, g6, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_5:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g5 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_5(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, g6, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_6:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g6 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_6(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, g7, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_7:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g7 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_7(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          match g7:
                            case True{}:
                              {==}
                            case False{}:
                              Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, g8, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_8:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g8 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_8(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          match g7:
                            case True{}:
                              {==}
                            case False{}:
                              match g8:
                                case True{}:
                                  {==}
                                case False{}:
                                  Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, g9, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_9:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g9 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_9(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          match g7:
                            case True{}:
                              {==}
                            case False{}:
                              match g8:
                                case True{}:
                                  {==}
                                case False{}:
                                  match g9:
                                    case True{}:
                                      {==}
                                    case False{}:
                                      Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, g10}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_stopped_by_10:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h: {g10 == True{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == False{} : Bool}

def none_a_stopped_by_10(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h):
  match g1:
    case True{}:
      {==}
    case False{}:
      match g2:
        case True{}:
          {==}
        case False{}:
          match g3:
            case True{}:
              {==}
            case False{}:
              match g4:
                case True{}:
                  {==}
                case False{}:
                  match g5:
                    case True{}:
                      {==}
                    case False{}:
                      match g6:
                        case True{}:
                          {==}
                        case False{}:
                          match g7:
                            case True{}:
                              {==}
                            case False{}:
                              match g8:
                                case True{}:
                                  {==}
                                case False{}:
                                  match g9:
                                    case True{}:
                                      {==}
                                    case False{}:
                                      match g10:
                                        case True{}:
                                          {==}
                                        case False{}:
                                          Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}) == False{} : Bool}, N.Bool.false_is_not_true(h))

law none_a_clear:
  for g1: Bool
  for g2: Bool
  for g3: Bool
  for g4: Bool
  for g5: Bool
  for g6: Bool
  for g7: Bool
  for g8: Bool
  for g9: Bool
  for g10: Bool
  for h1: {g1 == False{} : Bool}
  for h2: {g2 == False{} : Bool}
  for h3: {g3 == False{} : Bool}
  for h4: {g4 == False{} : Bool}
  for h5: {g5 == False{} : Bool}
  for h6: {g6 == False{} : Bool}
  for h7: {g7 == False{} : Bool}
  for h8: {g8 == False{} : Bool}
  for h9: {g9 == False{} : Bool}
  for h10: {g10 == False{} : Bool}
  {M.none_a(M.GroundsA{g1, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == True{} : Bool}

def none_a_clear(g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10):
  match g1:
    case True{}:
      Empty.absurd({M.none_a(M.GroundsA{True{}, g2, g3, g4, g5, g6, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h1)))
    case False{}:
      match g2:
        case True{}:
          Empty.absurd({M.none_a(M.GroundsA{False{}, True{}, g3, g4, g5, g6, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
        case False{}:
          match g3:
            case True{}:
              Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, True{}, g4, g5, g6, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h3)))
            case False{}:
              match g4:
                case True{}:
                  Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, True{}, g5, g6, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h4)))
                case False{}:
                  match g5:
                    case True{}:
                      Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, True{}, g6, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h5)))
                    case False{}:
                      match g6:
                        case True{}:
                          Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, True{}, g7, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h6)))
                        case False{}:
                          match g7:
                            case True{}:
                              Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, True{}, g8, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h7)))
                            case False{}:
                              match g8:
                                case True{}:
                                  Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, g9, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h8)))
                                case False{}:
                                  match g9:
                                    case True{}:
                                      Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, g10}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h9)))
                                    case False{}:
                                      match g10:
                                        case True{}:
                                          Empty.absurd({M.none_a(M.GroundsA{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}}) == True{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h10)))
                                        case False{}:
                                          {==}

# Section 75, apart from the price of the item
# --------------------------------------------

def Laws.an_agreement_that_is_not_regulated_is_not_reached(made, non_commercial, secured, early, chain, settlement, claim):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      none_stopped_by_1(Bool.not(False{}), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed), {==})

def Laws.an_agreement_outside_section_12_b_and_c_is_not_reached(made, regulated, non_commercial, secured, early, chain, settlement, claim, h):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      none_stopped_by_2(Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed), Equal.cong(Bool, Bool, x => Bool.not(x), M.b_or_c(M.limb_of(chain)), False{}, h))

def Laws.a_non_commercial_agreement_is_not_reached(made, regulated, secured, early, chain, settlement, claim):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      none_stopped_by_3(Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), True{}, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed), {==})

law held.an_agreement_repaid_in_one_payment_each_period_is_not_reached:
  for +made: M.Date
  for +regulated: Bool
  for +non_commercial: Bool
  for +secured: Bool
  for +early: Bool
  for +chain: M.Chain
  for +settlement: M.Settlement
  for +claim: M.Claim
  for +h1: {M.charge_card_words_apply(made, early) == True{} : Bool}
  for +h2: {M.charge_card(secured, settlement) == True{} : Bool}
  {M.none(M.grounds(M.Agreement{made, regulated, non_commercial, secured, early}, chain, settlement, claim)) == False{} : Bool}

def held.an_agreement_repaid_in_one_payment_each_period_is_not_reached(made, regulated, non_commercial, secured, early, chain, settlement, claim, h1, h2):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      none_stopped_by_4(Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed), N.Bool.and_true(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement), h1, h2))

def Laws.an_agreement_repaid_in_one_payment_each_period_is_not_reached(made, regulated, non_commercial, secured, early, chain, settlement, claim, h1, h2):
  held.an_agreement_repaid_in_one_payment_each_period_is_not_reached(made, regulated, non_commercial, secured, early, chain, settlement, claim, h1, h2)

def Laws.with_neither_misrepresentation_nor_breach_nothing_is_reached(agreement, chain, settlement, financed, over_limit):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      none_stopped_by_5(Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(False{}, False{})), Bool.not(financed), {==})

def Laws.a_transaction_the_credit_did_not_finance_is_not_reached(agreement, chain, settlement, misrepresentation, breach, over_limit):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      none_stopped_by_6(Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), Bool.not(Bool.or(misrepresentation, breach)), Bool.not(False{}), {==})

def Laws.a_misrepresentation_is_reached_when_every_condition_is_met(made, secured, early, chain, settlement, breach, over_limit, h1, h2):
  %Equal.sym(Bool, M.b_or_c(M.limb_of(chain)), True{}, h1) : {Bool.not(Bool.or(Bool.not(_), Bool.or(Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}))) == True{} : Bool}
  %Equal.sym(Bool, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}, h2) : {Bool.not(Bool.or(_, False{})) == True{} : Bool}
  {==}

def Laws.a_breach_of_contract_is_reached_when_every_condition_is_met(made, secured, early, chain, settlement, misrepresentation, over_limit, h1, h2):
  match misrepresentation:
    case True{}:
      %Equal.sym(Bool, M.b_or_c(M.limb_of(chain)), True{}, h1) : {Bool.not(Bool.or(Bool.not(_), Bool.or(Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}))) == True{} : Bool}
      %Equal.sym(Bool, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}, h2) : {Bool.not(Bool.or(_, False{})) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, M.b_or_c(M.limb_of(chain)), True{}, h1) : {Bool.not(Bool.or(Bool.not(_), Bool.or(Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}))) == True{} : Bool}
      %Equal.sym(Bool, Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)), False{}, h2) : {Bool.not(Bool.or(_, False{})) == True{} : Bool}
      {==}

def Laws.going_over_the_credit_limit_makes_no_difference(agreement, chain, settlement, misrepresentation, breach, financed):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      {==}

# Section 75(3)(b): the single item
# ---------------------------------

def Laws.an_item_of_exactly_100_pounds_is_too_cheap():
  {==}

def Laws.an_item_of_100_pounds_and_a_penny_is_not_too_cheap():
  {==}

def Laws.an_item_of_exactly_30000_pounds_is_not_too_dear():
  {==}

def Laws.an_item_of_30000_pounds_and_a_penny_is_too_dear():
  {==}

def Laws.an_item_not_over_100_pounds_is_never_covered(grounds, price, h):
  %Equal.sym(Bool, M.more(price, M.Sum{0n, 100n, 0n}), False{}, h) : {Bool.and(M.none(grounds), Bool.and(Bool.not(Bool.not(_)), Bool.not(M.too_dear(price)))) == False{} : Bool}
  Bool.and_false_r(M.none(grounds))

law within_and_over:
  for a: Bool
  for b: Bool
  {Bool.and(Bool.and(a, Bool.not(b)), b) == False{} : Bool}

def within_and_over(a, b):
  match a:
    case True{}:
      match b:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      {==}

law not_over_the_top:
  for g: Bool
  for a: Bool
  {Bool.and(g, Bool.and(a, False{})) == False{} : Bool}

def not_over_the_top(g, a):
  match g:
    case True{}:
      Bool.and_false_r(a)
    case False{}:
      {==}

def Laws.an_item_over_30000_pounds_is_never_covered(grounds, price, h):
  %Equal.sym(Bool, M.more(price, M.Sum{30n, 0n, 0n}), True{}, h) : {Bool.and(M.none(grounds), Bool.and(Bool.not(M.too_cheap(price)), Bool.not(_))) == False{} : Bool}
  not_over_the_top(M.none(grounds), Bool.not(M.too_cheap(price)))

def Laws.an_item_between_the_limits_is_covered_when_nothing_else_stands_against_it(grounds, price, h1, h2, h3):
  %Equal.sym(Bool, M.none(grounds), True{}, h1) : {Bool.and(_, M.price_within(price)) == True{} : Bool}
  %Equal.sym(Bool, M.more(price, M.Sum{0n, 100n, 0n}), True{}, h2) : {Bool.and(Bool.not(Bool.not(_)), Bool.not(M.too_dear(price))) == True{} : Bool}
  %Equal.sym(Bool, M.more(price, M.Sum{30n, 0n, 0n}), False{}, h3) : {Bool.not(_) == True{} : Bool}
  {==}

def Laws.with_a_ground_against_the_claim_no_item_is_covered(grounds, price, h):
  %Equal.sym(Bool, M.none(grounds), False{}, h) : {Bool.and(_, M.price_within(price)) == False{} : Bool}
  {==}

# The order of sums: "not more than" carries from one pair to the next
# -------------------------------------------------------------------

# One place of a comparison: y is below x, or they are level and the places after decide.
def place(+x: Nat, +y: Nat, rest: Bool) -> Bool:
  Bool.or(Nat.is_lt(y, x), Bool.and(Nat.is_eq(x, y), rest))

law pence_carry:
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {Nat.is_lt(b, a) == False{} : Bool}
  for h2: {Nat.is_lt(c, b) == False{} : Bool}
  {Nat.is_lt(c, a) == False{} : Bool}

def pence_carry(a, b, c, h1, h2):
  match a b c:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n+cp:
      {==}
    case 0n 1n+bp 0n:
      {==}
    case 0n 1n+bp 1n+cp:
      {==}
    case 1n+ap 0n _:
      Empty.absurd({Nat.is_lt(c, 1n+ap) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h1)))
    case 1n+ap 1n+bp 0n:
      Empty.absurd({Nat.is_lt(0n, 1n+ap) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 1n+ap 1n+bp 1n+cp:
      pence_carry(ap, bp, cp, h1, h2)

law pounds_carry:
  for +x: Nat
  for +y: Nat
  for +z: Nat
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {place(x, y, Nat.is_lt(b, a)) == False{} : Bool}
  for h2: {place(y, z, Nat.is_lt(c, b)) == False{} : Bool}
  {place(x, z, Nat.is_lt(c, a)) == False{} : Bool}

def pounds_carry(x, y, z, a, b, c, h1, h2):
  match x y z:
    case 0n 0n 0n:
      pence_carry(a, b, c, h1, h2)
    case 0n 0n 1n+zp:
      {==}
    case 0n 1n+yp 0n:
      Empty.absurd({place(0n, 0n, Nat.is_lt(c, a)) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 0n 1n+yp 1n+zp:
      {==}
    case 1n+xp 0n _:
      Empty.absurd({place(1n+xp, z, Nat.is_lt(c, a)) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h1)))
    case 1n+xp 1n+yp 0n:
      Empty.absurd({place(1n+xp, 0n, Nat.is_lt(c, a)) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 1n+xp 1n+yp 1n+zp:
      pounds_carry(xp, yp, zp, a, b, c, h1, h2)

law thousands_carry:
  for +t: Nat
  for +u: Nat
  for +v: Nat
  for +x: Nat
  for +y: Nat
  for +z: Nat
  for +a: Nat
  for +b: Nat
  for +c: Nat
  for h1: {place(t, u, place(x, y, Nat.is_lt(b, a))) == False{} : Bool}
  for h2: {place(u, v, place(y, z, Nat.is_lt(c, b))) == False{} : Bool}
  {place(t, v, place(x, z, Nat.is_lt(c, a))) == False{} : Bool}

def thousands_carry(t, u, v, x, y, z, a, b, c, h1, h2):
  match t u v:
    case 0n 0n 0n:
      pounds_carry(x, y, z, a, b, c, h1, h2)
    case 0n 0n 1n+vp:
      {==}
    case 0n 1n+up 0n:
      Empty.absurd({place(0n, 0n, place(x, z, Nat.is_lt(c, a))) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 0n 1n+up 1n+vp:
      {==}
    case 1n+tp 0n _:
      Empty.absurd({place(1n+tp, v, place(x, z, Nat.is_lt(c, a))) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h1)))
    case 1n+tp 1n+up 0n:
      Empty.absurd({place(1n+tp, 0n, place(x, z, Nat.is_lt(c, a))) == False{} : Bool}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, h2)))
    case 1n+tp 1n+up 1n+vp:
      thousands_carry(tp, up, vp, x, y, z, a, b, c, h1, h2)

law not_more_carries:
  for a: M.Sum
  for b: M.Sum
  for c: M.Sum
  for h1: {M.more(a, b) == False{} : Bool}
  for h2: {M.more(b, c) == False{} : Bool}
  {M.more(a, c) == False{} : Bool}

def not_more_carries(a, b, c, h1, h2):
  match a b c:
    case M.Sum{t, x, p} M.Sum{u, y, q} M.Sum{v, z, r}:
      thousands_carry(t, u, v, x, y, z, p, q, r, h1, h2)

# low is over the floor and middle is not below low, so middle is over it too. m is the
# answer for middle.
law over_the_floor:
  for m: Bool
  for +low: M.Sum
  for +middle: M.Sum
  for +floor: M.Sum
  for e: {M.more(middle, floor) == m : Bool}
  for h1: {M.more(low, floor) == True{} : Bool}
  for h2: {M.more(low, middle) == False{} : Bool}
  {m == True{} : Bool}

def over_the_floor(m, low, middle, floor, e, h1, h2):
  match m:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(Equal.trans(Bool, False{}, M.more(low, floor), True{}, Equal.sym(Bool, M.more(low, floor), False{}, not_more_carries(low, middle, floor, h2, e)), h1)))

law within_l:
  for a: Bool
  for b: Bool
  for h: {Bool.and(Bool.not(Bool.not(a)), Bool.not(b)) == True{} : Bool}
  {a == True{} : Bool}

def within_l(a, b, h):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, N.Bool.false_is_not_true(h))

law within_r:
  for a: Bool
  for b: Bool
  for h: {Bool.and(Bool.not(Bool.not(a)), Bool.not(b)) == True{} : Bool}
  {b == False{} : Bool}

def within_r(a, b, h):
  match a:
    case True{}:
      N.Bool.not_true(b, h)
    case False{}:
      Empty.absurd({b == False{} : Bool}, N.Bool.false_is_not_true(h))

law held.a_price_between_two_covered_prices_is_covered:
  for +grounds: M.Grounds
  for +low: M.Sum
  for +middle: M.Sum
  for +high: M.Sum
  for +h1: {M.covered(grounds, low) == True{} : Bool}
  for +h2: {M.covered(grounds, high) == True{} : Bool}
  for +h3: {M.more(low, middle) == False{} : Bool}
  for +h4: {M.more(middle, high) == False{} : Bool}
  {M.covered(grounds, middle) == True{} : Bool}

def held.a_price_between_two_covered_prices_is_covered(grounds, low, middle, high, h1, h2, h3, h4):
  Laws.an_item_between_the_limits_is_covered_when_nothing_else_stands_against_it(grounds, middle,
    N.Bool.and_l(M.none(grounds), M.price_within(low), h1),
    over_the_floor(M.more(middle, M.Sum{0n, 100n, 0n}), low, middle, M.Sum{0n, 100n, 0n}, {==},
      within_l(M.more(low, M.Sum{0n, 100n, 0n}), M.more(low, M.Sum{30n, 0n, 0n}), N.Bool.and_r(M.none(grounds), M.price_within(low), h1)), h3),
    not_more_carries(middle, high, M.Sum{30n, 0n, 0n}, h4,
      within_r(M.more(high, M.Sum{0n, 100n, 0n}), M.more(high, M.Sum{30n, 0n, 0n}), N.Bool.and_r(M.none(grounds), M.price_within(high), h2))))

def Laws.a_price_between_two_covered_prices_is_covered(grounds, low, middle, high, h1, h2, h3, h4):
  held.a_price_between_two_covered_prices_is_covered(grounds, low, middle, high, h1, h2, h3, h4)

# The test is the single item, not the order
# ------------------------------------------

def Laws.each_item_stands_on_its_own(grounds, first, price, rest):
  match first:
    case Nil{}:
      {==}
    case head <> tail:
      Equal.cong(+List<Bool>, +List<Bool>, answers => M.covered(grounds, head) <> answers,
        M.each_covered(grounds, Laws.joined(tail, price <> rest)),
        Laws.after(M.each_covered(grounds, tail), M.covered(grounds, price) <> M.each_covered(grounds, rest)),
        Laws.each_item_stands_on_its_own(grounds, tail, price, rest))

def Laws.one_covered_item_anywhere_is_enough(grounds, first, price, rest, h):
  match first:
    case Nil{}:
      %Equal.sym(Bool, M.covered(grounds, price), True{}, h) : {Bool.or(_, M.any_covered(grounds, rest)) == True{} : Bool}
      {==}
    case head <> tail:
      %Equal.sym(Bool, M.any_covered(grounds, Laws.joined(tail, price <> rest)), True{}, Laws.one_covered_item_anywhere_is_enough(grounds, tail, price, rest, h)) : {Bool.or(M.covered(grounds, head), _) == True{} : Bool}
      N.Bool.or_true_r(M.covered(grounds, head))

law held.an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total:
  for +grounds: M.Grounds
  for +prices: +List<M.Sum>
  for +h: {Laws.none_within(prices) == True{} : Bool}
  {M.any_covered(grounds, prices) == False{} : Bool}

def held.an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total(grounds, prices, h):
  match prices:
    case Nil{}:
      {==}
    case +price <> +rest:
      %Equal.sym(Bool, M.price_within(price), False{}, N.Bool.not_true(M.price_within(price), N.Bool.and_l(Bool.not(M.price_within(price)), Laws.none_within(rest), h))) : {Bool.or(Bool.and(M.none(grounds), _), M.any_covered(grounds, rest)) == False{} : Bool}
      %Equal.sym(Bool, Bool.and(M.none(grounds), False{}), False{}, Bool.and_false_r(M.none(grounds))) : {Bool.or(_, M.any_covered(grounds, rest)) == False{} : Bool}
      held.an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total(grounds, rest, N.Bool.and_r(Bool.not(M.price_within(price)), Laws.none_within(rest), h))

def Laws.an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total(grounds, prices, h):
  held.an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total(grounds, prices, h)

def Laws.four_tickets_of_30_pounds_are_not_covered():
  {==}

# Section 75A(2) to (4): pursuing the supplier first
# --------------------------------------------------

def Laws.a_supplier_who_cannot_be_traced_meets_a_condition(no_response, insolvent, steps, satisfied, settled):
  {==}

def Laws.a_supplier_who_has_not_responded_meets_a_condition(untraced, insolvent, steps, satisfied, settled):
  match untraced:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.an_insolvent_supplier_meets_a_condition(untraced, no_response, steps, satisfied, settled):
  match untraced:
    case True{}:
      {==}
    case False{}:
      match no_response:
        case True{}:
          {==}
        case False{}:
          {==}

def Laws.reasonable_steps_without_satisfaction_meet_a_condition():
  {==}

def Laws.an_accepted_settlement_is_satisfaction(steps, satisfied):
  match steps:
    case True{}:
      match satisfied:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      {==}

def Laws.satisfaction_obtained_leaves_no_condition_from_the_steps(steps, settled):
  match steps:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.with_the_supplier_not_pursued_no_condition_is_met(satisfied, settled):
  {==}

# Section 75A
# -----------

law held.section_75a_needs_a_regulated_agreement:
  for +made: M.Date
  for +non_commercial: Bool
  for +secured: Bool
  for +early: Bool
  for +chain: M.Chain
  for +claim: M.Claim
  for +linked: M.Linked
  {M.available_a(M.Agreement{made, False{}, non_commercial, secured, early}, chain, claim, linked) == False{} : Bool}

def held.section_75a_needs_a_regulated_agreement(made, non_commercial, secured, early, chain, claim, linked):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      match linked:
        case M.NotExclusively{}:
          none_a_stopped_by_1(Bool.not(False{}), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, {==})
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          none_a_stopped_by_1(Bool.not(False{}), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_needs_a_regulated_agreement(made, non_commercial, secured, early, chain, claim, linked):
  held.section_75a_needs_a_regulated_agreement(made, non_commercial, secured, early, chain, claim, linked)

law held.section_75a_does_not_reach_an_agreement_made_too_early:
  for +made: M.Date
  for +regulated: Bool
  for +non_commercial: Bool
  for +secured: Bool
  for +early: Bool
  for +chain: M.Chain
  for +claim: M.Claim
  for +linked: M.Linked
  for +h: {M.section_75a_applies_to(made, early) == False{} : Bool}
  {M.available_a(M.Agreement{made, regulated, non_commercial, secured, early}, chain, claim, linked) == False{} : Bool}

def held.section_75a_does_not_reach_an_agreement_made_too_early(made, regulated, non_commercial, secured, early, chain, claim, linked, h):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      match linked:
        case M.NotExclusively{}:
          none_a_stopped_by_2(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, Equal.cong(Bool, Bool, x => Bool.not(x), M.section_75a_applies_to(made, early), False{}, h))
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          none_a_stopped_by_2(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), Equal.cong(Bool, Bool, x => Bool.not(x), M.section_75a_applies_to(made, early), False{}, h))

def Laws.section_75a_does_not_reach_an_agreement_made_too_early(made, regulated, non_commercial, secured, early, chain, claim, linked, h):
  held.section_75a_does_not_reach_an_agreement_made_too_early(made, regulated, non_commercial, secured, early, chain, claim, linked, h)

def Laws.section_75a_needs_credit_that_serves_only_that_supply(agreement, chain, claim):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, {==})

law held.section_75a_needs_the_supplier_used_or_the_goods_named:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +claim: M.Claim
  for +value: M.Sum
  for +credit: M.Sum
  for +renovation: M.Works
  for +business: Bool
  for +pursuit: M.Pursuit
  {M.available_a(agreement, chain, claim, M.Exclusively{False{}, False{}, value, credit, renovation, business, pursuit}) == False{} : Bool}

def held.section_75a_needs_the_supplier_used_or_the_goods_named(agreement, chain, claim, value, credit, renovation, business, pursuit):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(False{}, False{}))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), Equal.cong(Bool, Bool, x => Bool.not(x), Bool.and(M.for_a_supplier(M.use_of(chain)), False{}), False{}, Bool.and_false_r(M.for_a_supplier(M.use_of(chain)))))

def Laws.section_75a_needs_the_supplier_used_or_the_goods_named(agreement, chain, claim, value, credit, renovation, business, pursuit):
  held.section_75a_needs_the_supplier_used_or_the_goods_named(agreement, chain, claim, value, credit, renovation, business, pursuit)

law held.section_75a_does_not_arise_on_the_creditors_own_sale:
  for +agreement: M.Agreement
  for +arrangements: M.Arrangements
  for +general_payments: Bool
  for +current_account: Bool
  for +knew: Bool
  for +claim: M.Claim
  for +linked: M.Linked
  {M.available_a(agreement, M.Chain{M.CreditorSells{}, arrangements, general_payments, current_account, knew}, claim, linked) == False{} : Bool}

def held.section_75a_does_not_arise_on_the_creditors_own_sale(agreement, arrangements, general_payments, current_account, knew, claim, linked):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          match linked:
            case M.NotExclusively{}:
              none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, {==})
            case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
              none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(M.Chain{M.CreditorSells{}, arrangements, general_payments, current_account, knew})), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_does_not_arise_on_the_creditors_own_sale(agreement, arrangements, general_payments, current_account, knew, claim, linked):
  held.section_75a_does_not_arise_on_the_creditors_own_sale(agreement, arrangements, general_payments, current_account, knew, claim, linked)

law held.section_75a_does_not_arise_on_refinancing:
  for +agreement: M.Agreement
  for +arrangements: M.Arrangements
  for +general_payments: Bool
  for +current_account: Bool
  for +knew: Bool
  for +claim: M.Claim
  for +linked: M.Linked
  {M.available_a(agreement, M.Chain{M.Refinances{}, arrangements, general_payments, current_account, knew}, claim, linked) == False{} : Bool}

def held.section_75a_does_not_arise_on_refinancing(agreement, arrangements, general_payments, current_account, knew, claim, linked):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          match linked:
            case M.NotExclusively{}:
              none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, {==})
            case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
              none_a_stopped_by_3(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(M.Chain{M.Refinances{}, arrangements, general_payments, current_account, knew})), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_does_not_arise_on_refinancing(agreement, arrangements, general_payments, current_account, knew, claim, linked):
  held.section_75a_does_not_arise_on_refinancing(agreement, arrangements, general_payments, current_account, knew, claim, linked)

law held.section_75a_does_not_apply_to_an_agreement_secured_on_land:
  for +made: M.Date
  for +regulated: Bool
  for +non_commercial: Bool
  for +early: Bool
  for +chain: M.Chain
  for +claim: M.Claim
  for +linked: M.Linked
  {M.available_a(M.Agreement{made, regulated, non_commercial, True{}, early}, chain, claim, linked) == False{} : Bool}

def held.section_75a_does_not_apply_to_an_agreement_secured_on_land(made, regulated, non_commercial, early, chain, claim, linked):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      match linked:
        case M.NotExclusively{}:
          none_a_stopped_by_4(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, True{}, False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}, {==})
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          none_a_stopped_by_4(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), True{}, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, True{}, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_does_not_apply_to_an_agreement_secured_on_land(made, regulated, non_commercial, early, chain, claim, linked):
  held.section_75a_does_not_apply_to_an_agreement_secured_on_land(made, regulated, non_commercial, early, chain, claim, linked)

law held.section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +claim: M.Claim
  for +supplier_services: Bool
  for +specified: Bool
  for +value: M.Sum
  for +credit: M.Sum
  for +renovation: M.Works
  for +business: Bool
  for +pursuit: M.Pursuit
  for +h: {M.more(value, M.Sum{30n, 0n, 0n}) == False{} : Bool}
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}) == False{} : Bool}

def held.section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          none_a_stopped_by_5(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), Equal.cong(Bool, Bool, x => Bool.not(x), M.more(value, M.Sum{30n, 0n, 0n}), False{}, h))

def Laws.section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h):
  held.section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h)

law over_and_not_excepted:
  for a: Bool
  for b: Bool
  for h1: {a == True{} : Bool}
  for h2: {b == False{} : Bool}
  {Bool.and(a, Bool.not(b)) == True{} : Bool}

def over_and_not_excepted(a, b, h1, h2):
  N.Bool.and_true(a, Bool.not(b), h1, Equal.cong(Bool, Bool, x => Bool.not(x), b, False{}, h2))

def Laws.section_75a_does_not_apply_to_credit_over_60260_pounds_unless_a_renovation(made, regulated, non_commercial, secured, early, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h1, h2):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      none_a_stopped_by_6(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), over_and_not_excepted(M.more(credit, M.Sum{60n, 260n, 0n}), M.renovation_agreement(made, secured, renovation), h1, h2))

def Laws.no_agreement_before_21_march_2016_is_a_renovation_agreement(made, secured, works, h):
  match works:
    case M.Works{for_renovation, other_security}:
      %Equal.sym(Bool, M.before(made, M.Date{2016n, 3n, 21n}), True{}, h) : {Bool.and(for_renovation, Bool.and(Bool.not(Bool.or(secured, other_security)), Bool.not(_))) == False{} : Bool}
      %Equal.sym(Bool, Bool.and(Bool.not(Bool.or(secured, other_security)), False{}), False{}, Bool.and_false_r(Bool.not(Bool.or(secured, other_security)))) : {Bool.and(for_renovation, _) == False{} : Bool}
      Bool.and_false_r(for_renovation)

def Laws.an_agreement_of_21_march_2016_can_be_a_renovation_agreement():
  {==}

def Laws.an_agreement_secured_on_land_is_not_a_renovation_agreement(made, works):
  match works:
    case M.Works{for_renovation, other_security}:
      Bool.and_false_r(for_renovation)

def Laws.an_agreement_with_any_other_security_is_not_a_renovation_agreement(made, secured, for_renovation):
  match secured:
    case True{}:
      Bool.and_false_r(for_renovation)
    case False{}:
      Bool.and_false_r(for_renovation)

def Laws.an_agreement_for_another_purpose_is_not_a_renovation_agreement(made, secured, other_security):
  {==}

law held.section_75a_does_not_apply_to_business_borrowing:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +claim: M.Claim
  for +supplier_services: Bool
  for +specified: Bool
  for +value: M.Sum
  for +credit: M.Sum
  for +renovation: M.Works
  for +pursuit: M.Pursuit
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, True{}, pursuit}) == False{} : Bool}

def held.section_75a_does_not_apply_to_business_borrowing(agreement, chain, claim, supplier_services, specified, value, credit, renovation, pursuit):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          none_a_stopped_by_7(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), True{}, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_does_not_apply_to_business_borrowing(agreement, chain, claim, supplier_services, specified, value, credit, renovation, pursuit):
  held.section_75a_does_not_apply_to_business_borrowing(agreement, chain, claim, supplier_services, specified, value, credit, renovation, pursuit)

law held.section_75a_does_not_reach_a_misrepresentation_alone:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +misrepresentation: Bool
  for +financed: Bool
  for +over_limit: Bool
  for +linked: M.Linked
  {M.available_a(agreement, chain, M.Claim{misrepresentation, False{}, financed, over_limit}, linked) == False{} : Bool}

def held.section_75a_does_not_reach_a_misrepresentation_alone(agreement, chain, misrepresentation, financed, over_limit, linked):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match linked:
        case M.NotExclusively{}:
          none_a_stopped_by_8(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(False{}), Bool.not(financed), False{}, {==})
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          none_a_stopped_by_8(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(False{}), Bool.not(financed), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_does_not_reach_a_misrepresentation_alone(agreement, chain, misrepresentation, financed, over_limit, linked):
  held.section_75a_does_not_reach_a_misrepresentation_alone(agreement, chain, misrepresentation, financed, over_limit, linked)

law held.section_75a_needs_the_credit_to_have_financed_it:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +misrepresentation: Bool
  for +breach: Bool
  for +over_limit: Bool
  for +linked: M.Linked
  {M.available_a(agreement, chain, M.Claim{misrepresentation, breach, False{}, over_limit}, linked) == False{} : Bool}

def held.section_75a_needs_the_credit_to_have_financed_it(agreement, chain, misrepresentation, breach, over_limit, linked):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match linked:
        case M.NotExclusively{}:
          none_a_stopped_by_9(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured, False{}, False{}, False{}, Bool.not(breach), Bool.not(False{}), False{}, {==})
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          none_a_stopped_by_9(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(False{}), Bool.not(M.condition_met(pursuit)), {==})

def Laws.section_75a_needs_the_credit_to_have_financed_it(agreement, chain, misrepresentation, breach, over_limit, linked):
  held.section_75a_needs_the_credit_to_have_financed_it(agreement, chain, misrepresentation, breach, over_limit, linked)

law held.section_75a_needs_a_condition_of_subsection_2:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +claim: M.Claim
  for +supplier_services: Bool
  for +specified: Bool
  for +value: M.Sum
  for +credit: M.Sum
  for +renovation: M.Works
  for +business: Bool
  for +pursuit: M.Pursuit
  for +h: {M.condition_met(pursuit) == False{} : Bool}
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}) == False{} : Bool}

def held.section_75a_needs_a_condition_of_subsection_2(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match claim:
        case M.Claim{misrepresentation, breach, financed, over_limit}:
          none_a_stopped_by_10(Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), secured, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, renovation))), business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit)), Equal.cong(Bool, Bool, x => Bool.not(x), M.condition_met(pursuit), False{}, h))

def Laws.section_75a_needs_a_condition_of_subsection_2(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h):
  held.section_75a_needs_a_condition_of_subsection_2(agreement, chain, claim, supplier_services, specified, value, credit, renovation, business, pursuit, h)

def Laws.section_75a_applies_when_every_condition_is_met(made, non_commercial, early, chain, misrepresentation, over_limit, supplier_services, specified, value, credit, renovation, pursuit, h1, h2, h3, h4, h5, h6):
  none_a_clear(Bool.not(True{}), Bool.not(M.section_75a_applies_to(made, early)), Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))), False{}, Bool.not(M.more(value, M.Sum{30n, 0n, 0n})), Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, False{}, renovation))), False{}, Bool.not(True{}), Bool.not(True{}), Bool.not(M.condition_met(pursuit)),
    {==},
    Equal.cong(Bool, Bool, x => Bool.not(x), M.section_75a_applies_to(made, early), True{}, h1),
    Equal.cong(Bool, Bool, x => Bool.not(x), Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified)), True{}, N.Bool.and_true(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified), h2, h3)),
    {==},
    Equal.cong(Bool, Bool, x => Bool.not(x), M.more(value, M.Sum{30n, 0n, 0n}), True{}, h4),
    h5,
    {==},
    {==},
    {==},
    Equal.cong(Bool, Bool, x => Bool.not(x), M.condition_met(pursuit), True{}, h6))

def Laws.a_non_commercial_agreement_makes_no_difference_to_section_75a(made, regulated, secured, early, chain, claim, linked):
  match claim:
    case M.Claim{misrepresentation, breach, financed, over_limit}:
      match linked:
        case M.NotExclusively{}:
          {==}
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          {==}

def Laws.going_over_the_credit_limit_makes_no_difference_to_section_75a(agreement, chain, misrepresentation, breach, financed, linked):
  match agreement:
    case M.Agreement{made, regulated, non_commercial, secured, early}:
      match linked:
        case M.NotExclusively{}:
          {==}
        case M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}:
          {==}

def Laws.a_cash_value_of_exactly_30000_pounds_is_outside_section_75a():
  {==}

def Laws.a_cash_value_of_30000_pounds_and_a_penny_is_over_the_floor():
  {==}

def Laws.credit_of_exactly_60260_pounds_does_not_exceed_it():
  {==}

def Laws.credit_of_60260_pounds_and_a_penny_exceeds_it():
  {==}

def Laws.no_price_is_both_within_section_75_and_over_the_floor_of_75a(price):
  within_and_over(Bool.not(M.too_cheap(price)), M.more(price, M.Sum{30n, 0n, 0n}))

# The route the Act gives
# -----------------------

def Laws.both_where_both_are_open():
  {==}

def Laws.section_75_alone_where_only_it_is_open():
  {==}

def Laws.section_75a_alone_where_only_it_is_open():
  {==}

def Laws.neither_where_neither_is_open():
  {==}

def Laws.the_route_for_a_purchase_is_made_of_the_two_answers(agreement, chain, settlement, claim, prices, linked):
  {==}

law nothing_reached_covers_no_item:
  for +grounds: M.Grounds
  for prices: +List<M.Sum>
  for +h: {M.none(grounds) == False{} : Bool}
  {M.any_covered(grounds, prices) == False{} : Bool}

def nothing_reached_covers_no_item(grounds, prices, h):
  match prices:
    case Nil{}:
      {==}
    case +price <> rest:
      %Equal.sym(Bool, M.covered(grounds, price), False{}, Laws.with_a_ground_against_the_claim_no_item_is_covered(grounds, price, h)) : {Bool.or(_, M.any_covered(grounds, rest)) == False{} : Bool}
      nothing_reached_covers_no_item(grounds, rest, h)

law no_way_in:
  for a: Bool
  for b: Bool
  for ha: {a == False{} : Bool}
  for hb: {b == False{} : Bool}
  {M.route(a, b) == M.Neither{} : M.Route}

def no_way_in(a, b, ha, hb):
  match a:
    case True{}:
      Empty.absurd({M.route(True{}, b) == M.Neither{} : M.Route}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, ha)))
    case False{}:
      match b:
        case True{}:
          Empty.absurd({M.route(False{}, True{}) == M.Neither{} : M.Route}, N.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, hb)))
        case False{}:
          {==}

law held.with_neither_misrepresentation_nor_breach_there_is_no_route:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +settlement: M.Settlement
  for +financed: Bool
  for +over_limit: Bool
  for +prices: +List<M.Sum>
  for +linked: M.Linked
  {M.route_of(agreement, chain, settlement, M.Claim{False{}, False{}, financed, over_limit}, prices, linked) == M.Neither{} : M.Route}

def held.with_neither_misrepresentation_nor_breach_there_is_no_route(agreement, chain, settlement, financed, over_limit, prices, linked):
  no_way_in(M.any_covered(M.grounds(agreement, chain, settlement, M.Claim{False{}, False{}, financed, over_limit}), prices), M.available_a(agreement, chain, M.Claim{False{}, False{}, financed, over_limit}, linked),
    nothing_reached_covers_no_item(M.grounds(agreement, chain, settlement, M.Claim{False{}, False{}, financed, over_limit}), prices, Laws.with_neither_misrepresentation_nor_breach_nothing_is_reached(agreement, chain, settlement, financed, over_limit)),
    Laws.section_75a_does_not_reach_a_misrepresentation_alone(agreement, chain, False{}, financed, over_limit, linked))

def Laws.with_neither_misrepresentation_nor_breach_there_is_no_route(agreement, chain, settlement, financed, over_limit, prices, linked):
  held.with_neither_misrepresentation_nor_breach_there_is_no_route(agreement, chain, settlement, financed, over_limit, prices, linked)

law held.where_the_credit_financed_nothing_there_is_no_route:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for +settlement: M.Settlement
  for +misrepresentation: Bool
  for +breach: Bool
  for +over_limit: Bool
  for +prices: +List<M.Sum>
  for +linked: M.Linked
  {M.route_of(agreement, chain, settlement, M.Claim{misrepresentation, breach, False{}, over_limit}, prices, linked) == M.Neither{} : M.Route}

def held.where_the_credit_financed_nothing_there_is_no_route(agreement, chain, settlement, misrepresentation, breach, over_limit, prices, linked):
  no_way_in(M.any_covered(M.grounds(agreement, chain, settlement, M.Claim{misrepresentation, breach, False{}, over_limit}), prices), M.available_a(agreement, chain, M.Claim{misrepresentation, breach, False{}, over_limit}, linked),
    nothing_reached_covers_no_item(M.grounds(agreement, chain, settlement, M.Claim{misrepresentation, breach, False{}, over_limit}), prices, Laws.a_transaction_the_credit_did_not_finance_is_not_reached(agreement, chain, settlement, misrepresentation, breach, over_limit)),
    Laws.section_75a_needs_the_credit_to_have_financed_it(agreement, chain, misrepresentation, breach, over_limit, linked))

def Laws.where_the_credit_financed_nothing_there_is_no_route(agreement, chain, settlement, misrepresentation, breach, over_limit, prices, linked):
  held.where_the_credit_financed_nothing_there_is_no_route(agreement, chain, settlement, misrepresentation, breach, over_limit, prices, linked)

law held.under_an_agreement_that_is_not_regulated_there_is_no_route:
  for +made: M.Date
  for +non_commercial: Bool
  for +secured: Bool
  for +early: Bool
  for +chain: M.Chain
  for +settlement: M.Settlement
  for +claim: M.Claim
  for +prices: +List<M.Sum>
  for +linked: M.Linked
  {M.route_of(M.Agreement{made, False{}, non_commercial, secured, early}, chain, settlement, claim, prices, linked) == M.Neither{} : M.Route}

def held.under_an_agreement_that_is_not_regulated_there_is_no_route(made, non_commercial, secured, early, chain, settlement, claim, prices, linked):
  no_way_in(M.any_covered(M.grounds(M.Agreement{made, False{}, non_commercial, secured, early}, chain, settlement, claim), prices), M.available_a(M.Agreement{made, False{}, non_commercial, secured, early}, chain, claim, linked),
    nothing_reached_covers_no_item(M.grounds(M.Agreement{made, False{}, non_commercial, secured, early}, chain, settlement, claim), prices, Laws.an_agreement_that_is_not_regulated_is_not_reached(made, non_commercial, secured, early, chain, settlement, claim)),
    Laws.section_75a_needs_a_regulated_agreement(made, non_commercial, secured, early, chain, claim, linked))

def Laws.under_an_agreement_that_is_not_regulated_there_is_no_route(made, non_commercial, secured, early, chain, settlement, claim, prices, linked):
  held.under_an_agreement_that_is_not_regulated_there_is_no_route(made, non_commercial, secured, early, chain, settlement, claim, prices, linked)

# What is open, stated outright
# -----------------------------

def Laws.section_75_reaches_section_12_b():
  {==}

def Laws.section_75_reaches_section_12_c():
  {==}

def Laws.section_75_does_not_reach_section_12_a():
  {==}

def Laws.section_75_does_not_reach_what_is_outside_section_12():
  {==}

def Laws.arrangements_of_neither_disregarded_kind_count_as_they_are(use, arrangements, knew):
  {==}

def Laws.credit_to_pay_a_supplier_is_credit_for_a_supplier():
  {==}

def Laws.unrestricted_credit_is_credit_for_a_supplier():
  {==}

def Laws.every_unsecured_renovation_agreement_from_21_march_2016_is_one(made, h):
  %Equal.sym(Bool, M.before(made, M.Date{2016n, 3n, 21n}), False{}, h) : {Bool.not(_) == True{} : Bool}
  {==}

def Laws.a_renovation_loan_over_60260_pounds_may_be_pursued():
  {==}

# Each reason for its own fact
# ----------------------------

def Laws.section_75_gives_each_reason_for_its_own_fact(made, regulated, non_commercial, secured, early, chain, settlement, misrepresentation, breach, financed, over_limit):
  {==}

def Laws.section_75a_gives_each_reason_for_its_own_fact(made, regulated, non_commercial, secured, early, chain, misrepresentation, breach, financed, over_limit, supplier_services, specified, value, credit, works, business, pursuit):
  {==}

def Laws.an_unlinked_agreement_is_given_only_the_general_reasons(made, regulated, non_commercial, secured, early, chain, misrepresentation, breach, financed, over_limit):
  {==}
