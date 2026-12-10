#!/usr/bin/env python3
"""Plant each of a rule's deliberate mistakes in a copy of it, and show that each is caught.

    python3 mutation_check.py rules/cdpa_duration            try every planted mistake
    python3 mutation_check.py rules/cdpa_duration --suggest  for each mistake, list the claims
                                                             whose proof it breaks on its own

A rule's mistakes are listed in its ``mistakes.py`` as ``MUTANTS``: for each, a name, the text
of MODEL.bend it replaces, what goes in its place, and the claim in LAWS.bend it is said to
make false. In a temporary copy of the rule (and of any neighbouring rule it imports, and of
base/, the files every rule shares), each mistake is caught only when all of these hold.
The text a mistake replaces may be in the rule's MODEL.bend or in base/DATE.bend, whichever
holds it once: a rule whose claim leans on a shared definition plants its mistake there. The
shared files have a ``mistakes.py`` of their own, and ``python3 mutation_check.py base``
plants those in a copy of base/ (its model is DATE.bend; it has no worked examples, so step 4
does not apply to it).

Each mistake is caught only when all of these hold:

1. the changed model is still a well-formed model (``bend MODEL.bend --check-only``);
2. the proofs refuse it: ``bend PROOF.bend`` exits non-zero, without its all-clear on standard
   output, and reports SOME PROOFS FAIL with a ``Location:`` line on standard error;
3. the proof of the claim it names is refused on its own: in a copy of PROOF.bend that keeps
   only that proof and the proofs it rests on (bend lets a proof use only a claim whose own
   proof is there), with every other claim left open, bend names that proof, or one it rests
   on, as the place that fails;
4. at least one worked example in ``examples.json`` gets another answer (a folder with no
   ``examples.json``, as base/, has none to change and is held to steps 1 to 3).

bend stops at the first proof that fails, so step 2 alone does not show which claim a mistake
breaks. Step 3 does: only the named claim's proof, with what it rests on, is checked, and
the run says which of them failed. Before any mistake is
tried, each claim named is checked the same way on the rule as written, and its proof must
hold there, so that a refusal in step 3 is the mistake's doing.

What this shows is that the proof written for the claim no longer checks. That the claim is
false, and not only that its proof stopped fitting, is still a person's reading. None of it
tests the reading of the source. Needs bend and Node.

A run of bend that ends neither as a refusal nor as a pass (a crash, an overflow) is reported
with its exit code and the first lines of what the tool said, and fails the check.

A rule's ``mistakes.py`` may also define ``as_worked(answer)``, which turns the rule's answer
into the terms its worked examples are written in, where the two differ.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent

# How many mistakes are tried at once, each in its own copy of the rule.
AT_ONCE = 3

# Seconds allowed for any one command. A run that does not finish is an error here, never
# counted as a mistake caught.
TIME_LIMIT = 300

# What is not copied with a rule.
SKIP = shutil.ignore_patterns("__pycache__", ".pytest_cache", "reviews", "node_modules")

# The file the named claim's proof is checked in, beside PROOF.bend.
ALONE = "PROOF_ALONE.bend"

# What .bend writes that is not code: a string, a character, or a comment, from a # outside
# those two to the end of its line.
NOT_CODE = re.compile(r""""(?:\\.|[^"\\\n])*"|'(?:\\.[^'\n]*|[^'\\\n])'|#.*""")

Mutant = tuple[str, str, str, str]


def load(rule: Path):
    """The rule's mistakes.py, as a module."""
    path = rule / "mistakes.py"
    spec = importlib.util.spec_from_file_location(f"mistakes_{rule.name}", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def run(command: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        command, cwd=cwd, capture_output=True, text=True, check=False, timeout=TIME_LIMIT
    )


# ---- how a run of the proofs ended -------------------------------------------------------


def places(proofs: subprocess.CompletedProcess[str]) -> list[str]:
    """The places bend named as failing, in the order given."""
    return re.findall(r"^Location: (\S+)", proofs.stderr, flags=re.M)


def refused(proofs: subprocess.CompletedProcess[str]) -> bool:
    """A proof was found not to check, at a named place. A run that fails some other way, such
    as a crash or a file that is not there, is not a refusal."""
    return (
        proofs.returncode != 0
        and "ALL PROOFS CHECK" not in proofs.stdout
        and "SOME PROOFS FAIL" in proofs.stderr
        and "Location:" in proofs.stderr
    )


def refused_at(proofs: subprocess.CompletedProcess[str], claim: str) -> bool:
    """Refused, and the first place named is the proof of this claim of LAWS.bend."""
    return refused(proofs) and places(proofs)[:1] == [f"Laws.{claim}"]


def uses(proof_text: str, claim: str, base_text: str = "") -> set[str]:
    """The definitions in PROOF.bend that the proof of this claim rests on, itself included:
    a failure at any of them is a failure of that proof. A proof may rest on a claim of
    base/LAWS.bend, named ``BL.<claim>`` after the import ``../../base/LAWS.bend as BL``; then
    the proofs in base/PROOF.bend that this one rests on count too."""
    found = traced(proof_text, claim)[2]
    return found | base_uses(proof_text, found, base_text)


def base_claims_used(proof_text: str, wanted: set[str]) -> list[str]:
    """The claims of base/LAWS.bend, by ``BL.<claim>``, that the given proofs of PROOF.bend use."""
    parts = blocks(proof_text)
    code = " ".join(body(block) for block in parts if proof_name(block) in wanted)
    return sorted(set(re.findall(r"(?<![\w.])BL\.(\w+)", code)))


def base_uses(proof_text: str, wanted: set[str], base_text: str) -> set[str]:
    found: set[str] = set()
    if not base_text:
        return found
    for used in base_claims_used(proof_text, wanted):
        if f"Laws.{used}" in traced_all(base_text)[1]:
            found |= traced(base_text, used)[2]
    return found


def holds_alone(proofs: subprocess.CompletedProcess[str]) -> bool:
    """A run of a proofs file with one proof filled in and the rest left open: bend fails it
    for the open ones, as TODOs, and names no place, so the one proof filled in checks."""
    return (
        proofs.returncode != 0
        and "ALL PROOFS CHECK" not in proofs.stdout
        and "TODO" in proofs.stderr
        and "Location:" not in proofs.stderr
    )


def not_refused(proofs: subprocess.CompletedProcess[str]) -> str:
    """How a proofs run that was not a refusal ended. Only a run that finished cleanly and
    printed that every proof checks is called PASSED; anything else is a run that broke,
    reported with what the tool said so that it can be looked into."""
    if proofs.returncode == 0 and "ALL PROOFS CHECK" in proofs.stdout:
        return "PASSED"
    lines = (proofs.stderr or proofs.stdout).splitlines()[:6]
    said = " | ".join(line.strip() for line in lines if line.strip())[:600]
    return (
        f"NEITHER REFUSED NOR PASSED (the run ended with code {proofs.returncode}"
        f" and said: {said or 'nothing'})"
    )


# ---- one claim's proof on its own --------------------------------------------------------


def blocks(text: str) -> list[str]:
    """A .bend file in top-level blocks. A block starts at a line that is not indented, blank
    or a comment, and runs to the next such line, so a comment written over a definition ends
    the block before it. Comments over the first definition of a file are in its own block."""
    found: list[str] = []
    current: list[str] = []
    for line in text.splitlines(keepends=True):
        starts = line[:1] not in ("", " ", "\t", "\n", "#")
        if starts and any(not part.startswith("#") and part.strip() for part in current):
            found.append("".join(current))
            current = []
        current.append(line)
    if current:
        found.append("".join(current))
    return found


def proof_name(block: str) -> str | None:
    """The name a block defines, if it is a ``def``."""
    for line in block.splitlines():
        if not line.startswith("#"):
            found = re.match(r"def ([\w.]+)\(", line)
            return found.group(1) if found else None
    return None


def body(block: str) -> str:
    """The code of a ``def`` block after its header, which is the only place a name in it is a
    use. Comments and quoted text are taken out first. The header ends at the first colon
    outside brackets that does not follow a binder such as ``&x`` in a return type: it may be
    wrapped over lines, and the body may begin on the line it ends on."""
    code = NOT_CODE.sub(" ", block)
    depth = 0
    for at, char in enumerate(code):
        if char in "([{":
            depth += 1
        elif char in ")]}":
            depth -= 1
        elif char == ":" and not depth and not re.search(r"[&@][-+]?[\w.]+\s*\Z", code[:at]):
            return code[at + 1:]
    return ""


def traced(proof_text: str, claim: str) -> tuple[list[str], dict[str, str], set[str]]:
    """PROOF.bend's blocks, its proofs by name, and every definition in it that the proof of
    this claim uses, directly or through another, the proof itself included. A lemma can be
    the proof of a claim stated with ``law`` or a ``def`` written with its type."""
    helpers = set(re.findall(r"^law ([\w.]+)\s*:", proof_text, flags=re.M))
    parts = blocks(proof_text)
    defined = {name: block for block in parts if (name := proof_name(block))}
    proofs = {name: block for name, block in defined.items()
              if name.startswith("Laws.") or name in helpers}
    if f"Laws.{claim}" not in proofs:
        raise RuntimeError(f"PROOF.bend has no proof of {claim}")
    wanted: set[str] = set()
    waiting = [f"Laws.{claim}"]
    while waiting:
        name = waiting.pop()
        if name in wanted:
            continue
        wanted.add(name)
        named = re.findall(r"(?<![\w.])([\w.]+)", body(defined[name]))
        waiting += [used for used in named if used in defined]
    return parts, proofs, wanted


def alone(proof_text: str, claim: str) -> str:
    """PROOF.bend with only the proof of this claim of LAWS.bend filled in, and the proofs it
    uses, of other claims or of helper claims stated in PROOF.bend, and theirs in turn (bend
    lets a proof use only a claim whose own proof is there). Every other proof is taken out,
    which leaves its claim open: bend checks no proof of it. Definitions that are not proofs
    of a stated claim are kept, and so are the files PROOF.bend imports."""
    return keep_only(proof_text, traced(proof_text, claim)[2])


def keep_only(proof_text: str, wanted: set[str]) -> str:
    """PROOF.bend with the proofs of claims and helper claims that are not wanted taken out."""
    parts, proofs, _ = traced_all(proof_text)
    kept = []
    for block in parts:
        name = proof_name(block)
        if name in proofs and name not in wanted:
            lines = block.splitlines(keepends=True)
            block = "".join(line for line in lines if line.startswith("#"))
        kept.append(block)
    return "".join(kept)


def traced_all(proof_text: str):
    """PROOF.bend's blocks, and its proofs of claims and of helper claims, by name."""
    helpers = set(re.findall(r"^law ([\w.]+)\s*:", proof_text, flags=re.M))
    parts = blocks(proof_text)
    defined = {name: block for block in parts if (name := proof_name(block))}
    proofs = {name: block for name, block in defined.items()
              if name.startswith("Laws.") or name in helpers}
    return parts, proofs, defined


def check_alone(folder: Path, claim: str) -> subprocess.CompletedProcess[str]:
    text = (folder / "PROOF.bend").read_text()
    (folder / ALONE).write_text(alone(text, claim))
    shared = folder.parent.parent / "base" / "PROOF.bend"
    if shared.is_file() and re.search(r"^import \.\./\.\./base/PROOF\.bend\b", text, flags=re.M):
        # The proof leans on proofs in base/PROOF.bend. Of those, only what it rests on is
        # kept, as in the rule's own file, so that the claim is tried on its own here too.
        # This is the planted copy of base/, never the real one.
        base_text = shared.read_text()
        wanted: set[str] = set()
        for used in base_claims_used(text, traced(text, claim)[2]):
            if f"Laws.{used}" in traced_all(base_text)[1]:
                wanted |= traced(base_text, used)[2]
        shared.write_text(keep_only(base_text, wanted))
    return run(["bend", ALONE], folder)



# ---- copies of a rule --------------------------------------------------------------------


def neighbours(rule: Path) -> set[str]:
    """The neighbouring rules this one imports, from ``../<name>/`` in its own files."""
    names: set[str] = set()
    for path in [*rule.glob("*.bend"), *rule.glob("*.mjs")]:
        names.update(re.findall(r"\.\./(\w+)/", path.read_text()))
    return {name for name in names if (rule.parent / name).is_dir() and name != rule.name}


def is_base(folder: Path) -> bool:
    """The shared files, base/, which sit beside rules/ and not under it."""
    return folder.name == "base" and folder.parent.name != "rules"


def copy(rule: Path, scratch: Path) -> Path:
    """A copy of the rule, with any neighbouring rule it imports beside it, and base/ (the
    files every rule may import) beside rules/. A copy of base/ alone is a copy of base/."""
    shared = rule.parent.parent / "base" if not is_base(rule) else rule
    if shared.is_dir():
        shutil.copytree(shared, scratch / "base", ignore=SKIP)
    if is_base(rule):
        return scratch / "base"
    for name in neighbours(rule) | {rule.name}:
        shutil.copytree(rule.parent / name, scratch / "rules" / name, ignore=SKIP)
    return scratch / "rules" / rule.name


def model_file(folder: Path) -> Path:
    """The file that holds a folder's model: MODEL.bend, or DATE.bend in base/."""
    return folder / ("DATE.bend" if is_base(folder) else "MODEL.bend")


def homes(folder: Path) -> list[Path]:
    """The files a planted mistake may replace text in: the folder's model, and for a rule
    the shared date model beside rules/."""
    shared = folder.parent.parent / "base" / "DATE.bend"
    model = model_file(folder)
    uses_base = not is_base(folder) and shared.is_file() and "base/DATE.bend" in model.read_text()
    return [model] + ([shared] if uses_base else [])


def claims(rule: Path) -> list[str]:
    return re.findall(r"^law (\w+)\s*:", (rule / "LAWS.bend").read_text(), flags=re.M)


# ---- worked examples ---------------------------------------------------------------------


def expected(rule: Path) -> list[dict]:
    """What each worked example expects: its ``expect``, or else the keys of the case that
    the rule's answer has."""
    output = json.loads((rule / "rule.json").read_text())["output"].get("properties", {})
    cases = json.loads((rule / "examples.json").read_text())["cases"]
    return [case["expect"] if "expect" in case else {k: case[k] for k in output if k in case}
            for case in cases]


def wrong_examples(folder: Path, as_worked) -> int | None:
    """How many worked examples the changed rule answers differently; None where the folder
    has no worked examples to change (base/)."""
    if not (folder / "examples.json").is_file():
        return None
    module = f"{folder.name}.mjs"
    build = run(["bend", "MODEL.bend", "-o", module], folder)
    if build.returncode:
        raise RuntimeError(f"the changed model did not build: {build.stdout}{build.stderr}")
    answers = run(["node", str(ROOT / "lib" / "answers.mjs"), str(folder)], ROOT)
    if answers.returncode:
        raise RuntimeError(f"the changed model did not run: {answers.stderr}")
    pairs = zip(json.loads(answers.stdout), expected(folder), strict=True)
    return sum(changed(answer, want, as_worked) for answer, want in pairs)


def changed(answer: dict, want: dict, as_worked) -> bool:
    """The answer differs from what the worked example expects. A case the changed rule
    refuses has changed."""
    if set(answer) == {"refused"}:
        return True
    given = as_worked(answer)
    return any(given.get(key) != value for key, value in want.items())


# ---- one planted mistake -----------------------------------------------------------------


def plant(folder: Path, mutant: Mutant) -> None:
    name, old, new, *named = mutant
    where = [path for path in homes(folder) for _ in range(path.read_text().count(old))]
    if len(where) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in {model_file(folder).name}"
                           " (or, for a rule, base/DATE.bend) once")
    model = where[0]
    source = model.read_text()
    if len(named) != 1:
        raise RuntimeError(f"{name}: a planted mistake must name one claim of LAWS.bend")
    if named[0] not in claims(folder):
        raise RuntimeError(f"{name}: LAWS.bend has no claim called {named[0]}")
    model.write_text(source.replace(old, new))
    sound = run(["bend", model_file(folder).name, "--check-only"], folder)
    if sound.returncode != 0 or "ALL PROOFS CHECK" not in sound.stdout:
        raise RuntimeError(f"{name}: the changed model is not a well-formed model (bend ended with"
                           f" code {sound.returncode})\n{sound.stdout}{sound.stderr}")


def refused_for(proofs: subprocess.CompletedProcess[str], proof_text: str, claim: str,
                base_text: str = "") -> bool:
    """Checked on its own, the claim's proof is refused: bend names it, or a proof it rests on,
    as the place that fails."""
    return refused(proofs) and places(proofs)[0] in uses(proof_text, claim, base_text)


def try_mistake(rule: Path, mutant: Mutant, as_worked) -> tuple[bool, str]:
    name, _, _, claim = mutant
    with tempfile.TemporaryDirectory() as scratch:
        folder = copy(rule, Path(scratch))
        plant(folder, mutant)
        proofs = run(["bend", "PROOF.bend"], folder)
        text = (folder / "PROOF.bend").read_text()
        shared = folder.parent.parent / "base" / "PROOF.bend"
        base_text = shared.read_text() if shared.is_file() and not is_base(folder) else ""
        own = check_alone(folder, claim)
        wrong = wrong_examples(folder, as_worked)
    if wrong is None:
        shown_examples, wrong_text = True, "no worked examples to change"
    else:
        shown_examples, wrong_text = wrong > 0, f"{wrong} worked examples changed"
    first = places(proofs)[:1]
    whole = f"refused (first at {first[0]})" if refused(proofs) else not_refused(proofs)
    shown = refused_for(own, text, claim, base_text)
    if shown and refused_at(own, claim):
        named = "refused on its own"
    elif shown:
        named = f"refused on its own, at {places(own)[0]}, which its proof rests on"
    elif refused(own):
        named = f"NOT refused on its own (bend named {places(own)[0]}, which it does not rest on)"
    elif holds_alone(own):
        named = "NOT refused on its own: its proof still checks"
    else:
        named = f"NOT refused on its own: {not_refused(own)}"
    caught = refused(proofs) and shown and shown_examples
    return caught, f"{name}: proofs {whole}; {claim} {named}; {wrong_text}"


def holds_as_written(rule: Path, claim: str) -> tuple[bool, str]:
    """The named claim's proof, checked on its own on the rule as written, must hold."""
    with tempfile.TemporaryDirectory() as scratch:
        own = check_alone(copy(rule, Path(scratch)), claim)
    if holds_alone(own):
        return True, ""
    said = f"bend named {places(own)[0]}" if refused(own) else not_refused(own)
    return False, f"the proof of {claim} does not hold on its own on the rule as written ({said})"


def check(rule: Path, mutants: list[Mutant], as_worked) -> int:
    if not mutants:
        print("there are no planted mistakes to try, so nothing was shown")
        return 1
    named = sorted({mutant[3] for mutant in mutants})
    with ThreadPoolExecutor(AT_ONCE) as pool:
        written = list(pool.map(lambda claim: holds_as_written(rule, claim), named))
    broken = [why for ok, why in written if not ok]
    for why in broken:
        print(why)
    if broken:
        return 1
    print(f"each of the {len(named)} claims named holds on its own on the rule as written")
    with ThreadPoolExecutor(AT_ONCE) as pool:
        results = list(pool.map(lambda mutant: try_mistake(rule, mutant, as_worked), mutants))
    for _, line in results:
        print(line)
    caught = [ok for ok, _ in results]
    print(f"{sum(caught)} of {len(mutants)} caught")
    return 0 if all(caught) else 1


def suggest(rule: Path, mutants: list[Mutant]) -> int:
    """For each mistake, the claims of LAWS.bend whose proof it breaks on its own."""
    every = claims(rule)

    def one(mutant: Mutant) -> str:
        with tempfile.TemporaryDirectory() as scratch:
            folder = copy(rule, Path(scratch))
            # A mistake not yet given a claim is planted with the first, only to be tried.
            plant(folder, (*mutant[:3], mutant[3] if mutant[3:] else every[0]))
            text = (folder / "PROOF.bend").read_text()
            broken = [claim for claim in every
                      if refused_for(check_alone(folder, claim), text, claim)]
        mark = "" if mutant[3:] and mutant[3] in broken else "  (the claim named is not among them)"
        return f"{mutant[0]}:{mark}\n" + "".join(f"    {claim}\n" for claim in broken)

    with ThreadPoolExecutor(AT_ONCE) as pool:
        for text in pool.map(one, mutants):
            print(text, end="")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("rule", help="the rule's folder, such as rules/cdpa_duration")
    parser.add_argument("--suggest", action="store_true",
                        help="for each mistake, list the claims whose proof it breaks on its own")
    args = parser.parse_args(argv)
    sys.stdout.reconfigure(line_buffering=True)
    rule = Path(args.rule).resolve()
    if not (rule / "mistakes.py").is_file():
        print(f"{rule} has no mistakes.py")
        return 2
    listed = load(rule)
    as_worked = getattr(listed, "as_worked", lambda answer: answer)
    if args.suggest:
        return suggest(rule, listed.MUTANTS)
    return check(rule, listed.MUTANTS, as_worked)


if __name__ == "__main__":
    sys.exit(main())
