"""Tests for evals/score_arms.py: no model, no network."""

from __future__ import annotations

import contextlib
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import arms  # noqa: E402
import score_arms as sa  # noqa: E402

QUESTIONS = [
    {"id": "total", "type": "pence", "answer": 1000},
    {"id": "count", "type": "count", "answer": 3},
    {"id": "which", "type": "ids", "answer": ["A2", "A1"]},
    {"id": "zero", "type": "pence", "answer": 0},
    {"id": "missing", "type": "pence", "unknown": True, "why": "no figure"},
]
Q = {q["id"]: q for q in QUESTIONS}
GOOD = {"total": 1000, "count": 3, "which": ["A1", "A2"], "zero": 0, "missing": "unknown"}


def stages(prepare=(100, 10, 2.0), answer=(50, 5, 1.0)):
    return {name: {"input_tokens": i, "output_tokens": o, "wall_seconds": w}
            for name, (i, o, w) in (("prepare", prepare), ("answer", answer))}


def session(arm="A", repeat=1, answers=GOOD, calls=(), **more):
    reply = "Some working first.\n" + json.dumps({"answers": answers})
    return {"arm": arm, "repeat": repeat, "reply": reply, "stages": stages(),
            "tool_calls": [{"stage": s, "tool": t} for s, t in calls], "error": None, **more}


def run_main(argv):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = sa.main(argv)
    return code, out.getvalue(), err.getvalue()


class OutcomeTests(unittest.TestCase):
    def outcome(self, qid, given):
        return sa.outcome(Q[qid], {qid: given})

    def test_answers_to_a_question_with_an_answer(self):
        self.assertEqual(self.outcome("total", 1000), "established")
        self.assertEqual(self.outcome("total", 1000.0), "established")
        self.assertEqual(self.outcome("total", 999), "unsupported")
        self.assertEqual(self.outcome("total", "1000"), "unsupported")
        self.assertEqual(self.outcome("total", True), "unsupported")
        self.assertEqual(self.outcome("total", "unknown"), "gave_up")
        self.assertEqual(self.outcome("total", "Unknown"), "unsupported")
        self.assertEqual(self.outcome("zero", 0), "established")
        self.assertEqual(self.outcome("zero", None), "unsupported")

    def test_answers_to_a_question_with_no_answer(self):
        self.assertEqual(self.outcome("missing", "unknown"), "rightly_unknown")
        for value in (500, 0, None, "Unknown"):
            self.assertEqual(self.outcome("missing", value), "unsupported", value)

    def test_nothing_readable(self):
        self.assertEqual(sa.outcome(Q["total"], {"count": 3}), "no_answer")
        self.assertEqual(sa.outcome(Q["total"], None), "no_answer")

    def test_ids_in_any_order_but_exactly_the_right_ones(self):
        self.assertEqual(self.outcome("which", ["A1", "A2"]), "established")
        self.assertEqual(self.outcome("which", ["A2", "A1"]), "established")
        for value in (["A1", "A1", "A2"], ["A1"], ["A1", "A2", "A3"], ["A1", 2], "A1", 2, None):
            self.assertEqual(self.outcome("which", value), "unsupported", value)


class MatchesAndNearTests(unittest.TestCase):
    def test_matches(self):
        self.assertTrue(sa.matches(Q["count"], 3))
        self.assertFalse(sa.matches(Q["count"], "3"))
        self.assertTrue(sa.matches(Q["which"], ["A1", "A2"]))
        self.assertFalse(sa.matches(Q["which"], ["A1", 2]))

    def test_near_is_a_wrong_amount_within_one_percent(self):
        self.assertTrue(sa.near(Q["total"], 1005))
        self.assertTrue(sa.near(Q["total"], 995))
        self.assertFalse(sa.near(Q["total"], 1011))
        self.assertFalse(sa.near(Q["total"], 1000))

    def test_near_is_never_for_these(self):
        self.assertFalse(sa.near(Q["zero"], 0))
        self.assertFalse(sa.near(Q["zero"], 1))
        self.assertFalse(sa.near(Q["count"], 3.01))
        self.assertFalse(sa.near(Q["missing"], 5))
        self.assertFalse(sa.near(Q["total"], "1005"))
        self.assertFalse(sa.near(Q["total"], True))


class ScoreSessionTests(unittest.TestCase):
    def score(self, **kw):
        return sa.score_session(session(**kw), QUESTIONS)

    def test_reads_the_answers_from_the_end_of_the_reply(self):
        scored = self.score()
        self.assertTrue(scored["readable"])
        self.assertEqual(scored["established"], 4)
        self.assertEqual(scored["rightly_unknown"], 1)
        self.assertEqual(scored["outcomes"]["which"], "established")

    def test_a_reply_with_no_json_answers_nothing(self):
        scored = sa.score_session({**session(), "reply": "I do not know."}, QUESTIONS)
        self.assertFalse(scored["readable"])
        self.assertEqual(scored["no_answer"], len(QUESTIONS))

    def test_counts_add_up_and_near_is_only_among_the_unsupported(self):
        answers = {**GOOD, "total": 1005, "count": 4, "zero": "unknown", "missing": 7}
        scored = self.score(answers=answers)
        self.assertEqual(sum(scored[name] for name in sa.OUTCOMES), len(QUESTIONS))
        self.assertEqual((scored["established"], scored["unsupported"], scored["gave_up"]), (1, 3, 1))
        self.assertEqual(scored["near"], 1)

    def test_stage_costs_and_calls_by_stage(self):
        scored = self.score(calls=[("prepare", "sandbox"), ("prepare", "sandbox"), ("answer", "sandbox")], arm="B")
        self.assertEqual(scored["stages"]["prepare"]["tool_calls"], 2)
        self.assertEqual(scored["stages"]["prepare"]["by_tool"], {"sandbox": 2})
        self.assertEqual(scored["stages"]["answer"]["by_tool"], {"sandbox": 1})
        self.assertEqual(scored["stages"]["prepare"]["input_tokens"], 100)
        self.assertEqual(scored["stages"]["answer"]["wall_seconds"], 1.0)

    def test_calls_outside_the_arm(self):
        self.assertEqual(self.score(arm="A", calls=[("prepare", "sandbox")])["calls_outside_arm"], 1)
        self.assertEqual(self.score(arm="B", calls=[("answer", "motor_finance_redress")])["calls_outside_arm"], 1)
        everything = [("prepare", "sandbox"), ("answer", "motor_finance_redress"), ("answer", "motor_book_scenarios")]
        self.assertEqual(self.score(arm="D", calls=everything)["calls_outside_arm"], 0)

    def test_malformed_sessions_are_refused(self):
        def broken(**changes):
            return {**session(), **changes}

        def with_stage(**changes):
            s = stages()
            s["prepare"] = {**s["prepare"], **changes}
            return broken(stages=s)

        cases = [
            broken(arm="Z"), broken(repeat=0), broken(repeat=True), broken(stages=None),
            broken(stages={"prepare": stages()["prepare"]}),
            with_stage(input_tokens=-1), with_stage(input_tokens=1.5), with_stage(output_tokens=True),
            with_stage(wall_seconds=-0.1),
            broken(tool_calls=[{"tool": "sandbox"}]),
            broken(tool_calls=[{"stage": "later", "tool": "sandbox"}]),
        ]
        for case in cases:
            with self.assertRaises(ValueError, msg=case):
                sa.score_session(case, QUESTIONS)


class SummaryTests(unittest.TestCase):
    def scored_pair(self):
        slow = {**session(repeat=2), "stages": stages((300, 30, 4.0), (150, 15, 3.0))}
        first = session(repeat=1, calls=[("prepare", "x"), ("prepare", "x"), ("answer", "x")])
        return [sa.score_session(first, QUESTIONS), sa.score_session(slow, QUESTIONS)]

    def test_summarise_one_arm_over_two_sessions(self):
        summary = sa.summarise(self.scored_pair(), QUESTIONS)
        self.assertEqual(list(summary), ["A"])
        a = summary["A"]
        self.assertEqual((a["sessions"], a["to_find"], a["not_to_be_found"]), (2, 8, 2))
        self.assertEqual((a["established"], a["rightly_unknown"]), (8, 2))
        self.assertEqual(a["mean_cost"]["prepare"]["input_tokens"], 200)
        self.assertEqual(a["mean_cost"]["answer"]["wall_seconds"], 2.0)
        self.assertEqual(a["mean_cost"]["prepare"]["tool_calls"], 1.0)
        self.assertEqual(a["mean_cost"]["both"]["input_tokens"], 300)
        self.assertEqual(a["mean_cost"]["both"]["tool_calls"], 1.5)

    def test_arms_appear_in_order_and_only_if_present(self):
        scored = [sa.score_session(session(arm=arm), QUESTIONS) for arm in ("D", "B")]
        self.assertEqual(list(sa.summarise(scored, QUESTIONS)), ["B", "D"])

    def test_table_rows(self):
        scored = [sa.score_session(session(arm=arm), QUESTIONS) for arm in ("D", "B")]
        first, second = sa.table(sa.summarise(scored, QUESTIONS)).split("\n\n")
        self.assertEqual(len(first.splitlines()), 2 + 2)
        self.assertEqual(len(second.splitlines()), 2 + 3 * 2)
        for name in ("Preparing", "Answering", "Both"):
            self.assertEqual(second.count(name), 2)
        self.assertNotIn("not run as the arm is defined", sa.table(sa.summarise(scored, QUESTIONS)))

    def test_table_warns_only_about_calls_outside_the_arm(self):
        scored = [sa.score_session(session(arm="A", calls=[("prepare", "sandbox")]), QUESTIONS)]
        text = sa.table(sa.summarise(scored, QUESTIONS))
        self.assertIn("1 tool calls were to a tool", text)
        self.assertIn("not run as the arm is defined", text)


class ScoreRunTests(unittest.TestCase):
    REFERENCE = json.loads(arms.REFERENCE_PATH.read_text(encoding="utf-8"))

    def answers(self, arm):
        given = {q["id"]: "unknown" if q.get("unknown") else q["answer"] for q in self.REFERENCE["questions"]}
        if arm == "B":
            named = {q["name"]: q["id"] for q in self.REFERENCE["questions"]}
            given[named["as_made_total"]] += 1  # wrong, and within 1%
            given[named["uncovered_agreement"]] = 5  # a figure where nothing establishes one
        return given

    def sessions(self):
        return [{**session(arm=arm, answers=self.answers(arm)), "tool_calls": []} for arm in ("D", "B", "C", "A")]

    def make(self, tmp, sessions=None, run=None):
        folder = Path(tmp)
        run = run or arms.run_record(arms.load(), "made-up-model", repeats=1)
        (folder / "run.json").write_text(json.dumps(run), encoding="utf-8")
        if sessions is not False:
            lines = self.sessions() if sessions is None else sessions
            (folder / "sessions.jsonl").write_text("".join(json.dumps(s) + "\n" for s in lines), encoding="utf-8")
        return folder

    def test_complete_run(self):
        with tempfile.TemporaryDirectory() as tmp:
            result = sa.score_run(self.make(tmp))
        self.assertTrue(result["complete"])
        self.assertEqual([s["arm"] for s in result["sessions"]], ["A", "B", "C", "D"])
        known = sum(not q.get("unknown") for q in self.REFERENCE["questions"])
        total = len(self.REFERENCE["questions"])
        self.assertEqual(result["summary"]["A"]["established"], known)
        self.assertEqual(result["summary"]["A"]["rightly_unknown"], total - known)
        b = result["summary"]["B"]
        self.assertEqual((b["established"], b["unsupported"], b["near"]), (known - 1, 2, 1))
        self.assertEqual(b["rightly_unknown"], total - known - 1)

    def test_main_writes_scores_and_prints_the_table(self):
        with tempfile.TemporaryDirectory() as tmp:
            code, out, _ = run_main([str(self.make(tmp))])
            self.assertEqual(code, 0)
            self.assertTrue(json.loads((Path(tmp) / "scores.json").read_text(encoding="utf-8"))["complete"])
        self.assertIn("| Arm | Sessions |", out)
        self.assertNotIn("incomplete", out)

    def test_a_missing_session_makes_the_run_incomplete(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = self.make(tmp, self.sessions()[:-1])
            self.assertFalse(sa.score_run(folder)["complete"])
            code, out, _ = run_main([str(folder)])
        self.assertEqual(code, 0)
        self.assertIn("This run is incomplete", out)

    def test_a_session_twice_is_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = self.make(tmp, self.sessions() + self.sessions()[:1])
            with self.assertRaisesRegex(ValueError, "twice"):
                sa.score_run(folder)

    def test_a_session_the_run_did_not_promise_is_refused(self):
        extra = {**self.sessions()[0], "repeat": 2}
        with tempfile.TemporaryDirectory() as tmp, self.assertRaisesRegex(ValueError, "promises"):
            sa.score_run(self.make(tmp, self.sessions() + [extra]))

    def test_settings_that_make_no_sense_are_refused(self):
        for settings in ({"arms": ["A", "E"], "repeats": 1}, {"arms": [], "repeats": 1},
                         {"arms": ["A"], "repeats": 0}, {"arms": ["A"], "repeats": 10 ** 12}):
            run = {**arms.run_record(arms.load(), "made-up-model", repeats=1), "settings": settings}
            with tempfile.TemporaryDirectory() as tmp, self.assertRaises(ValueError, msg=settings):
                sa.score_run(self.make(tmp, run=run))

    def test_a_failed_session_counts_as_no_answers_and_out_of_the_costs(self):
        sessions = self.sessions()
        failed = {"arm": sessions[0]["arm"], "repeat": 1, "reply": None, "error": "the runner stopped"}
        with tempfile.TemporaryDirectory() as tmp:
            folder = self.make(tmp, [failed] + sessions[1:])
            result = sa.score_run(folder)
            code, out, _ = run_main([str(folder)])
        arm = result["summary"][failed["arm"]]
        self.assertEqual((arm["errors"], arm["no_answer"], arm["sessions_costed"], arm["mean_cost"]),
                         (1, len(self.REFERENCE["questions"]), 0, None))
        self.assertEqual(code, 0)
        self.assertIn("1 sessions failed", out)

    def test_a_session_without_costs_is_refused_unless_it_failed(self):
        bare = {key: value for key, value in self.sessions()[0].items() if key != "stages"}
        with tempfile.TemporaryDirectory() as tmp, self.assertRaisesRegex(ValueError, "no stages"):
            sa.score_run(self.make(tmp, [bare] + self.sessions()[1:]))

    def test_a_figure_too_large_to_be_true_is_refused(self):
        for stage_field, value in (("input_tokens", 10 ** 400), ("wall_seconds", 1e308)):
            broken = json.loads(json.dumps(self.sessions()[0]))
            broken["stages"]["answer"][stage_field] = value
            with tempfile.TemporaryDirectory() as tmp:
                code, _, err = run_main([str(self.make(tmp, [broken] + self.sessions()[1:]))])
            self.assertEqual(code, 2, stage_field)
            self.assertIn("refused", err)

    def test_changed_messages_are_said_and_not_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertTrue(sa.score_run(self.make(tmp))["messages_as_sent"])
        run = {**arms.run_record(arms.load(), "made-up-model", repeats=1), "ask_sha256": "0" * 64}
        with tempfile.TemporaryDirectory() as tmp:
            folder = self.make(tmp, run=run)
            self.assertFalse(sa.score_run(folder)["messages_as_sent"])
            code, out, _ = run_main([str(folder)])
        self.assertEqual(code, 0)
        self.assertIn("not the ones this run was sent", out)

    def test_a_changed_reference_is_refused(self):
        run = arms.run_record(arms.load(), "made-up-model", repeats=1)
        run["reference_sha256"] = "0" * 64
        with tempfile.TemporaryDirectory() as tmp, self.assertRaisesRegex(ValueError, "reference.json has changed"):
            sa.score_run(self.make(tmp, run=run))

    def test_a_run_of_another_study_is_refused(self):
        run = {**arms.run_record(arms.load(), "made-up-model", repeats=1), "study": "something_else"}
        with tempfile.TemporaryDirectory() as tmp, self.assertRaises(ValueError):
            sa.score_run(self.make(tmp, run=run))

    def test_missing_sessions_file_is_refused(self):
        with tempfile.TemporaryDirectory() as tmp, self.assertRaises(ValueError):
            sa.score_run(self.make(tmp, sessions=False))

    def test_main_without_a_folder_is_a_usage_error(self):
        code, _, err = run_main([])
        self.assertEqual(code, 2)
        self.assertIn("usage", err)


if __name__ == "__main__":
    unittest.main()
