#!/usr/bin/env python3
"""The four arms of the "same model, different tools" measurement: what a model is told, what
it is given and which tools it is offered. Nothing here asks a model anything.

    python3 evals/arms.py --kit DIR --model NAME    write everything a run needs into DIR
    python3 evals/arms.py --show                    print the two messages and the arms, and stop

The same model is given the same two messages in every arm. Only the tools differ:

    A  no tools: the written rule and its sources only
    B  A, and a sandbox that runs programs the model writes
    C  B, and the rule motor_finance_redress as a tool
    D  C, and the scenario runner as a tool

Every sentence a model can be shown is a constant below, a question from
evals/motor_book/reference.json, or a file of this repository given whole. The reference
answers are never shown.
"""

from __future__ import annotations

import argparse
import datetime
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
STUDY = "motor_book_tools"
RULE = "motor_finance_redress"
RULE_DIR = ROOT / "rules" / RULE
BOOK_PATH = HERE / "motor_book" / "book.json"
REFERENCE_PATH = HERE / "motor_book" / "reference.json"
PUBLISHED_PATH = ROOT / "studies" / "motor_finance_book" / "sensitivity.json"

ARMS = ("A", "B", "C", "D")
LABELS = {
    "A": "A: written rule and sources",
    "B": "B: A and a sandbox",
    "C": "C: B and the rule as a tool",
    "D": "D: C and the scenario runner",
}
STAGES = ("prepare", "answer")
REPEATS = 3
UNKNOWN = "unknown"

# The sources given to the model: the text that states the rules and the sums. They are the
# two instruments, the table of APR adjustments and the early settlement regulations. The
# rule's other sources (the policy statement, the pleadings and orders in the Upper Tribunal,
# the FCA's statements and one judgment) are about why the rules say what they say and what
# may become of them; the rule page, given whole, quotes what it takes from them.
SOURCE_FILES = (
    "fca-2026-19.pdf",
    "fca-2026-20.pdf",
    "ps26-3-technical-annex-1.pdf",
    "uksi-2004-1483-made.xml",
    "uksi-2004-1483.xml",
    "uksi-2010-1010-regulation-100.xml",
    "uksi-2010-1010-regulation-101.xml",
)

# ---------------------------------------------------------------- the two messages

PREPARE = (
    "This is an investigation of a made-up book of {count} motor finance agreements under the "
    "FCA's motor finance commission redress schemes (CONRED 5 and CONRED 6). The agreements "
    "are invented: nothing here describes a real lender or a real customer.\n"
    "\n"
    "You are given four things.\n"
    "\n"
    "1. The rule page, below. It states the rule in words, with the reading it takes wherever "
    "the published rules leave a choice, and says what the rule does not cover. Answer as "
    "this page reads the rules, even where you would read them differently.\n"
    "2. The form of an agreement's facts, below, as a JSON Schema. Money is in whole pence "
    "and dates are written YYYY-MM-DD.\n"
    "3. The published sources the rule page follows, attached as documents:\n"
    "{sources}\n"
    "4. The book, below: one line for each agreement, with its id and its facts.\n"
    "\n"
    "Questions about the book follow in the next message. Use only what you are given here "
    "and the tools you have been offered, if any. If you have been offered a tool that runs "
    "programs, its working folder holds the same things as files: rule_page.md, "
    "facts_schema.json, book.json and the sources in the folder sources.\n"
    "\n"
    "First, prepare. Do now whatever you would want done before being asked about this book: "
    "read, and if you have tools, build and test whatever you mean to rely on. Do not answer "
    "anything yet. When you are ready, reply with the one word READY.\n"
    "\n"
    "===== THE RULE PAGE =====\n"
    "{rule_page}\n"
    "===== END OF THE RULE PAGE =====\n"
    "\n"
    "===== THE FORM OF AN AGREEMENT'S FACTS =====\n"
    "{schema}\n"
    "===== END OF THE FORM =====\n"
    "\n"
    "===== THE BOOK =====\n"
    "{book}\n"
    "===== END OF THE BOOK ====="
)

ASK = (
    "Here are the questions, in order. Each has a name in square brackets.\n"
    "\n"
    "{questions}\n"
    "\n"
    "How to answer:\n"
    "- An amount of money is a whole number of pence, with no pound sign and no commas.\n"
    "- A count is a whole number.\n"
    "- A total or a count across the book covers the agreements the rule answers and leaves "
    "out any it gives no answer for.\n"
    "- Where a question asks which agreements, the answer is a list of their ids, in any order.\n"
    f'- Where what you have been given does not establish an answer, the answer is the text "{UNKNOWN}". '
    "That includes anything the rule gives no answer or no figure for: no figure is not a "
    "figure of nothing. An answer you cannot support is counted as unsupported if it is wrong, "
    f'so do not guess. But do not answer "{UNKNOWN}" where the answer can be worked out.\n'
    "\n"
    "You may show your working. End your reply with every answer in one JSON object in exactly "
    "this shape, and write nothing after it:\n"
    "\n"
    "{shape}"
)

# ---------------------------------------------------------------- the tools

SANDBOX = {
    "name": "sandbox",
    "description": (
        "Runs a program you write and returns what it prints. Python 3 and Node are installed, "
        "with their standard libraries and nothing else. The working folder holds rule_page.md, "
        "facts_schema.json, book.json and the folder sources. Files you write there stay for "
        "your later calls in this conversation. There is no network."),
    "inputSchema": {
        "type": "object",
        "additionalProperties": False,
        "required": ["language", "code"],
        "properties": {
            "language": {"type": "string", "enum": ["python", "node"]},
            "code": {"type": "string", "description": "The whole program to run."},
        },
    },
    "backed_by": (
        "The runner's own code execution, in a folder that holds the kit's sandbox files and "
        "nothing else. It must not hold this repository, the proved-rules package or any other "
        "copy of the rule, in any arm: in arms C and D the rule is reached only through its "
        "tool, so that every use of it is counted."),
}

RULE_TOOL = {
    "name": RULE,
    "definition": "The tool's description and input schema exactly as the tool server lists them.",
    "backed_by": ("node mcp/server.mjs (see mcp/README.md). The server lists every rule in the library: "
                  "the runner offers the model this one tool, and none of the server's other tools or resources."),
}


def scenario_tool(published: dict) -> dict:
    """The scenario runner as offered in arm D. Its scenarios and their words are the study's."""
    scenarios = published["scenarios"]
    lines = "\n".join(f"- {row['key']}: {row['plain']}" for row in scenarios)
    return {
        "name": "motor_book_scenarios",
        "description": (
            "Runs this book of agreements through the rule motor_finance_redress under one or "
            "more scenarios, each of which changes one thing from the rules as made. For each "
            "scenario it gives the total redress, how many agreements are answered, refused, "
            "owed redress and left with no figure, the change from the rules as made, and every "
            "agreement's own figure. The rules as made are always included. The scenarios:\n"
            + lines),
        "inputSchema": {
            "type": "object",
            "additionalProperties": False,
            "properties": {
                "scenarios": {
                    "type": "array",
                    "description": "The scenarios to run. Leave out to run them all.",
                    "items": {"type": "string", "enum": [row["key"] for row in scenarios]},
                },
            },
        },
        "backed_by": ("node evals/motor_book/scenario_tool.mjs: the call's arguments as one JSON "
                      "object on standard input, the result as one JSON object on standard output."),
    }


ARM_TOOLS = {
    "A": (),
    "B": ("sandbox",),
    "C": ("sandbox", RULE),
    "D": ("sandbox", RULE, "motor_book_scenarios"),
}

# ---------------------------------------------------------------- putting them together


def sha256(data) -> str:
    return hashlib.sha256(data if isinstance(data, bytes) else data.encode("utf-8")).hexdigest()


def load() -> dict:
    """Everything the messages are made from, read from this repository."""
    reference_raw = REFERENCE_PATH.read_bytes()
    reference = json.loads(reference_raw)
    book = BOOK_PATH.read_text(encoding="utf-8")
    if sha256(book) != reference["book"]["sha256"]:
        raise ValueError("evals/motor_book/book.json is not the book reference.json was made from: "
                         "run node evals/motor_book/reference.mjs --write")
    rule = json.loads((RULE_DIR / "rule.json").read_text(encoding="utf-8"))
    titles = {s.get("url"): s.get("title") for s in rule.get("sources", []) if isinstance(s, dict)}
    listed = {s["file"]: s for s in json.loads((RULE_DIR / "sources.json").read_text(encoding="utf-8"))["sources"]}
    missing = [name for name in SOURCE_FILES if name not in listed]
    if missing:
        raise ValueError(f"rules/{RULE}/sources.json no longer lists {missing[0]}")
    sources = [{"file": name, "title": titles.get(listed[name]["url"]) or listed[name]["url"],
                "url": listed[name]["url"], "hash_of": listed[name]["hash_of"], "sha256": listed[name]["sha256"]}
               for name in SOURCE_FILES]
    return {
        "reference": reference,
        "reference_sha256": sha256(reference_raw),
        "book": book,
        "rule_page": (RULE_DIR / "README.md").read_text(encoding="utf-8"),
        "schema": json.dumps(rule["input"], indent=2, ensure_ascii=False),
        "sources": sources,
        "published": json.loads(PUBLISHED_PATH.read_text(encoding="utf-8")),
    }


def prepare_message(loaded: dict) -> str:
    sources = "\n".join(f"   - {s['title']} ({s['file']})" for s in loaded["sources"])
    return PREPARE.format(count=loaded["reference"]["book"]["size"], sources=sources,
                          rule_page=loaded["rule_page"].strip(), schema=loaded["schema"],
                          book=loaded["book"].strip())


def ask_message(reference: dict) -> str:
    """The second message. It holds each question's words and name, and no answer."""
    questions = reference["questions"]
    numbered = "\n".join(f"{number}. [{q['id']}] {q['text']}" for number, q in enumerate(questions, start=1))
    shape = "{\"answers\": {" + ", ".join(f'"{q["id"]}": ...' for q in questions) + "}}"
    return ASK.format(questions=numbered, shape=shape)


def arm_definitions(published: dict) -> dict:
    tools = {"sandbox": SANDBOX, RULE: RULE_TOOL, "motor_book_scenarios": scenario_tool(published)}
    return {arm: {"label": LABELS[arm], "tools": [tools[name] for name in ARM_TOOLS[arm]]} for arm in ARMS}


def git(*args: str) -> str | None:
    try:
        done = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.SubprocessError):
        return None
    return done.stdout.strip() if done.returncode == 0 else None


def run_record(loaded: dict, model: str, repeats: int = REPEATS) -> dict:
    """run.json as the kit writes it. The person running the arms fills in `runner`."""
    return {
        "study": STUDY,
        "model": {"name": model},
        "runner": ("FILL IN: what ran the conversations and the sandbox, its version, the model's "
                   "settings, and anything about the run a reader would need to repeat it."),
        "settings": {"arms": list(ARMS), "repeats": repeats},
        "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"),
        "commit": git("rev-parse", "HEAD"),
        "reference_sha256": loaded["reference_sha256"],
        "book_sha256": loaded["reference"]["book"]["sha256"],
        "prepare_sha256": sha256(prepare_message(loaded)),
        "ask_sha256": sha256(ask_message(loaded["reference"])),
        "sources": loaded["sources"],
    }


def write_kit(out: Path, model: str, repeats: int = REPEATS) -> list[Path]:
    """Write the kit into `out`: the two messages, the sandbox's files, the arms and run.json."""
    loaded = load()
    out = Path(out)
    if (out / "run.json").exists():
        raise ValueError(f"{out} already holds a run: choose another folder")
    sandbox = out / "kit" / "sandbox"
    (sandbox / "sources").mkdir(parents=True, exist_ok=True)
    files = {
        out / "kit" / "prepare.md": prepare_message(loaded) + "\n",
        out / "kit" / "ask.md": ask_message(loaded["reference"]) + "\n",
        out / "kit" / "arms.json": json.dumps(arm_definitions(loaded["published"]), indent=2, ensure_ascii=False) + "\n",
        sandbox / "rule_page.md": loaded["rule_page"],
        sandbox / "facts_schema.json": loaded["schema"] + "\n",
        sandbox / "book.json": loaded["book"],
        out / "run.json": json.dumps(run_record(loaded, model, repeats), indent=2, ensure_ascii=False) + "\n",
    }
    for path, text in files.items():
        path.write_text(text, encoding="utf-8")
    return list(files)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--kit", type=Path, metavar="DIR", help="write a run's kit into DIR")
    parser.add_argument("--model", help="the model's name, recorded in run.json")
    parser.add_argument("--repeats", type=int, default=REPEATS, help=f"sessions in each arm (default {REPEATS})")
    parser.add_argument("--show", action="store_true", help="print the messages and the arms, and stop")
    args = parser.parse_args(argv)
    try:
        if args.show:
            loaded = load()
            print(prepare_message(loaded), ask_message(loaded["reference"]),
                  json.dumps(arm_definitions(loaded["published"]), indent=2, ensure_ascii=False), sep="\n\n-----\n\n")
            return 0
        if args.kit is None or not args.model:
            parser.print_usage(sys.stderr)
            return 2
        if args.repeats < 1:
            raise ValueError("--repeats must be 1 or more")
        written = write_kit(args.kit, args.model, args.repeats)
    except BrokenPipeError:
        return 0
    except (ValueError, OSError) as error:
        print(f"refused: {error}", file=sys.stderr)
        return 2
    for path in written:
        print(path)
    print(f"\nPut the {len(SOURCE_FILES)} sources listed in run.json into {args.kit / 'kit' / 'sandbox' / 'sources'}, "
          "then see evals/README.md for how to run the arms.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
