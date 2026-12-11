#!/usr/bin/env python3
"""Keep Claude out of this repository's list of contributors.

Refused: a Claude co-author line or a "Generated with Claude" line in a commit message or a
pull request's title or description, and a commit made in Claude's name. A person called
Claude is not affected: the tool is told apart by its addresses and model names.

This one file is the check wherever it runs. GitHub runs it on every pull request and every
push to main (.github/workflows/commit-messages.yml). Copied into a clone's hooks it stops
the commit, or the push, on your own machine, in that clone and all its worktrees:

    python3 tools/check_commit_messages.py --install
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

MARK = "Keep Claude out of this repository's list of contributors."

# Addresses and names that belong to the tool and to no person.
ADDRESS = r"(?:noreply@anthropic\.com|\+claude@users\.noreply\.github\.com|claude\[bot\])"
CO_AUTHOR = re.compile(
    r"^[ \t]*co-authored-by:[ \t]*(?:.*" + ADDRESS
    + r"|claude[ \t]+(?:code|opus|sonnet|haiku|fable)\b"
    + r"|claude\b[^<\n]*<[^>\n]*@anthropic\.com>).*$",
    re.IGNORECASE | re.MULTILINE,
)
GENERATED = re.compile(r"^[^\w\n]*generated (?:with|by)[^\w\n]*claude\b.*$", re.IGNORECASE | re.MULTILINE)
SCISSORS = "------------------------ >8 ------------------------"


def banned_lines(text: str) -> list[str]:
    """The lines of a message or description that may not be there."""
    text = text.replace("\r\n", "\n")
    return [m.group(0).strip() for pattern in (CO_AUTHOR, GENERATED) for m in pattern.finditer(text)]


def banned_identity(name: str, email: str) -> bool:
    """Whether an author or committer is Claude itself."""
    if re.search(ADDRESS, f"{name} <{email}>", re.IGNORECASE):
        return True
    return name.lower().startswith("claude") and email.lower().endswith("@anthropic.com")


def git(*args: str) -> str:
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True, errors="replace").stdout


def check_commits(rev_args: list[str]) -> list[str]:
    """One line for each fault in the commits that `git rev-list` gives for these arguments."""
    out = git("log", "--no-show-signature", "--format=%h%x00%an%x00%ae%x00%cn%x00%ce%x00%B%x01", *rev_args, "--")
    faults = []
    for record in out.split("\x01"):
        if not record.strip():
            continue
        sha, an, ae, cn, ce, message = record.lstrip("\n").split("\x00", 5)
        faults += [f"commit {sha}: {line}" for line in banned_lines(message)]
        for role, name, email in (("author", an, ae), ("committer", cn, ce)):
            if banned_identity(name, email):
                faults.append(f"commit {sha}: {role} is {name} <{email}>")
    return faults


def check_message_file(path: str) -> list[str]:
    """The commit-msg hook: the message being written, and in whose name."""
    comment = subprocess.run(["git", "config", "core.commentChar"], capture_output=True, text=True).stdout.strip() or "#"
    kept = []
    for line in Path(path).read_text(encoding="utf-8", errors="replace").splitlines():
        if line.startswith(comment) and SCISSORS in line:
            break
        if not line.startswith(comment):
            kept.append(line)
    faults = [f"this commit's message: {line}" for line in banned_lines("\n".join(kept))]
    for role, variable in (("author", "GIT_AUTHOR_IDENT"), ("committer", "GIT_COMMITTER_IDENT")):
        match = re.match(r"(.*?) <(.*?)>", git("var", variable))
        if match and banned_identity(*match.groups()):
            faults.append(f"this commit's {role}: {match.group(1)} <{match.group(2)}>")
    return faults


def check_push(lines: list[str]) -> list[str]:
    """The pre-push hook: only commits that no remote has yet, so old history is left alone."""
    faults = []
    for line in lines:
        parts = line.split()
        if len(parts) != 4 or not parts[1].strip("0"):  # a deleted ref sends nothing
            continue
        faults += check_commits([parts[1], "--not", "--remotes"])
    return faults


def install() -> int:
    if subprocess.run(["git", "config", "core.hooksPath"], capture_output=True).returncode == 0:
        print("core.hooksPath is set, so git ignores this clone's own hooks. Nothing installed.")
        return 1
    hooks = Path(git("rev-parse", "--path-format=absolute", "--git-common-dir").strip()) / "hooks"
    targets = [hooks / "commit-msg", hooks / "pre-push"]
    others = [t for t in targets if t.exists() and MARK not in t.read_text(errors="replace")]
    if others:
        print("A different hook is already there, so nothing was installed: " + ", ".join(map(str, others)))
        return 1
    hooks.mkdir(parents=True, exist_ok=True)
    for target in targets:
        shutil.copyfile(__file__, target)
        os.chmod(target, 0o755)
        print(f"installed {target}")
    return 0


def report(faults: list[str]) -> int:
    if not faults:
        return 0
    print("Refused: Claude is not to appear as a contributor to this repository.", file=sys.stderr)
    for fault in faults:
        print(f"  {fault}", file=sys.stderr)
    print("Take the line out, or reword the commit, and try again.", file=sys.stderr)
    return 1


def main(argv: list[str]) -> int:
    hook = Path(sys.argv[0]).name
    if hook == "commit-msg":
        return report(check_message_file(argv[0]))
    if hook == "pre-push":
        return report(check_push(sys.stdin.read().splitlines()))
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--commits", metavar="REVISIONS", help="check these commits, for example main..HEAD")
    parser.add_argument("--text-env", nargs="+", default=[], metavar="NAME", help="check the text held in these variables")
    parser.add_argument("--install", action="store_true", help="install as this clone's commit-msg and pre-push hooks")
    args = parser.parse_args(argv)
    if args.install:
        return install()
    if not args.commits and not args.text_env:
        parser.error("give --commits, --text-env or --install")
    if args.commits and args.commits.startswith("-"):
        parser.error("--commits takes revisions, not an option")
    faults = check_commits([args.commits]) if args.commits else []
    for name in args.text_env:
        faults += [f"{name}: {line}" for line in banned_lines(os.environ.get(name, ""))]
    return report(faults)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
