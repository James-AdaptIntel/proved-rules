"""Differential test harness comparing the compiled Bend/JS model against oracle.py."""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
import copy
import json
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import mistakes  # noqa: E402
import oracle  # noqa: E402

SEED = 2026
VALID_COUNT = 6000
MALFORMED_COUNT = 2000

VENUE_KEYS = (
    "uk_trading_venue",
    "uk_overseas_mtf_otf",
    "gibraltar_trading_venue",
    "eu_trading_venue",
)
RULE_SCHEMA = json.loads((HERE / "rule.json").read_text(encoding="utf-8"))["input"]["properties"]
READING_DEFAULTS = {
    k: bool(spec["default"])
    for k, spec in RULE_SCHEMA["readings"]["properties"].items()
}
FLEX_DEFAULTS = {
    k: bool(spec.get("default", False))
    for k, spec in RULE_SCHEMA["flexibility"]["properties"].items()
}
READING_KEYS = tuple(READING_DEFAULTS.keys())
FLEX_KEYS = tuple(FLEX_DEFAULTS.keys())

assert READING_DEFAULTS == oracle._READINGS_DEFAULTS, (
    f"oracle._READINGS_DEFAULTS drifted from rule.json: {oracle._READINGS_DEFAULTS} != {READING_DEFAULTS}"
)
assert FLEX_DEFAULTS == oracle._FLEX_DEFAULTS, (
    f"oracle._FLEX_DEFAULTS drifted from rule.json: {oracle._FLEX_DEFAULTS} != {FLEX_DEFAULTS}"
)
BOUNDARY_DATES = (
    "2021-01-01",
    "2024-02-29",
    "2026-08-02",
    "2026-08-03",
    "2026-08-04",
    "2028-04-02",
    "2028-04-03",
    "2028-04-04",
    "2199-12-31",
)


def empty_venues() -> dict[str, bool]:
    return {k: False for k in VENUE_KEYS}


def random_venues(rng: random.Random, sparse: bool = True) -> dict[str, bool]:
    if sparse and rng.random() < 0.45:
        return empty_venues()
    if sparse and rng.random() < 0.7:
        v = empty_venues()
        v[rng.choice(VENUE_KEYS)] = True
        return v
    return {k: rng.random() < 0.35 for k in VENUE_KEYS}


def random_date(rng: random.Random) -> str:
    if rng.random() < 0.35:
        return rng.choice(BOUNDARY_DATES)
    year = rng.randint(2021, 2030) if rng.random() < 0.7 else rng.randint(2031, 2199)
    month = rng.randint(1, 12)
    day = rng.randint(1, 28)
    return f"{year:04d}-{month:02d}-{day:02d}"


def random_underlying(rng: random.Random) -> dict:
    kind = rng.choice(("none", "single_chain", "instrument_index", "basket"))
    if kind == "none":
        return {"kind": "none"}
    if kind == "single_chain":
        deeper_len = rng.choice((0, 0, 1, 2, 5, 20)) if rng.random() < 0.3 else rng.randint(0, 4)
        return {
            "kind": "single_chain",
            "immediate": random_venues(rng),
            "deeper": [random_venues(rng) for _ in range(deeper_len)],
        }
    if kind == "instrument_index":
        n = rng.choice((0, 1, 2, 16, 25)) if rng.random() < 0.25 else rng.randint(0, 6)
        confirmed = rng.choice((True, False))
        # Also sample all 16 distinct venue masks and empty lists cleanly.
        constituents = [random_venues(rng, sparse=False) for _ in range(n)]
        return {
            "kind": "instrument_index",
            "constituents": constituents,
            "constituents_confirmed": confirmed,
        }
    n = rng.choice((0, 1, 2, 16, 32)) if rng.random() < 0.25 else rng.randint(0, 6)
    return {
        "kind": "basket",
        "constituents": [random_venues(rng, sparse=False) for _ in range(n)],
    }


def generate_valid_case(rng: random.Random) -> dict:
    facts: dict = {
        "trade_date": random_date(rng),
        "subject_to_uk_emir": rng.choice((True, False)),
        "uk_emir_reported_same_txn": rng.choice((True, False)),
        "direct": {
            "traded_or_admitted": random_venues(rng),
            "admission_requested": random_venues(rng),
            "totv_match": random_venues(rng),
        },
        "underlying": random_underlying(rng),
        "instrument_flags": {
            "is_fx_derivative": rng.random() < 0.35,
            "is_crypto_derivative": rng.random() < 0.2,
            "is_article_89_fractional_right": rng.random() < 0.25,
            "fractional_ref_venues": random_venues(rng),
            "fractional_ref_admission_requested": random_venues(rng),
        },
        "firds": {
            "instrument_absent_t7": rng.choice((True, False)),
            "underlying_or_ref_absent_t7": rng.choice((True, False)),
        },
    }
    if rng.random() < 0.85:
        facts["flexibility"] = {k: rng.choice((True, False)) for k in FLEX_KEYS}
    if rng.random() < 0.85:
        facts["readings"] = {k: rng.choice((True, False)) for k in READING_KEYS}
    return facts


DOC_KEYS = {"name", "source", "working", "expect", "expect_error", "expect_refusal", "reason", "why", "note", "error"}


def merge_facts(defaults: dict, case: dict) -> dict:
    out = copy.deepcopy(defaults)
    for k, v in case.items():
        if k in DOC_KEYS:
            continue
        if isinstance(v, dict) and isinstance(out.get(k), dict):
            if k == "underlying":
                out[k] = copy.deepcopy(v)
            else:
                out[k].update(copy.deepcopy(v))
        else:
            out[k] = copy.deepcopy(v)
    return out


def make_base_valid_fact() -> dict:
    return {
        "trade_date": "2027-06-01",
        "flexibility": dict(FLEX_DEFAULTS),
        "readings": dict(READING_DEFAULTS),
        "subject_to_uk_emir": False,
        "uk_emir_reported_same_txn": False,
        "direct": {
            "traded_or_admitted": empty_venues(),
            "admission_requested": empty_venues(),
            "totv_match": empty_venues(),
        },
        "underlying": {"kind": "none"},
        "instrument_flags": {
            "is_fx_derivative": False,
            "is_crypto_derivative": False,
            "is_article_89_fractional_right": False,
            "fractional_ref_venues": empty_venues(),
            "fractional_ref_admission_requested": empty_venues(),
        },
        "firds": {
            "instrument_absent_t7": False,
            "underlying_or_ref_absent_t7": False,
        },
    }


def generate_targeted_malformed_cases() -> list:
    base = make_base_valid_fact
    bad: list = [
        None,
        [],
        "not-an-object",
        123,
    ]

    # Top-level missing & unexpected keys
    for k in sorted(oracle._TOP_REQUIRED):
        c = base()
        del c[k]
        bad.append(c)
    c_extra = base()
    c_extra["unexpected_top"] = True
    bad.append(c_extra)

    # trade_date boundaries & formats
    for td in (
        123,
        None,
        "2026-8-3",
        "2026/08/03",
        "2020-12-31",
        "2200-01-01",
        "2025-02-29",
        "2026-04-31",
        "2026-13-01",
        "2026-00-10",
    ):
        c = base()
        c["trade_date"] = td
        bad.append(c)

    # flexibility & readings
    for opt_key in ("flexibility", "readings"):
        for val in (None, [], "str", {"unexpected_opt": True}):
            c = base()
            c[opt_key] = val
            bad.append(c)
        c_nonbool = base()
        first_sub = next(iter(c_nonbool[opt_key]))
        c_nonbool[opt_key][first_sub] = 1
        bad.append(c_nonbool)

    # top booleans
    for bkey in ("subject_to_uk_emir", "uk_emir_reported_same_txn"):
        for v in (1, 0, "true", None):
            c = base()
            c[bkey] = v
            bad.append(c)

    # direct
    for v in (None, [], {"traded_or_admitted": empty_venues()}, {**base()["direct"], "extra": {}}):
        c = base()
        c["direct"] = v
        bad.append(c)
    for dkey in ("traded_or_admitted", "admission_requested", "totv_match"):
        for bv in ("bad", None, {"uk_trading_venue": False}, {**empty_venues(), "extra": False}, {**empty_venues(), "uk_trading_venue": 1}):
            c = base()
            c["direct"][dkey] = bv
            bad.append(c)

    # underlying
    for uv in (
        None,
        {},
        {"kind": "unknown_kind"},
        {"kind": 42},
        {"kind": "none", "extra": 1},
        {"kind": "none", "constituents": []},
        {"kind": "none", "immediate": empty_venues()},
        {"kind": "single_chain"},
        {"kind": "single_chain", "immediate": empty_venues(), "extra": 1},
        {"kind": "single_chain", "immediate": empty_venues(), "constituents": []},
        {"kind": "single_chain", "immediate": empty_venues(), "deeper": "not-list"},
        {"kind": "single_chain", "immediate": empty_venues(), "deeper": [empty_venues()] * 21},
        {"kind": "single_chain", "immediate": empty_venues(), "deeper": ["bad"]},
        {"kind": "single_chain", "immediate": "bad"},
        {"kind": "instrument_index", "constituents": []},
        {"kind": "instrument_index", "constituents": "bad", "constituents_confirmed": True},
        {"kind": "instrument_index", "constituents": ["bad"], "constituents_confirmed": True},
        {"kind": "instrument_index", "constituents": [empty_venues()] * 2001, "constituents_confirmed": True},
        {"kind": "instrument_index", "constituents": [], "constituents_confirmed": "yes"},
        {"kind": "instrument_index", "constituents": [], "constituents_confirmed": True, "deeper": []},
        {"kind": "instrument_index", "constituents": [], "constituents_confirmed": True, "extra": 1},
        {"kind": "basket"},
        {"kind": "basket", "constituents": [empty_venues()] * 2001},
        {"kind": "basket", "constituents": ["bad"]},
        {"kind": "basket", "constituents": [], "constituents_confirmed": False},
        {"kind": "basket", "constituents": [], "extra": 1},
    ):
        c = base()
        c["underlying"] = uv
        bad.append(c)

    # instrument_flags & firds
    for ik in ("is_fx_derivative", "is_crypto_derivative", "is_article_89_fractional_right"):
        c = base()
        c["instrument_flags"][ik] = "false"
        bad.append(c)
    for fk_v in ("fractional_ref_venues", "fractional_ref_admission_requested"):
        c = base()
        c["instrument_flags"][fk_v] = "bad"
        bad.append(c)
    c_if_miss = base()
    del c_if_miss["instrument_flags"]["is_fx_derivative"]
    bad.append(c_if_miss)
    c_if_extra = base()
    c_if_extra["instrument_flags"]["extra"] = False
    bad.append(c_if_extra)

    for fk in ("instrument_absent_t7", "underlying_or_ref_absent_t7"):
        c = base()
        c["firds"][fk] = 0
        bad.append(c)
    c_f_miss = base()
    del c_f_miss["firds"]["instrument_absent_t7"]
    bad.append(c_f_miss)
    c_f_extra = base()
    c_f_extra["firds"]["extra"] = False
    bad.append(c_f_extra)
    c_f_type = base()
    c_f_type["firds"] = []
    bad.append(c_f_type)
    return bad


def _mutate_invalid_case(rng: random.Random) -> dict:
    c = generate_valid_case(rng)
    c.setdefault("flexibility", dict(FLEX_DEFAULTS))
    c.setdefault("readings", dict(READING_DEFAULTS))
    kind = rng.randrange(9)
    if kind == 0:
        bad_dates = (
            f"{rng.randint(1990, 2020):04d}-{rng.randint(1, 12):02d}-{rng.randint(1, 28):02d}",
            f"{rng.randint(2200, 2299):04d}-{rng.randint(1, 12):02d}-{rng.randint(1, 28):02d}",
            f"{rng.choice((2021, 2022, 2023, 2025, 2026, 2027, 2100))}-02-29",
            f"{rng.randint(2021, 2035):04d}-{rng.choice((4, 6, 9, 11)):02d}-31",
            f"{rng.randint(2021, 2035):04d}-{rng.randint(13, 19):02d}-{rng.randint(1, 28):02d}",
        )
        c["trade_date"] = rng.choice(bad_dates)
    elif kind == 1:
        del c[rng.choice(sorted(oracle._TOP_REQUIRED))]
    elif kind == 2:
        c[f"extra_top_{rng.randint(1, 9999)}"] = rng.choice((True, 1, "x", None))
    elif kind == 3:
        bkey = rng.choice(("subject_to_uk_emir", "uk_emir_reported_same_txn"))
        c[bkey] = rng.choice((0, 1, "true", "false", None, []))
    elif kind == 4:
        dkey = rng.choice(("traded_or_admitted", "admission_requested", "totv_match"))
        vkey = rng.choice(VENUE_KEYS)
        if rng.random() < 0.5:
            c["direct"][dkey][vkey] = rng.choice((0, 1, "yes", None))
        else:
            c["direct"][dkey][f"bad_venue_{rng.randint(1, 999)}"] = True
    elif kind == 5:
        ukind = rng.choice(("none", "single_chain", "instrument_index", "basket"))
        if ukind == "none":
            c["underlying"] = {"kind": "none", rng.choice(("immediate", "deeper", "constituents", "constituents_confirmed")): []}
        elif ukind == "single_chain":
            c["underlying"] = rng.choice((
                {"kind": "single_chain"},
                {"kind": "single_chain", "immediate": empty_venues(), "constituents": []},
                {"kind": "single_chain", "immediate": empty_venues(), "deeper": [empty_venues()] * 21},
            ))
        elif ukind == "instrument_index":
            c["underlying"] = rng.choice((
                {"kind": "instrument_index", "constituents": []},
                {"kind": "instrument_index", "constituents": [], "constituents_confirmed": True, "deeper": []},
                {"kind": "instrument_index", "constituents": [], "constituents_confirmed": rng.choice(("true", 1, None))},
            ))
        else:
            c["underlying"] = rng.choice((
                {"kind": "basket"},
                {"kind": "basket", "constituents": [], "constituents_confirmed": False},
                {"kind": "basket", "constituents": [], "immediate": empty_venues()},
            ))
    elif kind == 6:
        ik = rng.choice(("is_fx_derivative", "is_crypto_derivative", "is_article_89_fractional_right"))
        c["instrument_flags"][ik] = rng.choice((0, 1, "false", None))
    elif kind == 7:
        fk = rng.choice(("instrument_absent_t7", "underlying_or_ref_absent_t7"))
        c["firds"][fk] = rng.choice((0, 1, "true", None))
    else:
        opt = rng.choice(("flexibility", "readings"))
        sub = rng.choice(list(c[opt].keys()))
        if rng.random() < 0.5:
            c[opt][sub] = rng.choice((0, 1, "true", None))
        else:
            c[opt][f"bad_opt_{rng.randint(1, 999)}"] = True
    return c


def generate_malformed_cases(rng: random.Random, count: int) -> tuple[list, int]:
    cases = generate_targeted_malformed_cases()
    seen = {json.dumps(x, sort_keys=True) for x in cases}
    attempts = 0
    while len(cases) < count and attempts < count * 20:
        attempts += 1
        cand = _mutate_invalid_case(rng)
        sig = json.dumps(cand, sort_keys=True)
        if sig not in seen:
            seen.add(sig)
            cases.append(cand)
    while len(cases) < count:
        cases.append(copy.deepcopy(rng.choice(cases)))
    return cases[:count], len(seen)


def run_batch_subprocess(payloads: list[dict], allow_nonzero: bool = False) -> list[dict]:
    jsonl = "\n".join(json.dumps(p) for p in payloads) + "\n"
    proc = subprocess.run(
        ["node", "lib/batch.mjs", "uk_transaction_reporting_scope"],
        cwd=str(REPO_ROOT),
        input=jsonl,
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0 and not (allow_nonzero and proc.returncode == 1):
        raise RuntimeError(
            f"batch.mjs failed unexpectedly (code={proc.returncode}):\n{proc.stderr}"
        )
    lines = [line for line in proc.stdout.splitlines() if line.strip()]
    if len(lines) != len(payloads):
        raise RuntimeError(
            f"batch.mjs returned {len(lines)} lines for {len(payloads)} inputs"
        )
    return [json.loads(line) for line in lines]


def eval_mutant(mutant: tuple[str, str, str, str], probe_cases: list[tuple[dict, dict]]) -> tuple[str, bool, str]:
    name, old, new, _claim = mutant
    with tempfile.TemporaryDirectory() as scratch:
        tmp = Path(scratch)
        shutil.copytree(REPO_ROOT / "base", tmp / "base")
        rule_dir = tmp / "rules" / "uk_transaction_reporting_scope"
        rule_dir.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(HERE, rule_dir)
        model_path = rule_dir / "MODEL.bend"
        src = model_path.read_text()
        if old not in src:
            return name, False, "old snippet missing in MODEL.bend"
        model_path.write_text(src.replace(old, new, 1))
        compiled = subprocess.run(
            ["bend", "MODEL.bend", "-o", "uk_transaction_reporting_scope.mjs"],
            cwd=str(rule_dir),
            capture_output=True,
            text=True,
            check=False,
        )
        if compiled.returncode != 0:
            return name, False, f"bend -o failed: {compiled.stderr}"
        runner = """
import fs from 'node:fs';
import { decide } from './run_model.mjs';
const cases = JSON.parse(fs.readFileSync(0, 'utf8'));
process.stdout.write(JSON.stringify(cases.map((c) => decide(c))));
"""
        res = subprocess.run(
            ["node", "--input-type=module", "-e", runner],
            cwd=str(rule_dir),
            input=json.dumps([c for c, _ in probe_cases]),
            text=True,
            capture_output=True,
            check=False,
        )
        if res.returncode != 0:
            return name, False, f"node mutant runner failed: {res.stderr}"
        answers = json.loads(res.stdout)
        diffs = sum(1 for got, (_, exp) in zip(answers, probe_cases) if got != exp)
        return name, diffs > 0, f"{diffs} probe diffs"


def main() -> int:
    rng = random.Random(SEED)
    examples_data = json.loads((HERE / "examples.json").read_text())
    defaults = examples_data["defaults"]
    example_cases = [
        (c["name"], merge_facts(defaults, c)) for c in examples_data["cases"]
    ]
    # Include targeted edge cases ensuring full coverage of branchy combinations
    # such as Art. 89 fractional continuing nexus and max 2,000-constituent list.
    targeted_valid = []
    for ref_uk in (False, True):
        c = make_base_valid_fact()
        c["trade_date"] = "2026-08-03"
        c["flexibility"]["eu_only"] = True
        c["readings"]["pre_2028_fractional_in_scope"] = True
        c["readings"]["eu_relief_covers_otc_underlyings"] = True
        c["readings"]["eu_relief_blocked_by_other_uk_limb"] = False
        c["instrument_flags"]["is_article_89_fractional_right"] = True
        c["instrument_flags"]["fractional_ref_venues"]["eu_trading_venue"] = True
        c["instrument_flags"]["fractional_ref_venues"]["uk_trading_venue"] = ref_uk
        targeted_valid.append((f"targeted:frac_eu_nexus_uk_{ref_uk}", c))
    c_max = make_base_valid_fact()
    c_max["underlying"] = {"kind": "basket", "constituents": [empty_venues()] * 1999 + [{**empty_venues(), "uk_trading_venue": True}]}
    targeted_valid.append(("targeted:basket_2000_uk_last", c_max))

    valid_cases = (
        [(f"example:{n}", f) for n, f in example_cases]
        + targeted_valid
        + [(f"rand:{i}", generate_valid_case(rng)) for i in range(VALID_COUNT)]
    )

    valid_payloads = [
        {**facts, "id": cid} for cid, facts in valid_cases
    ]
    batch_results = run_batch_subprocess(valid_payloads, allow_nonzero=False)

    mismatches = []
    for (cid, facts), rec in zip(valid_cases, batch_results):
        if "answer" not in rec:
            mismatches.append((cid, "no answer in batch output", rec))
            continue
        expected = oracle.evaluate(facts)
        if rec["answer"] != expected:
            mismatches.append((cid, rec["answer"], expected))

    print(f"Valid differential cases checked: {len(valid_cases)}; mismatches: {len(mismatches)}")
    if mismatches:
        for mm in mismatches[:5]:
            print("MISMATCH:", mm)
        return 1

    # Ensure batch rejections and oracle exceptions agree across malformed inputs.
    malformed_cases, unique_malformed_count = generate_malformed_cases(rng, MALFORMED_COUNT)
    malformed_payloads = [
        ({**facts, "id": f"bad:{i}"} if isinstance(facts, dict) else facts)
        for i, facts in enumerate(malformed_cases)
    ]
    malformed_results = run_batch_subprocess(malformed_payloads, allow_nonzero=True)
    malformed_failures = []
    for i, (facts, rec) in enumerate(zip(malformed_cases, malformed_results)):
        try:
            oracle.evaluate(facts)
            malformed_failures.append((i, "oracle failed to raise", facts))
            continue
        except ValueError:
            pass
        if not isinstance(rec.get("refused"), list) or not rec["refused"] or "answer" in rec:
            malformed_failures.append((i, "batch failed to refuse explicitly", rec))

    print(
        f"Malformed cases checked: {len(malformed_cases)} ({unique_malformed_count} distinct); "
        f"failures: {len(malformed_failures)}"
    )
    if malformed_failures:
        for mf in malformed_failures[:5]:
            print("MALFORMED FAILURE:", mf)
        return 1

    # Confirm all mutants flip at least one valid answer vs oracle.evaluate,
    # and report whether killed by worked examples, differential cases, or both.
    example_count = sum(1 for src, _ in valid_cases if src.startswith("example:"))
    probe_cases = [
        (facts, oracle.evaluate(facts)) for _, facts in valid_cases[: min(160, len(valid_cases))]
    ]
    with ThreadPoolExecutor(max_workers=8) as pool:
        kill_results = list(
            pool.map(lambda m: eval_mutant(m, probe_cases), mistakes.MUTANTS)
        )
    surviving = [r for r in kill_results if not r[1]]
    killed_by_examples = sum(
        1 for _, killed, detail in kill_results
        if killed and detail.startswith("killed at case ") and int(detail.split()[3]) < example_count
    )
    print(
        f"Mutants killed by differential probe: {len(kill_results) - len(surviving)}/{len(kill_results)} "
        f"(first-hit on worked examples: {killed_by_examples}, on generated cases: {len(kill_results) - len(surviving) - killed_by_examples})"
    )
    if surviving:
        for s in surviving:
            print("SURVIVING MUTANT:", s)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
