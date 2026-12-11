# Reimbursing the victim of an authorised push payment scam made by CHAPS: which payments
# are reimbursable, how much the sending firm must pay the victim, and how much each
# receiving firm owes the sending firm.
#
# The rules are the Bank of England's CHAPS reimbursement rules (Annex A to the CHAPS
# Reference Manual), which the Payment Systems Regulator's Specific Direction 21 requires
# firms to follow. They were written to match Pay.UK's Faster Payments reimbursement rules,
# and the arithmetic is the same. So this model does not write the arithmetic out again.
# It uses the model in ../app_scam_reimbursement, called F here, and changes the one test
# on which the two texts differ. README.md sets the clauses of the two side by side.
#
# Money is whole pence. Dates, payments and what the sending firm found about each payment
# are the types of the Faster Payments model.

import Base
import ../app_scam_reimbursement/MODEL.bend as F
import ../../base/DATE.bend as D

# The one difference, rule 3.11(1)
# --------------------------------

# The Faster Payments rule 3.11(1) saves a payment from the consumer standard of caution
# exception if "the Victim was a Vulnerable Consumer at the time when the APP scam payment
# was authorised". The CHAPS rule 3.11(1) adds a condition: "and this had a material impact
# on their ability to protect themselves from the scam". Rule 3.6 of both already lifts
# the exception from the whole claim where the victim was vulnerable at one of its
# payments and that had a material impact. So under the CHAPS rule, vulnerability at a
# payment saves that payment only where it lifts the exception for every payment, and
# vulnerability with no material impact saves nothing.
#
# This gives the Faster Payments model the payment with its three vulnerability facts set
# to no, so that its test of rule 3.11(1) turns on the whole claim alone. Whether the
# exception is lifted for the claim, and whether the excess is barred, are still worked
# out from the payments as they were found.
def plain(payment: F.Payment) -> F.Payment:
  match payment:
    case F.Payment{made, pence, firm, found}:
      match found:
        case F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          F.Payment{made, pence, firm, F.Found{negligent, party, dishonest, dispute, unlawful, False{}, False{}, False{}}}

def all_plain(payments: +List<F.Payment>) -> +List<F.Payment>:
  match payments:
    case Nil{}:
      []
    case p <> rest:
      plain(p) <> all_plain(rest)

# The figures on file
# -------------------

# The figures are written into the Annex's definitions. Maximum Reimbursement Amount: "for
# a CHAPS APP scam claim and any linked claim(s), £85,000." Maximum Claim Excess: "for a
# CHAPS APP Scam Claim, £100." The Annex says "7 October 2024 is the effective date for
# this Annex A", and a claim "is deemed to be made when the Victim reports" (rule 3.4), so
# the day the claim was reported decides which figures are on file for it (README, reading
# 6). A change would come as a new version of the Annex, read when it is made. The pence
# in a pound, the figure left out or given and the choice between them are the Faster
# Payments model's, which F holds; only the figures and the period are this rule's own.
# As there, the figures are written as pounds times `pound`, never as a closed number.

# Do the figures on file cover a claim reported on this day? On or after 7 October 2024.
def figures_cover(reported: D.Date) -> Bool:
  match reported:
    case D.Date{+year, +month, day}:
      Bool.or(Nat.is_lt(2024n, year), Bool.and(Nat.is_eq(2024n, year), Bool.or(Nat.is_lt(10n, month), Bool.and(Nat.is_eq(10n, month), Nat.is_le(7n, day)))))

# The first day the figures on file cover, for the answer to say.
def figures_from() -> D.Date:
  D.Date{2024n, 10n, 7n}

# The Maximum Reimbursement Amount on file, £85,000, in pence.
def maximum_on_file(reported: D.Date, pound: Nat) -> Nat:
  F.on_file_if(figures_cover(reported), Nat.mul(85n, Nat.mul(F.a_thousand(), pound)))

# The Maximum Claim Excess on file, £100, in pence.
def maximum_excess_on_file(reported: D.Date, pound: Nat) -> Nat:
  F.on_file_if(figures_cover(reported), Nat.mul(100n, pound))

def maximum_used(reported: D.Date, figure: F.Figure, pound: Nat) -> Nat:
  F.used(figure, maximum_on_file(reported, pound))

def maximum_excess_used(reported: D.Date, figure: F.Figure, pound: Nat) -> Nat:
  F.used(figure, maximum_excess_on_file(reported, pound))

def figure_known(reported: D.Date, figure: F.Figure) -> Bool:
  F.known(figure, figures_cover(reported))

# The answer for a claim
# ----------------------

# Rule 3.6: is the consumer standard of caution exception lifted from the claim?
def lifted(payments: +List<F.Payment>) -> Bool:
  F.lifted(payments)

# Rule 4.15(iii): is the excess barred?
def barred(payments: +List<F.Payment>) -> Bool:
  F.barred(payments)

# Rules 3.8.1 and 3.11(6): was the claim reported within 13 months of its final payment?
def in_time(reported: D.Date, payments: +List<F.Payment>) -> Bool:
  F.in_time(reported, payments)

# For each receiving firm, the reimbursable payments sent to it.
def sent(reported: D.Date, +payments: +List<F.Payment>) -> +List<Nat>:
  F.tally(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))

# Payment by payment: the grounds on which it is refused, and whether it is reimbursable.
def payment_grounds(reported: D.Date, +payments: +List<F.Payment>) -> +List<F.Grounds>:
  F.each_grounds(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))

def payments_reimbursable(reported: D.Date, +payments: +List<F.Payment>) -> +List<Bool>:
  F.each_reimbursable(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))

# All that is claimed, and the part of it that is not reimbursable.
def claimed(payments: +List<F.Payment>) -> Nat:
  F.claimed(payments)

def not_reimbursable(reported: D.Date, +payments: +List<F.Payment>) -> Nat:
  F.refused(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))

# The reimbursable payments of the claim.
def value(reported: D.Date, payments: +List<F.Payment>) -> Nat:
  F.total(sent(reported, payments))

# Rule 4.15: "the full value of the CHAPS APP scam payments up to the Maximum
# Reimbursement Amount, less any claim excess imposed".
def to_victim(reported: D.Date, +payments: +List<F.Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  F.required(F.barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

def excess_taken(reported: D.Date, +payments: +List<F.Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  F.excess_off(F.barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

def over_maximum(reported: D.Date, payments: +List<F.Payment>, maximum: Nat) -> Nat:
  F.above_maximum(maximum, value(reported, payments))

# Rules 5.5 and 5.6: what each receiving firm owes the sending firm, firm 0 first.
def firms_owe(reported: D.Date, +payments: +List<F.Payment>, maximum: Nat, maximum_excess: Nat) -> +List<Nat>:
  F.owed(F.barred(payments), maximum, maximum_excess, sent(reported, payments))

def firms_owe_in_all(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, maximum_excess: Nat) -> Nat:
  F.total(firms_owe(reported, payments, maximum, maximum_excess))

# What is left with the sending firm.
def sending_firm_bears(reported: D.Date, +payments: +List<F.Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  F.borne(F.barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

# A claim on a receiving firm where the victim was paid short, rule 5.1
# --------------------------------------------------------------------

# Rule 5.1: once the sending firm has "paid the CHAPS Reimbursable Amount", the receiving
# firm's contribution "shall become payable". So a sum claimed while the victim has been
# paid less does not agree, as under the Faster Payments rule. The CHAPS rules have no
# paragraph like the one that gives that rule a cap on a part payment, so this model gives
# no figure then (README, reading 7).
def claim_agrees(paid: F.Figure, required: Nat, claimed: Nat, owes: Nat) -> Bool:
  F.claim_agrees(paid, required, claimed, owes)

# Money recovered where the victim was paid short, rules 6.2 and 6.3
# ------------------------------------------------------------------

# Rule 6.3 shares money recovered between the firms "If the Sending PSP has paid the
# Reimbursable Amount to the Victim". A firm that paid less has not (README, reading 8).
def rule_6_3_applies(paid: F.Figure, required: Nat) -> Bool:
  F.rule_6_3_applies(paid, required)

# Rule 6.2 sends all of it to the victim. Where part has already been paid, that is
# answered only while the two together are no more than the reimbursable payments.
def within_the_loss(paid: F.Figure, required: Nat, recovered: Nat, value: Nat) -> Bool:
  F.within_the_loss(paid, required, recovered, value)

# Linked claims, rules 4.4 and 4.15
# ---------------------------------

# Rule 4.4: a new claim linked to an earlier one "must not involve any additional or new
# excess being applied to the Victim and the Maximum Reimbursement Amount will also apply
# across all linked claims". The same words as the Faster Payments rule, and the same
# working: no excess, what is left of the one maximum, and nothing deducted from what the
# receiving firms share.
def linked_to_victim(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.required(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

def linked_over_maximum(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.above_maximum(F.maximum_left(maximum, paid_before, excess_before), value(reported, payments))

def linked_firms_owe(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> +List<Nat>:
  F.owed(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, sent(reported, payments))

def linked_firms_owe_in_all(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.total(linked_firms_owe(reported, payments, maximum, paid_before, excess_before))

def linked_sending_firm_bears(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.borne(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

# What the victim has been paid across the linked claims, this one included.
def paid_across(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, +paid_before: Nat, excess_before: Nat) -> Nat:
  Nat.add(paid_before, linked_to_victim(reported, payments, maximum, paid_before, excess_before))

def linked_excess_taken(reported: D.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.excess_off(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

# Money recovered, section 6
# --------------------------

# Before the victim is paid, rule 6.2 sends all of it to the victim through the sending
# firm, as the Faster Payments rule does. Once the victim has been paid, rule 6.3 gives
# "to the Sending PSP, the CHAPS Reimbursable Amount calculated under clause 4.15, minus
# the CHAPS Reimbursable Contribution Amount", to the receiving firm its contribution,
# and "any remainder to the Victim". That settles where the money goes when at least what
# the sending firm had to pay the victim has been recovered. Where less has been recovered
# the CHAPS rules do not say how it is divided, so this model gives no answer then.
# `required` is what the sending firm had to pay the victim and `contribution` what the
# receiving firm had to pay towards it.

# Has at least what the sending firm had to pay the victim been recovered?
def all_paid_is_recovered(recovered: Nat, required: Nat) -> Bool:
  Nat.is_le(required, recovered)

def back_to_receiving(contribution: Nat) -> Nat:
  contribution

def back_to_sending(required: Nat, contribution: Nat) -> Nat:
  Nat.sub(required, contribution)

def back_to_victim(recovered: Nat, required: Nat) -> Nat:
  Nat.sub(recovered, required)

# The Faster Payments functions the wrapper asks this module for
# --------------------------------------------------------------

# A built module exports only the functions of its own file. These are the ones the CHAPS
# wrapper calls that this rule does not change, and each is the Faster Payments function.

def returned_to_victim(+paid: Bool, +recovered: Nat, required: Nat, +contribution: Nat) -> Nat:
  F.returned_to_victim(paid, recovered, required, contribution)

def returned_to_sending(+paid: Bool, +recovered: Nat, required: Nat, +contribution: Nat) -> Nat:
  F.returned_to_sending(paid, recovered, required, contribution)

def returned_to_receiving(paid: Bool, recovered: Nat, contribution: Nat) -> Nat:
  F.returned_to_receiving(paid, recovered, contribution)

def more_than(actual: Nat, ruled: Nat) -> Nat:
  F.more_than(actual, ruled)

def less_than(actual: Nat, ruled: Nat) -> Nat:
  F.less_than(actual, ruled)

def pence_in_a_pound() -> Nat:
  F.pence_in_a_pound()

def linked_excess_allowed(chosen: Nat) -> Nat:
  F.linked_excess_allowed(chosen)

def excess_allowed(barred: Bool, maximum_excess: Nat, chosen: Nat) -> Nat:
  F.excess_allowed(barred, maximum_excess, chosen)

def linked_excess_refused(+chosen: Nat) -> Nat:
  F.linked_excess_refused(chosen)

def excess_refused(barred: Bool, maximum_excess: Nat, +chosen: Nat) -> Nat:
  F.excess_refused(barred, maximum_excess, chosen)

def excess_over_the_limit_on(linked: Bool, barred: Bool, maximum_excess: Nat, chosen: Nat) -> Bool:
  F.excess_over_the_limit_on(linked, barred, maximum_excess, chosen)

def excess_where_barred(barred: Bool, chosen: Nat) -> Bool:
  F.excess_where_barred(barred, chosen)

def excess_on_a_linked_claim(linked: Bool, chosen: Nat) -> Bool:
  F.excess_on_a_linked_claim(linked, chosen)

def maximum_left(maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  F.maximum_left(maximum, paid_before, excess_before)

def earlier_claims_over_the_maximum(maximum: Nat, paid_before: Nat, excess_before: Nat) -> Bool:
  F.earlier_claims_over_the_maximum(maximum, paid_before, excess_before)

def earlier_excess_over_the_limit(maximum_excess: Nat, excess_before: Nat) -> Bool:
  F.earlier_excess_over_the_limit(maximum_excess, excess_before)

def agrees(actual: Nat, ruled: Nat) -> Bool:
  F.agrees(actual, ruled)

def paid_short(paid: F.Figure, +required: Nat) -> Bool:
  F.paid_short(paid, required)
