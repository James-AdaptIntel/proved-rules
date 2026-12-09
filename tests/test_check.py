"""Tests for check.py. Run with: python -m pytest tests/test_check.py

None of these needs bend or node: the steps that call them are replaced by small fakes.
"""

import hashlib
import importlib.util
import json
import os
import re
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
    if (folder / "mutation_check.py").is_file()
)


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


# ---- challenge_record and tally ----------------------------------------------------------


def entry(position, **changes):
    base = {
        "id": position, "date": "2026-01-02", "from": "a reader", "using": "a tool",
        "challenge": "a question", "outcome": "held", "done": "nothing needed",
    }
    base.update(changes)
    return base


def make_record(tmp_path, monkeypatch, challenges, row_text=None, rule_field="made_up"):
    rule = tmp_path / "rules" / "made_up"
    rule.mkdir(parents=True)
    (rule / "challenges.json").write_text(
        json.dumps({"rule": rule_field, "challenges": challenges}))
    row_text = check.tally(challenges) if row_text is None else row_text
    (tmp_path / "README.md").write_text(f"| [made up](rules/made_up/) | {row_text} |\n")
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
    rule = make_record(tmp_path, monkeypatch, [broken], row_text="1 challenges: 0 changed, 0 held")
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "using is missing" in message


def test_challenge_record_fails_on_an_outcome_not_allowed(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1, outcome="won")])
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "outcome must be one of" in message


def test_challenge_record_fails_when_the_front_page_has_another_tally(tmp_path, monkeypatch):
    rule = make_record(tmp_path, monkeypatch, [entry(1)], row_text="9 challenges: 9 changed, 0 held")
    ok, message = check.challenge_record(rule)
    assert not ok
    assert "1 challenges: 0 changed, 1 held" in message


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


def make_front_page(tmp_path, monkeypatch, laws_text, cases, row_text=None, planted=3):
    rule = tmp_path / "rules" / "made_up"
    rule.mkdir(parents=True)
    (rule / "LAWS.bend").write_text(laws_text)
    (rule / "examples.json").write_text(json.dumps({"cases": [{"case": n} for n in range(cases)]}))
    (rule / "mutation_check.py").write_text(f"MUTANTS = {list(range(planted))!r}\n")
    if row_text is None:
        general, single = check.claim_counts(laws_text)
        row_text = (f"{general + single} claims: {check.claims_text(general, single)}; {cases} worked examples, "
                    f"{planted} planted mistakes all refused")
    (tmp_path / "README.md").write_text(f"| [made up](rules/made_up/) | {row_text} |\n")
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


def test_front_page_counts_fails_when_the_split_is_wrong(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4,
                           row_text="5 claims: 3 for every case, 2 single cases; 4 worked examples, 3 planted mistakes")
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert "the front page row for this rule must give" in message
    assert "2 for every case, 3 single cases" in message


def test_front_page_counts_fails_when_the_total_is_wrong(tmp_path, monkeypatch):
    # A number ending in the right digits must not do: 126 claims is not 26 claims.
    laws = "".join(f"law single_{n}:\n  {{{n}n == {n}n : Nat}}\n\n" for n in range(26))
    rule = make_front_page(tmp_path, monkeypatch, laws, 2,
                           row_text="126 claims: 0 for every case, 26 single cases; 2 worked examples, "
                                    "3 planted mistakes")
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert '"26 claims" (or "26 formal claims")' in message


def test_front_page_counts_fails_when_the_number_of_worked_examples_is_wrong(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4,
                           row_text="5 claims: 2 for every case, 3 single cases; 9 worked examples, 3 planted mistakes")
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert "4 worked examples" in message


def test_front_page_counts_fails_when_the_number_of_planted_mistakes_is_wrong(tmp_path, monkeypatch):
    # 13 planted mistakes on the page must not do for 3 in the file.
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4,
                           row_text="5 claims: 2 for every case, 3 single cases; 4 worked examples, 13 planted mistakes")
    ok, message = check.front_page_counts(rule)
    assert not ok
    assert "3 planted mistakes" in message


def test_front_page_counts_accepts_formal_claims(tmp_path, monkeypatch):
    rule = make_front_page(tmp_path, monkeypatch, FRONT_LAWS, 4,
                           row_text="5 formal claims: 2 for every case, 3 single cases; 4 worked examples, "
                                    "3 planted mistakes")
    ok, message = check.front_page_counts(rule)
    assert ok, message


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_front_page_counts_passes_on_the_real_front_page(rule):
    ok, message = check.front_page_counts(ROOT / "rules" / rule)
    assert ok, message


def test_the_front_page_total_of_planted_mistakes_is_the_sum_over_the_rules():
    # The front page says of the planted mistakes "All N are" refused: N is every rule's count added up.
    planted = sum(check.planted_mistakes(ROOT / "rules" / rule) for rule in RULE_NAMES)
    assert f"All {planted} are." in (ROOT / "README.md").read_text()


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


def load_mutation_check(rule):
    path = ROOT / "rules" / rule / "mutation_check.py"
    name = f"mutation_check_{rule}"
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_mutation_check_refuses_to_pass_with_nothing_planted(rule, monkeypatch):
    module = load_mutation_check(rule)
    monkeypatch.setattr(module, "MUTANTS", [])
    assert module.main() == 1


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_no_planted_mistake_holds_a_large_number(rule):
    # bend writes a number out one step at a time. A planted mistake that put 10000n into a
    # model took it to the edge of its call stack: refused on most runs, and on a few an
    # overflow with no verdict. Numbers in what is planted are kept well below that: a year
    # is allowed, a sum in pence of 3000 or more is not.
    for mutant in load_mutation_check(rule).MUTANTS:
        name, planted = mutant[0], mutant[2]
        numbers = [int(digits) for digits in re.findall(r"(\d+)n\b", planted)]
        assert all(number < 3000 for number in numbers), name


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_no_model_claim_or_proof_holds_a_number_above_5000(rule):
    # The same edge, from the other side: the largest number written in any rule is 5000 (one
    # claim of the CHAPS rule), and the proofs check with it. A larger one should be a choice
    # somebody makes knowing this, not something that slips in.
    for path in sorted((ROOT / "rules" / rule).rglob("*.bend")):
        numbers = [int(digits) for digits in re.findall(r"\b(\d+)n\b", path.read_text())]
        assert all(number <= 5000 for number in numbers), path.name


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_mutation_check_calls_a_clean_run_passed(rule):
    module = load_mutation_check(rule)
    clean = subprocess.CompletedProcess([], 0, "ALL PROOFS CHECK\n", "")
    assert module._not_refused(clean) == "PASSED"


@pytest.mark.parametrize("rule", RULE_NAMES)
def test_mutation_check_reports_a_run_that_broke(rule):
    module = load_mutation_check(rule)
    killed = module._not_refused(subprocess.CompletedProcess([], -9, "", ""))
    assert killed.startswith("NEITHER REFUSED NOR PASSED")
    assert "-9" in killed
    errored = module._not_refused(subprocess.CompletedProcess([], 1, "", "Error: something broke\n"))
    assert errored.startswith("NEITHER REFUSED NOR PASSED")
    assert "1" in errored
    assert "Error: something broke" in errored
    quiet = module._not_refused(subprocess.CompletedProcess([], 0, "no all-clear here\n", ""))
    assert quiet.startswith("NEITHER REFUSED NOR PASSED")
    assert "0" in quiet
