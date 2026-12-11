"""check_figures.py refuses a number or a comparison that does not trace to the words."""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

import check_figures  # noqa: E402
import check_quotations  # noqa: E402

# ---- a small rule made up for the purpose --------------------------------------------------

MODEL = """# A made-up limit: "earnings have exceeded £204".
import Base

def over(+pence: Nat) -> Bool:
  Nat.is_lt(20400n, pence)
"""

CASES = [{"name": "a penny under", "pence": 20399}, {"name": "exactly", "pence": 20400},
         {"name": "a penny over", "pence": 20401}]

ENTRY = {
    "in": "over", "code": "Nat.is_lt(20400n, pence)", "quote": "earnings have exceeded £204",
    "figure": "£204", "unit": "pence", "set_by": {"instrument": "Made-up Order 2026", "date": "2026-04-06"},
    "words": "exceeded", "of": "pence",
    "edges": {"field": "pence", "below": "a penny under", "at": "exactly", "above": "a penny over"},
}


def rule_with(tmp_path: Path, model: str = MODEL, entries=None, allow=(), on_file=(), cases=CASES, helpers=None) -> Path:
    rule = tmp_path / "made_up"
    rule.mkdir(exist_ok=True)
    (rule / "MODEL.bend").write_text(model)
    (rule / "figures.json").write_text(json.dumps(
        {"entries": [ENTRY] if entries is None else entries, "allow": list(allow), "helpers": helpers or {}}))
    (rule / "examples.json").write_text(json.dumps({"cases": cases}))
    (rule / "rule.json").write_text(json.dumps({"figures_on_file": list(on_file)}))
    return rule


def problems(rule: Path) -> str:
    return "\n".join(check_figures.check_rule(rule)[0])


def test_the_made_up_rule_passes(tmp_path):
    assert problems(rule_with(tmp_path)) == ""


@pytest.mark.parametrize("old, new, expected", [
    ("20400n", "2040000n", "the code holds [2040000]"),
    ("20400n", "204n", "the code holds [204]"),
    ("Nat.is_lt(20400n, pence)", "Nat.is_le(20400n, pence)", "the code reads >=, and the words give >"),
    ("Nat.is_lt(20400n, pence)", "Nat.is_lt(pence, 20400n)", "the code reads <, and the words give >"),
    ("Nat.is_lt(20400n, pence)", "Bool.not(Nat.is_lt(20400n, pence))", "the code reads <=, and the words give >"),
])
def test_a_planted_mistake_in_the_model_is_refused(tmp_path, old, new, expected):
    # The mistake is made in the model and in the entry's own copy of the code, as it would be
    # by someone who updated the annotation to match and left the words alone.
    entry = {**ENTRY, "code": ENTRY["code"].replace(old, new) if old in ENTRY["code"] else ENTRY["code"]}
    if new.startswith("Bool.not"):
        entry["code"] = ENTRY["code"]
    rule = rule_with(tmp_path, model=MODEL.replace(old, new), entries=[entry])
    assert expected in problems(rule)


def test_a_mistake_in_the_model_alone_leaves_the_code_untraced(tmp_path):
    found = problems(rule_with(tmp_path, model=MODEL.replace("20400n", "2040000n")))
    assert "stands 0 time(s)" in found
    assert "the number 2040000 is traced to nothing" in found
    assert "the comparison is_lt is traced to nothing" in found


def test_a_figure_with_no_annotation_is_refused(tmp_path):
    found = problems(rule_with(tmp_path, model=MODEL + "\ndef rate() -> Nat:\n  8645n\n"))
    assert "the number 8645 is traced to nothing" in found


def test_a_comparison_with_no_annotation_is_refused(tmp_path):
    found = problems(rule_with(tmp_path, model=MODEL + "\ndef same(a: Nat, b: Nat) -> Bool:\n  Nat.is_eq(a, b)\n"))
    assert "the comparison is_eq is traced to nothing" in found


def test_a_call_of_a_named_helper_needs_an_entry(tmp_path):
    model = MODEL + "\ndef late(a: Date, b: Date) -> Bool:\n  before(a, b)\n"
    found = problems(rule_with(tmp_path, model=model, helpers={"before": "<"}))
    assert "the comparison before is traced to nothing" in found


def test_0_and_1_need_no_entry_and_comments_hold_no_numbers(tmp_path):
    model = MODEL + "\n# 999 and Nat.is_lt(a, 999n) in a comment\ndef none() -> Nat:\n  Nat.add(0n, 1n)\n"
    assert problems(rule_with(tmp_path, model=model)) == ""


def test_an_allowed_passage_needs_a_reason_and_something_to_allow(tmp_path):
    model = MODEL + "\ndef weeks() -> Nat:\n  52n\n"
    assert problems(rule_with(tmp_path, model=model,
                              allow=[{"in": "weeks", "code": "52n", "reason": "Weeks in a year."}])) == ""
    assert 'needs a "reason"' in problems(rule_with(tmp_path, model=model, allow=[{"in": "weeks", "code": "52n"}]))
    assert "allows nothing" in problems(rule_with(tmp_path, model=model, allow=[
        {"in": "weeks", "code": "52n", "reason": "Weeks."}, {"in": "over", "code": "pence", "times": 2, "reason": "x"}]))


def test_a_figure_not_in_the_passage_is_refused(tmp_path):
    entry = {**ENTRY, "quote": "earnings have exceeded £2,040"}
    assert "does not hold the figure" in problems(rule_with(tmp_path, entries=[entry]))


@pytest.mark.parametrize("passage, figure, held", [
    ("a limit of £204.", "£204", True),
    ("a limit of £204,000", "£204", False),
    ("a limit of £204.50", "£204", False),
    ("the 17th day", "7th", False),
    ("a period of 170 years", "70 years", False),
    ("a period of 70 years", "70 years", True),
])
def test_a_figure_is_not_read_out_of_a_longer_one(passage, figure, held):
    assert check_figures.holds(passage, figure) is held


def test_more_than_is_not_read_out_of_no_more_than():
    with pytest.raises(check_figures.Bad):
        check_figures.gives({"words": "more than"}, ["no more than 13 months after"])
    assert check_figures.gives({"words": "no more than"}, ["no more than 13 months after"]) == "<="


def test_words_outside_the_table_need_what_they_mean_and_why():
    entry = {"words": "before the end of the period"}
    passage = ["known before the end of the period"]
    with pytest.raises(check_figures.Bad):
        check_figures.gives(entry, passage)
    assert check_figures.gives({**entry, "means": "<=", "why": "Years."}, passage) == "<="
    with pytest.raises(check_figures.Bad):
        check_figures.gives({"words": "exceeded", "means": ">="}, ["have exceeded"])


@pytest.mark.parametrize("figure, unit, expected", [
    ("£204", "pence", [20400]),
    ("£86.45", "pence", [8645]),
    ("£85,000", "thousand_pounds", [85]),
    ("£2 million", "millions", [2]),
    ("£30,260", "sum", [30, 260, 0]),
    ("70 years", "years", [70]),
    ("a week", "days", [7]),
    ("five Business days", "count", [5]),
    ("35th", "count", [35]),
    ("39%", "percent", [39]),
    ("4.20", "hundredths", [420]),
    ("21st March 2016", "date", [2016, 3, 21]),
    ("7 October 2024", "date_from_2000", [24, 10, 7]),
    ("24.2", "thousandths_left", [758]),
    ("10%", "one_in", [10]),
])
def test_a_figure_is_put_into_the_unit_of_the_code(figure, unit, expected):
    assert check_figures.converted(figure, unit) == expected


def test_a_count_of_time_must_say_its_unit():
    with pytest.raises(check_figures.Bad):
        check_figures.converted("70 years", "days")


def test_money_must_name_the_instrument_and_the_day(tmp_path):
    entry = {key: value for key, value in ENTRY.items() if key != "set_by"}
    assert '"set_by" needs' in problems(rule_with(tmp_path, entries=[entry]))


DATE_MODEL = """import Base
def early(year: Nat, month: Nat, day: Nat) -> Bool:
  Bool.or(Nat.is_lt(year, 2024n), Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n), Bool.and(Nat.is_eq(month, 10n), Nat.is_lt(day, 7n)))))
"""

DATE_ENTRY = {
    "in": "early", "code": DATE_MODEL.splitlines()[2].strip(), "quote": "made before 7 October 2024",
    "figure": "7 October 2024", "unit": "date", "words": "before", "no_edges": "Made up.",
}


def test_a_date_compared_field_by_field_passes(tmp_path):
    assert problems(rule_with(tmp_path, model=DATE_MODEL, entries=[DATE_ENTRY])) == ""


@pytest.mark.parametrize("old, new, expected", [
    ("Nat.is_lt(day, 7n)", "Nat.is_le(day, 7n)", "the code reads <=, and the words give <"),
    ("Nat.is_lt(day, 7n)", "Nat.is_lt(day, 8n)", "not the date the figure gives"),
    ("Nat.is_eq(month, 10n)", "Nat.is_eq(month, 11n)", "do not agree"),
])
def test_a_planted_mistake_in_a_date_is_refused(tmp_path, old, new, expected):
    entry = {**DATE_ENTRY, "code": DATE_ENTRY["code"].replace(old, new)}
    rule = rule_with(tmp_path, model=DATE_MODEL.replace(old, new), entries=[entry])
    assert expected in problems(rule)


def test_one_more_for_the_day_after_the_last_day_of_a_period(tmp_path):
    model = "import Base\ndef inside(d: Date) -> Bool:\n  before(d, Date{2024n, 11n, 2n})\n"
    entry = {"in": "inside", "code": "before(d, Date{2024n, 11n, 2n})", "quote": "ending with 1 November 2024",
             "figure": "1 November 2024", "unit": "date", "words": "ending with", "of": "d", "one_more": True,
             "why": "Made up.", "no_edges": "Made up."}
    assert problems(rule_with(tmp_path, model=model, entries=[entry], helpers={"before": "<"})) == ""
    assert "cannot read <=" in problems(rule_with(tmp_path, model=model, entries=[entry], helpers={"before": "<="}))
    assert "the code holds" in problems(rule_with(tmp_path, model=model.replace("2n}", "3n}"), helpers={"before": "<"},
                                                  entries=[{**entry, "code": "before(d, Date{2024n, 11n, 3n})"}]))


def test_one_more_than_a_count(tmp_path):
    model = "import Base\ndef fluctuates(changes: Nat) -> Bool:\n  Nat.is_le(2n, changes)\n"
    entry = {"in": "fluctuates", "code": "Nat.is_le(2n, changes)", "quote": "has changed more than once",
             "figure": "once", "unit": "count", "words": "more than", "of": "changes", "one_more": True,
             "why": "Made up.", "no_edges": "Made up."}
    assert problems(rule_with(tmp_path, model=model, entries=[entry])) == ""
    strict = model.replace("is_le", "is_lt")
    assert "cannot read >" in problems(rule_with(tmp_path, model=strict, entries=[
        {**entry, "code": "Nat.is_lt(2n, changes)"}]))


def test_a_figure_in_no_source_is_warned_of_and_only_if_never_used(tmp_path):
    on_file = [{"name": "rate_pence", "value": 8645}]
    entry = {"on_file": "rate_pence", "not_in_sources": "Made up."}
    rule = rule_with(tmp_path, entries=[ENTRY, entry], on_file=on_file)
    assert problems(rule) == ""
    assert "rate_pence is in no source" in check_figures.check_rule(rule)[2][0]
    used = [{**on_file[0], "used_when_left_out": True}]
    assert "only for a figure on file that the rule never uses" in problems(
        rule_with(tmp_path, entries=[ENTRY, entry], on_file=used))


def test_a_figure_on_file_needs_an_entry_that_matches(tmp_path):
    on_file = [{"name": "limit_pence", "value": 20400}]
    assert "has no entry" in problems(rule_with(tmp_path, on_file=on_file))
    entry = {key: ENTRY[key] for key in ("quote", "figure", "unit", "set_by")} | {"on_file": "limit_pence"}
    assert problems(rule_with(tmp_path, entries=[ENTRY, entry], on_file=on_file)) == ""
    wrong = [{"name": "limit_pence", "value": 2040000}]
    assert "rule.json holds 2040000" in problems(rule_with(tmp_path, entries=[ENTRY, entry], on_file=wrong))


# ---- the worked examples at the edges -------------------------------------------------------


def test_a_threshold_needs_edges_or_a_reason(tmp_path):
    entry = {key: value for key, value in ENTRY.items() if key != "edges"}
    assert "a threshold needs" in problems(rule_with(tmp_path, entries=[entry]))
    assert problems(rule_with(tmp_path, entries=[{**entry, "no_edges": "Made up."}])) == ""


@pytest.mark.parametrize("side", ["below", "at", "above"])
def test_each_side_of_a_threshold_needs_a_case(tmp_path, side):
    edges = {key: value for key, value in ENTRY["edges"].items() if key != side}
    assert f'"edges" {side}' in problems(rule_with(tmp_path, entries=[{**ENTRY, "edges": edges}]))
    excused = {**edges, side: {"none": "Made up."}}
    assert problems(rule_with(tmp_path, entries=[{**ENTRY, "edges": excused}])) == ""


def test_a_case_that_is_not_on_the_edge_is_refused(tmp_path):
    cases = [CASES[0], {"name": "exactly", "pence": 20402}, CASES[2]]
    assert 'edges at: "exactly" has pence 20402, not 20400' in problems(rule_with(tmp_path, cases=cases))


def test_an_edge_can_be_set_from_another_input_and_by_dates(tmp_path):
    entry = {**ENTRY, "edges": {"field": "paid", "base": "made", "offset": 1,
                                "below": "a", "at": "b", "above": "c"}}
    cases = [{"name": name, "made": "2025-02-27", "paid": paid}
             for name, paid in (("a", "2025-02-27"), ("b", "2025-02-28"), ("c", "2025-03-01"))]
    assert problems(rule_with(tmp_path, entries=[entry], cases=cases)) == ""


# ---- planted in a copy of a rule of the library ---------------------------------------------


def copy_of(tmp_path: Path, name: str, file: str, old: str, new: str) -> Path:
    # Placed as in the library, so that "../../base/DATE.bend" is found.
    rule = tmp_path / "rules" / name
    shutil.copytree(ROOT / "rules" / name, rule, ignore=shutil.ignore_patterns("reviews", "__pycache__"))
    shutil.copytree(ROOT / "base", tmp_path / "base", ignore=shutil.ignore_patterns("__pycache__"))
    text = (rule / file).read_text()
    assert old in text, f"{old!r} is no longer in {name}/{file}"
    (rule / file).write_text(text.replace(old, new, 1))
    return rule


@pytest.mark.parametrize("name", sorted(p.name for p in (ROOT / "rules").iterdir() if p.is_dir()))
def test_every_rule_of_the_library_passes(name):
    assert problems(ROOT / "rules" / name) == ""


@pytest.mark.parametrize("name, file, old, new", [
    ("cdpa_duration", "MODEL.bend", "Nat.add(70n, year)", "Nat.add(69n, year)"),
    ("cdpa_duration", "MODEL.bend", "Nat.is_le(first, seventy_years_from(made))",
     "Nat.is_lt(first, seventy_years_from(made))"),
    ("cdpa_duration", "MODEL.bend", "def fifty_years_from(year: Nat) -> Nat:\n",
     "def grace() -> Nat:\n  25n\n\ndef fifty_years_from(year: Nat) -> Nat:\n"),
    ("carers_allowance_earnings", "rule.json", "20400", "2040000"),
    ("carers_allowance_earnings", "MODEL.bend", "Nat.is_le(Nat.mul(den, 1n+limit), num)",
     "Nat.is_le(Nat.mul(den, limit), num)"),
    ("app_scam_reimbursement", "MODEL.bend", "Nat.mul(85n, ", "Nat.mul(850n, "),
])
def test_a_mistake_planted_in_a_rule_of_the_library_is_refused(tmp_path, name, file, old, new):
    assert problems(copy_of(tmp_path, name, file, old, new))


# ---- ways found past an earlier draft of the check -------------------------------------------


def test_the_figure_cannot_be_named_as_the_thing_compared(tmp_path):
    # The comparison turned round, with "of" moved to the figure so that the words still fit.
    reversed_code = "Nat.is_lt(pence, 20400n)"
    entry = {**ENTRY, "code": reversed_code, "of": "20400n"}
    rule = rule_with(tmp_path, model=MODEL.replace(ENTRY["code"], reversed_code), entries=[entry])
    assert "not the figure" in problems(rule)


@pytest.mark.parametrize("words, passage, figure", [
    ("more than", "not exceeding £100 or more than £30,000", "£100"),
    ("not exceeding", "not exceeding £100 or more than £30,000", "£30,000"),
    ("after", "on or after 11th June 2010", None),
    ("less than", "less than or equal to the percentile", None),
])
def test_words_cannot_be_borrowed(words, passage, figure):
    with pytest.raises(check_figures.Bad):
        check_figures.gives({"words": words}, [passage], figure)


@pytest.mark.parametrize("words, passage, figure", [
    ("not exceeding", "not exceeding £100 or more than £30,000", "£100"),
    ("more than", "not exceeding £100 or more than £30,000", "£30,000"),
    ("at least", "at least: (a) 39% of the charge; and (b) 10% of the credit", "10%"),
    ("or less", "commission of £150 or less", "£150"),
])
def test_words_said_of_their_own_figure_are_read(words, passage, figure):
    assert check_figures.gives({"words": words}, [passage], figure)


def test_two_nots_are_none(tmp_path):
    code = "Bool.not(Bool.not(Nat.is_lt(20400n, pence)))"
    assert problems(rule_with(tmp_path, model=MODEL.replace(ENTRY["code"], code))) == ""


def test_an_addition_of_one_needs_a_reason(tmp_path):
    model = MODEL + "\ndef later(year: Nat) -> Nat:\n  Nat.add(7n, 1n+year)\n"
    assert "an addition of one is traced to nothing" in problems(rule_with(tmp_path, model=model))


def test_figures_stand_in_the_order_the_code_holds_them():
    entry = {"figure": ["52", "12"], "unit": "count"}
    with pytest.raises(check_figures.Bad):
        check_figures.expected(entry, ["multiplying by 12 and dividing by 52"])
    assert check_figures.expected({**entry, "figure": ["12", "52"]},
                                  ["multiplying by 12 and dividing by 52"]) == [12, 52]


def test_a_table_is_counted_from_its_first_year():
    entry = {"code": "Nat.sub(year, 2015n)", "figure": "2015", "unit": "count"}
    with pytest.raises(check_figures.Bad):
        check_figures.expected(entry, ["2014 £56,000 2015 £60,000"])


def test_one_more_is_only_for_a_comparison():
    entry = {"figure": "35th", "unit": "count", "one_more": True, "why": "Made up."}
    with pytest.raises(check_figures.Bad):
        check_figures.expected(entry, ["the end of the 35th Business day"])


def test_a_date_is_compared_by_year_then_month_then_day(tmp_path):
    swapped = DATE_MODEL.replace("(month, 10n)", "(DAY, 10n)").replace("(day, 7n)", "(month, 7n)").replace("DAY", "day")
    entry = {**DATE_ENTRY, "code": swapped.splitlines()[2].strip()}
    assert "its year, then its month" in problems(rule_with(tmp_path, model=swapped, entries=[entry]))


def test_money_inputs_in_pence_are_set_against_the_line_in_pence(tmp_path):
    entry = {**ENTRY, "unit": "pounds", "edges": {**ENTRY["edges"], "field": "price_pence"}}
    assert 'say "input_unit": "pence"' in "\n".join(check_figures.edge_problems(entry, {}))


@pytest.mark.parametrize("name, old, new", [
    ("section_75_cca", "Nat.is_le(months, 3n)", "Nat.is_le(3n, months)"),
    ("cdpa_duration", "Nat.add(70n, year)", "Nat.add(70n, 1n+year)"),
    ("carers_allowance_earnings", "Amount{Nat.mul(12n, pence), 52n}", "Amount{Nat.mul(52n, pence), 12n}"),
])
def test_a_mistake_is_refused_even_when_the_entry_is_changed_to_match(tmp_path, name, old, new):
    rule = copy_of(tmp_path, name, "MODEL.bend", old, new)
    record = json.loads((rule / "figures.json").read_text())
    for entry in record["entries"]:
        if old in entry.get("code", ""):
            entry["code"] = entry["code"].replace(old, new)
            if entry.get("of") == "months":
                entry["of"] = "3n"
            if entry.get("figure") == ["12", "52"]:
                entry["figure"] = ["52", "12"]
    (rule / "figures.json").write_text(json.dumps(record))
    assert problems(rule)


# ---- the quotations -------------------------------------------------------------------------


def test_every_quote_in_figures_json_is_checked_against_the_sources(tmp_path):
    rule = rule_with(tmp_path, entries=[ENTRY, {**ENTRY, "quote": ["a second passage"]}])
    found = [quotation.text for quotation in check_quotations.quotations_in(rule)[0]
             if quotation.file == "figures.json"]
    assert found == ["earnings have exceeded £204", "a second passage"]


# ---- base/, the code rules share ------------------------------------------------------------

SHARED = """import Base

def earlier(a: Nat, b: Nat) -> Bool:
  Nat.is_lt(a, b)

def weekend(weekday: Nat) -> Bool:
  Nat.is_le(5n, weekday)

def business(weekday: Nat) -> Bool:
  Bool.not(weekend(weekday))
"""
SHARED_FIGURES = {"helpers": {"earlier": "<"}, "entries": [], "allow": [
    {"in": "earlier", "code": "Nat.is_lt(a, b)", "reason": "The order of two days."},
    {"in": "weekend", "code": "Nat.is_le(5n, weekday)", "reason": "Days from Monday 0.", "quoted_by_each_user": True},
]}
BORROWER = """import Base
import ../../base/DATE.bend as D

def late(day: Nat, due: Nat) -> Bool:
  D.earlier(due, day)
"""
LATE = {"in": "late", "code": "D.earlier(due, day)", "quote": "paid after the due day", "words": "after", "of": "day",
        "no_edges": "Made up."}
WEEKEND = {"in": "D.weekend", "code": "Nat.is_le(5n, weekday)", "quote": "not a Saturday or Sunday",
           "words": "Saturday or Sunday", "means": ">=", "of": "weekday", "why": "Made up.", "no_edges": "Made up."}


def library_with(tmp_path: Path, model: str = BORROWER, entries=(LATE,), allow=(), shared=SHARED,
                 figures=SHARED_FIGURES) -> tuple[Path, Path]:
    """A base/ and one rule that imports it, placed as in the library."""
    base, rules = tmp_path / "base", tmp_path / "rules"
    base.mkdir(parents=True)
    rules.mkdir()
    (base / "DATE.bend").write_text(shared)
    (base / "figures.json").write_text(json.dumps(figures))
    (base / "LEMMAS.bend").write_text("def unused() -> Nat:\n  99n\n")
    return rule_with(rules, model=model, entries=list(entries), allow=allow, cases=[]), base


def test_a_rule_traces_its_calls_of_a_shared_comparison(tmp_path):
    rule, base = library_with(tmp_path)
    assert problems(rule) == "" and problems(base) == ""


def test_a_shared_comparison_called_with_no_entry_is_refused(tmp_path):
    assert "the comparison D.earlier is traced to nothing" in problems(library_with(tmp_path, entries=[])[0])


def test_a_shared_comparison_turned_round_is_refused(tmp_path):
    code = "D.earlier(day, due)"
    rule, _ = library_with(tmp_path, model=BORROWER.replace(LATE["code"], code), entries=[{**LATE, "code": code}])
    assert "the code reads <, and the words give >" in problems(rule)


def test_a_number_added_to_base_needs_a_reason_there(tmp_path):
    _, base = library_with(tmp_path, shared=SHARED + "\ndef grace() -> Nat:\n  14n\n")
    assert "the number 14 is traced to nothing: DATE.bend" in problems(base)


def test_base_has_reasons_and_no_entries_of_its_own(tmp_path):
    _, base = library_with(tmp_path, figures={**SHARED_FIGURES, "entries": [WEEKEND]})
    assert "no source of its own" in problems(base)


def test_a_rule_that_uses_business_days_must_quote_its_source_for_the_weekend(tmp_path):
    model = BORROWER + "\ndef open_on(weekday: Nat) -> Bool:\n  D.business(weekday)\n"
    assert 'give an entry with "in": "D.weekend"' in problems(library_with(tmp_path / "a", model=model)[0])
    assert problems(library_with(tmp_path / "b", model=model, entries=[LATE, WEEKEND])[0]) == ""


@pytest.mark.parametrize("called, added", [
    ("D.weekend", ""),
    ("D.open_on", "\ndef open_on(weekday: Nat) -> Bool:\n  business(weekday)\n"),
])
def test_the_weekend_is_quoted_however_a_rule_reaches_it(tmp_path, called, added):
    model = BORROWER + f"\ndef shut(weekday: Nat) -> Bool:\n  {called}(weekday)\n"
    rule, _ = library_with(tmp_path, model=model, shared=SHARED + added)
    assert f"the model uses {called}, so give an entry" in problems(rule)


def test_a_rule_cannot_wave_a_line_of_base_through(tmp_path):
    allow = [{"in": "D.weekend", "code": "Nat.is_le(5n, weekday)", "reason": "Made up."}]
    assert "allowed in base/figures.json, not in a rule" in problems(library_with(tmp_path, allow=allow)[0])


def test_base_of_the_library_passes():
    assert problems(ROOT / "base") == ""


def test_the_time_limits_still_quote_the_rules_for_the_weekend(tmp_path):
    rule = copy_of(tmp_path, "app_scam_deadlines", "figures.json", '"in": "D.weekend"', '"in": "D.weekend_gone"')
    assert 'give an entry with "in": "D.weekend"' in problems(rule)


def test_a_mistake_planted_in_base_of_the_library_is_refused(tmp_path):
    copy_of(tmp_path, "section_75_cca", "figures.json", '"entries"', '"entries"')
    date = tmp_path / "base" / "DATE.bend"
    date.write_text(date.read_text().replace("29n", "30n", 1))
    assert "the number 30 is traced to nothing" in problems(tmp_path / "base")
