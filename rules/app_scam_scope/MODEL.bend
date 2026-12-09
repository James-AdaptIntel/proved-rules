# Faster Payments: is an authorised push payment (APP) scam claim within the reimbursement
# requirement at all? For each payment, is it in scope; for the claim, is it rejected or
# does it go on to be assessed; and which reason codes of the regulator's reporting
# standard match what was refused.
#
# The Faster Payments reimbursement rules (Pay.UK, Schedule 4, version 4.0, 1 May 2026;
# `rule` below), Specific Direction 20 (July 2024; `SD20`) and the Compliance Data
# Reporting Standard (October 2024; `CDRS`). README.md quotes the wording beside each part,
# says which reading is taken and lists what is left out. This is not advice about anyone's
# claim.
#
# Every fact about the payer, the accounts and the payments is given to the rule: whether
# a payment was an APP scam at all is a judgement for the sending firm, and so is where an
# account is held. The grounds on which rule 3.11 refuses a payment in scope are given too,
# as app_scam_reimbursement returned them: this rule does not work them out again.

import Base

# Dates
# -----

type Date is Data:
  Date{year: Nat, month: Nat, day: Nat}

# Rule 3.2: "The implementation date is 7 October 2024." Was this day before it? An
# earlier year, or 2024 and an earlier month, or October 2024 and a day before the 7th.
def before_the_start(made: Date) -> Bool:
  match made:
    case Date{+year, +month, day}:
      Bool.or(Nat.is_lt(year, 2024n), Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n), Bool.and(Nat.is_eq(month, 10n), Nat.is_lt(day, 7n)))))

# The payer, SD20's definition of a consumer
# ------------------------------------------

# A sum of money as whole millions (of euros or of pounds) and what is left over, in cents
# or pence. The wrapper splits the sum it is given; the proof checker then never has to
# write out a number as large as two million euros in cents.
type Millions is Data:
  Millions{whole: Nat, left_over: Nat}

# "does not exceed €2 million": fewer than two whole millions, or two and nothing over.
def not_over_2_million(sum: Millions) -> Bool:
  match sum:
    case Millions{+whole, +left_over}:
      Bool.or(Nat.is_lt(whole, 2n), Bool.and(Nat.is_eq(whole, 2n), Nat.is_eq(left_over, 0n)))

# "less than £1 million": not one whole million.
def under_1_million(sum: Millions) -> Bool:
  match sum:
    case Millions{+whole, left_over}:
      Nat.is_eq(whole, 0n)

# The payer is the sending firm's customer who holds the account paid from. service_user:
# the payer is a service user, "a person who uses a service provided by a payment system
# and is not a participant in that payment system". individual: the payer is an
# individual. enterprise: the payer is an enterprise, with `persons` employed and its
# annual turnover and annual balance sheet total in euros. charity: the payer is "a
# charity as defined by the Charities Act 2011, Charities and Trustee Investment (Scotland)
# Act 2005 or the Charities Act (Northern Ireland) 2008", with its annual income in
# pounds. Figures for an enterprise or a charity the payer is not are not looked at.
type Payer is Data:
  Payer{service_user: Bool, individual: Bool, enterprise: Bool, persons: Nat, turnover: Millions, balance_sheet: Millions, charity: Bool, income: Millions}

# "an enterprise that employs fewer than ten persons and that has either an annual
# turnover or annual balance sheet total that does not exceed €2 million"
def microenterprise(+persons: Nat, turnover: Millions, balance_sheet: Millions) -> Bool:
  Bool.and(Nat.is_lt(persons, 10n), Bool.or(not_over_2_million(turnover), not_over_2_million(balance_sheet)))

# "Consumer, for the purposes of this direction, refers to service users of PSPs. These
# are individuals, microenterprises ... or charities (a body whose annual income is less
# than £1 million per year and is a charity". A service user, and any one of the three.
def consumer(payer: Payer) -> Bool:
  match payer:
    case Payer{service_user, individual, enterprise, persons, turnover, balance_sheet, charity, income}:
      Bool.and(service_user, Bool.or(individual, Bool.or(Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet)), Bool.and(charity, under_1_million(income)))))

# The accounts, SD20's definition of a relevant account
# -----------------------------------------------------

type Provider is Data:
  CreditUnion{}
  MunicipalBank{}
  NationalSavingsBank{}
  AnotherFirm{}

# A relevant account is "an account that is provided to a service user, is held in the UK
# and can send or receive payments using the Faster Payments Scheme, but excludes accounts
# provided by credit unions, municipal banks and national savings banks". Each part is a
# test of its own below, except two. The third: an account a payment went from or to over
# Faster Payments can send or receive payments using it, and a payment that did not go
# over Faster Payments is outside scope already. The first, of the account paid from, has
# two parts. That the account is provided to the payer, as an account with at least a
# record, for the payer, of the money passing in, out and through it (PS25/5, question
# 18), is asked with whether the payer holds it. That the one it is provided to is a
# service user is asked of the payer. Was the account provided by one of the three?
def excluded(provider: Provider) -> Bool:
  match provider:
    case CreditUnion{}:
      True{}
    case MunicipalBank{}:
      True{}
    case NationalSavingsBank{}:
      True{}
    case AnotherFirm{}:
      False{}

# The account paid from. holder: the payer is "a customer of and holds a Relevant account
# with the Sending PSP" (rule 3.10(1)).
type Sending is Data:
  Sending{holder: Bool, uk: Bool, provider: Provider}

# The account paid into. controlled: the payer can access it and make payments from it.
type Receiving is Data:
  Receiving{controlled: Bool, uk: Bool, service_user: Bool, provider: Provider}

# The payments
# ------------

# The grounds on which app_scam_reimbursement refused a payment in scope, by its names:
# consumer_standard_of_caution, party_to_the_fraud, claiming_dishonestly,
# private_civil_dispute, unlawful_purpose, reported_late. All false where it found none,
# or where it has not been asked.
type Grounds is Data:
  Grounds{caution: Bool, party: Bool, dishonest: Bool, dispute: Bool, unlawful: Bool, late: Bool}

# One payment. fps: it was executed and settled through the Faster Payments Scheme.
# in_uk: the sending firm executed it in the UK. authorised: the payer gave "their explicit
# consent" to it. scam: the sending firm takes it as part of an APP scam claim to be
# assessed: an APP scam by the definition, paid to the account in the payer's payment order
# (rule 3.10(5)), with a civil dispute, the payer's part in the fraud and a dishonest claim
# left to the grounds (reading 11).
type Payment is Data:
  Payment{made: Date, fps: Bool, in_uk: Bool, authorised: Bool, scam: Bool, sending: Sending, receiving: Receiving, grounds: Grounds}

# Which tests of scope a payment fails, each by name; true means failed. The names are the
# ones the answer uses.
type Tests is Data:
  Tests{payer_not_a_consumer: Bool, made_before_7_october_2024: Bool, not_through_faster_payments: Bool, not_executed_in_the_uk: Bool, not_authorised_by_the_payer: Bool, not_an_app_scam: Bool, sending_account_not_held_by_the_payer: Bool, sending_account_not_held_in_the_uk: Bool, sending_account_provided_by_an_excluded_firm: Bool, receiving_account_controlled_by_the_payer: Bool, receiving_account_not_held_in_the_uk: Bool, receiving_account_not_provided_to_a_service_user: Bool, receiving_account_provided_by_an_excluded_firm: Bool}

# Rule 3.10, the definition of an FPS APP scam payment in section 10, and rule 3.2, test by
# test. consumer: whether the payer is a Consumer.
def tests(consumer: Bool, payment: Payment) -> Tests:
  match payment:
    case Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}:
      match sending:
        case Sending{holder, s_uk, s_provider}:
          match receiving:
            case Receiving{controlled, r_uk, r_user, r_provider}:
              Tests{Bool.not(consumer), before_the_start(made), Bool.not(fps), Bool.not(in_uk), Bool.not(authorised), Bool.not(scam), Bool.not(holder), Bool.not(s_uk), excluded(s_provider), controlled, Bool.not(r_uk), Bool.not(r_user), excluded(r_provider)}

# Did the payment fail any test?
def any_failed(t: Tests) -> Bool:
  match t:
    case Tests{a, b, c, d, e, f, g, h, i, j, k, l, m}:
      Bool.or(a, Bool.or(b, Bool.or(c, Bool.or(d, Bool.or(e, Bool.or(f, Bool.or(g, Bool.or(h, Bool.or(i, Bool.or(j, Bool.or(k, Bool.or(l, m))))))))))))

# A payment is in scope when it fails no test.
def in_scope(consumer: Bool, payment: Payment) -> Bool:
  Bool.not(any_failed(tests(consumer, payment)))

# Did app_scam_reimbursement refuse it on any ground?
def any_ground(grounds: Grounds) -> Bool:
  match grounds:
    case Grounds{caution, party, dishonest, dispute, unlawful, late}:
      Bool.or(caution, Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, late)))))

def grounds_of(payment: Payment) -> Grounds:
  match payment:
    case Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}:
      grounds

# A payment is reimbursable when it is in scope, its grounds were given (`assessed`), and
# none was found.
def reimbursable(consumer: Bool, assessed: Bool, +payment: Payment) -> Bool:
  Bool.and(assessed, Bool.and(in_scope(consumer, payment), Bool.not(any_ground(grounds_of(payment)))))

# The reason codes, CDRS metric 2.3
# ---------------------------------

# The ten codes of metric 2.3, in its order; true means the code is given.
# (i) "Payments made before 7 October 2024"; (ii) "Payments made for unlawful purposes";
# (iii) "Payments which take place across other payment systems (Non-FPS payments)";
# (iv) "International payments"; (v) "Civil disputes"; (vi) "Claimant does not meet the
# definition of a consumer"; (vii) "Payments do not meet the definition of an APP scam";
# (viii) "Consumer standard of caution"; (ix) "Time limit for FPS APP scam claims (13
# months)"; (x) "First-party fraud".
type Codes is Data:
  Codes{i: Bool, ii: Bool, iii: Bool, iv: Bool, v: Bool, vi: Bool, vii: Bool, viii: Bool, ix: Bool, x: Bool}

def no_codes() -> Codes:
  Codes{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}

# Every code given by either.
def both(a: Codes, b: Codes) -> Codes:
  match a:
    case Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:
      match b:
        case Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:
          Codes{Bool.or(a1, b1), Bool.or(a2, b2), Bool.or(a3, b3), Bool.or(a4, b4), Bool.or(a5, b5), Bool.or(a6, b6), Bool.or(a7, b7), Bool.or(a8, b8), Bool.or(a9, b9), Bool.or(a10, b10)}

# The codes for the tests a payment failed. A payment made before the start is (i); one
# not through Faster Payments (iii); one executed outside the UK, or from or to an account
# held outside it, (iv); a payer who is not a Consumer (vi). Every other failure is a
# failure of the definition of an APP scam, of transferring funds "from the consumer's
# relevant account to a relevant account not controlled by the consumer" that the consumer
# authorised, and is (vii): a payment not authorised by the payer, not an APP scam, from an
# account the payer does not hold, into an account the payer controls, from or into an
# account provided by one of the three excluded firms, or into an account not provided to a
# service user. (That the account paid from is provided to a service user is asked of the
# payer, and gives (vi).)
def test_codes(t: Tests) -> Codes:
  match t:
    case Tests{not_consumer, before, not_fps, not_in_uk, not_authorised, not_scam, not_holder, s_not_uk, s_excluded, controlled, r_not_uk, r_not_user, r_excluded}:
      Codes{before, False{}, not_fps, Bool.or(not_in_uk, Bool.or(s_not_uk, r_not_uk)), False{}, not_consumer, Bool.or(not_authorised, Bool.or(not_scam, Bool.or(not_holder, Bool.or(s_excluded, Bool.or(controlled, Bool.or(r_not_user, r_excluded)))))), False{}, False{}, False{}}

# The codes for the grounds app_scam_reimbursement gave: an unlawful purpose (ii), a
# private civil dispute (v), the consumer standard of caution (viii), reported late (ix),
# party to the fraud or claiming dishonestly (x).
def ground_codes(grounds: Grounds) -> Codes:
  match grounds:
    case Grounds{caution, party, dishonest, dispute, unlawful, late}:
      Codes{False{}, unlawful, False{}, False{}, dispute, False{}, False{}, caution, late, Bool.or(party, dishonest)}

# A payment's codes: those of the tests it failed and of its grounds.
def codes(consumer: Bool, +payment: Payment) -> Codes:
  both(test_codes(tests(consumer, payment)), ground_codes(grounds_of(payment)))

# The claim
# ---------

# Is any payment of the claim in scope?
def any_in_scope(+consumer: Bool, payments: +List<Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(in_scope(consumer, p), any_in_scope(consumer, rest))

# Is any payment of the claim reimbursable?
def any_reimbursable(+consumer: Bool, +assessed: Bool, payments: +List<Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(reimbursable(consumer, assessed, p), any_reimbursable(consumer, assessed, rest))

# Every code of every payment of the claim.
def every_code(+consumer: Bool, payments: +List<Payment>) -> Codes:
  match payments:
    case Nil{}:
      no_codes()
    case p <> rest:
      both(codes(consumer, p), every_code(consumer, rest))

type Outcome is Data:
  NoPaymentInScope{}
  InScope{}
  Rejected{}
  IncludesReimbursable{}

# No payment in scope: rejected. Some in scope and not yet assessed: pass them on. Once
# assessed, rejected unless a payment is reimbursable: a claim is rejected when "the
# assessment has determined that the FPS APP scam claim did not include any Reimbursable
# FPS APP scam payment(s)" (the rule's definition of a claim closed).
def decide(some_in_scope: Bool, assessed: Bool, some_reimbursable: Bool) -> Outcome:
  match some_in_scope:
    case False{}:
      NoPaymentInScope{}
    case True{}:
      match assessed:
        case False{}:
          InScope{}
        case True{}:
          match some_reimbursable:
            case True{}:
              IncludesReimbursable{}
            case False{}:
              Rejected{}

def outcome(+consumer: Bool, +assessed: Bool, +payments: +List<Payment>) -> Outcome:
  decide(any_in_scope(consumer, payments), assessed, any_reimbursable(consumer, assessed, payments))

# A rejected claim's codes are every code of its payments. A claim not rejected has none.
def codes_if_rejected(outcome: Outcome, every: Codes) -> Codes:
  match outcome:
    case NoPaymentInScope{}:
      every
    case InScope{}:
      no_codes()
    case Rejected{}:
      every
    case IncludesReimbursable{}:
      no_codes()

def claim_codes(+consumer: Bool, +assessed: Bool, +payments: +List<Payment>) -> Codes:
  codes_if_rejected(outcome(consumer, assessed, payments), every_code(consumer, payments))
