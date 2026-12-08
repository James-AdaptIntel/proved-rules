"""The section 12 CDPA 1988 model gives the hand-worked answers.

The model is ``cdpa_duration/MODEL.bend``, run here through the ES
module ``bend`` emits from it. No production code implements section 12, so there is no
parity comparison: this pins the module to its source and to the worked examples.
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = REPO_ROOT / "cdpa_duration"


def test_module_matches_the_committed_bend_source() -> None:
    """``cdpa_duration.mjs`` must be the module built from this MODEL.bend."""
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "cdpa_duration.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "cdpa_duration.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from cdpa_duration.mjs.sha256: "
            "run cdpa_duration/build.sh"
        )


def test_worked_examples_give_the_hand_worked_answers() -> None:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    cases = json.loads((MODEL_DIR / "examples.json").read_text())["cases"]
    completed = subprocess.run(
        ["node", str(MODEL_DIR / "run_model.mjs")],
        input=json.dumps(cases),
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    answers = json.loads(completed.stdout)
    assert {c["name"]: a for c, a in zip(cases, answers, strict=True)} == {
        c["name"]: c["expires_end_of"] for c in cases
    }
