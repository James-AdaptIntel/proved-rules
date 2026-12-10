# Faster Payments: for one authorised push payment (APP) scam claim, which of its payments
# must be reimbursed, how much must the sending firm pay the victim, and how much must each
# receiving firm pay towards it?
#
# The Faster Payments reimbursement rules (Pay.UK, Schedule 4, version 4.0, 1 May 2026;
# `rule` below), made under the Payment Systems Regulator's Specific Requirement 1 (July
# 2024; `SR1`). README.md quotes the wording beside each part, says which reading is taken
# and lists what is left out. This is not advice about anyone's claim.
#
# Money is in whole pence. The maximum level of reimbursement and the maximum claim excess
# are set by the regulator in separate notices and can change. The rule holds the figures
# now on file, for the claims they cover, and uses a figure the caller gives instead. What
# the sending firm found about each payment (whether the victim was vulnerable when making
# it, whether gross negligence is shown, and so on) is a fact given to the rule too: the
# rule does not judge a claim, it works out what follows from the firm's findings.

import Base
import ../../base/DATE.bend as D

# Dates
# -----

# The months from the year 0 to a month: a count that grows by one each month, across the
# years. LAWS.bend proves it runs as the calendar does.
def months(year: Nat, month: Nat) -> Nat:
  Nat.add(Nat.mul(year, 12n), month)

# Is one day not after another? Each is given as its month, counted as above, and its day
# of the month: an earlier month, or the same month and not a later day.
def not_after(+month_a: Nat, day_a: Nat, +month_b: Nat, day_b: Nat) -> Bool:
  Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_le(day_a, day_b)))

def no_later(a: D.Date, b: D.Date) -> Bool:
  match a:
    case D.Date{year_a, month_a, day_a}:
      match b:
        case D.Date{year_b, month_b, day_b}:
          not_after(months(year_a, month_a), day_a, months(year_b, month_b), day_b)

# Rule 3.11(6): "no more than 13 months after". Is a report made on `reported` not after
# the day with the same number thirteen months after `made`? In the thirteenth month the
# day of the month decides, so thirteen months after 30 January ends with February.
def within(reported: D.Date, made: D.Date) -> Bool:
  match reported:
    case D.Date{reported_year, reported_month, reported_day}:
      match made:
        case D.Date{year, month, day}:
          not_after(months(reported_year, reported_month), reported_day, Nat.add(13n, months(year, month)), day)

# The later of two days. not_later says whether the first is not after the second.
def the_later(not_later: Bool, a: D.Date, b: D.Date) -> D.Date:
  match not_later:
    case True{}:
      b
    case False{}:
      a

def later(+a: D.Date, +b: D.Date) -> D.Date:
  the_later(no_later(a, b), a, b)

# Rule 3.2: "The implementation date is 7 October 2024." Was this day before it? An
# earlier year, or 2024 and an earlier month, or October 2024 and a day before the 7th.
def before_the_start(made: D.Date) -> Bool:
  match made:
    case D.Date{+year, +month, day}:
      Bool.or(Nat.is_lt(year, 2024n), Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n), Bool.and(Nat.is_eq(month, 10n), Nat.is_lt(day, 7n)))))

# The figures on file
# -------------------

# The regulator's two figures are published in notices. The maximum notice: "The maximum
# level of reimbursement is set at £85,000." The excess notice: "Sending PSPs may apply an
# excess up to a maximum of £100 per claim." Each notice says it "comes into force on 7
# October 2024" and continues "until such time as it is varied or revoked"; neither has
# been varied. The figures apply to a claim, not to a payment: rule 3.7 says the maximum
# "applies to each FPS APP scam claim and is set by the PSR and published on its website",
# and rule 4.15(i) lets firms apply "a single claim excess to each FPS APP scam claim". A
# claim "is deemed to be made when the Victim reports" (rule 3.4), so the day the claim
# was reported decides which figures are on file for it (README, reading 27).
#
# The figures are written as pounds times `pound`, the pence in a pound, and never as one
# closed number, so that the proofs state each claim for any `pound` and the checker never
# has to expand a figure of millions.

# Do the figures on file cover a claim reported on this day? On or after 7 October 2024: a
# later year, or 2024 and a later month, or October 2024 and the 7th or a later day.
def figures_cover(reported: D.Date) -> Bool:
  match reported:
    case D.Date{+year, +month, day}:
      Bool.or(Nat.is_lt(2024n, year), Bool.and(Nat.is_eq(2024n, year), Bool.or(Nat.is_lt(10n, month), Bool.and(Nat.is_eq(10n, month), Nat.is_le(7n, day)))))

# The first day the figures on file cover, for the answer to say.
def figures_from() -> D.Date:
  D.Date{2024n, 10n, 7n}

def pence_in_a_pound() -> Nat:
  100n

def a_thousand() -> Nat:
  Nat.mul(10n, Nat.mul(10n, 10n))

# The figure itself where the figures on file cover the day, and 0 where none is on file.
def on_file_if(covered: Bool, figure: Nat) -> Nat:
  match covered:
    case True{}:
      figure
    case False{}:
      0n

# The maximum level of reimbursement on file, £85,000, in pence.
def maximum_on_file(reported: D.Date, pound: Nat) -> Nat:
  on_file_if(figures_cover(reported), Nat.mul(85n, Nat.mul(a_thousand(), pound)))

# The maximum claim excess on file, £100, in pence.
def maximum_excess_on_file(reported: D.Date, pound: Nat) -> Nat:
  on_file_if(figures_cover(reported), Nat.mul(100n, pound))

# A figure the caller gave, or left out.
type Figure is Data:
  Given{pence: Nat}
  Omitted{}

# A figure given is used whatever is on file; one left out takes the figure on file.
def used(figure: Figure, on_file: Nat) -> Nat:
  match figure:
    case Given{pence}:
      pence
    case Omitted{}:
      on_file

# Is there a figure to use? One given always; one left out only where the figures on file
# cover the day.
def known(figure: Figure, covered: Bool) -> Bool:
  match figure:
    case Given{pence}:
      True{}
    case Omitted{}:
      covered

def maximum_used(reported: D.Date, figure: Figure, pound: Nat) -> Nat:
  used(figure, maximum_on_file(reported, pound))

def maximum_excess_used(reported: D.Date, figure: Figure, pound: Nat) -> Nat:
  used(figure, maximum_excess_on_file(reported, pound))

def figure_known(reported: D.Date, figure: Figure) -> Bool:
  known(figure, figures_cover(reported))

# The payments and what the sending firm found, rules 3.6, 3.11 and 4.15(iii)
# ---------------------------------------------------------------------------

# What the sending firm found about one payment. negligent: the firm can show that the
# consumer, through gross negligence, did not meet the consumer standard of caution.
# party: the victim is party to the fraud. dishonest: the victim is claiming fraudulently
# or dishonestly. dispute: the amount is the subject of a private civil dispute. unlawful:
# the amount was paid for an unlawful purpose. vulnerable: the victim was a vulnerable
# consumer when this payment was authorised. impact: and that had a material impact on
# their ability to protect themselves from the scam (rule 3.6). affected: and it affected
# their ability to protect themselves from the scam (rule 4.15(iii)).
type Found is Data:
  Found{negligent: Bool, party: Bool, dishonest: Bool, dispute: Bool, unlawful: Bool, vulnerable: Bool, impact: Bool, affected: Bool}

# One payment of the claim: the day it was made, its amount, the receiving firm it went to
# (firms are numbered from 0) and what was found about it.
type Payment is Data:
  Payment{made: D.Date, pence: Nat, firm: Nat, found: Found}

def made_on(payment: Payment) -> D.Date:
  match payment:
    case Payment{made, pence, firm, found}:
      made

def pence_of(payment: Payment) -> Nat:
  match payment:
    case Payment{made, pence, firm, found}:
      pence

def firm_of(payment: Payment) -> Nat:
  match payment:
    case Payment{made, pence, firm, found}:
      firm

# Rule 3.6: the exception "does not apply if the Victim was a Vulnerable Consumer at the
# time they made at least one of the FPS APP scam payment(s) in the FPS APP scam claim, and
# this had a material impact". Does this payment lift the exception from the claim?
def lifts(payment: Payment) -> Bool:
  match payment:
    case Payment{made, pence, firm, found}:
      match found:
        case Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          Bool.and(vulnerable, impact)

def lifted(payments: +List<Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(lifts(p), lifted(rest))

# Rule 4.15(iii): no excess "if the Victim was a Vulnerable Consumer at the time they made
# at least one of the FPS APP scam payment(s) within the FPS APP scam claim and
# vulnerability affected their ability to protect themselves from the scam". Does this
# payment bar the excess?
def bars(payment: Payment) -> Bool:
  match payment:
    case Payment{made, pence, firm, found}:
      match found:
        case Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          Bool.and(vulnerable, affected)

def barred(payments: +List<Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(bars(p), barred(rest))

# The day of the final payment: the latest of `first` and the days of the rest.
def last_of(rest: +List<Payment>, first: D.Date) -> D.Date:
  match rest:
    case Nil{}:
      first
    case p <> more:
      later(first, last_of(more, made_on(p)))

# Rule 3.11(6): "reported no more than 13 months after the date of the final FPS APP scam
# payment of the claim". A claim with no payment in it is not a claim (rule 3.4).
def in_time(reported: D.Date, payments: +List<Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      within(reported, last_of(rest, made_on(p)))

# The grounds on which rule 3.11 refuses a payment, by name. The names are the ones the
# answer uses.
type Grounds is Data:
  Grounds{consumer_standard_of_caution: Bool, party_to_the_fraud: Bool, claiming_dishonestly: Bool, private_civil_dispute: Bool, unlawful_purpose: Bool, reported_late: Bool, before_7_october_2024: Bool}

# Rule 3.11, test by test. (1) "the Consumer Standard of Caution Exception does not apply,
# or the Victim was a Vulnerable Consumer at the time when the APP scam payment was
# authorised"; (2) to (5) the victim's part in it and the amount claimed; (6) the claim
# reported in time; and rule 3.8, the payment not made before 7 October 2024. lifted and
# timely are the two facts about the whole claim.
def grounds(lifted: Bool, timely: Bool, payment: Payment) -> Grounds:
  match payment:
    case Payment{made, pence, firm, found}:
      match found:
        case Found{negligent, party, dishonest, dispute, unlawful, vulnerable, impact, affected}:
          Grounds{Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable))), party, dishonest, dispute, unlawful, Bool.not(timely), before_the_start(made)}

def none(grounds: Grounds) -> Bool:
  match grounds:
    case Grounds{consumer_standard_of_caution, party_to_the_fraud, claiming_dishonestly, private_civil_dispute, unlawful_purpose, reported_late, before_7_october_2024}:
      Bool.not(Bool.or(consumer_standard_of_caution, Bool.or(party_to_the_fraud, Bool.or(claiming_dishonestly, Bool.or(private_civil_dispute, Bool.or(unlawful_purpose, Bool.or(reported_late, before_7_october_2024)))))))

# A payment is a reimbursable payment when no ground refuses it.
def reimbursable(lifted: Bool, timely: Bool, payment: Payment) -> Bool:
  none(grounds(lifted, timely, payment))

# What a payment counts for: its amount if it is reimbursable, nothing if it is not.
def if_so(so: Bool, pence: Nat) -> Nat:
  match so:
    case True{}:
      pence
    case False{}:
      0n

def counted(lifted: Bool, timely: Bool, payment: Payment) -> Nat:
  match payment:
    case Payment{+made, +pence, +firm, +found}:
      if_so(reimbursable(lifted, timely, Payment{made, pence, firm, found}), pence)

# Rule 5.5 needs "the total value of Reimbursable FPS APP scam payments sent to that
# Receiving PSP": one figure for each receiving firm, firm 0 first. This adds an amount to
# one firm's figure.
def add_to(firm: Nat, pence: Nat, sent: +List<Nat>) -> +List<Nat>:
  match firm:
    case 0n:
      match sent:
        case Nil{}:
          pence <> Nil{}
        case s <> rest:
          Nat.add(pence, s) <> rest
    case 1n+f:
      match sent:
        case Nil{}:
          0n <> add_to(f, pence, Nil{})
        case s <> rest:
          s <> add_to(f, pence, rest)

def tally(+lifted: Bool, +timely: Bool, payments: +List<Payment>) -> +List<Nat>:
  match payments:
    case Nil{}:
      Nil{}
    case +p <> rest:
      add_to(firm_of(p), counted(lifted, timely, p), tally(lifted, timely, rest))

# The amount, rule 4.15
# ---------------------

def total(sent: +List<Nat>) -> Nat:
  match sent:
    case Nil{}:
      0n
    case s <> rest:
      Nat.add(s, total(rest))

# "up to the maximum level of reimbursement"
def capped(maximum: Nat, value: Nat) -> Nat:
  Nat.min(value, maximum)

# The part of the reimbursable payments above the maximum, which the rules do not require
# to be reimbursed.
def above_maximum(maximum: Nat, value: Nat) -> Nat:
  Nat.sub(value, maximum)

# The excess the rules let the firm take: none where the excess is barred (rule 4.15(iii)),
# and never more than the maximum claim excess (rule 4.15(i)).
def excess_allowed(barred: Bool, maximum_excess: Nat, chosen: Nat) -> Nat:
  match barred:
    case True{}:
      0n
    case False{}:
      Nat.min(chosen, maximum_excess)

# "the full value of all Reimbursable FPS APP scam payments, up to the maximum level of
# reimbursement and less any claim excess imposed": the maximum first, then the excess. A
# claim smaller than the excess leaves 0.
def amount(barred: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, value: Nat) -> Nat:
  Nat.sub(capped(maximum, value), excess_allowed(barred, maximum_excess, chosen))

# The receiving firms' contributions, rules 5.5 and 5.6
# -----------------------------------------------------

# What is shared between the sending firm and the receiving firms. Rule 5.6: where an
# excess was open to the sending firm it is worked out as if the maximum excess had been
# taken, whatever excess the firm chose. Where the excess is barred it is the amount
# reimbursed.
def shared(barred: Bool, maximum: Nat, +maximum_excess: Nat, value: Nat) -> Nat:
  amount(barred, maximum, maximum_excess, maximum_excess, value)

# base * sent / divisor, a fraction dropped, worked out a binary digit of base at a time so
# that no number on the way is much larger than the claim. left_over is what is left after
# dividing; times_over is how many times the divisor goes. `steps` is how many digits are
# taken before whatever is left of base is multiplied in one go; with 48 steps nothing is
# left, as the numbers a computer runs this on have at most 48 binary digits. LAWS.bend
# proves the answer is the plain sum, whatever the number of steps.
def left_over(steps: Nat, +base: Nat, +sent: Nat, +divisor: Nat) -> Nat:
  match steps:
    case 0n:
      Nat.mod(Nat.mul(base, sent), divisor)
    case 1n+fewer:
      Nat.mod(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor)

def times_over(+steps: Nat, +base: Nat, +sent: Nat, +divisor: Nat) -> Nat:
  match steps:
    case 0n:
      Nat.div(Nat.mul(base, sent), divisor)
    case 1n+fewer:
      Nat.add(Nat.mul(times_over(fewer, Nat.div(base, 2n), sent, divisor), 2n),
        Nat.div(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor))

# Rule 5.5: "a proportion of half" of what is shared, the proportion being the reimbursable
# payments sent to this firm over the reimbursable payments of the claim. A fraction of a
# penny is dropped (README, readings). A claim with nothing reimbursable in it has nothing
# to share.
def contribution(base: Nat, value: Nat, sent: Nat) -> Nat:
  match value:
    case 0n:
      0n
    case 1n+v:
      times_over(48n, base, sent, Nat.mul(2n, 1n+v))

def contributions(+base: Nat, +value: Nat, sent: +List<Nat>) -> +List<Nat>:
  match sent:
    case Nil{}:
      Nil{}
    case s <> rest:
      contribution(base, value, s) <> contributions(base, value, rest)

# The figures for a list of what was sent to each firm
# ----------------------------------------------------

# `sent` holds, for each receiving firm, the reimbursable payments sent to it. `barred`
# says whether the excess is barred.

# The amount the sending firm must pay the victim.
def required(barred: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, sent: +List<Nat>) -> Nat:
  amount(barred, maximum, maximum_excess, chosen, total(sent))

# The excess taken off: what the rules allow, and no more than there is to take it from.
def excess_off(barred: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, sent: +List<Nat>) -> Nat:
  Nat.min(excess_allowed(barred, maximum_excess, chosen), capped(maximum, total(sent)))

# What each receiving firm must pay the sending firm, firm 0 first.
def owed(barred: Bool, maximum: Nat, maximum_excess: Nat, +sent: +List<Nat>) -> +List<Nat>:
  contributions(shared(barred, maximum, maximum_excess, total(sent)), total(sent), sent)

# What is left with the sending firm: what it must pay, less what the receiving firms owe.
def borne(+barred: Bool, +maximum: Nat, +maximum_excess: Nat, chosen: Nat, +sent: +List<Nat>) -> Nat:
  Nat.sub(required(barred, maximum, maximum_excess, chosen, sent), total(owed(barred, maximum, maximum_excess, sent)))

# The answer for a claim
# ----------------------

# For each receiving firm, the reimbursable payments sent to it.
def sent(reported: D.Date, +payments: +List<Payment>) -> +List<Nat>:
  tally(lifted(payments), in_time(reported, payments), payments)

# Payment by payment: the grounds on which it is refused, and whether it is reimbursable.
def each_grounds(+lifted: Bool, +timely: Bool, payments: +List<Payment>) -> +List<Grounds>:
  match payments:
    case Nil{}:
      Nil{}
    case p <> rest:
      grounds(lifted, timely, p) <> each_grounds(lifted, timely, rest)

def payment_grounds(reported: D.Date, +payments: +List<Payment>) -> +List<Grounds>:
  each_grounds(lifted(payments), in_time(reported, payments), payments)

def each_reimbursable(+lifted: Bool, +timely: Bool, payments: +List<Payment>) -> +List<Bool>:
  match payments:
    case Nil{}:
      Nil{}
    case p <> rest:
      reimbursable(lifted, timely, p) <> each_reimbursable(lifted, timely, rest)

def payments_reimbursable(reported: D.Date, +payments: +List<Payment>) -> +List<Bool>:
  each_reimbursable(lifted(payments), in_time(reported, payments), payments)

# Everything claimed, reimbursable or not.
def claimed(payments: +List<Payment>) -> Nat:
  match payments:
    case Nil{}:
      0n
    case p <> rest:
      Nat.add(pence_of(p), claimed(rest))

# What a payment that is not reimbursable counts for among the payments refused: its
# amount, and nothing if it is reimbursable.
def uncounted(lifted: Bool, timely: Bool, payment: Payment) -> Nat:
  match payment:
    case Payment{+made, +pence, +firm, +found}:
      if_so(Bool.not(reimbursable(lifted, timely, Payment{made, pence, firm, found})), pence)

# The payments that are not reimbursable.
def refused(+lifted: Bool, +timely: Bool, payments: +List<Payment>) -> Nat:
  match payments:
    case Nil{}:
      0n
    case p <> rest:
      Nat.add(uncounted(lifted, timely, p), refused(lifted, timely, rest))

def not_reimbursable(reported: D.Date, +payments: +List<Payment>) -> Nat:
  refused(lifted(payments), in_time(reported, payments), payments)

# The reimbursable payments of the claim, added up.
def value(reported: D.Date, payments: +List<Payment>) -> Nat:
  total(sent(reported, payments))

def to_victim(reported: D.Date, +payments: +List<Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  required(barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

def excess_taken(reported: D.Date, +payments: +List<Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  excess_off(barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

def over_maximum(reported: D.Date, payments: +List<Payment>, maximum: Nat) -> Nat:
  above_maximum(maximum, value(reported, payments))

def firms_owe(reported: D.Date, +payments: +List<Payment>, maximum: Nat, maximum_excess: Nat) -> +List<Nat>:
  owed(barred(payments), maximum, maximum_excess, sent(reported, payments))

def firms_owe_in_all(reported: D.Date, payments: +List<Payment>, maximum: Nat, maximum_excess: Nat) -> Nat:
  total(firms_owe(reported, payments, maximum, maximum_excess))

def sending_firm_bears(reported: D.Date, +payments: +List<Payment>, maximum: Nat, maximum_excess: Nat, chosen: Nat) -> Nat:
  borne(barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))

# Where the firm's own figures break the rules
# --------------------------------------------

# The part of the excess the firm entered that the rules do not allow.
def excess_refused(barred: Bool, maximum_excess: Nat, +chosen: Nat) -> Nat:
  Nat.sub(chosen, excess_allowed(barred, maximum_excess, chosen))

# Rule 4.15(i): the excess entered is more than the maximum claim excess.
def excess_over_the_limit(barred: Bool, maximum_excess: Nat, chosen: Nat) -> Bool:
  Bool.and(Bool.not(barred), Nat.is_lt(maximum_excess, chosen))

# Rule 4.15(iii): an excess was entered where the excess is barred.
def excess_where_barred(barred: Bool, chosen: Nat) -> Bool:
  Bool.and(barred, Nat.is_lt(0n, chosen))

# A figure the firm used, beside the figure the rules give: how much more, and how much
# less. One of the two is always 0.
def more_than(actual: Nat, ruled: Nat) -> Nat:
  Nat.sub(actual, ruled)

def less_than(actual: Nat, ruled: Nat) -> Nat:
  Nat.sub(ruled, actual)

# Whether the firm's figure is the figure the rules give.
def agrees(actual: Nat, ruled: Nat) -> Bool:
  Nat.is_eq(actual, ruled)

# A claim on a receiving firm where the victim was paid short, rule 5.1 and SR1 5.12
# ----------------------------------------------------------------------------------

# Rule 5.1: the contribution is not payable until the sending firm has "paid the
# Reimbursable Amount" (and given the data of clause 5.3, which this rule is not told).
# What it paid the victim may be given or left out; left out, the victim is taken to have
# been paid what the rules require.

# Was the victim paid less than the rules require?
def paid_short(paid: Figure, +required: Nat) -> Bool:
  Nat.is_lt(used(paid, required), required)

# Does a sum claimed from a receiving firm agree with the rules? Only where the victim was
# not paid short and the sum is the contribution.
def claim_agrees(paid: Figure, required: Nat, claimed: Nat, owes: Nat) -> Bool:
  Bool.and(Bool.not(paid_short(paid, required)), agrees(claimed, owes))

# SR1 paragraph 5.12: "50% of the lower of" what was paid and what was required. Never
# more than the contribution on full payment, which carries the deduction of rule 5.6
# (README, reading 28). A fraction of a penny is dropped.
def cap_when_short(paid: Figure, +required: Nat, owes: Nat) -> Nat:
  Nat.min(Nat.div(Nat.min(used(paid, required), required), 2n), owes)

# Paragraph 5.12 takes what was paid that is "attributable to" the payments made to that
# receiving firm, and does not say how a part payment is shared among several. However it
# is shared, this firm's payments are attributed at least what the other firms' payments
# cannot take up. Where that least already gives the figure the whole payment would, every
# way of sharing gives it and the cap is settled; otherwise none is given (README, reading
# 29). sent is what was sent to this firm, value all that is reimbursable and owes its
# contribution on full payment.
def cap_on(share: Nat, owes: Nat) -> Nat:
  Nat.min(Nat.div(share, 2n), owes)

def settled_from(+paid: Nat, sent: Nat, value: Nat, +owes: Nat) -> Bool:
  Nat.is_eq(cap_on(Nat.sub(paid, Nat.sub(value, sent)), owes), cap_on(paid, owes))

def cap_settled(paid: Figure, required: Nat, sent: Nat, +value: Nat, owes: Nat) -> Bool:
  settled_from(Nat.min(used(paid, required), value), sent, value, owes)

# Money recovered where the victim was paid short, rules 6.2 and 6.3
# ------------------------------------------------------------------

# Rule 6.3 shares money recovered between the firms "If the Sending PSP has paid the
# Reimbursable Amount to the Victim". A firm that paid less has not (README, reading 30).
def rule_6_3_applies(paid: Figure, required: Nat) -> Bool:
  Bool.not(paid_short(paid, required))

# Rule 6.2 sends all of it to the victim. Where part has already been paid, does that leave
# the victim with no more than the reimbursable payments of the claim? Beyond that the
# rules do not say who has the rest.
# The sum is worked only on the short side. Paid in full or more, what was paid may be any
# figure that can be entered, and adding to the largest would pass what can be counted.
def within_if_short(short: Bool, +so_far: Nat, recovered: Nat, value: Nat) -> Bool:
  match short:
    case True{}:
      Nat.is_le(Nat.add(so_far, recovered), value)
    case False{}:
      True{}

def within_the_loss(+paid: Figure, +required: Nat, recovered: Nat, value: Nat) -> Bool:
  within_if_short(paid_short(paid, required), used(paid, required), recovered, value)

# Linked claims, rule 4.4
# -----------------------

# Payments found to be part of the same scam after the first claim was reported are raised
# as a new claim, linked to the earlier one. Rule 4.4: the new claim "must not involve any
# additional or new excess being applied to the Victim and the maximum level of
# reimbursement will also apply across all linked claims".

# What is left of the one maximum for a linked claim: the maximum, less what the earlier
# linked claims required the victim to be paid and what was taken from them as the excess.
# Those two together are the reimbursable payments of the earlier claims, counted up to
# the maximum.
def maximum_left(maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  Nat.sub(maximum, Nat.add(paid_before, excess_before))

# What the sending firm must pay the victim on a linked claim: its reimbursable payments,
# up to what is left of the maximum. The excess the firm entered is not among the things
# this is given: no new excess is taken.
def linked_to_victim(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  required(True{}, maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

def linked_over_maximum(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  above_maximum(maximum_left(maximum, paid_before, excess_before), value(reported, payments))

# What each receiving firm owes on a linked claim. The sending firm has no choice about
# the excess, so nothing is deducted for it: what is shared is what is paid.
def linked_firms_owe(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> +List<Nat>:
  owed(True{}, maximum_left(maximum, paid_before, excess_before), 0n, sent(reported, payments))

def linked_firms_owe_in_all(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  total(linked_firms_owe(reported, payments, maximum, paid_before, excess_before))

def linked_sending_firm_bears(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  borne(True{}, maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

# What the victim has been paid across the linked claims, this one included.
def paid_across(reported: D.Date, payments: +List<Payment>, maximum: Nat, +paid_before: Nat, excess_before: Nat) -> Nat:
  Nat.add(paid_before, linked_to_victim(reported, payments, maximum, paid_before, excess_before))

# An excess was entered on a claim that is linked to an earlier one.
def excess_on_a_linked_claim(linked: Bool, chosen: Nat) -> Bool:
  Bool.and(linked, Nat.is_lt(0n, chosen))

# Rule 4.15(i) again, for the answer: the warning that the excess entered is more than the
# maximum claim excess. It is not given on a linked claim, where no excess at all is open
# to the firm (rule 4.4) and the warning above is given.
def excess_over_the_limit_on(linked: Bool, barred: Bool, maximum_excess: Nat, chosen: Nat) -> Bool:
  match linked:
    case True{}:
      False{}
    case False{}:
      excess_over_the_limit(barred, maximum_excess, chosen)

# The part of the excess entered on a linked claim that the rules allow, and the part
# they do not: none of it, and all of it.
def linked_excess_allowed(chosen: Nat) -> Nat:
  excess_allowed(True{}, 0n, chosen)

def linked_excess_refused(+chosen: Nat) -> Nat:
  excess_refused(True{}, 0n, chosen)

# The excess taken on a linked claim.
def linked_excess_taken(reported: D.Date, payments: +List<Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
  excess_off(True{}, maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))

# The figures given for the earlier linked claims are themselves beyond the one maximum,
# or beyond the maximum excess.
def earlier_claims_over_the_maximum(maximum: Nat, paid_before: Nat, excess_before: Nat) -> Bool:
  Nat.is_lt(maximum, Nat.add(paid_before, excess_before))

def earlier_excess_over_the_limit(maximum_excess: Nat, excess_before: Nat) -> Bool:
  Nat.is_lt(maximum_excess, excess_before)

# Money recovered, section 6
# --------------------------

# `paid` says that the sending firm has paid the victim and the receiving firm has paid
# its contribution (rule 6.3). Before the victim is paid, all of it goes back to the
# victim through the sending firm (rule 6.2). `required` is what the sending firm had to
# pay the victim and `contribution` what the receiving firm had to pay towards it.

# To the receiving firm: half of what is recovered, up to the contribution it paid.
def returned_to_receiving(paid: Bool, recovered: Nat, contribution: Nat) -> Nat:
  match paid:
    case False{}:
      0n
    case True{}:
      Nat.min(Nat.div(recovered, 2n), contribution)

# To the sending firm: the rest, up to what it bore, which is what it paid the victim
# less the contribution.
def returned_to_sending(+paid: Bool, +recovered: Nat, required: Nat, +contribution: Nat) -> Nat:
  match paid:
    case False{}:
      0n
    case True{}:
      Nat.min(Nat.sub(recovered, returned_to_receiving(True{}, recovered, contribution)), Nat.sub(required, contribution))

# To the victim: whatever is left.
def returned_to_victim(+paid: Bool, +recovered: Nat, required: Nat, +contribution: Nat) -> Nat:
  Nat.sub(Nat.sub(recovered, returned_to_receiving(paid, recovered, contribution)), returned_to_sending(paid, recovered, required, contribution))
