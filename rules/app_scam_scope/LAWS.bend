# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# sources, is in README.md.
#
# The fixed numbers are written out here, not borrowed from the model: ten persons as 10n,
# two million euros as two whole millions (2n), one million pounds as one whole million
# (1n), and 7 October 2024 as the year 2024n, the month 10n and the day 7n. Which reason
# code each failure gives is written out too, beside each code.

import Base
import ./MODEL.bend as M
import ../../base/DATE.bend as D

# What the claims talk about
# --------------------------

# Each reason code of an answer, by its number in metric 2.3 of the CDRS.
def code_i(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      i

def code_ii(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      ii

def code_iii(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      iii

def code_iv(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      iv

def code_v(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      v

def code_vi(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      vi

def code_vii(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      vii

def code_viii(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      viii

def code_ix(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      ix

def code_x(c: M.Codes) -> Bool:
  match c:
    case M.Codes{i, ii, iii, iv, v, vi, vii, viii, ix, x}:
      x

# No code at all.
def none_given() -> M.Codes:
  M.Codes{False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}}

# No ground found.
def no_ground() -> M.Grounds:
  M.Grounds{False{}, False{}, False{}, False{}, False{}, False{}}

# One list of payments followed by another.
def followed(before: +List<M.Payment>, rest: +List<M.Payment>) -> +List<M.Payment>:
  match before:
    case Nil{}:
      rest
    case p <> more:
      p <> followed(more, rest)

# Is some payment of the list in scope? Is some payment reimbursable? Each asked of the
# payments one by one.
def in_scope_somewhere(+consumer: Bool, payments: +List<M.Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(M.in_scope(consumer, p), in_scope_somewhere(consumer, rest))

def reimbursable_somewhere(+consumer: Bool, +assessed: Bool, payments: +List<M.Payment>) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      Bool.or(M.reimbursable(consumer, assessed, p), reimbursable_somewhere(consumer, assessed, rest))

# Any relisting of the payments of a claim: take the payment at the place `pick` names out
# of those left, put it next, and go on.
def taken_payment(rest: +List<M.Payment>, pick: Nat, p: M.Payment) -> M.Payment:
  match rest:
    case Nil{}:
      p
    case r <> more:
      match pick:
        case 0n:
          p
        case 1n+q:
          taken_payment(more, q, r)

def left_payments(rest: +List<M.Payment>, pick: Nat, p: M.Payment) -> +List<M.Payment>:
  match rest:
    case Nil{}:
      Nil{}
    case r <> more:
      match pick:
        case 0n:
          r <> more
        case 1n+q:
          p <> left_payments(more, q, r)

def relisted(picks: +List<Nat>, payments: +List<M.Payment>) -> +List<M.Payment>:
  match picks:
    case Nil{}:
      payments
    case +pick <> later:
      match payments:
        case Nil{}:
          Nil{}
        case +p <> +rest:
          taken_payment(rest, pick, p) <> relisted(later, left_payments(rest, pick, p))

# Money and the limits
# --------------------

# "does not exceed €2 million": less than two whole millions does not exceed it, whatever
# is left over ...
law under_two_whole_millions_does_not_exceed_2_million:
  for +whole: Nat
  for +left_over: Nat
  for h: {Nat.is_lt(whole, 2n) == True{} : Bool}
  {M.not_over_2_million(M.Millions{whole, left_over}) == True{} : Bool}

# ... nor does exactly €2,000,000.00 ...
law exactly_2_million_does_not_exceed_2_million:
  {M.not_over_2_million(M.Millions{2n, 0n}) == True{} : Bool}

# ... but €2,000,000.01, or anything more within the third million, does ...
law a_cent_over_2_million_exceeds_2_million:
  for +left_over: Nat
  {M.not_over_2_million(M.Millions{2n, 1n+left_over}) == False{} : Bool}

# ... and so does three million or more.
law three_million_or_more_exceeds_2_million:
  for +more: Nat
  for +left_over: Nat
  {M.not_over_2_million(M.Millions{Nat.add(3n, more), left_over}) == False{} : Bool}

# "less than £1 million": anything short of one whole million is less ...
law under_a_whole_million_is_less_than_1_million:
  for +left_over: Nat
  {M.under_1_million(M.Millions{0n, left_over}) == True{} : Bool}

# ... and exactly £1,000,000.00, or more, is not.
law a_million_or_more_is_not_less_than_1_million:
  for +more: Nat
  for +left_over: Nat
  {M.under_1_million(M.Millions{1n+more, left_over}) == False{} : Bool}

# The payer
# ---------

# "Consumer, for the purposes of this direction, refers to service users of PSPs": a payer
# who is not a service user is not a Consumer, whatever else is said of them.
law a_payer_who_is_not_a_service_user_is_not_a_consumer:
  for +individual: Bool
  for +enterprise: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +charity: Bool
  for +income: M.Millions
  {M.consumer(M.Payer{False{}, individual, enterprise, persons, turnover, balance_sheet, charity, income}) == False{} : Bool}

# The claims below are of a payer who is a service user. "individuals": an individual is a
# Consumer, whatever else is said of them.
law an_individual_is_a_consumer:
  for +enterprise: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +charity: Bool
  for +income: M.Millions
  {M.consumer(M.Payer{True{}, True{}, enterprise, persons, turnover, balance_sheet, charity, income}) == True{} : Bool}

# "microenterprises (an enterprise that employs fewer than ten persons and that has either
# an annual turnover or annual balance sheet total that does not exceed €2 million)": an
# enterprise of fewer than ten whose turnover does not exceed €2 million is one, whatever
# its balance sheet ...
law fewer_than_ten_with_turnover_within_2_million_is_a_consumer:
  for +individual: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +charity: Bool
  for +income: M.Millions
  for few: {Nat.is_lt(persons, 10n) == True{} : Bool}
  for within: {M.not_over_2_million(turnover) == True{} : Bool}
  {M.consumer(M.Payer{True{}, individual, True{}, persons, turnover, balance_sheet, charity, income}) == True{} : Bool}

# ... and so is one whose balance sheet does not exceed it, whatever its turnover ...
law fewer_than_ten_with_balance_sheet_within_2_million_is_a_consumer:
  for +individual: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +charity: Bool
  for +income: M.Millions
  for few: {Nat.is_lt(persons, 10n) == True{} : Bool}
  for within: {M.not_over_2_million(balance_sheet) == True{} : Bool}
  {M.consumer(M.Payer{True{}, individual, True{}, persons, turnover, balance_sheet, charity, income}) == True{} : Bool}

# ... but an enterprise of ten or more is not a Consumer as an enterprise, whatever its
# figures ...
law an_enterprise_of_ten_or_more_is_not_a_consumer:
  for +more: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +income: M.Millions
  {M.consumer(M.Payer{True{}, False{}, True{}, Nat.add(10n, more), turnover, balance_sheet, False{}, income}) == False{} : Bool}

# ... nor one whose turnover and balance sheet both exceed €2 million, however few it
# employs.
law an_enterprise_over_2_million_on_both_figures_is_not_a_consumer:
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +income: M.Millions
  for over: {M.not_over_2_million(turnover) == False{} : Bool}
  for also_over: {M.not_over_2_million(balance_sheet) == False{} : Bool}
  {M.consumer(M.Payer{True{}, False{}, True{}, persons, turnover, balance_sheet, False{}, income}) == False{} : Bool}

# "charities (a body whose annual income is less than £1 million per year": a charity with
# less than one whole million of income is a Consumer, whatever else ...
law a_charity_under_1_million_is_a_consumer:
  for +individual: Bool
  for +enterprise: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +left_over: Nat
  {M.consumer(M.Payer{True{}, individual, enterprise, persons, turnover, balance_sheet, True{}, M.Millions{0n, left_over}}) == True{} : Bool}

# ... and one with £1 million or more is not a Consumer as a charity.
law a_charity_of_1_million_or_more_is_not_a_consumer:
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +more: Nat
  for +left_over: Nat
  {M.consumer(M.Payer{True{}, False{}, False{}, persons, turnover, balance_sheet, True{}, M.Millions{1n+more, left_over}}) == False{} : Bool}

# A payer that is both an enterprise and a charity, failing both tests, is not a Consumer:
# ten or more persons, or over €2 million on both figures, and an income of £1 million or
# more.
law an_enterprise_of_ten_or_more_and_a_charity_of_1_million_or_more_is_not_a_consumer:
  for more: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for more_income: Nat
  for left_over: Nat
  {M.consumer(M.Payer{True{}, False{}, True{}, Nat.add(10n, more), turnover, balance_sheet, True{}, M.Millions{1n+more_income, left_over}}) == False{} : Bool}

law an_enterprise_over_2_million_on_both_figures_and_a_charity_of_1_million_or_more_is_not_a_consumer:
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for more_income: Nat
  for left_over: Nat
  for over: {M.not_over_2_million(turnover) == False{} : Bool}
  for also_over: {M.not_over_2_million(balance_sheet) == False{} : Bool}
  {M.consumer(M.Payer{True{}, False{}, True{}, persons, turnover, balance_sheet, True{}, M.Millions{1n+more_income, left_over}}) == False{} : Bool}
# A payer who is none of the three is not a Consumer, whatever figures are given.
law a_payer_who_is_none_of_the_three_is_not_a_consumer:
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +income: M.Millions
  {M.consumer(M.Payer{True{}, False{}, False{}, persons, turnover, balance_sheet, False{}, income}) == False{} : Bool}

# Figures for an enterprise the payer is not are not looked at ...
law the_figures_of_an_enterprise_the_payer_is_not_count_for_nothing:
  for +individual: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +other_persons: Nat
  for +other_turnover: M.Millions
  for +other_balance_sheet: M.Millions
  for +charity: Bool
  for +income: M.Millions
  {M.consumer(M.Payer{True{}, individual, False{}, persons, turnover, balance_sheet, charity, income}) == M.consumer(M.Payer{True{}, individual, False{}, other_persons, other_turnover, other_balance_sheet, charity, income}) : Bool}

# ... nor the income of a charity the payer is not.
law the_income_of_a_charity_the_payer_is_not_counts_for_nothing:
  for +individual: Bool
  for +enterprise: Bool
  for +persons: Nat
  for +turnover: M.Millions
  for +balance_sheet: M.Millions
  for +income: M.Millions
  for +other_income: M.Millions
  {M.consumer(M.Payer{True{}, individual, enterprise, persons, turnover, balance_sheet, False{}, income}) == M.consumer(M.Payer{True{}, individual, enterprise, persons, turnover, balance_sheet, False{}, other_income}) : Bool}

# The accounts
# ------------

# "but excludes accounts provided by credit unions, municipal banks and national savings
# banks": those three are excluded ...
law a_credit_union_is_excluded:
  {M.excluded(M.CreditUnion{}) == True{} : Bool}

law a_municipal_bank_is_excluded:
  {M.excluded(M.MunicipalBank{}) == True{} : Bool}

law a_national_savings_bank_is_excluded:
  {M.excluded(M.NationalSavingsBank{}) == True{} : Bool}

# ... and no other firm is.
law another_firm_is_not_excluded:
  {M.excluded(M.AnotherFirm{}) == False{} : Bool}

# The start, rule 3.2
# -------------------

# "The implementation date is 7 October 2024." A day in any year before 2024 is before it ...
law a_day_in_an_earlier_year_is_before_the_start:
  for +year: Nat
  for +month: Nat
  for +day: Nat
  for h: {Nat.is_lt(year, 2024n) == True{} : Bool}
  {M.before_the_start(D.Date{year, month, day}) == True{} : Bool}

# ... and so is a day in 2024 in any month before October ...
law a_day_in_2024_before_october_is_before_the_start:
  for +month: Nat
  for +day: Nat
  for h: {Nat.is_lt(month, 10n) == True{} : Bool}
  {M.before_the_start(D.Date{2024n, month, day}) == True{} : Bool}

# ... and so are the first six days of October 2024.
law a_day_in_october_2024_before_the_7th_is_before_the_start:
  for +day: Nat
  for h: {Nat.is_lt(day, 7n) == True{} : Bool}
  {M.before_the_start(D.Date{2024n, 10n, day}) == True{} : Bool}

# 7 October 2024 and every later day of that October are not before it ...
law the_7th_of_october_2024_and_after_is_not_before_the_start:
  for +days_after_the_7th: Nat
  {M.before_the_start(D.Date{2024n, 10n, Nat.add(7n, days_after_the_7th)}) == False{} : Bool}

# ... nor is any day of November or December 2024 ...
law a_day_later_in_2024_is_not_before_the_start:
  for +months_after_november: Nat
  for +day: Nat
  {M.before_the_start(D.Date{2024n, Nat.add(11n, months_after_november), day}) == False{} : Bool}

# ... nor any day of a later year.
law a_day_in_a_later_year_is_not_before_the_start:
  for +years_after_2025: Nat
  for +month: Nat
  for +day: Nat
  {M.before_the_start(D.Date{Nat.add(2025n, years_after_2025), month, day}) == False{} : Bool}

# Each payment, rule 3.10, the definition in section 10, and rule 3.2
# --------------------------------------------------------------------

# A payment with every feature, made on or after 7 October 2024, by a Consumer, is in
# scope, whatever app_scam_reimbursement found about it.
law a_payment_with_every_feature_is_in_scope:
  for +made: D.Date
  for +grounds: M.Grounds
  for started: {M.before_the_start(made) == False{} : Bool}
  {M.in_scope(True{}, M.Payment{made, True{}, True{}, True{}, True{}, M.Sending{True{}, True{}, M.AnotherFirm{}}, M.Receiving{False{}, True{}, True{}, M.AnotherFirm{}}, grounds}) == True{} : Bool}

# Each feature it lacks takes it out, whatever else is true of it. A payer who is not a
# Consumer has no payment in scope ...
law no_payment_of_a_payer_who_is_not_a_consumer_is_in_scope:
  for +payment: M.Payment
  {M.in_scope(False{}, payment) == False{} : Bool}

# ... nor is a payment made before 7 October 2024 (rule 3.2) ...
law a_payment_made_before_the_start_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  for before: {M.before_the_start(made) == True{} : Bool}
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds}) == False{} : Bool}

# ... nor one not "executed through the Faster Payments Scheme" ...
law a_payment_not_through_faster_payments_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, False{}, in_uk, authorised, scam, sending, receiving, grounds}) == False{} : Bool}

# ... nor one not "executed by that PSP in the UK" ...
law a_payment_not_executed_in_the_uk_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, False{}, authorised, scam, sending, receiving, grounds}) == False{} : Bool}

# ... nor one the payer did not authorise ...
law a_payment_not_authorised_by_the_payer_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, False{}, scam, sending, receiving, grounds}) == False{} : Bool}

# ... nor one that was not an APP scam ...
law a_payment_that_was_not_an_app_scam_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, False{}, sending, receiving, grounds}) == False{} : Bool}

# ... nor one from an account the payer does not hold as the sending firm's customer
# (rule 3.10(1)) ...
law a_payment_from_an_account_the_payer_does_not_hold_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +uk: Bool
  for +provider: M.Provider
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{False{}, uk, provider}, receiving, grounds}) == False{} : Bool}

# ... nor one from an account that is not a relevant account: not held in the UK ...
law a_payment_from_an_account_not_held_in_the_uk_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +provider: M.Provider
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, False{}, provider}, receiving, grounds}) == False{} : Bool}

# ... or provided by an excluded firm ...
law a_payment_from_an_account_of_an_excluded_firm_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +uk: Bool
  for +provider: M.Provider
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  for excluded: {M.excluded(provider) == True{} : Bool}
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, uk, provider}, receiving, grounds}) == False{} : Bool}

# ... nor one into an account the payer controls ...
law a_payment_into_an_account_the_payer_controls_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +uk: Bool
  for +user: Bool
  for +provider: M.Provider
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, M.Receiving{True{}, uk, user, provider}, grounds}) == False{} : Bool}

# ... nor one into an account that is not a relevant account: not held in the UK ...
law a_payment_into_an_account_not_held_in_the_uk_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +controlled: Bool
  for +user: Bool
  for +provider: M.Provider
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, M.Receiving{controlled, False{}, user, provider}, grounds}) == False{} : Bool}

# ... not provided to a service user ...
law a_payment_into_an_account_not_provided_to_a_service_user_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +controlled: Bool
  for +uk: Bool
  for +provider: M.Provider
  for +grounds: M.Grounds
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, M.Receiving{controlled, uk, False{}, provider}, grounds}) == False{} : Bool}

# ... or provided by an excluded firm.
law a_payment_into_an_account_of_an_excluded_firm_is_not_in_scope:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +controlled: Bool
  for +uk: Bool
  for +user: Bool
  for +provider: M.Provider
  for +grounds: M.Grounds
  for excluded: {M.excluded(provider) == True{} : Bool}
  {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, M.Receiving{controlled, uk, user, provider}, grounds}) == False{} : Bool}

# The reason codes, CDRS metric 2.3
# ---------------------------------

# For any payment, each code is given exactly when one of the failures it stands for is
# there, and never otherwise. (i) "Payments made before 7 October 2024": exactly when the
# payment was made before the start ...
law code_i_is_given_exactly_for_a_payment_before_the_start:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {code_i(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds})) == M.before_the_start(made) : Bool}

# ... (ii) "Payments made for unlawful purposes": exactly for the ground unlawful_purpose ...
law code_ii_is_given_exactly_for_an_unlawful_purpose:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {code_ii(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}})) == unlawful : Bool}

# ... (iii) "Payments which take place across other payment systems (Non-FPS payments)":
# exactly for a payment not through Faster Payments ...
law code_iii_is_given_exactly_for_a_payment_not_through_faster_payments:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {code_iii(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds})) == Bool.not(fps) : Bool}

# ... (iv) "International payments": exactly for a payment not executed in the UK, or from
# or into an account not held in the UK ...
law code_iv_is_given_exactly_for_a_payment_outside_the_uk:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {code_iv(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.or(Bool.not(in_uk), Bool.or(Bool.not(s_uk), Bool.not(r_uk))) : Bool}

# ... (v) "Civil disputes": exactly for the ground private_civil_dispute ...
law code_v_is_given_exactly_for_a_private_civil_dispute:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {code_v(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}})) == dispute : Bool}

# ... (vi) "Claimant does not meet the definition of a consumer": exactly for a payer who
# is not a Consumer ...
law code_vi_is_given_exactly_for_a_payer_who_is_not_a_consumer:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +grounds: M.Grounds
  {code_vi(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, grounds})) == Bool.not(consumer) : Bool}

# ... (vii) "Payments do not meet the definition of an APP scam": exactly for a payment
# the payer did not authorise, one that was not an APP scam, one from an account the payer
# does not hold, one into an account the payer controls, or one from or to an account that
# is not a relevant account because of who provided it or to whom. The definition is of
# transferring funds "from the consumer's relevant account to a relevant account not
# controlled by the consumer" ...
law code_vii_is_given_exactly_for_a_payment_that_is_not_an_app_scam:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {code_vii(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.or(Bool.not(authorised), Bool.or(Bool.not(scam), Bool.or(Bool.not(holder), Bool.or(M.excluded(s_provider), Bool.or(controlled, Bool.or(Bool.not(r_user), M.excluded(r_provider))))))) : Bool}

# ... (viii) "Consumer standard of caution": exactly for the ground
# consumer_standard_of_caution ...
law code_viii_is_given_exactly_for_the_consumer_standard_of_caution:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {code_viii(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}})) == caution : Bool}

# ... (ix) "Time limit for FPS APP scam claims (13 months)": exactly for the ground
# reported_late ...
law code_ix_is_given_exactly_for_a_late_report:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {code_ix(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}})) == late : Bool}

# ... and (x) "First-party fraud": exactly for the grounds party_to_the_fraud and
# claiming_dishonestly.
law code_x_is_given_exactly_for_party_to_the_fraud_or_claiming_dishonestly:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  {code_x(M.codes(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}})) == Bool.or(party, dishonest) : Bool}

# Each test of scope, by its place
# ---------------------------------

# The answer names the tests a payment failed, in the order of M.Tests. Each test below is
# read from its place in that order, and is failed exactly when the fact it names fails.
# (The names the answer prints are the field names of M.Tests; the proofs fix what is at
# each place, and a test holds the names to these places.)

def payer_not_a_consumer(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t1

def made_before_7_october_2024(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t2

def not_through_faster_payments(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t3

def not_executed_in_the_uk(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t4

def not_authorised_by_the_payer(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t5

def not_an_app_scam(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t6

def sending_account_not_held_by_the_payer(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t7

def sending_account_not_held_in_the_uk(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t8

def sending_account_provided_by_an_excluded_firm(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t9

def receiving_account_controlled_by_the_payer(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t10

def receiving_account_not_held_in_the_uk(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t11

def receiving_account_not_provided_to_a_service_user(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t12

def receiving_account_provided_by_an_excluded_firm(t: M.Tests) -> Bool:
  match t:
    case M.Tests{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13}:
      t13

# payer_not_a_consumer: exactly when the payer is not a Consumer.
law the_test_payer_not_a_consumer_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {payer_not_a_consumer(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(consumer) : Bool}

# made_before_7_october_2024: exactly when the payment was made before 7 October 2024.
law the_test_made_before_7_october_2024_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {made_before_7_october_2024(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == M.before_the_start(made) : Bool}

# not_through_faster_payments: exactly when it did not go through Faster Payments.
law the_test_not_through_faster_payments_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {not_through_faster_payments(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(fps) : Bool}

# not_executed_in_the_uk: exactly when it was not executed in the UK.
law the_test_not_executed_in_the_uk_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {not_executed_in_the_uk(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(in_uk) : Bool}

# not_authorised_by_the_payer: exactly when the payer did not authorise it.
law the_test_not_authorised_by_the_payer_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {not_authorised_by_the_payer(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(authorised) : Bool}

# not_an_app_scam: exactly when it was not an APP scam.
law the_test_not_an_app_scam_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {not_an_app_scam(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(scam) : Bool}

# sending_account_not_held_by_the_payer: exactly when the payer does not hold the account paid from.
law the_test_sending_account_not_held_by_the_payer_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {sending_account_not_held_by_the_payer(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(holder) : Bool}

# sending_account_not_held_in_the_uk: exactly when the account paid from is not held in the UK.
law the_test_sending_account_not_held_in_the_uk_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {sending_account_not_held_in_the_uk(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(s_uk) : Bool}

# sending_account_provided_by_an_excluded_firm: exactly when the account paid from is provided by an excluded firm.
law the_test_sending_account_provided_by_an_excluded_firm_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {sending_account_provided_by_an_excluded_firm(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == M.excluded(s_provider) : Bool}

# receiving_account_controlled_by_the_payer: exactly when the payer controls the account paid into.
law the_test_receiving_account_controlled_by_the_payer_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {receiving_account_controlled_by_the_payer(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == controlled : Bool}

# receiving_account_not_held_in_the_uk: exactly when the account paid into is not held in the UK.
law the_test_receiving_account_not_held_in_the_uk_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {receiving_account_not_held_in_the_uk(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(r_uk) : Bool}

# receiving_account_not_provided_to_a_service_user: exactly when the account paid into is not provided to a service user.
law the_test_receiving_account_not_provided_to_a_service_user_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {receiving_account_not_provided_to_a_service_user(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == Bool.not(r_user) : Bool}

# receiving_account_provided_by_an_excluded_firm: exactly when the account paid into is provided by an excluded firm.
law the_test_receiving_account_provided_by_an_excluded_firm_is_its_fact:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +holder: Bool
  for +s_uk: Bool
  for +s_provider: M.Provider
  for +controlled: Bool
  for +r_uk: Bool
  for +r_user: Bool
  for +r_provider: M.Provider
  for +grounds: M.Grounds
  {receiving_account_provided_by_an_excluded_firm(M.tests(consumer, M.Payment{made, fps, in_uk, authorised, scam, M.Sending{holder, s_uk, s_provider}, M.Receiving{controlled, r_uk, r_user, r_provider}, grounds})) == M.excluded(r_provider) : Bool}

# Whether a payment is reimbursable
# ---------------------------------

# A payment is not reimbursable until its grounds have been given ...
law no_payment_is_reimbursable_before_it_is_assessed:
  for +consumer: Bool
  for +payment: M.Payment
  {M.reimbursable(consumer, False{}, payment) == False{} : Bool}

# ... and a payment outside scope never is ...
law a_payment_outside_scope_is_never_reimbursable:
  for +consumer: Bool
  for +assessed: Bool
  for +payment: M.Payment
  for outside: {M.in_scope(consumer, payment) == False{} : Bool}
  {M.reimbursable(consumer, assessed, payment) == False{} : Bool}

# ... nor one refused on any ground ...
law a_payment_refused_on_a_ground_is_not_reimbursable:
  for +consumer: Bool
  for +assessed: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for +caution: Bool
  for +party: Bool
  for +dishonest: Bool
  for +dispute: Bool
  for +unlawful: Bool
  for +late: Bool
  for refused: {Bool.or(caution, Bool.or(party, Bool.or(dishonest, Bool.or(dispute, Bool.or(unlawful, late))))) == True{} : Bool}
  {M.reimbursable(consumer, assessed, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, M.Grounds{caution, party, dishonest, dispute, unlawful, late}}) == False{} : Bool}

# ... but a payment in scope, once assessed with no ground found, is.
law a_payment_in_scope_with_no_ground_is_reimbursable:
  for +consumer: Bool
  for +made: D.Date
  for +fps: Bool
  for +in_uk: Bool
  for +authorised: Bool
  for +scam: Bool
  for +sending: M.Sending
  for +receiving: M.Receiving
  for inside: {M.in_scope(consumer, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, no_ground()}) == True{} : Bool}
  {M.reimbursable(consumer, True{}, M.Payment{made, fps, in_uk, authorised, scam, sending, receiving, no_ground()}) == True{} : Bool}

# The claim
# ---------

# A claim with no payment in scope is answered as that, and rejected with every code of
# its payments ...
law a_claim_with_no_payment_in_scope_is_rejected_as_such:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  for none: {in_scope_somewhere(consumer, payments) == False{} : Bool}
  {M.outcome(consumer, assessed, payments) == M.NoPaymentInScope{} : M.Outcome}

law its_codes_are_every_code_of_its_payments:
  for +consumer: Bool
  for +assessed: Bool
  for +payments: +List<M.Payment>
  for none: {in_scope_somewhere(consumer, payments) == False{} : Bool}
  {M.claim_codes(consumer, assessed, payments) == M.every_code(consumer, payments) : M.Codes}

# ... a claim with a payment in scope, whose grounds have not been given, goes on to be
# assessed, with no code ...
law a_claim_with_a_payment_in_scope_goes_on_to_be_assessed:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {in_scope_somewhere(consumer, payments) == True{} : Bool}
  {M.outcome(consumer, False{}, payments) == M.InScope{} : M.Outcome}

law a_claim_going_on_to_be_assessed_has_no_code:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {in_scope_somewhere(consumer, payments) == True{} : Bool}
  {M.claim_codes(consumer, False{}, payments) == none_given() : M.Codes}

# ... once assessed, a claim with a reimbursable payment is not rejected, and has no code ...
law an_assessed_claim_with_a_reimbursable_payment_includes_one:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {reimbursable_somewhere(consumer, True{}, payments) == True{} : Bool}
  {M.outcome(consumer, True{}, payments) == M.IncludesReimbursable{} : M.Outcome}

law a_claim_with_a_reimbursable_payment_has_no_code:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {reimbursable_somewhere(consumer, True{}, payments) == True{} : Bool}
  {M.claim_codes(consumer, True{}, payments) == none_given() : M.Codes}

# ... and an assessed claim with a payment in scope but none reimbursable is rejected,
# with every code of its payments.
law an_assessed_claim_with_nothing_reimbursable_is_rejected:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {in_scope_somewhere(consumer, payments) == True{} : Bool}
  for none: {reimbursable_somewhere(consumer, True{}, payments) == False{} : Bool}
  {M.outcome(consumer, True{}, payments) == M.Rejected{} : M.Outcome}

law a_rejected_claim_has_every_code_of_its_payments:
  for +consumer: Bool
  for +payments: +List<M.Payment>
  for some: {in_scope_somewhere(consumer, payments) == True{} : Bool}
  for none: {reimbursable_somewhere(consumer, True{}, payments) == False{} : Bool}
  {M.claim_codes(consumer, True{}, payments) == M.every_code(consumer, payments) : M.Codes}

# The same two, with the payment named at its place in the claim, so that they do not rest
# on in_scope_somewhere or reimbursable_somewhere: a payment in scope anywhere in a claim
# sends it on to be assessed, and once assessed a reimbursable payment anywhere in it means
# it includes one.
law a_claim_with_a_payment_in_scope_at_any_place_goes_on_to_be_assessed:
  for +consumer: Bool
  for +before: +List<M.Payment>
  for +payment: M.Payment
  for +after: +List<M.Payment>
  for h: {M.in_scope(consumer, payment) == True{} : Bool}
  {M.outcome(consumer, False{}, followed(before, payment <> after)) == M.InScope{} : M.Outcome}

law an_assessed_claim_with_a_reimbursable_payment_at_any_place_includes_one:
  for +consumer: Bool
  for +before: +List<M.Payment>
  for +payment: M.Payment
  for +after: +List<M.Payment>
  for h: {M.reimbursable(consumer, True{}, payment) == True{} : Bool}
  {M.outcome(consumer, True{}, followed(before, payment <> after)) == M.IncludesReimbursable{} : M.Outcome}

# Codes put together: each code is given by the two together exactly when either gives it.
law code_i_of_two_together_is_code_i_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_i(M.both(a, b)) == Bool.or(code_i(a), code_i(b)) : Bool}

law code_ii_of_two_together_is_code_ii_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_ii(M.both(a, b)) == Bool.or(code_ii(a), code_ii(b)) : Bool}

law code_iii_of_two_together_is_code_iii_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_iii(M.both(a, b)) == Bool.or(code_iii(a), code_iii(b)) : Bool}

law code_iv_of_two_together_is_code_iv_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_iv(M.both(a, b)) == Bool.or(code_iv(a), code_iv(b)) : Bool}

law code_v_of_two_together_is_code_v_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_v(M.both(a, b)) == Bool.or(code_v(a), code_v(b)) : Bool}

law code_vi_of_two_together_is_code_vi_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_vi(M.both(a, b)) == Bool.or(code_vi(a), code_vi(b)) : Bool}

law code_vii_of_two_together_is_code_vii_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_vii(M.both(a, b)) == Bool.or(code_vii(a), code_vii(b)) : Bool}

law code_viii_of_two_together_is_code_viii_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_viii(M.both(a, b)) == Bool.or(code_viii(a), code_viii(b)) : Bool}

law code_ix_of_two_together_is_code_ix_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_ix(M.both(a, b)) == Bool.or(code_ix(a), code_ix(b)) : Bool}

law code_x_of_two_together_is_code_x_of_either:
  for +a: M.Codes
  for +b: M.Codes
  {code_x(M.both(a, b)) == Bool.or(code_x(a), code_x(b)) : Bool}

# The codes collected from a claim's payments, which a claim with no payment in scope and a
# rejected claim carry: none from no payments, and each payment adds its own codes,
# wherever it is listed, and no others.
law a_claim_with_no_payments_has_no_code:
  for +consumer: Bool
  {M.every_code(consumer, Nil{}) == none_given() : M.Codes}

law each_payment_adds_its_own_codes_wherever_it_is_listed:
  for +consumer: Bool
  for +before: +List<M.Payment>
  for +payment: M.Payment
  for +after: +List<M.Payment>
  {M.every_code(consumer, followed(before, payment <> after)) == M.both(M.codes(consumer, payment), M.every_code(consumer, followed(before, after))) : M.Codes}

# A payer who is not a Consumer: a claim with any payments has none in scope, and is
# rejected with code (vi).
law a_claim_by_a_payer_who_is_not_a_consumer_has_no_payment_in_scope:
  for +assessed: Bool
  for +payment: M.Payment
  for +rest: +List<M.Payment>
  {M.outcome(False{}, assessed, payment <> rest) == M.NoPaymentInScope{} : M.Outcome}

law and_is_rejected_with_code_vi:
  for +assessed: Bool
  for +payment: M.Payment
  for +rest: +List<M.Payment>
  {code_vi(M.claim_codes(False{}, assessed, payment <> rest)) == True{} : Bool}

# However the payments are listed, the claim's outcome and its codes are the same.
law however_the_payments_are_listed_the_outcome_is_the_same:
  for +consumer: Bool
  for +assessed: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.outcome(consumer, assessed, relisted(picks, payments)) == M.outcome(consumer, assessed, payments) : M.Outcome}

law however_the_payments_are_listed_the_codes_are_the_same:
  for +consumer: Bool
  for +assessed: Bool
  for +picks: +List<Nat>
  for +payments: +List<M.Payment>
  {M.claim_codes(consumer, assessed, relisted(picks, payments)) == M.claim_codes(consumer, assessed, payments) : M.Codes}

# Particular claims
# -----------------

# The facts of the particular claims below. A payment by a Consumer, on the day given,
# with every feature but those named.
def bank() -> M.Sending:
  M.Sending{True{}, True{}, M.AnotherFirm{}}

def fraudster() -> M.Receiving:
  M.Receiving{False{}, True{}, True{}, M.AnotherFirm{}}

def scam(made: D.Date, receiving: M.Receiving, grounds: M.Grounds) -> M.Payment:
  M.Payment{made, True{}, True{}, True{}, True{}, bank(), receiving, grounds}

def late() -> M.Grounds:
  M.Grounds{False{}, False{}, False{}, False{}, False{}, True{}}

# Codes (vii) and (ix), and no other.
def vii_and_ix() -> M.Codes:
  M.Codes{False{}, False{}, False{}, False{}, False{}, False{}, True{}, False{}, True{}, False{}}

def vii_only() -> M.Codes:
  M.Codes{False{}, False{}, False{}, False{}, False{}, False{}, True{}, False{}, False{}, False{}}

def iv_only() -> M.Codes:
  M.Codes{False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}}

# A scam in two steps: on 3 March 2025 the payer moves money to their own account at
# another firm, and on 4 March 2025 pays it on from there to the fraudster. The claim to
# the first firm has nothing in scope ...
law a_payment_to_the_payers_own_account_has_nothing_in_scope:
  {M.outcome(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{True{}, True{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == M.NoPaymentInScope{} : M.Outcome}

# ... and is rejected with code (vii) ...
law a_payment_to_the_payers_own_account_is_rejected_with_code_vii:
  {M.claim_codes(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{True{}, True{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == vii_only() : M.Codes}

# ... and the claim to the second firm goes on to be assessed.
law the_payment_on_from_it_goes_on_to_be_assessed:
  {M.outcome(True{}, False{}, scam(D.Date{2025n, 3n, 4n}, fraudster(), no_ground()) <> Nil{}) == M.InScope{} : M.Outcome}

# A Faster Payment into an account held in Jersey, which is not in the UK: nothing in
# scope ...
law a_payment_into_an_account_held_in_jersey_has_nothing_in_scope:
  {M.outcome(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{False{}, False{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == M.NoPaymentInScope{} : M.Outcome}

# ... and code (iv).
law a_payment_into_an_account_held_in_jersey_is_rejected_with_code_iv:
  {M.claim_codes(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{False{}, False{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == iv_only() : M.Codes}

# A Faster Payment into an account at a credit union: nothing in scope ...
law a_payment_into_a_credit_union_account_has_nothing_in_scope:
  {M.outcome(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{False{}, True{}, True{}, M.CreditUnion{}}, no_ground()) <> Nil{}) == M.NoPaymentInScope{} : M.Outcome}

# ... and code (vii), as an account that is not a relevant account.
law a_payment_into_a_credit_union_account_is_rejected_with_code_vii:
  {M.claim_codes(True{}, False{}, scam(D.Date{2025n, 3n, 3n}, M.Receiving{False{}, True{}, True{}, M.CreditUnion{}}, no_ground()) <> Nil{}) == vii_only() : M.Codes}

# A payment on 6 October 2024 and one on 7 October 2024: the first is out, the second in.
law of_payments_on_6_and_7_october_2024_only_the_second_is_in_scope:
  {Bool.and(Bool.not(M.in_scope(True{}, scam(D.Date{2024n, 10n, 6n}, fraudster(), no_ground()))), M.in_scope(True{}, scam(D.Date{2024n, 10n, 7n}, fraudster(), no_ground()))) == True{} : Bool}

# A payment to the fraudster on 10 November 2024 and one to the payer's own account on
# 1 December 2025. Only the first is passed on; reported on 1 February 2026, it is more
# than 13 months after it, and app_scam_reimbursement finds it late. The claim is
# rejected ...
law a_claim_reported_late_with_a_payment_to_the_payers_own_account_is_rejected:
  {M.outcome(True{}, True{}, scam(D.Date{2024n, 11n, 10n}, fraudster(), late()) <> scam(D.Date{2025n, 12n, 1n}, M.Receiving{True{}, True{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == M.Rejected{} : M.Outcome}

# ... with codes (vii) and (ix).
law a_claim_reported_late_with_a_payment_to_the_payers_own_account_is_rejected_with_codes_vii_and_ix:
  {M.claim_codes(True{}, True{}, scam(D.Date{2024n, 11n, 10n}, fraudster(), late()) <> scam(D.Date{2025n, 12n, 1n}, M.Receiving{True{}, True{}, True{}, M.AnotherFirm{}}, no_ground()) <> Nil{}) == vii_and_ix() : M.Codes}
