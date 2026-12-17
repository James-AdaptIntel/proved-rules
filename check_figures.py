#!/usr/bin/env python3
"""Trace every number and comparison in a rule back to the words it comes from.

    python3 check_figures.py rules/cdpa_duration
    python3 check_figures.py base

A rule's ``figures.json`` says, for each number and each comparison in its MODEL.bend, either
the passage of the source it comes from or why it does not come from the source. This check
fails when:

- a number other than 0 or 1, or any comparison, has no entry and is not on the allow-list;
- an entry's figure, put into the unit the code uses, is not the number in the code;
- the passage quoted does not hold the figure as written, or the words said to give a
  comparison;
- the comparison in the code is not the one those words give;
- an amount of money or a percentage does not name the instrument that sets it and the day;
- a figure listed in rule.json's ``figures_on_file`` has no entry, or does not match it;
- a threshold has no worked example at it and one unit either side, and no reason why not.

A rule also runs the code of base/ that its model imports. That code has no source of its
own: ``check_figures.py base`` requires a reason in base/figures.json for each number and
comparison in it. A rule is given base/'s comparison helpers (``D.earlier``) so that its calls
of them are traced, and may quote its own source for a line of base/ (``"in": "D.weekend"``);
where base/figures.json says every rule that relies on a line must, it is required.

It reads files only. That each quotation is in the source is for check_quotations.py, which
reads the "quote" of every entry along with the rule's other quotations. CONTRIBUTING.md sets
out the form of figures.json.

What it cannot tell: whether the passage quoted is the right one for that line of the model,
and whether a comparison helper of the rule's own (named under "helpers") does what its name
says. Both are for a person reading figures.json beside the model.
"""

from __future__ import annotations

import argparse
import datetime
import json
import re
import sys
from decimal import Decimal, InvalidOperation
from pathlib import Path

from check_quotations import normalise

# What .bend writes that is not code. The same shape as mutation_check.py's.
NOT_CODE = re.compile(r""""(?:\\.|[^"\\\n])*"|'(?:\\.[^'\n]*|[^'\\\n])'|#.*""")
# A number as .bend writes one. `&2` is a quantity mark, not a number.
LITERAL = re.compile(r"(?<![\w.&])(\d+)n?(?![\w.])")
BUILT_IN = {"is_lt": "<", "is_le": "<=", "is_gt": ">", "is_ge": ">=", "is_eq": "==", "min": "<=", "max": ">="}
BUILT_IN_CALL = re.compile(r"(?<![\w.])(?:Nat|Cmp|U32|I32|Int)\.(is_lt|is_le|is_gt|is_ge|is_eq|min|max)\(")
INFIX = re.compile(r"(?<=\s)(<=|>=|==|!=|<|>)(?=\s)")
MIRROR = {"<": ">", "<=": ">=", ">": "<", ">=": "<=", "==": "=="}
NEGATE = {"<": ">=", "<=": ">", ">": "<=", ">=": "<", "==": "!="}

# The comparison each form of words gives, read as "the thing <comparison> the figure". For a
# maximum or a minimum it is the side of the figure the answer is kept on.
WORDS = {
    ">": ["exceeded", "exceeds", "exceeding", "have exceeded", "more than", "greater than", "over", "after", "above"],
    "<=": ["not exceeding", "not exceed", "does not exceed", "not more than", "no more than", "not over", "or less",
           "or fewer", "or under", "up to", "maximum", "within", "no later than", "not later than", "on or before",
           "not after", "during", "ending with", "less than or equal to", "lower of", "lesser of", "or lower", "or below"],
    ">=": ["at least", "not less than", "no less than", "or more", "or over", "on or after", "minimum", "not before",
           "or higher", "or above", "greater than or equal to", "higher of", "greater of"],
    "<": ["fewer than", "less than", "before", "under", "below", "lower than"],
    "==": ["is", "equal to", "exactly"],
}
OPERATOR_OF = {phrase: operator for operator, phrases in WORDS.items() for phrase in phrases}
NEGATORS = ("not ", "no ", "nor ", "never ")

MONEY_UNITS = {"pence", "pounds", "thousand_pounds", "millions", "sum"}
RATE_UNITS = {"percent", "hundredths", "thousandths_left", "one_in"}
DATE_UNITS = {"date", "date_from_2000"}
NEEDS_AN_INSTRUMENT = MONEY_UNITS | RATE_UNITS
# For a count of time: the unit the code uses, and how many of it one of each written unit is.
TIME = {
    "days": {"day": 1, "week": 7},
    "weeks": {"week": 1},
    "months": {"month": 1, "year": 12},
    "years": {"year": 1},
}
NUMBER_WORDS = {
    word: number for number, word in enumerate(
        "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen "
        "sixteen seventeen eighteen nineteen twenty".split())
}
NUMBER_WORDS.update({"a": 1, "an": 1, "once": 1, "twice": 2, "thirty": 30, "thirty-five": 35, "forty": 40, "fifty": 50, "sixty": 60,
                     "seventy": 70, "hundred": 100, "first": 1, "second": 2, "third": 3, "fourth": 4, "fifth": 5,
                     "sixth": 6, "tenth": 10})
MONTHS = ("january february march april may june july august september october november december").split()


class Bad(Exception):
    """An entry that cannot be read."""


# ---- reading MODEL.bend --------------------------------------------------------------------


def code_only(text: str) -> str:
    """The model with comments and quoted text blanked, every position kept."""
    return NOT_CODE.sub(lambda found: " " * len(found.group(0)), text)


def definitions(code: str) -> dict[str, tuple[int, int]]:
    """Where each top-level def, type or law starts and ends."""
    starts = [found for found in re.finditer(r"^(?=\S)(?:(?:def|type|law)\s+([\w.]+))?.*$", code, flags=re.M)]
    spans = {}
    for at, found in enumerate(starts):
        if found.group(1):
            end = starts[at + 1].start() if at + 1 < len(starts) else len(code)
            spans[found.group(1)] = (found.start(), end)
    return spans


def arguments(code: str, opening: int) -> tuple[list[tuple[int, int]], int]:
    """Where each argument of the call whose "(" is at `opening` stands, and the position after
    its ")"."""
    depth, start, parts = 0, opening + 1, []
    for at in range(opening, len(code)):
        char = code[at]
        if char in "([{":
            depth += 1
        elif char in ")]}":
            depth -= 1
            if not depth:
                parts.append((start, at))
                return parts, at + 1
        elif char == "," and depth == 1:
            parts.append((start, at))
            start = at + 1
    raise Bad("a bracket is not closed in MODEL.bend")


def comparisons(code: str, helpers: dict[str, str]) -> list[dict]:
    """Every comparison in the model: where it is, what it compares and whether it is negated."""
    found = []
    calls = [(call.start(), call.end() - 1, BUILT_IN[call.group(1)], call.group(1)) for call in BUILT_IN_CALL.finditer(code)]
    for name, operator in helpers.items():
        for call in re.finditer(rf"(?<![\w.]){re.escape(name)}\(", code):
            if not re.search(r"\bdef\s+\Z", code[:call.start()]):
                calls.append((call.start(), call.end() - 1, operator, name))
    for start, opening, operator, name in calls:
        spans, end = arguments(code, opening)
        nots = re.search(r"(?:Bool\.not\(\s*)*\Z", code[:start]).group(0).count("Bool.not")
        found.append({"start": start, "end": end, "operator": operator, "name": name, "spans": spans,
                      "args": [" ".join(code[a:b].split()) for a, b in spans], "negated": bool(nots % 2)})
    for sign in INFIX.finditer(code):
        found.append({"start": sign.start(), "end": sign.end(), "operator": sign.group(1), "name": sign.group(1),
                      "args": [], "spans": [], "negated": False})
    return sorted(found, key=lambda one: one["start"])


def numbers(code: str) -> list[tuple[int, int]]:
    """Every number written in the model: where, and what it is."""
    return [(found.start(), int(found.group(1))) for found in LITERAL.finditer(code)]


def additions(code: str) -> list[int]:
    """Where one is added to something, outside a `case` pattern: `1n+x` moves a line by one."""
    found = []
    for line in re.finditer(r"^.*$", code, flags=re.M):
        if not line.group(0).lstrip().startswith("case "):
            found += [line.start() + one.start() for one in re.finditer(r"(?<![\w.])1n\+", line.group(0))]
    return found


def places(code: str, span: tuple[int, int], snippet: str) -> list[tuple[int, int]]:
    """Where a snippet stands within a definition. Any run of space matches any other."""
    pattern = r"\s*".join(re.escape(part) for part in snippet.split())
    if not pattern:
        return []
    if snippet.lstrip()[:1].isalnum():
        pattern = r"(?<![\w.])" + pattern
    return [(found.start() + span[0], found.end() + span[0]) for found in re.finditer(pattern, code[span[0]:span[1]])]


# ---- the files read ------------------------------------------------------------------------


# `import ../../base/DATE.bend as D`. `import Base`, the language's own, is not a .bend file.
IMPORT = re.compile(r"^import\s+(\S+\.bend)(?:\s+as\s+(\w+))?\s*$", flags=re.M)


def is_base(folder: Path) -> bool:
    return folder.resolve().name == "base"


def base_imports(model: Path) -> dict[str, Path]:
    """The files of base/ a model imports, by the name it gives each."""
    found = {}
    for target, alias in IMPORT.findall(model.read_text()):
        file = (model.parent / target).resolve()
        if alias and file.parent.name == "base":
            found[alias] = file
    return found


def shared_code(base: Path) -> list[Path]:
    """The files of base/ that answers pass through: those a MODEL.bend imports, and what those
    import. The rest of base/ is lemmas and proofs."""
    wanted = [file for model in sorted((base.resolve().parent / "rules").glob("*/MODEL.bend"))
              for file in base_imports(model).values()]
    files: set[Path] = set()
    while wanted:
        file = wanted.pop().resolve()
        if file not in files and file.parent == base.resolve():
            files.add(file)
            wanted += [file.parent / target for target, _ in IMPORT.findall(file.read_text())]
    return sorted(files)


def callers(code: str, spans: dict, name: str, prefix: str) -> list[str]:
    """`name`, and each definition of the same file of base/ that calls it, directly or not."""
    found = [name]
    for target in found:
        bare = re.escape(target[len(prefix):])
        found += [other for other, (first, last) in spans.items() if other.startswith(prefix) and other not in found
                  and re.search(rf"(?<![\w.]){bare}\(", code[first:last])]
    return found


# ---- the figure as written -----------------------------------------------------------------


def decimal(text: str) -> Decimal:
    try:
        return Decimal(text.replace(",", ""))
    except InvalidOperation as error:
        raise Bad(f"{text!r} is not a number") from error


def whole(value: Decimal, figure: str, unit: str) -> int:
    if value != value.to_integral_value():
        raise Bad(f"{figure!r} is not a whole number of {unit}")
    return int(value)


def written_number(figure: str) -> tuple[Decimal, str]:
    """The number a figure gives, and the word after it ("70 years": 70, "year")."""
    found = re.match(r"\s*(\d[\d,]*(?:\.\d+)?)(?:st|nd|rd|th)?\s*%?\s*(.*)\Z", figure)
    if found:
        value, rest = decimal(found.group(1)), found.group(2)
    else:
        words = figure.split()
        if not words or words[0].lower() not in NUMBER_WORDS:
            raise Bad(f"no number is read from {figure!r}")
        value, rest = Decimal(NUMBER_WORDS[words[0].lower()]), " ".join(words[1:])
    return value, rest.lower()


def money(figure: str) -> Decimal:
    """An amount in pounds (or euros) from "£204", "£85,000", "£2 million", "€2 million", "30p"."""
    found = re.fullmatch(r"\s*[£€$]\s*(\d[\d,]*(?:\.\d+)?)\s*(thousand|million|billion|m|bn)?\s*", figure)
    if found:
        scale = {None: 1, "thousand": 1000, "million": 10**6, "m": 10**6, "billion": 10**9, "bn": 10**9}
        return decimal(found.group(1)) * scale[found.group(2)]
    found = re.fullmatch(r"\s*(\d+)p\s*", figure)
    if found:
        return decimal(found.group(1)) / 100
    raise Bad(f"{figure!r} is not an amount of money")


def date_of(figure: str) -> datetime.date:
    found = re.fullmatch(r"\s*(\d{1,2})(?:st|nd|rd|th)?\s+([A-Za-z]+),?\s+(\d{4})\s*", figure)
    if not found or found.group(2).lower() not in MONTHS:
        raise Bad(f"{figure!r} is not a date such as 7 October 2024")
    return datetime.date(int(found.group(3)), MONTHS.index(found.group(2).lower()) + 1, int(found.group(1)))


def converted(figure: str, unit: str) -> list[int]:
    """The numbers the code should hold for a figure written so, in the unit named."""
    if unit in DATE_UNITS:
        day = date_of(figure)
        return [day.year - (2000 if unit == "date_from_2000" else 0), day.month, day.day]
    if unit in MONEY_UNITS:
        pounds = money(figure)
        if unit == "sum":
            pence = whole(pounds * 100, figure, "pence")
            return [pence // 100000, pence // 100 % 1000, pence % 100]
        factor = {"pence": Decimal(100), "pounds": Decimal(1), "thousand_pounds": Decimal("0.001"),
                  "millions": Decimal("0.000001")}[unit]
        return [whole(pounds * factor, figure, unit)]
    value, after = written_number(figure)
    if unit in TIME:
        for written, factor in TIME[unit].items():
            if re.search(rf"\b{written}s?\b", after):
                return [whole(value * factor, figure, unit)]
        raise Bad(f"{figure!r} does not say how many {unit}")
    if unit == "percent" or unit == "count":
        return [whole(value, figure, unit)]
    if unit == "thousandths_left":
        # A reduction of so many per cent, held as the thousandths that are left: 24.2 as 758.
        return [whole(1000 - value * 10, figure, unit)]
    if unit == "one_in":
        # A percentage held as what it is one part of: "at least 10% of" as ten times the part.
        if not value:
            raise Bad("0% is one in nothing")
        return [whole(100 / value, figure, unit)]
    if unit in ("tenths", "hundredths", "thousandths"):
        factor = {"tenths": 10, "hundredths": 100, "thousandths": 1000}[unit]
        return [whole(value * factor, figure, unit)]
    raise Bad(f"{unit!r} is not a unit this check knows")


def stands(passage: str, figure: str, start: int = 0) -> re.Match[str] | None:
    """Where the passage has the figure, not merely as part of a longer number."""
    passage, figure = normalise(passage), normalise(figure)
    before = r"(?<![\d£€])(?<!\d[,.])" if figure[:1].isdigit() else r"(?<!\w)" if figure[:1].isalpha() else ""
    after = r"(?![\w])(?![,.]\d)" if figure[-1:].isalnum() else ""
    return re.compile(before + re.escape(figure) + after, flags=re.I).search(passage, start)


def holds(passage: str, figure: str) -> bool:
    return stands(passage, figure) is not None


def part_of_longer(text: str, start: int, end: int, words: str) -> bool:
    """Whether the words found are only a piece of a longer phrase that says something else:
    "after" in "on or after", "less than" in "less than or equal to"."""
    for phrase, operator in OPERATOR_OF.items():
        if len(phrase) > len(words) and words in phrase and operator != OPERATOR_OF.get(words):
            for longer in re.finditer(rf"(?<!\w){re.escape(phrase)}(?!\w)", text):
                if longer.start() <= start and end <= longer.end():
                    return True
    return False


def beside(text: str, start: int, end: int, words: str, figure: str) -> bool:
    """Whether the words at start..end are the ones said of this figure. Words such as "or
    less" follow their figure; the others come before it. No other words of comparison stand
    between, so that they cannot be borrowed from a neighbouring figure's."""
    at = 0
    while found := stands(text, figure, at):
        if words.startswith("or "):
            between = text[found.end():start] if found.end() <= start else None
        else:
            between = text[end:found.start()] if end <= found.start() else None
        if between is not None and len(between) <= 160 and not any(
                re.search(rf"(?<!\w){re.escape(other)}(?!\w)", between) for other in OPERATOR_OF if other != "is"):
            return True
        at = found.start() + 1
    return False


def gives(entry: dict, passages: list[str], figure: str | None = None) -> str:
    """The comparison an entry's words give, once they are shown to be in a passage quoted,
    and, where the comparison is with a figure, to be said of that figure."""
    words = normalise(entry["words"]).lower()
    standard = OPERATOR_OF.get(words)
    stated = entry.get("means")
    if standard is None:
        if stated not in MIRROR or not str(entry.get("why", "")).strip():
            raise Bad(f'"{entry["words"]}" is not in the table of words: give "means" and "why"')
    elif stated is not None and stated != standard and not str(entry.get("why", "")).strip():
        raise Bad(f'"{entry["words"]}" usually gives {standard}: say "why" it gives {stated} here')
    for passage in passages:
        text = normalise(passage).lower()
        for found in re.finditer(rf"(?<!\w){re.escape(words)}(?!\w)", text):
            # "more than" is not to be read out of "no more than".
            if not words.startswith(NEGATORS) and text[:found.start()].endswith(NEGATORS):
                continue
            if part_of_longer(text, found.start(), found.end(), words):
                continue
            if figure is None or beside(text, found.start(), found.end(), words, normalise(figure).lower()):
                return stated or standard
    of_what = f" of {figure!r}" if figure else ""
    raise Bad(f'the words "{entry["words"]}" are not said{of_what} in the passage quoted '
              '(or only after "not" or "no", or as part of a longer phrase)')


# ---- the comparison in the code ------------------------------------------------------------


def in_code(one: dict, subject: str | None) -> str:
    """What a comparison in the code says of its subject."""
    operator = one["operator"]
    if one["name"] in ("min", "max"):
        return operator
    if not one["args"]:
        raise Bad("this check cannot read an infix comparison: write it as a call, or allow it with a reason")
    if operator == "==":
        return NEGATE[operator] if one["negated"] else operator
    wanted = " ".join((subject or "").split())
    at = [index for index, argument in enumerate(one["args"]) if argument == wanted]
    if len(one["args"]) != 2 or len(at) != 1:
        raise Bad(f'"of" must be one of the two things compared: {" or ".join(one["args"])}')
    bounds = [index for index, argument in enumerate(one["args"])
              if argument in one.get("bounds", ()) or re.fullmatch(r"\d+n", argument)]
    if bounds == [at[0]]:
        raise Bad(f'"of" is the thing compared with the figure, not the figure: {one["args"][1 - at[0]]}')
    if at[0] == 1:
        operator = MIRROR[operator]
    # "at least the limit and one" is "more than the limit".
    other, own = one["args"][1 - at[0]], one["args"][at[0]]
    if re.search(r"(?<!\w)1n\+", other):
        operator = {">=": ">", "<": "<="}.get(operator, operator)
    elif re.search(r"(?<!\w)1n\+", own):
        operator = {"<=": "<", ">": ">="}.get(operator, operator)
    return NEGATE[operator] if one["negated"] else operator


# A date compared with a fixed day, field by field: earlier year, or the same year and an
# earlier month, or the same month and the day.
DATE_SHAPE = re.compile(
    r"Bool\.or\(Nat\.is_lt\((\w+),(\w+)\),Bool\.and\(Nat\.is_eq\((\w+),(\w+)\),"
    r"Bool\.or\(Nat\.is_lt\((\w+),(\w+)\),Bool\.and\(Nat\.is_eq\((\w+),(\w+)\),Nat\.(is_lt|is_le)\((\w+),(\w+)\)\)\)\)\)")


def date_comparison(snippet: str) -> tuple[str, list[int]] | None:
    """For a date compared field by field: what it says of the date, and the day compared with."""
    found = DATE_SHAPE.fullmatch("".join(snippet.split()))
    if not found:
        return None
    first, second, third, fourth, fifth, sixth, seventh, eighth, last, ninth, tenth = found.groups()
    pairs = [(first, second), (third, fourth), (fifth, sixth), (seventh, eighth), (ninth, tenth)]
    numeric = re.compile(r"\d+n")
    fixed = {1 if numeric.fullmatch(right) else 0 if numeric.fullmatch(left) else None for left, right in pairs}
    if len(fixed) != 1 or None in fixed:
        raise Bad("every part of a date comparison must have the fixed figure on the same side")
    side = fixed.pop()
    values = [int(pair[side][:-1]) for pair in pairs]
    names = [pair[1 - side] for pair in pairs]
    if values[0] != values[1] or values[2] != values[3] or names[0] != names[1] or names[2] != names[3] or len({names[0], names[2], names[4]}) != 3:
        raise Bad("the parts of this date comparison do not agree with each other")
    if not all(word in name for word, name in zip(("year", "month", "day"), (names[0], names[2], names[4]))):
        raise Bad("a date is compared by its year, then its month, then its day")
    operator = BUILT_IN[last]
    if side == 0:
        # With the fixed figure first, the test reads "the day is before the date".
        operator = MIRROR[operator]
    return operator, [values[0], values[2], values[4]]


# ---- worked examples at the edges ----------------------------------------------------------


def value_at(case: dict, path: str) -> object:
    value: object = case
    for part in path.split("."):
        if isinstance(value, list) and part.isdigit() and int(part) < len(value):
            value = value[int(part)]
        elif isinstance(value, dict) and part in value:
            value = value[part]
        else:
            raise Bad(f"has no {path}")
    return value


def as_day(value: object) -> datetime.date | None:
    if isinstance(value, str) and re.fullmatch(r"\d{4}-\d{2}-\d{2}", value):
        return datetime.date.fromisoformat(value)
    if isinstance(value, dict) and {"year", "month", "day"} <= set(value):
        year = value["year"]
        return datetime.date(year + 2000 if year < 100 else year, value["month"], value["day"])
    return None


def edge_problems(entry: dict, cases: dict[str, dict]) -> list[str]:
    """A threshold needs a worked example at it and one unit either side, each shown to be so."""
    if str(entry.get("no_edges", "")).strip():
        return []
    edges = entry.get("edges")
    if not isinstance(edges, dict):
        return ['a threshold needs "edges" (worked examples below, at and above it) or "no_edges" with the reason']
    problems = []
    field, base = edges.get("field"), edges.get("base")
    unit = edges.get("input_unit") or entry.get("unit")
    if str(field).endswith("_pence") and unit in MONEY_UNITS - {"pence"}:
        return [f'{field} is in pence: say "input_unit": "pence", so that the cases stand at the real line']
    fixed: object = None
    if base is None:
        if not isinstance(entry.get("figure"), str):
            return ['"edges" needs a "base" (the input the threshold comes from) or the entry a "figure"']
        fixed = date_of(entry["figure"]) if unit in DATE_UNITS else converted(entry["figure"], unit)[0]
    for side, step in (("below", -1), ("at", 0), ("above", 1)):
        named = edges.get(side)
        if isinstance(named, dict) and str(named.get("none", "")).strip():
            continue
        if not isinstance(named, str) or named not in cases:
            problems.append(f'"edges" {side}: name a case in examples.json, or give {{"none": the reason}}')
            continue
        try:
            if not field:
                raise Bad('"edges" needs a "field"')
            value = value_at(cases[named], field)
            threshold = fixed if base is None else value_at(cases[named], base)
            offset = edges.get("offset", 0)
            day = as_day(value)
            if day is not None:
                limit = threshold if isinstance(threshold, datetime.date) else as_day(threshold)
                if limit is None:
                    raise Bad("the threshold is not a date")
                if day != limit + datetime.timedelta(days=offset + step):
                    problems.append(f'edges {side}: "{named}" has {field} {day}, not {limit + datetime.timedelta(days=offset + step)}')
            elif isinstance(value, int) and isinstance(threshold, int):
                want = threshold + offset + step * edges.get("step", 1)
                if value != want:
                    problems.append(f'edges {side}: "{named}" has {field} {value}, not {want}')
            else:
                raise Bad(f"{field} is not a number or a date that can be set against the threshold")
        except Bad as error:
            problems.append(f'edges {side}: "{named}" {error}')
    return problems


# ---- the whole check ------------------------------------------------------------------------


def passages_of(entry: dict) -> list[str]:
    quote = entry.get("quote")
    quotes = [quote] if isinstance(quote, str) else quote
    if not isinstance(quotes, list) or not quotes or not all(isinstance(q, str) and q.strip() for q in quotes):
        raise Bad('needs a "quote": the passage of the source')
    return quotes


def figures_of(entry: dict) -> list[str]:
    figure = entry.get("figure")
    return [] if figure is None else [figure] if isinstance(figure, str) else list(figure)


def expected(entry: dict, passages: list[str]) -> list[int]:
    """The numbers the figures of an entry stand for, each figure shown to be in a passage."""
    unit = entry.get("unit")
    if not isinstance(unit, str):
        raise Bad('a "figure" needs a "unit"')
    values: list[int] = []
    together, upto = normalise(" ".join(passages)), 0
    if len(figures_of(entry)) > 1:
        for figure in figures_of(entry):
            found = stands(together, figure, upto)
            if not found:
                raise Bad(f"the figures do not stand in the passage in the order listed: {figure!r}")
            upto = found.end()
    if str(entry.get("code", "")).startswith("Nat.sub(") and len(figures_of(entry)) == 1:
        years = re.findall(r"(?<![\d£.,])(?:19|20)\d\d(?![\d%])", together)
        if years[:1] != figures_of(entry):
            raise Bad(f"a table counted from {figures_of(entry)[0]} must be quoted from its first year, "
                      f"and the passage begins at {years[:1]}")
    for figure in figures_of(entry):
        if not any(holds(passage, figure) for passage in passages):
            raise Bad(f"the passage quoted does not hold the figure {figure!r}")
        if not entry.get("one_more"):
            values += converted(figure, unit)
            continue
        # The code holds one more than the source: the day after a last day, 2 for "once".
        if unit not in DATE_UNITS | {"count"} or "words" not in entry or not str(entry.get("why", "")).strip():
            raise Bad('"one_more" is for the date or count of a comparison, and needs its "words" and "why"')
        if unit == "count":
            values.append(converted(figure, unit)[0] + 1)
        else:
            day = date_of(figure) + datetime.timedelta(days=1)
            values += [day.year - (2000 if unit == "date_from_2000" else 0), day.month, day.day]
    if unit in NEEDS_AN_INSTRUMENT:
        set_by = entry.get("set_by")
        if (not isinstance(set_by, dict) or not str(set_by.get("instrument", "")).strip()
                or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(set_by.get("date", "")))):
            raise Bad('money and rates change by order: "set_by" needs the "instrument" and its "date" (YYYY-MM-DD)')
        datetime.date.fromisoformat(set_by["date"])
    return values


def label(entry: dict) -> str:
    if entry.get("on_file"):
        return f'figure on file {entry["on_file"]}'
    return f'{entry.get("in")}: {entry.get("code")}'


def check_rule(rule: Path) -> tuple[list[str], dict[str, int], list[str]]:
    """The problems in one rule, what was traced, and what a person should still see."""
    path = rule / "figures.json"
    try:
        record = json.loads(path.read_text())
        entries, allowed = record["entries"], record["allow"]
        helpers = record.get("helpers", {})
    except (OSError, ValueError, KeyError) as error:
        return [f'figures.json needs "entries" and "allow": {error}'], {}, []
    shared = is_base(rule)
    if shared:
        own, borrowed, cases, on_file = [("", file) for file in shared_code(rule)], [], {}, {}
    else:
        model = rule / "MODEL.bend"
        own = [("", model)]
        borrowed = [(f"{alias}.", file) for alias, file in sorted(base_imports(model).items())]
        cases = {case["name"]: case for case in json.loads((rule / "examples.json").read_text())["cases"]}
        on_file = {item["name"]: {"value": item["value"], "used": bool(item.get("used_when_left_out"))}
                   for item in json.loads((rule / "rule.json").read_text()).get("figures_on_file", [])}
    # One text: the rule's own code first, then the base/ files it imports, whose definitions
    # are named as the model names them (D.weekend). Only the first part must be traced whole.
    code, spans, parts, clashes, own_end = "", {}, [], [], 0
    lent: list[tuple[str, dict]] = []
    for index, (prefix, file) in enumerate(own + borrowed):
        text = file.read_text()
        bare = code_only(text)
        parts.append((len(code), file.name, text))
        for name, (first, last) in definitions(bare).items():
            if prefix + name in spans:
                clashes.append(f"{prefix + name} is defined in two files")
            spans[prefix + name] = (len(code) + first, len(code) + last)
        code += bare + "\n"
        if index < len(own):
            own_end = len(code)
        else:
            try:
                lent.append((prefix, json.loads((file.parent / "figures.json").read_text())))
            except (OSError, ValueError) as error:
                clashes.append(f"base/figures.json cannot be read: {error}")
    for prefix, record_of_base in lent:
        helpers = {**helpers, **{prefix + name: operator for name, operator in record_of_base.get("helpers", {}).items()
                                 if prefix + name in spans}}
    problems = [f"helpers: {name} must give one of {', '.join(MIRROR)}"
                for name, operator in helpers.items() if operator not in MIRROR]
    helpers = {name: operator for name, operator in helpers.items() if operator in MIRROR}
    literals = numbers(code)
    compared = comparisons(code, helpers)
    traced_numbers: set[int] = set()
    traced_comparisons: set[int] = set()
    filed: set[str] = set()
    warnings: list[str] = []
    counted = {"figures": 0, "comparisons": 0, "allowed": 0}
    problems += clashes
    if shared and entries:
        problems.append("base/ has no source of its own: allow a line there with a reason, and let each rule "
                        "that relies on it quote its own source")
        entries = []

    def spots(entry: dict) -> list[tuple[int, int]]:
        name, snippet = entry.get("in"), entry.get("code")
        if name not in spans or not isinstance(snippet, str):
            raise Bad('"in" must name a definition of MODEL.bend (or of a base/ file it imports, as D.name) '
                      'and "code" the text in it')
        found = places(code, spans[name], snippet)
        if len(found) != entry.get("times", 1):
            raise Bad(f'"code" stands {len(found)} time(s) in {name}, not {entry.get("times", 1)}')
        return found

    for entry in allowed:
        try:
            if not str(entry.get("reason", "")).strip():
                raise Bad('needs a "reason"')
            if any(str(entry.get("in")).startswith(prefix) for prefix, _ in borrowed):
                raise Bad("a line of base/ is allowed in base/figures.json, not in a rule")
            for start, end in spots(entry):
                inside = {at for at, _ in literals if start <= at < end}
                within = {one["start"] for one in compared if start <= one["start"] < end}
                if not inside and not within and not any(start <= at < end for at in additions(code)):
                    raise Bad("allows nothing: there is no number or comparison in it")
                traced_numbers |= inside
                traced_comparisons |= within
            counted["allowed"] += 1
        except Bad as error:
            problems.append(f"allow {label(entry)}: {error}")

    # Which numbers the source gives: a comparison with one has it on the other side.
    figured: dict[int, tuple[str, str]] = {}
    for entry in entries:
        if isinstance(entry.get("figure"), str) and "code" in entry:
            try:
                for start, end in spots(entry):
                    figured.update({at: (entry["figure"], str(entry.get("unit"))) for at, _ in literals
                                    if start <= at < end})
            except Bad:
                pass  # reported when the entry itself is read
    added = additions(code)
    traced_additions: set[int] = set()
    for entry in allowed:
        try:
            for start, end in spots(entry):
                traced_additions |= {at for at in added if start <= at < end}
        except Bad:
            pass

    for entry in entries:
        try:
            if "not_in_sources" in entry:
                name = entry.get("on_file")
                if name not in on_file or on_file[name]["used"] or not str(entry["not_in_sources"]).strip():
                    raise Bad('"not_in_sources" is only for a figure on file that the rule never uses itself, '
                              "and says where it came from")
                filed.add(name)
                warnings.append(f"WARNING: figure on file {name} is in no source the rule lists: {entry['not_in_sources']}")
                continue
            passages = passages_of(entry)
            has_figure, has_words = bool(figures_of(entry)), "words" in entry
            if entry.get("on_file"):
                name = entry["on_file"]
                if name not in on_file:
                    raise Bad("rule.json has no figure on file of that name")
                values = expected(entry, passages)
                if values != [on_file[name]["value"]]:
                    raise Bad(f"{entry['figure']!r} in {entry['unit']} is {values}, and rule.json holds "
                              f"{on_file[name]['value']}")
                filed.add(name)
                counted["figures"] += 1
                if has_words:
                    gives(entry, passages)
                    problems += [f"{label(entry)}: {p}" for p in edge_problems(entry, cases)]
                continue
            if not has_figure and not has_words:
                raise Bad('gives neither a "figure" nor the "words" of a comparison')
            for start, end in spots(entry):
                snippet = code[start:end]
                inside = [(at, value) for at, value in literals if start <= at < end]
                within = [one for one in compared if start <= one["start"] < end]
                shape = date_comparison(snippet) if has_words and snippet.lstrip().startswith("Bool.or(Nat.") else None
                if shape:
                    operator, day = shape
                    if not has_figure or entry.get("unit") not in DATE_UNITS or expected(entry, passages) != day:
                        raise Bad(f"the code compares with {day}, which is not the date the figure gives")
                    if operator != gives(entry, passages):
                        raise Bad(f"the code reads {operator}, and the words give {gives(entry, passages)}")
                    traced_numbers.update(at for at, _ in inside)
                    traced_comparisons.update(one["start"] for one in within)
                    continue
                if has_figure:
                    values = expected(entry, passages)
                    if [value for _, value in inside] != values:
                        raise Bad(f"{entry['figure']!r} in {entry['unit']} is {values}, and the code holds "
                                  f"{[value for _, value in inside]}")
                    traced_numbers.update(at for at, _ in inside)
                if has_words:
                    if not within:
                        raise Bad("there is no comparison in this code")
                    # The outermost comparison: the first. Others inside it need entries of their own.
                    one = within[0]
                    traced_additions.update(at for at in added if one["start"] <= at < one["end"])
                    sides = [[figured[at] for at in sorted(figured) if a <= at < b] for a, b in one["spans"]]
                    one["bounds"] = tuple(arg for arg, held in zip(one["args"], sides) if held)
                    figure = None
                    if len(one["bounds"]) == 1:
                        figure, unit = next(held[0] for held in sides if held)
                        if unit == "one_in":
                            # "at least 10% of" as ten times the part: the figure is on the
                            # side of the thing compared.
                            one["bounds"] = tuple(arg for arg in one["args"] if arg not in one["bounds"])
                    if entry.get("in_place_of"):
                        # A figure that takes another's place in the source's sentence: the
                        # words are said of the other.
                        if not str(entry.get("why", "")).strip():
                            raise Bad('"in_place_of" needs "why"')
                        figure = entry["in_place_of"]
                    if one["name"] in ("min", "max"):
                        figure = None  # the code gives the direction; the words stand apart
                    said, found = gives(entry, passages, figure), in_code(one, entry.get("of"))
                    if entry.get("one_more"):
                        # "before one more than" is "no more than"; "at least one more" is "more than".
                        if found not in ("<", ">="):
                            raise Bad(f"a comparison with one more than the figure cannot read {found}")
                        found = {"<": "<=", ">=": ">"}[found]
                    if said != found:
                        raise Bad(f"the code reads {found}, and the words give {said}")
                    traced_comparisons.add(one["start"])
            counted["figures"] += has_figure
            counted["comparisons"] += has_words
            if has_words:
                problems += [f"{label(entry)}: {p}" for p in edge_problems(entry, cases)]
        except (Bad, ValueError, KeyError) as error:
            problems.append(f"{label(entry)}: {error}")

    def where(at: int) -> str:
        name = next((name for name, (first, last) in spans.items() if first <= at < last), "?")
        offset, file, text = next(part for part in reversed(parts) if part[0] <= at)
        line = text[:at - offset].count("\n")
        return f"{file}:{line + 1} ({name}) {text.splitlines()[line].strip()[:120]}"

    for at, value in literals:
        if at < own_end and value > 1 and at not in traced_numbers:
            problems.append(f"the number {value} is traced to nothing: {where(at)}")
    for at in added:
        if at < own_end and at not in traced_additions:
            problems.append(f"an addition of one is traced to nothing: {where(at)}")
    for one in compared:
        if one["start"] < own_end and one["start"] not in traced_comparisons:
            problems.append(f"the comparison {one['name']} is traced to nothing: {where(one['start'])}")
    # A line of base/ that each rule relying on it must trace to its own source.
    for prefix, record_of_base in lent:
        for line_of_base in record_of_base.get("allow", []):
            name = prefix + str(line_of_base.get("in"))
            if not line_of_base.get("quoted_by_each_user") or name not in spans:
                continue
            used = [user for user in callers(code, spans, name, prefix)
                    if re.search(rf"(?<![\w.]){re.escape(user)}\(", code[:own_end])]
            if used and any(
                    one["start"] not in traced_comparisons
                    for first, last in places(code, spans[name], line_of_base["code"])
                    for one in compared if first <= one["start"] < last):
                problems.append(f'the model uses {used[0]}, so give an entry with "in": "{name}" that quotes '
                                "this rule's source for that line of base/")
    problems += [f"figure on file {name} in rule.json has no entry" for name in on_file if name not in filed]
    return problems, counted, warnings


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("rule_dir", help="a rule folder, for example rules/cdpa_duration, or base")
    args = parser.parse_args(argv)
    rule = Path(args.rule_dir)
    if not is_base(rule) and not (rule / "MODEL.bend").is_file():
        print(f"No such rule folder: {rule}")
        return 2
    problems, counted, warnings = check_rule(rule)
    for problem in warnings + problems:
        print(problem)
    if problems:
        print(f"{len(problems)} problem(s)")
        return 1
    print(f"{counted['figures']} figures and {counted['comparisons']} comparisons traced to the source, "
          f"{counted['allowed']} passages of code allowed with a reason")
    return 0


if __name__ == "__main__":
    sys.exit(main())
