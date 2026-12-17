"""Model, oracle, and library contract tests for uk_transaction_reporting_scope."""

from __future__ import annotations

import copy
import hashlib
import json
from pathlib import Path
import subprocess
import sys

import pytest

RULE_DIR = Path(__file__).resolve().parent
REPO_ROOT = RULE_DIR.parent.parent
if str(RULE_DIR) not in sys.path:
    sys.path.insert(0, str(RULE_DIR))

import oracle  # noqa: E402


DOC_KEYS = {"name", "source", "working", "expect", "expect_error", "expect_refusal", "reason", "why", "note", "error"}


def _merge_facts(defaults: dict, case: dict) -> dict:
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


def _empty_venues() -> dict[str, bool]:
    return {
        "uk_trading_venue": False,
        "uk_overseas_mtf_otf": False,
        "gibraltar_trading_venue": False,
        "eu_trading_venue": False,
    }


def _run_node_module_batch(cases: list[dict]) -> list[dict]:
    script = """
import fs from 'node:fs';
import { run } from './run_model.mjs';
const cases = JSON.parse(fs.readFileSync(0, 'utf8'));
const results = cases.map((c) => {
  try {
    return { ok: true, answer: run(c) };
  } catch (err) {
    return { ok: false, name: err?.name ?? 'Error', message: String(err?.message ?? err) };
  }
});
process.stdout.write(JSON.stringify(results));
"""
    proc = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        cwd=str(RULE_DIR),
        input=json.dumps(cases),
        text=True,
        capture_output=True,
        check=True,
    )
    return json.loads(proc.stdout)


def test_compiled_module_sha256_matches_sources() -> None:
    sha_file = RULE_DIR / "uk_transaction_reporting_scope.mjs.sha256"
    lines = [line.strip() for line in sha_file.read_text().splitlines() if line.strip()]
    assert len(lines) == 3
    for line in lines:
        expected_hash, rel_path = line.split(maxsplit=1)
        target = (RULE_DIR / rel_path).resolve()
        actual_hash = hashlib.sha256(target.read_bytes()).hexdigest()
        assert actual_hash == expected_hash, f"Hash mismatch for {rel_path}"


def test_examples_match_js_and_oracle() -> None:
    data = json.loads((RULE_DIR / "examples.json").read_text())
    defaults = data["defaults"]
    cases = data["cases"]
    assert len(cases) >= 46
    assert len({c["name"] for c in cases}) == len(cases)
    merged = [_merge_facts(defaults, c) for c in cases]
    js_results = _run_node_module_batch(merged)
    for case, facts, js_res in zip(cases, merged, js_results):
        assert js_res["ok"] is True, f"JS failed on {case['name']}: {js_res}"
        assert js_res["answer"] == case["expect"], f"JS mismatch on {case['name']}"
        oracle_ans = oracle.evaluate(facts)
        assert oracle_ans == case["expect"], f"Oracle mismatch on {case['name']}"


def _validate_schema_batch(cases: list[dict]) -> list[list[str]]:
    script = """
import fs from 'node:fs';
import { validate } from './lib/schema.mjs';
const rule = JSON.parse(fs.readFileSync('./rules/uk_transaction_reporting_scope/rule.json', 'utf8'));
const cases = JSON.parse(fs.readFileSync(0, 'utf8'));
process.stdout.write(JSON.stringify(cases.map((c) => validate(rule.input, c))));
"""
    proc = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        cwd=str(REPO_ROOT),
        input=json.dumps(cases),
        text=True,
        capture_output=True,
        check=True,
    )
    return json.loads(proc.stdout)


def test_refusals_and_boundaries_rejected_by_js_and_oracle() -> None:
    data = json.loads((RULE_DIR / "examples.json").read_text())
    defaults = data["defaults"]
    refusal_cases = [_merge_facts(defaults, r) for r in data["refusals"]]
    expected_refusal_hints = [
        ("trade_date", "between 2021-01-01 and 2199-12-31", "must match pattern"),
        ("trade_date", "day is out of range", "calendar date"),
        ("underlying.immediate", "required", "immediate"),
        ("constituents_confirmed", "constituents_confirmed", "constituents_confirmed"),
        ("third_country_venue", "unexpected property", "third_country_venue"),
        ("flexibility.eu_only", "boolean", "eu_only"),
    ]
    assert len(refusal_cases) == len(expected_refusal_hints)

    # Positive controls obtained by repairing only the single offending defect in each refusal.
    positive_controls = []
    for i, facts in enumerate(refusal_cases):
        fixed = copy.deepcopy(facts)
        if i in (0, 1):
            fixed["trade_date"] = "2026-07-06"
        elif i == 2:
            fixed["underlying"]["immediate"] = _empty_venues()
        elif i == 3:
            fixed["underlying"]["constituents_confirmed"] = True
        elif i == 4:
            del fixed["direct"]["traded_or_admitted"]["third_country_venue"]
        elif i == 5:
            fixed["flexibility"]["eu_only"] = True
        positive_controls.append(fixed)

    def base() -> dict:
        return copy.deepcopy(defaults)

    boundary_bad = []
    for td in ("2020-12-31", "2200-01-01", "2025-02-29", "2100-02-29"):
        c = base()
        c["trade_date"] = td
        boundary_bad.append(c)

    c_deep = base()
    c_deep["underlying"] = {
        "kind": "single_chain",
        "immediate": _empty_venues(),
        "deeper": [_empty_venues()] * 21,
    }
    boundary_bad.append(c_deep)

    c_cons = base()
    c_cons["underlying"] = {
        "kind": "basket",
        "constituents": [_empty_venues()] * 2001,
    }
    boundary_bad.append(c_cons)

    all_bad = refusal_cases + boundary_bad
    js_results = _run_node_module_batch(all_bad)
    schema_results = _validate_schema_batch(all_bad)
    for i, (facts, js_res, schema_problems) in enumerate(zip(all_bad, js_results, schema_results)):
        assert js_res["ok"] is False, f"JS failed to reject bad case #{i}"
        assert js_res["name"] == "RangeError", f"Expected RangeError, got {js_res}"
        assert "reason" not in js_res["message"], f"Refusal #{i} rejected for doc key 'reason': {js_res}"
        assert schema_problems, f"lib/schema.mjs failed to reject bad case #{i}"
        with pytest.raises(ValueError) as exc_info:
            oracle.evaluate(facts)
        assert "reason" not in str(exc_info.value), f"Oracle rejected refusal #{i} for 'reason': {exc_info.value}"
        if i < len(expected_refusal_hints):
            js_hint, ora_hint, schema_hint = expected_refusal_hints[i]
            assert js_hint in js_res["message"]
            assert ora_hint in str(exc_info.value) or js_hint in str(exc_info.value)
            assert any(schema_hint in p for p in schema_problems), f"Schema mismatch on refusal #{i}: {schema_problems}"

    pos_js = _run_node_module_batch(positive_controls)
    pos_schema = _validate_schema_batch(positive_controls)
    for i, (facts, js_res, schema_problems) in enumerate(zip(positive_controls, pos_js, pos_schema)):
        assert js_res["ok"] is True, f"Repaired refusal #{i} failed in JS: {js_res}"
        assert schema_problems == [], f"Repaired refusal #{i} failed schema: {schema_problems}"
        oracle.evaluate(facts)


def test_direct_js_api_rejects_own_undefined_and_sparse_arrays() -> None:
    script = """
import { decide } from './rules/uk_transaction_reporting_scope/run_model.mjs';
import { validate } from './lib/schema.mjs';
import fs from 'node:fs';
const rule = JSON.parse(fs.readFileSync('./rules/uk_transaction_reporting_scope/rule.json', 'utf8'));
const examples = JSON.parse(fs.readFileSync('./rules/uk_transaction_reporting_scope/examples.json', 'utf8'));
const f1 = structuredClone(examples.defaults);
f1.readings = undefined;
let d1Err = null;
try { decide(f1); } catch (e) { d1Err = e.name + ': ' + e.message; }
const s1 = validate(rule.input, f1);

const f2 = structuredClone(examples.defaults);
f2.underlying = { kind: 'basket', constituents: new Array(1) };
let d2Err = null;
try { decide(f2); } catch (e) { d2Err = e.name + ': ' + e.message; }
const s2 = validate(rule.input, f2);
process.stdout.write(JSON.stringify({ d1Err, s1, d2Err, s2 }));
"""
    proc = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        cwd=str(REPO_ROOT),
        text=True,
        capture_output=True,
        check=True,
    )
    out = json.loads(proc.stdout)
    assert out["d1Err"] and out["d1Err"].startswith("RangeError:")
    assert out["s1"]
    assert out["d2Err"] and out["d2Err"].startswith("RangeError:")
    assert out["s2"]


def test_index_and_browser_entry_smoke() -> None:
    data = json.loads((RULE_DIR / "examples.json").read_text())
    first = data["cases"][0]
    facts = _merge_facts(data["defaults"], first)
    script = """
import fs from 'node:fs';
import { list, describe, run as indexRun } from './index.mjs';
import { run as browserRun } from './browser.mjs';
const facts = JSON.parse(fs.readFileSync(0, 'utf8'));
const listed = list().map((entry) => entry.name ?? entry);
const meta = describe('uk_transaction_reporting_scope');
const ansIndex = await indexRun('uk_transaction_reporting_scope', facts, { today: '2026-09-01' });
const ansBrowser = await browserRun('uk_transaction_reporting_scope', facts, { today: '2026-09-01' });
process.stdout.write(JSON.stringify({ listed, metaName: meta.name, ansIndex, ansBrowser }));
"""
    proc = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        cwd=str(REPO_ROOT),
        input=json.dumps(facts),
        text=True,
        capture_output=True,
        check=True,
    )
    out = json.loads(proc.stdout)
    assert "uk_transaction_reporting_scope" in out["listed"]
    assert out["metaName"] == "uk_transaction_reporting_scope"
    assert out["ansIndex"]["answer"] == first["expect"]
    assert out["ansBrowser"]["answer"] == first["expect"]
