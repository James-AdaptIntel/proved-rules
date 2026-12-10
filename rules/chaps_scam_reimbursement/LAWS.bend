# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# rules, is in README.md.
#
# F is the Faster Payments model in ../app_scam_reimbursement. Several claims set this
# rule's answer beside F's on the same findings. The maximum and the maximum excess may be
# given to the rule or left to the figures on file, so most claims hold for any value of them. The worked cases at
# the foot use the figures written into the CHAPS rules, in units of 50 pounds to keep the
# proof checker's numbers small.

import Base
import ./MODEL.bend as M
import ../app_scam_reimbursement/MODEL.bend as F
import ../../base/DATE.bend as D

# The one difference, rule 3.11(1)
# --------------------------------

# Under the CHAPS rule the consumer standard of caution exception refuses a payment when
# gross negligence is shown and the exception is not lifted from the claim. Whether the
# victim was vulnerable when making that payment does not enter into it. The other six
# grounds are the Faster Payments ones.
law under_the_chaps_rule_vulnerability_at_a_payment_does_not_by_itself_save_it:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {F.grounds(lifted, timely, M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}))
    == F.Grounds{Bool.and(negligent, Bool.not(lifted)), party, dishonest, dispute, unlawful, Bool.not(timely), F.before_the_start(made)} : F.Grounds}

# The two rules refuse a payment on the same grounds in each of these three cases: the
# exception is lifted from the claim ...
law where_the_exception_is_lifted_both_rules_refuse_a_payment_on_the_same_grounds:
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {F.grounds(True{}, timely, M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}))
    == F.grounds(True{}, timely, F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}) : F.Grounds}

# ... the victim was not vulnerable when making the payment ...
law a_payment_made_while_not_vulnerable_is_refused_on_the_same_grounds_under_both_rules:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +negligent: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  {F.grounds(lifted, timely, M.plain(F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, impact, affected}}))
    == F.grounds(lifted, timely, F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, impact, affected}}) : F.Grounds}

# ... or gross negligence is not shown at the payment.
law where_gross_negligence_is_not_shown_both_rules_refuse_a_payment_on_the_same_grounds:
  for +lifted: Bool
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +vulnerable: Bool
  for +impact: Bool
  for +affected: Bool
  {F.grounds(lifted, timely, M.plain(F.Payment{made, pence, firm, F.Found{False{}, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}))
    == F.grounds(lifted, timely, F.Payment{made, pence, firm, F.Found{False{}, party, dishonest, dispute, unlawful, vulnerable, impact, affected}}) : F.Grounds}

# That leaves one case: gross negligence shown at a payment made while the victim was
# vulnerable, in a claim from which the exception is not lifted. The CHAPS rule refuses
# the payment ...
law gross_negligence_at_a_payment_made_while_vulnerable_refuses_it_unless_the_exception_is_lifted:
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  {F.reimbursable(False{}, timely, M.plain(F.Payment{made, pence, firm, F.Found{True{}, party, dishonest, dispute, unlawful, True{}, impact, affected}})) == False{} : Bool}

# ... and the Faster Payments rule does not refuse it on that ground.
law which_the_faster_payments_rule_does_not_refuse_on_that_ground:
  for +timely: Bool
  for +made: D.Date
  for +pence: Nat
  for +firm: Nat
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +impact: Bool
  for +affected: Bool
  {F.grounds(False{}, timely, F.Payment{made, pence, firm, F.Found{True{}, party, dishonest, dispute, unlawful, True{}, impact, affected}})
    == F.Grounds{False{}, party, dishonest, dispute, unlawful, Bool.not(timely), F.before_the_start(made)} : F.Grounds}

# The two rules on one claim
# --------------------------

# Was the victim found vulnerable at none of the payments?
def unmarked(payment: F.Payment) -> Bool:
  match payment:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          Bool.not(Bool.or(vulnerable, Bool.or(impact, affected)))

def none_vulnerable(payments: +List<F.Payment>) -> Bool:
  match payments:
    case Nil{}:
      True{}
    case p <> rest:
      Bool.and(unmarked(p), none_vulnerable(rest))

# Where the victim was vulnerable at none of the payments, every figure is the Faster
# Payments figure: what each firm was sent in reimbursable payments, what the victim must
# be paid, what each receiving firm owes, and what is not reimbursable.
law with_no_payment_made_while_vulnerable_each_firm_was_sent_what_the_faster_payments_rule_counts:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for h: {none_vulnerable(payments) == True{} : Bool}
  {M.sent(reported, payments) == F.sent(reported, payments) : +List<Nat>}

law with_no_payment_made_while_vulnerable_the_victim_is_paid_what_the_faster_payments_rule_gives:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {none_vulnerable(payments) == True{} : Bool}
  {M.to_victim(reported, payments, maximum, maximum_excess, chosen) == F.to_victim(reported, payments, maximum, maximum_excess, chosen) : Nat}

law with_no_payment_made_while_vulnerable_each_firm_owes_what_the_faster_payments_rule_gives:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {none_vulnerable(payments) == True{} : Bool}
  {M.firms_owe(reported, payments, maximum, maximum_excess) == F.firms_owe(reported, payments, maximum, maximum_excess) : +List<Nat>}

law with_no_payment_made_while_vulnerable_the_same_is_not_reimbursable:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for h: {none_vulnerable(payments) == True{} : Bool}
  {M.not_reimbursable(reported, payments) == F.not_reimbursable(reported, payments) : Nat}

# The same holds where the exception is lifted from the claim: the victim was vulnerable
# at one of its payments and that had a material impact (rule 3.6 of both).
law where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for h: {F.lifted(payments) == True{} : Bool}
  {M.sent(reported, payments) == F.sent(reported, payments) : +List<Nat>}

law where_the_exception_is_lifted_the_victim_is_paid_what_the_faster_payments_rule_gives:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {F.lifted(payments) == True{} : Bool}
  {M.to_victim(reported, payments, maximum, maximum_excess, chosen) == F.to_victim(reported, payments, maximum, maximum_excess, chosen) : Nat}

law where_the_exception_is_lifted_each_firm_owes_what_the_faster_payments_rule_gives:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for h: {F.lifted(payments) == True{} : Bool}
  {M.firms_owe(reported, payments, maximum, maximum_excess) == F.firms_owe(reported, payments, maximum, maximum_excess) : +List<Nat>}

law where_the_exception_is_lifted_the_same_is_not_reimbursable:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for h: {F.lifted(payments) == True{} : Bool}
  {M.not_reimbursable(reported, payments) == F.not_reimbursable(reported, payments) : Nat}

# On every claim, whatever was found: the CHAPS rule never counts more as reimbursable
# than the Faster Payments rule does on the same findings ...
law the_chaps_rule_never_counts_more_as_reimbursable_than_the_faster_payments_rule:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  {Nat.is_le(M.value(reported, payments), F.value(reported, payments)) == True{} : Bool}

# ... and so never requires the victim to be paid more.
law the_chaps_rule_never_pays_the_victim_more_than_the_faster_payments_rule:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, chosen), F.to_victim(reported, payments, maximum, maximum_excess, chosen)) == True{} : Bool}

# The figures on file, rules 3.4 and 4.15 and Annex A
# ---------------------------------------------------

# Annex A takes effect on 7 October 2024, and the claim is made when the victim reports it,
# so the figures on file cover a claim reported on 7 October 2024 or later. The figures are stated for any `pound`, the pence in a pound: the rule is run
# with 100, and the claims do not depend on it. The day 7 October 2024 and every later day
# of that October are covered ...
law the_figures_on_file_cover_the_7th_of_october_2024_and_after:
  for +days_after_the_7th: Nat
  {M.figures_cover(D.Date{2024n, 10n, Nat.add(7n, days_after_the_7th)}) == True{} : Bool}

# ... and so is any day of November or December 2024 ...
law the_figures_on_file_cover_any_day_of_november_or_december_2024:
  for +months_after_november: Nat
  for +day: Nat
  {M.figures_cover(D.Date{2024n, Nat.add(11n, months_after_november), day}) == True{} : Bool}

# ... and any day of a later year.
law the_figures_on_file_cover_any_day_of_a_later_year:
  for +years_after_2025: Nat
  for +month: Nat
  for +day: Nat
  {M.figures_cover(D.Date{Nat.add(2025n, years_after_2025), month, day}) == True{} : Bool}

# No figure is on file for a claim reported in a year before 2024 ...
law no_figures_are_on_file_for_a_claim_reported_in_an_earlier_year:
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for +h: {Nat.is_lt(year, 2024n) == True{} : Bool}
  {M.figures_cover(D.Date{year, month, day}) == False{} : Bool}

# ... nor in 2024 before October ...
law no_figures_are_on_file_for_a_claim_reported_in_2024_before_october:
  for +month: Nat
  for +day: Nat
  for +h: {Nat.is_lt(month, 10n) == True{} : Bool}
  {M.figures_cover(D.Date{2024n, month, day}) == False{} : Bool}

# ... nor in the first six days of October 2024.
law no_figures_are_on_file_for_a_claim_reported_in_october_2024_before_the_7th:
  for +day: Nat
  for h: {Nat.is_lt(day, 7n) == True{} : Bool}
  {M.figures_cover(D.Date{2024n, 10n, day}) == False{} : Bool}

# The first day the figures cover is 7 October 2024, and a pound is 100 pence.
law the_figures_on_file_begin_on_the_7th_of_october_2024:
  {M.figures_from() == D.Date{2024n, 10n, 7n} : D.Date}

law a_pound_is_a_hundred_pence:
  {F.pence_in_a_pound() == 100n : Nat}

# Where the figures cover the day, the maximum on file is 85,000 pounds and the maximum
# excess on file is 100 pounds.
law the_maximum_on_file_is_85000_pounds:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_on_file(reported, pound) == Nat.mul(85n, Nat.mul(1000n, pound)) : Nat}

law the_maximum_excess_on_file_is_100_pounds:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_excess_on_file(reported, pound) == Nat.mul(100n, pound) : Nat}

# A figure given is used whatever is on file, and is never refused for want of one on file.
law a_maximum_given_is_the_maximum_used:
  for +reported: D.Date
  for +given: Nat
  for +pound: Nat
  {M.maximum_used(reported, F.Given{given}, pound) == given : Nat}

law a_maximum_excess_given_is_the_maximum_excess_used:
  for +reported: D.Date
  for +given: Nat
  for +pound: Nat
  {M.maximum_excess_used(reported, F.Given{given}, pound) == given : Nat}

law a_figure_given_is_known_on_any_day:
  for +reported: D.Date
  for +given: Nat
  {M.figure_known(reported, F.Given{given}) == True{} : Bool}

# Leaving a figure out gives exactly the answer that giving the figure on file would give.
law a_maximum_left_out_is_the_maximum_given_as_on_file:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_used(reported, F.Omitted{}, pound) == M.maximum_used(reported, F.Given{Nat.mul(85n, Nat.mul(1000n, pound))}, pound) : Nat}

law a_maximum_excess_left_out_is_the_maximum_excess_given_as_on_file:
  for +reported: D.Date
  for +pound: Nat
  for h: {M.figures_cover(reported) == True{} : Bool}
  {M.maximum_excess_used(reported, F.Omitted{}, pound) == M.maximum_excess_used(reported, F.Given{Nat.mul(100n, pound)}, pound) : Nat}

# So the victim is paid, and each receiving firm owes, the same whether the two figures are
# left out or given as the ones on file.
law with_the_figures_left_out_the_victim_is_paid_what_the_figures_on_file_give:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +chosen: Nat
  for +pound: Nat
  for +h: {M.figures_cover(reported) == True{} : Bool}
  {M.to_victim(reported, payments, M.maximum_used(reported, F.Omitted{}, pound), M.maximum_excess_used(reported, F.Omitted{}, pound), chosen)
    == M.to_victim(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound), chosen) : Nat}

law with_the_figures_left_out_each_firm_owes_what_the_figures_on_file_give:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +pound: Nat
  for +h: {M.figures_cover(reported) == True{} : Bool}
  {M.firms_owe(reported, payments, M.maximum_used(reported, F.Omitted{}, pound), M.maximum_excess_used(reported, F.Omitted{}, pound))
    == M.firms_owe(reported, payments, Nat.mul(85n, Nat.mul(1000n, pound)), Nat.mul(100n, pound)) : +List<Nat>}

# Past the covered period there is a refusal: a figure left out, with none on file for the
# day, has no figure to use.
law a_figure_left_out_is_refused_where_none_is_on_file:
  for +reported: D.Date
  for h: {M.figures_cover(reported) == False{} : Bool}
  {M.figure_known(reported, F.Omitted{}) == False{} : Bool}

law a_figure_left_out_is_refused_for_a_claim_reported_on_6_october_2024:
  {M.figure_known(D.Date{2024n, 10n, 6n}, F.Omitted{}) == False{} : Bool}

law a_figure_left_out_is_used_for_a_claim_reported_on_7_october_2024:
  {M.figure_known(D.Date{2024n, 10n, 7n}, F.Omitted{}) == True{} : Bool}

# The amount, rule 4.15
# ---------------------

law never_more_than_the_maximum:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, chosen), maximum) == True{} : Bool}

law never_more_than_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.value(reported, payments)) == True{} : Bool}

law the_excess_is_never_more_than_the_maximum_excess:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(M.excess_taken(reported, payments, maximum, maximum_excess, chosen), maximum_excess) == True{} : Bool}

# Rule 4.15(iii): where the victim was vulnerable at a payment of the claim and that
# affected their ability to protect themselves, no excess is taken.
law where_the_excess_is_barred_none_is_taken:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  for h: {M.barred(payments) == True{} : Bool}
  {M.excess_taken(reported, payments, maximum, maximum_excess, chosen) == 0n : Nat}

# Every penny of the reimbursable payments is paid to the victim, taken as the excess, or
# above the maximum ...
law the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(Nat.add(M.to_victim(reported, payments, maximum, maximum_excess, chosen), M.excess_taken(reported, payments, maximum, maximum_excess, chosen)), M.over_maximum(reported, payments, maximum))
    == M.value(reported, payments) : Nat}

# ... and every penny claimed is reimbursable or not.
law every_penny_claimed_is_reimbursable_or_not:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  {Nat.add(M.value(reported, payments), M.not_reimbursable(reported, payments)) == M.claimed(payments) : Nat}

# The receiving firms' contributions, rules 5.5 and 5.6
# -----------------------------------------------------

# The receiving firms together owe no more than half of what the victim must be paid, so
# the sending firm bears at least half ...
law the_sending_firm_bears_at_least_half:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.is_le(Nat.mul(2n, M.firms_owe_in_all(reported, payments, maximum, maximum_excess)), M.to_victim(reported, payments, maximum, maximum_excess, chosen)) == True{} : Bool}

# ... and what they owe and what the sending firm bears make the payment to the victim.
law what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +maximum_excess: Nat
  for +chosen: Nat
  {Nat.add(M.sending_firm_bears(reported, payments, maximum, maximum_excess, chosen), M.firms_owe_in_all(reported, payments, maximum, maximum_excess))
    == M.to_victim(reported, payments, maximum, maximum_excess, chosen) : Nat}

# Linked claims, rule 4.4
# -----------------------

law a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)
    == Nat.min(M.value(reported, payments), Nat.sub(maximum, Nat.add(paid_before, excess_before))) : Nat}

law no_excess_is_taken_on_a_linked_claim:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_excess_taken(reported, payments, maximum, paid_before, excess_before) == 0n : Nat}

# If the earlier claims were within the maximum, then with this claim they still are.
law a_linked_claim_keeps_the_claims_within_the_one_maximum:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  for h: {Nat.is_le(Nat.add(paid_before, excess_before), maximum) == True{} : Bool}
  {Nat.is_le(Nat.add(M.paid_across(reported, payments, maximum, paid_before, excess_before), excess_before), maximum) == True{} : Bool}

# Every penny of a linked claim's reimbursable payments is paid to the victim or is above
# what is left of the maximum.
law every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.add(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.linked_over_maximum(reported, payments, maximum, paid_before, excess_before))
    == M.value(reported, payments) : Nat}

# What the receiving firms share on a linked claim is what the victim is paid on it:
# nothing is deducted for an excess the sending firm had no choice about.
law on_a_linked_claim_the_firms_share_what_is_paid:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {M.linked_firms_owe(reported, payments, maximum, paid_before, excess_before)
    == F.contributions(M.linked_to_victim(reported, payments, maximum, paid_before, excess_before), M.value(reported, payments), M.sent(reported, payments)) : +List<Nat>}

# On a linked claim too, the sending firm bears at least half ...
law on_a_linked_claim_too_the_sending_firm_bears_at_least_half:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.is_le(Nat.mul(2n, M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before)),
             M.linked_to_victim(reported, payments, maximum, paid_before, excess_before)) == True{} : Bool}

# ... and what the firms owe and what it bears make the payment.
law on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment:
  for +reported: D.Date
  for +payments: +List<F.Payment>
  for +maximum: Nat
  for +paid_before: Nat
  for +excess_before: Nat
  {Nat.add(M.linked_sending_firm_bears(reported, payments, maximum, paid_before, excess_before), M.linked_firms_owe_in_all(reported, payments, maximum, paid_before, excess_before))
    == M.linked_to_victim(reported, payments, maximum, paid_before, excess_before) : Nat}

# A claim on a receiving firm where the victim was paid short, rule 5.1
# --------------------------------------------------------------------

# While the victim has been paid less than the rules require, no sum claimed from a
# receiving firm agrees, not even the contribution on full payment.
law no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short:
  for +paid: Nat
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.claim_agrees(F.Given{paid}, required, claimed, owes) == False{} : Bool}

# Paid what the rules require, or more, a claim agrees exactly when it is the contribution ...
law with_the_victim_paid_in_full_a_claim_is_set_beside_the_contribution:
  for +paid: Nat
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.claim_agrees(F.Given{paid}, required, claimed, owes) == F.agrees(claimed, owes) : Bool}

# ... and so it does when nothing is said about what the victim was paid.
law with_nothing_said_of_what_was_paid_a_claim_is_set_beside_the_contribution:
  for +required: Nat
  for +claimed: Nat
  for +owes: Nat
  {M.claim_agrees(F.Omitted{}, required, claimed, owes) == F.agrees(claimed, owes) : Bool}

# Money recovered, rule 6.3
# -------------------------

# Once at least what the sending firm had to pay the victim has been recovered: the
# receiving firm gets back its contribution, the sending firm what it paid less that
# contribution, and the victim the rest. The three make up all that was recovered.
law once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h1: {Nat.is_le(contribution, required) == True{} : Bool}
  for h2: {M.all_paid_is_recovered(recovered, required) == True{} : Bool}
  {Nat.add(Nat.add(M.back_to_receiving(contribution), M.back_to_sending(required, contribution)), M.back_to_victim(recovered, required)) == recovered : Nat}

# The Faster Payments rule shares recovered money half and half until each firm has its
# money back. Once at least what the sending firm had to pay has been recovered, and the
# contribution is no more than half of that, its working gives the same three figures.
law then_the_receiving_firm_gets_back_what_the_faster_payments_working_gives:
  for +recovered: Nat
  for +contribution: Nat
  for h0: {Nat.is_le(Nat.mul(2n, contribution), recovered) == True{} : Bool}
  {F.returned_to_receiving(True{}, recovered, contribution) == M.back_to_receiving(contribution) : Nat}

law then_the_sending_firm_gets_back_what_the_faster_payments_working_gives:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for h0: {Nat.is_le(Nat.mul(2n, contribution), recovered) == True{} : Bool}
  for h2: {M.all_paid_is_recovered(recovered, required) == True{} : Bool}
  {F.returned_to_sending(True{}, recovered, required, contribution) == M.back_to_sending(required, contribution) : Nat}

law then_the_victim_gets_back_what_the_faster_payments_working_gives:
  for +recovered: Nat
  for +required: Nat
  for +contribution: Nat
  for +h0: {Nat.is_le(Nat.mul(2n, contribution), recovered) == True{} : Bool}
  for h1: {Nat.is_le(contribution, required) == True{} : Bool}
  for h2: {M.all_paid_is_recovered(recovered, required) == True{} : Bool}
  {F.returned_to_victim(True{}, recovered, required, contribution) == M.back_to_victim(recovered, required) : Nat}

# Money recovered where the victim was paid short, rules 6.2 and 6.3
# ------------------------------------------------------------------

# While the victim has been paid less than the rules require, rule 6.3 does not apply:
# nothing recovered is shared between the firms.
law rule_6_3_does_not_apply_while_the_victim_is_paid_short:
  for +paid: Nat
  for +required: Nat
  for h: {Nat.is_lt(paid, required) == True{} : Bool}
  {M.rule_6_3_applies(F.Given{paid}, required) == False{} : Bool}

# Paid what the rules require, or more, it does ...
law with_the_victim_paid_in_full_rule_6_3_applies:
  for +paid: Nat
  for +required: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.rule_6_3_applies(F.Given{paid}, required) == True{} : Bool}

# ... and so it does when nothing is said about what the victim was paid.
law with_nothing_said_of_what_was_paid_rule_6_3_applies:
  for +required: Nat
  {M.rule_6_3_applies(F.Omitted{}, required) == True{} : Bool}

# Where money coming back under rule 6.2 is answered for a victim paid in part, what they
# were paid and what comes back are together no more than the reimbursable payments ...
law money_back_to_a_victim_paid_in_part_never_passes_what_they_lost:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {M.within_the_loss(F.Given{paid}, required, recovered, value) == True{} : Bool}
  {Nat.is_le(Nat.add(paid, recovered), value) == True{} : Bool}

# ... and where the two would pass them, it is not answered.
law past_what_a_victim_paid_in_part_lost_nothing_is_answered:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {Nat.is_lt(value, Nat.add(paid, recovered)) == True{} : Bool}
  {M.within_the_loss(F.Given{paid}, required, recovered, value) == False{} : Bool}

# ... while up to what they lost it is answered.
law up_to_what_a_victim_paid_in_part_lost_money_back_is_answered:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h1: {Nat.is_lt(paid, required) == True{} : Bool}
  for h2: {Nat.is_le(Nat.add(paid, recovered), value) == True{} : Bool}
  {M.within_the_loss(F.Given{paid}, required, recovered, value) == True{} : Bool}

# Paid in full or more, or with nothing said, what was paid changes nothing here.
law with_the_victim_paid_in_full_the_loss_is_not_asked_about:
  for +paid: Nat
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  for h: {Nat.is_lt(paid, required) == False{} : Bool}
  {M.within_the_loss(F.Given{paid}, required, recovered, value) == True{} : Bool}

law with_nothing_said_of_what_was_paid_the_loss_is_not_asked_about:
  for +required: Nat
  for +recovered: Nat
  for +value: Nat
  {M.within_the_loss(F.Omitted{}, required, recovered, value) == True{} : Bool}

# Worked cases
# ------------

# Amounts are in units of 50 pounds: the maximum of 85,000 pounds is 1700n and the maximum
# excess of 100 pounds is 2n.

# A payment with nothing found against it ...
def clean(made: D.Date, pence: Nat, firm: Nat) -> F.Payment:
  F.Payment{made, pence, firm, F.Found{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}}

# ... and one where gross negligence is shown, made while the victim was vulnerable, with
# or without a material impact on their ability to protect themselves.
def careless_while_vulnerable(made: D.Date, pence: Nat, firm: Nat, +impact: Bool) -> F.Payment:
  F.Payment{made, pence, firm, F.Found{True{}, False{}, False{}, False{}, False{}, True{}, impact, impact}}

# One CHAPS payment of 1,000 pounds on 10 March 2025, reported on 3 April 2025, with the
# 100 pound excess: the victim is paid 900 pounds and the receiving firm owes 450.
law a_chaps_payment_is_paid_less_the_excess:
  {M.to_victim(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 20n, 0n)], 1700n, 2n, 2n) == 18n : Nat}

law and_the_receiving_firm_owes_half_of_that:
  {M.firms_owe(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 20n, 0n)], 1700n, 2n) == [9n] : +List<Nat>}

# One CHAPS payment of 250,000 pounds with the 100 pound excess: the victim is paid
# 84,900 pounds, the maximum less the excess.
law a_payment_above_the_maximum_is_paid_up_to_it_less_the_excess:
  {M.to_victim(D.Date{2025n, 4n, 3n}, [clean(D.Date{2025n, 3n, 10n}, 5000n, 0n)], 1700n, 2n, 2n) == 1698n : Nat}

# A CHAPS payment of 20,000 pounds made while the victim was vulnerable, gross negligence
# shown, the vulnerability having no material impact. Under the CHAPS rule nothing is
# paid; under the Faster Payments rule the same findings give 19,900 pounds.
law gross_negligence_while_vulnerable_with_no_material_impact_is_not_reimbursed_under_the_chaps_rule:
  {M.to_victim(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 400n, 0n, False{})], 1700n, 2n, 2n) == 0n : Nat}

law the_same_findings_under_the_faster_payments_rule_are_reimbursed:
  {F.to_victim(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 400n, 0n, False{})], 1700n, 2n, 2n) == 398n : Nat}

# The answer for that payment says so: it is not reimbursable, and the ground is the
# consumer standard of caution.
law that_payment_is_marked_not_reimbursable:
  {M.payments_reimbursable(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 400n, 0n, False{})]) == [False{}] : +List<Bool>}

law and_the_ground_given_is_the_consumer_standard_of_caution:
  {M.payment_grounds(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 400n, 0n, False{})])
    == [F.Grounds{True{}, False{}, False{}, False{}, False{}, False{}, False{}}] : +List<F.Grounds>}

# With a material impact the exception is lifted, the excess is barred, and both rules
# pay the 20,000 pounds in full.
law with_a_material_impact_the_payment_is_reimbursed_in_full:
  {M.to_victim(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 400n, 0n, True{})], 1700n, 2n, 2n) == 400n : Nat}

# A CHAPS payment made on 6 October 2024, the day before the rules began, is not
# reimbursable.
law a_payment_before_7_october_2024_is_not_reimbursable:
  {M.payments_reimbursable(D.Date{2024n, 10n, 20n}, [clean(D.Date{2024n, 10n, 6n}, 400n, 0n)]) == [False{}] : +List<Bool>}

# On that claim, 90,000 pounds recovered after the victim was paid 84,900 and the
# receiving firm paid its 42,450: the receiving firm gets 42,450 back, the sending firm
# 42,450, and the victim 5,100.
law recovered_money_goes_back_to_the_two_firms_first:
  {Nat.add(M.back_to_sending(1698n, 849n), M.back_to_receiving(849n)) == 1698n : Nat}

law and_the_rest_to_the_victim:
  {M.back_to_victim(1800n, 1698n) == 102n : Nat}

# A vulnerable victim sent 1,000 pounds by CHAPS is owed 1,000. The firm has paid 900
# pounds: a claim of 500, set beside a contribution of 500, does not agree.
law having_paid_900_of_1000_a_claim_of_500_does_not_agree:
  {M.claim_agrees(F.Given{18n}, M.to_victim(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 20n, 0n, True{})], 1700n, 2n, 0n), 10n, 10n) == False{} : Bool}

# That victim, paid 900 of the 1,000 owed: money recovered afterwards is not shared out.
law having_paid_900_of_1000_rule_6_3_does_not_apply:
  {M.rule_6_3_applies(F.Given{18n}, M.to_victim(D.Date{2025n, 4n, 3n}, [careless_while_vulnerable(D.Date{2025n, 3n, 10n}, 20n, 0n, True{})], 1700n, 2n, 0n)) == False{} : Bool}
