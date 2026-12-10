# Proofs of LAWS.bend over MODEL.bend. `bend PROOF.bend` checks them; `bend PROOF.bend
# --verdict` rechecks them with the Lean-proven kernel. The arithmetic of the two rules is
# the same, so most proofs here cite the proofs of the Faster Payments rule (FL and FP)
# and the arithmetic it rests on (N), with this rule's payments in place of that one's.

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../app_scam_reimbursement/MODEL.bend as F
import ../app_scam_reimbursement/LAWS.bend as FL
import ../app_scam_reimbursement/PROOF.bend as FP
import ../../base/NAT.bend as N
import ../../base/DATE.bend as D
import ../../base/BOOL.bend as B

# The one difference
# ------------------

def Laws.under_the_chaps_rule_vulnerability_at_a_payment_does_not_by_itself_save_it(lifted, timely, made, pence, firm, negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected):
  match lifted:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.where_the_exception_is_lifted_both_rules_refuse_a_payment_on_the_same_grounds(timely, made, pence, firm, negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected):
  {==}

def Laws.a_payment_made_while_not_vulnerable_is_refused_on_the_same_grounds_under_both_rules(lifted, timely, made, pence, firm, negligent, party, dishonest, dispute, unlawful, impact, affected):
  {==}

def Laws.where_gross_negligence_is_not_shown_both_rules_refuse_a_payment_on_the_same_grounds(lifted, timely, made, pence, firm, party, dishonest, dispute, unlawful, vulnerable, impact, affected):
  {==}

def Laws.gross_negligence_at_a_payment_made_while_vulnerable_refuses_it_unless_the_exception_is_lifted(timely, made, pence, firm, party, dishonest, dispute, unlawful, impact, affected):
  {==}

def Laws.which_the_faster_payments_rule_does_not_refuse_on_that_ground(timely, made, pence, firm, party, dishonest, dispute, unlawful, impact, affected):
  {==}

# The two rules on one claim
# --------------------------

# A payment at which the victim was not found vulnerable is given to the Faster Payments
# model as it was found ...
law an_unmarked_payment_is_as_it_was_found:
  for +p: F.Payment
  for h: {Laws.unmarked(p) == True{} : Bool}
  {M.plain(p) == p : F.Payment}

def an_unmarked_payment_is_as_it_was_found(p, h):
  match p:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          match vulnerable:
            case True{}:
              Empty.absurd({M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, True{}, impact, affected}}) == F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, True{}, impact, affected}} : F.Payment}, B.Bool.false_is_not_true(h))
            case False{}:
              match impact:
                case True{}:
                  Empty.absurd({M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, True{}, affected}}) == F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, True{}, affected}} : F.Payment}, B.Bool.false_is_not_true(h))
                case False{}:
                  match affected:
                    case True{}:
                      Empty.absurd({M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, False{}, True{}}}) == F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, False{}, True{}}} : F.Payment}, B.Bool.false_is_not_true(h))
                    case False{}:
                      {==}

# ... and so are all the payments of a claim with none.
law with_none_vulnerable_the_payments_are_as_they_were_found:
  for +payments: +List<F.Payment>
  for +h: {Laws.none_vulnerable(payments) == True{} : Bool}
  {M.all_plain(payments) == payments : +List<F.Payment>}

def with_none_vulnerable_the_payments_are_as_they_were_found(payments, h):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      %Equal.sym(F.Payment, M.plain(p), p, an_unmarked_payment_is_as_it_was_found(p, B.Bool.and_l(Laws.unmarked(p), Laws.none_vulnerable(rest), h))) :
        {_ <> M.all_plain(rest) == p <> rest : +List<F.Payment>}
      %Equal.sym(+List<F.Payment>, M.all_plain(rest), rest, with_none_vulnerable_the_payments_are_as_they_were_found(rest, B.Bool.and_r(Laws.unmarked(p), Laws.none_vulnerable(rest), h))) :
        {p <> _ == p <> rest : +List<F.Payment>}
      {==}

def Laws.with_no_payment_made_while_vulnerable_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h):
  %Equal.sym(+List<F.Payment>, M.all_plain(payments), payments, with_none_vulnerable_the_payments_are_as_they_were_found(payments, h)) :
    {F.tally(F.lifted(payments), F.in_time(reported, payments), _) == F.tally(F.lifted(payments), F.in_time(reported, payments), payments) : +List<Nat>}
  {==}

def Laws.with_no_payment_made_while_vulnerable_the_victim_is_paid_what_the_faster_payments_rule_gives(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(+List<Nat>, M.sent(reported, payments), F.sent(reported, payments), Laws.with_no_payment_made_while_vulnerable_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h)) :
    {F.required(F.barred(payments), maximum, maximum_excess, chosen, _) == F.required(F.barred(payments), maximum, maximum_excess, chosen, F.sent(reported, payments)) : Nat}
  {==}

def Laws.with_no_payment_made_while_vulnerable_each_firm_owes_what_the_faster_payments_rule_gives(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(+List<Nat>, M.sent(reported, payments), F.sent(reported, payments), Laws.with_no_payment_made_while_vulnerable_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h)) :
    {F.owed(F.barred(payments), maximum, maximum_excess, _) == F.owed(F.barred(payments), maximum, maximum_excess, F.sent(reported, payments)) : +List<Nat>}
  {==}

def Laws.with_no_payment_made_while_vulnerable_the_same_is_not_reimbursable(reported, payments, h):
  %Equal.sym(+List<F.Payment>, M.all_plain(payments), payments, with_none_vulnerable_the_payments_are_as_they_were_found(payments, h)) :
    {F.refused(F.lifted(payments), F.in_time(reported, payments), _) == F.refused(F.lifted(payments), F.in_time(reported, payments), payments) : Nat}
  {==}

# Where the exception is lifted, a payment counts for the same under both rules and goes
# to the same firm ...
law lifted_a_payment_counts_the_same:
  for +timely: Bool
  for +p: F.Payment
  {F.counted(True{}, timely, M.plain(p)) == F.counted(True{}, timely, p) : Nat}

def lifted_a_payment_counts_the_same(timely, p):
  match p:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          {==}

law a_payment_keeps_its_firm:
  for +p: F.Payment
  {F.firm_of(M.plain(p)) == F.firm_of(p) : Nat}

def a_payment_keeps_its_firm(p):
  match p:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          {==}

# ... so each firm was sent the same.
law lifted_each_firm_was_sent_the_same:
  for +timely: Bool
  for +payments: +List<F.Payment>
  {F.tally(True{}, timely, M.all_plain(payments)) == F.tally(True{}, timely, payments) : +List<Nat>}

def lifted_each_firm_was_sent_the_same(timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      %Equal.sym(Nat, F.firm_of(M.plain(p)), F.firm_of(p), a_payment_keeps_its_firm(p)) :
        {F.add_to(_, F.counted(True{}, timely, M.plain(p)), F.tally(True{}, timely, M.all_plain(rest))) == F.add_to(F.firm_of(p), F.counted(True{}, timely, p), F.tally(True{}, timely, rest)) : +List<Nat>}
      %Equal.sym(Nat, F.counted(True{}, timely, M.plain(p)), F.counted(True{}, timely, p), lifted_a_payment_counts_the_same(timely, p)) :
        {F.add_to(F.firm_of(p), _, F.tally(True{}, timely, M.all_plain(rest))) == F.add_to(F.firm_of(p), F.counted(True{}, timely, p), F.tally(True{}, timely, rest)) : +List<Nat>}
      %Equal.sym(+List<Nat>, F.tally(True{}, timely, M.all_plain(rest)), F.tally(True{}, timely, rest), lifted_each_firm_was_sent_the_same(timely, rest)) :
        {F.add_to(F.firm_of(p), F.counted(True{}, timely, p), _) == F.add_to(F.firm_of(p), F.counted(True{}, timely, p), F.tally(True{}, timely, rest)) : +List<Nat>}
      {==}

def Laws.where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h):
  %Equal.sym(Bool, F.lifted(payments), True{}, h) :
    {F.tally(_, F.in_time(reported, payments), M.all_plain(payments)) == F.tally(_, F.in_time(reported, payments), payments) : +List<Nat>}
  lifted_each_firm_was_sent_the_same(F.in_time(reported, payments), payments)

def Laws.where_the_exception_is_lifted_the_victim_is_paid_what_the_faster_payments_rule_gives(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(+List<Nat>, M.sent(reported, payments), F.sent(reported, payments), Laws.where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h)) :
    {F.required(F.barred(payments), maximum, maximum_excess, chosen, _) == F.required(F.barred(payments), maximum, maximum_excess, chosen, F.sent(reported, payments)) : Nat}
  {==}

def Laws.where_the_exception_is_lifted_each_firm_owes_what_the_faster_payments_rule_gives(reported, payments, maximum, maximum_excess, h):
  %Equal.sym(+List<Nat>, M.sent(reported, payments), F.sent(reported, payments), Laws.where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts(reported, payments, h)) :
    {F.owed(F.barred(payments), maximum, maximum_excess, _) == F.owed(F.barred(payments), maximum, maximum_excess, F.sent(reported, payments)) : +List<Nat>}
  {==}

# Where the exception is lifted, a payment is left out for the same under both rules ...
law lifted_a_payment_is_left_out_the_same:
  for +timely: Bool
  for +p: F.Payment
  {F.uncounted(True{}, timely, M.plain(p)) == F.uncounted(True{}, timely, p) : Nat}

def lifted_a_payment_is_left_out_the_same(timely, p):
  match p:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          {==}

# ... so the same is not reimbursable.
law lifted_the_same_is_left_out:
  for +timely: Bool
  for +payments: +List<F.Payment>
  {F.refused(True{}, timely, M.all_plain(payments)) == F.refused(True{}, timely, payments) : Nat}

def lifted_the_same_is_left_out(timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      %Equal.sym(Nat, F.uncounted(True{}, timely, M.plain(p)), F.uncounted(True{}, timely, p), lifted_a_payment_is_left_out_the_same(timely, p)) :
        {Nat.add(_, F.refused(True{}, timely, M.all_plain(rest))) == Nat.add(F.uncounted(True{}, timely, p), F.refused(True{}, timely, rest)) : Nat}
      %Equal.sym(Nat, F.refused(True{}, timely, M.all_plain(rest)), F.refused(True{}, timely, rest), lifted_the_same_is_left_out(timely, rest)) :
        {Nat.add(F.uncounted(True{}, timely, p), _) == Nat.add(F.uncounted(True{}, timely, p), F.refused(True{}, timely, rest)) : Nat}
      {==}

def Laws.where_the_exception_is_lifted_the_same_is_not_reimbursable(reported, payments, h):
  %Equal.sym(Bool, F.lifted(payments), True{}, h) :
    {F.refused(_, F.in_time(reported, payments), M.all_plain(payments)) == F.refused(_, F.in_time(reported, payments), payments) : Nat}
  lifted_the_same_is_left_out(F.in_time(reported, payments), payments)

# A payment never counts for more under the CHAPS rule than under the Faster Payments
# rule ...
law a_payment_never_counts_for_more:
  for +lifted: Bool
  for +timely: Bool
  for +p: F.Payment
  {Nat.is_le(F.counted(lifted, timely, M.plain(p)), F.counted(lifted, timely, p)) == True{} : Bool}

def a_payment_never_counts_for_more(lifted, timely, p):
  match lifted:
    case True{}:
      match p:
        case F.Payment{made, pence, firm, found}:
          match found:
            case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
              N.Nat.le_refl(F.counted(True{}, timely, F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}))
    case False{}:
      match p:
        case F.Payment{made, pence, firm, found}:
          match found:
            case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
              match negligent:
                case False{}:
                  N.Nat.le_refl(F.counted(False{}, timely, F.Payment{made, pence, firm, F.Found{False{}, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}))
                case True{}:
                  match vulnerable:
                    case False{}:
                      N.Nat.le_refl(F.counted(False{}, timely, F.Payment{made, pence, firm, F.Found{True{}, party, dishonest, dispute, unlawful, False{}, impact, affected}}))
                    case True{}:
                      N.Nat.zero_le(F.counted(False{}, timely, F.Payment{made, pence, firm, F.Found{True{}, party, dishonest, dispute, unlawful, True{}, impact, affected}}))

# ... so neither do the payments of a claim together.
law the_payments_never_count_for_more:
  for +lifted: Bool
  for +timely: Bool
  for +payments: +List<F.Payment>
  {Nat.is_le(FL.worth(lifted, timely, M.all_plain(payments)), FL.worth(lifted, timely, payments)) == True{} : Bool}

def the_payments_never_count_for_more(lifted, timely, payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      N.Nat.add_le_add(F.counted(lifted, timely, M.plain(p)), F.counted(lifted, timely, p),
        FL.worth(lifted, timely, M.all_plain(rest)), FL.worth(lifted, timely, rest),
        a_payment_never_counts_for_more(lifted, timely, p),
        the_payments_never_count_for_more(lifted, timely, rest))

def Laws.the_chaps_rule_never_counts_more_as_reimbursable_than_the_faster_payments_rule(reported, payments):
  %Equal.sym(Nat, F.total(F.tally(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))), FL.worth(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments)), FL.the_firms_figures_add_up_to_the_reimbursable_payments(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))) :
    {Nat.is_le(_, F.total(F.tally(F.lifted(payments), F.in_time(reported, payments), payments))) == True{} : Bool}
  %Equal.sym(Nat, F.total(F.tally(F.lifted(payments), F.in_time(reported, payments), payments)), FL.worth(F.lifted(payments), F.in_time(reported, payments), payments), FL.the_firms_figures_add_up_to_the_reimbursable_payments(F.lifted(payments), F.in_time(reported, payments), payments)) :
    {Nat.is_le(FL.worth(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments)), _) == True{} : Bool}
  the_payments_never_count_for_more(F.lifted(payments), F.in_time(reported, payments), payments)

def Laws.the_chaps_rule_never_pays_the_victim_more_than_the_faster_payments_rule(reported, payments, maximum, maximum_excess, chosen):
  FL.more_in_reimbursable_payments_never_gives_less(F.barred(payments), maximum, maximum_excess, chosen, M.sent(reported, payments), F.sent(reported, payments),
    Laws.the_chaps_rule_never_counts_more_as_reimbursable_than_the_faster_payments_rule(reported, payments))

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
    {F.on_file_if(_, Nat.mul(85n, Nat.mul(F.a_thousand(), pound))) == Nat.mul(85n, Nat.mul(1000n, pound)) : Nat}
  {==}

def Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h):
  %Equal.sym(Bool, M.figures_cover(reported), True{}, h) :
    {F.on_file_if(_, Nat.mul(100n, pound)) == Nat.mul(100n, pound) : Nat}
  {==}

def Laws.a_maximum_given_is_the_maximum_used(reported, given, pound):
  {==}

def Laws.a_maximum_excess_given_is_the_maximum_excess_used(reported, given, pound):
  {==}

def Laws.a_figure_given_is_known_on_any_day(reported, given):
  {==}

def Laws.a_maximum_left_out_is_the_maximum_given_as_on_file(reported, pound, h):
  Equal.trans(Nat, M.maximum_used(reported, F.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
    M.maximum_used(reported, F.Given{Nat.mul(85n, Nat.mul(1000n, pound))}, pound),
    Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h),
    {==})

def Laws.a_maximum_excess_left_out_is_the_maximum_excess_given_as_on_file(reported, pound, h):
  Equal.trans(Nat, M.maximum_excess_used(reported, F.Omitted{}, pound), Nat.mul(100n, pound),
    M.maximum_excess_used(reported, F.Given{Nat.mul(100n, pound)}, pound),
    Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h),
    {==})

def Laws.with_the_figures_left_out_the_victim_is_paid_what_the_figures_on_file_give(reported, payments, chosen, pound, h):
  Equal.trans(Nat,
    M.to_victim(reported, payments, M.maximum_used(reported, F.Omitted{}, pound), M.maximum_excess_used(reported, F.Omitted{}, pound), chosen),
    M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), M.maximum_excess_used(reported, F.Omitted{}, pound), chosen),
    M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound), chosen),
    Equal.cong(Nat, Nat, x => M.to_victim(reported, payments, x, M.maximum_excess_used(reported, F.Omitted{}, pound), chosen),
      M.maximum_used(reported, F.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
      Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h)),
    Equal.cong(Nat, Nat, x => M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), x, chosen),
      M.maximum_excess_used(reported, F.Omitted{}, pound), Nat.mul(100n, pound),
      Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h)))

def Laws.with_the_figures_left_out_each_firm_owes_what_the_figures_on_file_give(reported, payments, pound, h):
  Equal.trans(+List<Nat>,
    M.firms_owe(reported, payments, M.maximum_used(reported, F.Omitted{}, pound), M.maximum_excess_used(reported, F.Omitted{}, pound)),
    M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), M.maximum_excess_used(reported, F.Omitted{}, pound)),
    M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound)),
    Equal.cong(Nat, +List<Nat>, x => M.firms_owe(reported, payments, x, M.maximum_excess_used(reported, F.Omitted{}, pound)),
      M.maximum_used(reported, F.Omitted{}, pound), Nat.mul(85n, Nat.mul(1000n, pound)),
      Laws.the_maximum_on_file_is_85000_pounds(reported, pound, h)),
    Equal.cong(Nat, +List<Nat>, x => M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), x),
      M.maximum_excess_used(reported, F.Omitted{}, pound), Nat.mul(100n, pound),
      Laws.the_maximum_excess_on_file_is_100_pounds(reported, pound, h)))

def Laws.a_figure_left_out_is_refused_where_none_is_on_file(reported, h):
  %Equal.sym(Bool, M.figures_cover(reported), False{}, h) :
    {F.known(F.Omitted{}, _) == False{} : Bool}
  {==}

def Laws.a_figure_left_out_is_refused_for_a_claim_reported_on_6_october_2024():
  {==}

def Laws.a_figure_left_out_is_used_for_a_claim_reported_on_7_october_2024():
  {==}

# The amount
# ----------

def Laws.never_more_than_the_maximum(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.sub(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
    Nat.min(M.value(reported, payments), maximum), maximum,
    N.Nat.sub_le(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
    N.Nat.min_le_r(M.value(reported, payments), maximum))

def Laws.never_more_than_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.sub(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
    Nat.min(M.value(reported, payments), maximum), M.value(reported, payments),
    N.Nat.sub_le(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
    N.Nat.min_le_l(M.value(reported, payments), maximum))

def Laws.the_excess_is_never_more_than_the_maximum_excess(reported, payments, maximum, maximum_excess, chosen):
  N.Nat.le_trans(
    Nat.min(F.excess_allowed(F.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)),
    F.excess_allowed(F.barred(payments), maximum_excess, chosen), maximum_excess,
    N.Nat.min_le_l(F.excess_allowed(F.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)),
    FP.allowed_is_within_the_maximum_excess(F.barred(payments), maximum_excess, chosen))

def Laws.where_the_excess_is_barred_none_is_taken(reported, payments, maximum, maximum_excess, chosen, h):
  %Equal.sym(Bool, F.barred(payments), True{}, h) :
    {Nat.min(F.excess_allowed(_, maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum)) == 0n : Nat}
  {==}

def Laws.the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments(reported, payments, maximum, maximum_excess, chosen):
  Equal.trans(Nat,
    Nat.add(Nat.add(Nat.sub(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
                    Nat.min(F.excess_allowed(F.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum))),
            Nat.sub(M.value(reported, payments), maximum)),
    Nat.add(Nat.min(M.value(reported, payments), maximum), Nat.sub(M.value(reported, payments), maximum)),
    M.value(reported, payments),
    Equal.cong(Nat, Nat, x => Nat.add(x, Nat.sub(M.value(reported, payments), maximum)),
      Nat.add(Nat.sub(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen)),
              Nat.min(F.excess_allowed(F.barred(payments), maximum_excess, chosen), Nat.min(M.value(reported, payments), maximum))),
      Nat.min(M.value(reported, payments), maximum),
      N.Nat.sub_add_min(Nat.min(M.value(reported, payments), maximum), F.excess_allowed(F.barred(payments), maximum_excess, chosen))),
    N.Nat.min_add_sub(M.value(reported, payments), maximum))

# All that is claimed is the same whether or not the vulnerability findings are set aside.
law the_same_is_claimed:
  for +payments: +List<F.Payment>
  {F.claimed(M.all_plain(payments)) == F.claimed(payments) : Nat}

def the_same_is_claimed(payments):
  match payments:
    case Nil{}:
      {==}
    case p <> rest:
      match p:
        case F.Payment{made, pence, firm, found}:
          match found:
            case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
              Equal.cong(Nat, Nat, x => Nat.add(pence, x), F.claimed(M.all_plain(rest)), F.claimed(rest), the_same_is_claimed(rest))

def Laws.every_penny_claimed_is_reimbursable_or_not(reported, payments):
  %the_same_is_claimed(payments) :
    {Nat.add(M.value(reported, payments), M.not_reimbursable(reported, payments)) == _ : Nat}
  %Equal.sym(Nat, F.total(F.tally(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))), FL.worth(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments)), FL.the_firms_figures_add_up_to_the_reimbursable_payments(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))) :
    {Nat.add(_, F.refused(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))) == F.claimed(M.all_plain(payments)) : Nat}
  FP.reimbursable_or_not(F.lifted(payments), F.in_time(reported, payments), M.all_plain(payments))

# The receiving firms' contributions
# ----------------------------------

def Laws.the_sending_firm_bears_at_least_half(reported, payments, maximum, maximum_excess, chosen):
  FP.the_firms_owe_no_more_than_half_the_payment(F.barred(payments), maximum, maximum_excess, chosen, M.sent(reported, payments))

def Laws.what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment(reported, payments, maximum, maximum_excess, chosen):
  FP.owed_and_borne_make_the_payment(F.barred(payments), maximum, maximum_excess, chosen, M.sent(reported, payments))

# Linked claims
# -------------

def Laws.a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess(reported, payments, maximum, paid_before, excess_before):
  N.Nat.sub_zero(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))

def Laws.no_excess_is_taken_on_a_linked_claim(reported, payments, maximum, paid_before, excess_before):
  {==}

law a_linked_claim_is_within_what_is_left:
  for +reported: D.Date
  for +payments: +List<F.Payment>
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

def Laws.every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum(reported, payments, maximum, paid_before, excess_before):
  %Equal.sym(Nat, Nat.sub(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))), 0n),
      Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))),
      N.Nat.sub_zero(Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))))) :
    {Nat.add(_, Nat.sub(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before)))) == M.value(reported, payments) : Nat}
  N.Nat.min_add_sub(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before)))

def Laws.on_a_linked_claim_the_firms_share_what_is_paid(reported, payments, maximum, paid_before, excess_before):
  {==}

def Laws.on_a_linked_claim_too_the_sending_firm_bears_at_least_half(reported, payments, maximum, paid_before, excess_before):
  FP.the_firms_owe_no_more_than_half_the_payment(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, M.sent(reported, payments))

def Laws.on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment(reported, payments, maximum, paid_before, excess_before):
  FP.owed_and_borne_make_the_payment(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, M.sent(reported, payments))

# Money recovered
# ---------------

def Laws.once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest(recovered, required, contribution, h1, h2):
  Equal.trans(Nat,
    Nat.add(Nat.add(contribution, Nat.sub(required, contribution)), Nat.sub(recovered, required)),
    Nat.add(required, Nat.sub(recovered, required)),
    recovered,
    Equal.cong(Nat, Nat, x => Nat.add(x, Nat.sub(recovered, required)),
      Nat.add(contribution, Nat.sub(required, contribution)), required,
      N.Nat.add_then_sub(required, contribution, h1)),
    N.Nat.add_then_sub(recovered, required, h2))

def Laws.then_the_receiving_firm_gets_back_what_the_faster_payments_working_gives(recovered, contribution, h0):
  N.Nat.min_when_ge(Nat.div(recovered, 2n), contribution, N.Nat.le_half(contribution, recovered, h0))

def Laws.then_the_sending_firm_gets_back_what_the_faster_payments_working_gives(recovered, required, contribution, h0, h2):
  %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), contribution, Laws.then_the_receiving_firm_gets_back_what_the_faster_payments_working_gives(recovered, contribution, h0)) :
    {Nat.min(Nat.sub(recovered, _), Nat.sub(required, contribution)) == Nat.sub(required, contribution) : Nat}
  N.Nat.min_when_ge(Nat.sub(recovered, contribution), Nat.sub(required, contribution), N.Nat.sub_le_mono(required, recovered, contribution, h2))

def Laws.then_the_victim_gets_back_what_the_faster_payments_working_gives(recovered, required, contribution, h0, h1, h2):
  %Equal.sym(Nat, F.returned_to_sending(True{}, recovered, required, contribution), Nat.sub(required, contribution), Laws.then_the_sending_firm_gets_back_what_the_faster_payments_working_gives(recovered, required, contribution, h0, h2)) :
    {Nat.sub(Nat.sub(recovered, F.returned_to_receiving(True{}, recovered, contribution)), _) == Nat.sub(recovered, required) : Nat}
  %Equal.sym(Nat, Nat.min(Nat.div(recovered, 2n), contribution), contribution, Laws.then_the_receiving_firm_gets_back_what_the_faster_payments_working_gives(recovered, contribution, h0)) :
    {Nat.sub(Nat.sub(recovered, _), Nat.sub(required, contribution)) == Nat.sub(recovered, required) : Nat}
  N.Nat.sub_sub_cancel(contribution, required, recovered, h1)

# A claim on a receiving firm where the victim was paid short
# ----------------------------------------------------------

def Laws.no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short(paid, required, claimed, owes, h):
  FL.no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short(paid, required, claimed, owes, h)

def Laws.with_the_victim_paid_in_full_a_claim_is_set_beside_the_contribution(paid, required, claimed, owes, h):
  FL.with_the_victim_paid_in_full_a_claim_is_set_beside_the_contribution(paid, required, claimed, owes, h)

def Laws.with_nothing_said_of_what_was_paid_a_claim_is_set_beside_the_contribution(required, claimed, owes):
  FL.with_nothing_said_of_what_was_paid_a_claim_is_set_beside_the_contribution(required, claimed, owes)

# Money recovered where the victim was paid short
# -----------------------------------------------

def Laws.rule_6_3_does_not_apply_while_the_victim_is_paid_short(paid, required, h):
  FL.rule_6_3_does_not_apply_while_the_victim_is_paid_short(paid, required, h)

def Laws.with_the_victim_paid_in_full_rule_6_3_applies(paid, required, h):
  FL.with_the_victim_paid_in_full_rule_6_3_applies(paid, required, h)

def Laws.with_nothing_said_of_what_was_paid_rule_6_3_applies(required):
  FL.with_nothing_said_of_what_was_paid_rule_6_3_applies(required)

def Laws.money_back_to_a_victim_paid_in_part_never_passes_what_they_lost(paid, required, recovered, value, h1, h2):
  FL.money_back_to_a_victim_paid_in_part_never_passes_what_they_lost(paid, required, recovered, value, h1, h2)

def Laws.past_what_a_victim_paid_in_part_lost_nothing_is_answered(paid, required, recovered, value, h1, h2):
  FL.past_what_a_victim_paid_in_part_lost_nothing_is_answered(paid, required, recovered, value, h1, h2)

def Laws.up_to_what_a_victim_paid_in_part_lost_money_back_is_answered(paid, required, recovered, value, h1, h2):
  FL.up_to_what_a_victim_paid_in_part_lost_money_back_is_answered(paid, required, recovered, value, h1, h2)

def Laws.with_the_victim_paid_in_full_the_loss_is_not_asked_about(paid, required, recovered, value, h):
  FL.with_the_victim_paid_in_full_the_loss_is_not_asked_about(paid, required, recovered, value, h)

def Laws.with_nothing_said_of_what_was_paid_the_loss_is_not_asked_about(required, recovered, value):
  FL.with_nothing_said_of_what_was_paid_the_loss_is_not_asked_about(required, recovered, value)

# Worked cases
# ------------

def Laws.a_chaps_payment_is_paid_less_the_excess():
  {==}

def Laws.a_payment_above_the_maximum_is_paid_up_to_it_less_the_excess():
  {==}

def Laws.and_the_receiving_firm_owes_half_of_that():
  {==}

def Laws.gross_negligence_while_vulnerable_with_no_material_impact_is_not_reimbursed_under_the_chaps_rule():
  {==}

def Laws.the_same_findings_under_the_faster_payments_rule_are_reimbursed():
  {==}

def Laws.that_payment_is_marked_not_reimbursable():
  {==}

def Laws.and_the_ground_given_is_the_consumer_standard_of_caution():
  {==}

def Laws.with_a_material_impact_the_payment_is_reimbursed_in_full():
  {==}

def Laws.a_payment_before_7_october_2024_is_not_reimbursable():
  {==}

def Laws.recovered_money_goes_back_to_the_two_firms_first():
  {==}

def Laws.and_the_rest_to_the_victim():
  {==}

def Laws.having_paid_900_of_1000_a_claim_of_500_does_not_agree():
  {==}

def Laws.having_paid_900_of_1000_rule_6_3_does_not_apply():
  {==}
