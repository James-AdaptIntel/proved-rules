"""Tests for evals/score.py: no model, no network."""

from __future__ import annotations

import copy
import hashlib
import io
import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))

import score  # noqa: E402
from questions import cdpa_duration as q  # noqa: E402

EXAMPLES_PATH = ROOT / "rules" / "cdpa_duration" / "examples.json"
CASES = json.loads(EXAMPLES_PATH.read_text(encoding="utf-8"))["cases"]
RULE = json.loads((ROOT / "rules" / "cdpa_duration" / "rule.json").read_text(encoding="utf-8"))
SCHEMA = RULE["input"]
FIELDS = ["expires_end_of"]


class ReadAnswerTests(unittest.TestCase):
    def read(self, reply):
        return score.read_answer(reply, FIELDS)

    def test_plain_object_at_the_end(self):
        self.assertEqual(self.read('Reasoning.\n{"expires_end_of": 2070}'), {"expires_end_of": 2070})

    def test_in_a_fence(self):
        self.assertEqual(self.read('Done.\n```json\n{"expires_end_of": 2070}\n```'), {"expires_end_of": 2070})

    def test_followed_by_a_sentence(self):
        self.assertEqual(self.read('{"expires_end_of": 2070} Hope that helps.'), {"expires_end_of": 2070})

    def test_two_objects_last_wins(self):
        self.assertEqual(self.read('{"expires_end_of": 2060} then {"expires_end_of": 2070}'), {"expires_end_of": 2070})

    def test_last_object_lacks_the_field(self):
        self.assertEqual(self.read('{"expires_end_of": 2060} and {"other": 1}'), {"expires_end_of": 2060})

    def test_nested_in_a_larger_object(self):
        self.assertEqual(self.read('{"result": {"expires_end_of": 2070}, "note": "x"}'), {"expires_end_of": 2070})

    def test_extra_keys_dropped(self):
        self.assertEqual(self.read('{"expires_end_of": 2070, "why": "because"}'), {"expires_end_of": 2070})

    def test_null_value(self):
        self.assertEqual(self.read('{"expires_end_of": null}'), {"expires_end_of": None})

    def test_no_object(self):
        self.assertIsNone(self.read("The answer is 2070."))

    def test_broken_json(self):
        self.assertIsNone(self.read('{"expires_end_of": 2070'))
        self.assertIsNone(self.read("{'expires_end_of': 2070}"))

    def test_not_a_string(self):
        for value in (None, 2070, ["x"], {"expires_end_of": 1}, b'{"expires_end_of": 1}'):
            self.assertIsNone(self.read(value))

    def test_empty_string(self):
        self.assertIsNone(self.read(""))

    def test_think_block_before_the_final_answer(self):
        reply = '<think>Perhaps {"expires_end_of": 2060}. No.</think>\nFinal: {"expires_end_of": 2070}'
        self.assertEqual(self.read(reply), {"expires_end_of": 2070})

    def test_think_block_alone_is_still_read_if_nothing_follows(self):
        self.assertEqual(self.read('<think>{"expires_end_of": 2060}</think>'), {"expires_end_of": 2060})

    def test_never_raises(self):
        self.assertIsNone(self.read("{" * 20000))
        self.assertIsNone(self.read('{"a":' * 5000 + "1" + "}" * 5000))
        self.assertIsNone(self.read('{"expires_end_of": NaN}'))
        self.assertIsNone(self.read("[" * 100000))
        self.assertIsNone(self.read("{" + "x" * 1000000))

    def test_several_fields(self):
        self.assertEqual(score.read_answer('{"a": 1, "b": 2, "c": 3}', ["a", "b"]), {"a": 1, "b": 2})
        self.assertIsNone(score.read_answer('{"a": 1}', ["a", "b"]))


class SameTests(unittest.TestCase):
    def test_equal_things(self):
        for a in (1, "x", None, True, False, [1, 2], {"a": [1, {"b": None}]}, 2070):
            self.assertTrue(score.same(a, copy.deepcopy(a)))

    def test_true_is_not_one(self):
        self.assertFalse(score.same(True, 1))
        self.assertFalse(score.same(1, True))
        self.assertFalse(score.same(False, 0))
        self.assertFalse(score.same(0, False))
        self.assertFalse(score.same([True], [1]))

    def test_string_is_not_number(self):
        self.assertFalse(score.same("2070", 2070))
        self.assertFalse(score.same(2070, "2070"))

    def test_none_equals_only_none(self):
        self.assertTrue(score.same(None, None))
        for other in (0, "", False, [], {}, "null", "None"):
            self.assertFalse(score.same(None, other))
            self.assertFalse(score.same(other, None))

    def test_whole_floats(self):
        self.assertTrue(score.same(2070.0, 2070))
        self.assertTrue(score.same(2070, 2070.0))
        self.assertFalse(score.same(2070.5, 2070))
        self.assertFalse(score.same(2069.0, 2070))

    def test_nan_and_inf_equal_nothing(self):
        nan, inf = float("nan"), float("inf")
        self.assertFalse(score.same(nan, nan))
        self.assertFalse(score.same(inf, inf))
        self.assertFalse(score.same(inf, 1))
        self.assertFalse(score.same(-inf, -inf))
        self.assertFalse(score.same(10**400, inf))

    def test_dicts(self):
        self.assertTrue(score.same({"a": 1, "b": 2}, {"b": 2, "a": 1}))
        self.assertFalse(score.same({"a": 1}, {"a": 1, "b": 2}))
        self.assertFalse(score.same({"a": 1}, {"b": 1}))
        self.assertFalse(score.same({"a": 1}, {"a": True}))
        self.assertFalse(score.same({}, []))

    def test_lists(self):
        self.assertFalse(score.same([1, 2], [2, 1]))
        self.assertFalse(score.same([1], [1, 1]))
        self.assertFalse(score.same([], {}))
        self.assertTrue(score.same([], []))


def node_available() -> bool:
    return shutil.which("node") is not None


def ask_server(arguments):
    """The real server's answer to one cdpa_duration call, or None if it refused."""
    messages = [
        {"jsonrpc": "2.0", "id": 0, "method": "initialize",
         "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "t", "version": "0"}}},
        {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "cdpa_duration", "arguments": arguments}},
    ]
    done = subprocess.run(["node", "mcp/server.mjs"], cwd=ROOT, text=True, capture_output=True, timeout=60,
                          input="\n".join(json.dumps(m) for m in messages) + "\n")
    for line in done.stdout.splitlines():
        reply = json.loads(line)
        if reply.get("id") == 1:
            result = reply.get("result")
            if result and result.get("isError") is False:
                return result["structuredContent"]["answer"]
            return None
    return None


class FactsTests(unittest.TestCase):
    def setUp(self):
        self.facts = q.facts(CASES[0])

    def matched(self, passed, facts=None):
        return score.same_facts(passed, self.facts if facts is None else facts, SCHEMA, q.UNORDERED)

    def test_the_facts_themselves(self):
        self.assertTrue(self.matched(copy.deepcopy(self.facts)))

    def test_null_text_for_a_nullable_integer(self):
        passed = copy.deepcopy(self.facts)
        passed["work"]["available"] = "null"
        self.assertTrue(self.matched(passed))
        self.assertEqual(score.mended(passed, SCHEMA)["work"]["available"], None)

    def test_null_text_where_text_is_allowed_is_left_alone(self):
        schema = {"type": "object", "properties": {"a": {"type": ["string", "null"]}, "b": {"type": "string"}}}
        self.assertEqual(score.mended({"a": "null", "b": "null"}, schema), {"a": "null", "b": "null"})

    def test_null_text_in_a_list_and_the_max_items_guard(self):
        schema = {"type": "object", "properties": {"xs": {"type": "array", "maxItems": 2, "items": {"type": ["integer", "null"]}}}}
        self.assertEqual(score.mended({"xs": ["null", 1]}, schema), {"xs": [None, 1]})
        self.assertEqual(score.mended({"xs": ["null", 1, 2]}, schema), {"xs": ["null", 1, 2]})

    def test_arguments_as_a_json_string(self):
        self.assertTrue(self.matched(json.dumps(self.facts)))
        self.assertEqual(score.mended("[1]", SCHEMA), "[1]")
        self.assertEqual(score.mended("not json", SCHEMA), "not json")

    def test_authors_in_another_order(self):
        facts = q.facts(CASES[11])
        self.assertEqual(len(facts["authors"]), 2)
        passed = copy.deepcopy(facts)
        passed["authors"].reverse()
        self.assertTrue(self.matched(passed, facts))
        self.assertFalse(score.same_facts(passed, facts, SCHEMA, ()))

    def test_a_changed_year_does_not_match(self):
        passed = copy.deepcopy(self.facts)
        passed["authors"][0]["died"] = 2001
        self.assertFalse(self.matched(passed))

    def test_a_missing_field_does_not_match(self):
        passed = copy.deepcopy(self.facts)
        del passed["work"]["made"]
        self.assertFalse(self.matched(passed))
        self.assertFalse(self.matched({"work": self.facts["work"]}))

    def test_an_extra_field_does_not_match(self):
        passed = copy.deepcopy(self.facts)
        passed["note"] = 1
        self.assertFalse(self.matched(passed))

    def test_garbage_does_not_match_and_does_not_raise(self):
        for garbage in (None, [], [1, 2], 5, 5.5, True, "", "x", {}, {"work": 1}, {"authors": "null"}):
            self.assertFalse(self.matched(garbage), repr(garbage))

    def test_a_list_for_authors_that_is_not_a_list(self):
        passed = copy.deepcopy(self.facts)
        passed["authors"] = "null"
        self.assertFalse(self.matched(passed))

    @unittest.skipUnless(node_available(), "node is not installed")
    def test_mended_agrees_with_the_real_server(self):
        case = CASES[0]
        wanted = q.expected(case)
        variants = [self.facts, json.dumps(self.facts)]
        text_null = copy.deepcopy(self.facts)
        text_null["work"]["available"] = "null"
        variants.append(text_null)
        text_null_string = json.dumps(text_null)
        variants.append(text_null_string)
        for passed in variants:
            self.assertTrue(self.matched(passed))
            self.assertEqual(ask_server(passed), wanted)
        # What the server mends, the scorer reads the same way: the server, given the mended
        # arguments, gives the same answer as given the originals.
        for passed in variants:
            self.assertEqual(ask_server(score.mended(passed, SCHEMA)), wanted)
        changed = copy.deepcopy(self.facts)
        changed["authors"][0]["died"] = 2010
        self.assertFalse(self.matched(changed))
        self.assertNotEqual(ask_server(changed), wanted)
        # Text the server does not mend is refused by it, and does not match here.
        refused = copy.deepcopy(self.facts)
        refused["work"]["made"] = "null"
        self.assertFalse(self.matched(refused))
        self.assertIsNone(ask_server(refused))


def answered(answer, name="cdpa_duration", arguments=None, facts=None):
    """A recorded tool call that the server answered."""
    return {"name": name, "arguments": facts if arguments is None else arguments,
            "request": {}, "response": {"jsonrpc": "2.0", "id": 1, "result": {
                "content": [], "isError": False, "structuredContent": {"answer": {"expires_end_of": answer}}}}}


def refused(arguments, name="cdpa_duration"):
    return {"name": name, "arguments": arguments, "request": {},
            "response": {"jsonrpc": "2.0", "id": 1, "result": {"content": [{"type": "text", "text": "no"}], "isError": True}}}


def trial(arm="alone", reply='{"expires_end_of": 2070}', calls=None, error=None, case=0, repeat=1):
    return {"rule": "cdpa_duration", "case": case, "arm": arm, "repeat": repeat, "reply": reply,
            "tool_calls": calls or [], "error": error}


class ScoreTrialTests(unittest.TestCase):
    def setUp(self):
        self.facts = q.facts(CASES[0])
        self.expected = q.expected(CASES[0])  # 2070

    def score(self, t):
        return score.score_trial(t, self.facts, self.expected, SCHEMA, q.UNORDERED)

    def test_right(self):
        s = self.score(trial())
        self.assertEqual((s["right"], s["readable"], s["error"]), (True, True, False))
        self.assertEqual(s["answer"], {"expires_end_of": 2070})
        self.assertEqual((s["case"], s["arm"], s["repeat"]), (0, "alone", 1))
        for key in ("called", "calls", "facts_matched", "tool_answer", "reported_tool_answer"):
            self.assertIsNone(s[key])

    def test_wrong(self):
        s = self.score(trial(reply='{"expires_end_of": 2060}'))
        self.assertEqual((s["right"], s["readable"]), (False, True))

    def test_string_year_is_wrong(self):
        self.assertFalse(self.score(trial(reply='{"expires_end_of": "2070"}'))["right"])

    def test_null_is_wrong_when_a_year_is_expected(self):
        self.assertFalse(self.score(trial(reply='{"expires_end_of": null}'))["right"])

    def test_null_expected_null_given(self):
        s = score.score_trial(trial(reply='{"expires_end_of": null}'), q.facts(CASES[1]), q.expected(CASES[1]), SCHEMA)
        self.assertTrue(s["right"])

    def test_unreadable(self):
        s = self.score(trial(reply="I think it is 2070."))
        self.assertEqual((s["right"], s["readable"], s["answer"], s["error"]), (False, False, None, False))

    def test_error_trial(self):
        s = self.score(trial(reply=None, error="HTTP 500"))
        self.assertEqual((s["error"], s["readable"], s["right"]), (True, False, False))

    def test_tool_called_with_right_facts_and_reported(self):
        s = self.score(trial("tool", calls=[answered(2070, facts=self.facts)]))
        self.assertEqual((s["called"], s["calls"], s["facts_matched"], s["reported_tool_answer"], s["right"]),
                         (True, 1, True, True, True))
        self.assertEqual(s["tool_answer"], {"expires_end_of": 2070})

    def test_tool_wrong_facts_but_reported_what_the_tool_said(self):
        wrong = copy.deepcopy(self.facts)
        wrong["authors"][0]["died"] = 1990
        s = self.score(trial("tool", reply='{"expires_end_of": 2060}', calls=[answered(2060, facts=wrong)]))
        self.assertEqual((s["right"], s["facts_matched"], s["reported_tool_answer"]), (False, False, True))

    def test_tool_right_facts_but_misreported(self):
        s = self.score(trial("tool", reply='{"expires_end_of": 2060}', calls=[answered(2070, facts=self.facts)]))
        self.assertEqual((s["right"], s["facts_matched"], s["reported_tool_answer"]), (False, True, False))

    def test_tool_not_called_but_right_from_memory(self):
        s = self.score(trial("tool"))
        self.assertEqual((s["right"], s["called"], s["calls"], s["facts_matched"], s["tool_answer"], s["reported_tool_answer"]),
                         (True, False, 0, False, None, False))

    def test_tool_refused_call_then_a_good_call(self):
        bad = copy.deepcopy(self.facts)
        bad["work"]["made"] = "1990"
        s = self.score(trial("tool", calls=[refused(bad), answered(2070, facts=self.facts)]))
        self.assertEqual((s["calls"], s["facts_matched"], s["reported_tool_answer"]), (2, True, True))

    def test_tool_good_call_then_a_refused_one_deciding_call_is_the_answered_one(self):
        bad = {"work": 1}
        s = self.score(trial("tool", calls=[answered(2070, facts=self.facts), refused(bad)]))
        self.assertTrue(s["facts_matched"])

    def test_tool_only_refused_calls_the_last_call_decides(self):
        s = self.score(trial("tool", calls=[refused({"work": 1}), refused(self.facts)]))
        self.assertEqual((s["called"], s["facts_matched"], s["tool_answer"], s["reported_tool_answer"]),
                         (True, True, None, False))

    def test_tool_wrong_tool_name(self):
        s = self.score(trial("tool", calls=[answered(2070, name="other_tool", facts=self.facts)]))
        self.assertEqual((s["called"], s["facts_matched"]), (True, False))

    def test_tool_facts_in_another_author_order_and_null_text(self):
        facts = q.facts(CASES[11])
        passed = copy.deepcopy(facts)
        passed["authors"].reverse()
        s = score.score_trial(trial("tool", case=11, calls=[answered(2070, facts=passed)]), facts,
                              q.expected(CASES[11]), SCHEMA, q.UNORDERED)
        self.assertTrue(s["facts_matched"])

    def test_tool_error_trial_with_calls_made(self):
        s = self.score(trial("tool", reply=None, error="timed out", calls=[answered(2070, facts=self.facts)]))
        self.assertEqual((s["error"], s["readable"], s["right"], s["called"], s["reported_tool_answer"]),
                         (True, False, False, True, False))

    def test_a_response_without_a_result_is_not_an_answer(self):
        call = {"name": "cdpa_duration", "arguments": self.facts, "request": {},
                "response": {"jsonrpc": "2.0", "id": 1, "error": {"code": -32602, "message": "x"}}}
        s = self.score(trial("tool", calls=[call]))
        self.assertEqual((s["called"], s["tool_answer"]), (True, None))


def scored(arm, case, repeat, answer, right=None, error=False, tool=None):
    """A hand-made scored trial. `answer` None means unreadable."""
    readable = answer != "unreadable"
    return {"case": case, "arm": arm, "repeat": repeat, "error": error, "readable": readable,
            "answer": {"expires_end_of": answer} if readable else None,
            "right": answer == 2070 if right is None else right,
            "called": None, "calls": None, "facts_matched": None, "tool_answer": None, "reported_tool_answer": None,
            **({"called": tool[0], "facts_matched": tool[1], "reported_tool_answer": tool[2], "calls": int(tool[0])} if tool else {})}


class SummaryTests(unittest.TestCase):
    def setUp(self):
        self.scored = [
            # alone: case 0 right x3; case 1 agrees on a wrong answer; case 2 mixed, one unreadable
            scored("alone", 0, 1, 2070), scored("alone", 0, 2, 2070), scored("alone", 0, 3, 2070),
            scored("alone", 1, 1, 2060), scored("alone", 1, 2, 2060), scored("alone", 1, 3, 2060),
            scored("alone", 2, 1, 2070), scored("alone", 2, 2, 2060), scored("alone", 2, 3, "unreadable", error=True),
            # source: case 0 right x2 and wrong x1; case 1 never right, answers differ
            scored("source", 0, 1, 2070), scored("source", 0, 2, 2070), scored("source", 0, 3, 2060),
            scored("source", 1, 1, 2060), scored("source", 1, 2, 2050), scored("source", 1, 3, 2040),
            # tool
            scored("tool", 0, 1, 2070, tool=(True, True, True)), scored("tool", 0, 2, 2070, tool=(True, True, True)),
            scored("tool", 0, 3, 2060, tool=(True, False, True)),
            scored("tool", 1, 1, 2070, tool=(False, False, False)), scored("tool", 1, 2, 2070, tool=(True, True, False)),
            scored("tool", 1, 3, 2070, tool=(True, True, True)),
        ]

    def test_summary(self):
        s = score.summarise(self.scored)
        self.assertEqual(list(s), ["alone", "source", "tool"])
        self.assertEqual(s["alone"], {
            "asked": 9, "right": 4, "unreadable": 1, "errors": 1, "cases": 3, "cases_agree": 2,
            "cases_all_right": 1, "cases_never_right": 1,
            "called": None, "facts_matched": None, "reported_tool_answer": None})
        self.assertEqual(s["source"], {
            "asked": 6, "right": 2, "unreadable": 0, "errors": 0, "cases": 2, "cases_agree": 0,
            "cases_all_right": 0, "cases_never_right": 1,
            "called": None, "facts_matched": None, "reported_tool_answer": None})
        self.assertEqual(s["tool"], {
            "asked": 6, "right": 5, "unreadable": 0, "errors": 0, "cases": 2, "cases_agree": 1,
            "cases_all_right": 1, "cases_never_right": 0,
            "called": 5, "facts_matched": 4, "reported_tool_answer": 4})

    def test_only_arms_present(self):
        s = score.summarise([x for x in self.scored if x["arm"] != "source"])
        self.assertEqual(list(s), ["alone", "tool"])
        self.assertEqual(score.summarise([]), {})

    def test_table(self):
        text = score.table(score.summarise(self.scored), 3)
        self.assertEqual(text, "\n".join([
            "| Way of asking | Right | Unreadable | Cases where all 3 replies agree | Cases right all 3 times |",
            "|---|---|---|---|---|",
            "| Alone | 4 / 9 | 1 | 2 / 3 | 1 / 3 |",
            "| With the source | 2 / 6 | 0 | 0 / 2 | 0 / 2 |",
            "| With the tool | 5 / 6 | 0 | 1 / 2 | 1 / 2 |",
            "",
            "| With the tool | Called the tool | Passed the case's facts | Reported the tool's answer |",
            "|---|---|---|---|",
            "| With the tool | 5 / 6 | 4 / 6 | 4 / 6 |",
        ]))

    def test_table_without_the_tool_arm(self):
        text = score.table(score.summarise([x for x in self.scored if x["arm"] == "alone"]), 3)
        self.assertEqual(len(text.splitlines()), 3)
        self.assertNotIn("Called the tool", text)


EXAMPLES_SHA = hashlib.sha256(EXAMPLES_PATH.read_bytes()).hexdigest()


def run_json(cases=(0, 1), repeats=2, arms=("alone", "source", "tool"), sha=EXAMPLES_SHA):
    return {"rule": {"name": "cdpa_duration", "examples_sha256": sha, "cases": list(cases)},
            "model": {"name": "stub"},
            "settings": {"arms": list(arms), "repeats": repeats},
            "tool": {"definition": {"name": "cdpa_duration", "inputSchema": SCHEMA}}}


def perfect_trials(cases=(0, 1), repeats=2):
    out = []
    for arm in score.ARMS:
        for case in cases:
            facts, expected = q.facts(CASES[case]), q.expected(CASES[case])
            for repeat in range(1, repeats + 1):
                reply = "Because.\n" + json.dumps(expected)
                calls = [answered(expected["expires_end_of"], facts=facts)] if arm == "tool" else []
                out.append(trial(arm, reply, calls, case=case, repeat=repeat))
    return out


class ScoreRunTests(unittest.TestCase):
    def make(self, run=None, trials=None):
        folder = Path(tempfile.mkdtemp(prefix="evals-score-"))
        self.addCleanup(shutil.rmtree, folder, True)
        (folder / "run.json").write_text(json.dumps(run or run_json()), encoding="utf-8")
        (folder / "trials.jsonl").write_text(
            "".join(json.dumps(t) + "\n" for t in (perfect_trials() if trials is None else trials)), encoding="utf-8")
        return folder

    def test_complete_run(self):
        result = score.score_run(self.make())
        self.assertTrue(result["complete"])
        self.assertEqual((result["rule"], result["model"], result["repeats"]), ("cdpa_duration", "stub", 2))
        self.assertEqual(len(result["trials"]), 12)
        self.assertEqual(result["summary"]["alone"]["right"], 4)
        self.assertEqual(result["summary"]["tool"]["facts_matched"], 4)
        keys = [(t["case"], score.ARMS.index(t["arm"]), t["repeat"]) for t in result["trials"]]
        self.assertEqual(keys, sorted(keys))

    def test_incomplete_run(self):
        result = score.score_run(self.make(trials=perfect_trials()[:-1]))
        self.assertFalse(result["complete"])
        self.assertEqual(len(result["trials"]), 11)

    def test_wrong_examples_hash_is_refused(self):
        with self.assertRaisesRegex(ValueError, "examples.json has changed"):
            score.score_run(self.make(run=run_json(sha="0" * 64)))

    def test_duplicated_trial_is_refused(self):
        trials = perfect_trials()
        trials.append(trials[0])
        with self.assertRaisesRegex(ValueError, "appears twice"):
            score.score_run(self.make(trials=trials))

    def test_a_case_the_examples_do_not_have_is_refused(self):
        with self.assertRaises(ValueError):
            score.score_run(self.make(trials=[trial(case=99)]))

    def test_cli_writes_scores_and_exit_codes(self):
        folder = self.make()
        quiet = io.StringIO()
        self.addCleanup(setattr, sys, "stderr", sys.stderr)
        self.addCleanup(setattr, sys, "stdout", sys.stdout)
        sys.stdout = sys.stderr = quiet
        self.assertEqual(score.main([str(folder)]), 0)
        text = (folder / "scores.json").read_text(encoding="utf-8")
        self.assertTrue(text.endswith("}\n"))
        self.assertEqual(json.loads(text)["summary"]["tool"]["asked"], 4)
        bad = self.make(run=run_json(sha="0" * 64))
        self.assertEqual(score.main([str(bad)]), 2)
        self.assertEqual(score.main([str(folder / "nothing")]), 2)

    def test_script_runs_from_another_directory(self):
        folder = self.make()
        done = subprocess.run([sys.executable, str(HERE / "score.py"), str(folder)], cwd=tempfile.gettempdir(),
                              capture_output=True, text=True, timeout=60)
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("| Alone |", done.stdout)


if __name__ == "__main__":
    unittest.main()
