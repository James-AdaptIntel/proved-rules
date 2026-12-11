"""Tests for eu_record_disposition: SHA-256 drift, worked examples, 16-switch parity, large bounds, and wrapper refusals."""

from __future__ import annotations

import hashlib
import itertools
import json
import os
import shutil
import subprocess
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent


def reference_disposition(facts: dict) -> str:
    """Independent reference implementation covering all 16 reading-switch combinations."""
    r = facts.get("readings", {})
    holds_blk = r.get("holds_block_public_opening", "suspend_opening") == "suspend_opening"
    req_erase = r.get("expiry_requires_erasure", "mandatory_erasure") == "mandatory_erasure"
    open_blk = r.get("open_file_blocks_archival_opening", "require_closure") == "require_closure"
    arch_wait = r.get("archive_wait_for_retention", "immediate_on_closure") == "after_retention_window"

    pd = facts["contains_personal_data"]
    closed = facts["trigger_closed"]
    dest_hold = (
        facts["hold_eca_audit"]
        or facts["hold_olaf_investigation"]
        or facts["hold_legal_claim"]
        or (pd and facts["hold_art20_restriction"])
    )
    open_hold = dest_hold if holds_blk else (pd and facts["hold_art20_restriction"])

    app = facts["appraisal"]
    yao = facts["years_since_archival_origin"]
    within_ret = facts["elapsed_years"] < facts["retention_years"]
    clr = facts["clearance"]

    is_opening_cand = (app == "selected") and (yao >= 30) and (closed or not open_blk)
    if is_opening_cand:
        if open_hold:
            return "HOLD_SUSPEND_DISPOSAL"
        return {
            "review_pending": "ARCHIVE_REVIEW_REQUIRED",
            "blocked_exception": "ARCHIVE_WITHHOLD_EXCEPTION",
            "partial_redaction_required": "ARCHIVE_PARTIAL_ACCESS_COPY",
            "cleared": "ARCHIVE_OPEN_DEPOSIT_HAEU",
        }[clr]

    if dest_hold:
        return "HOLD_SUSPEND_DISPOSAL"
    if not closed:
        return "RETAIN_ACTIVE"
    if app == "selected":
        if arch_wait and within_ret:
            return "RETAIN_ACTIVE"
        return "ARCHIVE_RETAIN_INTERNAL"
    if within_ret:
        return "RETAIN_ACTIVE"
    if app == "unappraised":
        return "APPRAISAL_REQUIRED"
    if pd:
        return "DELETE_REQUIRED_1725" if req_erase else "REVIEW_PERIODIC_1725"
    return "DISPOSE_STANDARD"


def _require_node() -> None:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")


def test_module_matches_the_committed_bend_source() -> None:
    """``eu_record_disposition.mjs`` must be the module built from this MODEL.bend."""
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "eu_record_disposition.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "eu_record_disposition.mjs", "../../base/NAT.bend", "../../base/BOOL.bend"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from eu_record_disposition.mjs.sha256: "
            "run rules/eu_record_disposition/build.sh"
        )


def test_worked_examples_give_the_hand_worked_answers() -> None:
    _require_node()
    cases = json.loads((MODEL_DIR / "examples.json").read_text())["cases"]
    stripped = [
        {k: v for k, v in c.items() if k not in ("name", "story", "verdict", "provision")}
        for c in cases
    ]
    completed = subprocess.run(
        ["node", str(MODEL_DIR / "run_model.mjs")],
        input=json.dumps(stripped),
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    answers = json.loads(completed.stdout)
    assert {c["name"]: a for c, a in zip(cases, answers, strict=True)} == {
        c["name"]: c["verdict"] for c in cases
    }


def test_exhaustive_parity_across_all_16_reading_switches() -> None:
    """Deduplicated sweep across all 16 switch configs x valid bool tuples x appraisals x clearances x boundaries."""
    _require_node()
    valid_pd_art20 = ((False, False), (True, False), (True, True))
    switch_grid = list(
        itertools.product(
            ("suspend_opening", "allow_opening_except_art20"),
            ("mandatory_erasure", "periodic_review"),
            ("require_closure", "creation_date_clock"),
            ("immediate_on_closure", "after_retention_window"),
        )
    )
    cases = []
    # 1. Non-selected & unappraised across all 16 switch configs, holds, and retention boundaries (0,0), (5,4), (5,5), (5,6)
    for hb, er, ob, aw in switch_grid:
        readings = {
            "holds_block_public_opening": hb,
            "expiry_requires_erasure": er,
            "open_file_blocks_archival_opening": ob,
            "archive_wait_for_retention": aw,
        }
        for pd, art20 in valid_pd_art20:
            for closed, eca, olaf, legal in itertools.product((False, True), repeat=4):
                for app in ("unappraised", "not_selected"):
                    for ret, el in ((0, 0), (5, 4), (5, 5), (5, 6)):
                        cases.append(
                            {
                                "contains_personal_data": pd,
                                "trigger_closed": closed,
                                "retention_years": ret,
                                "elapsed_years": el,
                                "hold_eca_audit": eca,
                                "hold_olaf_investigation": olaf,
                                "hold_legal_claim": legal,
                                "hold_art20_restriction": art20,
                                "appraisal": app,
                                "years_since_archival_origin": 35,
                                "clearance": "cleared",
                                "readings": readings,
                            }
                        )
    # 2. Selected archives across all 16 switch configs x holds x all 4 clearances x retention vs archival boundaries
    for hb, er, ob, aw in switch_grid:
        readings = {
            "holds_block_public_opening": hb,
            "expiry_requires_erasure": er,
            "open_file_blocks_archival_opening": ob,
            "archive_wait_for_retention": aw,
        }
        for pd, art20 in valid_pd_art20:
            for closed, eca, olaf, legal in itertools.product((False, True), repeat=4):
                for clr in ("review_pending", "blocked_exception", "partial_redaction_required", "cleared"):
                    for (ret, el), yao in itertools.product(((10, 4), (10, 10), (40, 15)), (29, 30, 31)):
                        cases.append(
                            {
                                "contains_personal_data": pd,
                                "trigger_closed": closed,
                                "retention_years": ret,
                                "elapsed_years": el,
                                "hold_eca_audit": eca,
                                "hold_olaf_investigation": olaf,
                                "hold_legal_claim": legal,
                                "hold_art20_restriction": art20,
                                "appraisal": "selected",
                                "years_since_archival_origin": yao,
                                "clearance": clr,
                                "readings": readings,
                            }
                        )

    completed = subprocess.run(
        ["node", str(MODEL_DIR / "run_model.mjs")],
        input=json.dumps(cases),
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    actual = json.loads(completed.stdout)
    expected = [reference_disposition(c) for c in cases]
    assert actual == expected


def test_large_integer_boundaries_and_validation_refusals() -> None:
    """Verify compiled Nat arithmetic at 2^24/2^31/2^32/2^48 bounds and direct run() refusals."""
    _require_node()
    script = """
import assert from 'node:assert/strict';
import { run, LARGEST_YEARS } from './run_model.mjs';

const base = {
  contains_personal_data: true,
  trigger_closed: true,
  retention_years: 10,
  elapsed_years: 10,
  hold_eca_audit: false,
  hold_olaf_investigation: false,
  hold_legal_claim: false,
  hold_art20_restriction: false,
  appraisal: 'not_selected',
  years_since_archival_origin: 10,
  clearance: 'review_pending',
};

// Large boundary integers inside [0, 2^48 - 1]
for (const bound of [2 ** 24, 2 ** 31, 2 ** 32]) {
  assert.equal(run({ ...base, retention_years: bound, elapsed_years: bound - 1 }).verdict, 'RETAIN_ACTIVE');
  assert.equal(run({ ...base, retention_years: bound, elapsed_years: bound }).verdict, 'DELETE_REQUIRED_1725');
  assert.equal(run({ ...base, retention_years: bound, elapsed_years: bound + 1 }).verdict, 'DELETE_REQUIRED_1725');
}
assert.equal(run({ ...base, retention_years: LARGEST_YEARS, elapsed_years: LARGEST_YEARS - 1 }).verdict, 'RETAIN_ACTIVE');
assert.equal(run({ ...base, retention_years: LARGEST_YEARS, elapsed_years: LARGEST_YEARS }).verdict, 'DELETE_REQUIRED_1725');

// Refusal cases directly through run()
const badInputs = [
  null,
  [],
  { ...base, unknown_extra: true },
  Object.fromEntries(Object.entries(base).filter(([k]) => k !== 'clearance')),
  { ...base, contains_personal_data: 1 },
  { ...base, retention_years: -1 },
  { ...base, retention_years: 1.5 },
  { ...base, retention_years: -0 },
  { ...base, retention_years: LARGEST_YEARS + 1 },
  { ...base, appraisal: 'archived' },
  { ...base, clearance: 'unknown' },
  { ...base, contains_personal_data: false, hold_art20_restriction: true },
  { ...base, readings: { bogus_switch: 'x' } },
  { ...base, readings: { expiry_requires_erasure: 'invalid' } },
];
for (const bad of badInputs) {
  assert.throws(() => run(bad), RangeError);
}
const protoKeyed = JSON.parse(JSON.stringify(base).replace('{', '{"__proto__":1,'));
assert.throws(() => run(protoKeyed), RangeError);
console.log('ALL_WRAPPER_BOUNDARIES_OK');
"""
    completed = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    assert "ALL_WRAPPER_BOUNDARIES_OK" in completed.stdout
