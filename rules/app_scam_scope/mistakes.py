"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/app_scam_scope`` from the top of the library,
which says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The payer
    (
        "a payer who is not a service user let in as a Consumer",
        "Bool.and(service_user, Bool.or(individual,",
        "Bool.and(True{}, Bool.or(individual,",
        "a_payer_who_is_not_a_service_user_is_not_a_consumer",
    ),
    (
        "an individual not counted as a Consumer",
        "Bool.or(individual, Bool.or(Bool.and(enterprise,",
        "Bool.or(False{}, Bool.or(Bool.and(enterprise,",
        "an_individual_is_a_consumer",
    ),
    (
        "an enterprise of ten persons let in as a microenterprise",
        "Nat.is_lt(persons, 10n)",
        "Nat.is_lt(persons, 11n)",
        "an_enterprise_of_ten_or_more_is_not_a_consumer",
    ),
    (
        "a microenterprise made to be within the limit on both figures",
        "Bool.or(not_over_2_million(turnover), not_over_2_million(balance_sheet))",
        "Bool.and(not_over_2_million(turnover), not_over_2_million(balance_sheet))",
        "fewer_than_ten_with_turnover_within_2_million_is_a_consumer",
    ),
    (
        "does not exceed two million euros read as under two million",
        "Bool.or(Nat.is_lt(whole, 2n), Bool.and(Nat.is_eq(whole, 2n), Nat.is_eq(left_over, 0n)))",
        "Nat.is_lt(whole, 2n)",
        "exactly_2_million_does_not_exceed_2_million",
    ),
    (
        "the cents over two million euros not looked at",
        "Bool.and(Nat.is_eq(whole, 2n), Nat.is_eq(left_over, 0n))",
        "Bool.and(Nat.is_eq(whole, 2n), True{})",
        "a_cent_over_2_million_exceeds_2_million",
    ),
    (
        "less than one million pounds read as one million or less",
        "      Nat.is_eq(whole, 0n)",
        "      Bool.or(Nat.is_eq(whole, 0n), Bool.and(Nat.is_eq(whole, 1n), Nat.is_eq(left_over, 0n)))",
        "a_million_or_more_is_not_less_than_1_million",
    ),
    (
        "an enterprise's size tested without asking whether the payer is an enterprise",
        "Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet))",
        "microenterprise(persons, turnover, balance_sheet)",
        "the_figures_of_an_enterprise_the_payer_is_not_count_for_nothing",
    ),
    (
        "a charity's income tested without asking whether the payer is a charity",
        "Bool.and(charity, under_1_million(income))",
        "under_1_million(income)",
        "a_payer_who_is_none_of_the_three_is_not_a_consumer",
    ),
    (
        "a charity tested as a charity only, never as an enterprise",
        "Payer{service_user, individual, enterprise, persons, turnover, balance_sheet, charity, income}:\n      Bool.and(service_user, Bool.or(individual, Bool.or(Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet)), Bool.and(charity, under_1_million(income)))))",
        "Payer{service_user, individual, enterprise, persons, turnover, balance_sheet, +charity, income}:\n      Bool.and(service_user, Bool.or(individual, Bool.or(Bool.and(Bool.not(charity), Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet))), Bool.and(charity, under_1_million(income)))))",
        "fewer_than_ten_with_turnover_within_2_million_is_a_consumer",
    ),
    # Not a mistake a person would be likely to make: it is the case a review showed no claim
    # refused, kept so that the claims added then are shown to refuse it.
    (
        "an enterprise and a charity that each fail let in together",
        "Payer{service_user, individual, enterprise, persons, turnover, balance_sheet, charity, income}:\n      Bool.and(service_user, Bool.or(individual, Bool.or(Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet)), Bool.and(charity, under_1_million(income)))))",
        "Payer{service_user, individual, +enterprise, persons, turnover, balance_sheet, +charity, income}:\n      Bool.and(service_user, Bool.or(individual, Bool.or(Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet)), Bool.or(Bool.and(enterprise, charity), Bool.and(charity, under_1_million(income))))))",
        "an_enterprise_of_ten_or_more_and_a_charity_of_1_million_or_more_is_not_a_consumer",
    ),
    # The start
    (
        "a day in an earlier year not before the start",
        "Bool.or(Nat.is_lt(year, 2024n), Bool.and(",
        "Bool.or(False{}, Bool.and(",
        "a_day_in_an_earlier_year_is_before_the_start",
    ),
    (
        "October counted from nought, as month 9",
        "Bool.or(Nat.is_lt(month, 10n), Bool.and(Nat.is_eq(month, 10n),",
        "Bool.or(Nat.is_lt(month, 9n), Bool.and(Nat.is_eq(month, 9n),",
        "a_day_in_2024_before_october_is_before_the_start",
    ),
    (
        "7 October 2024 taken as before the start",
        "Nat.is_lt(day, 7n)",
        "Nat.is_lt(day, 8n)",
        "the_7th_of_october_2024_and_after_is_not_before_the_start",
    ),
    (
        "the year left out of the test for a day before October 2024",
        "Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n),",
        "Bool.and(True{}, Bool.or(Nat.is_lt(month, 10n),",
        "a_day_in_a_later_year_is_not_before_the_start",
    ),
    # The accounts
    (
        "a credit union not excluded",
        "    case CreditUnion{}:\n      True{}",
        "    case CreditUnion{}:\n      False{}",
        "a_credit_union_is_excluded",
    ),
    (
        "a municipal bank not excluded",
        "    case MunicipalBank{}:\n      True{}",
        "    case MunicipalBank{}:\n      False{}",
        "a_municipal_bank_is_excluded",
    ),
    (
        "a national savings bank not excluded",
        "    case NationalSavingsBank{}:\n      True{}",
        "    case NationalSavingsBank{}:\n      False{}",
        "a_national_savings_bank_is_excluded",
    ),
    (
        "a payment that was not an APP scam let in",
        "Bool.not(authorised), Bool.not(scam), Bool.not(holder)",
        "Bool.not(authorised), False{}, Bool.not(holder)",
        "a_payment_that_was_not_an_app_scam_is_not_in_scope",
    ),
    (
        "an account paid from outside the UK taken for one held in it",
        "Bool.not(holder), Bool.not(s_uk), excluded(s_provider)",
        "Bool.not(holder), False{}, excluded(s_provider)",
        "a_payment_from_an_account_not_held_in_the_uk_is_not_in_scope",
    ),
    (
        "an account paid into that is not provided to a service user let in",
        "Bool.not(r_uk), Bool.not(r_user), excluded(r_provider)",
        "Bool.not(r_uk), False{}, excluded(r_provider)",
        "a_payment_into_an_account_not_provided_to_a_service_user_is_not_in_scope",
    ),
    (
        "two tests of the answer put in each other's places",
        "Bool.not(s_uk), excluded(s_provider), controlled",
        "excluded(s_provider), Bool.not(s_uk), controlled",
        "the_test_sending_account_not_held_in_the_uk_is_its_fact",
    ),
    (
        "a sending account the payer does not hold let in",
        "Bool.not(holder)",
        "False{}",
        "a_payment_from_an_account_the_payer_does_not_hold_is_not_in_scope",
    ),
    (
        "a payment into the payer's own account let in",
        "excluded(s_provider), controlled, Bool.not(r_uk)",
        "excluded(s_provider), False{}, Bool.not(r_uk)",
        "a_payment_into_an_account_the_payer_controls_is_not_in_scope",
    ),
    (
        "the test of an account the payer controls turned round",
        "excluded(s_provider), controlled, Bool.not(r_uk)",
        "excluded(s_provider), Bool.not(controlled), Bool.not(r_uk)",
        "the_test_receiving_account_controlled_by_the_payer_is_its_fact",
    ),
    (
        "an account held outside the UK taken for one held in it",
        "controlled, Bool.not(r_uk), Bool.not(r_user)",
        "controlled, False{}, Bool.not(r_user)",
        "a_payment_into_an_account_not_held_in_the_uk_is_not_in_scope",
    ),
    (
        "only the account paid from checked for an excluded firm",
        "Bool.not(r_user), excluded(r_provider)}",
        "Bool.not(r_user), False{}}",
        "a_payment_into_an_account_of_an_excluded_firm_is_not_in_scope",
    ),
    # The codes
    (
        "a payment into an account held outside the UK given no code",
        "Bool.or(not_in_uk, Bool.or(s_not_uk, r_not_uk))",
        "Bool.or(not_in_uk, s_not_uk)",
        "code_iv_is_given_exactly_for_a_payment_outside_the_uk",
    ),
    (
        "a payer who is not a Consumer given code vii, not vi",
        "False{}, not_consumer, Bool.or(not_authorised, Bool.or(not_scam, Bool.or(not_holder, Bool.or(s_excluded, Bool.or(controlled, Bool.or(r_not_user, r_excluded))))))",
        "False{}, False{}, Bool.or(not_consumer, Bool.or(not_authorised, Bool.or(not_scam, Bool.or(not_holder, Bool.or(s_excluded, Bool.or(controlled, Bool.or(r_not_user, r_excluded)))))))",
        "code_vi_is_given_exactly_for_a_payer_who_is_not_a_consumer",
    ),
    (
        "a payment from an account the payer does not hold given no code",
        "Bool.or(not_holder, Bool.or(s_excluded,",
        "Bool.or(False{}, Bool.or(s_excluded,",
        "code_vii_is_given_exactly_for_a_payment_that_is_not_an_app_scam",
    ),
    (
        "a payment into an account of an excluded firm given no code",
        "Bool.or(r_not_user, r_excluded)",
        "Bool.or(r_not_user, False{})",
        "code_vii_is_given_exactly_for_a_payment_that_is_not_an_app_scam",
    ),
    (
        "a private civil dispute given the code for an unlawful purpose",
        "Codes{False{}, unlawful, False{}, False{}, dispute,",
        "Codes{False{}, Bool.or(unlawful, dispute), False{}, False{}, False{},",
        "code_v_is_given_exactly_for_a_private_civil_dispute",
    ),
    (
        "the consumer standard of caution given the code for first-party fraud",
        "caution, late, Bool.or(party, dishonest)",
        "False{}, late, Bool.or(party, Bool.or(dishonest, caution))",
        "code_viii_is_given_exactly_for_the_consumer_standard_of_caution",
    ),
    (
        "a late report given no code",
        "caution, late, Bool.or(party, dishonest)",
        "caution, False{}, Bool.or(party, dishonest)",
        "code_ix_is_given_exactly_for_a_late_report",
    ),
    (
        "claiming dishonestly given no code",
        "caution, late, Bool.or(party, dishonest)",
        "caution, late, party",
        "code_x_is_given_exactly_for_party_to_the_fraud_or_claiming_dishonestly",
    ),
    (
        "party to the fraud given no code",
        "caution, late, Bool.or(party, dishonest)",
        "caution, late, dishonest",
        "code_x_is_given_exactly_for_party_to_the_fraud_or_claiming_dishonestly",
    ),
    (
        "the second payment's code vii dropped when two are put together",
        "Bool.or(a7, b7)",
        "a7",
        "code_vii_of_two_together_is_code_vii_of_either",
    ),
    # Kept, like the enterprise and charity let in together, to show the claims added for a
    # gap refuse it.
    (
        "a code given by two payments cancelled out",
        "case Codes{a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:\n      match b:\n        case Codes{b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:\n          Codes{Bool.or(a1, b1),",
        "case Codes{+a1, a2, a3, a4, a5, a6, a7, a8, a9, a10}:\n      match b:\n        case Codes{+b1, b2, b3, b4, b5, b6, b7, b8, b9, b10}:\n          Codes{Bool.and(Bool.or(a1, b1), Bool.not(Bool.and(a1, b1))),",
        "code_i_of_two_together_is_code_i_of_either",
    ),
    # The claim
    (
        "a payment refused on a ground still reimbursable",
        "Bool.and(assessed, Bool.and(in_scope(consumer, payment), Bool.not(any_ground(grounds_of(payment)))))",
        "Bool.and(assessed, in_scope(consumer, payment))",
        "a_payment_refused_on_a_ground_is_not_reimbursable",
    ),
    (
        "only the first payment of a claim looked at for scope",
        "Bool.or(in_scope(consumer, p), any_in_scope(consumer, rest))",
        "in_scope(consumer, p)",
        "a_claim_with_a_payment_in_scope_goes_on_to_be_assessed",
    ),
    (
        "a payment outside scope reimbursable once the claim is assessed",
        "Bool.and(assessed, Bool.and(in_scope(consumer, payment), Bool.not(any_ground(grounds_of(payment)))))",
        "Bool.and(assessed, Bool.not(any_ground(grounds_of(payment))))",
        "a_payment_outside_scope_is_never_reimbursable",
    ),
    (
        "only the first payment of a claim looked at for being reimbursable",
        "Bool.or(reimbursable(consumer, assessed, p), any_reimbursable(consumer, assessed, rest))",
        "reimbursable(consumer, assessed, p)",
        "an_assessed_claim_with_a_reimbursable_payment_at_any_place_includes_one",
    ),
    (
        "only the first payment of a claim looked at for its codes",
        "both(codes(consumer, p), every_code(consumer, rest))",
        "codes(consumer, p)",
        "each_payment_adds_its_own_codes_wherever_it_is_listed",
    ),
    (
        "a claim with a reimbursable payment rejected anyway",
        "            case True{}:\n              IncludesReimbursable{}",
        "            case True{}:\n              Rejected{}",
        "an_assessed_claim_with_a_reimbursable_payment_includes_one",
    ),
    (
        "a claim going on to be assessed given its payments' codes",
        "    case InScope{}:\n      no_codes()",
        "    case InScope{}:\n      every",
        "a_claim_going_on_to_be_assessed_has_no_code",
    ),
    (
        "a claim that includes a reimbursable payment given the refused payments' codes",
        "    case IncludesReimbursable{}:\n      no_codes()",
        "    case IncludesReimbursable{}:\n      every",
        "a_claim_with_a_reimbursable_payment_has_no_code",
    ),
]
