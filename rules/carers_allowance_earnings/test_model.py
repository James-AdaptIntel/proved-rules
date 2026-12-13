"""The Carer's Allowance earnings model gives the hand-worked answers.

The model is ``rules/carers_allowance_earnings/MODEL.bend``, run here through
the ES module ``bend`` emits from it. No production code implements these regulations, so
there is no parity comparison: this pins the module to its source and to the examples, and
checks the one piece of arithmetic with no general proof against Python's exact fractions.
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import random
import shutil
import subprocess
from fractions import Fraction
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent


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
            "run rules/carers_allowance_earnings/build.sh"
        )


def _expand_example(case: dict[str, object], input_keys: set[str]) -> dict[str, object]:
    pays: list[dict[str, object]] = []
    for raw_pay in case["pays"]:  # type: ignore[attr-defined]
        pay = dict(raw_pay)
        repeat = pay.pop("repeat", {"times": 1, "every": 0})
        for i in range(repeat["times"]):
            item = {**pay, "due": pay["due"] + i * repeat["every"]}
            if "next" in pay:
                item["next"] = pay["next"] + i * repeat["every"]
            pays.append(item)
    return {k: v for k, v in {**case, "pays": pays}.items() if k in input_keys}


def test_worked_examples_give_the_hand_worked_answers() -> None:
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    rule = json.loads((MODEL_DIR / "rule.json").read_text())
    input_keys = set(rule["input"]["properties"].keys())
    cases = [{**doc["defaults"], **case} for case in doc["cases"]]
    payloads = [_expand_example(case, input_keys) for case in cases]
    rows = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(payloads)))
    answers = [row["answer"] for row in rows]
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
    # Some divide into each other, some share a divisor (10 and 14, 28 and 35, 520 and 728)
    # and some share none (9 and 11): the sum is put over the smallest number both divide.
    dens = [1, 2, 4, 5, 7, 8, 9, 10, 11, 13, 14, 28, 31, 35, 52, 91, 182, 364, 520, 728]
    cases = [
        [rng.randrange(0, 2_000_000), b, rng.randrange(0, 2_000_000), d]
        for b in dens
        for d in dens
    ]
    sums = json.loads(_node(["--input-type=module", "-e", ADD], json.dumps(cases)))
    for (a, b, c, d), (num, den) in zip(cases, sums, strict=True):
        assert Fraction(num, den) == Fraction(a, b) + Fraction(c, d), (a, b, c, d)


# Reads [[a, b], ...] and writes the model's greatest number dividing both, for each.
COMMON = """
import model from './carers_allowance_earnings.mjs';
import { readFileSync } from 'node:fs';
const found = JSON.parse(readFileSync(0, 'utf8')).map(([a, b]) => model['common'](100, a, b));
process.stdout.write(JSON.stringify(found));
"""


def test_the_number_dividing_both_periods_is_the_greatest() -> None:
    rng = random.Random(1976)
    pairs = [[rng.randrange(1, 2_000), rng.randrange(1, 2_000)] for _ in range(400)]
    # The slowest pairs to work through are neighbours in the Fibonacci series. These two
    # are the largest such pair that, doubled, the module can still hold: the 100 steps
    # allowed must be enough for them, or the answer would be 1 and not 2.
    late, later = 1, 1
    while 2 * (late + later) < 2**48:
        late, later = later, late + later
    pairs += [[later, late], [2 * later, 2 * late], [2 * late, 2 * later], [520, 728]]
    found = json.loads(_node(["--input-type=module", "-e", COMMON], json.dumps(pairs)))
    assert found == [math.gcd(a, b) for a, b in pairs]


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
        # the weeks an average is applied to running past the weeks supplied
        {
            **base,
            "pays": pays,
            "facts": {"cycle_weeks": 4},
            "averaging": [{**cycle(0), "apply_from_week": 6}],
        },
        # a limit change is checked even when it falls after the weeks assessed
        {**base, "pays": pays, "limit_changes": [{"from_week": 99, "limit_pence": -500}]},
        {**base, "pays": pays, "limit_changes": [{"from_week": -3, "limit_pence": 50000}]},
        {**base, "pays": pays, "limit_changes": [{"from_week": "x", "limit_pence": 100}]},
        {**base, "pays": pays, "limit_changes": {"from_week": 1, "limit_pence": 100}},
        # a fact the input does not have, at each level
        {**base, "pays": pays, "limit_pences": 1},
        {**base, "pays": [{**week(0), "nxt": 1}]},
        {**base, "pays": pays, "facts": {"cycle": 4}},
        {**base, "pays": pays, "averaging": [{**cycle(0), "rules": "cycle"}]},
        {**base, "pays": pays, "limit_changes": [{"from_week": 1, "limit": 100}]},
        # a fact the payment's period does not use
        {**base, "pays": [{**one_off(2), "next": 3}]},
        {**base, "pays": [{**month, "days": 30}]},
        {**base, "pays": [{**week(0), "spread_limit_pence": 100}]},
        {**base, "pays": [{**month, "least_weeks": 1}]},
        # more weeks or entries than the built module's call stack allows, or a number
        # larger than it takes
        {**base, "weeks": 1001, "pays": pays},
        {**base, "pays": [week(0)] * 1001},
        {**base, "pays": pays, "absent_weeks": [0] * 1001},
        {**base, "pays": [{**month, "pence": 2**48}]},
        # the most the module takes, spread at 1p a week: too large to compare exactly
        {**base, "pays": [{**one_off(2), "pence": 2**48 - 1, "spread_limit_pence": 0}]},
    ]
    outcomes = json.loads(
        _node(["--input-type=module", "-e", REFUSE], json.dumps(cases))
    )
    assert outcomes == ["RangeError"] * len(cases)


# Runs each case through ``assess`` and writes how long it took and what it said.
TIMED = """
import { assess } from './run_model.mjs';
import { readFileSync } from 'node:fs';
process.stdout.write(JSON.stringify(JSON.parse(readFileSync(0, 'utf8')).map(input => {
  const start = performance.now();
  const answer = assess(input);
  return { ms: performance.now() - start, weeks_lost: answer.weeks_lost };
})));
"""


def test_a_payment_with_no_period_is_spread_in_one_step() -> None:
    """Regulation 6(2)(b) is one division, however large the payment or small the limit.

    It was once counted out a penny at a time: a £200 bonus spread by a limit of 0 ran
    out of call stack, and £10 million took a billion steps.
    """
    base = {"limit_pence": 20400, "weekly_rate_pence": 8645, "weeks": 5}

    def one_off(pence: int, spread: int) -> dict[str, object]:
        return {
            "pence": pence,
            "due": 0,
            "period": "none",
            "kind": "one_off",
            "spread_limit_pence": spread,
        }

    cases = [
        {**base, "pays": [one_off(20000, 0)]},
        {**base, "pays": [one_off(1_000_000_000, 20400)]},
    ]
    found = json.loads(_node(["--input-type=module", "-e", TIMED], json.dumps(cases)))
    # 20,000 weeks of 1p, and 49,017 weeks of £204.01 and a fraction, over the £204 limit
    # in every week assessed.
    assert [f["weeks_lost"] for f in found] == [0, 5]
    assert all(f["ms"] < 1000 for f in found)
