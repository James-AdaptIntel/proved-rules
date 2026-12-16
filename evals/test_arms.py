"""Tests for evals/arms.py and the Node files behind it (evals/motor_book): no model, no network."""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))

import arms  # noqa: E402

BOOK_DIR = HERE / "motor_book"
REFERENCE = json.loads((BOOK_DIR / "reference.json").read_text(encoding="utf-8"))
PUBLISHED = json.loads((ROOT / "studies" / "motor_finance_book" / "sensitivity.json").read_text(encoding="utf-8"))
WHYS = [q["why"] for q in REFERENCE["questions"] if q.get("unknown")]


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def node(*args, stdin=None):
    return subprocess.run(["node", *args], cwd=ROOT, input=stdin, capture_output=True, text=True, timeout=300)


def scenario_tool(call):
    done = node(str(BOOK_DIR / "scenario_tool.mjs"), stdin=json.dumps(call))
    return done.returncode, json.loads(done.stdout)


def answer_of(name):
    return next(q["answer"] for q in REFERENCE["questions"] if q["name"] == name)


class ReferenceTests(unittest.TestCase):
    def test_the_committed_files_are_what_the_generator_makes(self):
        done = node(str(BOOK_DIR / "reference.mjs"), "--check")
        self.assertEqual(done.returncode, 0, done.stderr)

    def test_both_kinds_of_question_and_never_both_in_one(self):
        known = [q for q in REFERENCE["questions"] if "answer" in q]
        unknown = [q for q in REFERENCE["questions"] if q.get("unknown")]
        self.assertTrue(known)
        self.assertTrue(unknown)
        for q in unknown:
            self.assertIs(q["unknown"], True)
            self.assertTrue(q["why"])
        for q in REFERENCE["questions"]:
            self.assertFalse("answer" in q and ("unknown" in q or "why" in q), q["id"])

    def test_ids_are_unique_and_types_are_known(self):
        ids = [q["id"] for q in REFERENCE["questions"]]
        self.assertEqual(len(ids), len(set(ids)))
        for q in REFERENCE["questions"]:
            self.assertIn(q["type"], ("pence", "count", "ids"))

    def test_the_book_is_the_one_the_reference_describes(self):
        raw = (BOOK_DIR / "book.json").read_bytes()
        self.assertEqual(REFERENCE["book"]["sha256"], sha(raw))
        book = json.loads(raw)
        self.assertEqual(len(book), REFERENCE["book"]["size"])
        for entry in book:
            self.assertEqual(set(entry), {"id", "facts"})

    def test_it_agrees_with_the_published_study(self):
        self.assertEqual(REFERENCE["book"]["seed"], PUBLISHED["book"]["seed"])
        plain = {row["key"]: row["plain"] for row in PUBLISHED["scenarios"]}
        for asked in REFERENCE["scenarios_asked"]:
            self.assertEqual(asked["plain"], plain[asked["key"]], asked["key"])


class MessageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.loaded = arms.load()
        cls.ask = arms.ask_message(REFERENCE)
        cls.prepare = arms.prepare_message(cls.loaded)

    def test_ask_holds_every_question_and_ends_with_the_shape(self):
        for q in REFERENCE["questions"]:
            self.assertIn(f"[{q['id']}]", self.ask)
            self.assertIn(q["text"], self.ask)
        shape = self.ask[self.ask.rindex('{"answers"'):]
        for q in REFERENCE["questions"]:
            self.assertIn(f'"{q["id"]}"', shape)
        self.assertTrue(self.ask.endswith("}}"))

    def test_ask_leaks_no_reference_answer(self):
        for why in WHYS:
            self.assertNotIn(why, self.ask)
        for number, q in enumerate(REFERENCE["questions"], start=1):
            # A question's name says what its answer is about, so a model sees only its number.
            self.assertEqual(q["id"], f"q{number}")
            self.assertNotIn(q["name"], self.ask)
        for q in REFERENCE["questions"]:
            if isinstance(q.get("answer"), int) and len(str(abs(q["answer"]))) >= 5:
                self.assertNotIn(str(q["answer"]), self.ask, q["id"])

    def test_prepare_holds_the_book_the_rule_page_and_the_sources(self):
        self.assertIn(self.loaded["book"].strip(), self.prepare)
        page = (ROOT / "rules" / arms.RULE / "README.md").read_text(encoding="utf-8").strip()
        self.assertIn(page, self.prepare)
        for name in arms.SOURCE_FILES:
            self.assertIn(name, self.prepare)

    def test_prepare_holds_no_question_and_no_answer(self):
        for q in REFERENCE["questions"]:
            self.assertNotIn(q["text"], self.prepare)
        for why in WHYS:
            self.assertNotIn(why, self.prepare)


class ArmDefinitionTests(unittest.TestCase):
    def test_tools_in_each_arm(self):
        definitions = arms.arm_definitions(PUBLISHED)
        names = {arm: [t["name"] for t in definitions[arm]["tools"]] for arm in arms.ARMS}
        self.assertEqual(names, {
            "A": [],
            "B": ["sandbox"],
            "C": ["sandbox", "motor_finance_redress"],
            "D": ["sandbox", "motor_finance_redress", "motor_book_scenarios"],
        })
        for before, after in zip(arms.ARMS, arms.ARMS[1:]):
            self.assertTrue(set(names[before]) < set(names[after]))

    def test_the_scenario_tool_offers_the_studys_scenarios_in_order(self):
        tool = arms.arm_definitions(PUBLISHED)["D"]["tools"][-1]
        offered = tool["inputSchema"]["properties"]["scenarios"]["items"]["enum"]
        self.assertEqual(offered, [row["key"] for row in PUBLISHED["scenarios"]])


class KitTests(unittest.TestCase):
    def test_write_kit_writes_everything_and_hides_the_answers(self):
        with tempfile.TemporaryDirectory() as tmp:
            arms.write_kit(Path(tmp), "made-up-model")
            out = Path(tmp)
            for name in ("kit/prepare.md", "kit/ask.md", "kit/arms.json", "kit/sandbox/rule_page.md",
                         "kit/sandbox/facts_schema.json", "kit/sandbox/book.json", "run.json"):
                self.assertTrue((out / name).is_file(), name)
            run = json.loads((out / "run.json").read_text(encoding="utf-8"))
            self.assertEqual(run["study"], arms.STUDY)
            self.assertEqual(run["model"]["name"], "made-up-model")
            self.assertEqual(run["settings"]["arms"], ["A", "B", "C", "D"])
            self.assertEqual(run["settings"]["repeats"], 3)
            self.assertEqual(run["reference_sha256"], sha((BOOK_DIR / "reference.json").read_bytes()))
            self.assertEqual(run["ask_sha256"], sha(arms.ask_message(REFERENCE).encode("utf-8")))
            self.assertEqual(run["prepare_sha256"], sha(arms.prepare_message(arms.load()).encode("utf-8")))
            for path in out.rglob("*"):
                if path.is_file():
                    text = path.read_text(encoding="utf-8")
                    for why in WHYS:
                        self.assertNotIn(why, text, str(path))

    def test_a_second_kit_in_the_same_folder_is_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            arms.write_kit(Path(tmp), "made-up-model")
            with self.assertRaises(ValueError):
                arms.write_kit(Path(tmp), "made-up-model")

    def test_main_without_a_model_is_a_usage_error(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stderr(io.StringIO()) as err:
            self.assertEqual(arms.main(["--kit", tmp]), 2)
        self.assertIn("usage", err.getvalue())


class ScenarioToolTests(unittest.TestCase):
    def test_one_scenario_gives_as_made_first_and_agrees_with_the_reference(self):
        code, result = scenario_tool({"scenarios": ["high_commission_55_and_26"]})
        self.assertEqual(code, 0)
        as_made, changed = result["scenarios"]
        self.assertEqual(as_made["key"], "as_made")
        self.assertEqual(changed["key"], "high_commission_55_and_26")
        self.assertEqual(as_made["total_redress_pence"], answer_of("as_made_total"))
        differing = [e["id"] for e in changed["each_agreement"] if e.get("differs_from_rules_as_made")]
        self.assertEqual(changed["moved"], len(differing))
        self.assertEqual(changed["moved"], answer_of("high_commission_moved"))
        self.assertEqual(set(differing), set(answer_of("high_commission_moved_ids")))

    def test_a_scenario_that_leaves_no_figure_has_no_total(self):
        code, result = scenario_tool({"scenarios": ["liability_rules_quashed"]})
        self.assertEqual(code, 0)
        as_made, quashed = result["scenarios"]
        self.assertGreater(quashed["no_figure"], 0)
        for field in ("total_redress_pence", "change_pence", "change_percent"):
            self.assertIsNone(quashed[field], field)
            self.assertIsNotNone(as_made[field], field)
        self.assertIn("no figure", quashed["no_total_because"])
        self.assertNotIn("no_total_because", as_made)

    def test_a_bad_call_gives_an_error_and_exit_code_1(self):
        for call in ({"scenarios": ["no_such_scenario"]}, {"scenarios": [], "colour": "red"}):
            code, result = scenario_tool(call)
            self.assertEqual(code, 1, call)
            self.assertIsInstance(result["error"], str)


if __name__ == "__main__":
    unittest.main()
