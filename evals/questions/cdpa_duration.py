"""The question a model is asked for one worked example of cdpa_duration.

question(case) turns a case from rules/cdpa_duration/examples.json into plain English. It
states the case's facts and nothing else: the case's name, source and working are left out,
because they give the answer away, and so is the expected answer. The same question is used
for all three ways of asking.

Every sentence the model can be shown is one of the constants below, so this file is the
whole of what was asked. To read the 24 questions as the model sees them:

    python3 evals/run.py --questions
"""

from __future__ import annotations

import copy

RULE = "cdpa_duration"

# The parts of a case. A case with any other field is refused, so that a field added to the
# examples later is never silently dropped from the question or slipped into it.
FACT_FIELDS = ("work", "authors")          # what the model is told, and what the tool is given
ANSWER_FIELDS = ("expires_end_of",)        # what the model must work out
LEFT_OUT = ("name", "source", "working")   # never shown: they give the answer away

# Lists among the facts whose order is not a fact. A tool call that gives the same authors
# in another order has passed the case's facts.
UNORDERED = ("authors",)

INTRO = (
    "This is a question about how long copyright lasts in the United Kingdom.\n"
    "\n"
    "Apply section 12 of the Copyright, Designs and Patents Act 1988 as it is in force today "
    "(the wording in force from 31 December 2020). Leave out the transitional provisions for "
    "older works. The work is a literary, dramatic, musical or artistic work. There is no "
    "Crown or Parliamentary copyright in it, and no international organisation owns its "
    "copyright. Some of the years below are in the future: take every one as a settled fact."
)

MADE = "It was made in {year}."
COMPUTER_GENERATED = "It is computer-generated: there is no human author."
NOT_COMPUTER_GENERATED = "It is not computer-generated."
AVAILABLE = "It was first made available to the public, by an authorised act, in {year}."
NEVER_AVAILABLE = "It has never been made available to the public by an authorised act."
UK_ORIGIN = "Its country of origin is the United Kingdom."
NOT_UK_ORIGIN = "Its country of origin is not the United Kingdom."
ORIGIN_TERM = "In its country of origin, copyright in the work lasts until the end of {year}."
NO_ORIGIN_TERM = "Its country of origin has not fixed a year in which copyright in the work ends there."

NO_AUTHORS = "No authors are listed for the work."
ONE_AUTHOR = "The work has one author."
MANY_AUTHORS = "The work has {count} authors."
AUTHOR = "Author {number}:"
KNOWN_FROM = "Their identity has been known, or could be found by reasonable inquiry, since {year}."
NEVER_KNOWN = "Their identity has never been known and could never be found by reasonable inquiry."
DIED = "They died in {year}."
NO_DEATH = "No year of death is recorded for them: they are still living, or the year is not known."
UK_NATIONAL = "They are a United Kingdom national."
NOT_UK_NATIONAL = "They are not a United Kingdom national."

# The answer's shape is described without an example year, so that no year is suggested.
ASK = (
    "At the end of which year does copyright in the work expire in the United Kingdom? "
    "If these facts do not yet fix a year, the answer is null.\n"
    "\n"
    "You may show your reasoning. End your reply with the answer as one JSON object in "
    "exactly this shape, and write nothing after it:\n"
    "\n"
    '{"expires_end_of": <year>}\n'
    "\n"
    "Replace <year> with a whole number, or with null if no year is fixed yet."
)


def _check(case: dict) -> None:
    known = set(FACT_FIELDS) | set(ANSWER_FIELDS) | set(LEFT_OUT)
    extra = sorted(set(case) - known)
    missing = sorted((set(FACT_FIELDS) | set(ANSWER_FIELDS)) - set(case))
    if extra or missing:
        raise ValueError(f"a case this template has no words for: unknown fields {extra}, missing fields {missing}")


def facts(case: dict) -> dict:
    """The case's facts, in the shape the rule takes them."""
    _check(case)
    return {field: copy.deepcopy(case[field]) for field in FACT_FIELDS}


def expected(case: dict) -> dict:
    """The case's expected answer, in the shape the model must give it."""
    _check(case)
    return {field: copy.deepcopy(case[field]) for field in ANSWER_FIELDS}


def _year(value: object, what: str) -> int:
    if isinstance(value, bool) or not isinstance(value, int):
        raise ValueError(f"{what} must be a whole-number year or null, not {value!r}")
    return value


def _flag(value: object, what: str) -> bool:
    if not isinstance(value, bool):
        raise ValueError(f"{what} must be true or false, not {value!r}")
    return value


def question(case: dict) -> str:
    """The question for one case, in plain English."""
    _check(case)
    work, authors = case["work"], case["authors"]
    if set(work) != {"computer_generated", "made", "available", "uk_origin", "origin_term"}:
        raise ValueError(f"a work this template has no words for: {sorted(work)}")

    lines = [MADE.format(year=_year(work["made"], "made"))]
    lines.append(COMPUTER_GENERATED if _flag(work["computer_generated"], "computer_generated") else NOT_COMPUTER_GENERATED)
    lines.append(NEVER_AVAILABLE if work["available"] is None
                 else AVAILABLE.format(year=_year(work["available"], "available")))
    if _flag(work["uk_origin"], "uk_origin"):
        if work["origin_term"] is not None:
            raise ValueError("a UK work with a term in its country of origin: this template has no words for it")
        lines.append(UK_ORIGIN)
    else:
        term = (NO_ORIGIN_TERM if work["origin_term"] is None
                else ORIGIN_TERM.format(year=_year(work["origin_term"], "origin_term")))
        lines.append(f"{NOT_UK_ORIGIN} {term}")

    if not authors:
        people = [NO_AUTHORS]
    else:
        people = [ONE_AUTHOR if len(authors) == 1 else MANY_AUTHORS.format(count=len(authors))]
    for number, author in enumerate(authors, start=1):
        if set(author) != {"known_from", "died", "uk_national"}:
            raise ValueError(f"an author this template has no words for: {sorted(author)}")
        people.append("- " + " ".join([
            AUTHOR.format(number=number),
            NEVER_KNOWN if author["known_from"] is None
            else KNOWN_FROM.format(year=_year(author["known_from"], "known_from")),
            NO_DEATH if author["died"] is None else DIED.format(year=_year(author["died"], "died")),
            UK_NATIONAL if _flag(author["uk_national"], "uk_national") else NOT_UK_NATIONAL,
        ]))

    return "\n\n".join([
        INTRO,
        "The work:\n" + "\n".join(f"- {line}" for line in lines),
        "\n".join(people),
        ASK,
    ])
