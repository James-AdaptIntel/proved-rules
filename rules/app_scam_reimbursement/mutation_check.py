#!/usr/bin/env python3
"""Put deliberate errors into copies of MODEL.bend and show that each one is caught.

For every mutant, in a temporary copy of this folder: the changed model must still be a
well-formed model, ``bend PROOF.bend`` must refuse it, and at least one worked example in
``examples.json`` must change.

"Refused" means the proofs as written no longer check against the changed model. On its
own that could mean only that a proof's wording stopped fitting, not that a claim became
false. So each mutant also names a claim in LAWS.bend that the mistake does make false;
that naming is a person's reading, checked here only to the extent that the claim exists.
This tests the laws and examples against the model, not the reading of the reimbursement
rules. Needs bend and Node.

    python3 mutation_check.py
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent

MODULE = "app_scam_reimbursement.mjs"

# The keys a worked example carries that are not facts given to the rule.
NOT_FACTS = ("name", "source", "working", "expect")

# (what the error is, the model text it replaces, the replacement)
# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and a claim in LAWS.bend that the mistake makes false.
MUTANTS: list[tuple[str, str, str, str]] = [
    (
        "a vulnerable victim refused for lack of caution",
        "Bool.and(negligent, Bool.not(vulnerable))",
        "negligent",
        "a_vulnerable_victim_is_not_refused_for_lack_of_caution",
    ),
    (
        "an unlawful purpose still reimbursed",
        "Bool.or(unlawful, late)",
        "late",
        "an_unlawful_purpose_refuses",
    ),
    (
        "a late report still reimbursed",
        "Bool.or(unlawful, late)",
        "unlawful",
        "a_report_after_13_months_refuses",
    ),
    (
        "a private civil dispute still reimbursed",
        "Bool.or(fraud, Bool.or(dispute, Bool.or(unlawful, late)))",
        "Bool.or(fraud, Bool.or(unlawful, late))",
        "a_private_civil_dispute_refuses",
    ),
    (
        "fraud by the victim excused when vulnerable",
        "    case Found{vulnerable, negligent, fraud, dispute, unlawful, late}:\n      Bool.not(Bool.or(caution_exception(negligent, vulnerable), Bool.or(fraud, Bool.or(dispute, Bool.or(unlawful, late)))))",
        "    case Found{+vulnerable, negligent, fraud, dispute, unlawful, late}:\n      Bool.not(Bool.or(caution_exception(negligent, vulnerable), Bool.or(Bool.and(fraud, Bool.not(vulnerable)), Bool.or(dispute, Bool.or(unlawful, late)))))",
        "fraud_by_the_victim_refuses_even_a_vulnerable_victim",
    ),
    (
        "the excess taken before the maximum",
        "def amount(vulnerable: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, value: Nat) -> Nat:\n  Nat.sub(capped(maximum, value), excess_allowed(vulnerable, maximum_excess, chosen))",
        "def amount(vulnerable: Bool, maximum: Nat, maximum_excess: Nat, chosen: Nat, +value: Nat) -> Nat:\n  capped(maximum, Nat.sub(value, excess_allowed(vulnerable, maximum_excess, chosen)))",
        "a_loss_just_above_the_maximum",
    ),
    (
        "the maximum ignored",
        "Nat.min(value, maximum)",
        "value",
        "never_more_than_the_maximum",
    ),
    (
        "an excess taken from a vulnerable victim",
        "    case True{}:\n      0n",
        "    case True{}:\n      Nat.min(chosen, maximum_excess)",
        "a_vulnerable_victim_pays_no_excess",
    ),
    (
        "an excess above the maximum excess allowed",
        "Nat.min(chosen, maximum_excess)",
        "chosen",
        "the_excess_is_never_more_than_the_maximum_excess",
    ),
    (
        "the receiving firms share with no deduction",
        "amount(vulnerable, maximum, maximum_excess, maximum_excess, value)",
        "amount(vulnerable, maximum, maximum_excess, 0n, value)",
        "the_regulators_table_receiving_firm",
    ),
    (
        "the deduction made for a vulnerable victim too",
        "shared(vulnerable, maximum, maximum_excess, total(sent))",
        "shared(False{}, maximum, maximum_excess, total(sent))",
        "the_same_scam_with_a_vulnerable_victim",
    ),
    (
        "several receiving firms pay the whole between them, not half",
        "Nat.mul(2n, value)",
        "value",
        "two_firms_and_a_vulnerable_victim",
    ),
    (
        "a third for a half, with several receiving firms",
        "Nat.mul(2n, value)",
        "Nat.mul(3n, value)",
        "two_firms_and_a_vulnerable_victim",
    ),
    (
        "the fraction of a penny rounded up",
        "def proportion(whole: Bool, base: Nat, value: Nat, sent: Nat) -> Nat:\n  match whole:\n    case True{}:\n      Nat.div(base, 2n)\n    case False{}:\n      Nat.div(Nat.mul(base, sent), Nat.mul(2n, value))",
        "def proportion(whole: Bool, base: Nat, +value: Nat, sent: Nat) -> Nat:\n  match whole:\n    case True{}:\n      Nat.div(base, 2n)\n    case False{}:\n      Nat.div(Nat.add(Nat.mul(base, sent), Nat.sub(Nat.mul(2n, value), 1n)), Nat.mul(2n, value))",
        "no_firm_is_asked_for_more_than_its_proportion_of_half",
    ),
    (
        "one receiving firm pays the whole, not half",
        "Nat.div(base, 2n)",
        "base",
        "a_firm_sent_the_whole_claim_owes_half",
    ),
    (
        "a third for a half, with one receiving firm",
        "Nat.div(base, 2n)",
        "Nat.div(base, 3n)",
        "a_firm_sent_the_whole_claim_owes_half",
    ),
    (
        "every firm treated as if it was sent the whole claim",
        "proportion(Nat.is_eq(sent, 1n+v), base, 1n+v, sent)",
        "proportion(True{}, base, 1n+v, sent)",
        "two_firms_and_a_vulnerable_victim",
    ),
    (
        "a refused claim still paid",
        "    case False{}:\n      0n",
        "    case False{}:\n      pence",
        "a_refused_claim_requires_nothing",
    ),
    (
        "the part above the maximum taken the wrong way round",
        "Nat.sub(value, maximum)",
        "Nat.sub(maximum, value)",
        "up_to_the_maximum_and_above_it_make_the_loss",
    ),
    (
        "a part above the maximum counted on a refused claim",
        "if_reimbursable(reimbursable(found), above_maximum(maximum, total(sent)))",
        "if_reimbursable(Bool.or(reimbursable(found), True{}), above_maximum(maximum, total(sent)))",
        "a_refused_claim_above_the_maximum",
    ),
    (
        "the excess taken not limited to the loss",
        "Nat.min(excess_allowed(vulnerable, maximum_excess, chosen), capped(maximum, total(sent)))",
        "excess_allowed(vulnerable, maximum_excess, chosen)",
        "the_payment_and_the_excess_make_the_loss_up_to_the_maximum",
    ),
    (
        "the sending firm shown as bearing the whole payment",
        "Nat.sub(required(found, maximum, maximum_excess, chosen, sent), total(owed(found, maximum, maximum_excess, sent)))",
        "required(found, maximum, maximum_excess, chosen, sent)",
        "what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment",
    ),
]


def _run(
    command: list[str], cwd: Path, stdin: str = ""
) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command, cwd=cwd, input=stdin, capture_output=True, text=True, check=False
    )


def _changed(answer: dict, expect: dict) -> bool:
    return any(answer.get(fact) != wanted for fact, wanted in expect.items())


def _wrong_examples(folder: Path) -> int:
    examples = json.loads((folder / "examples.json").read_text())
    defaults = examples["defaults"]
    inputs = [
        {
            **defaults,
            **{fact: value for fact, value in case.items() if fact not in NOT_FACTS},
        }
        for case in examples["cases"]
    ]
    build = _run(["bend", "MODEL.bend", "-o", MODULE], folder)
    if build.returncode:
        raise RuntimeError(f"the mutant did not build or run: {build.stderr}")
    answers = _run(["node", "run_model.mjs"], folder, json.dumps(inputs))
    if answers.returncode:
        # A mutant that makes the wrapper throw has changed every example it throws on.
        return sum(
            _run(["node", "run_model.mjs"], folder, json.dumps([one])).returncode
            for one in inputs
        )
    pairs = zip(json.loads(answers.stdout), examples["cases"], strict=True)
    return sum(_changed(answer, case["expect"]) for answer, case in pairs)


def _check(name: str, old: str, new: str, false_claim: str, scratch: Path) -> bool:
    folder = scratch / "mutant"
    shutil.rmtree(folder, ignore_errors=True)
    shutil.copytree(HERE, folder)
    model = folder / "MODEL.bend"
    source = model.read_text()
    if source.count(old) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in MODEL.bend once")
    if f"law {false_claim}:" not in (folder / "LAWS.bend").read_text():
        raise RuntimeError(f"{name}: there is no claim called {false_claim}")
    model.write_text(source.replace(old, new))
    sound = _run(["bend", "MODEL.bend", "--check-only"], folder)
    if "ALL PROOFS CHECK" not in sound.stdout:
        raise RuntimeError(f"{name}: the changed model is not a well-formed model")
    proofs = _run(["bend", "PROOF.bend"], folder)
    refused = "ALL PROOFS CHECK" not in proofs.stdout
    wrong = _wrong_examples(folder)
    verdict = "refused" if refused else "PASSED"
    print(f"{name}: proofs {verdict}, {wrong} worked examples changed")
    return refused and wrong > 0


def main() -> int:
    with tempfile.TemporaryDirectory() as scratch:
        caught = [_check(*mutant, Path(scratch)) for mutant in MUTANTS]
    print(f"{sum(caught)} of {len(MUTANTS)} caught")
    return 0 if all(caught) else 1


if __name__ == "__main__":
    sys.exit(main())
