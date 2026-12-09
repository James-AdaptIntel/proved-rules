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
rules. The model is a layer over the Faster Payments model, whose files are copied beside
it; mistakes are planted in this rule's layer only. Needs bend and Node.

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

MODULE = "chaps_scam_reimbursement.mjs"

# The keys a worked example carries that are not facts given to the rule.
NOT_FACTS = ("name", "source", "working", "expect", "payment_defaults")

# The neighbouring rule whose files this one imports.
SHARED = "app_scam_reimbursement"

# How many mistakes are tried at once, each in its own copy of the folder.
AT_ONCE = 3

# Seconds allowed for any one command.
TIME_LIMIT = 300

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and a claim in LAWS.bend that the mistake makes false.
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
        "F.owed(False{}, F.maximum_left(maximum, paid_before, excess_before), 10000n, sent(reported, payments))",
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
]


def _run(
    command: list[str], cwd: Path, stdin: str = ""
) -> subprocess.CompletedProcess[str]:
    # A run that does not finish is an error here, never counted as a mistake caught.
    return subprocess.run(
        command,
        cwd=cwd,
        input=stdin,
        capture_output=True,
        text=True,
        check=False,
        timeout=TIME_LIMIT,
    )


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


def _check(
    number: int, mutant: tuple[str, str, str, str], scratch: Path
) -> tuple[bool, str]:
    name, old, new, false_claim = mutant
    folder = scratch / f"mutant{number}" / HERE.name
    shutil.copytree(
        HERE, folder, ignore=shutil.ignore_patterns("__pycache__", ".pytest_cache")
    )
    # The files of the neighbouring rule that this one imports, kept beside the copy.
    (folder.parent / SHARED).mkdir()
    for shared in (HERE.parent / SHARED).glob("*.bend"):
        shutil.copy(shared, folder.parent / SHARED / shared.name)
    model = folder / "MODEL.bend"
    source = model.read_text()
    if source.count(old) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in MODEL.bend once")
    if f"law {false_claim}:" not in (folder / "LAWS.bend").read_text():
        raise RuntimeError(f"{name}: there is no claim called {false_claim}")
    model.write_text(source.replace(old, new))
    sound = _run(["bend", "MODEL.bend", "--check-only"], folder)
    if "ALL PROOFS CHECK" not in sound.stdout:
        raise RuntimeError(
            f"{name}: the changed model is not a well-formed model\n{sound.stdout}"
        )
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
    shutil.rmtree(folder.parent, ignore_errors=True)
    verdict = "refused" if refused else _not_refused(proofs)
    return (
        refused and wrong > 0,
        f"{name}: proofs {verdict}, {wrong} worked examples changed",
    )


def main() -> int:
    if not MUTANTS:
        print("there are no planted mistakes to try, so nothing was shown")
        return 1
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(AT_ONCE) as pool:
        results = list(
            pool.map(
                lambda numbered: _check(*numbered, Path(scratch)), enumerate(MUTANTS)
            )
        )
    for _, line in results:
        print(line)
    caught = [ok for ok, _ in results]
    print(f"{sum(caught)} of {len(MUTANTS)} caught")
    return 0 if all(caught) else 1


if __name__ == "__main__":
    sys.exit(main())
