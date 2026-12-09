#!/usr/bin/env python3
"""Put deliberate errors into copies of MODEL.bend and show that each one is caught.

For every mutant, in a temporary copy of this folder: ``bend PROOF.bend`` must refuse it,
and at least one worked example in ``examples.json`` must change. This tests the laws and
examples against the model, not the reading of the statute. Needs bend and Node.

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
    ("69 years for 70", "Nat.add(70n, year)", "Nat.add(69n, year)"),
    ("first joint author to die", "Died{Nat.max(x, y)}", "Died{Nat.min(x, y)}"),
    (
        "unidentified deaths counted",
        "          Died{0n}\n        case Some{year}:\n          life",
        "          life\n        case Some{year}:\n          life",
    ),
    (
        "late publication still extends",
        "    case False{}:\n      seventy_years_from(made)\n",
        "    case False{}:\n      seventy_years_from(first)\n",
    ),
    ("foreign term longer than ours", "EndOfYear{Nat.min(x, y)}", "EndOfYear{x}"),
    ("foreign work expired in year 0", "EndOfYear{Nat.min(x, y)}", "EndOfYear{0n}"),
    (
        "UK co-author ignored",
        "Bool.or(uk_origin, Authors.any_uk(authors))",
        "uk_origin",
    ),
    ("70 years for computer-generated", "Nat.add(50n, year)", "Nat.add(70n, year)"),
    ("a late name counted", "      Nat.is_le(year, period_end)", "      True{}"),
    (
        "foreign limit ignored",
        "      Term.shorter(origin_term, ends_first, here)",
        "      here",
    ),
    (
        "early home date left undated",
        "Term.under_floor(ends_first, x)",
        "NotYetFixed{}",
    ),
    (
        "late home date taken as fixed",
        "Term.under_floor(ends_first, x)",
        "EndOfYear{x}",
    ),
    (
        "only the year made holds the term up, not a recorded death",
        "Bool.or(Nat.is_le(x, seventy_years_from(made)), Authors.any_death_reaches(authors, x))",
        "Nat.is_le(x, seventy_years_from(made))",
    ),
    (
        "any recorded death fixes the home date",
        "      Nat.is_le(year, seventy_years_from(died))",
        "      True{}",
    ),
    (
        "an unidentified author's death fixes the home date",
        "        case None{}:\n          False{}\n        case Some{known}:\n          Life.death_reaches(life, year)",
        "        case None{}:\n          Life.death_reaches(life, year)\n        case Some{known}:\n          Life.death_reaches(life, year)",
    ),
]


def _run(command: list[str], cwd: Path, stdin: str = "") -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command, cwd=cwd, input=stdin, capture_output=True, text=True, check=False
    )


def _wrong_examples(folder: Path) -> int:
    cases = json.loads((folder / "examples.json").read_text())["cases"]
    build = _run(["bend", "MODEL.bend", "-o", "cdpa_duration.mjs"], folder)
    answers = _run(["node", "run_model.mjs"], folder, json.dumps(cases))
    if build.returncode or answers.returncode:
        raise RuntimeError(f"the mutant did not build or run: {answers.stderr}")
    pairs = zip(json.loads(answers.stdout), cases, strict=True)
    return sum(answer != case["expires_end_of"] for answer, case in pairs)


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
