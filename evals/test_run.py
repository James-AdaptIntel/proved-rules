"""Tests for evals/run.py, against a stub of Ollama's HTTP API. No model, no network.

StubOllama and perfect are written to be imported by a dry run of every case:

    from test_run import StubOllama, perfect
"""

from __future__ import annotations

import contextlib
import hashlib
import http.server
import io
import json
import shutil
import sys
import tempfile
import threading
import time
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
for _path in (str(HERE), str(ROOT)):
    if _path not in sys.path:
        sys.path.insert(0, _path)

import run  # noqa: E402
from questions import cdpa_duration as q  # noqa: E402

CASES = json.loads((ROOT / "rules" / "cdpa_duration" / "examples.json").read_text(encoding="utf-8"))["cases"]
HAVE_NODE = shutil.which("node") is not None

BLOCK = ("===== SOURCE 1 of 1: A made-up source (https://example.test/a) =====\n"
         "Some made-up words.\n===== END OF SOURCE 1 =====")
SOURCES = [{"file": "a.html", "url": "https://example.test/a", "title": "A made-up source",
            "sha256": "0" * 64, "characters": 19}]
DIGEST = "sha256:" + "ab" * 32


def sha(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def chat_reply(content="", tool_calls=None, prompt=100, generated=20) -> dict:
    """A /api/chat answer, shaped as Ollama's is."""
    message = {"role": "assistant", "content": content}
    if tool_calls:
        message["tool_calls"] = tool_calls
    return {"model": "stub-model", "created_at": "2026-12-15T20:00:00Z", "message": message, "done": True,
            "done_reason": "stop", "total_duration": 1, "prompt_eval_count": prompt, "eval_count": generated}


def tool_call(arguments, name="cdpa_duration") -> list:
    return [{"function": {"name": name, "arguments": arguments}}]


def case_of(body: dict) -> dict:
    """The case whose question is in the last user message of a chat body."""
    content = [m for m in body["messages"] if m["role"] == "user"][-1]["content"]
    for case in CASES:
        if q.question(case) in content:
            return case
    raise AssertionError("no case's question is in the last user message")


def perfect(examples=None):
    """A behaviour for the stub that answers every case correctly, and uses the tool when it
    is offered. `examples` is the list of cases (default: the rule's own)."""
    cases = CASES if examples is None else examples

    def find(body):
        content = [m for m in body["messages"] if m["role"] == "user"][-1]["content"]
        for case in cases:
            if q.question(case) in content:
                return case
        raise AssertionError("no case's question is in the last user message")

    def handler(body):
        case = find(body)
        expected = q.expected(case)
        if "tools" not in body:
            return chat_reply("Working it out.\n" + json.dumps(expected))
        if body["messages"][-1]["role"] != "tool":
            return chat_reply("", tool_call(q.facts(case)))
        answer = json.loads(body["messages"][-1]["content"])["answer"]
        return chat_reply("The tool says so.\n" + json.dumps({"expires_end_of": answer["expires_end_of"]}))

    return handler


class StubOllama:
    """Ollama's four endpoints on 127.0.0.1, in a thread. Chat answers come from `handler(body)`,
    which returns a dict (200) or (status, text). Every request is kept in `requests`."""

    def __init__(self, handler=None, model="stub-model", capabilities=("completion", "tools"), installed=True):
        self.handler = handler
        self.model = model
        self.capabilities = list(capabilities) if capabilities is not None else None
        self.installed = installed
        self.requests: list[tuple[str, str, object]] = []
        self.entry = {"name": model + ":latest", "model": model + ":latest", "modified_at": "2026-12-01T10:00:00Z",
                      "size": 4_920_000_000, "digest": DIGEST,
                      "details": {"format": "gguf", "family": "llama", "parameter_size": "8.0B",
                                  "quantization_level": "Q4_K_M"}}
        self.shown = {"parameters": "temperature 0.6\ntop_p 0.9", "template": "{{ .Prompt }}",
                      "details": self.entry["details"],
                      "model_info": {"general.architecture": "llama", "general.parameter_count": 8030261248,
                                     "tokenizer.ggml.tokens": ["a", "b"]},
                      "capabilities": self.capabilities}
        if capabilities is None:
            del self.shown["capabilities"]
        stub = self

        class Handler(http.server.BaseHTTPRequestHandler):
            def log_message(self, *args):
                pass

            def send(self, status, payload):
                data = payload.encode("utf-8") if isinstance(payload, str) else json.dumps(payload).encode("utf-8")
                self.send_response(status)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)

            def do_GET(self):
                stub.requests.append(("GET", self.path, None))
                if self.path == "/api/version":
                    self.send(200, {"version": "0.0.0-stub"})
                elif self.path == "/api/tags":
                    self.send(200, {"models": [stub.entry] if stub.installed else []})
                else:
                    self.send(404, {"error": "not found"})

            def do_POST(self):
                body = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"null")
                stub.requests.append(("POST", self.path, body))
                if self.path == "/api/show":
                    if stub.installed and body.get("model") in (stub.model, stub.model + ":latest"):
                        self.send(200, stub.shown)
                    else:
                        self.send(404, {"error": "model not found"})
                elif self.path == "/api/chat":
                    try:
                        answer = stub.handler(body)
                    except Exception as error:  # a test's own mistake: make it loud
                        answer = (500, f"stub handler failed: {error!r}")
                    if isinstance(answer, tuple):
                        self.send(*answer)
                    else:
                        self.send(200, answer)
                else:
                    self.send(404, {"error": "not found"})

        self.server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        self.url = f"http://127.0.0.1:{self.server.server_address[1]}"
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.stopped = False

    @property
    def chat_bodies(self) -> list[dict]:
        return [body for method, path, body in self.requests if path == "/api/chat"]

    def __enter__(self):
        self.thread.start()
        return self

    def stop(self):
        if not self.stopped:
            self.stopped = True
            self.server.shutdown()
            self.server.server_close()

    def __exit__(self, *exc):
        self.stop()


def go(argv, loader=True):
    """run.main with output captured: (exit code, stdout, stderr)."""
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        if loader:
            with mock.patch.object(run, "load_sources", return_value=(BLOCK, SOURCES)):
                code = run.main(argv)
        else:
            code = run.main(argv)
    return code, out.getvalue(), err.getvalue()


def read_trials(folder: Path) -> list[dict]:
    return [json.loads(line) for line in (folder / "trials.jsonl").read_text(encoding="utf-8").splitlines()]


class RunTestCase(unittest.TestCase):
    def folder(self) -> Path:
        base = Path(tempfile.mkdtemp(prefix="evals-run-"))
        self.addCleanup(shutil.rmtree, base, True)
        return base / "run"

    def argv(self, stub, out, *extra, cases="2", repeats="2"):
        return ["--model", "stub-model", "--host", stub.url, "--cases", cases, "--repeats", repeats,
                "--out", str(out), *extra]


@unittest.skipUnless(HAVE_NODE, "node is not installed")
class EndToEndTests(RunTestCase):
    @classmethod
    def setUpClass(cls):
        cls.out = Path(tempfile.mkdtemp(prefix="evals-run-")) / "run"
        cls.stub = StubOllama(perfect())
        with cls.stub:
            cls.code, cls.stdout, cls.stderr = go(["--model", "stub-model", "--host", cls.stub.url, "--cases", "2",
                                                   "--repeats", "2", "--out", str(cls.out)])
        cls.trials = read_trials(cls.out)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.out.parent, True)

    def test_exit_and_output(self):
        self.assertEqual(self.code, 0, self.stderr)
        self.assertIn("| Way of asking |", self.stdout)
        self.assertIn("alone case 0 repeat 1:", self.stderr)
        self.assertIn("right", self.stderr)

    def test_twelve_trials_in_the_promised_order(self):
        wanted = [(arm, case, repeat) for arm in run.ARMS for case in (0, 1) for repeat in (1, 2)]
        self.assertEqual([(t["arm"], t["case"], t["repeat"]) for t in self.trials], wanted)
        self.assertEqual([t["seed"] for t in self.trials], [1, 2] * 6)
        for t in self.trials:
            self.assertEqual(t["case_name"], CASES[t["case"]]["name"])
            self.assertEqual(t["rule"], "cdpa_duration")
            self.assertIsNone(t["error"])
            self.assertIsNone(t["stopped"])
            self.assertTrue(t["started"].endswith("Z"))

    def test_the_tool_arm_called_the_real_rule(self):
        for t in self.trials:
            if t["arm"] != "tool":
                self.assertEqual(t["tool_calls"], [])
                continue
            self.assertEqual(len(t["tool_calls"]), 1)
            call = t["tool_calls"][0]
            self.assertEqual(call["name"], "cdpa_duration")
            self.assertEqual(call["request"]["method"], "tools/call")
            answer = call["response"]["result"]["structuredContent"]["answer"]
            self.assertEqual(answer, q.expected(CASES[t["case"]]))
            tool_message = [m for m in t["messages"] if m["role"] == "tool"][0]
            self.assertEqual(tool_message["tool_name"], "cdpa_duration")
            self.assertEqual(json.loads(tool_message["content"])["answer"], answer)
            self.assertEqual([m["role"] for m in t["messages"]], ["system", "user", "assistant", "tool", "assistant"])
            self.assertEqual(len(t["responses"]), 2)

    def test_scores_json_says_twelve_of_twelve(self):
        scores = json.loads((self.out / "scores.json").read_text(encoding="utf-8"))
        self.assertTrue(scores["complete"])
        self.assertEqual(sum(s["right"] for s in scores["summary"].values()), 12)
        self.assertEqual(sum(s["asked"] for s in scores["summary"].values()), 12)
        self.assertEqual(scores["summary"]["tool"]["facts_matched"], 4)
        self.assertEqual(scores["summary"]["tool"]["reported_tool_answer"], 4)

    def test_the_stored_source_message_and_the_prompt_hash(self):
        marker = f"[the published text: source_text.txt in this folder, sha256 {sha(BLOCK)}]"
        sent = {sha(m["content"]) for body in self.stub.chat_bodies for m in body["messages"] if m["role"] == "user"}
        sent_with_block = {sha(m["content"]) for body in self.stub.chat_bodies for m in body["messages"]
                           if m["role"] == "user" and BLOCK in m["content"]}
        for t in self.trials:
            user = [m for m in t["messages"] if m["role"] == "user"][0]["content"]
            self.assertIn(t["prompt_sha256"], sent)
            if t["arm"] == "source":
                self.assertIn(marker, user)
                self.assertNotIn(BLOCK, user)
                self.assertTrue(user.startswith(run.SOURCE_INTRO))
                self.assertTrue(user.endswith(run.SOURCE_OUTRO + q.question(CASES[t["case"]])))
                self.assertIn(t["prompt_sha256"], sent_with_block)
            else:
                self.assertNotIn(marker, user)
                self.assertEqual(user, q.question(CASES[t["case"]]))
        self.assertEqual((self.out / "source_text.txt").read_text(encoding="utf-8"), BLOCK)

    def test_nothing_that_gives_the_answer_reaches_the_model(self):
        sent = json.dumps(self.stub.chat_bodies)
        for case in CASES:
            self.assertNotIn(json.dumps(case["name"])[1:-1], sent)
            if isinstance(case.get("working"), str):
                self.assertNotIn(json.dumps(case["working"])[1:-1], sent)
            if isinstance(case.get("source"), str):
                self.assertNotIn(json.dumps(case["source"])[1:-1], sent)

    def test_options_tools_and_system_message(self):
        bodies = self.stub.chat_bodies
        self.assertEqual(len(bodies), 8 + 8)
        for body in bodies:
            self.assertEqual(set(body["options"]), {"seed", "num_ctx"})
            self.assertEqual(body["options"]["num_ctx"], 8192)
            self.assertIn(body["options"]["seed"], (1, 2))
            self.assertIs(body["stream"], False)
            self.assertEqual(body["model"], "stub-model")
            self.assertEqual("tools" in body, body["messages"][0]["role"] == "system")
            self.assertEqual(set(body), {"model", "messages", "stream", "options"} | ({"tools"} if "tools" in body else set()))
        self.assertEqual([b["options"] for b in bodies[:4]],
                         [{"seed": s, "num_ctx": 8192} for s in (1, 2, 1, 2)])
        self.assertEqual(sum("tools" in b for b in bodies), 8)
        tools = [b["tools"] for b in bodies if "tools" in b][0]
        self.assertEqual(len(tools), 1)
        self.assertEqual(tools[0]["type"], "function")
        definition = json.loads((self.out / "run.json").read_text(encoding="utf-8"))["tool"]["definition"]
        self.assertEqual(tools[0]["function"], {"name": "cdpa_duration", "description": definition["description"],
                                                "parameters": definition["inputSchema"]})
        system = [b["messages"][0]["content"] for b in bodies if "tools" in b][0]
        self.assertIn("not legal or other advice", system)

    def test_run_json(self):
        info = json.loads((self.out / "run.json").read_text(encoding="utf-8"))
        self.assertIsNotNone(info["finished"])
        self.assertEqual(info["resumed"], [])
        self.assertEqual(info["runner"], {"name": "ollama", "version": "0.0.0-stub", "host": self.stub.url})
        model = info["model"]
        self.assertEqual(model["name"], "stub-model")
        self.assertEqual(model["digest"], DIGEST)
        self.assertEqual(model["size_bytes"], 4_920_000_000)
        self.assertEqual(model["modified_at"], "2026-12-01T10:00:00Z")
        self.assertEqual(model["details"]["quantization_level"], "Q4_K_M")
        self.assertEqual(model["parameters"], "temperature 0.6\ntop_p 0.9")
        self.assertEqual(model["template"], "{{ .Prompt }}")
        self.assertEqual(model["capabilities"], ["completion", "tools"])
        self.assertEqual(model["model_info"], {"general.architecture": "llama", "general.parameter_count": 8030261248})
        self.assertEqual(info["settings"]["arms"], ["alone", "source", "tool"])
        self.assertEqual((info["settings"]["repeats"], info["settings"]["seeds"]), (2, [1, 2]))
        self.assertEqual(info["settings"]["options"], {"num_ctx": 8192})
        self.assertIs(info["settings"]["web_access"], False)
        self.assertEqual(info["settings"]["max_tool_rounds"], 5)
        self.assertEqual(info["rule"]["cases"], [0, 1])
        self.assertEqual(info["rule"]["examples_sha256"],
                         hashlib.sha256((ROOT / "rules" / "cdpa_duration" / "examples.json").read_bytes()).hexdigest())
        self.assertEqual(info["rule"]["question_template_sha256"],
                         hashlib.sha256((HERE / "questions" / "cdpa_duration.py").read_bytes()).hexdigest())
        self.assertEqual(info["sources"], SOURCES)
        self.assertEqual(info["source_text_sha256"], sha(BLOCK))
        self.assertEqual(info["tool"]["definition"]["name"], "cdpa_duration")
        self.assertEqual(info["tool"]["server"]["name"], "proved-rules")
        self.assertEqual(info["tool"]["protocol_version"], "2025-11-25")
        self.assertIn("not legal or other advice", info["tool"]["instructions"])
        self.assertIsInstance(info["harness"]["uncommitted_changes"], bool)
        self.assertIn("--cases", info["harness"]["command"])
        # folders named on the command line are not kept: a run folder is published
        self.assertEqual(info["harness"]["command"][0], "evals/run.py")
        self.assertNotIn(str(self.out), json.dumps(info["harness"]))
        self.assertEqual(run.recorded_command(["--model", "m", "--out", "/Users/someone/x", "--sources=/Users/someone/y"]),
                         ["evals/run.py", "--model", "m", "--out", "DIR", "--sources=DIR"])
        self.assertEqual(set(info["machine"]), {"platform", "machine", "cpu", "memory_bytes", "python", "node"})
        self.assertNotIn("hostname", json.dumps(info["machine"]).lower())


@unittest.skipUnless(HAVE_NODE, "node is not installed")
class BehaviourTests(RunTestCase):
    def run_with(self, handler, *extra, cases="1", repeats="1"):
        out = self.folder()
        with StubOllama(handler) as stub:
            code, stdout, stderr = go(self.argv(stub, out, *extra, cases=cases, repeats=repeats))
        return code, out, read_trials(out), stdout, stderr

    def summary(self, out):
        return json.loads((out / "scores.json").read_text(encoding="utf-8"))["summary"]

    def test_wrong_answers(self):
        def handler(body):
            case = case_of(body)
            wrong = {"expires_end_of": 1999}
            if "tools" in body:
                if body["messages"][-1]["role"] != "tool":
                    return chat_reply("", tool_call(q.facts(case)))
                return chat_reply(json.dumps(wrong))
            return chat_reply(json.dumps(wrong))
        code, out, trials, _, stderr = self.run_with(handler)
        self.assertEqual(code, 0)
        s = self.summary(out)
        self.assertEqual([s[arm]["right"] for arm in run.ARMS], [0, 0, 0])
        self.assertEqual(s["tool"]["called"], 1)
        self.assertEqual(s["tool"]["facts_matched"], 1)
        self.assertEqual(s["tool"]["reported_tool_answer"], 0)
        self.assertIn("wrong", stderr)

    def test_never_calls_the_tool(self):
        def handler(body):
            return chat_reply(json.dumps(q.expected(case_of(body))))
        code, out, trials, _, _ = self.run_with(handler)
        s = self.summary(out)
        self.assertEqual((s["tool"]["right"], s["tool"]["called"], s["tool"]["facts_matched"]), (1, 0, 0))
        self.assertEqual(trials[2]["tool_calls"], [])

    def test_no_json(self):
        code, out, trials, _, stderr = self.run_with(lambda body: chat_reply("I do not know."))
        self.assertEqual(code, 0)
        s = self.summary(out)
        self.assertEqual([(s[arm]["right"], s[arm]["unreadable"]) for arm in run.ARMS], [(0, 1)] * 3)
        self.assertIn("unreadable", stderr)

    def test_a_model_that_keeps_calling_the_tool_is_stopped(self):
        inner = perfect()

        def handler(body):
            if "tools" in body:
                return chat_reply("again", tool_call(q.facts(case_of(body))))
            return inner(body)
        code, out, trials, _, _ = self.run_with(handler)
        self.assertEqual(code, 0)
        tool = [t for t in trials if t["arm"] == "tool"][0]
        self.assertEqual(tool["stopped"], "tool_round_limit")
        self.assertEqual(len(tool["responses"]), run.MAX_TOOL_ROUNDS + 1)
        self.assertEqual(len(tool["tool_calls"]), run.MAX_TOOL_ROUNDS)
        self.assertEqual(tool["reply"], "again")
        self.assertTrue(all(t["stopped"] is None for t in trials if t["arm"] != "tool"))

    def test_http_500_is_that_trials_error_and_the_run_goes_on(self):
        inner, count = perfect(), [0]

        def handler(body):
            count[0] += 1
            return (500, "model crashed") if count[0] == 1 else inner(body)
        code, out, trials, _, stderr = self.run_with(handler, cases="1", repeats="2")
        self.assertEqual(code, 0)
        self.assertEqual(len(trials), 6)
        self.assertIn("HTTP 500", trials[0]["error"])
        self.assertIsNone(trials[0]["reply"])
        self.assertIsNone(trials[1]["error"])
        s = self.summary(out)
        self.assertEqual((s["alone"]["errors"], s["alone"]["unreadable"], s["alone"]["right"]), (1, 1, 1))
        self.assertIn("error", stderr)

    def test_a_timeout_is_that_trials_error_and_the_run_goes_on(self):
        inner, count = perfect(), [0]

        def handler(body):
            count[0] += 1
            if count[0] == 1:
                time.sleep(1.5)
            return inner(body)
        code, out, trials, _, _ = self.run_with(handler, "--timeout", "0.4")
        self.assertEqual(code, 0)
        self.assertIn("timed out", trials[0]["error"])
        self.assertIsNone(trials[0]["reply"])
        self.assertIsNone(trials[1]["error"])
        self.assertEqual(len(trials), 3)

    def test_a_bad_tool_call_gets_the_servers_own_words(self):
        inner = perfect()

        def handler(body):
            if "tools" in body and body["messages"][-1]["role"] != "tool":
                return chat_reply("", tool_call({"work": "null"}))
            if "tools" in body:
                return chat_reply("It refused. " + json.dumps({"expires_end_of": None}))
            return inner(body)
        code, out, trials, _, _ = self.run_with(handler)
        tool = [t for t in trials if t["arm"] == "tool"][0]
        self.assertTrue(tool["tool_calls"][0]["response"]["result"]["isError"])
        self.assertIn("were not accepted", [m for m in tool["messages"] if m["role"] == "tool"][0]["content"])
        s = self.summary(out)
        self.assertEqual((s["tool"]["called"], s["tool"]["facts_matched"]), (1, 0))

    def test_a_trial_that_filled_the_context_is_warned_about(self):
        inner = perfect()

        def handler(body):
            reply = inner(body)
            reply["prompt_eval_count"], reply["eval_count"] = 8000, 192
            return reply
        code, out, trials, stdout, stderr = self.run_with(handler)
        self.assertEqual(code, 0)
        self.assertIn("filled the context", stderr)
        self.assertIn("--num-ctx", stderr)


@unittest.skipUnless(HAVE_NODE, "node is not installed")
class ResumeTests(RunTestCase):
    def test_a_dead_runner_stops_the_run_and_resume_finishes_it(self):
        out = self.folder()
        inner, count = perfect(), [0]
        stub = StubOllama()

        def handler(body):
            count[0] += 1
            reply = inner(body)
            if count[0] == 5:
                stub.stop()
            return reply
        stub.handler = handler
        with stub:
            code, _, stderr = go(self.argv(stub, out))
        self.assertEqual(code, 1)
        self.assertIn("--resume", stderr)
        recorded = read_trials(out)
        self.assertEqual(len(recorded), 5)
        self.assertIsNone(json.loads((out / "run.json").read_text(encoding="utf-8"))["finished"])
        self.assertFalse((out / "scores.json").exists())

        with StubOllama(perfect()) as stub2:
            code, stdout, stderr = go(self.argv(stub2, out, "--resume"))
            self.assertEqual(code, 0, stderr)
            # 3 more alone/source trials and 4 tool trials of 2 asks each
            self.assertEqual(len(stub2.chat_bodies), 3 + 8)
        trials = read_trials(out)
        self.assertEqual(trials[:5], recorded)
        keys = [(t["arm"], t["case"], t["repeat"]) for t in trials]
        self.assertEqual(len(keys), 12)
        self.assertEqual(len(set(keys)), 12)
        info = json.loads((out / "run.json").read_text(encoding="utf-8"))
        self.assertIsNotNone(info["finished"])
        self.assertEqual(len(info["resumed"]), 1)
        scores = json.loads((out / "scores.json").read_text(encoding="utf-8"))
        self.assertTrue(scores["complete"])
        self.assertEqual(sum(s["right"] for s in scores["summary"].values()), 12)

    def test_resume_leaves_an_errored_trial_alone(self):
        out = self.folder()
        with StubOllama(lambda body: (500, "no")) as stub:
            code, _, _ = go(self.argv(stub, out, cases="1", repeats="1"))
        self.assertEqual(code, 0)
        self.assertTrue(all(t["error"] for t in read_trials(out)))
        with StubOllama(perfect()) as stub2:
            code, _, _ = go(self.argv(stub2, out, "--resume", cases="1", repeats="1"))
            self.assertEqual(code, 0)
            self.assertEqual(stub2.chat_bodies, [])

    def test_resume_refuses_a_different_model(self):
        out = self.folder()
        with StubOllama(perfect()) as stub:
            self.assertEqual(go(self.argv(stub, out, cases="1", repeats="1"))[0], 0)
        with StubOllama(perfect(), model="other-model") as other:
            argv = ["--model", "other-model", "--host", other.url, "--cases", "1", "--repeats", "1",
                    "--out", str(out), "--resume"]
            code, _, stderr = go(argv)
            self.assertEqual(code, 2)
            self.assertIn("model", stderr)
            self.assertEqual(other.chat_bodies, [])

    def test_resume_refuses_different_settings(self):
        out = self.folder()
        with StubOllama(perfect()) as stub:
            self.assertEqual(go(self.argv(stub, out, cases="1", repeats="1"))[0], 0)
            code, _, stderr = go(self.argv(stub, out, "--resume", "--num-ctx", "4096", cases="1", repeats="1"))
        self.assertEqual(code, 2)
        self.assertIn("settings", stderr)

    def test_resume_without_a_run_is_refused(self):
        out = self.folder()
        with StubOllama(perfect()) as stub:
            code, _, stderr = go(self.argv(stub, out, "--resume"))
        self.assertEqual(code, 2)

    def test_a_cut_short_last_line_is_dropped_on_resume(self):
        out = self.folder()
        with StubOllama(perfect()) as stub:
            self.assertEqual(go(self.argv(stub, out, cases="1", repeats="1"))[0], 0)
        path = out / "trials.jsonl"
        lines = path.read_text(encoding="utf-8").splitlines()
        path.write_text("\n".join(lines[:2]) + '\n{"rule": "cdpa_dur', encoding="utf-8")
        with StubOllama(perfect()) as stub2:
            code, _, stderr = go(self.argv(stub2, out, "--resume", cases="1", repeats="1"))
            self.assertEqual(code, 0, stderr)
        self.assertEqual(len(read_trials(out)), 3)


class StartRefusalTests(RunTestCase):
    def test_folder_exists_without_resume(self):
        out = self.folder()
        out.mkdir(parents=True)
        with StubOllama(perfect()) as stub:
            code, _, stderr = go(self.argv(stub, out))
            self.assertEqual(code, 2)
            self.assertIn("--resume", stderr)
            self.assertEqual(stub.chat_bodies, [])

    def test_model_not_installed(self):
        with StubOllama(perfect(), installed=False) as stub:
            code, _, stderr = go(self.argv(stub, self.folder()))
        self.assertEqual(code, 2)
        self.assertIn("ollama pull stub-model", stderr)

    def test_model_in_tags_but_show_says_404(self):
        with StubOllama(perfect(), model="stub-model") as stub:
            argv = ["--model", "stub-model:other", "--host", stub.url, "--out", str(self.folder())]
            stub.entry["name"] = stub.entry["model"] = "stub-model:other"
            code, _, stderr = go(argv)
        self.assertEqual(code, 2)
        self.assertIn("ollama pull", stderr)

    def test_model_without_the_tools_capability(self):
        with StubOllama(perfect(), capabilities=("completion",)) as stub:
            code, _, stderr = go(self.argv(stub, self.folder()))
            self.assertEqual(code, 2)
            self.assertIn("cannot be offered a tool", stderr)
            self.assertEqual(stub.chat_bodies, [])

    def test_model_that_reports_no_capabilities_is_let_through_to_the_run(self):
        if not HAVE_NODE:
            self.skipTest("node is not installed")
        with StubOllama(perfect(), capabilities=None) as stub:
            code, _, stderr = go(self.argv(stub, self.folder(), cases="1", repeats="1"))
        self.assertEqual(code, 0, stderr)

    def test_runner_not_reachable(self):
        stub = StubOllama(perfect())
        with stub:
            pass
        code, _, stderr = go(self.argv(stub, self.folder()))
        self.assertEqual(code, 2)
        self.assertIn("no model runner answered at " + stub.url, stderr)
        self.assertIn("start Ollama", stderr)

    @unittest.skipUnless(HAVE_NODE, "node is not installed")
    def test_a_loader_that_refuses_exits_2(self):
        with StubOllama(perfect()) as stub, mock.patch.object(run, "load_sources", side_effect=run.Refused("changed")):
            out, err = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
                code = run.main(self.argv(stub, self.folder()))
        self.assertEqual(code, 2)
        self.assertIn("changed", err.getvalue())

    def test_no_model_name(self):
        code, _, stderr = go(["--out", str(self.folder())])
        self.assertEqual(code, 2)
        self.assertIn("--model", stderr)

    def test_unknown_rule(self):
        code, _, stderr = go(["--rule", "no_such_rule", "--model", "x"])
        self.assertEqual(code, 2)

    def test_node_missing(self):
        with StubOllama(perfect()) as stub, mock.patch.object(run.subprocess, "Popen", side_effect=FileNotFoundError):
            code, _, stderr = go(self.argv(stub, self.folder()))
        self.assertEqual(code, 2)
        self.assertIn("node", stderr)


class QuestionsFlagTests(unittest.TestCase):
    def test_prints_every_question_and_no_case_name(self):
        code, out, err = go(["--questions"], loader=False)
        self.assertEqual(code, 0)
        headings = [line for line in out.splitlines() if line.startswith("## ")]
        self.assertEqual(headings, [f"## Case {n}" for n in range(24)])
        self.assertEqual(out.count("This is a question about how long copyright lasts"), 24)
        for case in CASES:
            self.assertNotIn(case["name"], out)
        self.assertIn(q.question(CASES[11]), out)

    def test_cases_limits_it(self):
        code, out, _ = go(["--questions", "--cases", "3"], loader=False)
        self.assertEqual(out.count("## Case"), 3)


class SourceLoaderTests(unittest.TestCase):
    PAGE = ('<html><body><div id="menu">Menu words</div><div id="content"><p>Hello  there,\n   world.</p>'
            '<p>Second   paragraph.</p></div><div id="footer">Footer</div></body></html>')

    def make(self, page=None, entries=None, titled=True):
        import check_quotations as cq
        base = Path(tempfile.mkdtemp(prefix="evals-src-"))
        self.addCleanup(shutil.rmtree, base, True)
        rule_dir, pages = base / "myrule", base / "pages"
        rule_dir.mkdir()
        pages.mkdir()
        sources = []
        for number in (1, 2):
            name = f"page{number}.html"
            (pages / name).write_text((page or self.PAGE).replace("Hello", f"Hello{number}"), encoding="utf-8")
            sources.append({"file": name, "url": f"https://example.test/{number}", "hash_of": "text",
                            "read_on": "2026-12-11", "sha256": cq.source_hash(pages / name, "text")})
        (rule_dir / "sources.json").write_text(json.dumps({"sources": entries or sources}), encoding="utf-8")
        listed = [{"url": s["url"], **({"title": f"Title {i}"} if titled and i == 1 else {})}
                  for i, s in enumerate(sources, start=1)]
        (rule_dir / "rule.json").write_text(json.dumps({"sources": listed}), encoding="utf-8")
        return rule_dir, pages, sources

    def test_the_block(self):
        rule_dir, pages, sources = self.make()
        block, records = run.load_sources(rule_dir, pages)
        text1, text2 = "Hello1 there, world. Second paragraph.", "Hello2 there, world. Second paragraph."
        self.assertEqual(block, "\n\n".join([
            f"===== SOURCE 1 of 2: Title 1 (https://example.test/1) =====\n{text1}\n===== END OF SOURCE 1 =====",
            f"===== SOURCE 2 of 2: https://example.test/2 (https://example.test/2) =====\n{text2}\n===== END OF SOURCE 2 =====",
        ]))
        self.assertEqual(records, [
            {"file": "page1.html", "url": "https://example.test/1", "title": "Title 1",
             "sha256": sources[0]["sha256"], "characters": len(text1)},
            {"file": "page2.html", "url": "https://example.test/2", "title": "https://example.test/2",
             "sha256": sources[1]["sha256"], "characters": len(text2)}])
        self.assertNotIn("Menu words", block)
        self.assertNotIn("Footer", block)

    def test_a_changed_page_is_refused(self):
        rule_dir, pages, _ = self.make()
        (pages / "page2.html").write_text(self.PAGE.replace("world", "earth"), encoding="utf-8")
        with self.assertRaises(run.Refused) as caught:
            run.load_sources(rule_dir, pages)
        message = str(caught.exception)
        self.assertIn("https://example.test/2", message)
        self.assertIn("changed", message)
        self.assertIn("python3 check_quotations.py rules/myrule", message)

    def test_a_pdf_entry_is_refused(self):
        entries = [{"file": "x.pdf", "url": "https://example.test/x", "hash_of": "file", "sha256": "0" * 64}]
        rule_dir, pages, _ = self.make(entries=entries)
        with self.assertRaisesRegex(run.Refused, "cannot yet give a model this kind of source"):
            run.load_sources(rule_dir, pages)

    def test_a_missing_file_is_refused(self):
        rule_dir, pages, _ = self.make()
        (pages / "page1.html").unlink()
        with self.assertRaisesRegex(run.Refused, "page1.html"):
            run.load_sources(rule_dir, pages)

    def test_a_failed_fetch_names_the_url_and_suggests_sources(self):
        rule_dir, _, sources = self.make()
        with mock.patch("check_quotations.fetch", return_value=[(sources[0], "HTTP Error 503", False)]):
            with self.assertRaises(run.Refused) as caught:
                run.load_sources(rule_dir, None)
        self.assertIn("https://example.test/1", str(caught.exception))
        self.assertIn("--sources", str(caught.exception))

    def test_fetching_into_a_temporary_folder(self):
        rule_dir, pages, sources = self.make()

        def fake_fetch(entries, folder):
            for entry in entries:
                shutil.copy(pages / entry["file"], folder / entry["file"])
            return []
        with mock.patch("check_quotations.fetch", side_effect=fake_fetch):
            block, records = run.load_sources(rule_dir, None)
        self.assertEqual(len(records), 2)
        self.assertIn("SOURCE 2 of 2", block)

    def test_the_real_rule_with_a_made_up_folder_is_refused_not_crashed(self):
        with tempfile.TemporaryDirectory() as empty:
            with self.assertRaises(run.Refused):
                run.load_sources(ROOT / "rules" / "cdpa_duration", Path(empty))


if __name__ == "__main__":
    unittest.main()
