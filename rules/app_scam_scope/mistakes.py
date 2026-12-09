"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/app_scam_scope`` from the top of the library,
which says what "caught" means.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The payer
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
        "exactly two million euros taken as over the limit",
        "Bool.and(Nat.is_eq(whole, 2n), Nat.is_eq(left_over, 0n))",
        "Bool.and(Nat.is_eq(whole, 3n), Nat.is_eq(left_over, 0n))",
        "exactly_2_million_does_not_exceed_2_million",
    ),
    (
        "a cent over two million euros let in",
        "Nat.is_eq(left_over, 0n)",
        "Nat.is_lt(left_over, 2n)",
        "a_cent_over_2_million_exceeds_2_million",
    ),
    (
        "a charity with exactly one million pounds let in",
        "Nat.is_eq(whole, 0n)",
        "Nat.is_lt(whole, 2n)",
        "a_million_or_more_is_not_less_than_1_million",
    ),
    # The start
    (
        "7 October 2024 taken as before the start",
        "Nat.is_lt(day, 7n)",
        "Nat.is_lt(day, 8n)",
        "the_7th_of_october_2024_and_after_is_not_before_the_start",
    ),
    # The accounts
    (
        "a credit union not excluded",
        "    case CreditUnion{}:\n      True{}",
        "    case CreditUnion{}:\n      False{}",
        "a_credit_union_is_excluded",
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
        "an account held outside the UK taken for one held in it",
        "controlled, Bool.not(r_uk), Bool.not(r_user)",
        "controlled, False{}, Bool.not(r_user)",
        "a_payment_into_an_account_not_held_in_the_uk_is_not_in_scope",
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
        "False{}, not_consumer, Bool.or(not_authorised, Bool.or(not_scam, controlled))",
        "False{}, False{}, Bool.or(not_consumer, Bool.or(not_authorised, Bool.or(not_scam, controlled)))",
        "code_vi_is_given_exactly_for_a_payer_who_is_not_a_consumer",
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
]
