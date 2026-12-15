"""Tests for tools/build_assurance_register.py. Run with: python -m pytest tests/test_assurance_register.py

None of these needs bend or node: the registers are read from the rules' files.
"""

import importlib.util
import json
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("build_assurance_register",
                                              ROOT / "tools" / "build_assurance_register.py")
register = importlib.util.module_from_spec(SPEC)
sys.modules["build_assurance_register"] = register
SPEC.loader.exec_module(register)

CHECK_SPEC = importlib.util.spec_from_file_location("check_for_register_tests", ROOT / "check.py")
check = importlib.util.module_from_spec(CHECK_SPEC)
CHECK_SPEC.loader.exec_module(check)

RULE_NAMES = sorted(p.name for p in (ROOT / "rules").iterdir() if (p / "MODEL.bend").is_file())
MATRIX_FIELDS = {"boundary", "property", "stated", "enforced", "proved", "domain", "evidence", "limits"}


def load(name):
    return json.loads((ROOT / "rules" / name / "assurance.json").read_text())


def test_the_committed_registers_are_what_the_files_give():
    assert register.main(["--check"]) == 0


def test_building_twice_gives_the_same_text():
    assert register.expected() == register.expected()


def test_the_seven_boundaries_are_the_ones_check_py_enforces():
    assert register.BOUNDARIES == check.BOUNDARIES


@pytest.mark.parametrize("name", RULE_NAMES)
def test_each_register_counts_what_check_py_counts(name):
    reg, counts = load(name), check.rule_counts(ROOT / "rules" / name)
    assert reg["rule"] == name
    assert reg["proofs"]["universal_for_all_claims"] == counts["general"]
    assert reg["proofs"]["single_case_claims"] == counts["single"]
    assert reg["proofs"]["total_claims"] == counts["claims"]
    assert reg["tests"]["worked_examples"] == counts["examples"]
    assert reg["tests"]["planted_mutations"]["count"] == counts["mistakes"]
    assert reg["challenges"]["total"] == counts["challenges"]
    assert reg["challenges"]["by_outcome"]["changed"] == counts["changed"]
    assert reg["challenges"]["by_outcome"]["held"] == counts["held"]
    assert sum(reg["challenges"]["by_boundary"].values()) == counts["challenges"]
    assert sum(reg["challenges"]["by_outcome"].values()) == counts["challenges"]


@pytest.mark.parametrize("name", RULE_NAMES)
def test_each_register_carries_identity_and_metadata(name):
    reg = load(name)
    meta = json.loads((ROOT / "rules" / name / "rule.json").read_text())
    for key in ("status", "reviewed_by", "checked_on", "review_by"):
        assert reg[key] == meta.get(key)
    ident = reg["identity"]
    for key in ("module_sha256", "wrapper_sha256", "rule_json_sha256", "model_sha256"):
        assert len(ident[key]) == 64
    assert ident["module_sha256"] == register.sha256(ROOT / "rules" / name / f"{name}.mjs")
    sources = json.loads((ROOT / "rules" / name / "sources.json").read_text())["sources"]
    assert reg["sources"]["count"] == len(sources) > 0
    assert reg["proofs"]["no_unsafe_checked"] is True
    assert "Lean" in reg["proofs"]["kernel"]


@pytest.mark.parametrize("name", RULE_NAMES)
def test_each_register_matrix_is_well_formed_and_covers_all_seven_boundaries(name):
    rows = load(name)["register"]
    assert {row["boundary"] for row in rows} == set(register.BOUNDARIES)
    for row in rows:
        assert set(row) == MATRIX_FIELDS
        assert row["stated"] in register.STATED
        assert row["enforced"] in register.ENFORCED
        assert row["proved"] in register.PROVED
        assert row["limits"] and row["evidence"]


@pytest.mark.parametrize("name", RULE_NAMES)
def test_nothing_outside_the_formal_model_is_reported_as_proved(name):
    # Implementation, execution, authority and the external facts are never proved: the
    # registers must not blur artefact identity or tests into proof.
    for row in load(name)["register"]:
        if row["boundary"] in ("interpretation", "factual", "authority", "implementation", "execution"):
            assert row["proved"] == "no", row["property"]
        if "mutation" in row["domain"] or "chosen case" in row["domain"]:
            assert row["proved"] == "no", row["property"]


def test_only_cdpa_duration_checks_worked_examples_alone():
    # docs/assurance-boundary.md section 3: nine of ten rules run reference checks.
    only = [n for n in RULE_NAMES
            if load(n)["tests"]["python_reference_tests"]["scope"] == "worked examples only"]
    assert only == ["cdpa_duration"]


def test_the_library_register_adds_up_the_rules():
    lib = json.loads(register.LIBRARY_REGISTER.read_text())
    regs = [load(n) for n in RULE_NAMES]
    assert [r["rule"] for r in lib["rules"]] == RULE_NAMES
    assert lib["totals"]["challenges"] == sum(r["challenges"]["total"] for r in regs)
    assert lib["totals"]["universal_for_all_claims"] == sum(r["proofs"]["universal_for_all_claims"] for r in regs)
    assert sum(lib["challenges_by_boundary"].values()) == lib["totals"]["challenges"]


def test_check_fails_when_a_register_has_drifted(tmp_path, monkeypatch, capsys):
    stale = tmp_path / "assurance-register.json"
    stale.write_text("{}\n")
    monkeypatch.setattr(register, "LIBRARY_REGISTER", stale)
    monkeypatch.setattr(register, "ROOT", tmp_path.parent)
    assert register.main(["--check"]) == 1
    assert "Out of date" in capsys.readouterr().out


def test_check_fails_when_a_rule_register_is_missing(monkeypatch, capsys):
    monkeypatch.setattr(register, "RULE_REGISTER", "no-such-register.json")
    assert register.main(["--check"]) == 1
    assert "no-such-register.json" in capsys.readouterr().out
