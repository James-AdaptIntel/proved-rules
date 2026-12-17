"""Tests for evals/questions/cdpa_duration.py: no model, no network."""

from __future__ import annotations

import copy
import json
import re
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))

from questions import cdpa_duration as q  # noqa: E402

CASES = json.loads((ROOT / "rules" / "cdpa_duration" / "examples.json").read_text(encoding="utf-8"))["cases"]

HEAD = (
    "This is a question about how long copyright lasts in the United Kingdom.\n\n"
    "Apply section 12 of the Copyright, Designs and Patents Act 1988 as it is in force today "
    "(the wording in force from 31 December 2020). Leave out the transitional provisions for "
    "older works. The work is a literary, dramatic, musical or artistic work. There is no "
    "Crown or Parliamentary copyright in it, and no international organisation owns its "
    "copyright. Some of the years below are in the future: take every one as a settled fact.\n\n"
)
TAIL = (
    "\n\nAt the end of which year does copyright in the work expire in the United Kingdom? "
    "If these facts do not yet fix a year, the answer is null.\n\n"
    "You may show your reasoning. End your reply with the answer as one JSON object in "
    'exactly this shape, and write nothing after it:\n\n{"expires_end_of": <year>}\n\n'
    "Replace <year> with a whole number, or with null if no year is fixed yet."
)
CASE_0 = HEAD + (
    "The work:\n"
    "- It was made in 1990.\n"
    "- It is not computer-generated.\n"
    "- It has never been made available to the public by an authorised act.\n"
    "- Its country of origin is the United Kingdom.\n\n"
    "The work has one author.\n"
    "- Author 1: Their identity has been known, or could be found by reasonable inquiry, since 1990. "
    "They died in 2000. They are a United Kingdom national."
) + TAIL
CASE_11 = HEAD + (
    "The work:\n"
    "- It was made in 1990.\n"
    "- It is not computer-generated.\n"
    "- It was first made available to the public, by an authorised act, in 1990.\n"
    "- Its country of origin is not the United Kingdom. In its country of origin, copyright in the "
    "work lasts until the end of 2050.\n\n"
    "The work has 2 authors.\n"
    "- Author 1: Their identity has been known, or could be found by reasonable inquiry, since 1990. "
    "They died in 2000. They are not a United Kingdom national.\n"
    "- Author 2: Their identity has been known, or could be found by reasonable inquiry, since 1990. "
    "They died in 1995. They are a United Kingdom national."
) + TAIL


class QuestionTests(unittest.TestCase):
    def test_every_case_renders_without_its_name_working_or_source(self):
        self.assertEqual(len(CASES), 39)
        for number, case in enumerate(CASES):
            text = q.question(case)
            for left_out in q.LEFT_OUT:
                value = case.get(left_out)
                if isinstance(value, str) and value:
                    self.assertNotIn(value, text, f"case {number}: {left_out}")
            self.assertEqual(len(set(q.question(c) for c in CASES)), 39)

    def test_case_0_exact_text(self):
        self.assertEqual(q.question(CASES[0]), CASE_0)

    def test_case_11_exact_text(self):
        self.assertEqual(q.question(CASES[11]), CASE_11)

    def test_facts_and_expected(self):
        for case in CASES:
            self.assertEqual(q.facts(case), {"work": case["work"], "authors": case["authors"]})
            self.assertEqual(q.expected(case), {"expires_end_of": case["expires_end_of"]})
        facts = q.facts(CASES[0])
        facts["authors"].clear()
        self.assertTrue(CASES[0]["authors"], "facts() hands back a copy")

    def test_unknown_field_is_refused(self):
        case = copy.deepcopy(CASES[0])
        case["note"] = "x"
        for function in (q.question, q.facts, q.expected):
            with self.assertRaises(ValueError):
                function(case)

    def test_uk_work_with_origin_term_is_refused(self):
        case = copy.deepcopy(CASES[0])
        case["work"]["origin_term"] = 2050
        with self.assertRaises(ValueError):
            q.question(case)

    def test_year_given_as_string_is_refused(self):
        case = copy.deepcopy(CASES[0])
        case["work"]["made"] = "1990"
        with self.assertRaises(ValueError):
            q.question(case)
        case = copy.deepcopy(CASES[0])
        case["authors"][0]["died"] = "2000"
        with self.assertRaises(ValueError):
            q.question(case)

    def test_fixed_wording_suggests_no_year(self):
        allowed = {"12", "1988", "31", "2020"}
        found = set(re.findall(r"\b\d{4}\b|\b\d+\b", q.ASK + q.INTRO))
        self.assertLessEqual(found, allowed)
        for case in CASES:
            answer = case["expires_end_of"]
            if answer is not None:
                self.assertNotIn(str(answer), q.ASK + q.INTRO)


if __name__ == "__main__":
    unittest.main()
