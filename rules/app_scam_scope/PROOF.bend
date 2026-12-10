# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. Helper lemmas sit above the claims
# they serve; the Boolean lemmas they need are in BOOL.bend.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../../base/DATE.bend as D
import ../../base/BOOL.bend as B

# Whatever is in scope or reimbursable, a payment that is reimbursable is in scope: i is
# whether it is in scope, and Bool.and(a, Bool.and(i, g)) whether it is reimbursable.
law or_absorbs_guarded:
  for i: Bool
  for s: Bool
  for a: Bool
  for g: Bool
  for t: Bool
  for ih: {Bool.or(s, t) == s : Bool}
  {Bool.or(Bool.or(i, s), Bool.or(Bool.and(a, Bool.and(i, g)), t)) == Bool.or(i, s) : Bool}

def or_absorbs_guarded(i, s, a, g, t, ih):
  match i:
    case True{}:
      {==}
    case False{}:
      match a:
        case True{}:
          ih
        case False{}:
          ih

# Money and the limits
# --------------------

def Laws.under_two_whole_millions_does_not_exceed_2_million(whole, left_over, h):
  %Equal.sym(Bool, Nat.is_lt(whole, 2n), True{}, h) :
    {Bool.or(_, Bool.and(Nat.is_eq(whole, 2n), Nat.is_eq(left_over, 0n))) == True{} : Bool}
  {==}

def Laws.exactly_2_million_does_not_exceed_2_million():
  {==}

def Laws.a_cent_over_2_million_exceeds_2_million(left_over):
  {==}

def Laws.three_million_or_more_exceeds_2_million(more, left_over):
  {==}

def Laws.under_a_whole_million_is_less_than_1_million(left_over):
  {==}

def Laws.a_million_or_more_is_not_less_than_1_million(more, left_over):
  {==}

# The payer
# ---------

def Laws.a_payer_who_is_not_a_service_user_is_not_a_consumer(individual, enterprise, persons, turnover, balance_sheet, charity, income):
  {==}

def Laws.an_individual_is_a_consumer(enterprise, persons, turnover, balance_sheet, charity, income):
  {==}

def Laws.fewer_than_ten_with_turnover_within_2_million_is_a_consumer(individual, persons, turnover, balance_sheet, charity, income, few, within):
  match individual:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(persons, 10n), True{}, few) :
        {Bool.or(Bool.and(_, Bool.or(M.not_over_2_million(turnover), M.not_over_2_million(balance_sheet))), Bool.and(charity, M.under_1_million(income))) == True{} : Bool}
      %Equal.sym(Bool, M.not_over_2_million(turnover), True{}, within) :
        {Bool.or(Bool.or(_, M.not_over_2_million(balance_sheet)), Bool.and(charity, M.under_1_million(income))) == True{} : Bool}
      {==}

def Laws.fewer_than_ten_with_balance_sheet_within_2_million_is_a_consumer(individual, persons, turnover, balance_sheet, charity, income, few, within):
  match individual:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(persons, 10n), True{}, few) :
        {Bool.or(Bool.and(_, Bool.or(M.not_over_2_million(turnover), M.not_over_2_million(balance_sheet))), Bool.and(charity, M.under_1_million(income))) == True{} : Bool}
      %Equal.sym(Bool, M.not_over_2_million(balance_sheet), True{}, within) :
        {Bool.or(Bool.or(M.not_over_2_million(turnover), _), Bool.and(charity, M.under_1_million(income))) == True{} : Bool}
      %Equal.sym(Bool, Bool.or(M.not_over_2_million(turnover), True{}), True{}, B.Bool.or_true_r(M.not_over_2_million(turnover))) :
        {Bool.or(_, Bool.and(charity, M.under_1_million(income))) == True{} : Bool}
      {==}

def Laws.an_enterprise_of_ten_or_more_is_not_a_consumer(more, turnover, balance_sheet, income):
  match more:
    case 0n:
      {==}
    case 1n+fewer:
      {==}

def Laws.an_enterprise_over_2_million_on_both_figures_is_not_a_consumer(persons, turnover, balance_sheet, income, over, also_over):
  %Equal.sym(Bool, M.not_over_2_million(turnover), False{}, over) :
    {Bool.or(Bool.and(Nat.is_lt(persons, 10n), Bool.or(_, M.not_over_2_million(balance_sheet))), False{}) == False{} : Bool}
  %Equal.sym(Bool, M.not_over_2_million(balance_sheet), False{}, also_over) :
    {Bool.or(Bool.and(Nat.is_lt(persons, 10n), _), False{}) == False{} : Bool}
  %Equal.sym(Bool, Bool.and(Nat.is_lt(persons, 10n), False{}), False{}, B.Bool.and_false_r(Nat.is_lt(persons, 10n))) :
    {Bool.or(_, False{}) == False{} : Bool}
  {==}

def Laws.a_charity_under_1_million_is_a_consumer(individual, enterprise, persons, turnover, balance_sheet, left_over):
  match individual:
    case True{}:
      {==}
    case False{}:
      B.Bool.or_true_r(Bool.and(enterprise, M.microenterprise(persons, turnover, balance_sheet)))

def Laws.a_charity_of_1_million_or_more_is_not_a_consumer(persons, turnover, balance_sheet, more, left_over):
  {==}

def Laws.an_enterprise_of_ten_or_more_and_a_charity_of_1_million_or_more_is_not_a_consumer(more, turnover, balance_sheet, more_income, left_over):
  match more:
    case 0n:
      {==}
    case 1n+fewer:
      {==}

def Laws.an_enterprise_over_2_million_on_both_figures_and_a_charity_of_1_million_or_more_is_not_a_consumer(persons, turnover, balance_sheet, more_income, left_over, over, also_over):
  %Equal.sym(Bool, M.not_over_2_million(turnover), False{}, over) :
    {Bool.or(Bool.and(Nat.is_lt(persons, 10n), Bool.or(_, M.not_over_2_million(balance_sheet))), False{}) == False{} : Bool}
  %Equal.sym(Bool, M.not_over_2_million(balance_sheet), False{}, also_over) :
    {Bool.or(Bool.and(Nat.is_lt(persons, 10n), _), False{}) == False{} : Bool}
  %Equal.sym(Bool, Bool.and(Nat.is_lt(persons, 10n), False{}), False{}, B.Bool.and_false_r(Nat.is_lt(persons, 10n))) :
    {Bool.or(_, False{}) == False{} : Bool}
  {==}

def Laws.a_payer_who_is_none_of_the_three_is_not_a_consumer(persons, turnover, balance_sheet, income):
  {==}

def Laws.the_figures_of_an_enterprise_the_payer_is_not_count_for_nothing(individual, persons, turnover, balance_sheet, other_persons, other_turnover, other_balance_sheet, charity, income):
  {==}

def Laws.the_income_of_a_charity_the_payer_is_not_counts_for_nothing(individual, enterprise, persons, turnover, balance_sheet, income, other_income):
  {==}

# The accounts
# ------------

def Laws.a_credit_union_is_excluded():
  {==}

def Laws.a_municipal_bank_is_excluded():
  {==}

def Laws.a_national_savings_bank_is_excluded():
  {==}

def Laws.another_firm_is_not_excluded():
  {==}

# The start, rule 3.2
# -------------------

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

# Each payment
# ------------

def Laws.a_payment_with_every_feature_is_in_scope(made, grounds, started):
  %Equal.sym(Bool, M.before_the_start(made), False{}, started) :
    {Bool.not(Bool.or(_, False{})) == True{} : Bool}
  {==}

def Laws.no_payment_of_a_payer_who_is_not_a_consumer_is_in_scope(payment):
  match payment:
    case M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}:
      match sending:
        case M.Sending{holder, s_uk, s_provider}:
          match receiving:
            case M.Receiving{controlled, r_uk, r_user, r_provider}:
              {==}

# A payment that fails the test at one place, whatever the others, is not in scope. One
# lemma for each place of M.Tests, in its order.

law or_l_not:
  for +a: Bool
  for +b: Bool
  for h: {a == True{} : Bool}
  {Bool.not(Bool.or(a, b)) == False{} : Bool}

def or_l_not(a, b, h):
  %Equal.sym(Bool, a, True{}, h) :
    {Bool.not(Bool.or(_, b)) == False{} : Bool}
  {==}

law or_r_not:
  for +a: Bool
  for +b: Bool
  for h: {Bool.not(b) == False{} : Bool}
  {Bool.not(Bool.or(a, b)) == False{} : Bool}

def or_r_not(a, b, h):
  match a:
    case True{}:
      {==}
    case False{}:
      h

law not_of_true:
  for +a: Bool
  for h: {a == True{} : Bool}
  {Bool.not(a) == False{} : Bool}

def not_of_true(a, h):
  %Equal.sym(Bool, a, True{}, h) :
    {Bool.not(_) == False{} : Bool}
  {==}

law failed_at_2:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t2 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_2(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_l_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), h))

law failed_at_3:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t3 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_3(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_l_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), h)))

law failed_at_4:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t4 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_4(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_l_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), h))))

law failed_at_5:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t5 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_5(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_l_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), h)))))

law failed_at_6:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t6 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_6(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_l_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), h))))))

law failed_at_7:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t7 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_7(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_l_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), h)))))))

law failed_at_8:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t8 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_8(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_l_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), h))))))))

law failed_at_9:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t9 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_9(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_r_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), or_l_not(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))), h)))))))))

law failed_at_10:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t10 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_10(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_r_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), or_r_not(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))), or_l_not(t10, Bool.or(t11, Bool.or(t12, t13)), h))))))))))

law failed_at_11:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t11 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_11(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_r_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), or_r_not(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))), or_r_not(t10, Bool.or(t11, Bool.or(t12, t13)), or_l_not(t11, Bool.or(t12, t13), h)))))))))))

law failed_at_12:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t12 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_12(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_r_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), or_r_not(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))), or_r_not(t10, Bool.or(t11, Bool.or(t12, t13)), or_r_not(t11, Bool.or(t12, t13), or_l_not(t12, t13, h))))))))))))

law failed_at_13:
  for +t1: Bool
  for +t2: Bool
  for +t3: Bool
  for +t4: Bool
  for +t5: Bool
  for +t6: Bool
  for +t7: Bool
  for +t8: Bool
  for +t9: Bool
  for +t10: Bool
  for +t11: Bool
  for +t12: Bool
  for +t13: Bool
  for h: {t13 == True{} : Bool}
  {Bool.not(M.any_failed(M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13})) == False{} : Bool}

def failed_at_13(t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, h):
  or_r_not(t1, Bool.or(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))))), or_r_not(t2, Bool.or(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))))), or_r_not(t3, Bool.or(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))))), or_r_not(t4, Bool.or(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))))), or_r_not(t5, Bool.or(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))))), or_r_not(t6, Bool.or(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))))), or_r_not(t7, Bool.or(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))))), or_r_not(t8, Bool.or(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13)))), or_r_not(t9, Bool.or(t10, Bool.or(t11, Bool.or(t12, t13))), or_r_not(t10, Bool.or(t11, Bool.or(t12, t13)), or_r_not(t11, Bool.or(t12, t13), or_r_not(t12, t13, not_of_true(t13, h)))))))))))))

def Laws.a_payment_made_before_the_start_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, sending, receiving, grounds, before):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          failed_at_2(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), before)

def Laws.a_payment_not_through_faster_payments_is_not_in_scope(consumer, made, in_uk, authorised, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          failed_at_3(Bool.not(consumer), M.before_the_start(made), Bool.not(False{}), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_not_executed_in_the_uk_is_not_in_scope(consumer, made, fps, authorised, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          failed_at_4(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(False{}), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_not_authorised_by_the_payer_is_not_in_scope(consumer, made, fps, in_uk, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          failed_at_5(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(False{}), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_that_was_not_an_app_scam_is_not_in_scope(consumer, made, fps, in_uk, authorised, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          failed_at_6(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(False{}), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_from_an_account_the_payer_does_not_hold_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, uk, provider, receiving, grounds):
  match receiving:
    case M.Receiving{controlled, r_uk, r_user, r_provider}:
      failed_at_7(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(False{}), Bool.not(uk), M.excluded(provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_from_an_account_not_held_in_the_uk_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, holder, provider, receiving, grounds):
  match receiving:
    case M.Receiving{controlled, r_uk, r_user, r_provider}:
      failed_at_8(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(False{}), M.excluded(provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), {==})

def Laws.a_payment_from_an_account_of_an_excluded_firm_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, holder, uk, provider, receiving, grounds, excluded):
  match receiving:
    case M.Receiving{controlled, r_uk, r_user, r_provider}:
      failed_at_9(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(uk), M.excluded(provider), controlled, Bool.not(r_uk), Bool.not(r_user), M.excluded(r_provider), excluded)

def Laws.a_payment_into_an_account_the_payer_controls_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, sending, uk, user, provider, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      failed_at_10(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), True{}, Bool.not(uk), Bool.not(user), M.excluded(provider), {==})

def Laws.a_payment_into_an_account_not_held_in_the_uk_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, sending, controlled, user, provider, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      failed_at_11(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(False{}), Bool.not(user), M.excluded(provider), {==})

def Laws.a_payment_into_an_account_not_provided_to_a_service_user_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, sending, controlled, uk, provider, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      failed_at_12(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(uk), Bool.not(False{}), M.excluded(provider), {==})

def Laws.a_payment_into_an_account_of_an_excluded_firm_is_not_in_scope(consumer, made, fps, in_uk, authorised, scam, sending, controlled, uk, user, provider, grounds, excluded):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      failed_at_13(Bool.not(consumer), M.before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), M.excluded(s_provider), controlled, Bool.not(uk), Bool.not(user), M.excluded(provider), excluded)

# Each test of scope, by its place
# ---------------------------------

def Laws.the_test_payer_not_a_consumer_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_made_before_7_october_2024_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_not_through_faster_payments_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_not_executed_in_the_uk_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_not_authorised_by_the_payer_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_not_an_app_scam_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_sending_account_not_held_by_the_payer_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_sending_account_not_held_in_the_uk_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_sending_account_provided_by_an_excluded_firm_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_receiving_account_controlled_by_the_payer_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_receiving_account_not_held_in_the_uk_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_receiving_account_not_provided_to_a_service_user_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

def Laws.the_test_receiving_account_provided_by_an_excluded_firm_is_its_fact(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  {==}

# The reason codes
# ----------------

def Laws.code_i_is_given_exactly_for_a_payment_before_the_start(consumer, made, fps, in_uk, authorised, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          match grounds:
            case M.Grounds{caution, party, dishonest, dispute, unlawful, late}:
              B.Bool.or_false_r(M.before_the_start(made))

def Laws.code_ii_is_given_exactly_for_an_unlawful_purpose(consumer, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          {==}

def Laws.code_iii_is_given_exactly_for_a_payment_not_through_faster_payments(consumer, made, fps, in_uk, authorised, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          match grounds:
            case M.Grounds{caution, party, dishonest, dispute, unlawful, late}:
              B.Bool.or_false_r(Bool.not(fps))

def Laws.code_iv_is_given_exactly_for_a_payment_outside_the_uk(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  match grounds:
    case M.Grounds{caution, party, dishonest, dispute, unlawful, late}:
      B.Bool.or_false_r(Bool.or(Bool.not(in_uk), Bool.or(Bool.not(s_uk), Bool.not(r_uk))))

def Laws.code_v_is_given_exactly_for_a_private_civil_dispute(consumer, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          {==}

def Laws.code_vi_is_given_exactly_for_a_payer_who_is_not_a_consumer(consumer, made, fps, in_uk, authorised, scam, sending, receiving, grounds):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          match grounds:
            case M.Grounds{caution, party, dishonest, dispute, unlawful, late}:
              B.Bool.or_false_r(Bool.not(consumer))

def Laws.code_vii_is_given_exactly_for_a_payment_that_is_not_an_app_scam(consumer, made, fps, in_uk, authorised, scam, holder, s_uk, s_provider, controlled, r_uk, r_user, r_provider, grounds):
  match grounds:
    case M.Grounds{caution, party, dishonest, dispute, unlawful, late}:
      B.Bool.or_false_r(Bool.or(Bool.not(authorised), Bool.or(Bool.not(scam), Bool.or(Bool.not(holder), Bool.or(M.excluded(s_provider), Bool.or(controlled, Bool.or(Bool.not(r_user), M.excluded(r_provider))))))))

def Laws.code_viii_is_given_exactly_for_the_consumer_standard_of_caution(consumer, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          {==}

def Laws.code_ix_is_given_exactly_for_a_late_report(consumer, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          {==}

def Laws.code_x_is_given_exactly_for_party_to_the_fraud_or_claiming_dishonestly(consumer, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late):
  match sending:
    case M.Sending{holder, s_uk, s_provider}:
      match receiving:
        case M.Receiving{controlled, r_uk, r_user, r_provider}:
          {==}

# Whether a payment is reimbursable
# ---------------------------------

def Laws.no_payment_is_reimbursable_before_it_is_assessed(consumer, payment):
  {==}

def Laws.a_payment_outside_scope_is_never_reimbursable(consumer, assessed, payment, outside):
  %Equal.sym(Bool, M.in_scope(consumer, payment), False{}, outside) :
    {Bool.and(assessed, Bool.and(_, Bool.not(M.any_ground(M.grounds_of(payment))))) == False{} : Bool}
  B.Bool.and_false_r(assessed)

def Laws.a_payment_refused_on_a_ground_is_not_reimbursable(consumer, assessed, made, fps, in_uk, authorised, scam, sending, receiving, caution, party, dishonest, dispute, unlawful, late, refused):
  match assessed:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, Bool.or(caution, Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, late))))), True{}, refused) :
        {Bool.and(M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}}), Bool.not(_)) == False{} : Bool}
      B.Bool.and_false_r(M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}}))

def Laws.a_payment_in_scope_with_no_ground_is_reimbursable(consumer, made, fps, in_uk, authorised, scam, sending, receiving, inside):
  %Equal.sym(Bool, M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, Laws.no_ground()}), True{}, inside) :
    {Bool.and(_, True{}) == True{} : Bool}
  {==}

# The claim
# ---------

# LAWS.bend asks of the payments one by one, in its own words, whether any is in scope or
# reimbursable; the model's answers are the same.
law in_scope_as_the_model_asks:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for +value: Bool
  for h: {Laws.in_scope_somewhere(consumer, payments) == value : Bool}
  {M.any_in_scope(consumer, payments) == value : Bool}

law the_same_in_scope:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  {Laws.in_scope_somewhere(consumer, payments) == M.any_in_scope(consumer, payments) : Bool}

def the_same_in_scope(consumer, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      Equal.cong(Bool, Bool, y => Bool.or(M.in_scope(consumer, p), y),
        Laws.in_scope_somewhere(consumer, rest), M.any_in_scope(consumer, rest),
        the_same_in_scope(consumer, rest))

def in_scope_as_the_model_asks(consumer, payments, value, h):
  Equal.trans(Bool, M.any_in_scope(consumer, payments), Laws.in_scope_somewhere(consumer, payments), value,
    Equal.sym(Bool, Laws.in_scope_somewhere(consumer, payments), M.any_in_scope(consumer, payments), the_same_in_scope(consumer, payments)),
    h)

law the_same_reimbursable:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  {Laws.reimbursable_somewhere(consumer, assessed, payments) == M.any_reimbursable(consumer, assessed, payments) : Bool}

def the_same_reimbursable(consumer, assessed, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      Equal.cong(Bool, Bool, y => Bool.or(M.reimbursable(consumer, assessed, p), y),
        Laws.reimbursable_somewhere(consumer, assessed, rest), M.any_reimbursable(consumer, assessed, rest),
        the_same_reimbursable(consumer, assessed, rest))

law reimbursable_as_the_model_asks:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  for +value: Bool
  for h: {Laws.reimbursable_somewhere(consumer, assessed, payments) == value : Bool}
  {M.any_reimbursable(consumer, assessed, payments) == value : Bool}

def reimbursable_as_the_model_asks(consumer, assessed, payments, value, h):
  Equal.trans(Bool, M.any_reimbursable(consumer, assessed, payments), Laws.reimbursable_somewhere(consumer, assessed, payments), value,
    Equal.sym(Bool, Laws.reimbursable_somewhere(consumer, assessed, payments), M.any_reimbursable(consumer, assessed, payments), the_same_reimbursable(consumer, assessed, payments)),
    h)

# A claim with a reimbursable payment has a payment in scope.
law in_scope_or_reimbursable_is_in_scope:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  {Bool.or(M.any_in_scope(consumer, payments), M.any_reimbursable(consumer, assessed, payments)) == M.any_in_scope(consumer, payments) : Bool}

def in_scope_or_reimbursable_is_in_scope(consumer, assessed, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      or_absorbs_guarded(M.in_scope(consumer, p), M.any_in_scope(consumer, rest), assessed,
        Bool.not(M.any_ground(M.grounds_of(p))), M.any_reimbursable(consumer, assessed, rest),
        in_scope_or_reimbursable_is_in_scope(consumer, assessed, rest))

law some_reimbursable_means_some_in_scope:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  for h: {M.any_reimbursable(consumer, assessed, payments) == True{} : Bool}
  {M.any_in_scope(consumer, payments) == True{} : Bool}

def some_reimbursable_means_some_in_scope(consumer, assessed, payments, h):
  Equal.trans(Bool, M.any_in_scope(consumer, payments),
    Bool.or(M.any_in_scope(consumer, payments), M.any_reimbursable(consumer, assessed, payments)), True{},
    Equal.sym(Bool, Bool.or(M.any_in_scope(consumer, payments), M.any_reimbursable(consumer, assessed, payments)), M.any_in_scope(consumer, payments),
      in_scope_or_reimbursable_is_in_scope(consumer, assessed, payments)),
    B.Bool.or_r(M.any_in_scope(consumer, payments), M.any_reimbursable(consumer, assessed, payments), h))

def Laws.a_claim_with_no_payment_in_scope_is_rejected_as_such(consumer, assessed, payments, none):
  %Equal.sym(Bool, M.any_in_scope(consumer, payments), False{}, in_scope_as_the_model_asks(consumer, payments, False{}, none)) :
    {M.decide(_, assessed, M.any_reimbursable(consumer, assessed, payments)) == M.NoPaymentInScope{} : M.Outcome}
  {==}

def Laws.its_codes_are_every_code_of_its_payments(consumer, assessed, payments, none):
  %Equal.sym(M.Outcome, M.outcome(consumer, assessed, payments), M.NoPaymentInScope{}, Laws.a_claim_with_no_payment_in_scope_is_rejected_as_such(consumer, assessed, payments, none)) :
    {M.codes_if_rejected(_, M.every_code(consumer, payments)) == M.every_code(consumer, payments) : M.Codes}
  {==}

def Laws.a_claim_with_a_payment_in_scope_goes_on_to_be_assessed(consumer, payments, some):
  %Equal.sym(Bool, M.any_in_scope(consumer, payments), True{}, in_scope_as_the_model_asks(consumer, payments, True{}, some)) :
    {M.decide(_, False{}, M.any_reimbursable(consumer, False{}, payments)) == M.InScope{} : M.Outcome}
  {==}

def Laws.a_claim_going_on_to_be_assessed_has_no_code(consumer, payments, some):
  %Equal.sym(M.Outcome, M.outcome(consumer, False{}, payments), M.InScope{}, Laws.a_claim_with_a_payment_in_scope_goes_on_to_be_assessed(consumer, payments, some)) :
    {M.codes_if_rejected(_, M.every_code(consumer, payments)) == Laws.none_given() : M.Codes}
  {==}

law includes_one_when_some_is_reimbursable:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for +ar: {M.any_reimbursable(consumer, True{}, payments) == True{} : Bool}
  {M.outcome(consumer, True{}, payments) == M.IncludesReimbursable{} : M.Outcome}

def includes_one_when_some_is_reimbursable(consumer, payments, ar):
  %Equal.sym(Bool, M.any_in_scope(consumer, payments), True{}, some_reimbursable_means_some_in_scope(consumer, True{}, payments, ar)) :
    {M.decide(_, True{}, M.any_reimbursable(consumer, True{}, payments)) == M.IncludesReimbursable{} : M.Outcome}
  %Equal.sym(Bool, M.any_reimbursable(consumer, True{}, payments), True{}, ar) :
    {M.decide(True{}, True{}, _) == M.IncludesReimbursable{} : M.Outcome}
  {==}

def Laws.an_assessed_claim_with_a_reimbursable_payment_includes_one(consumer, payments, some):
  includes_one_when_some_is_reimbursable(consumer, payments, reimbursable_as_the_model_asks(consumer, True{}, payments, True{}, some))

def Laws.a_claim_with_a_reimbursable_payment_has_no_code(consumer, payments, some):
  %Equal.sym(M.Outcome, M.outcome(consumer, True{}, payments), M.IncludesReimbursable{}, Laws.an_assessed_claim_with_a_reimbursable_payment_includes_one(consumer, payments, some)) :
    {M.codes_if_rejected(_, M.every_code(consumer, payments)) == Laws.none_given() : M.Codes}
  {==}

def Laws.an_assessed_claim_with_nothing_reimbursable_is_rejected(consumer, payments, some, none):
  %Equal.sym(Bool, M.any_in_scope(consumer, payments), True{}, in_scope_as_the_model_asks(consumer, payments, True{}, some)) :
    {M.decide(_, True{}, M.any_reimbursable(consumer, True{}, payments)) == M.Rejected{} : M.Outcome}
  %Equal.sym(Bool, M.any_reimbursable(consumer, True{}, payments), False{}, reimbursable_as_the_model_asks(consumer, True{}, payments, False{}, none)) :
    {M.decide(True{}, True{}, _) == M.Rejected{} : M.Outcome}
  {==}

def Laws.a_rejected_claim_has_every_code_of_its_payments(consumer, payments, some, none):
  %Equal.sym(M.Outcome, M.outcome(consumer, True{}, payments), M.Rejected{}, Laws.an_assessed_claim_with_nothing_reimbursable_is_rejected(consumer, payments, some, none)) :
    {M.codes_if_rejected(_, M.every_code(consumer, payments)) == M.every_code(consumer, payments) : M.Codes}
  {==}

law in_scope_somewhere_at_a_place:
  for +consumer: Bool
  for before: +List<M.Payment>
  for +payment: M.Payment
  for +after: +List<M.Payment>
  for +h: {M.in_scope(consumer, payment) == True{} : Bool}
  {Laws.in_scope_somewhere(consumer, Laws.followed(before, payment <> after)) == True{} : Bool}

def in_scope_somewhere_at_a_place(consumer, before, payment, after, h):
  match before:
    case Nil{}:
      %Equal.sym(Bool, M.in_scope(consumer, payment), True{}, h) :
        {Bool.or(_, Laws.in_scope_somewhere(consumer, after)) == True{} : Bool}
      {==}
    case q <> more:
      %Equal.sym(Bool, Laws.in_scope_somewhere(consumer, Laws.followed(more, payment <> after)), True{}, in_scope_somewhere_at_a_place(consumer, more, payment, after, h)) :
        {Bool.or(M.in_scope(consumer, q), _) == True{} : Bool}
      B.Bool.or_true_r(M.in_scope(consumer, q))

law reimbursable_somewhere_at_a_place:
  for +consumer: Bool
  for before: +List<M.Payment>
  for +payment: M.Payment
  for +after: +List<M.Payment>
  for +h: {M.reimbursable(consumer, True{}, payment) == True{} : Bool}
  {Laws.reimbursable_somewhere(consumer, True{}, Laws.followed(before, payment <> after)) == True{} : Bool}

def reimbursable_somewhere_at_a_place(consumer, before, payment, after, h):
  match before:
    case Nil{}:
      %Equal.sym(Bool, M.reimbursable(consumer, True{}, payment), True{}, h) :
        {Bool.or(_, Laws.reimbursable_somewhere(consumer, True{}, after)) == True{} : Bool}
      {==}
    case q <> more:
      %Equal.sym(Bool, Laws.reimbursable_somewhere(consumer, True{}, Laws.followed(more, payment <> after)), True{}, reimbursable_somewhere_at_a_place(consumer, more, payment, after, h)) :
        {Bool.or(M.reimbursable(consumer, True{}, q), _) == True{} : Bool}
      B.Bool.or_true_r(M.reimbursable(consumer, True{}, q))

def Laws.a_claim_with_a_payment_in_scope_at_any_place_goes_on_to_be_assessed(consumer, before, payment, after, h):
  Laws.a_claim_with_a_payment_in_scope_goes_on_to_be_assessed(consumer, Laws.followed(before, payment <> after), in_scope_somewhere_at_a_place(consumer, before, payment, after, h))

def Laws.an_assessed_claim_with_a_reimbursable_payment_at_any_place_includes_one(consumer, before, payment, after, h):
  Laws.an_assessed_claim_with_a_reimbursable_payment_includes_one(consumer, Laws.followed(before, payment <> after), reimbursable_somewhere_at_a_place(consumer, before, payment, after, h))

def Laws.a_claim_with_no_payments_has_no_code(consumer):
  {==}

# Two payments' codes may be taken in either order.
law both_swap:
  for a: M.Codes
  for b: M.Codes
  for c: M.Codes
  {M.both(a, M.both(b, c)) == M.both(b, M.both(a, c)) : M.Codes}

def both_swap(a, b, c):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          match c:
            case M.Codes{c1, c2, c3, c4, c5, c6, c7, c8, c9, c10}:
              %Equal.sym(Bool, Bool.or(a1, Bool.or(b1, c1)), Bool.or(b1, Bool.or(a1, c1)), B.Bool.or_swap(a1, b1, c1)) :
                {M.Codes{_, Bool.or(a2, Bool.or(b2, c2)), Bool.or(a3, Bool.or(b3, c3)), Bool.or(a4, Bool.or(b4, c4)), Bool.or(a5, Bool.or(b5, c5)), Bool.or(a6, Bool.or(b6, c6)), Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a2, Bool.or(b2, c2)), Bool.or(b2, Bool.or(a2, c2)), B.Bool.or_swap(a2, b2, c2)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), _, Bool.or(a3, Bool.or(b3, c3)), Bool.or(a4, Bool.or(b4, c4)), Bool.or(a5, Bool.or(b5, c5)), Bool.or(a6, Bool.or(b6, c6)), Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a3, Bool.or(b3, c3)), Bool.or(b3, Bool.or(a3, c3)), B.Bool.or_swap(a3, b3, c3)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), _, Bool.or(a4, Bool.or(b4, c4)), Bool.or(a5, Bool.or(b5, c5)), Bool.or(a6, Bool.or(b6, c6)), Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a4, Bool.or(b4, c4)), Bool.or(b4, Bool.or(a4, c4)), B.Bool.or_swap(a4, b4, c4)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), _, Bool.or(a5, Bool.or(b5, c5)), Bool.or(a6, Bool.or(b6, c6)), Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a5, Bool.or(b5, c5)), Bool.or(b5, Bool.or(a5, c5)), B.Bool.or_swap(a5, b5, c5)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), _, Bool.or(a6, Bool.or(b6, c6)), Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a6, Bool.or(b6, c6)), Bool.or(b6, Bool.or(a6, c6)), B.Bool.or_swap(a6, b6, c6)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), _, Bool.or(a7, Bool.or(b7, c7)), Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a7, Bool.or(b7, c7)), Bool.or(b7, Bool.or(a7, c7)), B.Bool.or_swap(a7, b7, c7)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), _, Bool.or(a8, Bool.or(b8, c8)), Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a8, Bool.or(b8, c8)), Bool.or(b8, Bool.or(a8, c8)), B.Bool.or_swap(a8, b8, c8)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), _, Bool.or(a9, Bool.or(b9, c9)), Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a9, Bool.or(b9, c9)), Bool.or(b9, Bool.or(a9, c9)), B.Bool.or_swap(a9, b9, c9)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), _, Bool.or(a10, Bool.or(b10, c10))} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              %Equal.sym(Bool, Bool.or(a10, Bool.or(b10, c10)), Bool.or(b10, Bool.or(a10, c10)), B.Bool.or_swap(a10, b10, c10)) :
                {M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), _} == M.Codes{Bool.or(b1, Bool.or(a1, c1)), Bool.or(b2, Bool.or(a2, c2)), Bool.or(b3, Bool.or(a3, c3)), Bool.or(b4, Bool.or(a4, c4)), Bool.or(b5, Bool.or(a5, c5)), Bool.or(b6, Bool.or(a6, c6)), Bool.or(b7, Bool.or(a7, c7)), Bool.or(b8, Bool.or(a8, c8)), Bool.or(b9, Bool.or(a9, c9)), Bool.or(b10, Bool.or(a10, c10))} : M.Codes}
              {==}

def Laws.each_payment_adds_its_own_codes_wherever_it_is_listed(consumer, before, payment, after):
  match before:
    case Nil{}:
      {==}
    case q <> more:
      Equal.trans(M.Codes,
        M.both(M.codes(consumer, q), M.every_code(consumer, Laws.followed(more, payment <> after))),
        M.both(M.codes(consumer, q), M.both(M.codes(consumer, payment), M.every_code(consumer, Laws.followed(more, after)))),
        M.both(M.codes(consumer, payment), M.both(M.codes(consumer, q), M.every_code(consumer, Laws.followed(more, after)))),
        Equal.cong(M.Codes, M.Codes, y => M.both(M.codes(consumer, q), y),
          M.every_code(consumer, Laws.followed(more, payment <> after)),
          M.both(M.codes(consumer, payment), M.every_code(consumer, Laws.followed(more, after))),
          Laws.each_payment_adds_its_own_codes_wherever_it_is_listed(consumer, more, payment, after)),
        both_swap(M.codes(consumer, q), M.codes(consumer, payment), M.every_code(consumer, Laws.followed(more, after))))

# A payer who is not a Consumer has no payment in scope.
law nothing_in_scope_for_one_not_a_consumer:
  for +payments: +List<M.Payment>
  {M.any_in_scope(False{}, payments) == False{} : Bool}

def nothing_in_scope_for_one_not_a_consumer(payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      %Equal.sym(Bool, M.in_scope(False{}, p), False{}, Laws.no_payment_of_a_payer_who_is_not_a_consumer_is_in_scope(p)) :
        {Bool.or(_, M.any_in_scope(False{}, rest)) == False{} : Bool}
      nothing_in_scope_for_one_not_a_consumer(rest)

def Laws.a_claim_by_a_payer_who_is_not_a_consumer_has_no_payment_in_scope(assessed, payment, rest):
  %Equal.sym(Bool, M.any_in_scope(False{}, payment <> rest), False{}, nothing_in_scope_for_one_not_a_consumer(payment <> rest)) :
    {M.decide(_, assessed, M.any_reimbursable(False{}, assessed, payment <> rest)) == M.NoPaymentInScope{} : M.Outcome}
  {==}

# Code (vi) of two sets of codes together is code (vi) of either.
law vi_of_both:
  for a: M.Codes
  for b: M.Codes
  {Laws.code_vi(M.both(a, b)) == Bool.or(Laws.code_vi(a), Laws.code_vi(b)) : Bool}

def vi_of_both(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.and_is_rejected_with_code_vi(assessed, payment, rest):
  match payment:
    case M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}:
      %Equal.sym(M.Outcome, M.outcome(False{}, assessed, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds} <> rest), M.NoPaymentInScope{},
        Laws.a_claim_by_a_payer_who_is_not_a_consumer_has_no_payment_in_scope(assessed, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}, rest)) :
        {Laws.code_vi(M.codes_if_rejected(_, M.every_code(False{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds} <> rest))) == True{} : Bool}
      %Equal.sym(Bool, Laws.code_vi(M.both(M.codes(False{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}), M.every_code(False{}, rest))),
        Bool.or(Laws.code_vi(M.codes(False{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds})), Laws.code_vi(M.every_code(False{}, rest))),
        vi_of_both(M.codes(False{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}), M.every_code(False{}, rest))) :
        {_ == True{} : Bool}
      %Equal.sym(Bool, Laws.code_vi(M.codes(False{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds})), Bool.not(False{}),
        Laws.code_vi_is_given_exactly_for_a_payer_who_is_not_a_consumer(False{}, made, fps, in_uk, authorised, scam, sending, receiving, grounds)) :
        {Bool.or(_, Laws.code_vi(M.every_code(False{}, rest))) == True{} : Bool}
      {==}

# The order of the payments
# -------------------------

# Each fact about a claim is built up payment by payment. Taking one payment out of the
# list and putting it first leaves each as it was, so any relisting does.

law in_scope_with_one_taken_out:
  for +consumer: Bool
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Bool.or(M.in_scope(consumer, Laws.taken_payment(rest, pick, p)), M.any_in_scope(consumer, Laws.left_payments(rest, pick, p))) == Bool.or(M.in_scope(consumer, p), M.any_in_scope(consumer, rest)) : Bool}

def in_scope_with_one_taken_out(consumer, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Bool,
            Bool.or(M.in_scope(consumer, Laws.taken_payment(more, q, r)), Bool.or(M.in_scope(consumer, p), M.any_in_scope(consumer, Laws.left_payments(more, q, r)))),
            Bool.or(M.in_scope(consumer, p), Bool.or(M.in_scope(consumer, Laws.taken_payment(more, q, r)), M.any_in_scope(consumer, Laws.left_payments(more, q, r)))),
            Bool.or(M.in_scope(consumer, p), Bool.or(M.in_scope(consumer, r), M.any_in_scope(consumer, more))),
            B.Bool.or_swap(M.in_scope(consumer, Laws.taken_payment(more, q, r)), M.in_scope(consumer, p), M.any_in_scope(consumer, Laws.left_payments(more, q, r))),
            Equal.cong(Bool, Bool, y => Bool.or(M.in_scope(consumer, p), y),
              Bool.or(M.in_scope(consumer, Laws.taken_payment(more, q, r)), M.any_in_scope(consumer, Laws.left_payments(more, q, r))), Bool.or(M.in_scope(consumer, r), M.any_in_scope(consumer, more)),
              in_scope_with_one_taken_out(consumer, more, q, r)))

law in_scope_however_listed:
  for +consumer: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.any_in_scope(consumer, Laws.relisted(picks, payments)) == M.any_in_scope(consumer, payments) : Bool}

def in_scope_however_listed(consumer, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Bool,
            Bool.or(M.in_scope(consumer, Laws.taken_payment(rest, pick, p)), M.any_in_scope(consumer, Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Bool.or(M.in_scope(consumer, Laws.taken_payment(rest, pick, p)), M.any_in_scope(consumer, Laws.left_payments(rest, pick, p))),
            Bool.or(M.in_scope(consumer, p), M.any_in_scope(consumer, rest)),
            Equal.cong(Bool, Bool, y => Bool.or(M.in_scope(consumer, Laws.taken_payment(rest, pick, p)), y),
              M.any_in_scope(consumer, Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.any_in_scope(consumer, Laws.left_payments(rest, pick, p)),
              in_scope_however_listed(consumer, later, Laws.left_payments(rest, pick, p))),
            in_scope_with_one_taken_out(consumer, rest, pick, p))

law reimbursable_with_one_taken_out:
  for +consumer: Bool
  for +assessed: Bool
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(rest, pick, p)), M.any_reimbursable(consumer, assessed, Laws.left_payments(rest, pick, p))) == Bool.or(M.reimbursable(consumer, assessed, p), M.any_reimbursable(consumer, assessed, rest)) : Bool}

def reimbursable_with_one_taken_out(consumer, assessed, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(Bool,
            Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(more, q, r)), Bool.or(M.reimbursable(consumer, assessed, p), M.any_reimbursable(consumer, assessed, Laws.left_payments(more, q, r)))),
            Bool.or(M.reimbursable(consumer, assessed, p), Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(more, q, r)), M.any_reimbursable(consumer, assessed, Laws.left_payments(more, q, r)))),
            Bool.or(M.reimbursable(consumer, assessed, p), Bool.or(M.reimbursable(consumer, assessed, r), M.any_reimbursable(consumer, assessed, more))),
            B.Bool.or_swap(M.reimbursable(consumer, assessed, Laws.taken_payment(more, q, r)), M.reimbursable(consumer, assessed, p), M.any_reimbursable(consumer, assessed, Laws.left_payments(more, q, r))),
            Equal.cong(Bool, Bool, y => Bool.or(M.reimbursable(consumer, assessed, p), y),
              Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(more, q, r)), M.any_reimbursable(consumer, assessed, Laws.left_payments(more, q, r))), Bool.or(M.reimbursable(consumer, assessed, r), M.any_reimbursable(consumer, assessed, more)),
              reimbursable_with_one_taken_out(consumer, assessed, more, q, r)))

law reimbursable_however_listed:
  for +consumer: Bool
  for +assessed: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.any_reimbursable(consumer, assessed, Laws.relisted(picks, payments)) == M.any_reimbursable(consumer, assessed, payments) : Bool}

def reimbursable_however_listed(consumer, assessed, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(Bool,
            Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(rest, pick, p)), M.any_reimbursable(consumer, assessed, Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(rest, pick, p)), M.any_reimbursable(consumer, assessed, Laws.left_payments(rest, pick, p))),
            Bool.or(M.reimbursable(consumer, assessed, p), M.any_reimbursable(consumer, assessed, rest)),
            Equal.cong(Bool, Bool, y => Bool.or(M.reimbursable(consumer, assessed, Laws.taken_payment(rest, pick, p)), y),
              M.any_reimbursable(consumer, assessed, Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.any_reimbursable(consumer, assessed, Laws.left_payments(rest, pick, p)),
              reimbursable_however_listed(consumer, assessed, later, Laws.left_payments(rest, pick, p))),
            reimbursable_with_one_taken_out(consumer, assessed, rest, pick, p))

law codes_with_one_taken_out:
  for +consumer: Bool
  for +rest: +List<M.Payment>
  for +pick: Nat
  for +p: M.Payment
  {M.both(M.codes(consumer, Laws.taken_payment(rest, pick, p)), M.every_code(consumer, Laws.left_payments(rest, pick, p))) == M.both(M.codes(consumer, p), M.every_code(consumer, rest)) : M.Codes}

def codes_with_one_taken_out(consumer, rest, pick, p):
  match rest:
    case Nil{}:
      {==}
    case r <> more:
      match pick:
        case 0n:
          {==}
        case 1n+q:
          Equal.trans(M.Codes,
            M.both(M.codes(consumer, Laws.taken_payment(more, q, r)), M.both(M.codes(consumer, p), M.every_code(consumer, Laws.left_payments(more, q, r)))),
            M.both(M.codes(consumer, p), M.both(M.codes(consumer, Laws.taken_payment(more, q, r)), M.every_code(consumer, Laws.left_payments(more, q, r)))),
            M.both(M.codes(consumer, p), M.both(M.codes(consumer, r), M.every_code(consumer, more))),
            both_swap(M.codes(consumer, Laws.taken_payment(more, q, r)), M.codes(consumer, p), M.every_code(consumer, Laws.left_payments(more, q, r))),
            Equal.cong(M.Codes, M.Codes, y => M.both(M.codes(consumer, p), y),
              M.both(M.codes(consumer, Laws.taken_payment(more, q, r)), M.every_code(consumer, Laws.left_payments(more, q, r))), M.both(M.codes(consumer, r), M.every_code(consumer, more)),
              codes_with_one_taken_out(consumer, more, q, r)))

law codes_however_listed:
  for +consumer: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.every_code(consumer, Laws.relisted(picks, payments)) == M.every_code(consumer, payments) : M.Codes}

def codes_however_listed(consumer, picks, payments):
  match picks:
    case Nil{}:
      {==}
    case pick <> later:
      match payments:
        case Nil{}:
          {==}
        case p <> rest:
          Equal.trans(M.Codes,
            M.both(M.codes(consumer, Laws.taken_payment(rest, pick, p)), M.every_code(consumer, Laws.relisted(later, Laws.left_payments(rest, pick, p)))),
            M.both(M.codes(consumer, Laws.taken_payment(rest, pick, p)), M.every_code(consumer, Laws.left_payments(rest, pick, p))),
            M.both(M.codes(consumer, p), M.every_code(consumer, rest)),
            Equal.cong(M.Codes, M.Codes, y => M.both(M.codes(consumer, Laws.taken_payment(rest, pick, p)), y),
              M.every_code(consumer, Laws.relisted(later, Laws.left_payments(rest, pick, p))), M.every_code(consumer, Laws.left_payments(rest, pick, p)),
              codes_however_listed(consumer, later, Laws.left_payments(rest, pick, p))),
            codes_with_one_taken_out(consumer, rest, pick, p))

def Laws.however_the_payments_are_listed_the_outcome_is_the_same(consumer, assessed, picks, payments):
  %Equal.sym(Bool, M.any_in_scope(consumer, Laws.relisted(picks, payments)), M.any_in_scope(consumer, payments), in_scope_however_listed(consumer, picks, payments)) :
    {M.decide(_, assessed, M.any_reimbursable(consumer, assessed, Laws.relisted(picks, payments))) == M.outcome(consumer, assessed, payments) : M.Outcome}
  %Equal.sym(Bool, M.any_reimbursable(consumer, assessed, Laws.relisted(picks, payments)), M.any_reimbursable(consumer, assessed, payments), reimbursable_however_listed(consumer, assessed, picks, payments)) :
    {M.decide(M.any_in_scope(consumer, payments), assessed, _) == M.outcome(consumer, assessed, payments) : M.Outcome}
  {==}

def Laws.however_the_payments_are_listed_the_codes_are_the_same(consumer, assessed, picks, payments):
  %Equal.sym(M.Outcome, M.outcome(consumer, assessed, Laws.relisted(picks, payments)), M.outcome(consumer, assessed, payments), Laws.however_the_payments_are_listed_the_outcome_is_the_same(consumer, assessed, picks, payments)) :
    {M.codes_if_rejected(_, M.every_code(consumer, Laws.relisted(picks, payments))) == M.claim_codes(consumer, assessed, payments) : M.Codes}
  %Equal.sym(M.Codes, M.every_code(consumer, Laws.relisted(picks, payments)), M.every_code(consumer, payments), codes_however_listed(consumer, picks, payments)) :
    {M.codes_if_rejected(M.outcome(consumer, assessed, payments), _) == M.claim_codes(consumer, assessed, payments) : M.Codes}
  {==}

# Codes put together
# ------------------

def Laws.code_i_of_two_together_is_code_i_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_ii_of_two_together_is_code_ii_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_iii_of_two_together_is_code_iii_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_iv_of_two_together_is_code_iv_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_v_of_two_together_is_code_v_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_vi_of_two_together_is_code_vi_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_vii_of_two_together_is_code_vii_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_viii_of_two_together_is_code_viii_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_ix_of_two_together_is_code_ix_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

def Laws.code_x_of_two_together_is_code_x_of_either(a, b):
  match a:
    case M.Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case M.Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          {==}

# Particular claims
# -----------------

def Laws.a_payment_to_the_payers_own_account_has_nothing_in_scope():
  {==}

def Laws.a_payment_to_the_payers_own_account_is_rejected_with_code_vii():
  {==}

def Laws.the_payment_on_from_it_goes_on_to_be_assessed():
  {==}

def Laws.a_payment_into_an_account_held_in_jersey_has_nothing_in_scope():
  {==}

def Laws.a_payment_into_an_account_held_in_jersey_is_rejected_with_code_iv():
  {==}

def Laws.a_payment_into_a_credit_union_account_has_nothing_in_scope():
  {==}

def Laws.a_payment_into_a_credit_union_account_is_rejected_with_code_vii():
  {==}

def Laws.of_payments_on_6_and_7_october_2024_only_the_second_is_in_scope():
  {==}

def Laws.a_claim_reported_late_with_a_payment_to_the_payers_own_account_is_rejected():
  {==}

def Laws.a_claim_reported_late_with_a_payment_to_the_payers_own_account_is_rejected_with_codes_vii_and_ix():
  {==}
