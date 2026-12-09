# Faster Payments: for one authorised push payment (APP) scam claim, how much must the
# sending firm reimburse the victim, and how much must each receiving firm pay towards it?
#
# The Faster Payments reimbursement rules (Pay.UK, Schedule 4, version 4.0, 1 May 2026;
# "rule" below), made under the Payment Systems Regulator's Specific Requirement 1 (July
# 2024; "SR1"). README.md quotes the wording beside each part, says which reading is taken
# and lists what is left out. This is not advice about anyone's claim.
#
# Money is in whole pence. The maximum level of reimbursement and the maximum claim excess
# are set by the regulator in separate notices and can change, so they are facts given to
# the rule, not numbers written into it. Whether the victim was vulnerable, whether an
# exception applies and whether a payment is an APP scam payment at all are matters the
# sending firm decides; here they are facts given to the rule.

import Base

# The assessment, rules 3.6 and 3.11
# ----------------------------------

# What the sending firm found. vulnerable: the victim was a vulnerable consumer when making
# at least one payment of the claim, and that affected their ability to protect themselves
# from the scam. negligent: the firm can show that the consumer, through gross negligence,
# did not meet the consumer standard of caution. fraud: the victim is party to the fraud,
# or is claiming fraudulently or dishonestly. dispute: the claim is for an amount that is
# the subject of a private civil dispute. unlawful: it is for an amount paid for an
# unlawful purpose. late: it was reported more than 13 months after the final payment.
type Found is Data:
  Found{vulnerable: Bool, negligent: Bool, fraud: Bool, dispute: Bool, unlawful: Bool, late: Bool}

# Rule 3.6: the exception "does not apply if the Victim was a Vulnerable Consumer".
def caution_exception(negligent: Bool, vulnerable: Bool) -> Bool:
  Bool.and(negligent, Bool.not(vulnerable))

# Rule 3.11: reimbursable only if none of the grounds applies.
def reimbursable(found: Found) -> Bool:
  match found:
    case Found{vulnerable, negligent, fraud, dispute, unlawful, late}:
      Bool.not(Bool.or(caution_exception(negligent, vulnerable), Bool.or(fraud, Bool.or(dispute, Bool.or(unlawful, late)))))

# The amount, rule 4.15
# ---------------------

# The value of the claim: everything sent, to every receiving firm.
def total(sent: +List<Nat>) -> Nat:
  match sent:
    case Nil{}:
      0n
    case s <> rest:
      Nat.add(s, total(rest))

# "up to the maximum level of reimbursement"
def capped(maximum: Nat, value: Nat) -> Nat:
  Nat.min(value, maximum)

# The part of a loss above the maximum, which the rules do not require to be reimbursed.
def above_maximum(maximum: Nat, value: Nat) -> Nat:
  Nat.sub(value, maximum)

# The excess the rules let the firm take: none from a vulnerable victim (rule 4.15(iii)),
# and never more than the maximum claim excess (rule 4.15(i)).
def excess_allowed(vulnerable: Bool, maximum_excess: Nat, chosen: Nat) -> Nat:
  match vulnerable:
    case True{}:
      0n
    case False{}:
      Nat.min(chosen, maximum_excess)

# "the full value ... up to the maximum level of reimbursement and less any claim excess
# imposed": the maximum first, then the excess. A claim smaller than the excess leaves 0.
def amount(vulnerable: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, value: Nat) -> Nat:
  Nat.sub(capped(maximum, value), excess_allowed(vulnerable, maximum_excess, chosen))

# The receiving firms' contributions, rules 5.5 and 5.6
# -----------------------------------------------------

# What is shared between the sending firm and the receiving firms. Rule 5.6: for a victim
# who is not vulnerable it is worked out as if the maximum excess had been taken, whatever
# excess the sending firm chose. For a vulnerable victim it is the amount reimbursed.
def shared(vulnerable: Bool, maximum: Nat, +maximum_excess: Nat, value: Nat) -> Nat:
  amount(vulnerable, maximum, maximum_excess, maximum_excess, value)

# whole: this firm was sent the whole of the claim. Its proportion is then all of it, so it
# owes half of what is shared, and there is nothing to multiply.
def proportion(whole: Bool, base: Nat, value: Nat, sent: Nat) -> Nat:
  match whole:
    case True{}:
      Nat.div(base, 2n)
    case False{}:
      Nat.div(Nat.mul(base, sent), Nat.mul(2n, value))

# The contribution on a claim worth one more than v.
def of_a_claim(base: Nat, +v: Nat, +sent: Nat) -> Nat:
  proportion(Nat.is_eq(sent, 1n+v), base, 1n+v, sent)

# Rule 5.5: "a proportion of half" of it, the proportion being what was sent to this firm
# over the value of the claim. A fraction of a penny is dropped (README, readings). A claim
# worth nothing has nothing to share.
def contribution(base: Nat, value: Nat, sent: Nat) -> Nat:
  match value:
    case 0n:
      0n
    case 1n+v:
      of_a_claim(base, v, sent)

def contributions(+base: Nat, +value: Nat, sent: +List<Nat>) -> +List<Nat>:
  match sent:
    case Nil{}:
      Nil{}
    case s <> rest:
      contribution(base, value, s) <> contributions(base, value, rest)

# The answer
# ----------

# Nothing is required on a claim that is not reimbursable.
def if_reimbursable(ok: Bool, pence: Nat) -> Nat:
  match ok:
    case True{}:
      pence
    case False{}:
      0n

# The amount the sending firm must pay the victim.
def required(found: Found, maximum: Nat, maximum_excess: Nat, chosen: Nat, sent: +List<Nat>) -> Nat:
  match found:
    case Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_reimbursable(reimbursable(Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        amount(vulnerable, maximum, maximum_excess, chosen, total(sent)))

# The excess taken off: what the rules allow, and no more than there is to take it from.
def excess_taken(found: Found, maximum: Nat, maximum_excess: Nat, chosen: Nat, sent: +List<Nat>) -> Nat:
  match found:
    case Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      if_reimbursable(reimbursable(Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
        Nat.min(excess_allowed(vulnerable, maximum_excess, chosen), capped(maximum, total(sent))))

# On a reimbursable claim, the part of the loss above the maximum. On a claim that is not
# reimbursable nothing is required at all, so nothing is counted here.
def over_maximum(found: Found, maximum: Nat, sent: +List<Nat>) -> Nat:
  if_reimbursable(reimbursable(found), above_maximum(maximum, total(sent)))

# What each receiving firm must pay the sending firm, in the order the firms were given.
def owed(found: Found, maximum: Nat, maximum_excess: Nat, +sent: +List<Nat>) -> +List<Nat>:
  match found:
    case Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:
      contributions(
        if_reimbursable(reimbursable(Found{vulnerable, negligent, fraud, dispute, unlawful, late}),
          shared(vulnerable, maximum, maximum_excess, total(sent))),
        total(sent), sent)

# What is left with the sending firm: what it must pay, less what the receiving firms owe.
def borne(+found: Found, +maximum: Nat, +maximum_excess: Nat, chosen: Nat, +sent: +List<Nat>) -> Nat:
  Nat.sub(required(found, maximum, maximum_excess, chosen, sent), total(owed(found, maximum, maximum_excess, sent)))
