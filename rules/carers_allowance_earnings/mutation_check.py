#!/usr/bin/env python3
"""Put deliberate errors into copies of MODEL.bend and show that each one is caught.

For every mutant, in a temporary copy of this folder: ``bend PROOF.bend`` must refuse it,
and at least one worked example in ``examples.json`` must change. This tests the laws and
examples against the model, not the reading of the regulations. Needs bend and Node.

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

# (what the error is, the model text it replaces, the replacement)
MUTANTS: list[tuple[str, str, str]] = [
    # the line
    (
        "fraction of a penny not dropped",
        "Nat.is_le(Nat.mul(den, 1n+limit), num)",
        "Bool.not(Nat.is_le(num, Nat.mul(den, limit)))",
    ),
    ("earning exactly the limit counted as over", "Nat.mul(den, 1n+limit)", "Nat.mul(den, limit)"),
    # weeks a payment counts for
    (
        "a small one-off always counts for a week",
        "Nat.max(least, whole(pence, limit, limit))",
        "Nat.max(1n, whole(pence, limit, limit))",
    ),
    (
        "a part week counted as a whole one",
        "Nat.max(least, whole(pence, limit, limit))",
        "Nat.max(least, 1n+whole(pence, limit, limit))",
    ),
    (
        "a one-off divided by the limit, not the limit and a penny",
        "      1n+whole(p, limit, limit)",
        "      1n+whole(p, limit, Nat.sub(limit, 1n))",
    ),
    (
        "a month's salary counted in one week only",
        "    case Month{}:\n      Nat.max(1n, Nat.sub(next, due))",
        "    case Month{}:\n      1n",
    ),
    # the weekly amount
    ("a few days' pay scaled up to a week", "Nat.is_le(days, 7n)", "Nat.is_le(days, 1n)"),
    ("a month taken as four weeks", "Amount{Nat.mul(12n, pence), 52n}", "Amount{pence, 4n}"),
    ("three months taken as twelve weeks", "Amount{Nat.mul(4n, pence), 52n}", "Amount{pence, 12n}"),
    (
        "a year taken as 48 weeks",
        "    case Year{}:\n      Amount{pence, 52n}",
        "    case Year{}:\n      Amount{pence, 48n}",
    ),
    (
        "a longer period taken as five days a week",
        "Amount{Nat.mul(7n, pence), days}",
        "Amount{Nat.mul(5n, pence), days}",
    ),
    (
        "a one-off not spread over its weeks",
        "Amount{pence, Nat.max(1n, weeks)}",
        "Amount{pence, 1n}",
    ),
    # which weeks, and what adds to what
    ("a bonus shares weeks with the salary", "after_regular(pays, source, due)", "due"),
    (
        "a bonus waits only for the first listed of two salaries to end",
        "            Nat.max(Nat.add(due, weeks_counted(period, pence, due, next)), so_far),",
        "            Nat.add(due, weeks_counted(period, pence, due, next)),",
    ),
    (
        "a bonus moved past a salary that does not cover its week",
        "Bool.and(Nat.is_eq(from, source), covers(due, weeks_counted(period, pence, due, next), week))",
        "Nat.is_eq(from, source)",
    ),
    (
        "a bonus waits for another employer's salary",
        "Nat.is_eq(from, source)",
        "Nat.is_le(0n, Nat.add(from, source))",
    ),
    (
        "two regular payments from one employer both count",
        "keep(listed(source, taken), amount,",
        "keep(False{}, amount,",
    ),
    (
        "two employers capped as if one",
        "Bool.or(Nat.is_eq(source, s), listed(source, rest))",
        "Bool.or(Nat.is_le(0n, Nat.add(source, s)), listed(source, rest))",
    ),
    (
        "arrears capped like a second regular payment",
        "        case Arrears{}:\n          amount <> capped(rest, taken)",
        "        case Arrears{}:\n          keep(listed(source, taken), amount, capped(rest, source <> taken))",
    ),
    ("only one of two employers counted", "Amount.add(a, total(b <> rest))", "a"),
    (
        "unlike fractions added wrongly",
        "Amount{Nat.add(Nat.mul(a, Nat.div(d, g)), Nat.mul(c, Nat.div(b, g))), Nat.mul(b, Nat.div(d, g))}",
        "Amount{Nat.add(a, c), Nat.mul(b, Nat.div(d, g))}",
    ),
    (
        "the number dividing both periods found by dividing, not by the remainder",
        "common(fewer, 1n+less, Nat.mod(a, 1n+less))",
        "common(fewer, 1n+less, Nat.div(a, 1n+less))",
    ),
    # averaging
    (
        "averaging allowed without the gateway",
        "Nat.is_le(2n, changes(amounts))",
        "Nat.is_le(0n, changes(amounts))",
    ),
    (
        "one change enough to average",
        "Nat.is_le(2n, changes(amounts))",
        "Nat.is_le(1n, changes(amounts))",
    ),
    (
        "part of a cycle allowed",
        "Bool.and(Nat.is_le(1n, cycle), Nat.is_eq(weeks, cycle))",
        "Nat.is_le(1n, cycle)",
    ),
    (
        "other periods allowed despite a cycle",
        "          Nat.is_eq(cycle, 0n)",
        "          Nat.is_le(0n, cycle)",
    ),
    ("absent weeks kept in a cycle", "keep(Bool.and(drop, b), a,", "keep(False{}, a,"),
    ("absent weeks dropped from every average", "keep(Bool.and(drop, b), a,", "keep(b, a,"),
    (
        "average divided by a week too many",
        "divide(total(kept), List.length(&2, Amount, kept))",
        "divide(total(kept), 1n+List.length(&2, Amount, kept))",
    ),
    (
        "average applied to one week only",
        "value <> overwrite(more, 0n, n, value)",
        "value <> overwrite(more, 0n, 0n, value)",
    ),
    (
        "a later average built on an earlier one",
        "current: +List<Amount>) -> +List<Amount>:\n  match steps:\n    case Nil{}:\n      current\n    case s <> rest:\n      apply_steps(rest, original, absent, apply_step(s, original, absent, current))",
        "+current: +List<Amount>) -> +List<Amount>:\n  match steps:\n    case Nil{}:\n      current\n    case s <> rest:\n      apply_steps(rest, original, absent, apply_step(s, current, absent, current))",
    ),
    (
        "the averaging period starts a week late",
        "use(window(original, absent, first, weeks, by_cycle)",
        "use(window(original, absent, 1n+first, weeks, by_cycle)",
    ),
    # the following week and the money
    ("a disregarded week still counted", "Bool.and(Bool.not(d), over(l, a))", "over(l, a)"),
    (
        "allowance lost once, however many weeks",
        "Nat.mul(count(answers), rate)",
        "Nat.mul(Nat.min(count(answers), 1n), rate)",
    ),
]


def _run(command: list[str], cwd: Path, stdin: str = "") -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command, cwd=cwd, input=stdin, capture_output=True, text=True, check=False
    )


def _wrong_examples(folder: Path) -> int:
    doc = json.loads((folder / "examples.json").read_text())
    cases = [{**doc["defaults"], **case} for case in doc["cases"]]
    build = _run(["bend", "MODEL.bend", "-o", "carers_allowance_earnings.mjs"], folder)
    answers = _run(["node", "run_model.mjs"], folder, json.dumps(cases))
    if build.returncode or answers.returncode:
        raise RuntimeError(f"the mutant did not build or run: {build.stdout}{answers.stderr}")
    wrong = 0
    for answer, case in zip(json.loads(answers.stdout), cases, strict=True):
        got = {
            "caught_weeks": [
                week for week, caught in enumerate(answer["treated_as_employed"], 1) if caught
            ],
            "allowance_lost_pence": answer["allowance_lost_pence"],
            "averaging_used": answer["averaging_used"],
        }
        wrong += got != case["expect"]
    return wrong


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


def _check(name: str, old: str, new: str, scratch: Path) -> bool:
    folder = scratch / "mutant"
    shutil.rmtree(folder, ignore_errors=True)
    shutil.copytree(HERE, folder)
    model = folder / "MODEL.bend"
    source = model.read_text()
    if source.count(old) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in MODEL.bend once")
    model.write_text(source.replace(old, new))
    proofs = _run(["bend", "PROOF.bend"], folder)
    # Refused means a proof was found not to check, at a named place in PROOF.bend. A run
    # that fails some other way, such as a crash or a file that is not there, is not a refusal.
    refused = (
        proofs.returncode != 0
        and "ALL PROOFS CHECK" not in proofs.stdout
        and "SOME PROOFS FAIL" in proofs.stderr
        and "Location:" in proofs.stderr
    )
    wrong = _wrong_examples(folder)
    verdict = "refused" if refused else _not_refused(proofs)
    print(f"{name}: proofs {verdict}, {wrong} worked examples changed")
    return refused and wrong > 0


def main() -> int:
    if not MUTANTS:
        print("there are no planted mistakes to try, so nothing was shown")
        return 1
    with tempfile.TemporaryDirectory() as scratch:
        caught = [_check(*mutant, Path(scratch)) for mutant in MUTANTS]
    print(f"{sum(caught)} of {len(MUTANTS)} caught")
    return 0 if all(caught) else 1


if __name__ == "__main__":
    sys.exit(main())
