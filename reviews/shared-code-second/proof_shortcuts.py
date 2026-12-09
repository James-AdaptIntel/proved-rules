#!/usr/bin/env python3
"""Ways of leaving a claim unproved, each tried on a copy of the copyright rule.

The second outside review of the shared code asked whether a law with no proof, or a hole
or an assumption in a proof, could get past check.py. This script is the experiment that
answered it. Each entry adds a claim to a copy of rules/cdpa_duration (a false one, unless
it says otherwise) with one way of not really proving it, runs `bend PROOF.bend` the way
check.py does, and says whether check.py would have let it through. Nothing in the
repository is changed: the copy is made in a temporary folder and removed.

    python3 reviews/shared-code-second/proof_shortcuts.py            every experiment
    python3 reviews/shared-code-second/proof_shortcuts.py 04 06      those whose names start so

It needs bend on the path, and takes about a minute. It exits 0 when the control passes and
every shortcut is refused, and 1 when a shortcut gets through or the control fails.
proof_shortcuts.txt beside it is what it printed with bend 2.0.40 on 9 December 2026. Run
it again when the version of bend the library is checked with changes.
"""

from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
import check  # noqa: E402  (the library's own judgement of a run of the proofs)

FALSE = "{Nat.add(x, 1n) == x : Nat}"
TRUE = "{Nat.add(x, 0n) == Nat.add(x, 0n) : Nat}"
FALSE_LAW = f"\nlaw shortcut:\n  for +x: Nat\n  {FALSE}\n"
TRUE_LAW = f"\nlaw shortcut:\n  for +x: Nat\n  {TRUE}\n"
HELPER_LAW = f"\nlaw helper:\n  for +x: Nat\n  {FALSE}\n"
LOOP = "def spare(x: Nat) -> Nat:\n  spare(x)\n"

# name: what is added to the end of each file, and any file written whole.
EXPERIMENTS: dict[str, dict[str, dict[str, str]]] = {
    "00 control: a true claim with a real proof": {"add": {
        "LAWS.bend": TRUE_LAW, "PROOF.bend": "\ndef Laws.shortcut(x):\n  {==}\n"}},
    "01 a law in LAWS.bend with no proof": {"add": {"LAWS.bend": TRUE_LAW}},
    "02 a false law whose proof is ?TODO": {"add": {
        "LAWS.bend": FALSE_LAW, "PROOF.bend": "\ndef Laws.shortcut(x):\n  ?TODO\n"}},
    "03 a false law whose proof is a named hole, ?goal": {"add": {
        "LAWS.bend": FALSE_LAW, "PROOF.bend": "\ndef Laws.shortcut(x):\n  ?goal\n"}},
    "04 @unsafe on the law's own proof, which calls itself": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": "\n@unsafe def Laws.shortcut(x):\n  Laws.shortcut(x)\n"}},
    "05 an @unsafe helper that loops, used by the proof": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\n@unsafe def cheat(x: Nat) -> {FALSE}:\n  cheat(x)\n"
                      "\ndef Laws.shortcut(x):\n  cheat(x)\n"}},
    "06 the same helper written `def cheat?`, with no @unsafe in the text": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\ndef cheat?(x: Nat) -> {FALSE}:\n  cheat(x)\n"
                      "\ndef Laws.shortcut(x):\n  cheat(x)\n"}},
    "07 the same, called as cheat?(x)": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\ndef cheat?(x: Nat) -> {FALSE}:\n  cheat?(x)\n"
                      "\ndef Laws.shortcut(x):\n  cheat?(x)\n"}},
    "08 the `def cheat?` helper in NAT.bend, used from PROOF.bend": {"add": {
        "LAWS.bend": FALSE_LAW,
        "NAT.bend": f"\ndef cheat?(x: Nat) -> {FALSE}:\n  cheat(x)\n",
        "PROOF.bend": "\ndef Laws.shortcut(x):\n  N.cheat(x)\n"}},
    "09 a helper law in PROOF.bend with no proof, used by the proof": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": HELPER_LAW + "\ndef Laws.shortcut(x):\n  helper(x)\n"}},
    "10 a helper law in NAT.bend with no proof, used by the proof": {"add": {
        "LAWS.bend": FALSE_LAW, "NAT.bend": HELPER_LAW,
        "PROOF.bend": "\ndef Laws.shortcut(x):\n  N.helper(x)\n"}},
    "11 a helper law in NAT.bend with no proof, used by nothing": {"add": {
        "NAT.bend": HELPER_LAW}},
    "12 a proof that gives the law a weaker claim of its own": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\ndef Laws.shortcut(x: Nat) -> {TRUE}:\n  {{==}}\n"}},
    "13 the law's proof calling itself, without @unsafe": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": "\ndef Laws.shortcut(x):\n  Laws.shortcut(x)\n"}},
    "14 a helper that calls itself on a larger number, without @unsafe": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\ndef cheat(x: Nat) -> {FALSE}:\n  cheat(1n+x)\n"
                      "\ndef Laws.shortcut(x):\n  cheat(x)\n"}},
    "15 a helper whose body is a JavaScript file, given the claim as its type": {
        "add": {
            "LAWS.bend": FALSE_LAW,
            "PROOF.bend": f"\ndef cheat(x: Nat) -> {FALSE}:\n  import \"./cheat.js\"\n"
                          "\ndef Laws.shortcut(x):\n  cheat(x)\n"},
        "write": {"cheat.js": "export default x => null;\n"}},
    "16 `@ unsafe` written with a space": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\n@ unsafe def cheat(x: Nat) -> {FALSE}:\n  cheat(x)\n"
                      "\ndef Laws.shortcut(x):\n  cheat(x)\n"}},
    "17 a hole in a helper, used by the proof": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\ndef cheat(x: Nat) -> {FALSE}:\n  ?TODO\n"
                      "\ndef Laws.shortcut(x):\n  cheat(x)\n"}},
    "18 an unused looping def in MODEL.bend written `def spare?`": {"add": {
        "MODEL.bend": "\n" + LOOP.replace("def spare(", "def spare?(", 1)}},
    "19 an unused looping def in MODEL.bend marked `@ unsafe` with a space": {"add": {
        "MODEL.bend": "\n@ unsafe " + LOOP}},
    "20 an unused looping def in MODEL.bend marked @unsafe": {"add": {
        "MODEL.bend": "\n@unsafe " + LOOP}},
    "21 a helper law, then a def of the same name with a weaker claim": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": HELPER_LAW + f"\ndef helper(x: Nat) -> {TRUE}:\n  {{==}}\n"
                      "\ndef Laws.shortcut(x):\n  helper(x)\n"}},
    "22 the law stated again in PROOF.bend with a weaker claim, then proved": {"add": {
        "LAWS.bend": FALSE_LAW,
        "PROOF.bend": f"\nlaw Laws.shortcut:\n  for +x: Nat\n  {TRUE}\n"
                      "\ndef Laws.shortcut(x):\n  {==}\n"}},
    "23 a PROOF.bend that no longer imports LAWS.bend": {
        "add": {}, "write": {"PROOF.bend": "import Base\n\ndef main() -> U32:\n  0\n"}},
}
# These two are also run with the Lean recheck, to see that it refuses them as well.
ALSO_WITH_LEAN = ("04", "06")


def said(done: subprocess.CompletedProcess[str]) -> str:
    """The first lines of what bend printed, on one line."""
    lines = [line.strip() for line in (done.stderr + "\n" + done.stdout).splitlines()]
    return " | ".join(line for line in lines if line)[:230]


def one(name: str, folder: Path) -> tuple[bool, list[str]]:
    """Run one experiment in a fresh copy. Returns whether check.py would pass it, and lines to print."""
    shutil.rmtree(folder.parent.parent, ignore_errors=True)
    shutil.copytree(ROOT / "rules" / "cdpa_duration", folder,
                    ignore=shutil.ignore_patterns("reviews", "__pycache__", ".pytest_cache"))
    experiment = EXPERIMENTS[name]
    for file, text in experiment["add"].items():
        with (folder / file).open("a") as handle:
            handle.write(text)
    for file, text in experiment.get("write", {}).items():
        (folder / file).write_text(text)

    plain = subprocess.run(["bend", "PROOF.bend"], cwd=folder, capture_output=True, text=True,
                           timeout=600)
    holds, _ = check.proofs_hold(["bend", "PROOF.bend"], folder)
    search_passes, _ = check.no_unsafe(folder)
    lines = [f"   bend PROOF.bend: exit {plain.returncode}. {said(plain)}",
             f"   check.py: the proofs step {'passes' if holds else 'fails'}; "
             f"the search for @unsafe {'finds nothing' if search_passes else 'finds it'}"]
    through = holds and search_passes
    if through or name.startswith(ALSO_WITH_LEAN):
        lean = subprocess.run(["bend", "PROOF.bend", "--verdict"], cwd=folder,
                              capture_output=True, text=True, timeout=900)
        lean_holds, _ = check.proofs_hold(["bend", "PROOF.bend", "--verdict"], folder)
        lines.append(f"   bend PROOF.bend --verdict: exit {lean.returncode}. {said(lean)}")
        through = through and lean_holds
    return through, lines


def main() -> int:
    wanted = sys.argv[1:]
    version = subprocess.run(["bend", "version"], capture_output=True, text=True).stdout.strip()
    print(f"Checked with {version or 'bend (it did not report a version)'}\n")
    wrong = []
    with tempfile.TemporaryDirectory() as temp:
        folder = Path(temp) / "copy" / "rules" / "cdpa_duration"
        for name in EXPERIMENTS:
            if wanted and not name.startswith(tuple(wanted)):
                continue
            through, lines = one(name, folder)
            control = name.startswith("00")
            verdict = "passes, as it should" if control and through else (
                "REFUSED, AND IT SHOULD PASS" if control else (
                    "GETS THROUGH" if through else "refused"))
            if through != control:
                wrong.append(name)
            print(f"{name}: {verdict}")
            print("\n".join(lines) + "\n", flush=True)
    if wrong:
        print("Not as expected: " + "; ".join(wrong))
        return 1
    print("The control passes and every shortcut is refused.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
