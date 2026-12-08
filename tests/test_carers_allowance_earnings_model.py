"""The Carer's Allowance earnings model gives the hand-worked answers.

The model is ``carers_allowance_earnings/MODEL.bend``, run here through
the ES module ``bend`` emits from it. No production code implements these regulations, so
there is no parity comparison: this pins the module to its source and to the examples, and
checks the one piece of arithmetic with no general proof against Python's exact fractions.
"""

from __future__ import annotations

import hashlib
import json
import os
import random
import shutil
import subprocess
from fractions import Fraction
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = REPO_ROOT / "carers_allowance_earnings"


def _node(arguments: list[str], stdin: str) -> str:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    completed = subprocess.run(
        ["node", *arguments],
        input=stdin,
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    return completed.stdout


def test_module_matches_the_committed_bend_source() -> None:
    """``carers_allowance_earnings.mjs`` must be the module built from this MODEL.bend."""
    recorded: dict[str, str] = {}
    for line in (
        (MODEL_DIR / "carers_allowance_earnings.mjs.sha256").read_text().splitlines()
    ):
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "carers_allowance_earnings.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from carers_allowance_earnings.mjs.sha256: "
            "run carers_allowance_earnings/build.sh"
        )


def test_worked_examples_give_the_hand_worked_answers() -> None:
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    cases = [{**doc["defaults"], **case} for case in doc["cases"]]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(cases)))
    got = {
        case["name"]: {
            "caught_weeks": [
                week
                for week, caught in enumerate(answer["treated_as_employed"], 1)
                if caught
            ],
            "allowance_lost_pence": answer["allowance_lost_pence"],
            "averaging_used": answer["averaging_used"],
        }
        for case, answer in zip(cases, answers, strict=True)
    }
    assert len(got) == len(cases), "two examples share a name"
    assert got == {case["name"]: case["expect"] for case in cases}


# Reads [[a, b, c, d], ...] and writes the model's a/b + c/d for each.
ADD = """
import model from './carers_allowance_earnings.mjs';
import { readFileSync } from 'node:fs';
const amount = (num, den) => ({ $: 'Amount', num, den });
const sums = JSON.parse(readFileSync(0, 'utf8'))
  .map(([a, b, c, d]) => model['Amount.add'](amount(a, b), amount(c, d)))
  .map(x => [x.num, x.den]);
process.stdout.write(JSON.stringify(sums));
"""


def test_adding_weekly_amounts_is_exact() -> None:
    rng = random.Random(1996)
    # The denominators regulation 8(1) produces: one, 52, and a number of days or weeks.
    dens = [1, 2, 4, 5, 7, 8, 14, 28, 35, 52, 91, 182, 364]
    cases = [
        [rng.randrange(0, 2_000_000), b, rng.randrange(0, 2_000_000), d]
        for b in dens
        for d in dens
    ]
    sums = json.loads(_node(["--input-type=module", "-e", ADD], json.dumps(cases)))
    for (a, b, c, d), (num, den) in zip(cases, sums, strict=True):
        assert Fraction(num, den) == Fraction(a, b) + Fraction(c, d), (a, b, c, d)


# Runs each case through ``assess`` and writes the name of what it threw, or "answered".
REFUSE = """
import { assess } from './run_model.mjs';
import { readFileSync } from 'node:fs';
const outcome = input => {
  try {
    assess(input);
    return 'answered';
  } catch (error) {
    return error.constructor.name;
  }
};
process.stdout.write(JSON.stringify(JSON.parse(readFileSync(0, 'utf8')).map(outcome)));
"""


def test_the_runner_refuses_what_the_model_does_not_cover() -> None:
    base = {"limit_pence": 20400, "weekly_rate_pence": 8645, "weeks": 9}
    month = {"pence": 40000, "due": 2, "next": 6, "period": "month"}

    def one_off(due: int) -> dict[str, object]:
        return {"pence": 70000, "due": due, "period": "none", "kind": "one_off"}

    def week(due: int) -> dict[str, object]:
        return {
            "pence": 30000,
            "due": due,
            "next": due + 1,
            "period": "days",
            "days": 7,
        }

    def cycle(first: int) -> dict[str, object]:
        return {
            "rule": "cycle",
            "from_week": first,
            "weeks": 4,
            "apply_from_week": 0,
            "apply_weeks": 4,
        }

    pays = [week(0), week(2)]
    cases = [
        # a one-off that starts before the regular pay it overlaps
        {**base, "pays": [month, one_off(0)]},
        # two one-offs moved into the same weeks
        {**base, "pays": [month, one_off(3), one_off(4)]},
        # an averaging period running past the weeks supplied
        {**base, "pays": pays, "facts": {"cycle_weeks": 4}, "averaging": [cycle(7)]},
        # a cycle with every week marked absent
        {
            **base,
            "pays": pays,
            "facts": {"cycle_weeks": 4},
            "averaging": [cycle(0)],
            "absent_weeks": [0, 1, 2, 3],
        },
        {**base, "pays": pays, "facts": {"not_every_week": "no"}},
    ]
    outcomes = json.loads(
        _node(["--input-type=module", "-e", REFUSE], json.dumps(cases))
    )
    assert outcomes == ["RangeError"] * len(cases)
