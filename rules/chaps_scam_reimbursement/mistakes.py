"""The mistakes planted in this rule to show that its claims and worked examples catch them.

Run them with ``python3 mutation_check.py rules/chaps_scam_reimbursement`` from the top of the library, which
says what "caught" means.  Mistakes are planted in this rule's layer only; the Faster
Payments model beneath it is that rule's to test.
"""

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and the claim in LAWS.bend it is said to make false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The one difference from the Faster Payments rule
    (
        "vulnerability at a payment left to save it",
        "F.Found{negligent, party, dishonest, dispute, unlawful, False{}, False{}, False{}}",
        "F.Found{negligent, party, dishonest, dispute, unlawful, vulnerable, False{}, False{}}",
        "under_the_chaps_rule_vulnerability_at_a_payment_does_not_by_itself_save_it",
    ),
    (
        "the exception looked for after the findings are set aside",
        "F.tally(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))",
        "F.tally(F.lifted(all_plain(payments)), F.in_time(reported, payments), all_plain(payments))",
        "where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts",
    ),
    (
        "each payment marked as the Faster Payments rule marks it",
        "F.each_reimbursable(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))",
        "F.each_reimbursable(F.lifted(payments), F.in_time(reported, payments), payments)",
        "that_payment_is_marked_not_reimbursable",
    ),
    (
        "each ground given as the Faster Payments rule gives it",
        "F.each_grounds(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))",
        "F.each_grounds(F.lifted(payments), F.in_time(reported, payments), payments)",
        "and_the_ground_given_is_the_consumer_standard_of_caution",
    ),
    (
        "what is not reimbursable added up as the Faster Payments rule does",
        "F.refused(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))",
        "F.refused(F.lifted(payments), F.in_time(reported, payments), payments)",
        "every_penny_claimed_is_reimbursable_or_not",
    ),
    # The amount and the contributions
    (
        "the exception never lifted when what is not reimbursable is added up",
        "F.refused(F.lifted(payments), F.in_time(reported, payments), all_plain(payments))",
        "F.refused(False{}, F.in_time(reported, payments), all_plain(payments))",
        "where_the_exception_is_lifted_the_same_is_not_reimbursable",
    ),
    (
        "an excess taken where it is barred",
        "F.required(F.barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))",
        "F.required(False{}, maximum, maximum_excess, chosen, sent(reported, payments))",
        "the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments",
    ),
    (
        "the part above the maximum measured from nothing",
        "F.above_maximum(maximum, value(reported, payments))",
        "F.above_maximum(0n, value(reported, payments))",
        "the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments",
    ),
    (
        "the receiving firms share the payment with nothing deducted",
        "F.owed(F.barred(payments), maximum, maximum_excess, sent(reported, payments))",
        "F.owed(F.barred(payments), maximum, 0n, sent(reported, payments))",
        "the_sending_firm_bears_at_least_half",
    ),
    (
        "what the sending firm bears worked out with no excess",
        "F.borne(F.barred(payments), maximum, maximum_excess, chosen, sent(reported, payments))",
        "F.borne(F.barred(payments), maximum, maximum_excess, 0n, sent(reported, payments))",
        "what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment",
    ),
    # Linked claims
    (
        "a linked claim given the whole maximum again",
        "F.required(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))",
        "F.required(True{}, maximum, 0n, 0n, sent(reported, payments))",
        "a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess",
    ),
    (
        "a linked claim's part above the maximum measured against the whole maximum",
        "F.above_maximum(F.maximum_left(maximum, paid_before, excess_before), value(reported, payments))",
        "F.above_maximum(maximum, value(reported, payments))",
        "every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum",
    ),
    (
        "a deduction made from what the firms share on a linked claim",
        "F.owed(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, sent(reported, payments))",
        "F.owed(False{}, F.maximum_left(maximum, paid_before, excess_before), 100n, sent(reported, payments))",
        "on_a_linked_claim_the_firms_share_what_is_paid",
    ),
    (
        "the firms of a linked claim sharing as if the whole maximum were left",
        "F.total(linked_firms_owe(reported, payments, maximum, paid_before, excess_before))",
        "F.total(firms_owe(reported, payments, maximum, 0n))",
        "on_a_linked_claim_too_the_sending_firm_bears_at_least_half",
    ),
    (
        "the sending firm of a linked claim shown as bearing all of it",
        "F.borne(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))",
        "F.required(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))",
        "on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment",
    ),
    (
        "an excess taken on a linked claim",
        "F.excess_off(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))",
        "F.excess_off(False{}, F.maximum_left(maximum, paid_before, excess_before), 2n, 2n, sent(reported, payments))",
        "no_excess_is_taken_on_a_linked_claim",
    ),
    # A claim on a receiving firm where the victim was paid short
    (
        "a claim for the full contribution agrees though the victim was paid short",
        "F.claim_agrees(paid, required, claimed, owes)",
        "F.agrees(claimed, owes)",
        "no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short",
    ),
    (
        "what the victim was paid left out of the comparison",
        "F.claim_agrees(paid, required, claimed, owes)",
        "F.claim_agrees(F.Omitted{}, required, claimed, owes)",
        "no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short",
    ),
    # Money recovered where the victim was paid short
    (
        "rule 6.3 applied only while the victim is paid short",
        "F.rule_6_3_applies(paid, required)",
        "F.paid_short(paid, required)",
        "rule_6_3_does_not_apply_while_the_victim_is_paid_short",
    ),
    (
        "money coming back to a victim paid in part treated as a sharing",
        "F.within_the_loss(paid, required, recovered, value)",
        "F.rule_6_3_applies(paid, required)",
        "up_to_what_a_victim_paid_in_part_lost_money_back_is_answered",
    ),
    # Money recovered
    (
        "less than what was paid treated as all of it",
        "Nat.is_le(required, recovered)",
        "Nat.is_le(recovered, required)",
        "once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest",
    ),
    (
        "the receiving firm given nothing back",
        "def back_to_receiving(contribution: Nat) -> Nat:\n  contribution",
        "def back_to_receiving(contribution: Nat) -> Nat:\n  0n",
        "once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest",
    ),
    (
        "the sending firm given back all it paid",
        "Nat.sub(required, contribution)",
        "required",
        "once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest",
    ),
    (
        "the victim given all that is recovered",
        "Nat.sub(recovered, required)",
        "recovered",
        "once_all_that_was_paid_is_recovered_each_firm_gets_back_what_it_paid_and_the_victim_the_rest",
    ),
    # The figures on file
    (
        'the figures on file begin a day late',
        'Nat.is_le(7n, day)',
        'Nat.is_le(8n, day)',
        'the_figures_on_file_cover_the_7th_of_october_2024_and_after',
    ),
    (
        'the day test turned round, so October 2024 before the 7th is covered',
        'Nat.is_le(7n, day)',
        'Nat.is_le(day, 7n)',
        'no_figures_are_on_file_for_a_claim_reported_in_october_2024_before_the_7th',
    ),
    (
        'the year test turned round, so the years before 2024 are covered',
        'Nat.is_lt(2024n, year)',
        'Nat.is_lt(year, 2024n)',
        'no_figures_are_on_file_for_a_claim_reported_in_an_earlier_year',
    ),
    (
        'the Maximum Reimbursement Amount read as 84,000 pounds',
        'Nat.mul(85n, Nat.mul(F.a_thousand(), pound))',
        'Nat.mul(84n, Nat.mul(F.a_thousand(), pound))',
        'the_maximum_on_file_is_85000_pounds',
    ),
    (
        'the Maximum Claim Excess read as 50 pounds',
        'F.on_file_if(figures_cover(reported), Nat.mul(100n, pound))',
        'F.on_file_if(figures_cover(reported), Nat.mul(50n, pound))',
        'the_maximum_excess_on_file_is_100_pounds',
    ),
    (
        'the Maximum Reimbursement Amount used for the Maximum Claim Excess',
        'F.used(figure, maximum_excess_on_file(reported, pound))',
        'F.used(figure, maximum_on_file(reported, pound))',
        'a_maximum_excess_left_out_is_the_maximum_excess_given_as_on_file',
    ),
    (
        'a figure left out refused where it is on file, and answered where none is',
        'F.known(figure, figures_cover(reported))',
        'F.known(figure, Bool.not(figures_cover(reported)))',
        'a_figure_left_out_is_refused_where_none_is_on_file',
    ),
]
