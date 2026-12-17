#!/usr/bin/env python3
"""Ask a language model the worked examples of a rule, three ways, and score the answers.

    python3 evals/run.py --model NAME [--rule cdpa_duration] [--host http://127.0.0.1:11434]
                         [--num-ctx 8192] [--repeats 3] [--cases N] [--sources DIR]
                         [--out DIR] [--resume] [--timeout 900]
    python3 evals/run.py --questions [--rule cdpa_duration]

The three ways ("arms"): alone (the question only), source (the published text of the
rule's sources, then the question) and tool (the question, with the rule offered as a tool
through node mcp/server.mjs). Each case is asked --repeats times per arm, each a fresh
conversation. The model runner is Ollama, over its own HTTP API. Nothing is downloaded: the
model must already be installed (ollama pull NAME).

Exit 0 when the run finished, 1 when the runner went away mid-run (rerun with --resume),
2 when the run could not start.
"""

from __future__ import annotations

import argparse
import copy
import datetime
import hashlib
import importlib
import json
import os
import platform
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
for _path in (str(HERE), str(ROOT)):
    if _path not in sys.path:
        sys.path.insert(0, _path)

import score  # noqa: E402

ARMS = ("alone", "source", "tool")
MAX_TOOL_ROUNDS = 5
DEFAULT_HOST = "http://127.0.0.1:11434"

SOURCE_INTRO = ("Below is the published text of the legislation this question turns on, as it "
                "stands on its publisher's site. The question follows it.\n\n")
SOURCE_OUTRO = "\n\nThat is the end of the published text. Now the question.\n\n"


class Refused(Exception):
    """The run cannot start (or cannot resume). The message says why; the exit is 2."""


class RunnerDown(Exception):
    """The model runner cannot be reached at all."""


class TrialError(Exception):
    """One trial got no usable reply; the message is recorded and the run goes on."""


def now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def sha256(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


# ---------------------------------------------------------------- the model runner (Ollama)

class Ollama:
    def __init__(self, host: str, timeout: float) -> None:
        self.host = host.rstrip("/")
        self.timeout = timeout
        self.model = None

    def call(self, path: str, body: dict | None = None):
        data = None if body is None else json.dumps(body).encode("utf-8")
        request = urllib.request.Request(
            self.host + path, data=data, method="GET" if body is None else "POST",
            headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(request, timeout=self.timeout) as response:
                raw = response.read()
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", "replace")[:300]
            raise TrialError(f"HTTP {error.code} from {path}: {detail}") from None
        except urllib.error.URLError as error:
            if isinstance(error.reason, TimeoutError):
                raise TrialError(f"timed out after {self.timeout} seconds") from None
            raise RunnerDown(str(error.reason)) from None
        except TimeoutError:
            raise TrialError(f"timed out after {self.timeout} seconds") from None
        except (OSError, ValueError) as error:  # reset, closed early, malformed status line
            raise RunnerDown(str(error)) from None
        try:
            return json.loads(raw)
        except ValueError:
            raise TrialError(f"{path} did not answer with JSON") from None


def preflight(runner: Ollama, model: str) -> tuple[dict, dict, dict]:
    """The runner's version, the model's /api/tags entry and its /api/show answer."""
    host = runner.host
    try:
        version = runner.call("/api/version")
        tags = runner.call("/api/tags")
    except RunnerDown:
        raise Refused(f"no model runner answered at {host}; start Ollama, or pass --host") from None
    except TrialError as error:
        raise Refused(f"the model runner at {host} gave an unusable answer: {error}") from None
    installed = f"ollama pull {model}"
    names = {model, model + ":latest"}
    models = tags.get("models") if isinstance(tags, dict) else None
    entry = next((m for m in models or [] if isinstance(m, dict) and (m.get("name") in names or m.get("model") in names)), None)
    if entry is None:
        raise Refused(f"the model {model} is not installed at {host}; install it with `{installed}` "
                      "(this harness never downloads a model)")
    try:
        shown = runner.call("/api/show", {"model": model})
    except TrialError as error:
        if str(error).startswith("HTTP 404"):
            raise Refused(f"the model {model} is not installed at {host}; install it with `{installed}`") from None
        raise Refused(f"the model runner would not describe {model}: {error}") from None
    except RunnerDown:
        raise Refused(f"no model runner answered at {host}; start Ollama, or pass --host") from None
    capabilities = shown.get("capabilities") if isinstance(shown, dict) else None
    if capabilities is not None and "tools" not in capabilities:
        raise Refused(f"the model {model} cannot be offered a tool (its capabilities are {capabilities}), "
                      "so the third way of asking cannot be run")
    return version, entry, shown


# ---------------------------------------------------------------- the tool server (MCP over stdio)

class NodeMissing(Exception):
    pass


class ToolServer:
    """node mcp/server.mjs, spoken to one JSON object per line."""

    def __init__(self, rule: str) -> None:
        self.rule = rule
        self.next_id = 0
        try:
            self.process = subprocess.Popen(
                ["node", "mcp/server.mjs"], cwd=ROOT, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL, text=True, encoding="utf-8")
        except FileNotFoundError:
            raise NodeMissing("node is not installed (or not on PATH), and the third way of asking needs it") from None
        try:
            result = self.request("initialize", {
                "protocolVersion": "2025-11-25", "capabilities": {},
                "clientInfo": {"name": "proved-rules-evals", "version": "0"}})["result"]
            self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
            tools = self.request("tools/list")["result"]["tools"]
        except Exception:
            self.close()
            raise
        self.server_info = result.get("serverInfo")
        self.protocol_version = result.get("protocolVersion")
        self.instructions = result.get("instructions")
        found = [tool for tool in tools if tool.get("name") == rule]
        if not found:
            self.close()
            raise Refused(f"the tool server offers no tool named {rule}")
        self.tool = found[0]

    def send(self, message: dict) -> None:
        self.process.stdin.write(json.dumps(message) + "\n")
        self.process.stdin.flush()

    def request(self, method: str, params: dict | None = None) -> dict:
        """Send a request, return the reply object whole (result or error)."""
        return self.exchange(method, params)[1]

    def exchange(self, method: str, params: dict | None = None) -> tuple[dict, dict]:
        """Like request, but returns (the object sent, the object received)."""
        self.next_id += 1
        message = {"jsonrpc": "2.0", "id": self.next_id, "method": method}
        if params is not None:
            message["params"] = params
        self.send(message)
        return message, self.read(self.next_id)

    def read(self, wanted: int) -> dict:
        while True:
            line = self.process.stdout.readline()
            if line == "":
                raise RuntimeError("the tool server stopped answering")
            reply = json.loads(line)
            if reply.get("id") == wanted:
                return reply

    def close(self) -> None:
        try:
            self.process.stdin.close()
        except OSError:
            pass
        try:
            self.process.wait(timeout=10)
        except subprocess.TimeoutExpired:
            self.process.kill()
            self.process.wait()
        self.process.stdout.close()


# ---------------------------------------------------------------- the published sources

def load_sources(rule_dir: Path, sources_dir: Path | None = None) -> tuple[str, list[dict]]:
    """The block of source text given to the model, and one record per source.

    Each source is read from `sources_dir` if given, else fetched. Its text must hash to what
    sources.json recorded, or the published source has changed since the rule was checked."""
    import check_quotations as cq

    sources = json.loads((rule_dir / "sources.json").read_text(encoding="utf-8"))["sources"]
    rule = json.loads((rule_dir / "rule.json").read_text(encoding="utf-8"))
    titles = {s.get("url"): s.get("title") for s in rule.get("sources", []) if isinstance(s, dict)}
    for entry in sources:
        if entry.get("hash_of") != "text" or Path(entry["file"]).suffix.lower() not in (".html", ".htm"):
            raise Refused(f"this harness cannot yet give a model this kind of source: {entry['url']} "
                          f"({entry['file']}, hashed as {entry.get('hash_of')})")
    with tempfile.TemporaryDirectory(prefix="evals-sources-") as scratch:
        if sources_dir is not None:
            folder = Path(sources_dir)
        else:
            folder = Path(scratch)
            failures = cq.fetch(sources, folder)
            if failures:
                entry, why, _gone = failures[0]
                raise Refused(f"could not fetch {entry['url']}: {why}; save the pages yourself "
                              "(python3 check_quotations.py does this) and pass --sources DIR")
        texts = []
        for entry in sources:
            path = folder / entry["file"]
            if not path.is_file():
                raise Refused(f"{entry['file']} is not in {folder}")
            text = cq.undated(cq.normalise(cq.content_text(path.read_bytes())))
            if sha256(text) != entry["sha256"]:
                raise Refused(f"the published text of {entry['url']} has changed since the rule was checked; "
                              f"run python3 check_quotations.py rules/{rule_dir.name} and read what it says")
            texts.append(text)
    parts, records = [], []
    for number, (entry, text) in enumerate(zip(sources, texts), start=1):
        title = titles.get(entry["url"]) or entry["url"]
        parts.append(f"===== SOURCE {number} of {len(sources)}: {title} ({entry['url']}) =====\n"
                     f"{text}\n===== END OF SOURCE {number} =====")
        records.append({"file": entry["file"], "url": entry["url"], "title": title,
                        "sha256": entry["sha256"], "characters": len(text)})
    return "\n\n".join(parts), records


# ---------------------------------------------------------------- asking one trial

def arm_messages(arm: str, question: str, block: str, instructions: str | None) -> list[dict]:
    if arm == "alone":
        return [{"role": "user", "content": question}]
    if arm == "source":
        return [{"role": "user", "content": SOURCE_INTRO + block + SOURCE_OUTRO + question}]
    return [{"role": "system", "content": instructions or ""}, {"role": "user", "content": question}]


def tool_text(reply: dict) -> str:
    """What the model is shown of the tool server's reply."""
    if isinstance(reply.get("result"), dict):
        content = reply["result"].get("content")
        first = content[0] if isinstance(content, list) and content else {}
        text = first.get("text") if isinstance(first, dict) else None
        return text if isinstance(text, str) else ""
    error = reply.get("error")
    return "Error: " + str(error.get("message") if isinstance(error, dict) else error)


def ask_trial(runner: Ollama, server: ToolServer | None, tool: dict | None, arm: str, messages: list[dict],
              seed: int, num_ctx: int) -> dict:
    """One fresh conversation. Returns messages, responses, tool_calls, reply, stopped, error.
    A runner that cannot be reached at all raises RunnerDown, and nothing is recorded."""
    messages = copy.deepcopy(messages)
    responses, tool_calls, stopped, error = [], [], None, None
    for round_number in range(MAX_TOOL_ROUNDS + 1):
        body = {"model": runner.model, "messages": messages, "stream": False,
                "options": {"seed": seed, "num_ctx": num_ctx}}
        if arm == "tool":
            body["tools"] = [{"type": "function", "function": {
                "name": tool["name"], "description": tool["description"], "parameters": tool["inputSchema"]}}]
        try:
            response = runner.call("/api/chat", body)
            message = response["message"]
            if not isinstance(message, dict):
                raise KeyError("message")
        except TrialError as problem:
            error = str(problem)
            break
        except (KeyError, TypeError):
            error = "the reply had no message"
            break
        responses.append(response)
        messages.append(message)
        calls = message.get("tool_calls") or []
        if arm != "tool" or not calls:
            break
        if round_number == MAX_TOOL_ROUNDS:
            stopped = "tool_round_limit"
            break
        for call in calls:
            function = call.get("function") if isinstance(call, dict) else None
            function = function if isinstance(function, dict) else {}
            name, arguments = function.get("name"), function.get("arguments")
            sent, reply = server.exchange("tools/call", {"name": name, "arguments": arguments})
            messages.append({"role": "tool", "tool_name": name, "content": tool_text(reply)})
            tool_calls.append({"name": name, "arguments": arguments, "request": sent, "response": reply})
    reply_text = None
    if error is None:
        assistants = [m for m in messages if m.get("role") == "assistant"]
        content = assistants[-1].get("content") if assistants else ""
        reply_text = content if isinstance(content, str) else ""
    return {"messages": messages, "responses": responses, "tool_calls": tool_calls,
            "reply": reply_text, "stopped": stopped, "error": error}


# ---------------------------------------------------------------- the run folder

def model_slug(name: str) -> str:
    return re.sub(r"[^A-Za-z0-9._-]", "-", name)


def default_out(rule: str, model: str) -> Path:
    today = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")
    return HERE / "runs" / f"{today}-{rule}-{model_slug(model)}"


def git(*args: str) -> str | None:
    try:
        done = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.SubprocessError):
        return None
    return done.stdout.strip() if done.returncode == 0 else None


def machine_facts() -> dict:
    cpu = platform.processor()
    if sys.platform == "darwin":
        try:
            cpu = subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string"], capture_output=True,
                                 text=True, timeout=10).stdout.strip() or cpu
        except (OSError, subprocess.SubprocessError):
            pass
    try:
        memory = os.sysconf("SC_PHYS_PAGES") * os.sysconf("SC_PAGE_SIZE")
    except (ValueError, OSError, AttributeError):
        memory = None
    try:
        node = subprocess.run(["node", "--version"], capture_output=True, text=True, timeout=10).stdout.strip() or None
    except (OSError, subprocess.SubprocessError):
        node = None
    return {"platform": platform.platform(), "machine": platform.machine(), "cpu": cpu,
            "memory_bytes": memory, "python": platform.python_version(), "node": node}


def write_json(path: Path, value) -> None:
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def read_trials(path: Path) -> list[dict]:
    """The trials already recorded. A last line cut short by a killed run is dropped."""
    if not path.exists():
        return []
    lines = path.read_text(encoding="utf-8").split("\n")
    trials, good = [], []
    for number, line in enumerate(lines):
        if not line.strip():
            continue
        try:
            trials.append(json.loads(line))
            good.append(line)
        except ValueError:
            if any(rest.strip() for rest in lines[number + 1:]):
                raise Refused(f"{path} has a line that is not JSON (line {number + 1})") from None
            path.write_text("".join(g + "\n" for g in good), encoding="utf-8")
    return trials


def append_trial(path: Path, trial: dict) -> None:
    with open(path, "a", encoding="utf-8") as handle:
        handle.write(json.dumps(trial, ensure_ascii=False) + "\n")
        handle.flush()
        os.fsync(handle.fileno())


def scalars(info) -> dict:
    return {key: value for key, value in (info or {}).items()
            if value is None or isinstance(value, (str, int, float, bool))}


def settings_for(args) -> dict:
    return {"arms": list(ARMS), "repeats": args.repeats, "seeds": list(range(1, args.repeats + 1)),
            "options": {"num_ctx": args.num_ctx},
            "sampling": "the model's own defaults as shipped (see model.parameters); nothing else is set",
            "web_access": False, "max_tool_rounds": MAX_TOOL_ROUNDS, "timeout_seconds": args.timeout}


def check_resume(old: dict, new: dict) -> None:
    pairs = [("model", old["model"]["name"], new["model"]["name"]),
             ("model digest", old["model"]["digest"], new["model"]["digest"]),
             ("rule", old["rule"]["name"], new["rule"]["name"]),
             ("settings", old["settings"], new["settings"]),
             ("examples.json hash", old["rule"]["examples_sha256"], new["rule"]["examples_sha256"]),
             ("cases asked", old["rule"]["cases"], new["rule"]["cases"]),
             ("source text", old["source_text_sha256"], new["source_text_sha256"])]
    for what, before, after in pairs:
        if before != after:
            raise Refused(f"cannot resume: the {what} differs from the run in that folder ({before!r} there, {after!r} now)")


def recorded_command(argv: list[str]) -> list[str]:
    """The command as it is kept in run.json. A run folder is published, so the folders named
    on the command line, which can hold a person's user name, are left out."""
    kept, skip = ["evals/run.py"], False
    for word in argv:
        if skip:
            kept.append("DIR")
            skip = False
        elif word in ("--sources", "--out"):
            kept.append(word)
            skip = True
        elif word.startswith(("--sources=", "--out=")):
            kept.append(word.split("=", 1)[0] + "=DIR")
        else:
            kept.append(word)
    return kept


def questions_module(rule: str):
    try:
        return importlib.import_module(f"questions.{rule}")
    except ModuleNotFoundError:
        raise Refused(f"no question template for rule {rule}: evals/questions/{rule}.py") from None


# ---------------------------------------------------------------- main

def parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="Ask a model a rule's worked examples, three ways, and score them.")
    p.add_argument("--model", help="the Ollama model name, as `ollama list` shows it")
    p.add_argument("--rule", default="cdpa_duration")
    p.add_argument("--host", default=DEFAULT_HOST)
    p.add_argument("--num-ctx", type=int, default=8192)
    p.add_argument("--repeats", type=int, default=3)
    p.add_argument("--cases", type=int, help="ask only the first N cases")
    p.add_argument("--sources", type=Path, help="a folder already holding the source pages")
    p.add_argument("--out", type=Path)
    p.add_argument("--resume", action="store_true")
    p.add_argument("--timeout", type=float, default=900)
    p.add_argument("--questions", action="store_true", help="print each question as the model sees it, and stop")
    return p


def main(argv=None) -> int:
    argv = sys.argv[1:] if argv is None else list(argv)
    args = parser().parse_args(argv)
    try:
        return _main(args, argv)
    except Refused as why:
        print(f"refused: {why}", file=sys.stderr)
        return 2


def _main(args, argv: list[str]) -> int:
    rule = args.rule
    rule_dir = ROOT / "rules" / rule
    if not (rule_dir / "examples.json").is_file():
        raise Refused(f"no rule {rule}: rules/{rule}/examples.json does not exist")
    questions = questions_module(rule)
    examples_raw = (rule_dir / "examples.json").read_bytes()
    cases = json.loads(examples_raw)["cases"]
    if args.cases is not None:
        if args.cases < 1:
            raise Refused("--cases must be at least 1")
        cases = cases[:args.cases]
    try:
        asked = [questions.question(case) for case in cases]
    except ValueError as why:
        raise Refused(str(why)) from None

    if args.questions:
        for number, text in enumerate(asked):
            print(f"## Case {number}\n\n{text}\n")
        return 0

    if not args.model:
        raise Refused("--model NAME is required")
    if args.repeats < 1 or args.num_ctx < 1:
        raise Refused("--repeats and --num-ctx must be at least 1")
    out = args.out or default_out(rule, args.model)
    if out.exists() and not args.resume:
        raise Refused(f"{out} already exists; pass --resume to finish that run, or choose another --out")
    if args.resume and not (out / "run.json").is_file():
        raise Refused(f"--resume needs {out / 'run.json'}, and it is not there")

    runner = Ollama(args.host, args.timeout)
    runner.model = args.model
    version, entry, shown = preflight(runner, args.model)

    try:
        server = ToolServer(rule)
    except NodeMissing as why:
        raise Refused(str(why)) from None
    try:
        return _run(args, argv, out, runner, version, entry, shown, server, cases, asked, examples_raw, questions)
    finally:
        server.close()


def _run(args, argv, out, runner, version, entry, shown, server, cases, asked, examples_raw, questions) -> int:
    rule = args.rule
    rule_dir = ROOT / "rules" / rule
    block, source_records = load_sources(rule_dir, args.sources)
    marker = f"[the published text: source_text.txt in this folder, sha256 {sha256(block)}]"

    run = {
        "harness": {"commit": git("rev-parse", "HEAD"),
                    "uncommitted_changes": bool(git("status", "--porcelain")),
                    "command": recorded_command(argv)},
        "started": now(), "finished": None, "resumed": [],
        "machine": machine_facts(),
        "runner": {"name": "ollama", "version": version.get("version") if isinstance(version, dict) else None,
                   "host": args.host},
        "model": {"name": args.model, "digest": entry.get("digest"), "size_bytes": entry.get("size"),
                  "modified_at": entry.get("modified_at"), "details": shown.get("details") or entry.get("details"),
                  "parameters": shown.get("parameters") or None, "template": shown.get("template") or None,
                  "capabilities": shown.get("capabilities"), "model_info": scalars(shown.get("model_info"))},
        "settings": settings_for(args),
        "rule": {"name": rule, "examples_sha256": hashlib.sha256(examples_raw).hexdigest(),
                 "question_template_sha256": hashlib.sha256((HERE / "questions" / f"{rule}.py").read_bytes()).hexdigest(),
                 "cases": list(range(len(cases)))},
        "sources": source_records, "source_text_sha256": sha256(block),
        "tool": {"server": server.server_info, "protocol_version": server.protocol_version,
                 "instructions": server.instructions, "definition": server.tool},
    }
    trials_path = out / "trials.jsonl"
    if args.resume:
        old = json.loads((out / "run.json").read_text(encoding="utf-8"))
        check_resume(old, run)
        run = old
        run["finished"] = None
        run["resumed"].append(now())
    else:
        out.mkdir(parents=True)
    (out / "source_text.txt").write_text(block, encoding="utf-8")
    write_json(out / "run.json", run)

    done = {(t["case"], t["arm"], t["repeat"]) for t in read_trials(trials_path)}
    schema = server.tool["inputSchema"]
    unordered = getattr(questions, "UNORDERED", ())
    for arm in ARMS:
        for number, case in enumerate(cases):
            for repeat in range(1, args.repeats + 1):
                if (number, arm, repeat) in done:
                    continue
                messages = arm_messages(arm, asked[number], block, server.instructions)
                started, clock = now(), time.monotonic()
                try:
                    result = ask_trial(runner, server, server.tool, arm, messages, repeat, args.num_ctx)
                except RunnerDown as why:
                    print(f"\nthe model runner at {args.host} went away ({why}); nothing was recorded for "
                          f"{arm} case {number} repeat {repeat}. Start it again and rerun the same command "
                          "with --resume.", file=sys.stderr)
                    return 1
                seconds = round(time.monotonic() - clock, 3)
                stored = copy.deepcopy(result["messages"])
                if arm == "source":
                    for message in stored:
                        if message.get("role") == "user":
                            message["content"] = message["content"].replace(block, marker)
                trial = {"rule": rule, "case": number, "case_name": case.get("name"), "arm": arm,
                         "repeat": repeat, "seed": repeat, "started": started, "seconds": seconds,
                         "prompt_sha256": sha256(next(m["content"] for m in messages if m["role"] == "user")),
                         "messages": stored, "responses": result["responses"],
                         "tool_calls": result["tool_calls"], "reply": result["reply"],
                         "stopped": result["stopped"], "error": result["error"]}
                append_trial(trials_path, trial)
                verdict = score.score_trial(trial, questions.facts(case), questions.expected(case), schema, unordered)
                label = ("error: " + trial["error"]) if trial["error"] else (
                    "right" if verdict["right"] else ("wrong" if verdict["readable"] else "unreadable"))
                print(f"{arm} case {number} repeat {repeat}: {seconds:.1f}s, {label}", file=sys.stderr)

    run["finished"] = now()
    write_json(out / "run.json", run)
    result = score.score_run(out)
    score.write_scores(out, result)
    if not result["complete"]:
        print("This run is incomplete: some trials it promised are missing.\n")
    print(score.table(result["summary"], result["repeats"]))
    filled = sum(
        any(isinstance(r.get("prompt_eval_count"), int) and isinstance(r.get("eval_count"), int)
            and r["prompt_eval_count"] + r["eval_count"] >= args.num_ctx for r in t.get("responses", []))
        for t in read_trials(trials_path))
    if filled:
        print(f"\nWarning: {filled} trial(s) filled the context window ({args.num_ctx} tokens), so the runner "
              "may have cut the prompt short, which is not a fair asking. Rerun with a larger --num-ctx.",
              file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
