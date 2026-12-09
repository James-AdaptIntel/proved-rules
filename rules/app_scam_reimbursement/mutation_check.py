#!/usr/bin/env python3
"""Put deliberate errors into copies of MODEL.bend and show that each one is caught.

For every planted mistake, in a temporary copy of this folder: the changed model must
still be a well-formed model, ``bend PROOF.bend`` must refuse it, and at least one worked
example in ``examples.json`` must change.

"Refused" means the proofs as written no longer check against the changed model. On its
own that could mean only that a proof's wording stopped fitting, not that a claim became
false. So each mistake also names a claim in LAWS.bend that the mistake does make false;
that naming is a person's reading, checked here only to the extent that the claim exists.
This tests the claims and examples against the model, not the reading of the reimbursement
rules. Needs bend and Node.

    python3 mutation_check.py
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent

MODULE = "app_scam_reimbursement.mjs"

# The keys a worked example carries that are not facts given to the rule.
NOT_FACTS = ("name", "source", "working", "expect", "payment_defaults")

# How many mistakes are tried at once, each in its own copy of the folder.
AT_ONCE = 3

# Seconds allowed for any one command.
TIME_LIMIT = 300

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and a claim in LAWS.bend that the mistake makes false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # Dates and the time limit
    (
        "a year counted as ten months",
        "Nat.mul(year, 12n)",
        "Nat.mul(year, 10n)",
        "every_month_of_an_earlier_year_is_counted_first",
    ),
    (
        "twelve months for thirteen",
        "Nat.add(13n, months(year, month))",
        "Nat.add(12n, months(year, month))",
        "in_the_thirteenth_month_the_day_of_the_month_decides",
    ),
    (
        "fourteen months for thirteen",
        "Nat.add(13n, months(year, month))",
        "Nat.add(14n, months(year, month))",
        "after_the_thirteenth_month_a_report_is_late",
    ),
    (
        "the day of the month ignored in the thirteenth month",
        "Bool.and(Nat.is_eq(month_a, month_b), Nat.is_le(day_a, day_b))",
        "Nat.is_eq(month_a, month_b)",
        "in_the_thirteenth_month_the_day_of_the_month_decides",
    ),
    (
        "the last day of the limit treated as late",
        "Nat.is_le(day_a, day_b)",
        "Nat.is_lt(day_a, day_b)",
        "in_the_thirteenth_month_the_day_of_the_month_decides",
    ),
    (
        "time runs from the earliest payment, not the final one",
        "    case True{}:\n      b\n    case False{}:\n      a",
        "    case True{}:\n      a\n    case False{}:\n      b",
        "time_runs_from_the_final_payment",
    ),
    (
        "time runs from the payment listed first",
        "within(reported, last_of(rest, made_on(p)))",
        "within(reported, made_on(p))",
        "time_runs_from_the_final_payment",
    ),
    # The start
    (
        "the start put at 8 October 2024",
        "Nat.is_lt(day, 7n)",
        "Nat.is_lt(day, 8n)",
        "the_7th_of_october_2024_and_after_is_not_before_the_start",
    ),
    (
        "the start put at 6 October 2024",
        "Nat.is_lt(day, 7n)",
        "Nat.is_lt(day, 6n)",
        "a_day_in_october_2024_before_the_7th_is_before_the_start",
    ),
    (
        "the start put in September 2024",
        "Nat.is_lt(month, 10n)",
        "Nat.is_lt(month, 9n)",
        "a_day_in_2024_before_october_is_before_the_start",
    ),
    (
        "the start put in 2025",
        "Bool.or(Nat.is_lt(year, 2024n), Bool.and(Nat.is_eq(year, 2024n),",
        "Bool.or(Nat.is_lt(year, 2025n), Bool.and(Nat.is_eq(year, 2025n),",
        "a_day_later_in_2024_is_not_before_the_start",
    ),
    (
        "a payment before the start still reimbursable",
        "Bool.not(timely), before_the_start(made)}",
        "Bool.not(timely), False{}}",
        "a_payment_before_the_start_is_not_reimbursable",
    ),
    # Each payment
    (
        "a payment made while vulnerable refused for lack of caution",
        "Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable)))",
        "Bool.and(negligent, Bool.not(lifted))",
        "but_not_a_payment_made_while_the_victim_was_vulnerable",
    ),
    (
        "the exception never lifted from the other payments of the claim",
        "Bool.and(negligent, Bool.not(Bool.or(lifted, vulnerable)))",
        "Bool.and(negligent, Bool.not(vulnerable))",
        "nor_any_payment_once_the_exception_is_lifted",
    ),
    (
        "the exception lifted without a material impact",
        "          Bool.and(vulnerable, impact)",
        "          vulnerable",
        "a_payment_without_material_impact_lifts_nothing",
    ),
    (
        "the exception never lifted",
        "Bool.or(lifts(p), lifted(rest))",
        "lifted(rest)",
        "one_payment_made_while_vulnerable_with_material_impact_lifts_the_exception",
    ),
    (
        "being party to the fraud not a ground",
        "party, dishonest, dispute, unlawful, Bool.not(timely)",
        "False{}, dishonest, dispute, unlawful, Bool.not(timely)",
        "being_party_to_the_fraud_refuses_a_payment",
    ),
    (
        "a dishonest claim named but still reimbursable",
        "Bool.or(party_to_the_fraud, Bool.or(claiming_dishonestly, Bool.or(private_civil_dispute,",
        "Bool.or(party_to_the_fraud, Bool.or(False{}, Bool.or(private_civil_dispute,",
        "claiming_dishonestly_refuses_a_payment",
    ),
    (
        "a private civil dispute named but still reimbursable",
        "Bool.or(private_civil_dispute, Bool.or(unlawful_purpose,",
        "Bool.or(False{}, Bool.or(unlawful_purpose,",
        "a_private_civil_dispute_refuses_a_payment",
    ),
    (
        "an unlawful purpose named but still reimbursable",
        "Bool.or(unlawful_purpose, Bool.or(reported_late, before_7_october_2024))",
        "Bool.or(False{}, Bool.or(reported_late, before_7_october_2024))",
        "an_unlawful_purpose_refuses_a_payment",
    ),
    (
        "a late claim still reimbursable",
        "Bool.or(unlawful_purpose, Bool.or(reported_late, before_7_october_2024))",
        "Bool.or(unlawful_purpose, before_7_october_2024)",
        "no_payment_of_a_late_claim_is_reimbursable",
    ),
    (
        "two grounds given each other's names",
        "party, dishonest, dispute, unlawful, Bool.not(timely)",
        "dishonest, party, dispute, unlawful, Bool.not(timely)",
        "each_ground_is_named_for_its_own_test",
    ),
    # What each firm was sent
    (
        "a payment that is not reimbursable still counted",
        "if_so(reimbursable(lifted, timely, Payment{made, pence, firm, found}), pence)",
        "pence",
        "a_payment_that_is_not_reimbursable_counts_for_nothing",
    ),
    (
        "every payment counted to the first receiving firm",
        "add_to(firm_of(p), counted(lifted, timely, p)",
        "add_to(0n, counted(lifted, timely, p)",
        "each_firms_figure_is_the_reimbursable_payments_sent_to_it",
    ),
    (
        "the reimbursable payments counted as the payments that are not",
        "if_so(Bool.not(reimbursable(lifted, timely, Payment{made, pence, firm, found})), pence)",
        "if_so(reimbursable(lifted, timely, Payment{made, pence, firm, found}), pence)",
        "every_penny_claimed_is_reimbursable_or_not",
    ),
    (
        "everything claimed treated as reimbursable when measured against the maximum",
        "  total(sent(reported, payments))",
        "  claimed(payments)",
        "the_reimbursable_payments_of_a_claim",
    ),
    # The amount
    (
        "the maximum ignored",
        "Nat.min(value, maximum)",
        "value",
        "never_more_than_the_maximum",
    ),
    (
        "the excess taken before the maximum",
        "def amount(barred: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, value: Nat) -> Nat:\n  Nat.sub(capped(maximum, value), excess_allowed(barred, maximum_excess, chosen))",
        "def amount(barred: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, value: Nat) -> Nat:\n  capped(maximum, Nat.sub(value, excess_allowed(barred, maximum_excess, chosen)))",
        "at_or_above_the_maximum_the_excess_comes_off_the_maximum",
    ),
    (
        "an excess taken where the excess is barred",
        "    case True{}:\n      0n",
        "    case True{}:\n      Nat.min(chosen, maximum_excess)",
        "where_the_excess_is_barred_none_is_taken",
    ),
    (
        "an excess above the maximum excess allowed",
        "Nat.min(chosen, maximum_excess)",
        "chosen",
        "the_excess_is_never_more_than_the_maximum_excess",
    ),
    (
        "the excess barred though vulnerability did not affect the victim",
        "          Bool.and(vulnerable, affected)",
        "          vulnerable",
        "a_payment_where_vulnerability_did_not_affect_the_victim_bars_nothing",
    ),
    (
        "the excess never barred",
        "Bool.or(bars(p), barred(rest))",
        "barred(rest)",
        "one_payment_made_while_vulnerable_and_affected_bars_the_excess",
    ),
    (
        "the part above the maximum taken the wrong way round",
        "Nat.sub(value, maximum)",
        "Nat.sub(maximum, value)",
        "the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments",
    ),
    (
        "the excess taken not limited to the payments",
        "Nat.min(excess_allowed(barred, maximum_excess, chosen), capped(maximum, total(sent)))",
        "excess_allowed(barred, maximum_excess, chosen)",
        "the_payment_the_excess_and_the_part_above_the_maximum_make_the_reimbursable_payments",
    ),
    # The firm's own figures
    (
        "the part of the excess not allowed left out",
        "Nat.sub(chosen, excess_allowed(barred, maximum_excess, chosen))",
        "0n",
        "the_excess_entered_is_the_part_allowed_and_the_part_not",
    ),
    (
        "the warning of an excess above the maximum given where the excess is barred",
        "Bool.and(Bool.not(barred), Nat.is_lt(maximum_excess, chosen))",
        "Nat.is_lt(maximum_excess, chosen)",
        "an_excess_above_the_maximum_excess_is_cut_down_to_it",
    ),
    (
        "no warning of an excess above the maximum",
        "Bool.and(Bool.not(barred), Nat.is_lt(maximum_excess, chosen))",
        "False{}",
        "with_neither_warning_the_excess_entered_is_allowed_in_full",
    ),
    (
        "the warning of a barred excess given where it is not barred",
        "Bool.and(barred, Nat.is_lt(0n, chosen))",
        "Nat.is_lt(0n, chosen)",
        "an_excess_where_it_is_barred_is_not_allowed_at_all",
    ),
    (
        "no warning of an excess entered where it is barred",
        "Bool.and(barred, Nat.is_lt(0n, chosen))",
        "False{}",
        "with_neither_warning_the_excess_entered_is_allowed_in_full",
    ),
    (
        "paying more shown as paying less",
        "Nat.sub(actual, ruled)",
        "Nat.sub(ruled, actual)",
        "a_figure_and_its_shortfall_are_the_ruled_figure_and_the_overshoot",
    ),
    (
        "a figure below the rules' said to agree with them",
        "Nat.is_eq(actual, ruled)",
        "Nat.is_le(actual, ruled)",
        "a_figure_that_agrees_is_the_ruled_figure",
    ),
    # The receiving firms' contributions
    (
        "the receiving firms share with no deduction",
        "amount(barred, maximum, maximum_excess, maximum_excess, value)",
        "amount(barred, maximum, maximum_excess, 0n, value)",
        "on_any_other_claim_the_firms_share_it_less_the_maximum_excess",
    ),
    (
        "the deduction made where the excess is barred",
        "shared(barred, maximum, maximum_excess, total(sent))",
        "shared(False{}, maximum, maximum_excess, total(sent))",
        "where_the_excess_is_barred_the_firms_share_the_payments_up_to_the_maximum",
    ),
    (
        "the receiving firms pay the whole between them, not half",
        "times_over(48n, base, sent, Nat.mul(2n, 1n+v))",
        "times_over(48n, base, sent, 1n+v)",
        "a_firm_sent_the_whole_claim_owes_half",
    ),
    (
        "a third for a half",
        "times_over(48n, base, sent, Nat.mul(2n, 1n+v))",
        "times_over(48n, base, sent, Nat.mul(3n, 1n+v))",
        "a_firm_sent_the_whole_claim_owes_half",
    ),
    (
        "a penny added to every contribution",
        "times_over(48n, base, sent, Nat.mul(2n, 1n+v))",
        "1n+times_over(48n, base, sent, Nat.mul(2n, 1n+v))",
        "no_firm_is_asked_for_more_than_its_proportion_of_half",
    ),
    (
        "a step of the sharing dropped",
        "      Nat.add(Nat.mul(times_over(fewer, Nat.div(base, 2n), sent, divisor), 2n),\n        Nat.div(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), Nat.mul(Nat.mod(base, 2n), sent)), divisor))",
        "      Nat.mul(times_over(fewer, Nat.div(base, 2n), sent, divisor), 2n)",
        "worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same",
    ),
    (
        "the sending firm shown as bearing the whole payment",
        "Nat.sub(required(barred, maximum, maximum_excess, chosen, sent), total(owed(barred, maximum, maximum_excess, sent)))",
        "required(barred, maximum, maximum_excess, chosen, sent)",
        "what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment",
    ),
    # Linked claims
    (
        "the earlier excess left out of what the earlier claims used",
        "Nat.sub(maximum, Nat.add(paid_before, excess_before))",
        "Nat.sub(maximum, paid_before)",
        "linked_claims_are_paid_as_their_payments_together_up_to_one_maximum",
    ),
    (
        "what the earlier claims were paid left out of what they used",
        "Nat.sub(maximum, Nat.add(paid_before, excess_before))",
        "Nat.sub(maximum, excess_before)",
        "a_linked_claim_keeps_the_claims_within_the_one_maximum",
    ),
    (
        "a pound of excess taken on every linked claim",
        "required(True{}, maximum_left(maximum, paid_before, excess_before), 0n, 0n, sent(reported, payments))",
        "required(False{}, maximum_left(maximum, paid_before, excess_before), 100n, 100n, sent(reported, payments))",
        "a_linked_claim_is_paid_up_to_what_is_left_of_the_maximum_with_no_new_excess",
    ),
    (
        "the excess entered on a linked claim allowed up to 100 pounds",
        "excess_allowed(True{}, 0n, chosen)",
        "excess_allowed(False{}, 10000n, chosen)",
        "no_excess_is_allowed_on_a_linked_claim",
    ),
    (
        "the warning of an excess above the maximum excess given on a linked claim",
        "    case True{}:\n      False{}\n    case False{}:\n      excess_over_the_limit(barred, maximum_excess, chosen)",
        "    case True{}:\n      excess_over_the_limit(barred, maximum_excess, chosen)\n    case False{}:\n      excess_over_the_limit(barred, maximum_excess, chosen)",
        "on_a_linked_claim_no_warning_of_an_excess_above_the_maximum_excess_is_given",
    ),
    (
        "a deduction made from what the firms share on a linked claim",
        "owed(True{}, maximum_left(maximum, paid_before, excess_before), 0n, sent(reported, payments))",
        "owed(False{}, maximum_left(maximum, paid_before, excess_before), 100n, sent(reported, payments))",
        "on_a_linked_claim_the_firms_share_what_is_paid",
    ),
    (
        "the linked-claim warning given on claims that are not linked",
        "Bool.and(linked, Nat.is_lt(0n, chosen))",
        "Bool.and(Bool.not(linked), Nat.is_lt(0n, chosen))",
        "a_claim_that_is_not_linked_is_not_flagged",
    ),
    (
        "earlier claims exactly at the maximum flagged",
        "Nat.is_lt(maximum, Nat.add(paid_before, excess_before))",
        "Nat.is_le(maximum, Nat.add(paid_before, excess_before))",
        "earlier_claims_within_the_maximum_are_not_flagged",
    ),
    (
        "an earlier excess exactly at the maximum excess flagged",
        "Nat.is_lt(maximum_excess, excess_before)",
        "Nat.is_le(maximum_excess, excess_before)",
        "an_earlier_excess_within_the_maximum_excess_is_not_flagged",
    ),
    (
        "what is paid on the linked claim left out of the total across the claims",
        "Nat.add(paid_before, linked_to_victim(reported, payments, maximum, paid_before, excess_before))",
        "Nat.add(paid_before, linked_over_maximum(reported, payments, maximum, paid_before, excess_before))",
        "a_linked_claim_keeps_the_claims_within_the_one_maximum",
    ),
    (
        "a linked claim's part above the maximum measured against the whole maximum",
        "above_maximum(maximum_left(maximum, paid_before, excess_before), value(reported, payments))",
        "above_maximum(maximum, value(reported, payments))",
        "every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum",
    ),
    # Money recovered
    (
        "the receiving firm's half not held to its contribution",
        "Nat.min(Nat.div(recovered, 2n), contribution)",
        "Nat.div(recovered, 2n)",
        "the_receiving_firm_never_gets_back_more_than_it_paid",
    ),
    (
        "a third of what is recovered to the receiving firm",
        "Nat.div(recovered, 2n)",
        "Nat.div(recovered, 3n)",
        "while_half_is_within_its_contribution_the_receiving_firm_gets_half",
    ),
    (
        "the sending firm held to all it paid the victim, not to what it bore",
        "Nat.sub(required, contribution))",
        "required)",
        "the_sending_firm_never_gets_back_more_than_it_bore",
    ),
    (
        "the sending firm given the whole of the rest",
        "Nat.min(Nat.sub(recovered, returned_to_receiving(True{}, recovered, contribution)), Nat.sub(required, contribution))",
        "Nat.sub(recovered, returned_to_receiving(True{}, recovered, contribution))",
        "once_all_that_was_paid_is_recovered_the_sending_firm_has_back_what_it_bore",
    ),
    (
        "half to the sending firm before the victim is paid",
        "    case False{}:\n      0n\n    case True{}:\n      Nat.min(Nat.sub(recovered,",
        "    case False{}:\n      Nat.div(recovered, 2n)\n    case True{}:\n      Nat.min(Nat.sub(recovered,",
        "before_the_victim_is_paid_nothing_goes_to_the_sending_firm",
    ),
    (
        "half to the receiving firm before the victim is paid",
        "    case False{}:\n      0n\n    case True{}:\n      Nat.min(Nat.div(recovered, 2n), contribution)",
        "    case False{}:\n      Nat.div(recovered, 2n)\n    case True{}:\n      Nat.min(Nat.div(recovered, 2n), contribution)",
        "before_the_victim_is_paid_nothing_goes_to_the_receiving_firm",
    ),
    (
        "the victim given the sending firm's part as well",
        "Nat.sub(Nat.sub(recovered, returned_to_receiving(paid, recovered, contribution)), returned_to_sending(paid, recovered, required, contribution))",
        "Nat.sub(recovered, returned_to_receiving(paid, recovered, contribution))",
        "nothing_recovered_is_lost_or_made",
    ),
]


def _run(command: list[str], cwd: Path, stdin: str = "") -> subprocess.CompletedProcess[str]:
    # A run that does not finish is an error here, never counted as a mistake caught.
    return subprocess.run(command, cwd=cwd, input=stdin, capture_output=True, text=True, check=False, timeout=TIME_LIMIT)


def _facts(defaults: dict, case: dict) -> dict:
    """A worked example as the facts given to the rule: the defaults with the case's own
    facts written over them, and ``payment_defaults`` written beneath every payment."""
    facts = {**defaults, **case}
    beneath = facts.get("payment_defaults", {})
    facts["payments"] = [{**beneath, **payment} for payment in facts["payments"]]
    return {fact: value for fact, value in facts.items() if fact not in NOT_FACTS}


def _changed(result: dict, expect: dict) -> bool:
    answer = result.get("answer", {})
    return any(answer.get(fact) != wanted for fact, wanted in expect.items())


def _wrong_examples(folder: Path) -> int:
    examples = json.loads((folder / "examples.json").read_text())
    inputs = [_facts(examples["defaults"], case) for case in examples["cases"]]
    build = _run(["bend", "MODEL.bend", "-o", MODULE], folder)
    if build.returncode:
        raise RuntimeError(f"the mutant did not build: {build.stderr}")
    answers = _run(["node", "run_model.mjs"], folder, json.dumps(inputs))
    if answers.returncode:
        raise RuntimeError(f"the mutant did not run: {answers.stderr}")
    pairs = zip(json.loads(answers.stdout), examples["cases"], strict=True)
    return sum(_changed(result, case["expect"]) for result, case in pairs)


def _not_refused(proofs: subprocess.CompletedProcess[str]) -> str:
    """How a proofs run that was not a refusal ended. Only a run that finished cleanly and
    printed that every proof checks is called PASSED; anything else is a run that broke,
    reported with what the tool said so that it can be looked into."""
    if proofs.returncode == 0 and "ALL PROOFS CHECK" in proofs.stdout:
        return "PASSED"
    lines = (proofs.stderr or proofs.stdout).splitlines()[:6]
    said = " | ".join(line.strip() for line in lines if line.strip())[:600]
    return (
        f"NEITHER REFUSED NOR PASSED (the run ended with code {proofs.returncode}"
        f" and said: {said or 'nothing'})"
    )


def _check(number: int, mutant: tuple[str, str, str, str], scratch: Path) -> tuple[bool, str]:
    name, old, new, false_claim = mutant
    folder = scratch / f"mutant{number}"
    shutil.copytree(HERE, folder, ignore=shutil.ignore_patterns("__pycache__", ".pytest_cache"))
    model = folder / "MODEL.bend"
    source = model.read_text()
    if source.count(old) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in MODEL.bend once")
    if f"law {false_claim}:" not in (folder / "LAWS.bend").read_text():
        raise RuntimeError(f"{name}: there is no claim called {false_claim}")
    model.write_text(source.replace(old, new))
    sound = _run(["bend", "MODEL.bend", "--check-only"], folder)
    if "ALL PROOFS CHECK" not in sound.stdout:
        raise RuntimeError(f"{name}: the changed model is not a well-formed model\n{sound.stdout}")
    proofs = _run(["bend", "PROOF.bend"], folder)
    # Refused means a proof was found not to check, at a named place in PROOF.bend. A run
    # that fails some other way, such as a file that is not there, is not a refusal.
    refused = (
        proofs.returncode != 0
        and "ALL PROOFS CHECK" not in proofs.stdout
        and "SOME PROOFS FAIL" in proofs.stderr
        and "Location:" in proofs.stderr
    )
    wrong = _wrong_examples(folder)
    shutil.rmtree(folder, ignore_errors=True)
    verdict = "refused" if refused else _not_refused(proofs)
    return refused and wrong > 0, f"{name}: proofs {verdict}, {wrong} worked examples changed"


def main() -> int:
    if not MUTANTS:
        print("there are no planted mistakes to try, so nothing was shown")
        return 1
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(AT_ONCE) as pool:
        results = list(pool.map(lambda numbered: _check(*numbered, Path(scratch)), enumerate(MUTANTS)))
    for _, line in results:
        print(line)
    caught = [ok for ok, _ in results]
    print(f"{sum(caught)} of {len(MUTANTS)} caught")
    return 0 if all(caught) else 1


if __name__ == "__main__":
    sys.exit(main())
