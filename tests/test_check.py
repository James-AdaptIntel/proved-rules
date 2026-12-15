"""Tests for check.py. Run with: python -m pytest tests/test_check.py

None of these needs bend or node: the steps that call them are replaced by small fakes.
"""

import hashlib
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("check", ROOT / "check.py")
check = importlib.util.module_from_spec(SPEC)
sys.modules["check"] = check
SPEC.loader.exec_module(check)

# Every rule in the library, so that a new rule's planted-mistakes check is tested too.
RULE_NAMES = sorted(
    folder.name for folder in (ROOT / "rules").iterdir()
    if (folder / "mistakes.py").is_file()
)
# The same, and base/, whose mistakes are planted in DATE.bend.
TARGET_NAMES = [*RULE_NAMES, "base"]


def folder_of(name: str) -> Path:
    """A rule's folder, or base/, the files the rules share, which sits beside rules/."""
    return ROOT / "base" if name == "base" else ROOT / "rules" / name


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


# ---- files_present -----------------------------------------------------------------------


def make_full_rule(tmp_path, name="made_up"):
    rule = tmp_path / name
    (rule / "reviews").mkdir(parents=True)
    for file in check.REQUIRED + [f"{name}.mjs", f"{name}.mjs.sha256"]:
        (rule / file).write_text("x")
    (rule / "reviews" / "x.md").write_text("x")
    return rule


def test_files_present_passes_with_every_file(tmp_path):
    ok, message = check.files_present(make_full_rule(tmp_path))
    assert ok, message


def test_files_present_names_a_missing_required_file(tmp_path):
    rule = make_full_rule(tmp_path)
    (rule / "LAWS.bend").unlink()
    ok, message = check.files_present(rule)
    assert not ok
    assert "LAWS.bend" in message


def test_files_present_names_a_missing_module(tmp_path):
    rule = make_full_rule(tmp_path)
    (rule / "made_up.mjs.sha256").unlink()
    ok, message = check.files_present(rule)
    assert not ok
    assert "made_up.mjs.sha256" in message


def test_files_present_needs_a_review_file(tmp_path):
    rule = make_full_rule(tmp_path)
    (rule / "reviews" / "x.md").unlink()
    (rule / "reviews" / "notes.txt").write_text("not markdown")
    ok, message = check.files_present(rule)
    assert not ok
    assert "reviews" in message


# ---- no_unsafe ---------------------------------------------------------------------------


def test_no_unsafe_fails_on_a_top_level_file(tmp_path):
    (tmp_path / "MODEL.bend").write_text("fine\n@unsafe def x\n")
    ok, message = check.no_unsafe(tmp_path)
    assert not ok
    assert "MODEL.bend:2" in message


def test_no_unsafe_fails_on_a_file_in_a_folder_beneath(tmp_path):
    (tmp_path / "lib" / "deep").mkdir(parents=True)
    (tmp_path / "lib" / "deep" / "HELPER.bend").write_text("@unsafe def x\n")
    ok, message = check.no_unsafe(tmp_path)
    assert not ok
    assert "HELPER.bend:1" in message


def test_no_unsafe_passes_when_none_is_marked(tmp_path):
    (tmp_path / "MODEL.bend").write_text("def x: 1\n")
    (tmp_path / "lib").mkdir()
    (tmp_path / "lib" / "HELPER.bend").write_text("def y: 2\n")
    assert check.no_unsafe(tmp_path)[0]


# ---- module_is_current -------------------------------------------------------------------


class Setup:
    """A made-up library under tmp_path with one rule and a fake bend."""

    def __init__(self, tmp_path, monkeypatch):
        self.root = tmp_path
        self.rule = tmp_path / "rules" / "made_up"
        self.rule.mkdir(parents=True)
        self.model = b"model text"
        self.module = b"module text"
        self.rebuilt = self.module
        (self.rule / "MODEL.bend").write_bytes(self.model)
        (self.rule / "made_up.mjs").write_bytes(self.module)
        monkeypatch.setattr(check, "ROOT", tmp_path)
        monkeypatch.setattr(check, "run", self.fake_run)

    def fake_run(self, command, cwd):
        assert command[:3] == ["bend", "MODEL.bend", "-o"]
        Path(command[3]).write_bytes(self.rebuilt)
        return True, ""

    def record(self, *lines):
        text = "".join(f"{digest}  {name}\n" for digest, name in lines)
        (self.rule / "made_up.mjs.sha256").write_text(text)

    def right_record(self, *extra):
        self.record((sha(self.model), "MODEL.bend"), (sha(self.module), "made_up.mjs"), *extra)


@pytest.fixture
def lib(tmp_path, monkeypatch):
    return Setup(tmp_path, monkeypatch)


def test_module_is_current_passes_when_all_is_right(lib):
    lib.right_record()
    ok, message = check.module_is_current(lib.rule)
    assert ok, message


def test_module_is_current_needs_a_line_for_the_model(lib):
    lib.record((sha(lib.module), "made_up.mjs"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "MODEL.bend" in message


def test_module_is_current_fails_on_a_stale_model_hash(lib):
    lib.record(("0" * 64, "MODEL.bend"), (sha(lib.module), "made_up.mjs"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "MODEL.bend does not match" in message


def test_module_is_current_fails_on_a_stale_module_hash(lib):
    lib.record((sha(lib.model), "MODEL.bend"), ("0" * 64, "made_up.mjs"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "made_up.mjs does not match" in message


def make_neighbour(lib):
    other = lib.root / "rules" / "other_rule"
    other.mkdir()
    (other / "MODEL.bend").write_bytes(b"neighbour model")
    return b"neighbour model"


def test_module_is_current_checks_a_neighbour_line_that_is_right(lib):
    data = make_neighbour(lib)
    lib.right_record((sha(data), "../other_rule/MODEL.bend"))
    ok, message = check.module_is_current(lib.rule)
    assert ok, message


def test_module_is_current_checks_a_neighbour_line_that_is_stale(lib):
    make_neighbour(lib)
    lib.right_record(("0" * 64, "../other_rule/MODEL.bend"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "../other_rule/MODEL.bend does not match" in message


def test_module_is_current_refuses_a_file_outside_rules(lib):
    outside = lib.root / "outside.txt"
    outside.write_bytes(b"outside")
    lib.right_record((sha(b"outside"), "../../outside.txt"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "not a file under rules/" in message


def test_module_is_current_accepts_a_line_for_a_file_of_base(lib):
    # A rule that imports base/DATE.bend records its hash, as chaps records its neighbour's.
    (lib.root / "base").mkdir()
    (lib.root / "base" / "DATE.bend").write_bytes(b"the dates")
    lib.right_record((sha(b"the dates"), "../../base/DATE.bend"))
    ok, message = check.module_is_current(lib.rule)
    assert ok, message


def test_module_is_current_checks_a_line_for_a_file_of_base_that_is_stale(lib):
    (lib.root / "base").mkdir()
    (lib.root / "base" / "DATE.bend").write_bytes(b"the dates, changed")
    lib.right_record((sha(b"the dates"), "../../base/DATE.bend"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "../../base/DATE.bend does not match" in message


def test_module_is_current_refuses_a_file_beside_base_and_not_in_it(lib):
    (lib.root / "base").mkdir()
    (lib.root / "baseline.bend").write_bytes(b"not in base")
    lib.right_record((sha(b"not in base"), "../../baseline.bend"))
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "not a file under rules/ or base/" in message


def test_module_is_current_refuses_a_line_that_is_not_a_hash_and_a_name(lib):
    # One space where shasum writes two: the line must not be passed over in silence.
    make_neighbour(lib)
    lib.right_record()
    record = lib.rule / "made_up.mjs.sha256"
    record.write_text(record.read_text() + f"{'0' * 64} ../other_rule/MODEL.bend\n")
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "two spaces" in message


def test_module_is_current_passes_over_a_blank_line(lib):
    lib.right_record()
    record = lib.rule / "made_up.mjs.sha256"
    record.write_text(record.read_text() + "\n")
    ok, message = check.module_is_current(lib.rule)
    assert ok, message


def test_module_is_current_fails_when_the_rebuild_differs(lib):
    lib.right_record()
    lib.rebuilt = b"a different module"
    ok, message = check.module_is_current(lib.rule)
    assert not ok
    assert "is not what MODEL.bend builds" in message


# ---- base/, the files every rule shares --------------------------------------------------


def make_base(tmp_path, monkeypatch, skip=()):
    base = tmp_path / "base"
    base.mkdir()
    for name in check.BASE_REQUIRED:
        if name not in skip:
            (base / name).write_text("x")
    monkeypatch.setattr(check, "ROOT", tmp_path)
    return base


def test_base_is_the_folder_beside_rules(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    (tmp_path / "rules" / "made_up").mkdir(parents=True)
    assert check.is_base(base)
    assert not check.is_base(tmp_path / "rules" / "made_up")
    assert not check.is_base(tmp_path / "rules" / "base")


def test_base_needs_its_model_lemmas_claims_proofs_and_mistakes(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    ok, message = check.files_present(base)
    assert ok, message
    for name in check.BASE_REQUIRED:
        (base / name).rename(base / "elsewhere")
        ok, message = check.files_present(base)
        (base / "elsewhere").rename(base / name)
        assert not ok
        assert name in message


def test_base_is_not_asked_for_what_only_a_rule_has(tmp_path, monkeypatch):
    # No built module, rule description, worked examples, front page row or challenge record.
    base = make_base(tmp_path, monkeypatch)
    labels = [label for label, _ in check.steps(base, verdict=True)]
    assert labels[0] == "required files"
    assert any("planted mistakes" in label for label in labels)
    assert any("DATE.bend" in label for label in labels)
    for label in labels:
        assert not label.startswith(("rule description", "built module", "worked examples",
                                     "challenge record", "front page counts")), label


def test_base_skips_the_kernel_recheck_when_asked(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    steps = dict(check.steps(base, verdict=False))
    assert steps["proofs rechecked by the Lean kernel (--verdict)"] is None


def test_a_rule_is_still_given_every_step(tmp_path, monkeypatch):
    make_base(tmp_path, monkeypatch)
    rule = tmp_path / "rules" / "made_up"
    rule.mkdir(parents=True)
    labels = [label for label, _ in check.steps(rule, verdict=True)]
    for wanted in ("required files", "rule description (rule.json)", "worked examples (pytest)",
                   "challenge record", "front page counts"):
        assert any(label.startswith(wanted) for label in labels), wanted


def test_base_is_checked_for_unsafe_like_a_rule(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    (base / "DATE.bend").write_text("@unsafe def f() -> Nat:\n  1n\n")
    ok, message = check.no_unsafe(base)
    assert not ok
    assert "DATE.bend:1" in message


def test_the_lemmas_of_base_are_each_checked_on_their_own(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    seen = []

    def fake(command, cwd):
        seen.append(command)
        return (command[1] != "NAT.bend"), "SOME PROOFS FAIL" if command[1] == "NAT.bend" else "ALL PROOFS CHECK"

    monkeypatch.setattr(check, "proofs_hold", fake)
    ok, message = check.lemmas_hold(base)
    assert not ok
    assert message.startswith("NAT.bend:")
    assert [command[1] for command in seen] == ["BOOL.bend", "NAT.bend"]


def test_the_lemmas_of_base_are_rechecked_by_the_kernel_only_when_the_verdict_is_on(tmp_path, monkeypatch):
    base = make_base(tmp_path, monkeypatch)
    seen = []
    monkeypatch.setattr(check, "proofs_hold", lambda command, cwd: (seen.append(command) or (True, "")))
    assert check.lemmas_hold(base, verdict=True)[0]
    assert seen == [["bend", "BOOL.bend", "--verdict"], ["bend", "NAT.bend", "--verdict"]]
    seen.clear()
    assert check.lemmas_hold(base)[0]
    assert seen == [["bend", "BOOL.bend"], ["bend", "NAT.bend"]]
    steps = dict(check.steps(base, verdict=True))
    assert steps["lemmas rechecked by the Lean kernel (--verdict)"] is not None
    steps = dict(check.steps(base, verdict=False))
    assert steps["lemmas rechecked by the Lean kernel (--verdict)"] is None


def test_the_real_base_has_every_file_and_none_marked_unsafe():
    ok, message = check.files_present(ROOT / "base")
    assert ok, message
    ok, message = check.no_unsafe(ROOT / "base")
    assert ok, message


def test_check_py_takes_base_by_name(tmp_path):
    # Asked for by name, base is a target and the library-wide steps can be left out; a name
    # that is no folder is still refused.
    done = subprocess.run([sys.executable, str(ROOT / "check.py"), "no_such_rule", "--no-library"],
                          capture_output=True, text=True, timeout=120, cwd=ROOT)
    assert done.returncode == 2
    assert "No such rule folder" in done.stdout


def test_the_ci_list_of_targets_has_base_before_the_library():
    workflow = (ROOT / ".github" / "workflows" / "check.yml").read_text()
    assert '["base", "library"]' in workflow
    assert 'python check.py base --no-library' in workflow


# ---- challenge_record and tally ----------------------------------------------------------


def entry(position, **changes):
    base = {
        "id": position, "date": "2026-01-02", "from": "a reader", "using": "a tool",
        "challenge": "a question", "outcome": "held", "done": "nothing needed",
        "boundary": "interpretation",
    }
    base.update(changes)
    return base


def make_record(tmp_path, monkeypatch, challenges, cell_text=None, rule_field="made_up"):
    rule = tmp_path / "rules" / "made_up"
    rule.mkdir(parents=True)
    (rule / "challenges.json").write_text(
        json.dumps({"rule": rule_field, "challenges": challenges}))
    if cell_text is None:
        open_count = sum(c.get("outcome") == "open" for c in challenges)
        cell_text = f"[{len(challenges)}](rules/made_up/challenges.json)"
        if open_count:
            cell_text += f" *({open_count} open)*"
    (tmp_path / "README.md").write_text(
        f"| [made up](rules/made_up/) | Area | Source | 1 | 1 | 1 | {cell_text} |\n")
    monkeypatch.setattr(check, "ROOT", tmp_path)
    return rule


def test_tally_counts_each_outcome():
    challenges = [entry(1), entry(2, outcome="changed"), entry(3)]
    assert check.tally(challenges) == "3 challenges: 1 changed, 2 held"


def test_tally_mentions_open_entries_only_when_there_are_some():
    assert ", 1 open" in check.tally([entry(1), entry(2, outcome="open", done="")])
    assert "open" not in check.tally([entry(1)])


def test_challenge_record_passes_and_returns_the_tally(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1), entry(2, outcome="changed")])
    ok, message = check.challenge_record(rule)
    assert ok, message
    assert message == "2 challenges: 1 changed, 1 held"


def test_challenge_record_allows_an_open_entry_without_done(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1, outcome="open", done="")])
    ok, message = check.challenge_record(rule)
    assert ok, message
    assert message.endswith("1 open")


def test_challenge_record_fails_on_ids_out_of_order(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1), entry(3)])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "ids must run" in message


@pytest.mark.parametrize("date", ["02/01/2026", "2026-1-2", "2026-01-02T00:00", "yesterday"])
def test_challenge_record_fails_on_a_date_not_in_the_form(tmp_path, monkeypatch, date):
    rule = make_record(tmp_path, monkeypatch, [entry(1, date=date)])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "YYYY-MM-DD" in message


def test_challenge_record_fails_on_a_missing_field(tmp_path, monkeypatch):
    broken = entry(1)
    del broken["using"]
    rule = make_record(tmp_path, monkeypatch, [broken], cell_text="[1](rules/made_up/challenges.json)")
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "using is missing" in message


def test_challenge_record_fails_on_an_outcome_not_allowed(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1, outcome="won")])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "outcome must be one of" in message


@pytest.mark.parametrize("boundary", [None, "", "legal", "Proof", ["proof"]])
def test_challenge_record_fails_on_a_boundary_not_in_the_seven(tmp_path, monkeypatch, boundary):
    broken = entry(1, boundary=boundary)
    if boundary is None:
        del broken["boundary"]
    rule = make_record(tmp_path, monkeypatch, [broken])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "boundary must be one of" in message


@pytest.mark.parametrize("also", ["proof", ["legal"], ["interpretation"], ["proof", "proof"]])
def test_challenge_record_fails_on_bad_secondary_boundaries(tmp_path, monkeypatch, also):
    rule = make_record(tmp_path, monkeypatch, [entry(1, secondary_boundaries=also)])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "secondary_boundaries" in message


def test_challenge_record_allows_a_second_boundary(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1, secondary_boundaries=["factual"])])
    ok, message = check.challenge_record(rule)
    assert ok, message


@pytest.mark.parametrize("name", RULE_NAMES)
def test_every_challenge_in_the_library_names_one_of_the_seven_boundaries(name):
    challenges = json.loads((ROOT / "rules" / name / "challenges.json").read_text())["challenges"]
    assert challenges
    for c in challenges:
        assert c["boundary"] in check.BOUNDARIES, (name, c["id"])
        assert all(b in check.BOUNDARIES and b != c["boundary"]
                   for b in c.get("secondary_boundaries", [])), (name, c["id"])


def test_challenge_record_fails_when_the_front_page_has_another_tally(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1)], cell_text="[9](rules/made_up/challenges.json)")
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "[1](rules/made_up/challenges.json)" in message
    assert "1 challenges: 0 changed, 1 held" in message


def test_challenge_record_fails_when_open_count_differs_on_front_page(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1, outcome="open", done="")],
                       cell_text="[1](rules/made_up/challenges.json)")
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "[1](rules/made_up/challenges.json) *(1 open)*" in message


def test_challenge_record_fails_when_the_rule_name_is_wrong(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1)], rule_field="another")
    ok, _ = check.challenge_record(rule)
    assert not ok


# ---- front_page_counts ------------------------------------------------------------------

LAWS_WITH_A_VARIABLE_AND_A_SINGLE_CASE = """\
def helper(x: Nat) -> Bool:
  # for x: Nat
  match x:
    case 1n:
      True{}

# law commented_out:
#   for +x: Nat

law with_two_variables:
  for +made: Nat
  for +available: +Maybe<Nat>
  for h: {Nat.is_le(made, available) == True{} : Bool}
  {made == available : Bool}

law about_one_case:
  {M.next(6n) == 0n : Nat}
"""

FRONT_LAWS = """\
law first_every_case:
  for +made: Nat
  {made == made : Nat}

law second_every_case:
  for +made: Nat
  for h: {made == made : Bool}
  {made == made : Nat}

law single_one:
  {1n == 1n : Nat}

law single_two:
  {2n == 2n : Nat}

law single_three:
  {3n == 3n : Nat}
"""


def make_front_page(tmp_path, monkeypatch, laws_text, cases, planted=3,
                    claims_col=None, examples_col=None, mutants_col=None, full_row=None):
    rule = tmp_path / "rules" / "made_up"
    rule.mkdir(parents=True)
    (rule / "LAWS.bend").write_text(laws_text)
    (rule / "examples.json").write_text(json.dumps({"cases": [{"case": n} for n in range(cases)]}))
    (rule / "mistakes.py").write_text(f"MUTANTS = {list(range(planted))!r}\n")
    general, single = check.claim_counts(laws_text)
    if full_row is None:
        c = str(general + single) if claims_col is None else str(claims_col)
        e = str(cases) if examples_col is None else str(examples_col)
        m = str(planted) if mutants_col is None else str(mutants_col)
        full_row = f"| [made up](rules/made_up/) | Area | Source | {c} | {e} | {m} | [0](rules/made_up/challenges.json) |"
    (tmp_path / "README.md").write_text(full_row + "\n")
    monkeypatch.setattr(check, "ROOT", tmp_path)
    return rule


def test_claim_counts_splits_claims_that_hold_in_every_case_from_single_cases():
    # The def and the commented-out law hold no claim, whatever their lines say.
    assert check.claim_counts(LAWS_WITH_A_VARIABLE_AND_A_SINGLE_CASE) == (1, 1)


def test_claim_counts_treats_a_law_with_only_a_hypothesis_as_a_single_case():
    text = "law hypothesis_only:\n  for h: {Nat.is_le(1n, 2n) == True{} : Bool}\n  {1n == 1n : Nat}\n"
    assert check.claim_counts(text) == (0, 1)


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_claim_counts_totals_the_law_blocks_of_a_real_rule(rule):
    text = (ROOT / "rules" / rule / "LAWS.bend").read_text()
    general, single = check.claim_counts(text)
    laws = sum(1 for line in text.splitlines() if line.startswith("law "))
    assert general + single == laws


def test_front_page_counts_passes_and_returns_the_split(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4)
    ok, message = check.front_page_counts(rule)
    assert ok, message
    assert message == "5 claims: 2 for every case, 3 single cases; 4 worked examples; 3 planted mistakes"


def test_front_page_counts_fails_when_the_row_is_malformed(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4,
                           full_row="| [made up](rules/made_up/) | Area | 5 |")
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert "the front page row for this rule must give" in message


def test_front_page_counts_fails_when_the_total_is_wrong(tmp_path, monkeypatch):
    # A number ending in the right digits must not do: 126 is not 26.
    laws = "".join(f"law single_{n}:\n  {{{n}n == {n}n : Nat}}\n\n" for n in range(26))
    rule = make_front_page(tmp_path, monkeypatch, laws, 2, claims_col=126)
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert 'Claims "26"' in message


def test_front_page_counts_fails_when_the_number_of_worked_examples_is_wrong(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4, examples_col=9)
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert 'Examples "4"' in message


def test_front_page_counts_fails_when_the_number_of_planted_mistakes_is_wrong(tmp_path, monkeypatch):
    # 13 on the page must not do for 3 in the file.
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4, mutants_col=13)
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert 'Mutants "3"' in message


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_front_page_counts_passes_on_the_real_front_page(rule):
    ok, message = check.front_page_counts(ROOT / "rules" / rule)
    assert ok, message


def test_the_front_page_total_of_planted_mistakes_is_the_sum_over_the_rules():
    # The front page Total row and body text match the sums across all rules.
    counts = [check.rule_counts(ROOT / "rules" / rule) for rule in RULE_NAMES]
    claims = sum(c["claims"] for c in counts)
    examples = sum(c["examples"] for c in counts)
    planted = sum(c["mistakes"] for c in counts)
    challenges = sum(c["challenges"] for c in counts)
    readme_text = (ROOT / "README.md").read_text()
    total_rows = [line for line in readme_text.splitlines() if line.startswith(f"| **Total ({len(RULE_NAMES)} rules)** |")]
    assert len(total_rows) == 1
    cells = [cell.strip() for cell in total_rows[0].split("|")]
    assert cells[4] == f"**{claims:,}**"
    assert cells[5] == f"**{examples:,}**"
    assert cells[6] == f"**{planted:,}**"
    assert cells[7] == f"**{challenges:,}**"
    assert f"all {planted} refused" in readme_text


# ---- proofs_hold -------------------------------------------------------------------------


def finished(monkeypatch, code, out="", err=""):
    done = subprocess.CompletedProcess([], code, out, err)
    monkeypatch.setattr(check, "finish", lambda command, cwd: done)


def test_proofs_hold_when_clean_with_the_all_clear_line(monkeypatch, tmp_path):
    finished(monkeypatch, 0, "ALL PROOFS CHECK\n")
    assert check.proofs_hold(["bend"], tmp_path)[0] is True


def test_proofs_do_not_hold_without_the_all_clear_line(monkeypatch, tmp_path):
    finished(monkeypatch, 0, "something else\n")
    assert check.proofs_hold(["bend"], tmp_path)[0] is False


def test_proofs_do_not_hold_when_the_exit_code_is_not_zero(monkeypatch, tmp_path):
    finished(monkeypatch, 1, "ALL PROOFS CHECK\n")
    assert check.proofs_hold(["bend"], tmp_path)[0] is False


def test_proofs_do_not_hold_when_the_line_is_only_on_stderr(monkeypatch, tmp_path):
    finished(monkeypatch, 0, "", "ALL PROOFS CHECK\n")
    assert check.proofs_hold(["bend"], tmp_path)[0] is False


def test_proofs_do_not_hold_when_a_failure_is_also_reported(monkeypatch, tmp_path):
    finished(monkeypatch, 0, "ALL PROOFS CHECK\n", "SOME PROOFS FAIL\n")
    assert check.proofs_hold(["bend"], tmp_path)[0] is False


def test_proofs_do_not_hold_when_the_run_took_too_long(monkeypatch, tmp_path):
    monkeypatch.setattr(check, "finish", lambda command, cwd: None)
    ok, message = check.proofs_hold(["bend"], tmp_path)
    assert ok is False
    assert message == check.TOO_LONG


# ---- the browser entry -------------------------------------------------------------------


def browser_step():
    """The library step that holds browser.mjs to the rules."""
    found = [step for label, step in check.library_steps() if "browser.mjs" in label]
    assert len(found) == 1
    return found[0]


def test_the_library_steps_run_the_evals_tests_in_a_step_of_their_own():
    labels = [label for label, _ in check.library_steps()]
    assert sum("pytest evals/" in label for label in labels) == 1
    assert sum("pytest tests/" in label for label in labels) == 1


def copy_of_the_library(tmp_path):
    """What lib/build_browser.mjs reads, copied where a test can change it."""
    for name in ("index.mjs", "browser.mjs"):
        shutil.copy(ROOT / name, tmp_path / name)
    shutil.copytree(ROOT / "lib", tmp_path / "lib")
    for rule in sorted((ROOT / "rules").iterdir()):
        if (rule / "rule.json").exists():
            target = tmp_path / "rules" / rule.name
            target.mkdir(parents=True)
            for file in (*rule.glob("*.mjs"), *rule.glob("*.sha256"), rule / "rule.json"):
                shutil.copy(file, target / file.name)
    return tmp_path


def test_the_browser_entry_step_passes_on_the_library_as_it_is():
    ok, message = browser_step()()
    assert ok, message


def test_the_browser_entry_step_fails_when_browser_mjs_was_edited(tmp_path, monkeypatch):
    copy = copy_of_the_library(tmp_path)
    monkeypatch.setattr(check, "ROOT", copy)
    assert browser_step()()[0]
    with (copy / "browser.mjs").open("a") as handle:
        handle.write("// edited by hand\n")
    ok, message = browser_step()()
    assert not ok
    assert "node lib/build_browser.mjs" in message


def test_the_browser_entry_step_fails_when_a_rule_description_has_moved_on(tmp_path, monkeypatch):
    copy = copy_of_the_library(tmp_path)
    monkeypatch.setattr(check, "ROOT", copy)
    path = copy / "rules" / "cdpa_duration" / "rule.json"
    rule = json.loads(path.read_text())
    rule["review_by"] = "2031-01-01"
    path.write_text(json.dumps(rule, indent=2) + "\n")
    ok, message = browser_step()()
    assert not ok
    assert "browser.mjs is not what" in message


def test_the_browser_entry_step_fails_when_a_built_module_is_not_the_one_recorded(tmp_path, monkeypatch):
    copy = copy_of_the_library(tmp_path)
    monkeypatch.setattr(check, "ROOT", copy)
    with (copy / "rules" / "cdpa_duration" / "cdpa_duration.mjs").open("a") as handle:
        handle.write("// changed after it was checked\n")
    ok, message = browser_step()()
    assert not ok
    assert "not the file its recorded hash names" in message


def test_the_browser_entry_step_fails_when_a_wrapper_changes(tmp_path, monkeypatch):
    copy = copy_of_the_library(tmp_path)
    monkeypatch.setattr(check, "ROOT", copy)
    with (copy / "rules" / "cdpa_duration" / "run_model.mjs").open("a") as handle:
        handle.write("// wrapper changed after browser.mjs was generated\n")
    ok, message = browser_step()()
    assert not ok
    assert "browser.mjs is not what" in message


# ---- run ---------------------------------------------------------------------------------


def test_run_stops_a_step_that_takes_too_long(monkeypatch, tmp_path):
    monkeypatch.setattr(check, "STEP_LIMIT", 1)
    started = time.monotonic()
    result = check.run([sys.executable, "-c", "import time; time.sleep(30)"], tmp_path)
    assert result == (False, check.TOO_LONG)
    assert time.monotonic() - started < 15


@pytest.mark.skipif(not hasattr(os, "killpg"), reason="needs process groups")
def test_run_stops_what_a_slow_step_started(monkeypatch, tmp_path):
    # The step starts a process of its own that keeps the step's output open and would
    # outlive it. Both must be gone when the step is stopped.
    note = tmp_path / "pid"
    inner = "import time; time.sleep(60)"
    outer = (
        "import subprocess, sys, time, pathlib; "
        f"child = subprocess.Popen([sys.executable, '-c', {inner!r}]); "
        f"pathlib.Path({str(note)!r}).write_text(str(child.pid)); time.sleep(60)"
    )
    monkeypatch.setattr(check, "STEP_LIMIT", 2)
    started = time.monotonic()
    result = check.run([sys.executable, "-c", outer], tmp_path)
    assert result == (False, check.TOO_LONG)
    assert time.monotonic() - started < 9
    pid = int(note.read_text())
    for _ in range(50):
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            break
        time.sleep(0.1)
    else:
        pytest.fail("the process the step started is still running")


def test_run_reports_a_failing_command(tmp_path):
    ok, out = check.run([sys.executable, "-c", "import sys; print('bad'); sys.exit(3)"], tmp_path)
    assert ok is False
    assert "bad" in out


def test_run_reports_a_passing_command_with_its_output(tmp_path):
    ok, out = check.run([sys.executable, "-c", "print('all well')"], tmp_path)
    assert ok is True
    assert out == "all well"


# ---- the planted-mistakes checks ---------------------------------------------------------

MSPEC = importlib.util.spec_from_file_location("mutation_check", ROOT / "mutation_check.py")
mutation_check = importlib.util.module_from_spec(MSPEC)
sys.modules["mutation_check"] = mutation_check
MSPEC.loader.exec_module(mutation_check)


def done(code, out="", err=""):
    return subprocess.CompletedProcess([], code, out, err)


FAILED_AT = "SOME PROOFS FAIL\nError:\n- expected : x\nLocation: {}\n12 | def ..."


def test_mutation_check_refuses_to_pass_with_nothing_planted(capsys):
    assert mutation_check.check(ROOT / "rules" / RULE_NAMES[0], [], lambda answer: answer) == 1
    assert "nothing was shown" in capsys.readouterr().out


def test_every_rule_keeps_only_its_list_and_no_runner_of_its_own():
    for rule in TARGET_NAMES:
        assert not (folder_of(rule) / "mutation_check.py").exists(), rule


@pytest.mark.parametrize("rule", TARGET_NAMES)
def test_each_planted_mistake_names_a_claim_and_fits_the_model(rule):
    # Each mistake has a name, text found once in MODEL.bend (for a rule, MODEL.bend or the
    # shared base/DATE.bend; for base, DATE.bend), its replacement, and a claim of LAWS.bend
    # whose proof the check then shows to be refused. Names are not repeated.
    folder = folder_of(rule)
    models = [path.read_text() for path in mutation_check.homes(folder)]
    claims = mutation_check.claims(folder)
    mutants = mutation_check.load(folder).MUTANTS
    assert mutants
    for mutant in mutants:
        assert len(mutant) == 4, mutant[0]
        name, old, new, claim = mutant
        assert sum(model.count(old) for model in models) == 1, name
        assert old != new, name
        assert claim in claims, name
    names = [mutant[0] for mutant in mutants]
    assert len(names) == len(set(names))


@pytest.mark.parametrize("rule", TARGET_NAMES)
def test_no_planted_mistake_holds_a_large_number(rule):
    # bend writes a number out one step at a time. A planted mistake that put 10000n into a
    # model took it to the edge of its call stack: refused on most runs, and on a few an
    # overflow with no verdict. Numbers in what is planted are kept well below that: a year
    # is allowed, a sum in pence of 3000 or more is not.
    for mutant in mutation_check.load(folder_of(rule)).MUTANTS:
        name, planted = mutant[0], mutant[2]
        numbers = [int(digits) for digits in re.findall(r"(\d+)n\b", planted)]
        assert all(number < 3000 for number in numbers), name


@pytest.mark.parametrize("rule", TARGET_NAMES)
def test_no_model_claim_or_proof_holds_a_number_above_5000(rule):
    # The same edge, from the other side: the largest number written in any rule is 5000 (one
    # claim of the CHAPS rule), and the proofs check with it. A larger one should be a choice
    # somebody makes knowing this, not something that slips in.
    for path in sorted(folder_of(rule).rglob("*.bend")):
        numbers = [int(digits) for digits in re.findall(r"\b(\d+)n\b", path.read_text())]
        assert all(number <= 5000 for number in numbers), path.name


def test_mutation_check_calls_a_clean_run_passed():
    assert mutation_check.not_refused(done(0, "ALL PROOFS CHECK\n")) == "PASSED"


def test_mutation_check_reports_a_run_that_broke():
    killed = mutation_check.not_refused(done(-9))
    assert killed.startswith("NEITHER REFUSED NOR PASSED")
    assert "-9" in killed
    errored = mutation_check.not_refused(done(1, "", "Error: something broke\n"))
    assert errored.startswith("NEITHER REFUSED NOR PASSED")
    assert "1" in errored
    assert "Error: something broke" in errored
    quiet = mutation_check.not_refused(done(0, "no all-clear here\n"))
    assert quiet.startswith("NEITHER REFUSED NOR PASSED")
    assert "0" in quiet


def test_refused_needs_every_sign():
    assert mutation_check.refused(done(1, "", FAILED_AT.format("Laws.a")))
    # A crash, an all-clear, a clean exit or no place named is not a refusal.
    assert not mutation_check.refused(done(1, "", "Maximum call stack size exceeded"))
    assert not mutation_check.refused(done(1, "ALL PROOFS CHECK\n", FAILED_AT.format("Laws.a")))
    assert not mutation_check.refused(done(0, "", FAILED_AT.format("Laws.a")))
    assert not mutation_check.refused(done(1, "", "SOME PROOFS FAIL\nError: 3 TODOs found.\n"))


def test_refused_at_looks_at_the_first_place_named():
    assert mutation_check.refused_at(done(1, "", FAILED_AT.format("Laws.a")), "a")
    assert not mutation_check.refused_at(done(1, "", FAILED_AT.format("Laws.b")), "a")
    assert not mutation_check.refused_at(done(1, "", FAILED_AT.format("Laws.ab")), "a")


def test_a_proof_left_alone_holds_only_when_bend_names_no_place():
    todos = "SOME PROOFS FAIL\nError: 61 TODOs found.\nThe code is incomplete\n"
    assert mutation_check.holds_alone(done(1, "", todos))
    assert not mutation_check.holds_alone(done(1, "", FAILED_AT.format("Laws.a") + todos))
    assert not mutation_check.holds_alone(done(1, "", "Maximum call stack size exceeded"))
    assert not mutation_check.holds_alone(done(0, "ALL PROOFS CHECK\n"))


PROOFS = """import Base
import ./LAWS.bend as Laws

# A helper claim, used by the proof of b.
law step:
  for x: Nat
  {x == x : Nat}

def step(x):
  {==}

def twice(x: Nat) -> Nat:
  Nat.add(x, x)

# The proof of a.
def Laws.a(x):
  {==}

def Laws.b(x):
  step(x)

def Laws.c(x):
  Laws.b(x)
"""


def names_kept(text):
    return [mutation_check.proof_name(block) for block in mutation_check.blocks(text)
            if mutation_check.proof_name(block)]


def test_alone_keeps_one_proof_and_the_definitions_that_are_not_proofs():
    kept = mutation_check.alone(PROOFS, "a")
    assert names_kept(kept) == ["twice", "Laws.a"]
    assert "law step:" in kept  # the helper claim is still stated, and left open
    assert "# The proof of a." in kept


def test_alone_keeps_the_proofs_a_proof_rests_on_in_turn():
    assert names_kept(mutation_check.alone(PROOFS, "c")) == ["step", "twice", "Laws.b", "Laws.c"]
    assert mutation_check.uses(PROOFS, "c") == {"step", "Laws.b", "Laws.c"}
    assert mutation_check.uses(PROOFS, "a") == {"Laws.a"}


def test_a_lemma_written_as_a_typed_def_is_traced_through():
    # A lemma can be a def written with its type. A proof that uses it rests on it, and on
    # whatever proofs of stated claims the lemma uses in turn, which must be kept.
    text = PROOFS + """
def lemma(x: Nat) -> {x == x : Nat}:
  step(x)

def Laws.d(x):
  lemma(x)
"""
    assert mutation_check.uses(text, "d") == {"Laws.d", "lemma", "step"}
    assert "step" in names_kept(mutation_check.alone(text, "d"))
    assert "Laws.b" not in names_kept(mutation_check.alone(text, "d"))


def test_alone_refuses_a_claim_with_no_proof():
    with pytest.raises(RuntimeError):
        mutation_check.alone(PROOFS, "d")


def test_refused_for_counts_a_place_the_proof_rests_on_and_no_other():
    assert mutation_check.refused_for(done(1, "", FAILED_AT.format("step")), PROOFS, "c")
    assert mutation_check.refused_for(done(1, "", FAILED_AT.format("Laws.c")), PROOFS, "c")
    assert not mutation_check.refused_for(done(1, "", FAILED_AT.format("Laws.a")), PROOFS, "c")


# Each of these names other proofs only where a name is not a use of them: in a comment, in
# quoted text or in a def header. The proof of d uses nothing but itself.
NAMED_NOT_USED = {
    "the comment over the next proof": """
def Laws.d(x):
  {==}

# Unlike Laws.c, the next one needs no step.
def Laws.e(x):
  {==}
""",
    "comments beside and inside it": """
def Laws.d(x): # not by step(x)
  # nor by Laws.b(x)
  {==} # or Laws.c(x)
""",
    "quoted text": """
def Laws.d(x):
  say("Laws.c")
""",
    "a header wrapped over lines": """
def Laws.d(
    step,
    twice):
  {==}
""",
    "a return type with a binder": """
def Laws.d(x) -> &step:Nat -> twice:
  {==}
""",
}


@pytest.mark.parametrize("proof", NAMED_NOT_USED.values(), ids=NAMED_NOT_USED.keys())
def test_a_name_outside_a_proofs_code_is_not_a_use(proof):
    assert mutation_check.uses(PROOFS + proof, "d") == {"Laws.d"}
    assert names_kept(mutation_check.alone(PROOFS + proof, "d")) == ["twice", "Laws.d"]


def test_comments_over_the_first_proof_of_a_file_are_not_a_use():
    text = """# This comes before Laws.b,
# and before Laws.c as well.
def Laws.a(x):
  {==}

def Laws.b(x):
  {==}

def Laws.c(x):
  {==}
"""
    assert mutation_check.uses(text, "a") == {"Laws.a"}


@pytest.mark.parametrize("proof", [
    "\ndef Laws.d(x): Laws.c(x)\n",
    """\ndef Laws.d(x):\n  both("Laws.a # not a comment", '#', Laws.c(x))\n""",
], ids=["a body on the header line", "a hash in quoted text"])
def test_code_beside_a_header_or_after_a_quoted_hash_is_still_traced(proof):
    assert mutation_check.uses(PROOFS + proof, "d") == {"Laws.d", "Laws.c", "Laws.b", "step"}


def test_a_mistake_without_a_claim_is_not_planted(tmp_path):
    (tmp_path / "MODEL.bend").write_text("def f() -> Nat:\n  1n\n")
    (tmp_path / "LAWS.bend").write_text("law a:\n  {1n == 1n : Nat}\n")
    with pytest.raises(RuntimeError, match="name one claim"):
        mutation_check.plant(tmp_path, ("one for two", "1n", "2n"))
    with pytest.raises(RuntimeError, match="no claim called b"):
        mutation_check.plant(tmp_path, ("one for two", "1n", "2n", "b"))
    with pytest.raises(RuntimeError, match="is not in MODEL.bend .*once"):
        mutation_check.plant(tmp_path, ("three for two", "3n", "2n", "a"))


def a_rule_to_plant_in(folder):
    (folder / "MODEL.bend").write_text("def f() -> Nat:\n  1n\n")
    (folder / "LAWS.bend").write_text("law a:\n  {1n == 1n : Nat}\n")


@pytest.mark.parametrize("code", [1, -9])
def test_a_changed_model_is_not_taken_as_sound_from_a_run_that_failed(tmp_path, monkeypatch, code):
    # The all-clear on standard output is not enough: a run that printed it and then failed,
    # or was killed, has not passed the model.
    a_rule_to_plant_in(tmp_path)
    monkeypatch.setattr(mutation_check, "run",
                        lambda command, cwd: done(code, "ALL PROOFS CHECK\n", "then it broke\n"))
    with pytest.raises(RuntimeError, match=rf"(?s)code {code}\b.*then it broke"):
        mutation_check.plant(tmp_path, ("two for one", "1n", "2n", "a"))


def test_a_changed_model_is_planted_when_bend_passes_it(tmp_path, monkeypatch):
    a_rule_to_plant_in(tmp_path)
    monkeypatch.setattr(mutation_check, "run", lambda command, cwd: done(0, "ALL PROOFS CHECK\n"))
    mutation_check.plant(tmp_path, ("two for one", "1n", "2n", "a"))
    assert "2n" in (tmp_path / "MODEL.bend").read_text()


def test_neighbours_are_the_rules_a_rule_imports():
    chaps = ROOT / "rules" / "chaps_scam_reimbursement"
    assert mutation_check.neighbours(chaps) == {"app_scam_reimbursement"}
    assert mutation_check.neighbours(ROOT / "rules" / "cdpa_duration") == set()


def test_copy_takes_base_from_beside_the_rules_it_is_given(tmp_path):
    rule = tmp_path / "src" / "rules" / "made_up"
    rule.mkdir(parents=True)
    (tmp_path / "src" / "base").mkdir()
    (tmp_path / "src" / "base" / "ONLY_HERE.bend").write_text("x")
    copied = mutation_check.copy(rule, tmp_path / "out")
    assert (tmp_path / "out" / "base" / "ONLY_HERE.bend").is_file()
    assert not (tmp_path / "out" / "base" / "DATE.bend").exists()
    assert copied == tmp_path / "out" / "rules" / "made_up"


def test_neighbours_leave_base_out_and_copy_brings_it_beside_rules(tmp_path):
    # A rule names base/ by ../../base/, which is not a neighbouring rule; its copy has base/
    # beside rules/ so that the import still reaches it. A copy of base/ is a copy of base/.
    for name in ("app_scam_deadlines", "section_75_cca"):
        assert mutation_check.neighbours(ROOT / "rules" / name) == set()
    copied = mutation_check.copy(ROOT / "rules" / "section_75_cca", tmp_path)
    assert copied == tmp_path / "rules" / "section_75_cca"
    assert (tmp_path / "base" / "DATE.bend").is_file()
    assert (tmp_path / "base" / "NAT.bend").is_file()
    other = tmp_path / "other"
    other.mkdir()
    base = mutation_check.copy(ROOT / "base", other)
    assert base == other / "base"
    assert (base / "PROOF.bend").is_file()
    assert not (other / "rules").exists()


def test_a_chain_of_imports_is_copied_with_base(tmp_path):
    # chaps imports app_scam_reimbursement, and both import base/.
    chaps = ROOT / "rules" / "chaps_scam_reimbursement"
    copied = mutation_check.copy(chaps, tmp_path)
    assert (copied.parent / "app_scam_reimbursement" / "MODEL.bend").is_file()
    assert (tmp_path / "base" / "DATE.bend").is_file()


def test_the_model_of_base_is_date_bend_and_a_rules_is_model_bend(tmp_path):
    base = tmp_path / "base"
    rule = tmp_path / "rules" / "made_up"
    base.mkdir()
    rule.mkdir(parents=True)
    assert mutation_check.is_base(base)
    assert not mutation_check.is_base(rule)
    assert mutation_check.model_file(base) == base / "DATE.bend"
    assert mutation_check.model_file(rule) == rule / "MODEL.bend"
    assert mutation_check.homes(base) == [base / "DATE.bend"]
    assert mutation_check.homes(rule) == [rule / "MODEL.bend"]
    (base / "DATE.bend").write_text("x")
    # A rule that does not import base/DATE.bend (the motor finance rule has its own dates) is
    # not planted in it, even when a line there reads the same.
    (rule / "MODEL.bend").write_text("def f() -> Nat:\n  1n\n")
    assert mutation_check.homes(rule) == [rule / "MODEL.bend"]
    (rule / "MODEL.bend").write_text("import ../../base/DATE.bend as D\n")
    assert mutation_check.homes(rule) == [rule / "MODEL.bend", base / "DATE.bend"]


def a_rule_and_base(tmp_path):
    base = tmp_path / "base"
    rule = tmp_path / "rules" / "made_up"
    base.mkdir()
    rule.mkdir(parents=True)
    (base / "DATE.bend").write_text("def g() -> Nat:\n  7n\n")
    (rule / "MODEL.bend").write_text("import ../../base/DATE.bend as D\n\ndef f() -> Nat:\n  1n\n")
    (rule / "LAWS.bend").write_text("law a:\n  {1n == 1n : Nat}\n")
    return rule, base


def test_a_mistake_is_planted_in_the_base_text_it_names(tmp_path, monkeypatch):
    rule, base = a_rule_and_base(tmp_path)
    monkeypatch.setattr(mutation_check, "run", lambda command, cwd: done(0, "ALL PROOFS CHECK\n"))
    mutation_check.plant(rule, ("seven for eight", "7n", "8n", "a"))
    assert "8n" in (base / "DATE.bend").read_text()
    assert "1n" in (rule / "MODEL.bend").read_text()


def test_a_mistake_is_planted_in_the_model_when_the_text_is_there(tmp_path, monkeypatch):
    rule, base = a_rule_and_base(tmp_path)
    monkeypatch.setattr(mutation_check, "run", lambda command, cwd: done(0, "ALL PROOFS CHECK\n"))
    mutation_check.plant(rule, ("one for two", "1n", "2n", "a"))
    assert "2n" in (rule / "MODEL.bend").read_text()
    assert "7n" in (base / "DATE.bend").read_text()


def test_a_mistake_in_both_the_model_and_base_is_not_planted(tmp_path):
    rule, base = a_rule_and_base(tmp_path)
    (base / "DATE.bend").write_text("def g() -> Nat:\n  1n\n")
    with pytest.raises(RuntimeError, match="once"):
        mutation_check.plant(rule, ("one for two", "1n", "2n", "a"))


def test_a_mistake_in_base_is_planted_in_date_bend_and_checked_there(tmp_path, monkeypatch):
    base = tmp_path / "base"
    base.mkdir()
    (base / "DATE.bend").write_text("def g() -> Nat:\n  7n\n")
    (base / "LAWS.bend").write_text("law a:\n  {7n == 7n : Nat}\n")
    seen = []

    def fake(command, cwd):
        seen.append((command, cwd))
        return done(0, "ALL PROOFS CHECK\n")

    monkeypatch.setattr(mutation_check, "run", fake)
    mutation_check.plant(base, ("seven for eight", "7n", "8n", "a"))
    assert "8n" in (base / "DATE.bend").read_text()
    assert seen == [(["bend", "DATE.bend", "--check-only"], base)]


BASE_PROOFS = """import Base

def helper(x):
  {==}

def Laws.base_a(x):
  helper(x)

def Laws.base_b(x):
  {==}
"""

RULE_PROOFS = """import Base
import ../../base/LAWS.bend as BL
import ../../base/PROOF.bend as DP

def Laws.c(x):
  BL.base_a(x)

def Laws.d(x):
  {==}
"""


def test_a_proof_resting_on_a_claim_of_base_rests_on_the_proofs_it_uses_there():
    assert mutation_check.base_claims_used(RULE_PROOFS, {"Laws.c"}) == ["base_a"]
    assert mutation_check.base_claims_used(RULE_PROOFS, {"Laws.d"}) == []
    assert mutation_check.uses(RULE_PROOFS, "c", BASE_PROOFS) == {"Laws.c", "Laws.base_a", "helper"}
    assert mutation_check.uses(RULE_PROOFS, "d", BASE_PROOFS) == {"Laws.d"}
    assert mutation_check.uses(RULE_PROOFS, "c") == {"Laws.c"}


def test_keep_only_takes_the_proofs_not_wanted_out_and_leaves_helpers_alone():
    kept = mutation_check.keep_only(BASE_PROOFS, {"Laws.base_a", "helper"})
    assert "def Laws.base_a" in kept and "def helper" in kept
    assert "def Laws.base_b" not in kept


def test_a_folder_with_no_worked_examples_has_none_to_change(tmp_path):
    # base/ has no examples.json: it is held to the proofs and the claim alone.
    assert mutation_check.wrong_examples(tmp_path, lambda answer: answer) is None


def test_expected_answers_come_from_expect_or_from_the_answer_keys():
    cdpa = mutation_check.expected(ROOT / "rules" / "cdpa_duration")
    assert all(set(want) == {"expires_end_of"} for want in cdpa)
    chaps = mutation_check.expected(ROOT / "rules" / "chaps_scam_reimbursement")
    assert all(want and "claimed_pence" in want for want in chaps)


# ---- check.py --counts -------------------------------------------------------------------


def test_counts_agree_with_the_front_page():
    # The figures the website is built from are the ones the front page must already give.
    done = subprocess.run([sys.executable, str(ROOT / "check.py"), "--counts"],
                          capture_output=True, text=True, timeout=60)
    assert done.returncode == 0, done.stderr
    counts = json.loads(done.stdout)
    folders = sorted(p.name for p in (ROOT / "rules").iterdir() if p.is_dir())
    assert sorted(counts) == folders
    for name in folders:
        rule = ROOT / "rules" / name
        figures = counts[name]
        assert all(isinstance(figures[key], int) for key in
                   ("claims", "general", "single", "examples", "mistakes", "challenges", "changed", "held"))
        assert figures["claims"] == figures["general"] + figures["single"]
        ok, text = check.front_page_counts(rule)
        assert ok, text
        for want in (f"{figures['claims']} claims", f"{figures['examples']} worked examples",
                     f"{figures['mistakes']} planted mistakes"):
            assert want in text
        assert check.claims_text(figures["general"], figures["single"]) in text
        ok, text = check.challenge_record(rule)
        assert ok, text
        assert text.startswith(f"{figures['challenges']} challenges: {figures['changed']} changed, "
                               f"{figures['held']} held")


# ---- track_counts -----------------------------------------------------------------------


def test_track_counts_pass_on_the_library_as_it_is():
    ok, detail = check.track_counts(ROOT / "README.md", ROOT / "WISHLIST.md", ROOT / "rules")
    assert ok, detail


def make_pages(tmp_path, front_tracks="", wish_track="| [Money](#money) | 2 | 4 |"):
    rules = tmp_path / "rules"
    for name in ("one", "two"):
        (rules / name).mkdir(parents=True)
        (rules / name / "MODEL.bend").write_text("x")
    readme = tmp_path / "README.md"
    readme.write_text(
        "| Rule | Area | What |\n|---|---|---|\n"
        "| [One](rules/one/) | Money | x |\n| [Two](rules/two/) | Money | x |\n"
        + (f"\n| Track | Proved | Wanted |\n|---|---|---|\n{front_tracks}\n" if front_tracks else ""))
    wishlist = tmp_path / "WISHLIST.md"
    wishlist.write_text(f"| Track | Proved | Wanted |\n|---|---|---|\n{wish_track}\n| [Tax](#tax) | 0 | 3 |\n")
    return readme, wishlist, rules


def test_track_counts_pass_when_each_track_counts_its_rules(tmp_path):
    ok, detail = check.track_counts(*make_pages(tmp_path))
    assert ok, detail
    assert detail == "Money 2"


def test_track_counts_fail_when_an_optional_front_page_table_undercounts_a_track(tmp_path):
    ok, detail = check.track_counts(*make_pages(tmp_path, front_tracks="| Money | 1 | 4 |\n| Tax | 0 | 3 |"))
    assert not ok
    assert 'README.md: the track "Money" says 1 proved, where the library table has 2' in detail


def test_track_counts_fail_when_the_wishlist_undercounts_a_track(tmp_path):
    ok, detail = check.track_counts(*make_pages(tmp_path, wish_track="| [Money](#money) | 1 | 4 |"))
    assert not ok
    assert 'WISHLIST.md: the track "Money" says 1 proved' in detail


def test_track_counts_fail_when_a_rule_has_no_row(tmp_path):
    readme, wishlist, rules = make_pages(tmp_path)
    (rules / "three").mkdir()
    (rules / "three" / "MODEL.bend").write_text("x")
    ok, detail = check.track_counts(readme, wishlist, rules)
    assert not ok
    assert "rules/three/ has no row in the front page's library table" in detail


def test_track_counts_fail_when_an_area_is_not_a_track(tmp_path):
    ok, detail = check.track_counts(*make_pages(tmp_path, wish_track="| [Spending](#spending) | 0 | 4 |"))
    assert not ok
    assert 'WISHLIST.md: the library\'s area "Money" is not a track in its table' in detail


# ---- one rule, or only the library -----------------------------------------------------


def test_sections_leave_the_library_out_only_when_asked():
    rule = ROOT / "rules" / "cdpa_duration"
    with_library = [name for name, _ in check.sections_for([rule], verdict=True, library=True)]
    assert with_library == ["cdpa_duration", "the library"]
    assert [name for name, _ in check.sections_for([rule], verdict=True, library=False)] == ["cdpa_duration"]
    assert [name for name, _ in check.sections_for([], verdict=True, library=True)] == ["the library"]


def test_library_only_refuses_rule_folders_and_no_library():
    for extra in (["cdpa_duration"], ["--no-library"]):
        done = subprocess.run([sys.executable, str(ROOT / "check.py"), "--library-only", *extra],
                              capture_output=True, text=True, timeout=60)
        assert done.returncode == 2, (extra, done.stdout, done.stderr)
        assert "--library-only" in done.stdout
