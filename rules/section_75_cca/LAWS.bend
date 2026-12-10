# The claims, stated over MODEL.bend. Each is open here; PROOF.bend fills every one, and
# `bend PROOF.bend` is the gate. The plain-words reading of each, beside the wording of the
# Act, is in README.md.
#
# The Act's figures and the dates are written out here, not borrowed from the model. A sum
# is whole thousands of pounds, pounds and pence: M.Sum{0n, 100n, 0n} is £100, M.Sum{30n,
# 0n, 0n} is £30,000 and M.Sum{60n, 260n, 0n} is £60,260. A date is year, month and day.

import Base
import ./MODEL.bend as M
import ../../base/DATE.bend as D

# Dates and sums are compared in the ordinary order
# --------------------------------------------------

law a_date_in_an_earlier_year_is_before:
  for ya: Nat
  for ma: Nat
  for da: Nat
  for yb: Nat
  for mb: Nat
  for db: Nat
  for h: {Nat.is_lt(ya, yb) == True{} : Bool}
  {D.earlier(D.Date{ya, ma, da}, D.Date{yb, mb, db}) == True{} : Bool}

law a_date_in_a_later_year_is_not_before:
  for +ya: Nat
  for ma: Nat
  for da: Nat
  for +yb: Nat
  for mb: Nat
  for db: Nat
  for +h: {Nat.is_lt(yb, ya) == True{} : Bool}
  {D.earlier(D.Date{ya, ma, da}, D.Date{yb, mb, db}) == False{} : Bool}

law an_earlier_month_of_the_same_year_is_before:
  for +y: Nat
  for ma: Nat
  for da: Nat
  for mb: Nat
  for db: Nat
  for h: {Nat.is_lt(ma, mb) == True{} : Bool}
  {D.earlier(D.Date{y, ma, da}, D.Date{y, mb, db}) == True{} : Bool}

law a_later_month_of_the_same_year_is_not_before:
  for +y: Nat
  for +ma: Nat
  for da: Nat
  for +mb: Nat
  for db: Nat
  for +h: {Nat.is_lt(mb, ma) == True{} : Bool}
  {D.earlier(D.Date{y, ma, da}, D.Date{y, mb, db}) == False{} : Bool}

law an_earlier_day_of_the_same_month_is_before:
  for +y: Nat
  for +m: Nat
  for da: Nat
  for db: Nat
  for h: {Nat.is_lt(da, db) == True{} : Bool}
  {D.earlier(D.Date{y, m, da}, D.Date{y, m, db}) == True{} : Bool}

law a_later_day_of_the_same_month_is_not_before:
  for +y: Nat
  for +m: Nat
  for +da: Nat
  for +db: Nat
  for h: {Nat.is_lt(db, da) == True{} : Bool}
  {D.earlier(D.Date{y, m, da}, D.Date{y, m, db}) == False{} : Bool}

law a_date_is_not_before_itself:
  for +y: Nat
  for +m: Nat
  for +d: Nat
  {D.earlier(D.Date{y, m, d}, D.Date{y, m, d}) == False{} : Bool}

law more_thousands_is_more:
  for ta: Nat
  for pa: Nat
  for ea: Nat
  for tb: Nat
  for pb: Nat
  for eb: Nat
  for h: {Nat.is_lt(tb, ta) == True{} : Bool}
  {M.more(M.Sum{ta, pa, ea}, M.Sum{tb, pb, eb}) == True{} : Bool}

law fewer_thousands_is_not_more:
  for +ta: Nat
  for pa: Nat
  for ea: Nat
  for +tb: Nat
  for pb: Nat
  for eb: Nat
  for +h: {Nat.is_lt(ta, tb) == True{} : Bool}
  {M.more(M.Sum{ta, pa, ea}, M.Sum{tb, pb, eb}) == False{} : Bool}

law with_the_same_thousands_more_pounds_is_more:
  for +t: Nat
  for pa: Nat
  for ea: Nat
  for pb: Nat
  for eb: Nat
  for h: {Nat.is_lt(pb, pa) == True{} : Bool}
  {M.more(M.Sum{t, pa, ea}, M.Sum{t, pb, eb}) == True{} : Bool}

law with_the_same_thousands_fewer_pounds_is_not_more:
  for +t: Nat
  for +pa: Nat
  for ea: Nat
  for +pb: Nat
  for eb: Nat
  for +h: {Nat.is_lt(pa, pb) == True{} : Bool}
  {M.more(M.Sum{t, pa, ea}, M.Sum{t, pb, eb}) == False{} : Bool}

law with_the_same_pounds_more_pence_is_more:
  for +t: Nat
  for +p: Nat
  for ea: Nat
  for eb: Nat
  for h: {Nat.is_lt(eb, ea) == True{} : Bool}
  {M.more(M.Sum{t, p, ea}, M.Sum{t, p, eb}) == True{} : Bool}

law with_the_same_pounds_fewer_pence_is_not_more:
  for +t: Nat
  for +p: Nat
  for +ea: Nat
  for +eb: Nat
  for h: {Nat.is_lt(ea, eb) == True{} : Bool}
  {M.more(M.Sum{t, p, ea}, M.Sum{t, p, eb}) == False{} : Bool}

law a_sum_is_not_more_than_itself:
  for +t: Nat
  for +p: Nat
  for +e: Nat
  {M.more(M.Sum{t, p, e}, M.Sum{t, p, e}) == False{} : Bool}

# Regulations 101 and 101A: early application, from 30 April 2010 to 31 January 2011
# -----------------------------------------------------------------------------------

law nothing_is_applied_early_unless_a_condition_was_met:
  for made: D.Date
  {M.applied_early(made, False{}) == False{} : Bool}

law no_agreement_before_30_april_2010_is_applied_early:
  for +made: D.Date
  for early: Bool
  for h: {D.earlier(made, D.Date{2010n, 4n, 30n}) == True{} : Bool}
  {M.applied_early(made, early) == False{} : Bool}

law no_agreement_from_1_february_2011_is_applied_early:
  for +made: D.Date
  for early: Bool
  for h: {D.earlier(made, D.Date{2011n, 2n, 1n}) == False{} : Bool}
  {M.applied_early(made, early) == False{} : Bool}

law every_agreement_between_those_days_can_be_applied_early:
  for +made: D.Date
  for h1: {D.earlier(made, D.Date{2010n, 4n, 30n}) == False{} : Bool}
  for h2: {D.earlier(made, D.Date{2011n, 2n, 1n}) == True{} : Bool}
  {M.applied_early(made, True{}) == True{} : Bool}

# Which agreements are answered, and from when each provision applies
# -----------------------------------------------------------------

# The rule answers agreements made on or after 20 May 1985, and not the day before.
law the_rule_answers_from_20_may_1985:
  {M.answerable(D.Date{1985n, 5n, 20n}) == True{} : Bool}

law the_rule_does_not_answer_19_may_1985:
  {M.answerable(D.Date{1985n, 5n, 19n}) == False{} : Bool}

# So every agreement from that day on is answered, and none before it.
law every_agreement_from_20_may_1985_is_answered:
  for +made: D.Date
  for h: {D.earlier(made, D.Date{1985n, 5n, 20n}) == False{} : Bool}
  {M.answerable(made) == True{} : Bool}

law no_earlier_agreement_is_answered:
  for +made: D.Date
  for h: {D.earlier(made, D.Date{1985n, 5n, 20n}) == True{} : Bool}
  {M.answerable(made) == False{} : Bool}

# Every agreement made on or after 1 February 2011 is under section 75(3)(c) ...
law the_charge_card_words_reach_every_agreement_from_1_february_2011:
  for +made: D.Date
  for early: Bool
  for h: {D.earlier(made, D.Date{2011n, 2n, 1n}) == False{} : Bool}
  {M.charge_card_words_apply(made, early) == True{} : Bool}

# ... and an earlier one is not, unless the 2010 Regulations were applied to it early ...
law without_early_application_the_charge_card_words_do_not_reach_an_earlier_agreement:
  for +made: D.Date
  for h: {D.earlier(made, D.Date{2011n, 2n, 1n}) == True{} : Bool}
  {M.charge_card_words_apply(made, False{}) == False{} : Bool}

# ... which regulations 101 and 101A allow, from 30 April 2010 at the earliest ...
law early_application_brings_in_an_agreement_of_30_april_2010:
  {M.charge_card_words_apply(D.Date{2010n, 4n, 30n}, True{}) == True{} : Bool}

# ... and not before it.
law early_application_does_not_reach_29_april_2010:
  {M.charge_card_words_apply(D.Date{2010n, 4n, 29n}, True{}) == False{} : Bool}

# No agreement made before 30 April 2010 can have had them applied early, whatever is said.
law before_30_april_2010_no_early_application_brings_in_the_charge_card_words:
  for +made: D.Date
  for early: Bool
  for h1: {D.earlier(made, D.Date{2010n, 4n, 30n}) == True{} : Bool}
  for h2: {D.earlier(made, D.Date{2011n, 2n, 1n}) == True{} : Bool}
  {M.charge_card_words_apply(made, early) == False{} : Bool}

# Section 75A reaches every agreement made on or after 11 June 2010 ...
law section_75a_reaches_every_agreement_from_11_june_2010:
  for +made: D.Date
  for early: Bool
  for h: {D.earlier(made, D.Date{2010n, 6n, 11n}) == False{} : Bool}
  {M.section_75a_applies_to(made, early) == True{} : Bool}

# ... an earlier one only if the Regulations were applied to it early.
law without_early_application_section_75a_does_not_reach_an_earlier_agreement:
  for +made: D.Date
  for h: {D.earlier(made, D.Date{2010n, 6n, 11n}) == True{} : Bool}
  {M.section_75a_applies_to(made, False{}) == False{} : Bool}

law section_75a_does_not_reach_10_june_2010_by_date_alone:
  {M.section_75a_applies_to(D.Date{2010n, 6n, 10n}, False{}) == False{} : Bool}

law section_75a_reaches_10_june_2010_when_applied_early:
  {M.section_75a_applies_to(D.Date{2010n, 6n, 10n}, True{}) == True{} : Bool}

# Nor does early application bring section 75A to an agreement made before 30 April 2010.
law before_30_april_2010_no_early_application_brings_in_section_75a:
  for +made: D.Date
  for early: Bool
  for h1: {D.earlier(made, D.Date{2010n, 4n, 30n}) == True{} : Bool}
  for h2: {D.earlier(made, D.Date{2010n, 6n, 11n}) == True{} : Bool}
  {M.section_75a_applies_to(made, early) == False{} : Bool}

# Section 12
# ----------

# The creditor's own sale is section 12(a), whatever else is so: section 75 does not reach
# it, and the claim is already against the creditor.
law the_creditors_own_sale_is_section_12_a:
  for arrangements: M.Arrangements
  for knew: Bool
  {M.limb(M.CreditorSells{}, arrangements, knew) == M.TwelveA{} : M.Limb}

# Section 12(b): credit to pay another supplier, under arrangements made before the
# agreement or expected when it was made.
law credit_for_a_supplier_under_arrangements_made_before_is_section_12_b:
  for knew: Bool
  {M.limb(M.PaysSupplier{}, M.MadeBefore{}, knew) == M.TwelveB{} : M.Limb}

law credit_for_a_supplier_in_contemplation_of_arrangements_is_section_12_b:
  for knew: Bool
  {M.limb(M.PaysSupplier{}, M.Expected{}, knew) == M.TwelveB{} : M.Limb}

law credit_for_a_supplier_with_no_arrangements_is_outside_section_12:
  for knew: Bool
  {M.limb(M.PaysSupplier{}, M.NoArrangements{}, knew) == M.OutsideTwelve{} : M.Limb}

# Section 12(c): unrestricted-use credit needs arrangements made before, and knowledge.
law unrestricted_credit_under_arrangements_made_before_and_known_is_section_12_c:
  {M.limb(M.FreeToUse{}, M.MadeBefore{}, True{}) == M.TwelveC{} : M.Limb}

law unrestricted_credit_without_the_knowledge_is_outside_section_12:
  {M.limb(M.FreeToUse{}, M.MadeBefore{}, False{}) == M.OutsideTwelve{} : M.Limb}

law unrestricted_credit_with_only_expected_arrangements_is_outside_section_12:
  for knew: Bool
  {M.limb(M.FreeToUse{}, M.Expected{}, knew) == M.OutsideTwelve{} : M.Limb}

law unrestricted_credit_with_no_arrangements_is_outside_section_12:
  for knew: Bool
  {M.limb(M.FreeToUse{}, M.NoArrangements{}, knew) == M.OutsideTwelve{} : M.Limb}

# Credit that refinances a debt is neither (b) nor (c).
law refinancing_is_neither_section_12_b_nor_c:
  for arrangements: M.Arrangements
  for knew: Bool
  {M.b_or_c(M.limb(M.Refinances{}, arrangements, knew)) == False{} : Bool}

# Section 75(1) reaches paragraphs (b) and (c) of section 12, and neither (a) nor an
# arrangement outside the section.
law section_75_reaches_section_12_b:
  {M.b_or_c(M.TwelveB{}) == True{} : Bool}

law section_75_reaches_section_12_c:
  {M.b_or_c(M.TwelveC{}) == True{} : Bool}

law section_75_does_not_reach_section_12_a:
  {M.b_or_c(M.TwelveA{}) == False{} : Bool}

law section_75_does_not_reach_what_is_outside_section_12:
  {M.b_or_c(M.OutsideTwelve{}) == False{} : Bool}

# Arrangements of neither disregarded kind count as they are.
law arrangements_of_neither_disregarded_kind_count_as_they_are:
  for use: M.Use
  for arrangements: M.Arrangements
  for knew: Bool
  {M.limb_of(M.Chain{use, arrangements, False{}, False{}, knew}) == M.limb(use, arrangements, knew) : M.Limb}

# Section 187(3): arrangements to pay suppliers generally are disregarded, so a supplier's
# or a borrower's credit resting on them alone is neither (b) nor (c) ...
law arrangements_to_pay_suppliers_generally_are_disregarded:
  for use: M.Use
  for arrangements: M.Arrangements
  for current_account: Bool
  for knew: Bool
  {M.b_or_c(M.limb_of(M.Chain{use, arrangements, True{}, current_account, knew})) == False{} : Bool}

# ... and so are arrangements to move money from a current account (section 187(3A)).
law arrangements_to_move_money_from_a_current_account_are_disregarded:
  for use: M.Use
  for arrangements: M.Arrangements
  for general_payments: Bool
  for knew: Bool
  {M.b_or_c(M.limb_of(M.Chain{use, arrangements, general_payments, True{}, knew})) == False{} : Bool}

# Section 75(3)(c): the agreement repaid in one payment each period
# ----------------------------------------------------------------

law credit_that_is_not_running_account_is_not_shut_out_by_3c:
  for secured: Bool
  for periodic: Bool
  for months: Nat
  for one_payment: Bool
  {M.charge_card(secured, M.Settlement{False{}, periodic, months, one_payment}) == False{} : Bool}

law an_agreement_without_payments_by_periods_is_not_shut_out_by_3c:
  for secured: Bool
  for running: Bool
  for months: Nat
  for one_payment: Bool
  {M.charge_card(secured, M.Settlement{running, False{}, months, one_payment}) == False{} : Bool}

law an_agreement_that_lets_a_period_be_repaid_in_instalments_is_not_shut_out_by_3c:
  for secured: Bool
  for running: Bool
  for periodic: Bool
  for months: Nat
  {M.charge_card(secured, M.Settlement{running, periodic, months, False{}}) == False{} : Bool}

# "do not exceed three months": periods of three months or fewer shut it out ...
law periods_of_three_months_or_fewer_shut_it_out:
  for +months: Nat
  for h: {Nat.is_le(months, 3n) == True{} : Bool}
  {M.charge_card(False{}, M.Settlement{True{}, True{}, months, True{}}) == True{} : Bool}

# ... longer ones do not, where the agreement is not secured on land ...
law periods_of_four_months_or_more_do_not_shut_it_out_unless_secured:
  for running: Bool
  for periodic: Bool
  for more: Nat
  for one_payment: Bool
  {M.charge_card(False{}, M.Settlement{running, periodic, Nat.add(4n, more), one_payment}) == False{} : Bool}

# ... and where it is secured on land the length of the period does not matter.
law where_secured_on_land_any_length_of_period_shuts_it_out:
  for months: Nat
  {M.charge_card(True{}, M.Settlement{True{}, True{}, months, True{}}) == True{} : Bool}

# Section 75, apart from the price of the item
# --------------------------------------------

# Section 75(1) with section 12: the agreement must be a regulated one ...
law an_agreement_that_is_not_regulated_is_not_reached:
  for made: D.Date
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for settlement: M.Settlement
  for claim: M.Claim
  {M.none(M.grounds(M.Agreement{made, False{}, non_commercial, secured, early}, chain, settlement, claim)) == False{} : Bool}

# ... within section 12(b) or (c) ...
law an_agreement_outside_section_12_b_and_c_is_not_reached:
  for +made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for +chain: M.Chain
  for settlement: M.Settlement
  for claim: M.Claim
  for h: {M.b_or_c(M.limb_of(chain)) == False{} : Bool}
  {M.none(M.grounds(M.Agreement{made, regulated, non_commercial, secured, early}, chain, settlement, claim)) == False{} : Bool}

# ... and section 75(3)(a) shuts out a non-commercial agreement.
law a_non_commercial_agreement_is_not_reached:
  for made: D.Date
  for regulated: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for settlement: M.Settlement
  for claim: M.Claim
  {M.none(M.grounds(M.Agreement{made, regulated, True{}, secured, early}, chain, settlement, claim)) == False{} : Bool}

# Section 75(3)(c), where those words reach the agreement.
law an_agreement_repaid_in_one_payment_each_period_is_not_reached:
  for +made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for +secured: Bool
  for early: Bool
  for chain: M.Chain
  for +settlement: M.Settlement
  for claim: M.Claim
  for h1: {M.charge_card_words_apply(made, early) == True{} : Bool}
  for h2: {M.charge_card(secured, settlement) == True{} : Bool}
  {M.none(M.grounds(M.Agreement{made, regulated, non_commercial, secured, early}, chain, settlement, claim)) == False{} : Bool}

# Section 75(1): there must be a claim for misrepresentation or breach of contract ...
law with_neither_misrepresentation_nor_breach_nothing_is_reached:
  for agreement: M.Agreement
  for chain: M.Chain
  for settlement: M.Settlement
  for financed: Bool
  for over_limit: Bool
  {M.none(M.grounds(agreement, chain, settlement, M.Claim{False{}, False{}, financed, over_limit})) == False{} : Bool}

# ... about a transaction the credit financed.
law a_transaction_the_credit_did_not_finance_is_not_reached:
  for agreement: M.Agreement
  for chain: M.Chain
  for settlement: M.Settlement
  for misrepresentation: Bool
  for breach: Bool
  for over_limit: Bool
  {M.none(M.grounds(agreement, chain, settlement, M.Claim{misrepresentation, breach, False{}, over_limit})) == False{} : Bool}

# With all of that met, a misrepresentation is reached ...
law a_misrepresentation_is_reached_when_every_condition_is_met:
  for +made: D.Date
  for +secured: Bool
  for early: Bool
  for +chain: M.Chain
  for +settlement: M.Settlement
  for breach: Bool
  for over_limit: Bool
  for h1: {M.b_or_c(M.limb_of(chain)) == True{} : Bool}
  for h2: {Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)) == False{} : Bool}
  {M.none(M.grounds(M.Agreement{made, True{}, False{}, secured, early}, chain, settlement, M.Claim{True{}, breach, True{}, over_limit})) == True{} : Bool}

# ... and so is a breach of contract.
law a_breach_of_contract_is_reached_when_every_condition_is_met:
  for +made: D.Date
  for +secured: Bool
  for early: Bool
  for +chain: M.Chain
  for +settlement: M.Settlement
  for misrepresentation: Bool
  for over_limit: Bool
  for h1: {M.b_or_c(M.limb_of(chain)) == True{} : Bool}
  for h2: {Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)) == False{} : Bool}
  {M.none(M.grounds(M.Agreement{made, True{}, False{}, secured, early}, chain, settlement, M.Claim{misrepresentation, True{}, True{}, over_limit})) == True{} : Bool}

# Section 75(4): going over the credit limit, or breaking a term of the agreement, makes
# no difference.
law going_over_the_credit_limit_makes_no_difference:
  for agreement: M.Agreement
  for chain: M.Chain
  for settlement: M.Settlement
  for misrepresentation: Bool
  for breach: Bool
  for financed: Bool
  {M.grounds(agreement, chain, settlement, M.Claim{misrepresentation, breach, financed, True{}})
    == M.grounds(agreement, chain, settlement, M.Claim{misrepresentation, breach, financed, False{}}) : M.Grounds}

# Section 75(3)(b): the single item
# ---------------------------------

# "not exceeding £100": exactly £100 is shut out ...
law an_item_of_exactly_100_pounds_is_too_cheap:
  {M.too_cheap(M.Sum{0n, 100n, 0n}) == True{} : Bool}

# ... a penny more is not.
law an_item_of_100_pounds_and_a_penny_is_not_too_cheap:
  {M.too_cheap(M.Sum{0n, 100n, 1n}) == False{} : Bool}

# "or more than £30,000": exactly £30,000 is not shut out ...
law an_item_of_exactly_30000_pounds_is_not_too_dear:
  {M.too_dear(M.Sum{30n, 0n, 0n}) == False{} : Bool}

# ... a penny more is.
law an_item_of_30000_pounds_and_a_penny_is_too_dear:
  {M.too_dear(M.Sum{30n, 0n, 1n}) == True{} : Bool}

# Whatever the agreement and the claim, an item of £100 or less is not covered ...
law an_item_not_over_100_pounds_is_never_covered:
  for grounds: M.Grounds
  for +price: M.Sum
  for h: {M.more(price, M.Sum{0n, 100n, 0n}) == False{} : Bool}
  {M.covered(grounds, price) == False{} : Bool}

# ... nor one of more than £30,000.
law an_item_over_30000_pounds_is_never_covered:
  for grounds: M.Grounds
  for +price: M.Sum
  for h: {M.more(price, M.Sum{30n, 0n, 0n}) == True{} : Bool}
  {M.covered(grounds, price) == False{} : Bool}

# With no other ground against it, every item in between is covered ...
law an_item_between_the_limits_is_covered_when_nothing_else_stands_against_it:
  for +grounds: M.Grounds
  for +price: M.Sum
  for h1: {M.none(grounds) == True{} : Bool}
  for h2: {M.more(price, M.Sum{0n, 100n, 0n}) == True{} : Bool}
  for h3: {M.more(price, M.Sum{30n, 0n, 0n}) == False{} : Bool}
  {M.covered(grounds, price) == True{} : Bool}

# ... and with one, no item is.
law with_a_ground_against_the_claim_no_item_is_covered:
  for grounds: M.Grounds
  for price: M.Sum
  for h: {M.none(grounds) == False{} : Bool}
  {M.covered(grounds, price) == False{} : Bool}

# The covered prices are one unbroken range: a price between two covered prices is covered.
law a_price_between_two_covered_prices_is_covered:
  for +grounds: M.Grounds
  for +low: M.Sum
  for +middle: M.Sum
  for +high: M.Sum
  for h1: {M.covered(grounds, low) == True{} : Bool}
  for h2: {M.covered(grounds, high) == True{} : Bool}
  for h3: {M.more(low, middle) == False{} : Bool}
  for h4: {M.more(middle, high) == False{} : Bool}
  {M.covered(grounds, middle) == True{} : Bool}

# The test is the single item, not the order
# ------------------------------------------

def joined(first: +List<M.Sum>, rest: +List<M.Sum>) -> +List<M.Sum>:
  match first:
    case Nil{}:
      rest
    case price <> more:
      price <> joined(more, rest)

def after(first: +List<Bool>, rest: +List<Bool>) -> +List<Bool>:
  match first:
    case Nil{}:
      rest
    case answer <> more:
      answer <> after(more, rest)

# An item's answer is the same whatever else is in the order, before it or after it.
law each_item_stands_on_its_own:
  for +grounds: M.Grounds
  for +first: +List<M.Sum>
  for +price: M.Sum
  for +rest: +List<M.Sum>
  {M.each_covered(grounds, joined(first, price <> rest))
    == after(M.each_covered(grounds, first), M.covered(grounds, price) <> M.each_covered(grounds, rest)) : +List<Bool>}

# One covered item, anywhere in the order, is enough for section 75 to be a route.
law one_covered_item_anywhere_is_enough:
  for +grounds: M.Grounds
  for +first: +List<M.Sum>
  for +price: M.Sum
  for +rest: +List<M.Sum>
  for h: {M.covered(grounds, price) == True{} : Bool}
  {M.any_covered(grounds, joined(first, price <> rest)) == True{} : Bool}

# Is every price in the list outside the limits?
def none_within(prices: +List<M.Sum>) -> Bool:
  match prices:
    case Nil{}:
      True{}
    case price <> rest:
      Bool.and(Bool.not(M.price_within(price)), none_within(rest))

# An order in which no single item is within the limits is not covered, however many items
# there are and whatever they come to together.
law an_order_with_no_item_within_the_limits_is_not_covered_whatever_its_total:
  for +grounds: M.Grounds
  for +prices: +List<M.Sum>
  for h: {none_within(prices) == True{} : Bool}
  {M.any_covered(grounds, prices) == False{} : Bool}

# Four tickets of £30 come to £120. None is covered.
law four_tickets_of_30_pounds_are_not_covered:
  {M.any_covered(M.Grounds{False{}, False{}, False{}, False{}, False{}, False{}},
    [M.Sum{0n, 30n, 0n}, M.Sum{0n, 30n, 0n}, M.Sum{0n, 30n, 0n}, M.Sum{0n, 30n, 0n}]) == False{} : Bool}

# Section 75A(2) to (4): pursuing the supplier first
# --------------------------------------------------

law a_supplier_who_cannot_be_traced_meets_a_condition:
  for no_response: Bool
  for insolvent: Bool
  for steps: Bool
  for satisfied: Bool
  for settled: Bool
  {M.condition_met(M.Pursuit{True{}, no_response, insolvent, steps, satisfied, settled}) == True{} : Bool}

law a_supplier_who_has_not_responded_meets_a_condition:
  for untraced: Bool
  for insolvent: Bool
  for steps: Bool
  for satisfied: Bool
  for settled: Bool
  {M.condition_met(M.Pursuit{untraced, True{}, insolvent, steps, satisfied, settled}) == True{} : Bool}

law an_insolvent_supplier_meets_a_condition:
  for untraced: Bool
  for no_response: Bool
  for steps: Bool
  for satisfied: Bool
  for settled: Bool
  {M.condition_met(M.Pursuit{untraced, no_response, True{}, steps, satisfied, settled}) == True{} : Bool}

law reasonable_steps_without_satisfaction_meet_a_condition:
  {M.condition_met(M.Pursuit{False{}, False{}, False{}, True{}, False{}, False{}}) == True{} : Bool}

# Section 75A(4): a settlement accepted is deemed to be satisfaction.
law an_accepted_settlement_is_satisfaction:
  for steps: Bool
  for satisfied: Bool
  {M.condition_met(M.Pursuit{False{}, False{}, False{}, steps, satisfied, True{}}) == False{} : Bool}

law satisfaction_obtained_leaves_no_condition_from_the_steps:
  for steps: Bool
  for settled: Bool
  {M.condition_met(M.Pursuit{False{}, False{}, False{}, steps, True{}, settled}) == False{} : Bool}

law with_the_supplier_not_pursued_no_condition_is_met:
  for satisfied: Bool
  for settled: Bool
  {M.condition_met(M.Pursuit{False{}, False{}, False{}, False{}, satisfied, settled}) == False{} : Bool}

# Section 75A
# -----------

# Section 75A(5): a regulated agreement ...
law section_75a_needs_a_regulated_agreement:
  for made: D.Date
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for claim: M.Claim
  for linked: M.Linked
  {M.available_a(M.Agreement{made, False{}, non_commercial, secured, early}, chain, claim, linked) == False{} : Bool}

# ... made late enough for the section to reach it ...
law section_75a_does_not_reach_an_agreement_made_too_early:
  for +made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for secured: Bool
  for +early: Bool
  for chain: M.Chain
  for claim: M.Claim
  for linked: M.Linked
  for h: {M.section_75a_applies_to(made, early) == False{} : Bool}
  {M.available_a(M.Agreement{made, regulated, non_commercial, secured, early}, chain, claim, linked) == False{} : Bool}

# ... which serves exclusively to finance the supply ...
law section_75a_needs_credit_that_serves_only_that_supply:
  for agreement: M.Agreement
  for chain: M.Chain
  for claim: M.Claim
  {M.available_a(agreement, chain, claim, M.NotExclusively{}) == False{} : Bool}

# ... where the creditor used the supplier's services or the goods or service are named in
# the agreement ...
law section_75a_needs_the_supplier_used_or_the_goods_named:
  for agreement: M.Agreement
  for chain: M.Chain
  for claim: M.Claim
  for value: M.Sum
  for credit: M.Sum
  for renovation: M.Works
  for business: Bool
  for pursuit: M.Pursuit
  {M.available_a(agreement, chain, claim, M.Exclusively{False{}, False{}, value, credit, renovation, business, pursuit}) == False{} : Bool}

# ... and is not for the creditor's own sale, or to refinance a debt.
law section_75a_does_not_arise_on_the_creditors_own_sale:
  for agreement: M.Agreement
  for arrangements: M.Arrangements
  for general_payments: Bool
  for current_account: Bool
  for knew: Bool
  for claim: M.Claim
  for linked: M.Linked
  {M.available_a(agreement, M.Chain{M.CreditorSells{}, arrangements, general_payments, current_account, knew}, claim, linked) == False{} : Bool}

law section_75a_does_not_arise_on_refinancing:
  for agreement: M.Agreement
  for arrangements: M.Arrangements
  for general_payments: Bool
  for current_account: Bool
  for knew: Bool
  for claim: M.Claim
  for linked: M.Linked
  {M.available_a(agreement, M.Chain{M.Refinances{}, arrangements, general_payments, current_account, knew}, claim, linked) == False{} : Bool}

# It can arise on credit to pay a supplier, and on credit the borrower is free to use.
law credit_to_pay_a_supplier_is_credit_for_a_supplier:
  {M.for_a_supplier(M.PaysSupplier{}) == True{} : Bool}

law unrestricted_credit_is_credit_for_a_supplier:
  {M.for_a_supplier(M.FreeToUse{}) == True{} : Bool}

# Section 75A(8).
law section_75a_does_not_apply_to_an_agreement_secured_on_land:
  for made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for early: Bool
  for chain: M.Chain
  for claim: M.Claim
  for linked: M.Linked
  {M.available_a(M.Agreement{made, regulated, non_commercial, True{}, early}, chain, claim, linked) == False{} : Bool}

# Section 75A(6)(a): "the cash value of the goods or service is £30,000 or less".
law section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less:
  for agreement: M.Agreement
  for chain: M.Chain
  for claim: M.Claim
  for supplier_services: Bool
  for specified: Bool
  for +value: M.Sum
  for credit: M.Sum
  for renovation: M.Works
  for business: Bool
  for pursuit: M.Pursuit
  for h: {M.more(value, M.Sum{30n, 0n, 0n}) == False{} : Bool}
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}) == False{} : Bool}

# Section 75A(6)(b): credit of more than £60,260 that is not a residential renovation
# agreement.
law section_75a_does_not_apply_to_credit_over_60260_pounds_unless_a_renovation:
  for +made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for +secured: Bool
  for early: Bool
  for chain: M.Chain
  for claim: M.Claim
  for supplier_services: Bool
  for specified: Bool
  for value: M.Sum
  for +credit: M.Sum
  for +renovation: M.Works
  for business: Bool
  for pursuit: M.Pursuit
  for h1: {M.more(credit, M.Sum{60n, 260n, 0n}) == True{} : Bool}
  for h2: {M.renovation_agreement(made, secured, renovation) == False{} : Bool}
  {M.available_a(M.Agreement{made, regulated, non_commercial, secured, early}, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}) == False{} : Bool}

# Section 189: a residential renovation agreement is one entered into on or after 21 March
# 2016, with no security at all, for that purpose.
law no_agreement_before_21_march_2016_is_a_renovation_agreement:
  for +made: D.Date
  for secured: Bool
  for works: M.Works
  for h: {D.earlier(made, D.Date{2016n, 3n, 21n}) == True{} : Bool}
  {M.renovation_agreement(made, secured, works) == False{} : Bool}

law an_agreement_of_21_march_2016_can_be_a_renovation_agreement:
  {M.renovation_agreement(D.Date{2016n, 3n, 21n}, False{}, M.Works{True{}, False{}}) == True{} : Bool}

law every_unsecured_renovation_agreement_from_21_march_2016_is_one:
  for +made: D.Date
  for h: {D.earlier(made, D.Date{2016n, 3n, 21n}) == False{} : Bool}
  {M.renovation_agreement(made, False{}, M.Works{True{}, False{}}) == True{} : Bool}

# So a renovation loan of more than £60,260 is not shut out by its size: one of £70,000
# made in 2018, for work worth £70,000, with an insolvent supplier.
law a_renovation_loan_over_60260_pounds_may_be_pursued:
  {M.available_a(M.Agreement{D.Date{2018n, 6n, 1n}, True{}, False{}, False{}, False{}},
    M.Chain{M.PaysSupplier{}, M.NoArrangements{}, False{}, False{}, False{}},
    M.Claim{False{}, True{}, True{}, False{}},
    M.Exclusively{True{}, False{}, M.Sum{70n, 0n, 0n}, M.Sum{70n, 0n, 0n}, M.Works{True{}, False{}}, False{},
      M.Pursuit{False{}, False{}, True{}, False{}, False{}, False{}}}) == True{} : Bool}

law an_agreement_secured_on_land_is_not_a_renovation_agreement:
  for made: D.Date
  for works: M.Works
  {M.renovation_agreement(made, True{}, works) == False{} : Bool}

# A guarantee, an indemnity, a pledge or other security is enough to stop it being one.
law an_agreement_with_any_other_security_is_not_a_renovation_agreement:
  for made: D.Date
  for secured: Bool
  for for_renovation: Bool
  {M.renovation_agreement(made, secured, M.Works{for_renovation, True{}}) == False{} : Bool}

law an_agreement_for_another_purpose_is_not_a_renovation_agreement:
  for made: D.Date
  for secured: Bool
  for other_security: Bool
  {M.renovation_agreement(made, secured, M.Works{False{}, other_security}) == False{} : Bool}

# Section 75A(6)(c).
law section_75a_does_not_apply_to_business_borrowing:
  for agreement: M.Agreement
  for chain: M.Chain
  for claim: M.Claim
  for supplier_services: Bool
  for specified: Bool
  for value: M.Sum
  for credit: M.Sum
  for renovation: M.Works
  for pursuit: M.Pursuit
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, True{}, pursuit}) == False{} : Bool}

# Section 75A(1) speaks of a breach of contract only: without one, a misrepresentation
# gives nothing here ...
law section_75a_does_not_reach_a_misrepresentation_alone:
  for agreement: M.Agreement
  for chain: M.Chain
  for misrepresentation: Bool
  for financed: Bool
  for over_limit: Bool
  for linked: M.Linked
  {M.available_a(agreement, chain, M.Claim{misrepresentation, False{}, financed, over_limit}, linked) == False{} : Bool}

# ... nothing is reached that the credit did not finance ...
law section_75a_needs_the_credit_to_have_financed_it:
  for agreement: M.Agreement
  for chain: M.Chain
  for misrepresentation: Bool
  for breach: Bool
  for over_limit: Bool
  for linked: M.Linked
  {M.available_a(agreement, chain, M.Claim{misrepresentation, breach, False{}, over_limit}, linked) == False{} : Bool}

# ... and one of the conditions in subsection (2) must be met.
law section_75a_needs_a_condition_of_subsection_2:
  for agreement: M.Agreement
  for chain: M.Chain
  for claim: M.Claim
  for supplier_services: Bool
  for specified: Bool
  for value: M.Sum
  for credit: M.Sum
  for renovation: M.Works
  for business: Bool
  for +pursuit: M.Pursuit
  for h: {M.condition_met(pursuit) == False{} : Bool}
  {M.available_a(agreement, chain, claim, M.Exclusively{supplier_services, specified, value, credit, renovation, business, pursuit}) == False{} : Bool}

# With all of it met, the claim may be pursued against the creditor: credit within £60,260,
# or more for a residential renovation agreement.
law section_75a_applies_when_every_condition_is_met:
  for +made: D.Date
  for non_commercial: Bool
  for early: Bool
  for +chain: M.Chain
  for misrepresentation: Bool
  for over_limit: Bool
  for +supplier_services: Bool
  for +specified: Bool
  for +value: M.Sum
  for +credit: M.Sum
  for renovation: M.Works
  for +pursuit: M.Pursuit
  for h1: {M.section_75a_applies_to(made, early) == True{} : Bool}
  for h2: {M.for_a_supplier(M.use_of(chain)) == True{} : Bool}
  for h3: {Bool.or(supplier_services, specified) == True{} : Bool}
  for h4: {M.more(value, M.Sum{30n, 0n, 0n}) == True{} : Bool}
  for h5: {Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, False{}, renovation))) == False{} : Bool}
  for h6: {M.condition_met(pursuit) == True{} : Bool}
  {M.available_a(M.Agreement{made, True{}, non_commercial, False{}, early}, chain, M.Claim{misrepresentation, True{}, True{}, over_limit}, M.Exclusively{supplier_services, specified, value, credit, renovation, False{}, pursuit}) == True{} : Bool}

# Section 75A has no exception for a non-commercial agreement ...
law a_non_commercial_agreement_makes_no_difference_to_section_75a:
  for made: D.Date
  for regulated: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for claim: M.Claim
  for linked: M.Linked
  {M.available_a(M.Agreement{made, regulated, True{}, secured, early}, chain, claim, linked)
    == M.available_a(M.Agreement{made, regulated, False{}, secured, early}, chain, claim, linked) : Bool}

# ... and going over a credit limit makes no difference to it either.
law going_over_the_credit_limit_makes_no_difference_to_section_75a:
  for agreement: M.Agreement
  for chain: M.Chain
  for misrepresentation: Bool
  for breach: Bool
  for financed: Bool
  for linked: M.Linked
  {M.available_a(agreement, chain, M.Claim{misrepresentation, breach, financed, True{}}, linked)
    == M.available_a(agreement, chain, M.Claim{misrepresentation, breach, financed, False{}}, linked) : Bool}

# The edges of section 75A's figures: £30,000 exactly is "or less"; £60,260 exactly does
# not exceed £60,260.
law a_cash_value_of_exactly_30000_pounds_is_outside_section_75a:
  {M.available_a(M.Agreement{D.Date{2018n, 6n, 1n}, True{}, False{}, False{}, False{}},
    M.Chain{M.PaysSupplier{}, M.NoArrangements{}, False{}, False{}, False{}},
    M.Claim{False{}, True{}, True{}, False{}},
    M.Exclusively{True{}, False{}, M.Sum{30n, 0n, 0n}, M.Sum{20n, 0n, 0n}, M.Works{False{}, False{}}, False{},
      M.Pursuit{False{}, False{}, True{}, False{}, False{}, False{}}}) == False{} : Bool}

law a_cash_value_of_30000_pounds_and_a_penny_is_over_the_floor:
  {M.available_a(M.Agreement{D.Date{2018n, 6n, 1n}, True{}, False{}, False{}, False{}},
    M.Chain{M.PaysSupplier{}, M.NoArrangements{}, False{}, False{}, False{}},
    M.Claim{False{}, True{}, True{}, False{}},
    M.Exclusively{True{}, False{}, M.Sum{30n, 0n, 1n}, M.Sum{20n, 0n, 0n}, M.Works{False{}, False{}}, False{},
      M.Pursuit{False{}, False{}, True{}, False{}, False{}, False{}}}) == True{} : Bool}

law credit_of_exactly_60260_pounds_does_not_exceed_it:
  {M.available_a(M.Agreement{D.Date{2018n, 6n, 1n}, True{}, False{}, False{}, False{}},
    M.Chain{M.PaysSupplier{}, M.NoArrangements{}, False{}, False{}, False{}},
    M.Claim{False{}, True{}, True{}, False{}},
    M.Exclusively{True{}, False{}, M.Sum{70n, 0n, 0n}, M.Sum{60n, 260n, 0n}, M.Works{False{}, False{}}, False{},
      M.Pursuit{False{}, False{}, True{}, False{}, False{}, False{}}}) == True{} : Bool}

law credit_of_60260_pounds_and_a_penny_exceeds_it:
  {M.available_a(M.Agreement{D.Date{2018n, 6n, 1n}, True{}, False{}, False{}, False{}},
    M.Chain{M.PaysSupplier{}, M.NoArrangements{}, False{}, False{}, False{}},
    M.Claim{False{}, True{}, True{}, False{}},
    M.Exclusively{True{}, False{}, M.Sum{70n, 0n, 0n}, M.Sum{60n, 260n, 1n}, M.Works{False{}, False{}}, False{},
      M.Pursuit{False{}, False{}, True{}, False{}, False{}, False{}}}) == False{} : Bool}

# No single price is both within section 75's limits and over section 75A's floor.
law no_price_is_both_within_section_75_and_over_the_floor_of_75a:
  for +price: M.Sum
  {Bool.and(M.price_within(price), M.more(price, M.Sum{30n, 0n, 0n})) == False{} : Bool}

# The route the Act gives
# -----------------------

law both_where_both_are_open:
  {M.route(True{}, True{}) == M.Both{} : M.Route}

law section_75_alone_where_only_it_is_open:
  {M.route(True{}, False{}) == M.OnlySeventyFive{} : M.Route}

law section_75a_alone_where_only_it_is_open:
  {M.route(False{}, True{}) == M.OnlySeventyFiveA{} : M.Route}

law neither_where_neither_is_open:
  {M.route(False{}, False{}) == M.Neither{} : M.Route}

# For a purchase, section 75 is part of the route exactly when it covers some item, and
# section 75A exactly when its grounds are all absent.
law the_route_for_a_purchase_is_made_of_the_two_answers:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for settlement: M.Settlement
  for +claim: M.Claim
  for prices: +List<M.Sum>
  for linked: M.Linked
  {M.route_of(agreement, chain, settlement, claim, prices, linked)
    == M.route(M.any_covered(M.grounds(agreement, chain, settlement, claim), prices), M.available_a(agreement, chain, claim, linked)) : M.Route}

# Without a claim for misrepresentation or breach, there is no route ...
law with_neither_misrepresentation_nor_breach_there_is_no_route:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for settlement: M.Settlement
  for financed: Bool
  for over_limit: Bool
  for +prices: +List<M.Sum>
  for linked: M.Linked
  {M.route_of(agreement, chain, settlement, M.Claim{False{}, False{}, financed, over_limit}, prices, linked) == M.Neither{} : M.Route}

# ... nor where the credit financed no transaction with the supplier ...
law where_the_credit_financed_nothing_there_is_no_route:
  for +agreement: M.Agreement
  for +chain: M.Chain
  for settlement: M.Settlement
  for misrepresentation: Bool
  for breach: Bool
  for over_limit: Bool
  for +prices: +List<M.Sum>
  for linked: M.Linked
  {M.route_of(agreement, chain, settlement, M.Claim{misrepresentation, breach, False{}, over_limit}, prices, linked) == M.Neither{} : M.Route}

# ... nor under an agreement that is not regulated.
law under_an_agreement_that_is_not_regulated_there_is_no_route:
  for +made: D.Date
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for +chain: M.Chain
  for settlement: M.Settlement
  for +claim: M.Claim
  for +prices: +List<M.Sum>
  for linked: M.Linked
  {M.route_of(M.Agreement{made, False{}, non_commercial, secured, early}, chain, settlement, claim, prices, linked) == M.Neither{} : M.Route}

# Each reason is reported for its own fact
# ----------------------------------------

law section_75_gives_each_reason_for_its_own_fact:
  for made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for settlement: M.Settlement
  for misrepresentation: Bool
  for breach: Bool
  for financed: Bool
  for over_limit: Bool
  {M.grounds(M.Agreement{made, regulated, non_commercial, secured, early}, chain, settlement, M.Claim{misrepresentation, breach, financed, over_limit})
    == M.Grounds{Bool.not(regulated), Bool.not(M.b_or_c(M.limb_of(chain))), non_commercial,
      Bool.and(M.charge_card_words_apply(made, early), M.charge_card(secured, settlement)),
      Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed)} : M.Grounds}

law section_75a_gives_each_reason_for_its_own_fact:
  for +made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for +secured: Bool
  for early: Bool
  for chain: M.Chain
  for misrepresentation: Bool
  for breach: Bool
  for financed: Bool
  for over_limit: Bool
  for supplier_services: Bool
  for specified: Bool
  for value: M.Sum
  for credit: M.Sum
  for works: M.Works
  for business: Bool
  for pursuit: M.Pursuit
  {M.grounds_a(M.Agreement{made, regulated, non_commercial, secured, early}, chain, M.Claim{misrepresentation, breach, financed, over_limit},
      M.Exclusively{supplier_services, specified, value, credit, works, business, pursuit})
    == M.GroundsA{Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)),
      Bool.not(Bool.and(M.for_a_supplier(M.use_of(chain)), Bool.or(supplier_services, specified))),
      secured,
      Bool.not(M.more(value, M.Sum{30n, 0n, 0n})),
      Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, secured, works))),
      business, Bool.not(breach), Bool.not(financed), Bool.not(M.condition_met(pursuit))} : M.GroundsA}

law an_unlinked_agreement_is_given_only_the_general_reasons:
  for made: D.Date
  for regulated: Bool
  for non_commercial: Bool
  for secured: Bool
  for early: Bool
  for chain: M.Chain
  for misrepresentation: Bool
  for breach: Bool
  for financed: Bool
  for over_limit: Bool
  {M.grounds_a(M.Agreement{made, regulated, non_commercial, secured, early}, chain, M.Claim{misrepresentation, breach, financed, over_limit}, M.NotExclusively{})
    == M.GroundsA{Bool.not(regulated), Bool.not(M.section_75a_applies_to(made, early)), True{}, secured,
      False{}, False{}, False{}, Bool.not(breach), Bool.not(financed), False{}} : M.GroundsA}
