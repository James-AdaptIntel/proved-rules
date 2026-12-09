"""The time limits of the Faster Payments scam reimbursement rule, day by day.

The rule works out, for one scam claim reported to a sending firm, the 35th business
day after the report, the fifth day counted when the clock is not stopped by a request
for information, the time limit the two of them give, and the day the receiving firm
must pay its contribution by. The model is ``MODEL.bend``, run here through the ES
module ``bend`` emits from it and the wrapper ``run_model.mjs``. There is no second
program of ours to compare it with, so this pins the module to its source, checks it
against the hand-worked cases in ``examples.json``, works the whole of every answer
out again in Python from the plain arithmetic of the contract, and checks the
properties the proofs establish straight off the answers.
"""

from __future__ import annotations

import hashlib
import json
import os
import random
import shutil
import subprocess
from collections.abc import Callable
from datetime import date, timedelta
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent

# The day the reimbursement rules began: no claim is reported before it.
FIRST_DAY = date(2024, 10, 7)
# The random claims are reported anywhere in this span, except one in fifty, which is
# reported from 2096 to 2104 and so crosses the year 2100, a century year that is not
# a leap year.
LAST_ORDINARY_DAY = date(2030, 12, 31)
CENTURY_FIRST = date(2096, 1, 1)
CENTURY_LAST = date(2104, 12, 31)
# The five facts of a claim, as the wrapper names them.
FACT_KEYS = (
    "reported_on",
    "bank_holidays",
    "information_requests",
    "paid_on",
    "contribution",
)
# The wrapper refuses a claim with more bank holidays, or more requests for
# information, than these.
MOST_HOLIDAYS = 400
MOST_REQUESTS = 100
# The module counts no further than this many days past the day it counts from.
SEARCH = 366

# The bank holidays the rule holds when none are given: GOV.UK's lists for England and Wales,
# Scotland and Northern Ireland (https://www.gov.uk/bank-holidays.json, read on 9 December
# 2026, SHA-256 d699abfad684b428392302cd9f3fd32f3550ff11ede9e6870954e5ea9046dd2c) from 7
# October 2024 to 31 December 2029, in four groups by who has them. Generated from the
# file, not typed, and kept here in a shape of their own, apart from the model's three lists.
EVERY_PART = (
    "2024-12-25", "2024-12-26",
    "2025-01-01", "2025-04-18", "2025-05-05", "2025-05-26", "2025-12-25", "2025-12-26",
    "2026-01-01", "2026-04-03", "2026-05-04", "2026-05-25", "2026-12-25", "2026-12-28",
    "2027-01-01", "2027-03-26", "2027-05-03", "2027-05-31", "2027-12-27", "2027-12-28",
    "2028-01-03", "2028-04-14", "2028-05-01", "2028-05-29", "2028-12-25", "2028-12-26",
    "2029-01-01", "2029-03-30", "2029-05-07", "2029-05-28", "2029-12-25", "2029-12-26",
)

SCOTLAND_ONLY = (
    "2024-12-02",
    "2025-01-02", "2025-08-04", "2025-12-01",
    "2026-01-02", "2026-06-15", "2026-08-03", "2026-11-30",
    "2027-01-04", "2027-08-02", "2027-11-30",
    "2028-01-04", "2028-08-07", "2028-11-30",
    "2029-01-02", "2029-08-06", "2029-11-30",
)

ENGLAND_WALES_NORTHERN_IRELAND = (
    "2025-04-21", "2025-08-25",
    "2026-04-06", "2026-08-31",
    "2027-03-29", "2027-08-30",
    "2028-04-17", "2028-08-28",
    "2029-04-02", "2029-08-27",
)

NORTHERN_IRELAND_ONLY = (
    "2025-03-17", "2025-07-14",
    "2026-03-17", "2026-07-13",
    "2027-03-17", "2027-07-12",
    "2028-03-17", "2028-07-12",
    "2029-03-19", "2029-07-12",
)
ON_FILE = {
    day
    for group in (
        EVERY_PART,
        SCOTLAND_ONLY,
        ENGLAND_WALES_NORTHERN_IRELAND,
        NORTHERN_IRELAND_ONLY,
    )
    for day in group
}
ON_FILE_DAYS = {date.fromisoformat(day) for day in ON_FILE}
# The last day the list covers.
LAST_ON_FILE = date(2029, 12, 31)

SOURCES = json.loads((MODEL_DIR / "sources.json").read_text())["sources"]


def _node(arguments: list[str], stdin: str) -> str:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    completed = subprocess.run(
        ["node", *arguments],
        input=stdin,
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
    )
    return completed.stdout


def _answers(claims: list[dict[str, object]]) -> list[dict[str, object]]:
    """Every claim run through the wrapper in one call, as answers or refusals."""
    return json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))


def test_module_matches_the_committed_bend_source() -> None:
    """MODEL.bend and the built module must be the two files the hash record names.

    This catches one changed without the other. It does not rebuild the module: the
    library's check (``check.py``) does that, and compares the result byte for byte.
    """
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "app_scam_deadlines.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "app_scam_deadlines.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from app_scam_deadlines.mjs.sha256: "
            "run rules/app_scam_deadlines/build.sh"
        )


def _the_days(
    claim: dict[str, object],
) -> tuple[date, set[date], list[tuple[date, date | None]]]:
    """The report, the bank holidays, and each request with the day it was answered,
    or None when it has not been answered yet."""
    reported = date.fromisoformat(str(claim["reported_on"]))
    # A claim that leaves the list out is counted with the list on file.
    holidays = (
        {date.fromisoformat(str(day)) for day in claim["bank_holidays"]}
        if "bank_holidays" in claim
        else set(ON_FILE_DAYS)
    )
    pauses: list[tuple[date, date | None]] = []
    for request in claim.get("information_requests", []):
        asked = date.fromisoformat(str(request["requested_on"]))
        answered = (
            date.fromisoformat(str(request["answered_on"]))
            if "answered_on" in request
            else None
        )
        pauses.append((asked, answered))
    return reported, holidays, pauses


def _nth(count: int, holds: Callable[[date], bool], start: date) -> date:
    """The count-th day after the start on which the predicate holds: the start
    itself is never counted."""
    day = start
    for _ in range(count):
        day += timedelta(days=1)
        while not holds(day):
            day += timedelta(days=1)
    return day


def _time_limits(claim: dict[str, object]) -> tuple[date, date | None, date]:
    """The contract's plain arithmetic: the 35th business day after the report, the
    fifth day counted when no request stops the clock (or None when it falls after
    the 35th business day), and the time limit the two of them give."""
    reported, holidays, pauses = _the_days(claim)

    def business(day: date) -> bool:
        return day.weekday() < 5 and day not in holidays

    def stopped(day: date) -> bool:
        return any(
            asked <= day and (answered is None or day < answered)
            for asked, answered in pauses
        )

    close = _nth(35, business, reported)
    fifth: date | None = None
    day = reported
    found = 0
    while day < close and found < 5:
        day += timedelta(days=1)
        if business(day) and not stopped(day):
            found += 1
            if found == 5:
                fifth = day
    return close, fifth, fifth if fifth is not None else close


def _on_file_used() -> dict[str, object]:
    """What an answer says of the list on file, from sources.json and not from the wrapper."""
    (source,) = [x for x in SOURCES if x["file"] == "govuk-bank-holidays.json"]
    return {
        "source": "on_file",
        "list": source["url"],
        "read_on": source["read_on"],
        "sha256": source["sha256"],
        "covers_to": LAST_ON_FILE.isoformat(),
    }


def _by_hand(claim: dict[str, object]) -> dict[str, object]:
    """The contract's plain arithmetic for one claim, worked out again in Python.

    It takes the same reading as the model of which days a request stops (the day it
    is sent, and not the day it is answered), so it checks the arithmetic under that
    reading and not the reading itself.

    Every answer key, in the order the wrapper lays them out, including the
    comparison with the payment and the receiving firm's contribution when the
    matching facts were given.
    """
    close, fifth, limit = _time_limits(claim)
    answer: dict[str, object] = {
        "bank_holidays_used": (
            {"source": "given"}
            if "bank_holidays" in claim
            else _on_file_used()
        ),
        "thirty_fifth_business_day": close.isoformat(),
        "fifth_counted_day": fifth.isoformat() if fifth is not None else None,
        "time_limit": limit.isoformat(),
        "time_limit_is_the_fifth_counted_day": fifth is not None,
    }
    if "paid_on" in claim:
        answer["paid_within_the_time_limit"] = (
            date.fromisoformat(str(claim["paid_on"])) <= limit
        )
    if "contribution" in claim:
        contribution = claim["contribution"]
        assert isinstance(contribution, dict)
        _, holidays, _ = _the_days(claim)
        notified = date.fromisoformat(str(contribution["notified_on"]))
        due = _nth(5, lambda day: day.weekday() < 5 and day not in holidays, notified)
        paid: dict[str, object] = {"due_by": due.isoformat()}
        if "paid_on" in contribution:
            paid["paid_in_time"] = (
                date.fromisoformat(str(contribution["paid_on"])) <= due
            )
        answer["contribution"] = paid
    return answer


def test_worked_examples_give_the_hand_worked_answers() -> None:
    """The hand-worked cases in examples.json, all run through the wrapper at once.

    Each case's input is the defaults with the case's own facts written over them,
    only the five fact keys kept; every case's expect must come back whole, and the
    plain arithmetic worked out again in Python must give the same.
    """
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    skip = ("name", "source", "working", "expect")
    cases = [
        {
            key: value
            for key, value in {**doc["defaults"], **case}.items()
            if key in FACT_KEYS and key not in skip
        }
        for case in doc["cases"]
    ]
    answers = _answers(cases)
    for case, claim, entry in zip(doc["cases"], cases, answers, strict=True):
        assert entry == {"answer": case["expect"]}, case["name"]
        assert _by_hand(claim) == case["expect"], case["name"]
    names = [case["name"] for case in doc["cases"]]
    assert len(set(names)) == len(names)
    assert len(names) >= 20


def _random_claim(
    rng: random.Random,
    requests_at_least: int = 0,
    contribution_always: bool = False,
    holidays_at_least: int = 0,
) -> dict[str, object]:
    """One made-up claim, covering every edge the contract names (see the docstrings
    of the tests that use it)."""
    if rng.random() < 1 / 50:
        first, last = CENTURY_FIRST, CENTURY_LAST
    else:
        first, last = FIRST_DAY, LAST_ORDINARY_DAY
    reported = first + timedelta(days=rng.randrange((last - first).days + 1))
    # The bank holidays: none, a few, or a run of them, drawn from the 80 days after
    # the report. Weekends and repeats can come up.
    holidays: list[str] = []
    count = rng.randrange(holidays_at_least, 41)
    if count:
        if rng.random() < 0.25:
            opening = rng.randrange(0, 80)
            run = rng.randrange(1, min(11, 81 - opening))
            holidays = [
                (reported + timedelta(days=opening + i)).isoformat() for i in range(run)
            ]
        else:
            holidays = [
                (reported + timedelta(days=rng.randrange(0, 81))).isoformat()
                for _ in range(count)
            ]
            if rng.random() < 0.2:
                holidays.append(holidays[0])
    claim: dict[str, object] = {
        "reported_on": reported.isoformat(),
        "bank_holidays": holidays,
    }
    # The requests for information: up to four, each asked within 60 days of the
    # report and answered the same day, up to 70 days later, or not at all.
    requests: list[dict[str, object]] = []
    for _ in range(rng.randrange(requests_at_least, 5)):
        asked = reported + timedelta(days=rng.randrange(0, 61))
        roll = rng.random()
        if roll < 0.2:
            requests.append(
                {"requested_on": asked.isoformat(), "answered_on": asked.isoformat()}
            )
        elif roll < 0.6:
            requests.append(
                {
                    "requested_on": asked.isoformat(),
                    "answered_on": (
                        asked + timedelta(days=rng.randrange(1, 71))
                    ).isoformat(),
                }
            )
        else:
            requests.append({"requested_on": asked.isoformat()})
    if requests:
        claim["information_requests"] = requests
    # The payment: near the time limit, or on the day of the report.
    _, _, limit = _time_limits(claim)
    if rng.random() < 0.5:
        claim["paid_on"] = (
            rng.choice(
                (limit - timedelta(days=1), limit, limit + timedelta(days=1), reported)
            )
        ).isoformat()
    # The contribution: notified within 60 days of the victim being paid (of the report,
    # where no payment is given), paid on or beside its due day, or not yet. A notice
    # before the victim was paid is refused, and is tested with the other refusals.
    if contribution_always or rng.random() < 0.4:
        start = date.fromisoformat(str(claim.get("paid_on", reported.isoformat())))
        notified = start + timedelta(days=rng.randrange(0, 61))
        _, bank_holidays, _ = _the_days(claim)
        due = _nth(
            5, lambda day: day.weekday() < 5 and day not in bank_holidays, notified
        )
        contribution: dict[str, object] = {"notified_on": notified.isoformat()}
        if rng.random() >= 0.25:
            contribution["paid_on"] = (
                rng.choice((due - timedelta(days=1), due, due + timedelta(days=1)))
            ).isoformat()
        claim["contribution"] = contribution
    return claim


def test_answers_match_the_calendar_on_random_claims() -> None:
    """3,000 made-up claims answered exactly as the plain arithmetic gives.

    The reports run from the day the rules began to 2030, and one in fifty from 2096
    to 2104, crossing the year 2100, which is not a leap year. The bank holidays are
    drawn from the 80 days after the report, with runs of them, weekends and
    repeats; up to four requests stop the clock; the payment and the contribution
    land beside their deadlines. The whole answer must come back the same as worked
    out by hand.
    """
    rng = random.Random(2025)
    claims = [_random_claim(rng) for _ in range(3_000)]
    answers = _answers(claims)
    for claim, entry in zip(claims, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim


def test_every_day_of_seven_years_falls_on_the_right_day_of_the_week() -> None:
    """Every report day from the day the rules began to the end of 2031, with no bank
    holidays and no requests, answered exactly as the plain arithmetic gives. This
    walks every weekday, every month end and the leap day of 2028."""
    claims: list[dict[str, object]] = []
    day = FIRST_DAY
    while day <= date(2031, 12, 31):
        claims.append({"reported_on": day.isoformat(), "bank_holidays": []})
        day += timedelta(days=1)
    answers = _answers(claims)
    for claim, entry in zip(claims, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim


def test_the_ends_of_february_and_of_the_year_to_2199() -> None:
    """Claims reported around the end of February and the end of December of every
    year from 2032 to 2199, with no bank holidays and no requests: each answer is the
    plain arithmetic's. This crosses every leap day, and the century year 2100, which
    is not a leap year, that the day-by-day walk above stops short of."""
    claims: list[dict[str, object]] = [
        {"reported_on": date(year, month, day).isoformat(), "bank_holidays": []}
        for year in range(2032, 2200)
        for month, day in (
            (2, 20),
            (2, 23),
            (2, 26),
            (2, 27),
            (2, 28),
            (12, 20),
            (12, 24),
        )
        if date(year, month, day) <= date(2199, 11, 1) or month == 2
    ]
    answers = _answers(claims)
    assert len(answers) == len(claims) > 1_000
    for claim, result in zip(claims, answers, strict=True):
        assert result == {"answer": _by_hand(claim)}, claim


def test_what_the_proofs_say_holds_on_random_claims() -> None:
    """What the proofs establish must hold of every answer, checked straight off it.

    The time limit never falls after the 35th business day; the 35th business day and
    the time limit are Monday to Friday and not bank holidays; the answer says the
    time limit is the fifth counted day exactly when it names one, and then the day
    it names is the time limit, and no request for information stops the clock on it.
    """
    rng = random.Random(2026)
    claims = [_random_claim(rng) for _ in range(2_000)]
    answers = _answers(claims)
    for claim, entry in zip(claims, answers, strict=True):
        answer = entry["answer"]
        limit = date.fromisoformat(answer["time_limit"])
        close = date.fromisoformat(answer["thirty_fifth_business_day"])
        _, holidays, pauses = _the_days(claim)
        assert limit <= close
        for day in (limit, close):
            assert day.weekday() < 5, claim
            assert day not in holidays, claim
        named = answer["fifth_counted_day"]
        assert answer["time_limit_is_the_fifth_counted_day"] == (named is not None)
        if named is not None:
            fifth = date.fromisoformat(named)
            assert fifth == limit, claim
            assert not any(
                asked <= fifth and (answered is None or fifth < answered)
                for asked, answered in pauses
            ), claim


def test_stopping_the_clock_never_brings_the_time_limit_forward() -> None:
    """2,000 made-up claims with at least one request for information: taking the
    requests away never moves the time limit later, and the 35th business day, which
    no request touches, is the same either way."""
    rng = random.Random(2027)
    claims = [_random_claim(rng, requests_at_least=1) for _ in range(2_000)]
    pairs: list[dict[str, object]] = []
    for claim in claims:
        pairs.append(claim)
        pairs.append({k: v for k, v in claim.items() if k != "information_requests"})
    answers = _answers(pairs)
    for claim, (with_entry, without_entry) in zip(
        claims, zip(answers[::2], answers[1::2], strict=True), strict=True
    ):
        stopped = with_entry["answer"]
        running = without_entry["answer"]
        assert (
            stopped["thirty_fifth_business_day"] == running["thirty_fifth_business_day"]
        ), claim
        assert date.fromisoformat(stopped["time_limit"]) >= date.fromisoformat(
            running["time_limit"]
        ), claim


def test_another_bank_holiday_never_brings_a_day_forward() -> None:
    """1,000 made-up claims: writing one more working day into the bank holidays
    never brings the time limit, the 35th business day or the day the contribution
    is due by forward; writing in a Saturday or Sunday, or a day already listed,
    changes nothing at all."""
    rng = random.Random(2028)
    cases: list[dict[str, object]] = []
    for _ in range(1_000):
        claim = _random_claim(rng, contribution_always=True, holidays_at_least=1)
        cases.append(claim)
        reported, holidays, _ = _the_days(claim)
        working = reported + timedelta(days=1)
        while working.weekday() >= 5 or working in holidays:
            working += timedelta(days=1)
        rest = reported + timedelta(days=1)
        while rest.weekday() < 5:
            rest += timedelta(days=1)
        cases.append(
            {**claim, "bank_holidays": [*claim["bank_holidays"], working.isoformat()]}
        )
        cases.append(
            {**claim, "bank_holidays": [*claim["bank_holidays"], rest.isoformat()]}
        )
        cases.append(
            {
                **claim,
                "bank_holidays": [*claim["bank_holidays"], claim["bank_holidays"][0]],
            }
        )
    answers = _answers(cases)
    for quarter in range(0, len(answers), 4):
        claim = cases[quarter]
        base, later, weekend, again = answers[quarter : quarter + 4]
        assert set(base) == {"answer"} and set(later) == {"answer"}, claim
        for key in ("time_limit", "thirty_fifth_business_day"):
            assert date.fromisoformat(later["answer"][key]) >= date.fromisoformat(
                base["answer"][key]
            ), (claim, key)
        assert date.fromisoformat(
            later["answer"]["contribution"]["due_by"]
        ) >= date.fromisoformat(base["answer"]["contribution"]["due_by"]), claim
        assert weekend == base, claim
        assert again == base, claim


def test_the_order_of_the_lists_makes_no_difference() -> None:
    """500 made-up claims: shuffling the bank holidays and the requests for
    information among themselves leaves the answer the same."""
    rng = random.Random(2029)
    pairs: list[dict[str, object]] = []
    for _ in range(500):
        claim = _random_claim(rng)
        shuffled = dict(claim)
        holidays = list(claim["bank_holidays"])
        assert isinstance(holidays, list)
        rng.shuffle(holidays)
        shuffled["bank_holidays"] = holidays
        if "information_requests" in claim:
            requests = list(claim["information_requests"])
            assert isinstance(requests, list)
            rng.shuffle(requests)
            shuffled["information_requests"] = requests
        pairs += [claim, shuffled]
    answers = _answers(pairs)
    for first, second in zip(answers[::2], answers[1::2], strict=True):
        assert first == second


def test_a_request_answered_the_same_day_changes_nothing() -> None:
    """500 made-up claims: a request for information answered on the day it was
    asked stops the clock on no day at all, and so leaves the answer the same."""
    rng = random.Random(2030)
    pairs: list[dict[str, object]] = []
    for _ in range(500):
        claim = _random_claim(rng)
        reported, _, _ = _the_days(claim)
        asked = (reported + timedelta(days=rng.randrange(0, 61))).isoformat()
        pairs.append(claim)
        pairs.append(
            {
                **claim,
                "information_requests": [
                    *claim.get("information_requests", []),
                    {"requested_on": asked, "answered_on": asked},
                ],
            }
        )
    answers = _answers(pairs)
    for first, second in zip(answers[::2], answers[1::2], strict=True):
        assert first == second


def _valid_claim() -> dict[str, object]:
    """A clean claim the wrapper answers: reported on a Monday, one bank holiday."""
    return {
        "reported_on": "2025-01-06",
        "bank_holidays": ["2025-04-07"],
        "paid_on": "2025-01-13",
        "contribution": {"notified_on": "2025-01-20", "paid_on": "2025-01-27"},
    }


def _spoilt_claims() -> list[tuple[dict[str, object], str]]:
    """One claim spoilt in each of the ways the wrapper must refuse, each beside the
    start of the message it must be refused with."""
    good = _valid_claim()
    cases: list[tuple[dict[str, object], str]] = [
        ({**good, "reported_on": "2024-10-06"}, "reported_on is before 2024-10-07"),
        (
            {**good, "reported_on": "2025-02-30"},
            "reported_on is not a day of the calendar",
        ),
        (
            {**good, "reported_on": "2025-1-6"},
            "reported_on must be a date written YYYY-MM-DD",
        ),
        (
            {**good, "reported_on": "1999-12-31"},
            "reported_on must be from 2000-01-01 to 2199-12-31",
        ),
        ({**good, "extra_field": 1}, "extra_field is not one of the facts of a claim"),
        (
            {
                **good,
                "information_requests": [
                    {"requested_on": "2025-01-03", "answered_on": "2025-01-04"}
                ],
            },
            "information_requests[0].requested_on is before reported_on",
        ),
        (
            {
                **good,
                "information_requests": [
                    {"requested_on": "2025-01-10", "answered_on": "2025-01-09"}
                ],
            },
            "information_requests[0].answered_on is before its requested_on",
        ),
        ({**good, "paid_on": "2025-01-05"}, "paid_on is before reported_on"),
        (
            {**good, "contribution": {"notified_on": "2025-01-05"}},
            "contribution.notified_on is before reported_on",
        ),
        (
            {
                **good,
                "contribution": {"notified_on": "2025-01-20", "paid_on": "2025-01-15"},
            },
            "contribution.paid_on is before contribution.notified_on",
        ),
        (
            {**good, "contribution": {"notified_on": "2025-01-10"}},
            "contribution.notified_on is before paid_on",
        ),
        (
            {**good, "contribution": {"notified_on": "2025-01-12", "paid_on": "2025-01-14"}},
            "contribution.notified_on is before paid_on",
        ),
        (
            {**good, "bank_holidays": ["2025-01-07"] * (MOST_HOLIDAYS + 1)},
            "bank_holidays must list no more than 400",
        ),
        (
            {
                **good,
                "information_requests": [
                    {"requested_on": "2025-01-07", "answered_on": "2025-01-08"}
                ]
                * (MOST_REQUESTS + 1),
            },
            "information_requests must list no more than 100",
        ),
    ]
    request = {"requested_on": "2025-01-07", "answered_on": "2025-01-08"}
    cases += [
        (
            {**good, "reported_on": "2200-01-01"},
            "reported_on must be from 2000-01-01 to 2199-12-31",
        ),
        (
            {**good, "reported_on": "2025-02-29"},
            "reported_on is not a day of the calendar",
        ),
        (
            {**good, "bank_holidays": ["2100-02-29"]},
            "bank_holidays[0] is not a day of the calendar",
        ),
        (
            {**good, "bank_holidays": ["2200-01-01"]},
            "bank_holidays[0] must be from 2000-01-01 to 2199-12-31",
        ),
        ({**good, "bank_holidays": 7}, "bank_holidays must be a list"),
        ({**good, "paid_on": None}, "paid_on must be a date written YYYY-MM-DD"),
        (
            {**good, "information_requests": [{**request, "answered_on": None}]},
            "information_requests[0].answered_on must be a date written YYYY-MM-DD",
        ),
        (
            {**good, "information_requests": [{**request, "extra_field": 1}]},
            "extra_field is not one of the facts of a request for information",
        ),
        (
            {**good, "information_requests": [{"answered_on": "2025-01-08"}]},
            "information_requests[0].requested_on must be a date written YYYY-MM-DD",
        ),
        (
            {**good, "information_requests": [7]},
            "a request for information must be an object",
        ),
        (
            {**good, "information_requests": request},
            "information_requests must be a list",
        ),
        (
            {**good, "contribution": {"notified_on": "2025-01-20", "extra_field": 1}},
            "extra_field is not one of the facts of contribution",
        ),
        (
            {**good, "contribution": {"paid_on": "2025-01-27"}},
            "contribution.notified_on must be a date written YYYY-MM-DD",
        ),
        ({**good, "contribution": []}, "contribution must be an object"),
        # An answer after the last day a bank holiday can be given for is not given.
        (
            {"reported_on": "2199-12-01", "bank_holidays": []},
            "the 35th business day would fall after 2199-12-31",
        ),
        # With the list on file, an answer after the last day it covers is not given.
        (
            {"reported_on": "2029-11-08"},
            "the 35th business day after reported_on would fall after 2029-12-31, "
            "the last day the bank holidays on file cover: give bank_holidays",
        ),
        (
            {"reported_on": "2199-12-01"},
            "the 35th business day after reported_on would fall after 2029-12-31, "
            "the last day the bank holidays on file cover: give bank_holidays",
        ),
        (
            {
                "reported_on": "2029-11-05",
                "contribution": {"notified_on": "2029-12-21"},
            },
            "the 5th business day after contribution.notified_on would fall after "
            "2029-12-31, the last day the bank holidays on file cover: give bank_holidays",
        ),
        ({**good, "bank_holidays": None}, "bank_holidays must be a list"),
        (
            {
                "reported_on": "2199-10-01",
                "bank_holidays": [],
                "contribution": {"notified_on": "2199-12-27"},
            },
            "the day the contribution is due would fall after 2199-12-31",
        ),
    ]
    # Every weekday of the 366 days after the notification listed as a bank holiday,
    # so no fifth business day ever comes for the receiving firm.
    notified = date(2025, 6, 2)
    cases.append(
        (
            {
                **good,
                "bank_holidays": [
                    (notified + timedelta(days=i)).isoformat()
                    for i in range(1, SEARCH + 1)
                    if (notified + timedelta(days=i)).weekday() < 5
                ],
                "contribution": {"notified_on": notified.isoformat()},
            },
            "no fifth business day comes within 366 days of contribution.notified_on",
        )
    )
    # Every weekday of the 366 days after the report listed as a bank holiday, so no
    # 35th business day ever comes.
    reported = date.fromisoformat(str(good["reported_on"]))
    wall = [
        (reported + timedelta(days=i)).isoformat()
        for i in range(1, SEARCH + 1)
        if (reported + timedelta(days=i)).weekday() < 5
    ]
    cases.append(
        (
            {**good, "bank_holidays": wall},
            "no 35th business day comes within 366 days of reported_on",
        )
    )
    return cases


def test_the_runner_refuses_what_it_cannot_answer() -> None:
    """A claim the wrapper cannot answer is refused with the plain message, never
    guessed at; the valid claim beside them is answered."""
    cases = _spoilt_claims()
    answers = _answers([_valid_claim(), *[claim for claim, _ in cases]])
    good = answers[0]
    assert good == {"answer": _by_hand(_valid_claim())}, good
    for (claim, prefix), entry in zip(cases, answers[1:], strict=True):
        assert set(entry) == {"refused"}, claim
        message = entry["refused"]
        assert isinstance(message, str) and message.startswith(prefix), (claim, message)
    # What is not a claim at all is refused too.
    for entry in _answers([None, [], 7, "a claim"]):  # type: ignore[list-item]
        assert entry["refused"] == "a claim must be an object"


def test_a_contribution_notified_before_the_victim_was_paid_is_refused() -> None:
    """Rules 5.1 and 5.9(1): the contribution becomes payable once the victim has been
    paid, and must not be asked for before then. A notice dated the day before the
    victim was paid is refused, so the receiving firm is never shown as late on a
    request it did not yet owe. A notice the same day is answered (the rule counts in
    whole days), and so is one where no day of payment is given, which the rule cannot
    check."""
    good = _valid_claim()
    paid = date.fromisoformat(str(good["paid_on"]))
    day_before = {**good, "contribution": {"notified_on": (paid - timedelta(days=1)).isoformat()}}
    same_day = {**good, "contribution": {"notified_on": paid.isoformat()}}
    unpaid = {k: v for k, v in day_before.items() if k != "paid_on"}
    refused, answered, unchecked = _answers([day_before, same_day, unpaid])
    assert refused["refused"].startswith("contribution.notified_on is before paid_on"), refused
    assert answered == {"answer": _by_hand(same_day)}, answered
    assert unchecked == {"answer": _by_hand(unpaid)}, unchecked


# ---------------------------------------------------------------------------------------
# The bank holidays on file


def _module_list() -> list[str]:
    """The list the built module holds, written out as YYYY-MM-DD, in its own order."""
    script = (
        "import m from './app_scam_deadlines.mjs';"
        "const out = []; let l = m.holidays_on_file();"
        "while (l.$ === 'Con') { const d = l.head;"
        " out.push([2000 + Number(d.year), Number(d.month), Number(d.day)]); l = l.tail; }"
        "console.log(JSON.stringify(out));"
    )
    found = json.loads(_node(["--input-type=module", "-e", script], ""))
    return [date(y, m, d).isoformat() for y, m, d in found]


def test_the_groups_of_the_list_on_file_are_as_the_gov_uk_file_gives_them() -> None:
    """The four groups, written from the file apart from the model, hold 32, 17, 10 and
    10 days, which are the 42 of England and Wales, the 49 of Scotland and the 52 of
    Northern Ireland, 69 different days in all, from 7 October 2024 to 31 December
    2029."""
    groups = (
        EVERY_PART,
        SCOTLAND_ONLY,
        ENGLAND_WALES_NORTHERN_IRELAND,
        NORTHERN_IRELAND_ONLY,
    )
    assert [len(g) for g in groups] == [32, 17, 10, 10]
    assert len(set().union(*groups)) == 69
    assert len(EVERY_PART + ENGLAND_WALES_NORTHERN_IRELAND) == 42
    assert len(EVERY_PART + SCOTLAND_ONLY) == 49
    assert len(EVERY_PART + ENGLAND_WALES_NORTHERN_IRELAND + NORTHERN_IRELAND_ONLY) == 52
    assert min(ON_FILE_DAYS) >= FIRST_DAY and max(ON_FILE_DAYS) <= LAST_ON_FILE


def test_the_module_holds_exactly_the_list_on_file() -> None:
    """What the built module lists as its bank holidays is, as a set, the union of the
    three GOV.UK lists held above: no day more, none fewer."""
    listed = _module_list()
    assert {date.fromisoformat(day) for day in listed} == ON_FILE_DAYS
    assert len(set(listed)) == 69


def test_the_list_on_file_is_the_one_sources_json_records() -> None:
    """The address, the day and the hash the wrapper names for the list on file are the
    ones in sources.json, so one cannot be refreshed without the other."""
    (source,) = [x for x in SOURCES if x["file"] == "govuk-bank-holidays.json"]
    (entry,) = _answers([{"reported_on": "2025-04-03"}])
    used = entry["answer"]["bank_holidays_used"]
    assert used["list"] == source["url"] == "https://www.gov.uk/bank-holidays.json"
    assert used["read_on"] == source["read_on"]
    assert used["sha256"] == source["sha256"]
    assert used["covers_to"] == LAST_ON_FILE.isoformat()
    assert used == _on_file_used() | {"source": "on_file"}


def test_a_claim_that_gives_a_list_says_so() -> None:
    """A list given, even an empty one, is the list used, and the answer says so."""
    first, second, third = _answers(
        [
            {"reported_on": "2025-11-27", "bank_holidays": []},
            {"reported_on": "2025-11-27", "bank_holidays": ["2025-12-02"]},
            {"reported_on": "2025-11-27"},
        ]
    )
    assert first["answer"]["bank_holidays_used"] == {"source": "given"}
    assert second["answer"]["bank_holidays_used"] == {"source": "given"}
    assert third["answer"]["bank_holidays_used"]["source"] == "on_file"
    # An empty list is used as it is: 1 December is a business day, so five days on is
    # Thursday 4 December; the list on file, with St Andrew's Day on it, gives Friday 5.
    assert first["answer"]["time_limit"] == "2025-12-04"
    assert third["answer"]["time_limit"] == "2025-12-05"


def test_leaving_the_list_out_is_giving_the_list_on_file() -> None:
    """Every worked example that leaves bank_holidays out gives the same answer, apart
    from which list it says it used, when the list on file is given as a list."""
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    left_out = [
        {k: v for k, v in {**doc["defaults"], **case}.items() if k in FACT_KEYS}
        for case in doc["cases"]
        if "bank_holidays" not in {**doc["defaults"], **case}
    ]
    assert len(left_out) >= 25
    given = [{**claim, "bank_holidays": sorted(ON_FILE)} for claim in left_out]
    for claim, first, second in zip(
        left_out, _answers(left_out), _answers(given), strict=True
    ):
        assert first["answer"].pop("bank_holidays_used")["source"] == "on_file", claim
        assert second["answer"].pop("bank_holidays_used") == {"source": "given"}, claim
        assert first == second, claim


def test_every_report_day_to_the_end_of_the_list_is_answered_or_refused_as_the_calendar_says() -> None:
    """Every report day from the day the rules began to 31 December 2030, the list left
    out: answered exactly as the plain arithmetic with the list on file gives where the
    35th business day falls on or before 31 December 2029, and refused where it falls
    after it. The last report day answered is Wednesday 7 November 2029."""
    claims: list[dict[str, object]] = []
    day = FIRST_DAY
    while day <= date(2030, 12, 31):
        claims.append({"reported_on": day.isoformat()})
        day += timedelta(days=1)
    answers = _answers(claims)
    answered = []
    for claim, entry in zip(claims, answers, strict=True):
        hand = _by_hand(claim)
        if date.fromisoformat(str(hand["thirty_fifth_business_day"])) <= LAST_ON_FILE:
            assert entry == {"answer": hand}, claim
            answered.append(claim["reported_on"])
        else:
            assert entry == {
                "refused": "the 35th business day after reported_on would fall after "
                "2029-12-31, the last day the bank holidays on file cover: give "
                "bank_holidays"
            }, claim
    assert answered[-1] == "2029-11-07"
    assert "2029-11-08" not in answered
    assert len(answered) == (date(2029, 11, 7) - FIRST_DAY).days + 1


def test_the_receiving_firms_day_is_refused_after_the_end_of_the_list() -> None:
    """Notified on every day of December 2029 on a claim reported on 5 November 2029, the
    list left out: the fifth business day after is answered while it falls on or before
    31 December 2029, and refused after it. The last notice answered is Thursday 20
    December 2029, which is due on Monday 31 December."""
    refusal = (
        "the 5th business day after contribution.notified_on would fall after "
        "2029-12-31, the last day the bank holidays on file cover: give bank_holidays"
    )
    claims = [
        {
            "reported_on": "2029-11-05",
            "contribution": {"notified_on": date(2029, 12, d).isoformat()},
        }
        for d in range(1, 32)
    ]
    answered = []
    for claim, entry in zip(claims, _answers(claims), strict=True):
        hand = _by_hand(claim)
        if date.fromisoformat(str(hand["contribution"]["due_by"])) <= LAST_ON_FILE:
            assert entry == {"answer": hand}, claim
            answered.append(claim["contribution"]["notified_on"])
        else:
            assert entry == {"refused": refusal}, claim
    assert answered[-1] == "2029-12-20"
    assert _by_hand(claims[19])["contribution"]["due_by"] == "2029-12-31"


def test_a_list_given_is_never_refused_for_the_end_of_the_list_on_file() -> None:
    """The refusal belongs to the list on file. The claims it refuses are answered when
    a list is given, empty or not, up to the last day the wrapper accepts."""
    claims = [
        {"reported_on": "2029-11-08", "bank_holidays": []},
        {"reported_on": "2029-11-08", "bank_holidays": ["2030-01-01"]},
        {
            "reported_on": "2029-11-05",
            "bank_holidays": [],
            "contribution": {"notified_on": "2029-12-21"},
        },
        {"reported_on": "2100-06-01", "bank_holidays": []},
        {"reported_on": "2100-06-01", "bank_holidays": sorted(ON_FILE)},
    ]
    for claim, entry in zip(claims, _answers(claims), strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim
        assert entry["answer"]["bank_holidays_used"] == {"source": "given"}
    # Thursday 8 November 2029 with no holiday at all: 35 weekdays on is Thursday 27 December.
    assert _answers(claims)[0]["answer"]["thirty_fifth_business_day"] == "2029-12-27"


def test_answers_with_the_list_left_out_match_the_calendar_on_random_claims() -> None:
    """2,000 made-up claims reported anywhere from the day the rules began to the middle
    of 2030, with the list left out and with requests and contributions: each is
    answered as the plain arithmetic gives, with the list on file, or refused exactly
    when a day it counts to falls after 31 December 2029."""
    rng = random.Random(2031)
    claims: list[dict[str, object]] = []
    for _ in range(2_000):
        reported = FIRST_DAY + timedelta(days=rng.randrange(0, 2_000))
        notified = reported + timedelta(days=rng.randrange(0, 80))
        claim: dict[str, object] = {
            "reported_on": reported.isoformat(),
            "contribution": {"notified_on": notified.isoformat()},
        }
        if rng.random() < 0.5:
            asked = reported + timedelta(days=rng.randrange(0, 30))
            answered = asked + timedelta(days=rng.randrange(0, 20))
            claim["information_requests"] = [
                {"requested_on": asked.isoformat(), "answered_on": answered.isoformat()}
            ]
        claims.append(claim)
    for claim, entry in zip(claims, _answers(claims), strict=True):
        hand = _by_hand(claim)
        late = (
            date.fromisoformat(str(hand["thirty_fifth_business_day"])) > LAST_ON_FILE
            or date.fromisoformat(str(hand["contribution"]["due_by"])) > LAST_ON_FILE
        )
        if late:
            assert set(entry) == {"refused"}, claim
            assert "would fall after 2029-12-31" in entry["refused"], claim
        else:
            assert entry == {"answer": hand}, claim
