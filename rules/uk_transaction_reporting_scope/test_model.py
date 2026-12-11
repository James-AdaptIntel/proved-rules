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


def _merge_facts(defaults: dict, case: dict) -> dict:
    out = copy.deepcopy(defaults)
    for k, v in case.items():
        if k in {"name", "source", "working", "expect", "note", "why"}:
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
    assert len(cases) == 38
    merged = [_merge_facts(defaults, c) for c in cases]
    js_results = _run_node_module_batch(merged)
    for case, facts, js_res in zip(cases, merged, js_results):
        assert js_res["ok"] is True, f"JS failed on {case['name']}: {js_res}"
        assert js_res["answer"] == case["expect"], f"JS mismatch on {case['name']}"
        oracle_ans = oracle.evaluate(facts)
        assert oracle_ans == case["expect"], f"Oracle mismatch on {case['name']}"


def test_refusals_and_boundaries_rejected_by_js_and_oracle() -> None:
    data = json.loads((RULE_DIR / "examples.json").read_text())
    defaults = data["defaults"]
    refusal_cases = [_merge_facts(defaults, r) for r in data["refusals"]]

    def base() -> dict:
        c = copy.deepcopy(defaults)
        return c

    boundary_bad = []
    for td in ("2020-12-31", "2200-01-01", "2025-02-29"):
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
    for i, (facts, js_res) in enumerate(zip(all_bad, js_results)):
        assert js_res["ok"] is False, f"JS failed to reject bad case #{i}"
        assert js_res["name"] == "RangeError", f"Expected RangeError, got {js_res}"
        with pytest.raises(ValueError):
            oracle.evaluate(facts)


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
