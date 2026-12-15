#!/usr/bin/env python3
"""Score a run of evals/run.py. Nothing here asks a model anything, and nothing is judged:
an answer is right when the year it gives is the case's expected year, and that is all.

    python3 evals/score.py evals/runs/RUN_FOLDER

prints two tables and writes scores.json into the folder.
"""

from __future__ import annotations

import hashlib
import importlib
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
ARMS = ("alone", "source", "tool")
LABELS = {"alone": "Alone", "source": "With the source", "tool": "With the tool"}


def read_answer(reply, fields) -> dict | None:
    """The last JSON object in the reply that has every one of `fields` as a key, cut down
    to those keys. None when the reply is not text or holds no such object."""
    if not isinstance(reply, str):
        return None
    fields = list(fields)
    decoder = json.JSONDecoder(parse_constant=_refuse_constant)
    position = reply.rfind("{")
    while position != -1:
        try:
            value, _ = decoder.raw_decode(reply, position)
        except (ValueError, RecursionError):
            value = None
        if isinstance(value, dict) and all(field in value for field in fields):
            return {field: value[field] for field in fields}
        position = reply.rfind("{", 0, position)
    return None


def _refuse_constant(name: str):
    # NaN and Infinity are not JSON; an answer written with them is unreadable.
    raise ValueError(name)


def _number(value) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def same(a, b) -> bool:
    """Strict equality of two JSON values: True is not 1, "2070" is not 2070, None equals only
    None. A whole float equals the same int, since JSON does not tell them apart."""
    if a is None or b is None:
        return a is None and b is None
    if isinstance(a, bool) or isinstance(b, bool):
        return isinstance(a, bool) and isinstance(b, bool) and a == b
    if _number(a) or _number(b):
        if not (_number(a) and _number(b)):
            return False
        try:
            return math.isfinite(a) and math.isfinite(b) and a == b
        except OverflowError:
            return False
    if isinstance(a, str) or isinstance(b, str):
        return isinstance(a, str) and isinstance(b, str) and a == b
    if isinstance(a, dict) or isinstance(b, dict):
        return (isinstance(a, dict) and isinstance(b, dict) and set(a) == set(b)
                and all(same(a[key], b[key]) for key in a))
    if isinstance(a, list) or isinstance(b, list):
        return (isinstance(a, list) and isinstance(b, list) and len(a) == len(b)
                and all(same(x, y) for x, y in zip(a, b)))
    return False


def _parse_arguments(raw):
    """The server's parseArguments: JSON text holding an object is read as that object."""
    if not isinstance(raw, str):
        return raw
    try:
        parsed = json.loads(raw, parse_constant=_refuse_constant)
    except (ValueError, RecursionError):
        return raw
    return parsed if isinstance(parsed, dict) else raw


def _null_text(value, schema):
    """The server's nullText: the text "null" where the schema allows null and not text."""
    if not isinstance(schema, dict):
        return value
    kind = schema.get("type")
    types = kind if isinstance(kind, list) else [kind]
    if value == "null" and isinstance(value, str) and "null" in types and "string" not in types:
        return None
    properties = schema.get("properties")
    if isinstance(value, dict) and isinstance(properties, dict):
        return {key: _null_text(item, properties.get(key)) for key, item in value.items()}
    items = schema.get("items")
    if isinstance(value, list) and isinstance(items, dict):
        limit = schema.get("maxItems")
        if limit is not None and len(value) > limit:
            return value
        return [_null_text(item, items) for item in value]
    return value


def mended(arguments, schema):
    """What the tool server makes of a call's arguments before the rule sees them."""
    raw = _parse_arguments(arguments)
    if not isinstance(raw, dict):
        return raw
    return _null_text(raw, schema)


def canonical(value, unordered=()):
    """The value with each top-level list named in `unordered` put in a fixed order."""
    if not isinstance(value, dict):
        return value
    out = dict(value)
    for key in unordered:
        if isinstance(out.get(key), list):
            out[key] = sorted(out[key], key=lambda item: json.dumps(item, sort_keys=True, default=str))
    return out


def same_facts(passed, facts, schema, unordered=()) -> bool:
    """Whether a tool call passed the case's facts."""
    try:
        return same(canonical(mended(passed, schema), unordered), canonical(facts, unordered))
    except (ValueError, TypeError, RecursionError):
        return False


def _get(value, *path):
    for key in path:
        if not isinstance(value, dict):
            return None
        value = value.get(key)
    return value


def _answered(call) -> bool:
    result = _get(call, "response", "result")
    return (isinstance(result, dict) and result.get("isError") is False
            and isinstance(_get(result, "structuredContent", "answer"), dict))


def _all_same(answer, other, fields) -> bool:
    return (isinstance(answer, dict) and isinstance(other, dict)
            and all(field in answer and field in other and same(answer[field], other[field]) for field in fields))


def score_trial(trial, facts, expected, schema, unordered=()) -> dict:
    """One trial of trials.jsonl, scored."""
    fields = list(expected)
    answer = read_answer(trial.get("reply"), fields)
    scored = {
        "case": trial["case"], "arm": trial["arm"], "repeat": trial["repeat"],
        "error": bool(trial.get("error")),
        "readable": answer is not None,
        "answer": answer,
        "right": _all_same(answer, expected, fields),
        "called": None, "calls": None, "facts_matched": None,
        "tool_answer": None, "reported_tool_answer": None,
    }
    if trial["arm"] != "tool":
        return scored
    calls = [call for call in (trial.get("tool_calls") or []) if isinstance(call, dict)]
    answered = [call for call in calls if _answered(call)]
    deciding = answered[-1] if answered else (calls[-1] if calls else None)
    tool_answer = _get(answered[-1], "response", "result", "structuredContent", "answer") if answered else None
    scored["called"] = bool(calls)
    scored["calls"] = len(calls)
    scored["facts_matched"] = (deciding is not None and deciding.get("name") == trial.get("rule")
                               and same_facts(deciding.get("arguments"), facts, schema, unordered))
    scored["tool_answer"] = tool_answer
    scored["reported_tool_answer"] = tool_answer is not None and _all_same(answer, tool_answer, fields)
    return scored


def summarise(scored: list[dict]) -> dict:
    """Counts per arm, in the order alone, source, tool (only arms present)."""
    out = {}
    for arm in ARMS:
        trials = [s for s in scored if s["arm"] == arm]
        if not trials:
            continue
        cases: dict[int, list[dict]] = {}
        for s in trials:
            cases.setdefault(s["case"], []).append(s)
        agree = 0
        for group in cases.values():
            first = group[0]["answer"]
            if all(s["readable"] for s in group) and all(same(first, s["answer"]) for s in group):
                agree += 1
        is_tool = arm == "tool"
        out[arm] = {
            "asked": len(trials),
            "right": sum(s["right"] for s in trials),
            "unreadable": sum(not s["readable"] for s in trials),
            "errors": sum(s["error"] for s in trials),
            "cases": len(cases),
            "cases_agree": agree,
            "cases_all_right": sum(all(s["right"] for s in group) for group in cases.values()),
            "cases_never_right": sum(not any(s["right"] for s in group) for group in cases.values()),
            "called": sum(bool(s["called"]) for s in trials) if is_tool else None,
            "facts_matched": sum(bool(s["facts_matched"]) for s in trials) if is_tool else None,
            "reported_tool_answer": sum(bool(s["reported_tool_answer"]) for s in trials) if is_tool else None,
        }
    return out


def table(summary: dict, repeats: int) -> str:
    """The summary as two GitHub-markdown tables in one string."""
    lines = [
        f"| Way of asking | Right | Unreadable | Cases where all {repeats} replies agree | Cases right all {repeats} times |",
        "|---|---|---|---|---|",
    ]
    for arm in ARMS:
        if arm in summary:
            s = summary[arm]
            lines.append(f"| {LABELS[arm]} | {s['right']} / {s['asked']} | {s['unreadable']} "
                         f"| {s['cases_agree']} / {s['cases']} | {s['cases_all_right']} / {s['cases']} |")
    if "tool" in summary:
        s = summary["tool"]
        lines += [
            "",
            "| With the tool | Called the tool | Passed the case's facts | Reported the tool's answer |",
            "|---|---|---|---|",
            f"| With the tool | {s['called']} / {s['asked']} | {s['facts_matched']} / {s['asked']} "
            f"| {s['reported_tool_answer']} / {s['asked']} |",
        ]
    return "\n".join(lines)


def _questions(rule: str):
    if str(HERE) not in sys.path:
        sys.path.insert(0, str(HERE))
    try:
        return importlib.import_module(f"questions.{rule}")
    except ModuleNotFoundError as error:
        raise ValueError(f"no question template for rule {rule}: evals/questions/{rule}.py") from error


def score_run(run_dir: Path) -> dict:
    """Score a run folder: run.json and trials.jsonl, against the rule's examples."""
    run_dir = Path(run_dir)
    try:
        run = json.loads((run_dir / "run.json").read_text(encoding="utf-8"))
        lines = (run_dir / "trials.jsonl").read_text(encoding="utf-8").splitlines()
        trials = [json.loads(line) for line in lines if line.strip()]
    except (OSError, ValueError) as error:
        raise ValueError(f"cannot read the run in {run_dir}: {error}") from error
    rule = run["rule"]["name"]
    examples_path = ROOT / "rules" / rule / "examples.json"
    raw = examples_path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != run["rule"]["examples_sha256"]:
        raise ValueError(f"rules/{rule}/examples.json has changed since this run was made; "
                         "its trials cannot be scored against it")
    cases = json.loads(raw)["cases"]
    questions = _questions(rule)
    schema = run["tool"]["definition"]["inputSchema"]
    unordered = getattr(questions, "UNORDERED", ())

    seen = set()
    scored = []
    for trial in trials:
        key = (trial["case"], trial["arm"], trial["repeat"])
        if key in seen:
            raise ValueError(f"case {key[0]}, way of asking {key[1]}, repeat {key[2]} appears twice in trials.jsonl")
        seen.add(key)
        if not (isinstance(trial["case"], int) and 0 <= trial["case"] < len(cases)):
            raise ValueError(f"trial for case {trial['case']}, which the rule's examples do not have")
        case = cases[trial["case"]]
        scored.append(score_trial(trial, questions.facts(case), questions.expected(case), schema, unordered))
    order = {arm: number for number, arm in enumerate(ARMS)}
    scored.sort(key=lambda s: (s["case"], order.get(s["arm"], len(order)), s["repeat"]))

    settings = run["settings"]
    repeats = settings["repeats"]
    promised = {(case, arm, repeat) for case in run["rule"]["cases"] for arm in settings["arms"]
                for repeat in range(1, repeats + 1)}
    return {"rule": rule, "model": run["model"]["name"], "repeats": repeats,
            "complete": promised <= seen, "summary": summarise(scored), "trials": scored}


def write_scores(run_dir: Path, result: dict) -> None:
    text = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    (Path(run_dir) / "scores.json").write_text(text, encoding="utf-8")


def main(argv=None) -> int:
    argv = sys.argv[1:] if argv is None else list(argv)
    if len(argv) != 1 or argv[0] in ("-h", "--help"):
        print("usage: python3 evals/score.py RUN_DIR", file=sys.stderr)
        return 2
    try:
        result = score_run(Path(argv[0]))
    except ValueError as error:
        print(f"refused: {error}", file=sys.stderr)
        return 2
    write_scores(Path(argv[0]), result)
    if not result["complete"]:
        print("This run is incomplete: some trials it promised are missing.\n")
    print(table(result["summary"], result["repeats"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
