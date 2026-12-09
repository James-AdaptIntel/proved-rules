#!/usr/bin/env python3
"""Put deliberate errors into copies of MODEL.bend and show that each one is caught.

For every planted mistake, in a temporary copy of this folder: the changed model must
still be a well-formed model, ``bend PROOF.bend`` must refuse it, and at least one worked
example in ``examples.json`` must change.

"Refused" means the proofs as written no longer check against the changed model. On its
own that could mean only that a proof's wording stopped fitting, not that a claim became
false. So each mistake also names a claim in LAWS.bend that the mistake does make false;
that naming is a person's reading, checked here only to the extent that the claim exists.
This tests the claims and examples against the model, not the reading of the reimbursement
rules. The proofs use the arithmetic file of the neighbouring rule, which is copied beside
the model. Needs bend and Node.

    python3 mutation_check.py
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent

MODULE = "app_scam_deadlines.mjs"

# The keys a worked example carries that are not facts given to the rule.
NOT_FACTS = ("name", "source", "working", "expect")

# The neighbouring rule whose files this one imports.
SHARED = "app_scam_reimbursement"

# How many mistakes are tried at once, each in its own copy of the folder.
AT_ONCE = 3

# Seconds allowed for any one command.
TIME_LIMIT = 300

# Each planted mistake: its name, the text of MODEL.bend to replace, what to put in its
# place, and a claim in LAWS.bend that the mistake makes false.
MUTANTS: list[tuple[str, str, str, str]] = [
    # The calendar
    (
        "31 December 1999 taken for a Thursday",
        "def eve(+years: Nat) -> Nat:\n  match years:\n    case 0n:\n      4n",
        "def eve(+years: Nat) -> Nat:\n  match years:\n    case 0n:\n      3n",
        "the_first_day_of_2000_was_a_saturday",
    ),
    (
        "a leap year moving the day of the week on by one day",
        "    case True{}:\n      2n\n    case False{}:\n      1n",
        "    case True{}:\n      1n\n    case False{}:\n      1n",
        "a_year_on_is_every_day_of_it_counted",
    ),
    (
        "a year of 365 days moving the day of the week on by two days",
        "    case True{}:\n      2n\n    case False{}:\n      1n",
        "    case True{}:\n      2n\n    case False{}:\n      2n",
        "a_year_on_is_every_day_of_it_counted",
    ),
    (
        "January given 30 days",
        "    case 0n:\n      31n\n    case 1n+a:",
        "    case 0n:\n      30n\n    case 1n+a:",
        "the_rules_began_on_a_monday",
    ),
    (
        "February given 28 days every year",
        "29n",
        "28n",
        "the_day_after_28_february_2024",
    ),
    (
        "every fourth year a leap year",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Bool.and(Nat.is_eq(Nat.mod(year, 4n), 0n), Bool.not(Nat.is_eq(Nat.mod(year, 100n), 0n))))",
        "Bool.or(Nat.is_eq(Nat.mod(year, 400n), 0n), Nat.is_eq(Nat.mod(year, 4n), 0n))",
        "the_day_after_28_february_2100",
    ),
    (
        "after the last day of a month, the first of the same month",
        "Date{year, 1n+month, 1n}",
        "Date{year, month, 1n}",
        "the_day_after_28_february_2025",
    ),
    (
        "after 31 December, 1 January of the same year",
        "Date{1n+year, 1n, 1n}",
        "Date{year, 1n, 1n}",
        "the_day_after_31_december_2025",
    ),
    (
        "a number of days on stands still",
        "ahead(fewer, tomorrow(date))",
        "ahead(fewer, date)",
        "fifty_five_days_after_3_april_2025",
    ),
    # Business days
    (
        "Saturday a business day",
        "Nat.is_le(5n, weekday)",
        "Nat.is_le(6n, weekday)",
        "a_saturday_is_never_a_business_day",
    ),
    (
        "Friday not a business day",
        "Nat.is_le(5n, weekday)",
        "Nat.is_le(4n, weekday)",
        "five_business_days_from_a_thursday",
    ),
    (
        "bank holidays not looked at",
        "Bool.not(Bool.or(weekend(weekday), listed(date, holidays)))",
        "Bool.not(weekend(weekday))",
        "a_listed_bank_holiday_is_never_a_business_day",
    ),
    (
        "a bank holiday matched on the day of the month alone",
        "Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_eq(day_a, day_b)))",
        "Nat.is_eq(day_a, day_b)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    # Stopping the clock
    (
        "the day of the request counted",
        "Bool.and(no_later(requested, date), Bool.or(waiting, earlier(date, answered)))",
        "Bool.and(earlier(requested, date), Bool.or(waiting, earlier(date, answered)))",
        "the_day_of_a_request_still_waiting_is_stopped",
    ),
    (
        "the day of the answer not counted",
        "Bool.or(waiting, earlier(date, answered))",
        "Bool.or(waiting, no_later(date, answered))",
        "the_day_of_the_answer_is_not_stopped",
    ),
    (
        "a request still waiting stops nothing",
        "Bool.or(waiting, earlier(date, answered))",
        "earlier(date, answered)",
        "the_day_of_a_request_still_waiting_is_stopped",
    ),
    (
        "only the first request stops the clock",
        "Bool.or(stopped_by(date, pause), stopped(date, rest))",
        "stopped_by(date, pause)",
        "the_clock_is_stopped_while_any_request_stops_it",
    ),
    (
        "the clock stopped on every day once any request is made",
        "Bool.or(stopped_by(date, pause), stopped(date, rest))",
        "True{}",
        "a_request_that_does_not_stop_a_day_changes_nothing",
    ),
    (
        "a day counted though the clock is stopped",
        "Bool.and(business(weekday, date, holidays), Bool.not(stopped(date, pauses)))",
        "business(weekday, date, holidays)",
        "a_day_on_which_the_clock_is_stopped_does_not_count",
    ),
    # Counting the days
    (
        "the day of the report counted",
        "counts(next(weekday), tomorrow(date), holidays, pauses) <> flags(",
        "counts(weekday, date, holidays, pauses) <> flags(",
        "each_day_of_the_count_is_its_own_day",
    ),
    (
        "the day of the week not moved on",
        "flags(fewer, tomorrow(date), next(weekday), holidays, pauses)",
        "flags(fewer, tomorrow(date), weekday, holidays, pauses)",
        "each_day_of_the_count_is_its_own_day",
    ),
    (
        "a day that counts passed over",
        "after(nth(rest, 1n+others))",
        "after(nth(rest, 2n+others))",
        "a_day_is_found_when_enough_days_count",
    ),
    (
        "a later day found a day early",
        "      2n+days",
        "      1n+days",
        "the_day_found_counts",
    ),
    # The time limits
    (
        "four business days for five",
        "holidays, pauses), 5n)",
        "holidays, pauses), 4n)",
        "five_business_days_from_a_thursday",
    ),
    (
        "six business days for five",
        "holidays, pauses), 5n)",
        "holidays, pauses), 6n)",
        "five_business_days_from_a_thursday",
    ),
    (
        "34 business days for 35",
        "holidays, []), 35n)",
        "holidays, []), 34n)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "36 business days for 35",
        "holidays, []), 35n)",
        "holidays, []), 36n)",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "the 35th business day looked for in only 40 days",
        "flags(366n, reported, weekday(reported), holidays, [])",
        "flags(40n, reported, weekday(reported), holidays, [])",
        "thirty_five_business_days_across_easter_and_two_may_holidays",
    ),
    (
        "the fifth counted day looked for past the 35th business day",
        "flags(close_days(reported, holidays), reported, weekday(reported), holidays, pauses)",
        "flags(366n, reported, weekday(reported), holidays, pauses)",
        "the_fifth_counted_day_is_not_looked_for_past_the_35th_business_day",
    ),
    (
        "the later of the fifth counted day and the 35th business day taken",
        "Nat.min(1n+days, close)",
        "Nat.max(1n+days, close)",
        "a_fifth_counted_day_by_then_is_the_time_limit",
    ),
    (
        "a day taken to be before itself",
        "Nat.is_lt(day_a, day_b)",
        "Nat.is_le(day_a, day_b)",
        "done_on_the_last_day_is_in_time",
    ),
    (
        "no time limit when the clock stays stopped",
        "    case 0n:\n      close\n",
        "    case 0n:\n      0n\n",
        "with_no_fifth_counted_day_by_then_the_35th_business_day_is_the_time_limit",
    ),
    (
        "four business days for the receiving firm",
        "holidays, []), 5n)",
        "holidays, []), 4n)",
        "a_contribution_notified_before_christmas",
    ),
    (
        "the last day of the time limit counted as late",
        "no_later(done, ahead(days, start))",
        "earlier(done, ahead(days, start))",
        "done_on_the_last_day_is_in_time",
    ),
    (
        "nought taken for a day found",
        "Nat.is_lt(0n, days)",
        "True{}",
        "nought_is_no_day_found",
    ),
]


def _run(
    command: list[str], cwd: Path, stdin: str = ""
) -> subprocess.CompletedProcess[str]:
    # A run that does not finish is an error here, never counted as a mistake caught.
    return subprocess.run(
        command,
        cwd=cwd,
        input=stdin,
        capture_output=True,
        text=True,
        check=False,
        timeout=TIME_LIMIT,
    )


def _facts(defaults: dict, case: dict) -> dict:
    """A worked example as the facts given to the rule: the defaults with the case's own
    facts written over them."""
    facts = {**defaults, **case}
    return {fact: value for fact, value in facts.items() if fact not in NOT_FACTS}


def _changed(result: dict, expect: dict) -> bool:
    answer = result.get("answer", {})
    return any(answer.get(fact) != wanted for fact, wanted in expect.items())


def _wrong_examples(folder: Path) -> int:
    examples = json.loads((folder / "examples.json").read_text())
    inputs = [_facts(examples["defaults"], case) for case in examples["cases"]]
    build = _run(["bend", "MODEL.bend", "-o", MODULE], folder)
    if build.returncode:
        raise RuntimeError(f"the mutant did not build: {build.stderr}")
    answers = _run(["node", "run_model.mjs"], folder, json.dumps(inputs))
    if answers.returncode:
        raise RuntimeError(f"the mutant did not run: {answers.stderr}")
    pairs = zip(json.loads(answers.stdout), examples["cases"], strict=True)
    return sum(_changed(result, case["expect"]) for result, case in pairs)


def _not_refused(proofs: subprocess.CompletedProcess[str]) -> str:
    """How a proofs run that was not a refusal ended. Only a run that finished cleanly and
    printed that every proof checks is called PASSED; anything else is a run that broke,
    reported with what the tool said so that it can be looked into."""
    if proofs.returncode == 0 and "ALL PROOFS CHECK" in proofs.stdout:
        return "PASSED"
    lines = (proofs.stderr or proofs.stdout).splitlines()[:6]
    said = " | ".join(line.strip() for line in lines if line.strip())[:600]
    return (
        f"NEITHER REFUSED NOR PASSED (the run ended with code {proofs.returncode}"
        f" and said: {said or 'nothing'})"
    )


def _check(
    number: int, mutant: tuple[str, str, str, str], scratch: Path
) -> tuple[bool, str]:
    name, old, new, false_claim = mutant
    folder = scratch / f"mutant{number}" / HERE.name
    shutil.copytree(
        HERE, folder, ignore=shutil.ignore_patterns("__pycache__", ".pytest_cache")
    )
    # The files of the neighbouring rule that this one imports, kept beside the copy.
    (folder.parent / SHARED).mkdir()
    for shared in (HERE.parent / SHARED).glob("*.bend"):
        shutil.copy(shared, folder.parent / SHARED / shared.name)
    model = folder / "MODEL.bend"
    source = model.read_text()
    if source.count(old) != 1:
        raise RuntimeError(f"{name}: the text to replace is not in MODEL.bend once")
    if f"law {false_claim}:" not in (folder / "LAWS.bend").read_text():
        raise RuntimeError(f"{name}: there is no claim called {false_claim}")
    model.write_text(source.replace(old, new))
    sound = _run(["bend", "MODEL.bend", "--check-only"], folder)
    if "ALL PROOFS CHECK" not in sound.stdout:
        raise RuntimeError(
            f"{name}: the changed model is not a well-formed model\n{sound.stdout}"
        )
    proofs = _run(["bend", "PROOF.bend"], folder)
    # Refused means a proof was found not to check, at a named place in PROOF.bend. A run
    # that fails some other way, such as a file that is not there, is not a refusal.
    refused = (
        proofs.returncode != 0
        and "ALL PROOFS CHECK" not in proofs.stdout
        and "SOME PROOFS FAIL" in proofs.stderr
        and "Location:" in proofs.stderr
    )
    wrong = _wrong_examples(folder)
    shutil.rmtree(folder.parent, ignore_errors=True)
    verdict = "refused" if refused else _not_refused(proofs)
    return (
        refused and wrong > 0,
        f"{name}: proofs {verdict}, {wrong} worked examples changed",
    )


def main() -> int:
    if not MUTANTS:
        print("there are no planted mistakes to try, so nothing was shown")
        return 1
    with tempfile.TemporaryDirectory() as scratch, ThreadPoolExecutor(AT_ONCE) as pool:
        results = list(
            pool.map(
                lambda numbered: _check(*numbered, Path(scratch)), enumerate(MUTANTS)
            )
        )
    for _, line in results:
        print(line)
    caught = [ok for ok, _ in results]
    print(f"{sum(caught)} of {len(MUTANTS)} caught")
    return 0 if all(caught) else 1


if __name__ == "__main__":
    sys.exit(main())
