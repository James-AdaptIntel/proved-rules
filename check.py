#!/usr/bin/env python3
"""Check every rule under rules/ (or the ones you name), and base/, with one command.

    python3 check.py                          check every rule, base/, and the library
    python3 check.py rules/cdpa_duration      check one rule (or just: cdpa_duration)
    python3 check.py base                     check base/, the files every rule shares: its
                                              lemmas and date model, their proofs (and the Lean
                                              kernel's verdict on them) and their planted
                                              mistakes. It has no front page row or built module
    python3 check.py --no-verdict             skip the Lean kernel recheck (no Lean needed)
    python3 check.py RULE --no-library        check one rule without the library-wide steps
    python3 check.py --library-only           only the library-wide steps (CI runs these and
                                              each rule in jobs of their own)
    python3 check.py --counts                 print each rule's figures as JSON, and check nothing

Needs bend, node and pytest: brew install bend node; python3 -m pip install pytest
The library-wide tests also read PDFs, with pdftotext and pdftocairo: brew install poppler
(brew gives the latest bend; CONTRIBUTING.md says how to get the one named below)
"""

from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
INSTALL = {
    "bend": "brew install bend",
    "node": "brew install node",
    "pytest": "python3 -m pip install pytest",
}
# base/ holds what rules share (the number and Boolean lemmas, and dates). It is checked like
# a rule, but its model is DATE.bend, and it has no built module, rule description, worked
# examples or front page row.
BASE = ROOT / "base"
BASE_REQUIRED = ["DATE.bend", "NAT.bend", "BOOL.bend", "LAWS.bend", "PROOF.bend", "mistakes.py", "figures.json"]
REQUIRED = ["README.md", "rule.json", "MODEL.bend", "LAWS.bend", "PROOF.bend", "examples.json",
            "run_model.mjs", "mistakes.py", "test_model.py", "build.sh", "challenges.json", "figures.json"]
OUTCOMES = ("changed", "held", "open")
# The seven boundaries a challenge is filed against (docs/assurance-boundary.md): three into
# the rule, two about it, two out of it.
BOUNDARIES = ("interpretation", "factual", "authority", "computational", "proof",
              "implementation", "execution")
# The bend the committed modules were built with (each build.sh says the same).
BUILT_WITH = "2.0.41"
# Seconds. A step that runs longer is stopped and reported as failed, by name.
STEP_LIMIT = 900
TOO_LONG = f"did not finish within {STEP_LIMIT // 60} minutes, so it was stopped"


def stop(process: subprocess.Popen[str]) -> None:
    # A step runs in a session of its own, so whatever it started is stopped with it and
    # nothing is left holding its output open.
    try:
        os.killpg(process.pid, signal.SIGKILL)
    except (AttributeError, ProcessLookupError, PermissionError):
        process.kill()
    try:
        process.communicate(timeout=10)
    except subprocess.TimeoutExpired:
        pass


def finish(command: list[str], cwd: Path) -> subprocess.CompletedProcess[str] | None:
    """Run a command to its end. None means it did not finish within STEP_LIMIT, and it and
    everything it started were stopped."""
    process = subprocess.Popen(command, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                               start_new_session=True)
    try:
        out, err = process.communicate(timeout=STEP_LIMIT)
    except subprocess.TimeoutExpired:
        stop(process)
        return None
    except BaseException:  # interrupted from the keyboard: do not leave the step running
        stop(process)
        raise
    return subprocess.CompletedProcess(command, process.returncode, out, err)


def run(command: list[str], cwd: Path) -> tuple[bool, str]:
    done = finish(command, cwd)
    if done is None:
        return False, TOO_LONG
    return done.returncode == 0, (done.stdout + done.stderr).strip()


def proofs_hold(command: list[str], cwd: Path) -> tuple[bool, str]:
    # When every proof checks, bend exits 0 and prints its all-clear on standard output. When
    # one does not, it exits non-zero and prints SOME PROOFS FAIL. All three signs must agree.
    done = finish(command, cwd)
    if done is None:
        return False, TOO_LONG
    out = (done.stdout + done.stderr).strip()
    ok = done.returncode == 0 and "ALL PROOFS CHECK" in done.stdout and "SOME PROOFS FAIL" not in out
    return ok, out


def is_base(folder: Path) -> bool:
    return folder.resolve() == (ROOT / "base").resolve()


def files_present(rule: Path) -> tuple[bool, str]:
    if is_base(rule):
        missing = [name for name in BASE_REQUIRED if not (rule / name).is_file()]
        return not missing, "missing: " + ", ".join(missing)
    wanted = REQUIRED + [f"{rule.name}.mjs", f"{rule.name}.mjs.sha256"]
    missing = [name for name in wanted if not (rule / name).is_file()]
    if not list((rule / "reviews").glob("**/*.md")):
        missing.append("reviews/ with at least one .md file")
    return not missing, "missing: " + ", ".join(missing)


def no_unsafe(rule: Path) -> tuple[bool, str]:
    # bend does not vouch for a definition marked @unsafe, so a rule may not contain one,
    # in its own folder or in any folder beneath it.
    found = [f"{path.relative_to(rule)}:{number}" for path in sorted(rule.rglob("*.bend"))
             for number, line in enumerate(path.read_text().splitlines(), 1) if "@unsafe" in line]
    return not found, "@unsafe is not allowed in a rule: " + ", ".join(found)


def tally(challenges: list[dict]) -> str:
    count = {o: sum(c.get("outcome") == o for c in challenges) for o in OUTCOMES}
    text = f"{len(challenges)} challenges: {count['changed']} changed, {count['held']} held"
    return text + (f", {count['open']} open" if count["open"] else "")


def _front_page_cells(rule: Path) -> list[list[str]]:
    needle = f"(rules/{rule.name}/)"
    rows = []
    for line in (ROOT / "README.md").read_text().splitlines():
        if line.startswith("|") and needle in line:
            rows.append([cell.strip() for cell in line.split("|")])
    return rows


def challenge_record(rule: Path) -> tuple[bool, str]:
    # The record must be well formed, and the front page must show the tally it gives.
    record = json.loads((rule / "challenges.json").read_text())
    challenges = record.get("challenges")
    if record.get("rule") != rule.name or not isinstance(challenges, list):
        return False, 'challenges.json needs "rule" (the folder name) and a "challenges" list'
    for position, entry in enumerate(challenges, 1):
        where = f"challenge {position}"
        if entry.get("id") != position:
            return False, f"{where}: ids must run 1, 2, 3 in order"
        for field in ("date", "from", "using", "challenge", "outcome", "done"):
            if not isinstance(entry.get(field), str) or not entry[field].strip():
                if not (field == "done" and entry.get("outcome") == "open"):
                    return False, f"{where}: {field} is missing or empty"
        if entry["outcome"] not in OUTCOMES:
            return False, f"{where}: outcome must be one of {', '.join(OUTCOMES)}"
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", entry["date"]):
            return False, f"{where}: date must be YYYY-MM-DD"
        if entry.get("boundary") not in BOUNDARIES:
            return False, f"{where}: boundary must be one of {', '.join(BOUNDARIES)}"
        also = entry.get("secondary_boundaries", [])
        if (not isinstance(also, list) or not all(b in BOUNDARIES for b in also)
                or entry["boundary"] in also or len(set(also)) != len(also)):
            return False, (f"{where}: secondary_boundaries must be a list of other boundaries, "
                           f"each one of {', '.join(BOUNDARIES)}")
    want = tally(challenges)
    open_count = sum(c.get("outcome") == "open" for c in challenges)
    expected_cell = f"[{len(challenges)}](rules/{rule.name}/challenges.json)"
    if open_count:
        expected_cell += f" *({open_count} open)*"
    rows = _front_page_cells(rule)
    if not any(len(cells) >= 8 and cells[7] == expected_cell for cells in rows):
        return False, f'the front page row for this rule must have Challenges "{expected_cell}" (tally: {want})'
    return True, want


def claim_counts(laws_text: str) -> tuple[int, int]:
    # How many of a LAWS.bend's claims hold in every case, and how many are about a single
    # case. A law with at least one variable (a `for +made: Nat` line) holds in every case;
    # a law with none is about one case. A hypothesis (`for h: {...}`) is not a variable.
    # A block runs from a `law` line to the next blank line or line at column 0, and neither
    # `def` blocks nor comments hold claims.
    every_case = single_case = 0
    in_def = in_law = has_variable = False
    for line in laws_text.splitlines():
        stripped = line.strip()
        if not stripped or not line[:1].isspace():
            # A blank line or a line at column 0 ends the block that is open.
            if in_law:
                if has_variable:
                    every_case += 1
                else:
                    single_case += 1
                in_law = has_variable = False
            in_def = bool(stripped) and line.startswith("def ")
            in_law = bool(stripped) and re.match(r"law\s+[\w.]+\s*:", line) is not None
        elif in_law and not in_def and not stripped.startswith("#"):
            match = re.match(r"for\s+\+?[\w.]+\s*:\s*(\S)", stripped)
            if match and match.group(1) != "{":
                has_variable = True
    if in_law:
        if has_variable:
            every_case += 1
        else:
            single_case += 1
    return every_case, single_case


def claims_text(general: int, cases: int) -> str:
    return f"{general} for every case, {cases} single cases"


def planted_mistakes(rule: Path) -> int:
    # How many mistakes the rule's mistakes.py plants: the length of its MUTANTS list.
    spec = importlib.util.spec_from_file_location(f"{rule.name}_mistakes", rule / "mistakes.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return len(module.MUTANTS)


def front_page_counts(rule: Path) -> tuple[bool, str]:
    # The front page must give what the files hold: how many claims there are, how many worked
    # examples the rule has and how many mistakes are planted.
    general, single = claim_counts((rule / "LAWS.bend").read_text())
    total = general + single
    cases = len(json.loads((rule / "examples.json").read_text())["cases"])
    planted = planted_mistakes(rule)
    split = claims_text(general, single)
    rows = _front_page_cells(rule)
    want = f"{total} claims: {split}; {cases} worked examples; {planted} planted mistakes"
    if not any(len(cells) >= 8 and cells[4] == str(total) and cells[5] == str(cases)
               and cells[6] == str(planted) for cells in rows):
        return False, (f'the front page row for this rule must give Claims "{total}", '
                       f'Examples "{cases}", and Mutants "{planted}"')
    return True, want


def rule_counts(rule: Path) -> dict[str, int]:
    # The figures the front page and the website show for one rule, read from its files.
    # Nothing is run, so this is fast.
    general, single = claim_counts((rule / "LAWS.bend").read_text())
    challenges = json.loads((rule / "challenges.json").read_text())["challenges"]
    return {
        "claims": general + single,
        "general": general,
        "single": single,
        "examples": len(json.loads((rule / "examples.json").read_text())["cases"]),
        "mistakes": planted_mistakes(rule),
        "challenges": len(challenges),
        "changed": sum(c.get("outcome") == "changed" for c in challenges),
        "held": sum(c.get("outcome") == "held" for c in challenges),
    }


def module_is_current(rule: Path) -> tuple[bool, str]:
    module = f"{rule.name}.mjs"
    recorded = {}
    for line in (rule / f"{module}.sha256").read_text().splitlines():
        if not line.strip():
            continue
        digest, _, name = line.strip().partition("  ")
        if not name or not re.fullmatch(r"[0-9a-f]{64}", digest):
            return False, f"{module}.sha256 has a line that is not a hash, two spaces and a name: {line.strip()!r}"
        recorded[name] = digest
    for name in ("MODEL.bend", module):
        if name not in recorded:
            return False, f"{module}.sha256 has no line for {name}: run rules/{rule.name}/build.sh"
    # Every file the record names is held to it: a rule built over a neighbouring rule
    # records that rule's model too.
    for name, digest in recorded.items():
        path = (rule / name).resolve()
        shared = path.is_relative_to((ROOT / "rules").resolve()) or path.is_relative_to((ROOT / "base").resolve())
        if not shared or not path.is_file():
            return False, f"{module}.sha256 names {name}, which is not a file under rules/ or base/"
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            return False, f"{name} does not match {module}.sha256: run rules/{rule.name}/build.sh"
    with tempfile.TemporaryDirectory() as scratch:
        built = Path(scratch) / module
        ok, out = run(["bend", "MODEL.bend", "-o", str(built)], rule)
        if not ok:
            return False, out
        if built.read_bytes() != (rule / module).read_bytes():
            return False, f"{module} is not what MODEL.bend builds: run rules/{rule.name}/build.sh"
    return True, ""


def rule_description(rule: Path) -> tuple[bool, str]:
    # rule.json must describe the rule fully, and its worked examples must fit that description.
    ok, out = run(["node", str(ROOT / "lib" / "check_rule.mjs"), str(rule)], ROOT)
    return ok, out


# A row of the table of tracks: "| Track | 1 | 4 |", the track's name linked or not.
TRACK_ROW = re.compile(r"^\| (?:\[([^\]]+)\]\([^)]*\)|([^|\[]+?)) \| (\d+) \| (\d+) \|$")


def track_counts(readme: Path, wishlist: Path, rules: Path) -> tuple[bool, str]:
    # Each track's "Proved" figure, on the front page and in the wishlist, must be the number
    # of rules the front page's library table puts in that area, and every rule under rules/
    # must have a row in that table.
    areas: dict[str, int] = {}
    listed: set[str] = set()
    for line in readme.read_text().splitlines():
        found = re.search(r"\(rules/([a-z0-9_]+)/\)", line)
        cells = [cell.strip() for cell in line.split("|")]
        if line.startswith("| [") and found and len(cells) > 3:
            listed.add(found.group(1))
            areas[cells[2]] = areas.get(cells[2], 0) + 1
    problems = [f"rules/{name}/ has no row in the front page's library table"
                for name in sorted(p.name for p in rules.iterdir() if (p / "MODEL.bend").is_file())
                if name not in listed]
    for page in (readme, wishlist):
        tracks = {}
        for line in page.read_text().splitlines():
            row = TRACK_ROW.match(line)
            if row:
                tracks[(row.group(1) or row.group(2)).strip()] = int(row.group(3))
        if not tracks:
            if page == wishlist:
                problems.append(f"{page.name} has no table of tracks")
            continue
        for track, proved in tracks.items():
            if proved != areas.get(track, 0):
                problems.append(f'{page.name}: the track "{track}" says {proved} proved, '
                                f"where the library table has {areas.get(track, 0)}")
        problems += [f'{page.name}: the library\'s area "{area}" is not a track in its table'
                     for area in areas if area not in tracks]
    if problems:
        return False, "\n".join(problems)
    return True, ", ".join(f"{area} {count}" for area, count in sorted(areas.items()))


def library_steps() -> list[tuple[str, object]]:
    tests = sorted(str(p) for p in (ROOT / "tests").glob("*.test.mjs"))
    return [("the tracks count the rules proved in each",
             lambda: track_counts(ROOT / "README.md", ROOT / "WISHLIST.md", ROOT / "rules")),
            ("assurance registers are what the files give (tools/build_assurance_register.py --check)",
             lambda: run([sys.executable, "tools/build_assurance_register.py", "--check"], ROOT)),
            ("browser.mjs is what the rules generate (node lib/build_browser.mjs --check)",
             lambda: run(["node", "lib/build_browser.mjs", "--check"], ROOT)),
            ("one way to call any rule, and the tool server (node --test tests/)",
             lambda: run(["node", "--test", *tests], ROOT) if tests else (False, "no tests/*.test.mjs")),
            ("the quotation checker and this check's own tests (pytest tests/)",
             lambda: run([sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider", "tests"], ROOT)),
            ("the model measurement's question template, harness and scorer (pytest evals/)",
             lambda: run([sys.executable, "-m", "pytest", "-q", "-p", "no:cacheprovider", "evals"], ROOT))]


def lemmas_hold(base: Path, verdict: bool = False) -> tuple[bool, str]:
    # Each lemma file is checked on its own, so that a lemma no proof uses is checked too, and
    # with the verdict on, rechecked by the Lean kernel on its own for the same reason.
    for name in ("BOOL.bend", "NAT.bend"):
        ok, out = proofs_hold(["bend", name, *(["--verdict"] if verdict else [])], base)
        if not ok:
            return False, f"{name}: {out}"
    return True, ""


def base_steps(base: Path, verdict: bool) -> list[tuple[str, object]]:
    """The steps for base/: a rule's, less what a rule has and base/ has not (a built module,
    a description, worked examples, a challenge record and a front page row). Its lemmas are
    checked on their own as well as through the proofs that use them."""
    py = sys.executable
    return [
        ("required files", lambda: files_present(base)),
        ("nothing is marked @unsafe", lambda: no_unsafe(base)),
        ("figures and comparisons trace or have a reason",
         lambda: run([py, str(ROOT / "check_figures.py"), str(base)], ROOT)),
        ("model checks (bend DATE.bend --check-only)",
         lambda: run(["bend", "DATE.bend", "--check-only"], base)),
        ("lemmas have proofs (bend NAT.bend, bend BOOL.bend)",
         lambda: lemmas_hold(base)),
        ("lemmas rechecked by the Lean kernel (--verdict)",
         (lambda: lemmas_hold(base, verdict=True)) if verdict else None),
        ("claims have proofs (bend PROOF.bend)",
         lambda: proofs_hold(["bend", "PROOF.bend"], base)),
        ("proofs rechecked by the Lean kernel (--verdict)",
         (lambda: proofs_hold(["bend", "PROOF.bend", "--verdict"], base)) if verdict else None),
        ("planted mistakes are all caught",
         lambda: run([py, str(ROOT / "mutation_check.py"), str(base)], ROOT)),
    ]


def steps(rule: Path, verdict: bool) -> list[tuple[str, object]]:
    if is_base(rule):
        return base_steps(rule, verdict)
    py = sys.executable
    return [
        ("required files", lambda: files_present(rule)),
        ("rule description (rule.json)", lambda: rule_description(rule)),
        ("nothing is marked @unsafe", lambda: no_unsafe(rule)),
        ("figures and comparisons trace to the source",
         lambda: run([py, str(ROOT / "check_figures.py"), str(rule)], ROOT)),
        ("model checks (bend MODEL.bend --check-only)",
         lambda: run(["bend", "MODEL.bend", "--check-only"], rule)),
        ("claims have proofs (bend PROOF.bend)",
         lambda: proofs_hold(["bend", "PROOF.bend"], rule)),
        ("proofs rechecked by the Lean kernel (--verdict)",
         (lambda: proofs_hold(["bend", "PROOF.bend", "--verdict"], rule)) if verdict else None),
        ("built module is the one MODEL.bend produces", lambda: module_is_current(rule)),
        ("worked examples (pytest)",
         lambda: run([py, "-m", "pytest", "-q", "-p", "no:cacheprovider", str(rule)], rule)),
        ("planted mistakes are all caught",
         lambda: run([py, str(ROOT / "mutation_check.py"), str(rule)], ROOT)),
        ("challenge record", lambda: challenge_record(rule)),
        ("front page counts", lambda: front_page_counts(rule)),
    ]


def sections_for(folders: list[Path], verdict: bool, library: bool) -> list[tuple[str, list]]:
    """Each rule's steps, then the library-wide steps unless they are left out."""
    sections: list[tuple[str, list]] = [(rule.name, steps(rule, verdict)) for rule in folders]
    if library:
        sections.append(("the library", library_steps()))
    return sections


def step_shows_tally(label: str, detail: str) -> bool:
    prefixes = ("figures and comparisons", "planted mistakes", "challenge record", "front page counts", "rule description")
    return label.startswith(prefixes) and bool(detail.strip())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("rules", nargs="*", help="rule folders (default: every folder under rules/)")
    parser.add_argument("--no-verdict", action="store_true",
                        help="skip the Lean kernel recheck of the proofs")
    parser.add_argument("--no-library", action="store_true",
                        help="leave out the library-wide steps")
    parser.add_argument("--library-only", action="store_true",
                        help="run only the library-wide steps, and no rule's")
    parser.add_argument("--counts", action="store_true",
                        help="print each rule's figures as JSON and exit, without checking anything")
    args = parser.parse_args()
    if args.library_only and (args.rules or args.no_library):
        print("--library-only takes no rule folders and cannot be used with --no-library")
        return 2
    if args.counts:
        folders = sorted(p for p in (ROOT / "rules").iterdir() if p.is_dir())
        print(json.dumps({folder.name: rule_counts(folder) for folder in folders}, indent=2))
        return 0
    # Each line is written as it is printed, so a log shows which step a stopped run was on.
    sys.stdout.reconfigure(line_buffering=True)

    missing = [tool for tool in ("bend", "node") if shutil.which(tool) is None]
    try:
        import pytest  # noqa: F401
    except ImportError:
        missing.append("pytest")
    if missing:
        for tool in missing:
            print(f"{tool} is not installed. Install it with: {INSTALL[tool]}")
        return 2

    using = run(["bend", "version"], ROOT)[1]
    print(f"Checking with {using or 'bend (it did not report a version)'}")
    if BUILT_WITH not in using.split():
        print(f"WARNING: the modules in this library were built with bend {BUILT_WITH}. Another version may "
              "build a different module, which the step on the built module will then report. "
              f"CONTRIBUTING.md says how to get {BUILT_WITH}.")

    if args.library_only:
        folders = []
    else:
        if args.rules:
            folders = [Path(r) if (Path(r) / "MODEL.bend").is_file() else
                       BASE if Path(r).name == "base" else ROOT / "rules" / Path(r).name
                       for r in args.rules]
        else:
            folders = sorted(p for p in (ROOT / "rules").iterdir() if p.is_dir()) + [BASE]
        folders = [f.resolve() for f in folders]
        bad = [f for f in folders if not f.is_dir()]
        if bad or not folders:
            print("No such rule folder: " + ", ".join(map(str, bad or ["(none under rules/)"])))
            return 2

    sections = sections_for(folders, verdict=not args.no_verdict, library=not args.no_library)
    results: dict[str, list[str]] = {}
    for name, section in sections:
        print(f"\n== {name}")
        results[name] = []
        for label, step in section:
            if step is None:
                state, detail = "skipped", ""
                print(f"  skipped  {label} (--no-verdict: the Lean kernel recheck was NOT run)")
            else:
                try:
                    ok, detail = step()
                except Exception as error:  # a broken file should not stop the other steps
                    ok, detail = False, f"{type(error).__name__}: {error}"
                state = "ok" if ok else "FAILED"
                tally = detail.splitlines()[-1] if ok and step_shows_tally(label, detail) else ""
                print(f"  {state:8} {label}" + (f": {tally}" if tally else ""))
                for line in detail.splitlines():
                    if ok and line.startswith("WARNING"):
                        print(f"           {line}")
            results[name].append(state)
            if state == "FAILED":
                print("\n".join("      | " + line for line in detail.splitlines()[-40:]))

    failed = sum(s == "FAILED" for states in results.values() for s in states)
    print("\nSummary")
    for name, states in results.items():
        word = "FAILED" if "FAILED" in states else "ok"
        note = f", {states.count('skipped')} skipped" if "skipped" in states else ""
        print(f"  {name:30} {word} ({states.count('ok')} of {len(states)} steps ok{note})")
    print("All rules passed." if not failed else f"{failed} step(s) failed.")
    if args.no_verdict:
        print("Note: the Lean kernel recheck was skipped; CI runs it.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
