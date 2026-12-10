"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/section_75_cca`` from the top of the library, which
says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The single item, section 75(3)(b)
    (
        "the lower limit read as 99 pounds",
        "Sum{0n, 100n, 0n}",
        "Sum{0n, 99n, 0n}",
        "an_item_of_exactly_100_pounds_is_too_cheap",
    ),
    (
        "an item of exactly 100 pounds covered",
        "Bool.not(more(price, Sum{0n, 100n, 0n}))",
        "more(Sum{0n, 100n, 0n}, price)",
        "an_item_of_exactly_100_pounds_is_too_cheap",
    ),
    (
        "the upper limit read as 25,000 pounds",
        "  more(price, Sum{30n, 0n, 0n})",
        "  more(price, Sum{25n, 0n, 0n})",
        "an_item_of_exactly_30000_pounds_is_not_too_dear",
    ),
    (
        "an item of exactly 30,000 pounds shut out",
        "  more(price, Sum{30n, 0n, 0n})",
        "  Bool.not(more(Sum{30n, 0n, 0n}, price))",
        "an_item_of_exactly_30000_pounds_is_not_too_dear",
    ),
    (
        "section 75 a route only when every item is covered",
        "Bool.or(covered(grounds, price), any_covered(grounds, rest))",
        "Bool.and(covered(grounds, price), any_covered(grounds, rest))",
        "one_covered_item_anywhere_is_enough",
    ),
    # Section 75A(6)(a) and (b)
    (
        "the floor of section 75A read as 15,000 pounds",
        "Bool.not(more(value, Sum{30n, 0n, 0n}))",
        "Bool.not(more(value, Sum{15n, 0n, 0n}))",
        "section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less",
    ),
    (
        "a cash value of exactly 30,000 pounds let into section 75A",
        "Bool.not(more(value, Sum{30n, 0n, 0n}))",
        "more(Sum{30n, 0n, 0n}, value)",
        "section_75a_does_not_apply_to_a_cash_value_of_30000_pounds_or_less",
    ),
    (
        "the most credit read as 60,000 pounds",
        "Sum{60n, 260n, 0n}",
        "Sum{60n, 0n, 0n}",
        "section_75a_applies_when_every_condition_is_met",
    ),
    (
        "credit of exactly 60,260 pounds shut out",
        "more(credit, Sum{60n, 260n, 0n})",
        "Bool.not(more(Sum{60n, 260n, 0n}, credit))",
        "section_75a_applies_when_every_condition_is_met",
    ),
    # Section 75(3)(c)
    (
        "periods of up to four months shutting section 75 out",
        "Nat.is_le(months, 3n)",
        "Nat.is_le(months, 4n)",
        "periods_of_four_months_or_more_do_not_shut_it_out_unless_secured",
    ),
    (
        "periods of exactly three months not shutting it out",
        "Nat.is_le(months, 3n)",
        "Nat.is_lt(months, 3n)",
        "periods_of_three_months_or_fewer_shut_it_out",
    ),
    (
        "the charge card words applied to agreements of every date",
        "Bool.and(charge_card_words_apply(made, early), charge_card(secured, settlement))",
        "charge_card(secured, settlement)",
        "a_misrepresentation_is_reached_when_every_condition_is_met",
    ),
    # The dates
    (
        "answering only from 21 May 1985",
        "D.no_later(D.Date{1985n, 5n, 20n}, made)",
        "D.no_later(D.Date{1985n, 5n, 21n}, made)",
        "the_rule_answers_from_20_may_1985",
    ),
    (
        "the charge card words dated from 11 June 2010",
        "D.no_later(D.Date{2011n, 2n, 1n}, made), applied_early",
        "D.no_later(D.Date{2010n, 6n, 11n}, made), applied_early",
        "without_early_application_the_charge_card_words_do_not_reach_an_earlier_agreement",
    ),
    (
        "section 75A dated from 1 February 2011",
        "D.Date{2010n, 6n, 11n}",
        "D.Date{2011n, 2n, 1n}",
        "section_75a_reaches_every_agreement_from_11_june_2010",
    ),
    (
        "early application only from 26 August 2010",
        "D.Date{2010n, 4n, 30n}",
        "D.Date{2010n, 8n, 26n}",
        "early_application_brings_in_an_agreement_of_30_april_2010",
    ),
    (
        "renovation agreements dated from 6 April 2016",
        "D.Date{2016n, 3n, 21n}",
        "D.Date{2016n, 4n, 6n}",
        "an_agreement_of_21_march_2016_can_be_a_renovation_agreement",
    ),
    # Sections 12 and 187
    (
        "the creditor's own sale treated as section 12(b)",
        "    case CreditorSells{}:\n      TwelveA{}",
        "    case CreditorSells{}:\n      TwelveB{}",
        "the_creditors_own_sale_is_section_12_a",
    ),
    (
        "section 12(b) asking for arrangements already made",
        "        case Expected{}:\n          TwelveB{}",
        "        case Expected{}:\n          OutsideTwelve{}",
        "credit_for_a_supplier_in_contemplation_of_arrangements_is_section_12_b",
    ),
    (
        "section 12(c) satisfied by arrangements only expected",
        "        case Expected{}:\n          OutsideTwelve{}",
        "        case Expected{}:\n          if_knew(knew)",
        "unrestricted_credit_with_only_expected_arrangements_is_outside_section_12",
    ),
    (
        "section 12(c) without the creditor's knowledge",
        "    case False{}:\n      OutsideTwelve{}",
        "    case False{}:\n      TwelveC{}",
        "unrestricted_credit_without_the_knowledge_is_outside_section_12",
    ),
    (
        "arrangements to pay suppliers generally counted",
        "regarded(Bool.or(general_payments, current_account), arrangements)",
        "regarded(current_account, arrangements)",
        "arrangements_to_pay_suppliers_generally_are_disregarded",
    ),
    (
        "arrangements to move money from a current account counted",
        "regarded(Bool.or(general_payments, current_account), arrangements)",
        "regarded(general_payments, arrangements)",
        "arrangements_to_move_money_from_a_current_account_are_disregarded",
    ),
    # Section 75, the other conditions
    (
        "section 75 reaching an agreement that is not regulated",
        "Grounds{Bool.not(regulated), Bool.not(b_or_c",
        "Grounds{False{}, Bool.not(b_or_c",
        "an_agreement_that_is_not_regulated_is_not_reached",
    ),
    (
        "section 75 reaching a non-commercial agreement",
        "non_commercial, Bool.and(charge_card_words_apply",
        "False{}, Bool.and(charge_card_words_apply",
        "a_non_commercial_agreement_is_not_reached",
    ),
    (
        "section 75 reaching breach of contract only",
        "Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed)",
        "Bool.not(breach), Bool.not(financed)",
        "a_misrepresentation_is_reached_when_every_condition_is_met",
    ),
    (
        "section 75 not asking that the credit financed the transaction",
        "Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed)",
        "Bool.not(Bool.or(misrepresentation, breach)), False{}",
        "a_transaction_the_credit_did_not_finance_is_not_reached",
    ),
    (
        "going over the credit limit losing section 75",
        "Bool.not(Bool.or(misrepresentation, breach)), Bool.not(financed)",
        "Bool.not(Bool.or(misrepresentation, breach)), Bool.or(Bool.not(financed), over_limit)",
        "going_over_the_credit_limit_makes_no_difference",
    ),
    # Section 75A(2) to (4)
    (
        "an insolvent supplier not enough",
        "Bool.or(insolvent, Bool.and(steps",
        "Bool.or(False{}, Bool.and(steps",
        "an_insolvent_supplier_meets_a_condition",
    ),
    (
        "an accepted settlement not counted as satisfaction",
        "Bool.not(Bool.or(satisfied, settled))",
        "Bool.not(satisfied)",
        "an_accepted_settlement_is_satisfaction",
    ),
    # Section 75A(1), (5), (6) and (8)
    (
        "section 75A reaching a linked agreement that is not regulated",
        "GroundsA{Bool.not(regulated), Bool.not(section_75a_applies_to(made, early)),\n",
        "GroundsA{False{}, Bool.not(section_75a_applies_to(made, early)),\n",
        "section_75a_needs_a_regulated_agreement",
    ),
    (
        "section 75A asking both that the supplier helped and that the goods are named",
        "Bool.or(supplier_services, specified)",
        "Bool.and(supplier_services, specified)",
        "section_75a_applies_when_every_condition_is_met",
    ),
    (
        "section 75A arising on the creditor's own sale",
        "def for_a_supplier(use: Use) -> Bool:\n  match use:\n    case CreditorSells{}:\n      False{}",
        "def for_a_supplier(use: Use) -> Bool:\n  match use:\n    case CreditorSells{}:\n      True{}",
        "section_75a_does_not_arise_on_the_creditors_own_sale",
    ),
    (
        "section 75A applying to an agreement secured on land",
        "                secured,\n",
        "                False{},\n",
        "section_75a_does_not_apply_to_an_agreement_secured_on_land",
    ),
    (
        "section 75A applying to business borrowing",
        "                business,\n",
        "                False{},\n",
        "section_75a_does_not_apply_to_business_borrowing",
    ),
    (
        "section 75A reaching a misrepresentation alone",
        "                Bool.not(breach),\n",
        "                Bool.not(Bool.or(misrepresentation, breach)),\n",
        "section_75a_does_not_reach_a_misrepresentation_alone",
    ),
    (
        "section 75A not asking that the credit financed the transaction",
        "                Bool.not(financed),\n",
        "                False{},\n",
        "section_75a_needs_the_credit_to_have_financed_it",
    ),
    # Section 189, residential renovation agreement
    (
        "only renovation credit held to the 60,260 pounds",
        "Bool.not(renovation_agreement(made, secured, renovation))",
        "renovation_agreement(made, secured, renovation)",
        "section_75a_does_not_apply_to_credit_over_60260_pounds_unless_a_renovation",
    ),
    (
        "a renovation agreement allowed to be secured on land",
        "Bool.not(Bool.or(secured, other_security))",
        "Bool.not(other_security)",
        "an_agreement_secured_on_land_is_not_a_renovation_agreement",
    ),
    (
        "a renovation agreement allowed to have a guarantee",
        "Bool.not(Bool.or(secured, other_security))",
        "Bool.not(secured)",
        "an_agreement_with_any_other_security_is_not_a_renovation_agreement",
    ),
    (
        "the renovation exception left out of section 75A(6)(b)",
        "Bool.and(more(credit, Sum{60n, 260n, 0n}), Bool.not(renovation_agreement(made, secured, renovation)))",
        "more(credit, Sum{60n, 260n, 0n})",
        "a_renovation_loan_over_60260_pounds_may_be_pursued",
    ),
    # What must stay open
    (
        "section 75 shut to point of sale and card credit under section 12(b)",
        "    case TwelveB{}:\n      True{}",
        "    case TwelveB{}:\n      False{}",
        "section_75_reaches_section_12_b",
    ),
    (
        "section 75 shut to credit under section 12(c)",
        "    case TwelveC{}:\n      True{}",
        "    case TwelveC{}:\n      False{}",
        "section_75_reaches_section_12_c",
    ),
    (
        "every arrangement disregarded",
        "      arrangements\n",
        "      NoArrangements{}\n",
        "arrangements_of_neither_disregarded_kind_count_as_they_are",
    ),
    (
        "section 75A shut to credit the borrower is free to use",
        "    case FreeToUse{}:\n      True{}",
        "    case FreeToUse{}:\n      False{}",
        "unrestricted_credit_is_credit_for_a_supplier",
    ),
    # The order of dates and sums
    (
        "dates of the same year compared without the month",
        "Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b))",
        "an_earlier_month_of_the_same_year_is_before",
    ),
    (
        "sums of the same pounds compared without the pence",
        "Bool.and(Nat.is_eq(pounds_a, pounds_b), Nat.is_lt(pence_b, pence_a))",
        "False{}",
        "with_the_same_pounds_more_pence_is_more",
    ),
    # The reasons given
    (
        "the not regulated and non-commercial reasons swapped",
        "Grounds{Bool.not(regulated), Bool.not(b_or_c(limb_of(chain))), non_commercial,",
        "Grounds{non_commercial, Bool.not(b_or_c(limb_of(chain))), Bool.not(regulated),",
        "section_75_gives_each_reason_for_its_own_fact",
    ),
    (
        "an unlinked agreement not told that it is not regulated",
        "GroundsA{Bool.not(regulated), Bool.not(section_75a_applies_to(made, early)), True{}, secured,",
        "GroundsA{False{}, Bool.not(section_75a_applies_to(made, early)), True{}, secured,",
        "an_unlinked_agreement_is_given_only_the_general_reasons",
    ),
    # The route
    (
        "the two single routes named the wrong way round",
        "        case False{}:\n          OnlySeventyFive{}\n    case False{}:\n      match seventy_five_a:\n        case True{}:\n          OnlySeventyFiveA{}",
        "        case False{}:\n          OnlySeventyFiveA{}\n    case False{}:\n      match seventy_five_a:\n        case True{}:\n          OnlySeventyFive{}",
        "section_75_alone_where_only_it_is_open",
    ),
]
