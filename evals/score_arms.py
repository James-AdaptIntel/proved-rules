#!/usr/bin/env python3
"""Score a run of the "same model, different tools" measurement (evals/arms.py). Nothing here
asks a model anything, and nothing is judged: an answer is compared with the reference answer
in evals/motor_book/reference.json and that is all.

    python3 evals/score_arms.py RUN_FOLDER

prints two tables and writes scores.json into the folder. The folder holds run.json, as
evals/arms.py --kit wrote it, and sessions.jsonl, one line for each session:

    {"arm": "B", "repeat": 1,
     "reply": "the model's whole reply to the second message",
     "stages": {"prepare": {"input_tokens": 0, "output_tokens": 0, "wall_seconds": 0.0},
                "answer":  {"input_tokens": 0, "output_tokens": 0, "wall_seconds": 0.0}},
     "tool_calls": [{"stage": "prepare", "tool": "sandbox"}],
     "error": null}

The prepare stage runs from sending the first message to the model's reply to it, and the
answer stage from sending the second message to the model's last reply. So that two people
record a session the same way:

    reply          the text of the model's last message in the answer stage
    input_tokens   the prompt tokens of every request made to the model in the stage, added
                   up as the provider counts them: a conversation sent again on each tool
                   round is counted each time, and tokens read from a cache count in full
    output_tokens  every token the model wrote in the stage, reasoning tokens included
    wall_seconds   from sending the stage's message to the end of the model's last reply to it
    tool_calls     one entry for each call the model made, in order; an entry may carry more
                   (the arguments, the result) and only `stage` and `tool` are read

A session that failed has "error" set to what went wrong and may leave `stages` out. It counts
as a session with no answers, and its costs are left out of the means.

What each answer is counted as:

    established      an answer was to be found, and the model's answer is the reference answer
    unsupported      the model gave an answer and it is not the reference answer: either it is
                     wrong, or nothing establishes one and the model gave one all the same
    gave_up          an answer was to be found and the model said "unknown"
    rightly_unknown  nothing establishes an answer and the model said "unknown"
    no_answer        the reply has no answer to the question that can be read
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms  # noqa: E402
from score import read_answer, same  # noqa: E402

OUTCOMES = ("established", "unsupported", "gave_up", "rightly_unknown", "no_answer")
NEAR = 0.01  # a wrong amount within this share of the reference amount is also counted as near
MEASURES = ("tool_calls", "input_tokens", "output_tokens", "wall_seconds")
MOST_TOKENS = 10 ** 12    # more than any session could use: a larger figure is a mistake in the file
MOST_SECONDS = 10 ** 8
MOST_REPEATS = 100


def _whole(value) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _number(value) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool) and value == value and abs(value) != float("inf")


def matches(question: dict, given) -> bool:
    """Whether `given` is the question's reference answer. The order of a list of ids is not a fact."""
    expected = question["answer"]
    if question["type"] == "ids":
        return (isinstance(given, list) and all(isinstance(item, str) for item in given)
                and sorted(given) == sorted(expected))
    return same(given, expected)


def near(question: dict, given) -> bool:
    """A wrong amount of money within 1% of the reference amount."""
    if question.get("unknown") or question["type"] != "pence" or not _number(given):
        return False
    expected = question["answer"]
    return expected != 0 and given != expected and abs(given - expected) <= NEAR * abs(expected)


def outcome(question: dict, answers) -> str:
    """What the model's answer to one question is counted as. `answers` is the object the
    reply ended with, or None. Anything but the text "unknown" is taken as an answer."""
    if not isinstance(answers, dict) or question["id"] not in answers:
        return "no_answer"
    given = answers[question["id"]]
    said_unknown = isinstance(given, str) and given == arms.UNKNOWN
    if question.get("unknown"):
        return "rightly_unknown" if said_unknown else "unsupported"
    if said_unknown:
        return "gave_up"
    return "established" if matches(question, given) else "unsupported"


def _tool_calls(session: dict, where: str) -> list[dict]:
    calls = session.get("tool_calls", [])
    if not isinstance(calls, list):
        raise ValueError(f"{where}: tool_calls must be a list")
    for call in calls:
        if not (isinstance(call, dict) and call.get("stage") in arms.STAGES and isinstance(call.get("tool"), str)):
            raise ValueError(f"{where}: every tool call needs a stage ({' or '.join(arms.STAGES)}) and a tool")
    return calls


def _stage_costs(session: dict, where: str) -> dict | None:
    """Each stage's cost, or None for a failed session that recorded none."""
    calls = _tool_calls(session, where)
    stages = session.get("stages")
    if stages is None and session.get("error"):
        return None
    if not isinstance(stages, dict):
        raise ValueError(f"{where}: no stages")
    out = {}
    for stage in arms.STAGES:
        cost = stages.get(stage)
        if not isinstance(cost, dict):
            raise ValueError(f"{where}: no figures for the {stage} stage")
        for field in ("input_tokens", "output_tokens"):
            if not (_whole(cost.get(field)) and 0 <= cost[field] <= MOST_TOKENS):
                raise ValueError(f"{where}: {stage} {field} must be a whole number from 0 to {MOST_TOKENS}")
        if not (_number(cost.get("wall_seconds")) and 0 <= cost["wall_seconds"] <= MOST_SECONDS):
            raise ValueError(f"{where}: {stage} wall_seconds must be a number from 0 to {MOST_SECONDS}")
        by_tool: dict[str, int] = {}
        for call in calls:
            if call["stage"] == stage:
                by_tool[call["tool"]] = by_tool.get(call["tool"], 0) + 1
        out[stage] = {"tool_calls": sum(by_tool.values()), "by_tool": dict(sorted(by_tool.items())),
                      "input_tokens": cost["input_tokens"], "output_tokens": cost["output_tokens"],
                      "wall_seconds": cost["wall_seconds"]}
    return out


def score_session(session: dict, questions: list[dict]) -> dict:
    """One line of sessions.jsonl, scored."""
    arm, repeat = session.get("arm"), session.get("repeat")
    if arm not in arms.ARMS or not _whole(repeat) or repeat < 1:
        raise ValueError(f"a session needs an arm ({', '.join(arms.ARMS)}) and a repeat of 1 or more, not {arm!r} and {repeat!r}")
    where = f"arm {arm}, repeat {repeat}"
    found = read_answer(session.get("reply"), ["answers"])
    answers = found["answers"] if found and isinstance(found["answers"], dict) else None
    each = {q["id"]: outcome(q, answers) for q in questions}
    counts = {name: sum(result == name for result in each.values()) for name in OUTCOMES}
    stages = _stage_costs(session, where)
    offered = arms.ARM_TOOLS[arm]
    return {
        "arm": arm, "repeat": repeat,
        "error": bool(session.get("error")),
        "readable": answers is not None,
        "outcomes": each,
        **counts,
        "near": sum(each[q["id"]] == "unsupported" and near(q, answers[q["id"]]) for q in questions),
        "stages": stages,
        # A tool the arm does not offer: the session was not run as the arm is defined.
        "calls_outside_arm": sum(call["tool"] not in offered for call in _tool_calls(session, where)),
    }


def summarise(scored: list[dict], questions: list[dict]) -> dict:
    """Counts for each arm (only arms present). Costs are the mean for one session, over the
    sessions that recorded their costs."""
    findable = sum(not q.get("unknown") for q in questions)
    out = {}
    for arm in arms.ARMS:
        sessions = [s for s in scored if s["arm"] == arm]
        if not sessions:
            continue
        n = len(sessions)
        costed = [s for s in sessions if s["stages"] is not None]
        cost = None
        if costed:
            cost = {stage: {m: round(sum(s["stages"][stage][m] for s in costed) / len(costed), 1) for m in MEASURES}
                    for stage in arms.STAGES}
            cost["both"] = {m: round(sum(s["stages"][stage][m] for s in costed for stage in arms.STAGES) / len(costed), 1)
                            for m in MEASURES}
        out[arm] = {
            "sessions": n,
            "to_find": findable * n,
            "not_to_be_found": (len(questions) - findable) * n,
            **{name: sum(s[name] for s in sessions) for name in OUTCOMES},
            "near": sum(s["near"] for s in sessions),
            "unreadable": sum(not s["readable"] for s in sessions),
            "errors": sum(s["error"] for s in sessions),
            "calls_outside_arm": sum(s["calls_outside_arm"] for s in sessions),
            "sessions_costed": len(costed),
            "mean_cost": cost,
        }
    return out


def _plain(number) -> str:
    return f"{number:,.1f}".removesuffix(".0")


def table(summary: dict) -> str:
    """The summary as two GitHub-markdown tables in one string."""
    lines = [
        "| Arm | Sessions | Established | Unsupported | of which within 1% | Said unknown, answer was there "
        "| Rightly unknown | No answer |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for arm in arms.ARMS:
        if arm in summary:
            s = summary[arm]
            lines.append(f"| {arms.LABELS[arm]} | {s['sessions']} | {s['established']} / {s['to_find']} "
                         f"| {s['unsupported']} | {s['near']} | {s['gave_up']} "
                         f"| {s['rightly_unknown']} / {s['not_to_be_found']} | {s['no_answer']} |")
    lines += [
        "",
        "| Arm | Stage | Tool calls | Tokens in | Tokens out | Wall seconds |",
        "|---|---|---:|---:|---:|---:|",
    ]
    names = {"prepare": "Preparing", "answer": "Answering", "both": "Both"}
    for arm in arms.ARMS:
        if arm in summary and summary[arm]["mean_cost"]:
            for stage, name in names.items():
                c = summary[arm]["mean_cost"][stage]
                lines.append(f"| {arms.LABELS[arm]} | {name} | {_plain(c['tool_calls'])} | {_plain(c['input_tokens'])} "
                             f"| {_plain(c['output_tokens'])} | {_plain(c['wall_seconds'])} |")
    failed = sum(summary[arm]["errors"] for arm in summary)
    if failed:
        lines += ["", f"{failed} sessions failed. They count as sessions with no answers; "
                      "one that recorded no costs is left out of the costs."]
    outside = sum(summary[arm]["calls_outside_arm"] for arm in summary)
    if outside:
        lines += ["", f"{outside} tool calls were to a tool the session's arm does not offer: "
                      "those sessions were not run as the arm is defined."]
    return "\n".join(lines)


def score_run(run_dir: Path) -> dict:
    """Score a run folder: run.json and sessions.jsonl, against the reference answers."""
    run_dir = Path(run_dir)
    try:
        run = json.loads((run_dir / "run.json").read_text(encoding="utf-8"))
        lines = (run_dir / "sessions.jsonl").read_text(encoding="utf-8").splitlines()
        sessions = [json.loads(line) for line in lines if line.strip()]
    except (OSError, ValueError) as error:
        raise ValueError(f"cannot read the run in {run_dir}: {error}") from error
    try:
        if run["study"] != arms.STUDY:
            raise ValueError(f"this is a run of {run['study']}, not of {arms.STUDY}")
        model, settings, recorded = run["model"]["name"], run["settings"], run["reference_sha256"]
        run_arms, repeats = settings["arms"], settings["repeats"]
        if not (isinstance(run_arms, list) and run_arms and all(arm in arms.ARMS for arm in run_arms)):
            raise ValueError(f"run.json: settings.arms must be a list from {', '.join(arms.ARMS)}")
        if not (_whole(repeats) and 1 <= repeats <= MOST_REPEATS):
            raise ValueError(f"run.json: settings.repeats must be a whole number from 1 to {MOST_REPEATS}")
        promised = {(arm, repeat) for arm in run_arms for repeat in range(1, repeats + 1)}
        sent = {"prepare_sha256": run["prepare_sha256"], "ask_sha256": run["ask_sha256"]}
    except (KeyError, TypeError) as error:
        raise ValueError(f"run.json in {run_dir} is not as evals/arms.py --kit wrote it: missing {error}") from error
    raw = arms.REFERENCE_PATH.read_bytes()
    if hashlib.sha256(raw).hexdigest() != recorded:
        raise ValueError("evals/motor_book/reference.json has changed since this run was made; "
                         "its sessions cannot be scored against it")
    questions = json.loads(raw)["questions"]

    seen = set()
    scored = []
    for session in sessions:
        if not isinstance(session, dict):
            raise ValueError("every line of sessions.jsonl must be a JSON object")
        result = score_session(session, questions)
        key = (result["arm"], result["repeat"])
        if key in seen:
            raise ValueError(f"arm {key[0]}, repeat {key[1]} appears twice in sessions.jsonl")
        if key not in promised:
            raise ValueError(f"arm {key[0]}, repeat {key[1]} is in sessions.jsonl, but run.json promises "
                             f"arms {', '.join(run_arms)} and repeats 1 to {repeats}")
        seen.add(key)
        scored.append(result)
    scored.sort(key=lambda s: (arms.ARMS.index(s["arm"]), s["repeat"]))
    # The answers do not depend on the messages, so a change to them is said and not refused.
    loaded = arms.load()
    now = {"prepare_sha256": arms.sha256(arms.prepare_message(loaded)),
           "ask_sha256": arms.sha256(arms.ask_message(loaded["reference"]))}
    return {"study": arms.STUDY, "model": model, "repeats": repeats,
            "complete": promised <= seen, "messages_as_sent": sent == now,
            "summary": summarise(scored, questions), "sessions": scored}


def write_scores(run_dir: Path, result: dict) -> None:
    text = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    (Path(run_dir) / "scores.json").write_text(text, encoding="utf-8")


def main(argv=None) -> int:
    argv = sys.argv[1:] if argv is None else list(argv)
    if len(argv) != 1 or argv[0] in ("-h", "--help"):
        print("usage: python3 evals/score_arms.py RUN_DIR", file=sys.stderr)
        return 2
    try:
        result = score_run(Path(argv[0]))
    except ValueError as error:
        print(f"refused: {error}", file=sys.stderr)
        return 2
    write_scores(Path(argv[0]), result)
    if not result["complete"]:
        print("This run is incomplete: some sessions it promised are missing.\n")
    if not result["messages_as_sent"]:
        print("The messages evals/arms.py writes today are not the ones this run was sent: "
              "the rule's page or the instructions have changed since.\n")
    print(table(result["summary"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
