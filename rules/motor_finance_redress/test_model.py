"""Motor finance commission redress (CONRED 5 and 6), worked out a second time.

The model is ``MODEL.bend``, run here through the ES module ``bend`` emits from it and the
wrapper ``run_model.mjs``. This file holds a second working of the whole rule, written in
Python from the rule text and the contract, not from MODEL.bend: whole numbers throughout,
the amortisation formula multiplied out, interest kept exact in units of 1/K of a penny and
rounded once. The Python working is itself checked against the textbook formula and against
interest summed day by day.

The payment schedule options 1 and 2 and early settlement (CONRED 5.4.10R to 5.4.12R and
regulation 4 of the Consumer Credit (Early Settlement) Regulations 2004) are worked here
too, line by line, and checked against the balances the Regulations print and PS26/3's
example of a payment differential.

The tests pin the module to its source; check it against the worked cases in
``examples.json``; check it against the Python working on thousands of made-up agreements
under every combination of switches, and on every year's credit limit and 5th percentile
APR; check what the proofs say about the switches straight off the answers; and check that
what cannot be answered is refused.
"""

from __future__ import annotations

import calendar
import hashlib
import itertools
import json
import os
import random
import shutil
import subprocess
from datetime import date, timedelta
from decimal import ROUND_DOWN, ROUND_HALF_UP, Decimal, localcontext
from fractions import Fraction

import pytest
from pathlib import Path

MODEL_DIR = Path(__file__).resolve().parent

# ---- the second working ------------------------------------------------------------------

# The monthly rate is x / D_RATE, x being a rate in hundredths of a percent times a
# multiplier in thousandths: a year has 12 months, a percent 100 hundredths.
D_RATE = 120_000_000
# Interest is kept in units of 1/K of a penny, so that a day's interest in a year of 365
# days and in a year of 366 days are both whole units.
K = 10000 * 365 * 366

# CONRED 5.4.35R and 6.4.35R, in hundredths of a percent a year.
INTEREST = {2007: 651, 2008: 568, 2023: 568, 2024: 611, 2025: 525, 2026: 449, 2027: 440, 2028: 460}
INTEREST.update({year: 300 for year in range(2009, 2023)})
EIGHT_PERCENT = 800

# CONRED 5.1.18R and 6.1.18R, the credit limits, in pounds. Before 6 April 2008 CONRED 6
# has no table limit, but an agreement over GBP 25,000 was not regulated.
CAP5 = {2014: 56000, 2015: 60000, 2016: 61000, 2017: 65000, 2018: 68000, 2019: 70000,
        2020: 73000, 2021: 75000, 2022: 80000, 2023: 82000, 2024: 82000}
CAP6 = {2008: 38000, 2009: 39000, 2010: 43000, 2011: 45000, 2012: 47000, 2013: 51000,
        2014: 56000}
# CONRED 5.4.7R and 6.4.7R, the 5th percentile APR, in hundredths of a percent.
P5_5 = {2014: 420, 2015: 426, 2016: 290, 2017: 320, 2018: 292, 2019: 390, 2020: 390,
        2021: 310, 2022: 390, 2023: 491, 2024: 390}
P5_6 = {2007: 690, 2008: 590, 2009: 590, 2010: 566, 2011: 490, 2012: 473, 2013: 480,
        2014: 420}
# PS26/3 Technical Annex 1, Table 11, as the multiplier of the APR in thousandths: 1000
# less the adjustment in tenths of a percent.
TABLE_11 = {2017: 758, 2018: 807, 2019: 852, 2020: 889}

READINGS = {
    "scheme_1": ("in_force", "quashed"),
    "liability_rules": ("in_force", "quashed"),
    "redress_rules": ("in_force", "quashed"),
    "high_commission": ("39_and_10", "55_and_26"),
    "commission_repayment_remedy": ("as_made", "every_case"),
    "apr_adjustment": ("flat", "by_year"),
    "compensatory_interest": ("table", "eight_percent"),
}
AS_MADE = {key: values[0] for key, values in READINGS.items()}
ARRANGEMENTS = ("discretionary_commission", "high_commission", "tied")

CONRED_6_FIRST = date(2007, 4, 6)
CONRED_6_TABLE_FIRST = date(2008, 4, 6)
CONRED_5_FIRST = date(2014, 4, 1)
CONRED_5_LAST = date(2024, 11, 1)
LAST_REDRESS_DATE = date(2028, 12, 31)


def _interest_units(principal: int, start: date, end: date, eight: bool) -> int:
    """Simple interest on the principal from start to end, in units of 1/K of a penny:
    split at each 1 January, each year's days over 365, or 366 in a leap year."""
    if end <= start or principal == 0:
        return 0
    total = 0
    for year in range(start.year, end.year + 1):
        days = (min(end, date(year + 1, 1, 1)) - max(start, date(year, 1, 1))).days
        if days > 0:
            rate = EIGHT_PERCENT if eight else INTEREST[year]
            total += principal * rate * days * (365 if calendar.isleap(year) else 366)
    return total


def _rounded(units: int) -> int:
    """Units of 1/K of a penny to the nearest penny, half a penny up."""
    return (2 * units + K) // (2 * K)


def _payment(principal: int, x: int, months: int) -> int:
    """The monthly payment by the amortisation formula at the monthly rate x / D_RATE,
    multiplied out: P (d + x)^n / sum of d^k (d + x)^(n - k) for k from 1 to n, rounded
    to the nearest penny, half a penny up."""
    grown = D_RATE + x
    top = principal * grown**months
    bottom = sum(D_RATE**k * grown ** (months - k) for k in range(1, months + 1))
    return (2 * top + bottom) // (2 * bottom)


def _payment_day(first: date, k: int) -> date:
    """The first payment date moved on k months: the same day of the month, or the last
    day of a month without it."""
    month0 = first.month - 1 + k
    year, month = first.year + month0 // 12, month0 % 12 + 1
    return date(year, month, min(first.day, calendar.monthrange(year, month)[1]))


# ---- the second working: the payment schedule and early settlement ------------------------

# The readings of the schedule work, each at its default.
SCHEDULE_READINGS = {
    "rework": "reamortise", "contract_rate": "equivalent", "part_settlement": "same_sum",
    "settlement_history": "market_adjusted", "part_period": "compound",
    "negative_differential": "netted", "running_total": "to_term",
}
# A rate x is x / A_YEAR of a year: hundredths of a percent times a multiplier in thousandths.
A_YEAR = 10_000_000
DIGITS = 100


def _pence(amount: Decimal) -> int:
    """To the nearest penny, half a penny up."""
    return int(amount.quantize(Decimal(1), rounding=ROUND_HALF_UP))


def _monthly_rate(x: int) -> Decimal:
    """Regulation 4(1)'s "periodic rate equivalent of the APR/100" for periods of a month,
    to the millionth, as the Regulations' own examples write it: (1 + APR)^(1/12) - 1."""
    with localcontext() as context:
        context.prec = DIGITS
        root = (1 + Decimal(x) / A_YEAR) ** (Decimal(1) / 12)
        return (root - 1).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)


def _lead(agreed: date, day: date) -> tuple[int, int]:
    """From the agreement to a day: whole months, then the days left over."""
    whole = 0
    while _payment_day(agreed, whole + 1) <= day:
        whole += 1
    return whole, (day - _payment_day(agreed, whole)).days


def _first_period(lead: tuple[int, int]) -> tuple[int, int | None]:
    """The months gone before the step that reaches the first instalment, and the days of
    that step where it is not a month like the others."""
    months, days = lead
    if days == 0 and months:
        return months - 1, None
    return months, days


def _periods(agreed: date, due: list[date], day: date) -> Decimal:
    """The time from the agreement to a day, in months. Each instalment is a month after
    the one before; the first is at the whole months of the first period, and the days
    left over as parts of a year of 365. A day between two instalments has the part of
    that month gone, in days."""
    if day < agreed or day > due[-1]:
        raise ValueError("a settlement before the agreement or after the last instalment")
    done = sum(1 for each in due if each <= day)
    with localcontext() as context:
        context.prec = DIGITS
        if done:
            reached = _first_period(_lead(agreed, due[0]))[0] + done
            start = due[done - 1]
            if day == start:
                return Decimal(reached)
            return reached + Decimal((day - start).days) / (due[done] - start).days
        gone, past = _lead(agreed, day)
        if gone < _lead(agreed, due[0])[0]:
            month = (_payment_day(agreed, gone + 1) - _payment_day(agreed, gone)).days
            return gone + Decimal(past) / month
        return gone + Decimal(past) * 12 / 365


def _part_factor(rate: Decimal, part: Decimal) -> Decimal:
    """What a penny grows to over a part of a period, cut to nine decimal places."""
    with localcontext() as context:
        context.prec = DIGITS
        return ((1 + rate) ** part).quantize(Decimal(1).scaleb(-9), rounding=ROUND_DOWN)


def _days_factor(rate: Decimal, days: int) -> Decimal:
    """What a penny grows to over days left after whole months, a year being 365 days."""
    with localcontext() as context:
        context.prec = DIGITS
        return _part_factor(rate, Decimal(days) * 12 / 365)


def _grown(rate: Decimal, lead: tuple[int, int], start: int, end: int) -> Decimal:
    """What a penny grows to from one whole step to a later one: a month each, but for the
    step of days left over, if there is one."""
    empty, days = _first_period(lead)
    with localcontext() as context:
        context.prec = DIGITS
        if days is not None and start <= empty < end:
            return (1 + rate) ** (end - start - 1) * _days_factor(rate, days)
        return (1 + rate) ** (end - start)


def _owed(credit: int, rate: Decimal, paid: list, at: Decimal, lead: tuple[int, int] = (1, 0)) -> Decimal:
    """What is owed after ``at`` periods, by regulation 4(1), before rounding: the credit
    grown to that day, less each earlier repayment grown from its own day. ``paid`` is
    (period, pence). A sum paid part-way through a period counts at the start of it, divided
    by the factor for the part gone."""
    with localcontext() as context:
        context.prec = DIGITS
        done = int(at)
        owed = credit * _grown(rate, lead, 0, done)
        for when, pence in paid:
            whole = int(when)
            owed -= pence / _part_factor(rate, when - whole) * _grown(rate, lead, whole, done)
        return owed * _part_factor(rate, at - done)


def _balance(credit: int, rate: Decimal, paid: list, at: Decimal, lead: tuple[int, int] = (1, 0)) -> int:
    """The settlement figure: what is owed, rounded to the penny once, never below nothing."""
    return max(_pence(_owed(credit, rate, paid, at, lead)), 0)


def _level(rows: list[dict]) -> int:
    """The contract instalment: what is left of each payment after its fixed amount, the
    same on every row that has one, except that the last may differ by up to 100 pence."""
    parts = [row["due_pence"] - row.get("fixed_pence", 0) for row in rows]
    parts = [part for part in parts if part > 0]
    if not parts or any(part != parts[0] for part in parts[:-1]) or abs(parts[-1] - parts[0]) > 100:
        raise ValueError("the instalments are not level: give the reworked amounts")
    return parts[0]


def _option(facts: dict) -> int:
    """CONRED 5.4.10R(2) to (4). Option 1 needs both an early or part early settlement and
    all the actual dates and amounts; otherwise the contract's payments, if given; otherwise
    the formula."""
    contract = facts.get("payment_schedule")
    if contract is None:
        return 3
    settlements = facts.get("early_settlement", [])
    full = [each for each in settlements if each["kind"] == "full"]
    until = full[0]["date"] if full else facts["redress_date"]
    actual = bool(settlements) and all("paid_pence" in each for each in settlements) and all(
        "paid_pence" in row for row in contract if row["due_date"] <= until
    )
    return 1 if actual else 2


def _reworked(credit: int, rate: Decimal, rows: list[dict], lead: tuple[int, int] = (1, 0)) -> tuple[int, list[int]]:
    """The contract's payments at another rate (CONRED 5.4.11R(2)): the same dates, each
    fixed amount (a balloon, a fee) held, and one level amount in place of the rest, so
    that everything paid is worth the credit at that rate. Returns the level amount and
    the payments."""
    fixed = [row.get("fixed_pence", 0) for row in rows]
    _level(rows)
    empty = _first_period(lead)[0]
    with localcontext() as context:
        context.prec = DIGITS
        # Instalment i falls after the empty months and i steps.
        worth = [1 / _grown(rate, lead, 0, empty + i) for i in range(1, len(rows) + 1)]
        left = credit - sum((held * v for held, v in zip(fixed, worth)), Decimal(0))
        weights = sum(v for v, row, held in zip(worth, rows, fixed) if row["due_pence"] > held)
        if left < 0:
            raise ValueError("the fixed amounts alone repay more than the credit")
        amount = _pence(left / weights)
    return amount, [held + (amount if row["due_pence"] > held else 0) for row, held in zip(rows, fixed)]


def _scheduled(facts: dict, adjusted: int, fifth: int, redress_day: date, eight: bool) -> dict:
    """The schedule of one hybrid case, line by line. Each line holds what the consumer paid
    (A), the market adjusted payment (B) and the 5th percentile payment (E).
    ``adjusted`` is the market adjusted APR as a rate x of A_YEAR."""
    readings = {**SCHEDULE_READINGS, **facts.get("schedule_readings", {})}
    for key in ("settlement_history", "part_period"):
        if readings[key] != SCHEDULE_READINGS[key]:
            raise ValueError(f"{key} {readings[key]}")
    agreed = date.fromisoformat(facts["agreement_date"])
    first = date.fromisoformat(facts["first_payment_date"])
    credit = facts["total_amount_of_credit_pence"]
    # A fee paid at signing is in no instalment: the instalments, and a settlement balance,
    # repay the credit less it.
    fee = facts.get("fee_paid_at_signing_pence", 0)
    at_apr, at_fifth = 1000 * facts["apr_basis_points"], 1000 * fifth
    settlements = facts.get("early_settlement", [])
    full = [each for each in settlements if each["kind"] == "full"]
    parts = [each for each in settlements if each["kind"] == "part"]
    if len(full) > 1 or len(full) + len(parts) != len(settlements):
        raise ValueError("an ending the rule does not work out")
    full = full[0] if full else None
    full_day = date.fromisoformat(full["date"]) if full else None
    contract = facts.get("payment_schedule")

    option = _option(facts)
    if contract is None:
        due = [_payment_day(first, k) for k in range(facts["term_months"])]
    else:
        due = [date.fromisoformat(row["due_date"]) for row in contract]
        if not due or any(later <= earlier for earlier, later in zip(due, due[1:])):
            raise ValueError("the instalments are not in date order")
    if parts and option != 1:
        raise ValueError("a part settlement without the actual payments")

    lead = _lead(agreed, due[0])
    empty = _first_period(lead)[0]

    # The contract's payments and the same payments at the other two rates.
    regular = None
    if option == 3:
        months = facts["term_months"]
        paid_by_contract, market, cheapest = (
            [_payment(credit, x, months)] * months for x in (1000 * facts["apr_basis_points"], adjusted, at_fifth)
        )
        regular = (paid_by_contract[0], market[0])
    else:
        paid_by_contract = [row["due_pence"] for row in contract]
        if readings["rework"] == "given":
            market = [row["market_adjusted_pence"] for row in contract]
            cheapest = [row["fifth_percentile_pence"] for row in contract]
        else:
            def monthly(x: int) -> Decimal:
                if readings["contract_rate"] == "equivalent":
                    return _monthly_rate(x)
                with localcontext() as context:
                    context.prec = DIGITS
                    return Decimal(x) / (12 * A_YEAR)

            amount, market = _reworked(credit - fee, monthly(adjusted), contract, lead)
            _, cheapest = _reworked(credit - fee, monthly(at_fifth), contract, lead)
            regular = (_level(contract), amount)

    lines, history = [], {"a": [], "b": [], "e": []}
    for i, day in enumerate(due):
        if full_day is not None and day > full_day:
            break
        a, b, e, when = paid_by_contract[i], market[i], cheapest[i], day
        actually = option == 1 and "paid_pence" in contract[i]
        if actually:
            a = contract[i]["paid_pence"]
            when = date.fromisoformat(contract[i].get("paid_date", contract[i]["due_date"]))
        if option == 1:
            b = min(a, b)  # 5.4.12R(2): never a differential below nothing under option 1
        lines.append({"kind": "instalment", "order": (i, 1), "date": when, "a": a, "b": b, "e": e,
                      "actual": actually})
        for column, pence in (("a", a), ("b", b), ("e", e)):
            history[column].append((Decimal(empty + i + 1), pence))

    for each in parts:
        day = date.fromisoformat(each["date"])
        if full_day is not None and day > full_day:
            raise ValueError("a payment after the full settlement")
        sum_paid = each["paid_pence"]
        held = sum_paid if readings["part_settlement"] == "same_sum" else 0
        # Listed before the first instalment due after it.
        lines.append({"kind": "part_settlement", "order": (sum(1 for d in due if d <= day), 0), "date": day,
                      "a": sum_paid, "b": held, "e": held, "actual": True})
        when = _periods(agreed, due, day)
        for column, pence in (("a", sum_paid), ("b", held), ("e", held)):
            history[column].append((when, pence))

    # Regulation 4(1), and CONRED 5.4.10R(6) and 5.4.11R(2) and (3).
    settlement = None
    if full is not None:
        when = _periods(agreed, due, full_day)
        owed = {column: _balance(credit - fee, _monthly_rate(x), history[column], when, lead)
                for column, x in (("a", at_apr), ("b", adjusted), ("e", at_fifth))}
        if option == 1:
            owed["a"] = full["paid_pence"]
            owed["b"] = min(owed["a"], owed["b"])
        paid_on = date.fromisoformat(full.get("paid_date", full["date"]))
        lines.append({"kind": "settlement", "order": (len(due) + 1, 0), "date": paid_on, **owed,
                      "actual": option == 1})
        settlement = {"date": full_day, "periods": when, "payments_before": sum(1 for d in due if d <= full_day), **owed}

    # 5.4.12R to 5.4.14R and 5.4.20R: the differentials, each with its interest, the net of
    # each kind rounded once.
    def total(column: str) -> tuple[int, int]:
        gaps = [(line["a"] - line[column], line["date"]) for line in lines]
        if readings["negative_differential"] == "nil":
            gaps = [(max(gap, 0), day) for gap, day in gaps]
        differences = sum(gap for gap, _day in gaps)
        interest = _rounded(sum(_interest_units(gap, day, redress_day, eight) for gap, day in gaps))
        return differences, interest

    differences, interest = total("b")
    cheap_differences, cheap_interest = total("e")

    # 5.4.21R: the total paid. A total given is used as it is. Under option 1 without one,
    # the actual payments are added up, and for an agreement still running "to_term" adds
    # those still due after the redress date.
    paid = facts.get("total_payments_made_pence")
    if paid is None and option == 1:
        paid = fee + sum(line["a"] for line in lines if line["actual"])
        if full is None and readings["running_total"] == "to_term":
            paid += sum(row["due_pence"] for row, day in zip(contract, due)
                        if day > redress_day and "paid_pence" not in row)
    return {
        "option": option, "lines": lines, "settlement": settlement, "regular": regular,
        "differentials": differences, "interest": interest,
        "adjustment": max(differences + interest, 0),
        "cap_differentials": cheap_differences, "cap_interest": cheap_interest,
        "cheap_cap": max(cheap_differences + cheap_interest, 0),
        "paid": paid,
    }


COLUMNS = ["date", "paid_pence", "market_adjusted_pence", "differential_pence", "interest_pence",
           "fifth_percentile_pence", "cap_differential_pence", "cap_interest_pence"]
LIMITS = (
    ("adjusted_commission_plus_interest", "adjusted_commission_plus_interest_pence"),
    ("adjusted_realised_cost_of_credit", "adjusted_realised_cost_of_credit_pence"),
    ("total_realised_cost_of_credit", "total_realised_cost_of_credit_pence"),
)


def _working(facts: dict, answer: dict, hybrid: dict | None) -> dict:
    """What "show_working" adds, from the contract's list of its fields. ``hybrid`` is the
    schedule behind a hybrid figure, or None where no such figure is worked."""
    commission = facts["commission_pence"]
    repaid = answer["commission_repayment_pence"]
    shown = {
        "columns": COLUMNS, "rows": [], "differentials_pence": None, "interest_pence": None,
        "cap_differentials_pence": None, "cap_interest_pence": None,
        "market_adjusted_apr_ten_millionths": None, "fifth_percentile_apr_basis_points": None,
        "settlement": None, "total_payments_counted_pence": None,
        "commission_interest_pence": None if repaid is None else repaid - commission,
        "redress_limited_by": None, "facts_not_used": [],
    }
    option = answer["payment_option"]
    if option == 2 and any("paid_pence" in row for row in facts["payment_schedule"]):
        shown["facts_not_used"].append("actual_payments")
    if option != 1 and any("paid_pence" in each for each in facts.get("early_settlement", [])):
        shown["facts_not_used"].append("settlement_payment")
    if "payment_schedule" not in facts and facts.get("fee_paid_at_signing_pence"):
        shown["facts_not_used"].append("fee_paid_at_signing")
    if hybrid is None:
        return shown

    worked, redress_day, eight = hybrid["worked"], hybrid["redress_day"], hybrid["eight"]
    nil = {**SCHEDULE_READINGS, **facts.get("schedule_readings", {})}["negative_differential"] == "nil"
    units, rounded = {"b": 0, "e": 0}, {"b": 0, "e": 0}
    for line in sorted(worked["lines"], key=lambda each: each["order"]):
        cells = {}
        for column in ("b", "e"):
            gap = line["a"] - line[column]
            gap = max(gap, 0) if nil else gap
            # A row's interest is the rounded running total after it less that before it.
            units[column] += _interest_units(gap, line["date"], redress_day, eight)
            cells[column] = (gap, _rounded(units[column]) - rounded[column])
            rounded[column] = _rounded(units[column])
        shown["rows"].append([line["date"].isoformat(), line["a"], line["b"], *cells["b"],
                              line["e"], *cells["e"]])
    shown.update(
        differentials_pence=worked["differentials"], interest_pence=worked["interest"],
        cap_differentials_pence=worked["cap_differentials"], cap_interest_pence=worked["cap_interest"],
        market_adjusted_apr_ten_millionths=hybrid["adjusted"],
        fifth_percentile_apr_basis_points=hybrid["fifth"],
        total_payments_counted_pence=worked["paid"],
    )
    settlement = worked["settlement"]
    if settlement is not None:
        rates = [int(_monthly_rate(x) * 1_000_000) for x in
                 (1000 * facts["apr_basis_points"], hybrid["adjusted"], 1000 * hybrid["fifth"])]
        shown["settlement"] = {
            "date": settlement["date"].isoformat(), "instalments_before": settlement["payments_before"],
            "paid_pence": settlement["a"], "market_adjusted_pence": settlement["b"],
            "fifth_percentile_pence": settlement["e"], "monthly_rates_millionths": rates,
        }
    if answer["redress_pence"] == answer["hybrid_formula_pence"]:
        shown["redress_limited_by"] = "hybrid_formula"
    else:
        shown["redress_limited_by"] = next(
            name for name, cap in LIMITS if answer["caps"][cap] == answer["redress_pence"])
    return shown


def _by_hand(facts: dict) -> dict:
    """The whole answer for one agreement, worked out again in Python."""
    facts = dict(facts)
    show = facts.pop("show_working", False)
    answer, hybrid = _answer(facts, show)
    if show:
        answer["working"] = _working(facts, answer, hybrid)
    return answer


def _answer(facts: dict, show: bool) -> tuple[dict, dict | None]:
    """The answer, and the schedule behind a hybrid figure where one is worked."""
    readings = {**AS_MADE, **facts.get("readings", {})}
    agreed = date.fromisoformat(facts["agreement_date"])
    first = date.fromisoformat(facts["first_payment_date"])
    redress_day = date.fromisoformat(facts["redress_date"])
    months = facts["term_months"]
    credit = facts["total_amount_of_credit_pence"]
    charge = facts["total_charge_for_credit_pence"]
    commission = facts["commission_pence"]
    apr = facts["apr_basis_points"]
    dca = facts.get("discretionary_commission")
    eight = readings["compensatory_interest"] == "eight_percent"
    answer: dict = {
        "scheme": None, "scheme_case": False, "not_a_scheme_case_because": None,
        "high_commission": False, "very_high_commission": False,
        "relevant_arrangements": [], "undisclosed_arrangements": [],
        "unfair_relationship": False, "loss": False, "remedy": None,
        "commission_repayment_pence": None, "minimal_cost_of_credit": False,
        "monthly_payment_pence": None, "market_adjusted_payment_pence": None,
        "apr_adjustment_pence": None, "hybrid_formula_pence": None, "caps": None,
        "redress_pence": None, "no_figure_because": None, "readings": readings,
    }
    scheduled = "payment_schedule" in facts or "early_settlement" in facts
    if scheduled or show:
        answer["payment_option"] = _option(facts)
    if scheduled or "schedule_readings" in facts:
        answer["schedule_readings"] = {**SCHEDULE_READINGS, **facts.get("schedule_readings", {})}

    # (a) The scheme, by the day the agreement was entered into.
    if CONRED_6_FIRST <= agreed < CONRED_5_FIRST:
        scheme = 6
    elif CONRED_5_FIRST <= agreed <= CONRED_5_LAST:
        scheme = 5
    else:
        answer.update(not_a_scheme_case_because="outside_both_schemes", redress_pence=0)
        return answer, None
    answer["scheme"] = f"CONRED {scheme}"
    # (b) CONRED 6 quashed.
    if scheme == 6 and readings["scheme_1"] == "quashed":
        answer["no_figure_because"] = "scheme_1_quashed"
        return answer, None
    # (c) Commission payable, and the credit limit.
    # A CONRED 6 agreement made before 6 April 2008 with credit over GBP 25,000 was not
    # regulated (the Note to the table in CONRED 6.1.18R), whatever the vehicle.
    if scheme == 6 and agreed < date(2008, 4, 6) and credit > 2_500_000:
        answer.update(not_a_scheme_case_because="not_a_regulated_agreement", redress_pence=0)
        return answer, None
    if commission == 0:
        answer.update(not_a_scheme_case_because="no_commission", redress_pence=0)
        return answer, None
    if not facts.get("adapted_vehicle", False):
        limit = None
        if scheme == 5:
            limit = CAP5[agreed.year]
        elif agreed >= date(2008, 4, 6):
            limit = CAP6[agreed.year]
        if limit is not None and credit > limit * 100:
            answer.update(not_a_scheme_case_because="credit_above_the_limit", redress_pence=0)
            return answer, None
    answer["scheme_case"] = True
    # (d) The liability rules quashed.
    if readings["liability_rules"] == "quashed":
        answer["no_figure_because"] = "liability_rules_quashed"
        return answer, None

    # (e) Relevant arrangements, unfairness and loss.
    if readings["high_commission"] == "55_and_26":
        high = 100 * commission >= 55 * charge and 100 * commission >= 26 * credit
    else:
        high = 100 * commission >= 39 * charge and 10 * commission >= credit
    very_high = 100 * commission >= 50 * charge and 1000 * commission >= 225 * credit
    excluded = commission <= (15000 if scheme == 5 else 12000) or apr == 0
    relevant = []
    if not excluded:
        if dca is not None and dca["rate_basis_points"] != dca["lowest_rate_basis_points"]:
            relevant.append("discretionary_commission")
        if high:
            relevant.append("high_commission")
        if facts.get("tied", False) and not facts.get("captive_or_white_label_exception_shown", False):
            relevant.append("tied")
    undisclosed = [a for a in relevant if a not in facts.get("adequately_disclosed", [])]
    unfair = bool(undisclosed) and not facts.get("unfairness_rebuttal_shown", False)
    loss = unfair and not (
        facts.get("loss_rebuttal_shown", False) and "discretionary_commission" not in undisclosed
    )
    answer.update(high_commission=high, very_high_commission=very_high,
                  relevant_arrangements=relevant, undisclosed_arrangements=undisclosed,
                  unfair_relationship=unfair, loss=loss)
    if not loss:
        answer["redress_pence"] = 0
        return answer, None
    # (f) The redress rules quashed.
    if readings["redress_rules"] == "quashed":
        answer["no_figure_because"] = "redress_rules_quashed"
        return answer, None

    # (g) Commission repayment.
    repaid = commission + _rounded(_interest_units(commission, agreed, redress_day, eight))
    repayment = (
        "high_commission" in undisclosed and very_high
        and ("tied" in undisclosed or "discretionary_commission" in undisclosed)
    )
    if repayment or readings["commission_repayment_remedy"] == "every_case":
        answer.update(remedy="commission_repayment", commission_repayment_pence=repaid,
                      redress_pence=repaid)
        return answer, None

    # (h) The hybrid remedy.
    answer.update(remedy="hybrid", commission_repayment_pence=repaid)
    fifth = (P5_5 if scheme == 5 else P5_6)[agreed.year]
    if apr <= fifth:
        answer.update(minimal_cost_of_credit=True, redress_pence=0)
        return answer, None
    if readings["apr_adjustment"] == "by_year":
        if agreed.year not in TABLE_11:
            answer["no_figure_because"] = "no_table_11_figure_for_the_year"
            return answer, None
        multiplier = TABLE_11[agreed.year]
    else:
        multiplier = 830 if scheme == 5 else 790
    adjusted = max(apr * multiplier, 1000 * dca["lowest_rate_basis_points"] if dca else 0)
    if scheduled or show:
        schedule = _scheduled(facts, adjusted, fifth, redress_day, eight)
        regular = schedule["regular"] or (None, None)
        behind = {"worked": schedule, "adjusted": adjusted, "fifth": fifth,
                  "redress_day": redress_day, "eight": eight}
        return _hybrid(answer, repaid, schedule["adjustment"], schedule["cheap_cap"],
                       schedule["paid"], credit, agreed, redress_day, eight, regular), behind
    days = [_payment_day(first, k) for k in range(months)]

    def with_interest(each: int) -> int:
        return months * each + _rounded(
            sum(_interest_units(each, day, redress_day, eight) for day in days)
        )

    at_apr = _payment(credit, 1000 * apr, months)
    at_market = _payment(credit, adjusted, months)
    adjustment = with_interest(at_apr - at_market)
    cheap_cap = with_interest(at_apr - _payment(credit, 1000 * fifth, months))
    return _hybrid(answer, repaid, adjustment, cheap_cap, facts.get("total_payments_made_pence"),
                   credit, agreed, redress_day, eight, (at_apr, at_market)), None


def _hybrid(answer: dict, repaid: int, adjustment: int, cheap_cap: int, paid: int | None,
            credit: int, agreed: date, redress_day: date, eight: bool, regular: tuple) -> dict:
    """The hybrid formula and the three caps (5.4.16R to 5.4.22R), from C, D, cap 2 and the
    total paid, however the schedule behind them was made."""
    hybrid = (repaid + adjustment + 1) // 2
    caps = {
        "adjusted_commission_plus_interest_pence": (9 * repaid + 5) // 10,
        "adjusted_realised_cost_of_credit_pence": cheap_cap,
        "total_realised_cost_of_credit_pence": None,
    }
    if paid is not None:
        over = max(paid - credit, 0)
        caps["total_realised_cost_of_credit_pence"] = over + _rounded(
            _interest_units(over, agreed, redress_day, eight)
        )
    answer.update(
        monthly_payment_pence=regular[0], market_adjusted_payment_pence=regular[1],
        apr_adjustment_pence=adjustment, hybrid_formula_pence=hybrid, caps=caps,
        redress_pence=min([hybrid, *(cap for cap in caps.values() if cap is not None)]),
    )
    return answer


# ---- running the model -------------------------------------------------------------------


def _node(arguments: list[str], stdin: str) -> str:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    completed = subprocess.run(
        ["node", *arguments], input=stdin, capture_output=True, text=True, check=True,
        cwd=MODEL_DIR,
    )
    return completed.stdout


def _answers(agreements: list) -> list[dict]:
    """Every agreement run through the wrapper in one call, as answers or refusals."""
    return json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(agreements)))


def _facts(doc: dict, case: dict) -> dict:
    """A worked case's facts: the defaults with the case's own written over them, a fact
    given as null left out."""
    skip = ("name", "source", "working", "expect")
    merged = {**doc["defaults"], **{k: v for k, v in case.items() if k not in skip}}
    return {k: v for k, v in merged.items() if v is not None}


# ---- the tests ---------------------------------------------------------------------------


def test_module_matches_the_committed_bend_source() -> None:
    """MODEL.bend and the built module must be the two files the hash record names.

    This catches one changed without the other. It does not rebuild the module: the
    library's check (``check.py``) does that, and compares the result byte for byte.
    """
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "motor_finance_redress.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "motor_finance_redress.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from motor_finance_redress.mjs.sha256: "
            "run rules/motor_finance_redress/build.sh"
        )


def test_the_payment_is_the_textbook_formula() -> None:
    """The multiplied-out payment is the amortisation formula M = P r / (1 - (1 + r)^-n),
    with r the APR over 12, rounded to the nearest penny: worked here in exact fractions,
    on every term from 1 to 120 months and a spread of rates and amounts."""
    rng = random.Random(5)
    for months in range(1, 121):
        for _ in range(4):
            credit = rng.randrange(1, 10_000_000)
            x = rng.choice((0, rng.randrange(1, 3_000_000), rng.randrange(1, 3000) * 1000))
            r = Fraction(x, D_RATE)
            exact = Fraction(credit, months) if x == 0 else credit * r / (1 - (1 + r) ** -months)
            assert _payment(credit, x, months) == int(exact + Fraction(1, 2)), (credit, x, months)


def test_the_interest_is_the_sum_of_its_days() -> None:
    """The interest worked out by whole years is the interest summed day by day, each
    day earning its year's rate over 365 or 366 days, on 400 random spans from 2007 to
    2028, rounded the same way."""
    rng = random.Random(7)
    for _ in range(400):
        start = CONRED_6_FIRST + timedelta(days=rng.randrange(0, 7900))
        end = min(start + timedelta(days=rng.randrange(0, 4500)), LAST_REDRESS_DATE)
        principal = rng.randrange(0, 500_000)
        eight = rng.random() < 0.3
        total = Fraction(0)
        day = start
        while day < end:
            rate = EIGHT_PERCENT if eight else INTEREST[day.year]
            total += Fraction(principal * rate, 10000 * (366 if calendar.isleap(day.year) else 365))
            day += timedelta(days=1)
        units = _interest_units(principal, start, end, eight)
        assert Fraction(units, K) == total
        assert _rounded(units) == int(total + Fraction(1, 2))


def _month_ends(agreed: date, months: int) -> list[date]:
    """Due dates a month apart, the first a month after the agreement."""
    return [_payment_day(agreed, k) for k in range(1, months + 1)]


def test_the_settlement_gives_the_balances_the_regulations_print() -> None:
    """The Schedule to the Early Settlement Regulations 2004, as made. Example 1: £5,000
    repaid by 48 payments of £134.57 at an APR of 14%. Example 2: £10,000 by 180 payments
    of £139.51 at 16%. The dates are chosen so that the part period is 28 days of 30, as
    the examples take it."""
    for apr, rate in ((1400, "0.010979"), (1600, "0.012445")):
        assert _monthly_rate(1000 * apr) == Decimal(rate)
    for credit, pence, months, apr, agreed, made, on_the_day, later_day, later in (
        (500_000, 13457, 48, 1400, date(2009, 4, 10), 12, 398_400, date(2010, 5, 8), 402_481),
        (500_000, 13457, 48, 1400, date(2009, 5, 10), 13, 389_317, date(2010, 7, 8), 393_305),
        (1_000_000, 13951, 180, 1600, date(2008, 3, 10), 73, 822_512, date(2014, 5, 8), 832_062),
    ):
        due = _month_ends(agreed, months)
        rate = _monthly_rate(1000 * apr)
        paid = [(Decimal(i), pence) for i in range(1, made + 1)]
        assert _periods(agreed, due, due[made - 1]) == made
        assert _balance(credit, rate, paid, Decimal(made)) == on_the_day
        assert (due[made] - due[made - 1]).days == 30
        assert (later_day - due[made - 1]).days == 28
        assert _balance(credit, rate, paid, _periods(agreed, due, later_day)) == later


def _short_of_exact(credit: int, rate: Decimal, paid: list, at: Decimal) -> tuple[Decimal, ...] | None:
    """Regulation 4(1)'s sum at the same rate with powers to 100 digits, how far the rule's
    sum falls short of it, and the two limits reading 17 states; None where nothing is owed."""
    with localcontext() as context:
        context.prec = DIGITS
        grow = 1 + rate
        exact = credit * grow**at - sum((p * grow ** (at - w) for w, p in paid), Decimal(0))
        if exact < 0:
            return None
        early = sum((p * grow ** (at - int(w)) for w, p in paid if w != int(w)), Decimal(0))
        short = exact - _owed(credit, rate, paid, at)
        return exact, short, (exact + early) / 10**9, credit * grow ** (at + 1) / 10**9


def test_the_cut_factors_lower_a_settlement_by_no_more_than_stated() -> None:
    """Reading 17's reach. Cutting the part-month factors to nine places never raises the sum
    before rounding. It lowers it by less than a thousand-millionth of two things added: the
    exact figure, and each sum paid part-way through a month, grown from the start of that
    month to the settlement date; and those two together are no more than the credit grown,
    with nothing paid, to a month after that date. The loans here are paid down, pay the
    interest alone, fall short of it or pay nothing, with or without sums paid early. A
    coarser cut breaks the first limit; a finer one, or rounding to the nearest, changes the
    factor asserted at the end."""
    rng = random.Random(17)
    seen: dict[tuple[str, bool], int] = {}
    furthest = nearest_the_limit = Decimal(0)
    for _ in range(1500):
        credit = rng.choice((10_000_000, rng.randrange(10_000, 10_000_001)))
        rate = _monthly_rate(1000 * rng.choice((10_000, rng.randrange(1, 10_001))))
        done = rng.randrange(0, 120)
        at = done + Decimal(rng.randrange(1, 31)) / 31
        early = []
        for _ in range(rng.choice((0, 1, 2))):
            when = rng.randrange(0, done + 1) + Decimal(rng.randrange(1, 31)) / 31
            if when < at:
                early.append((when, rng.randrange(1, credit // 2 + 1)))
        interest = int(max(credit - sum(sum_paid for _, sum_paid in early), 0) * rate)
        kind = rng.choice(("paid_down", "interest_only", "short", "nothing"))
        pence = {"paid_down": interest + 1 + rng.randrange(0, credit // 400 + 1),
                 "interest_only": interest, "short": rng.randrange(0, interest + 1), "nothing": 0}[kind]
        paid = [(Decimal(i), pence) for i in range(1, done + 1)] + early
        found = _short_of_exact(credit, rate, paid, at)
        if found is None:
            continue
        exact, short, limit, outer = found
        assert 0 <= short < limit <= outer, (credit, rate, done, pence, early, at, short, limit)
        seen[kind, bool(early)] = seen.get((kind, bool(early)), 0) + 1
        furthest = max(furthest, short)
        nearest_the_limit = max(nearest_the_limit, short / limit)
    assert len(seen) == 8 and min(seen.values()) > 30, seen
    assert furthest > 1 and nearest_the_limit > Decimal("0.9"), (furthest, nearest_the_limit)

    # GBP 100,000 at 83%: GBP 50,000 paid off in the first month, then the interest alone for
    # 115 months. The figure comes out 2p low.
    rate = _monthly_rate(1000 * 8300)
    at = 115 + Decimal(20) / 30
    paid = [(Decimal(18) / 31, 5_000_000)] + [(Decimal(i), 265_686) for i in range(1, 116)]
    exact, short, limit, _ = _short_of_exact(10_000_000, rate, paid, at)
    assert 1 < short < limit
    assert (_pence(exact), _balance(10_000_000, rate, paid, at)) == (5_326_210, 5_326_208)
    assert _part_factor(Decimal("0.006602"), Decimal(26) / 31) == Decimal("1.005534220")


def test_the_six_place_rate_moves_a_settlement_by_the_sums_reading_17_gives() -> None:
    """The settlement at the monthly rate held to six places against the same sum at the
    rate unrounded, at the instalment, APR and month where level instalments on these two
    loans differ most at APRs up to 30%."""
    for credit, bps, pence, made, difference in (
        (1_000_000, 2940, 29_972, 59, 42),
        (10_000_000, 2975, 236_930, 119, 2361),
    ):
        with localcontext() as context:
            context.prec = DIGITS
            unrounded = (1 + Decimal(bps) / 10_000) ** (Decimal(1) / 12) - 1
        paid = [(Decimal(i), pence) for i in range(1, made + 1)]
        held, full = (_short_of_exact(credit, rate, paid, Decimal(made))
                      for rate in (_monthly_rate(1000 * bps), unrounded))
        assert held is not None and full is not None
        assert abs(_pence(held[0]) - _pence(full[0])) == difference, (held[0], full[0])


def test_a_missed_month_counted_as_nothing_raises_cap_2() -> None:
    """Reading 20's figures. GBP 10,000 over 48 months at 9.9%, settled after 30: every
    instalment on time, then the sixth missed and paid with the seventh, netted and nil."""
    due = [_payment_day(date(2018, 6, 14), k).isoformat() for k in range(48)]

    def agreement(paid: dict, negative: str) -> dict:
        rows = []
        for i, day in enumerate(due):
            row = {"due_date": day, "due_pence": 25_112}
            if i < 30:
                row["paid_pence"] = paid.get(i, 25_112)
                if row["paid_pence"]:
                    row["paid_date"] = day
            rows.append(row)
        return {
            "agreement_date": "2018-05-14", "first_payment_date": due[0], "term_months": 48,
            "total_amount_of_credit_pence": 1_000_000, "total_charge_for_credit_pence": 210_000,
            "commission_pence": 80_000, "apr_basis_points": 990, "redress_date": "2027-06-01",
            "tied": True, "payment_schedule": rows,
            "early_settlement": [{"date": due[29], "kind": "full", "paid_pence": 419_837}],
            "schedule_readings": {"negative_differential": negative},
        }

    late = {5: 0, 6: 50_224}
    agreements = [agreement({}, "netted"), agreement(late, "netted"), agreement(late, "nil")]
    answers = [each["answer"] for each in _answers(agreements)]
    assert answers == [_by_hand(each) for each in agreements]
    assert [a["caps"]["adjusted_realised_cost_of_credit_pence"] for a in answers] == [161_835, 161_773, 191_748]


def test_the_settlement_is_the_loan_rolled_forward_month_by_month() -> None:
    """Regulation 4(1)'s sum is the balance of a loan carried month by month, interest on
    and payment off, then the part of a month. 300 made-up loans, in exact fractions up to
    the part month; at a rate of nothing it is the credit less the payments."""
    rng = random.Random(41)
    for _ in range(300):
        credit = rng.randrange(10_000, 5_000_000)
        x = rng.choice((0, 1000 * rng.randrange(1, 3000)))
        rate = _monthly_rate(x)
        months = rng.randrange(1, 61)
        pence = rng.randrange(1, 1 + 2 * credit // months)
        agreed = date(2015, 1, 1) + timedelta(days=rng.randrange(0, 2000))
        due = _month_ends(agreed, months)
        day = agreed + timedelta(days=rng.randrange(0, (due[-1] - agreed).days + 1))
        done = sum(1 for each in due if each <= day)
        owed = Fraction(credit)
        for _month in range(done):
            owed = owed * (1 + Fraction(str(rate))) - pence
        part = _periods(agreed, due, day) - done
        with localcontext() as context:
            context.prec = DIGITS
            carried = Decimal(owed.numerator) / owed.denominator * _part_factor(rate, part)
        expected = max(_pence(carried), 0)
        got = _balance(credit, rate, [(Decimal(i), pence) for i in range(1, done + 1)],
                       _periods(agreed, due, day))
        assert got == expected, (credit, x, months, pence, agreed, day)
        if x == 0:
            assert got == max(credit - done * pence, 0)


def test_the_reworked_payments_repay_the_credit() -> None:
    """The reworked schedule, with a balloon and a fee held or without, is worth the credit
    at its rate, to within the rounding of the level amount."""
    rng = random.Random(43)
    for _ in range(200):
        credit = rng.randrange(100_000, 5_000_000)
        months = rng.randrange(2, 61)
        balloon = rng.choice((0, rng.randrange(1, credit // 2)))
        fee = rng.choice((0, 14_900))
        amount = rng.randrange(1_000, 100_000)
        rows = [{"due_pence": amount} for _ in range(months)]
        rows[0] = {"due_pence": amount + fee, "fixed_pence": fee}
        rows[-1] = {"due_pence": amount + balloon, "fixed_pence": balloon}
        rate = _monthly_rate(1000 * rng.randrange(0, 3000))
        level, payments = _reworked(credit, rate, rows)
        assert [p - row.get("fixed_pence", 0) for p, row in zip(payments, rows)] == [level] * months
        v = 1 / (1 + Fraction(str(rate)))
        worth = sum(payment * v**i for i, payment in enumerate(payments, 1))
        assert abs(worth - credit) <= sum(v**i for i in range(1, months + 1)) / 2


def test_an_actual_payment_below_the_market_adjusted_one_gives_nothing() -> None:
    """PS26/3, page 238: a contract payment of £100, £80 at the market adjusted rate, and
    £50 paid. The market adjusted payment is taken as the £50 and the differential is nil
    (CONRED 5.4.12R(2))."""
    facts = {
        "agreement_date": "2018-01-10", "first_payment_date": "2018-02-10", "term_months": 3,
        "total_amount_of_credit_pence": 28_000, "total_charge_for_credit_pence": 2_000,
        "commission_pence": 20_000, "apr_basis_points": 990, "redress_date": "2027-06-01",
        "payment_schedule": [
            {"due_date": day, "due_pence": 10_000, "market_adjusted_pence": 8_000,
             "fifth_percentile_pence": 7_000, "paid_pence": paid}
            for day, paid in (("2018-02-10", 5_000), ("2018-03-10", 10_000), ("2018-04-10", 10_000))
        ],
        "early_settlement": [{"date": "2018-03-10", "kind": "full", "paid_pence": 9_000}],
        "schedule_readings": {"rework": "given"},
    }
    schedule = _scheduled(facts, 990 * 830, 292, date(2027, 6, 1), False)
    assert schedule["option"] == 1
    short = schedule["lines"][0]
    assert (short["a"], short["b"], short["a"] - short["b"]) == (5_000, 5_000, 0)
    # The next month was paid in full, so its differential is the £20; the third is
    # replaced by the settlement.
    assert [line["a"] - line["b"] for line in schedule["lines"][:2]] == [0, 2_000]
    assert [line["kind"] for line in schedule["lines"]] == ["instalment", "instalment", "settlement"]


def test_the_second_working_gives_every_worked_answer() -> None:
    """Every case's expected answer comes from the Python working alone, without the model."""
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    for case in doc["cases"]:
        answer = _by_hand(_facts(doc, case))
        for key, value in case["expect"].items():
            assert answer[key] == value, (case["name"], key)


def test_worked_examples_give_the_worked_answers() -> None:
    """Every case in examples.json, run through the wrapper at once: each expect must come
    back, and the Python working must give the whole answer the module gives."""
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    agreements = [_facts(doc, case) for case in doc["cases"]]
    for case, facts, entry in zip(doc["cases"], agreements, _answers(agreements), strict=True):
        assert set(entry) == {"answer"}, (case["name"], entry)
        answer = entry["answer"]
        for key, value in case["expect"].items():
            assert answer[key] == value, (case["name"], key)
        assert answer == _by_hand(facts), case["name"]
    names = [case["name"] for case in doc["cases"]]
    assert len(set(names)) == len(names)
    assert len(names) >= 30


def _random_agreement(rng: random.Random) -> dict:
    """One made-up agreement. It lands on the edges the rules draw: the first and last days
    of each scheme, commission at the thresholds and the de minimis, the credit limit,
    the 5th percentile APR, payments on the 29th to 31st, and a redress date on the day
    of the agreement or the last day the interest table covers."""
    roll = rng.random()
    if roll < 0.06:
        agreed = rng.choice((date(2007, 4, 5), CONRED_6_FIRST, date(2014, 3, 31), CONRED_5_FIRST,
                             CONRED_5_LAST, date(2024, 11, 2), date(2008, 4, 5), date(2008, 4, 6)))
    else:
        agreed = date(2006, 10, 1) + timedelta(days=rng.randrange(0, 6700))
    first = agreed + timedelta(days=rng.randrange(0, 62))
    if rng.random() < 0.15:
        day = rng.choice((29, 30, 31))
        last = calendar.monthrange(first.year, first.month)[1]
        first = first.replace(day=min(day, last))
        if first < agreed:
            first = agreed
    months = rng.choice((rng.randrange(1, 121), rng.choice((12, 24, 36, 48, 60)), 1, 120))
    scheme5 = agreed >= CONRED_5_FIRST
    limit = (CAP5.get(agreed.year) if scheme5 else CAP6.get(agreed.year)) or 50000
    choices = [rng.randrange(100_000, 3_000_000), rng.randrange(100_000, 9_000_000),
               limit * 100, limit * 100 + 1]
    if not scheme5 and agreed < CONRED_6_TABLE_FIRST:
        choices += [2_500_000, 2_500_001, 2_500_001]
    credit = rng.choice(choices)
    charge = rng.randrange(0, credit) if rng.random() < 0.95 else 0
    roll = rng.random()
    if roll < 0.04:
        commission = 0
    elif roll < 0.12:
        commission = rng.choice((12000, 12001, 15000, 15001, rng.randrange(1, 15001)))
    elif roll < 0.4:
        # Exactly at, or a penny off, a threshold of the high or very high commission tests.
        percent_of_charge, per_thousand_of_credit = rng.choice(((39, 100), (55, 260), (50, 225)))
        at = max(-(-percent_of_charge * charge // 100), -(-per_thousand_of_credit * credit // 1000))
        commission = max(at + rng.choice((-1, 0, 0, 1)), 1)
    else:
        commission = rng.randrange(1, max(2, credit // 3))
    fifth = (P5_5 if scheme5 else P5_6).get(agreed.year, 400)
    roll = rng.random()
    if roll < 0.04 or charge == 0:  # A credit with no charge has an APR of 0.
        apr = 0
    elif roll < 0.2:
        apr = fifth + rng.choice((-1, 0, 1))
    else:
        apr = rng.randrange(1, 3500)
    facts: dict = {
        "agreement_date": agreed.isoformat(),
        "first_payment_date": first.isoformat(),
        "term_months": months,
        "total_amount_of_credit_pence": credit,
        "total_charge_for_credit_pence": charge,
        "commission_pence": commission,
        "apr_basis_points": apr,
    }
    if rng.random() < 0.55:
        lowest = rng.randrange(0, apr + 1)
        rate = lowest if rng.random() < 0.15 else rng.randrange(lowest, apr + 700)
        facts["discretionary_commission"] = {"rate_basis_points": rate,
                                             "lowest_rate_basis_points": lowest}
    if rng.random() < 0.35:
        facts["tied"] = True
        if rng.random() < 0.3:
            facts["captive_or_white_label_exception_shown"] = True
    if rng.random() < 0.05:
        facts["adapted_vehicle"] = True
    if rng.random() < 0.3:
        facts["adequately_disclosed"] = rng.sample(ARRANGEMENTS, rng.randrange(1, 4))
    if rng.random() < 0.15:
        facts["unfairness_rebuttal_shown"] = True
    if rng.random() < 0.2:
        facts["loss_rebuttal_shown"] = True
    if rng.random() < 0.3:
        facts["total_payments_made_pence"] = max(0, credit + rng.randrange(-credit // 4, charge + 2))
    roll = rng.random()
    if roll < 0.05:
        redress_day = agreed
    elif roll < 0.1:
        redress_day = LAST_REDRESS_DATE
    else:
        redress_day = agreed + timedelta(days=rng.randrange(0, (LAST_REDRESS_DATE - agreed).days + 1))
    facts["redress_date"] = redress_day.isoformat()
    readings = {key: rng.choice(values) for key, values in READINGS.items() if rng.random() < 0.35}
    if readings:
        facts["readings"] = readings
    return facts


def test_answers_match_the_second_working_on_random_agreements() -> None:
    """2,000 made-up agreements, each under a random choice of switches: the whole answer
    must be the one the Python working gives."""
    rng = random.Random(2027)
    agreements = [_random_agreement(rng) for _ in range(2_000)]
    for facts, entry in zip(agreements, _answers(agreements), strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts


def _months_to_first(agreed: date, first: date) -> float:
    """From the agreement to the first payment: whole months, then days over 365."""
    whole, days = _lead(agreed, first)
    return whole + days * 12 / 365


def _instalment(credit: int, apr: int, twelfth: bool, lead: float, held: list[int], months: int) -> int:
    """The level instalment, over the first `months` rows, that with the fixed parts `held`
    repays the credit at the APR."""
    rate = apr / 10_000
    monthly = rate / 12 if twelfth else (1 + rate) ** (1 / 12) - 1
    worth = [(1 + monthly) ** -(lead + i) for i in range(len(held))]
    return round((credit - sum(h * v for h, v in zip(held, worth))) / sum(worth[:months]))


def _random_scheduled_agreement(rng: random.Random) -> dict:
    """A made-up agreement with a payment schedule, an early settlement or both: balloons,
    fees, missed and late payments, part settlements, running agreements and every schedule
    reading, always one the runner should answer."""
    facts = _random_agreement(rng)
    # Inside the schemes and a hybrid case more often than not, so that the schedule is
    # reached.
    for key in ("adequately_disclosed", "unfairness_rebuttal_shown", "loss_rebuttal_shown",
                "total_payments_made_pence"):
        facts.pop(key, None)
    if rng.random() < 0.9:
        facts["agreement_date"] = (CONRED_6_FIRST + timedelta(days=rng.randrange(0, 6400))).isoformat()
        switches = facts.pop("readings", {})
        kept = {key: value for key, value in switches.items()
                if key in ("apr_adjustment", "compensatory_interest", "high_commission")}
        if kept:
            facts["readings"] = kept
    credit = facts["total_amount_of_credit_pence"] = rng.randrange(200_000, 3_000_000)
    facts["total_charge_for_credit_pence"] = rng.randrange(credit // 20, credit)
    facts["commission_pence"] = rng.randrange(15_001, max(15_002, credit // 8))
    facts["tied"] = True
    facts.pop("captive_or_white_label_exception_shown", None)
    facts["apr_basis_points"] = apr = rng.randrange(300, 3000)
    if "discretionary_commission" in facts:
        facts["discretionary_commission"] = {"rate_basis_points": apr, "lowest_rate_basis_points": rng.randrange(0, apr)}
    agreed = date.fromisoformat(facts["agreement_date"])
    first = agreed + timedelta(days=rng.randrange(20, 55))
    months = facts["term_months"] = rng.randrange(2, 61)
    facts["first_payment_date"] = first.isoformat()
    redress_day = agreed + timedelta(days=rng.randrange(60, min((LAST_REDRESS_DATE - agreed).days, 4000)))
    facts["redress_date"] = redress_day.isoformat()

    shape = rng.choice(("schedule", "schedule", "schedule", "actual", "actual", "settlement_only"))
    # The first payment: a month after the agreement more often than not, and otherwise
    # sooner, some days later, or whole months later.
    first = rng.choice((_payment_day(agreed, 1), _payment_day(agreed, 1), first,
                        _payment_day(agreed, rng.randrange(2, 5)),
                        agreed + timedelta(days=rng.randrange(0, 150))))
    facts["first_payment_date"] = first.isoformat()
    due = [_payment_day(first, k) for k in range(months)]
    readings = {}
    if shape == "settlement_only":
        last = min(redress_day, due[-1] - timedelta(days=1))
        facts["early_settlement"] = [{"date": (agreed + timedelta(days=rng.randrange(0, (last - agreed).days + 1))).isoformat(),
                                      "kind": "full"}]
    else:
        balloon = rng.choice((0, 0, rng.randrange(1, credit // 2)))
        fee = rng.choice((0, 0, 14_900))
        at_signing = rng.choice((0, 0, 0, rng.randrange(1, credit // 20)))
        if at_signing:
            facts["fee_paid_at_signing_pence"] = at_signing
        if rng.random() < 0.3:
            readings["contract_rate"] = rng.choice(("equivalent", "twelfth"))
        # The fixed part of each row, then the instalment that makes the contract fit its APR.
        held = [fee, *[0] * (months - 1)]
        if balloon and rng.random() < 0.5:
            held.append(balloon)
            due = [*due, _payment_day(first, months)]
        elif balloon:
            held[-1] += balloon
        # Under "twelfth" a contract may be priced either way.
        priced_by_twelfth = readings.get("contract_rate") == "twelfth" and rng.random() < 0.7
        amount = _instalment(credit - at_signing, apr, priced_by_twelfth,
                             _months_to_first(agreed, first), held, months)
        rows = []
        for i, (day, fixed) in enumerate(zip(due, held)):
            row = {"due_date": day.isoformat(), "due_pence": fixed + (amount if i < months else 0)}
            if fixed:
                row["fixed_pence"] = fixed
            rows.append(row)
        facts["payment_schedule"] = rows
        if rng.random() < 0.25:
            readings["rework"] = "given"
            for row in rows:
                row.pop("fixed_pence", None)
                row["market_adjusted_pence"] = max(0, row["due_pence"] - rng.randrange(-500, 3_000))
                row["fifth_percentile_pence"] = max(0, row["due_pence"] - rng.randrange(-500, 9_000))
        last = min(redress_day, due[-1] - timedelta(days=1))
        settled = None
        if shape == "actual" or rng.random() < 0.5:
            settled = agreed + timedelta(days=rng.randrange(0, (last - agreed).days + 1))
        parts = []
        if shape == "actual":
            if settled is not None and rng.random() < 0.25:
                settled = None
                parts = [agreed + timedelta(days=rng.randrange(0, (last - agreed).days + 1))]
            elif rng.random() < 0.3:
                parts = [agreed + timedelta(days=rng.randrange(0, (settled - agreed).days + 1))]
            until = settled or redress_day
            for row, day in zip(rows, due):
                if day > until:
                    continue
                roll = rng.random()
                pence = 0 if roll < 0.08 else row["due_pence"] * 2 if roll < 0.14 else \
                    rng.randrange(1, row["due_pence"] + 1) if roll < 0.2 else row["due_pence"]
                row["paid_pence"] = pence
                if pence:
                    row["paid_date"] = min(day + timedelta(days=rng.choice((0, 0, 0, 3, 40))), until).isoformat()
        entries = [{"date": day.isoformat(), "kind": "part", "paid_pence": rng.randrange(1_000, 300_000)}
                   for day in parts]
        if settled is not None:
            entries.append({"date": settled.isoformat(), "kind": "full"})
            if shape == "actual":
                entries[-1]["paid_pence"] = rng.randrange(1_000, credit + 1)
                if rng.random() < 0.4:
                    paid_on = settled - timedelta(days=rng.randrange(-5, 60))
                    entries[-1]["paid_date"] = min(max(paid_on, agreed), redress_day).isoformat()
        if entries:
            facts["early_settlement"] = entries
        if rng.random() < 0.3:
            # Never less than the actual payments given, which the runner refuses.
            made = at_signing + sum(each.get("paid_pence", 0) for each in [*rows, *entries])
            facts["total_payments_made_pence"] = made + rng.randrange(0, 2 * credit)
    for key, values in (("part_settlement", ("same_sum", "instalment_only")),
                        ("negative_differential", ("netted", "nil")),
                        ("running_total", ("to_term", "paid_so_far"))):
        if rng.random() < 0.3:
            readings[key] = rng.choice(values)
    if readings:
        facts["schedule_readings"] = readings
    return facts


def test_scheduled_answers_match_the_second_working_on_random_agreements() -> None:
    """1,500 made-up agreements with schedules and settlements: the whole answer must be the
    one the Python working gives."""
    rng = random.Random(1483)
    agreements = [_random_scheduled_agreement(rng) for _ in range(1_500)]
    for facts, entry in zip(agreements, _answers(agreements), strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts


def test_the_working_matches_the_second_working() -> None:
    """With "show_working" asked for, the whole answer, working and all, is the Python
    working's: on 400 made-up agreements with schedules and settlements, and 200 by the
    formula."""
    rng = random.Random(238)
    agreements = [_random_scheduled_agreement(rng) for _ in range(400)]
    agreements += [_random_agreement(rng) for _ in range(200)]
    asked = [{**facts, "show_working": True} for facts in agreements]
    for facts, entry in zip(asked, _answers(asked), strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts


def test_the_module_gives_the_balances_the_regulations_print() -> None:
    """Example 1 of the Schedule to the 2004 Regulations, through the module: £5,000 by 48
    payments of £134.57 at 14%, settled on the 12th or 13th due date, or 28 days after."""
    agreements, balances = [], []
    for agreed, settled, balance in (
        (date(2009, 4, 10), date(2010, 4, 10), 398_400), (date(2009, 4, 10), date(2010, 5, 8), 402_481),
        (date(2009, 5, 10), date(2010, 6, 10), 389_317), (date(2009, 5, 10), date(2010, 7, 8), 393_305),
    ):
        due = _month_ends(agreed, 48)
        agreements.append({
            **_valid(), "agreement_date": agreed.isoformat(), "first_payment_date": due[0].isoformat(),
            "total_amount_of_credit_pence": 500_000, "total_charge_for_credit_pence": 145_936,
            "commission_pence": 30_000, "apr_basis_points": 1400, "tied": True,
            "discretionary_commission": {"rate_basis_points": 1400, "lowest_rate_basis_points": 0},
            "payment_schedule": [{"due_date": day.isoformat(), "due_pence": 13_457} for day in due],
            "early_settlement": [{"date": settled.isoformat(), "kind": "full"}], "show_working": True,
        })
        balances.append(balance)
    for balance, entry in zip(balances, _answers(agreements), strict=True):
        assert entry["answer"]["working"]["settlement"]["paid_pence"] == balance


def test_the_runner_refuses_schedules_it_cannot_answer() -> None:
    """A schedule or settlement the rule cannot answer is refused, never repaired."""
    due = [_payment_day(date(2018, 6, 14), k).isoformat() for k in range(48)]
    rows = [{"due_date": day, "due_pence": 25_112} for day in due]
    paid = [{**row, "paid_date": row["due_date"], "paid_pence": 25_112} if i < 24 else row
            for i, row in enumerate(rows)]
    full = [{"date": due[23], "kind": "full"}]
    good = {**_valid(), "payment_schedule": rows, "early_settlement": full}

    def row(i: int, **changes: object) -> list[dict]:
        return [{**each, **changes} if n == i else each for n, each in enumerate(rows)]

    gap = rows[:24] + [{"due_date": _payment_day(date(2018, 6, 14), k + 4).isoformat(),
                        "due_pence": 25_112} for k in range(24, 48)]
    between = (date.fromisoformat(due[23]) + timedelta(days=5)).isoformat()
    spoilt = [{**good, **changes} for changes in (
        {"payment_schedule": gap, "early_settlement": [{"date": between, "kind": "full"}]},
        {"payment_schedule": paid, "early_settlement": [
            {"date": due[10], "kind": "part", "paid_pence": 100},
            {"date": due[5], "kind": "part", "paid_pence": 100}]},
        {"payment_schedule": row(3, paid_date=due[3])},
        {"payment_schedule": row(0, paid_date="2018-01-01", paid_pence=25_112)},
        {"payment_schedule": row(3, market_adjusted_pence=1, fifth_percentile_pence=1)},
        {"early_settlement": [{"date": due[23], "kind": "voluntary_termination"}]},
        {"early_settlement": [{"date": due[23], "kind": "repossession"}]},
        {"early_settlement": [{"date": due[23], "kind": "lender_termination"}]},
        {"early_settlement": [{"date": due[5], "kind": "part", "paid_pence": 100_000}]},
        {"early_settlement": [{"date": due[23], "kind": "part"}]},
        {"early_settlement": [{"date": "2018-05-13", "kind": "full"}]},
        {"early_settlement": [{"date": due[23], "kind": "full"}], "redress_date": due[22]},
        {"early_settlement": [{"date": "2022-06-14", "kind": "full"}]},
        {"early_settlement": []},
        {"early_settlement": [{"date": due[23], "kind": "full"}, {"date": due[30], "kind": "full"}]},
        {"payment_schedule": []},
        {"payment_schedule": rows[:47]},
        {"payment_schedule": [rows[1], rows[0], *rows[2:]]},
        {"payment_schedule": row(0, due_date="2018-06-15")},
        {"payment_schedule": row(3, due_pence=0)},
        {"payment_schedule": row(3, due_pence=30_000)},
        {"payment_schedule": row(47, fixed_pence=25_113)},
        {"payment_schedule": row(3, paid_pence=25_112)},
        {"payment_schedule": row(3, other=1)},
        {"payment_schedule": paid, "early_settlement": [{"date": due[20], "kind": "full", "paid_pence": 500_000}]},
        {"schedule_readings": {"rework": "given"}},
        {"schedule_readings": {"rework": "pro_rata"}},
        {"schedule_readings": {"other": "netted"}},
        {"payment_schedule": paid, "early_settlement": [{**full[0], "paid_pence": 500_000}],
         "total_payments_made_pence": 100},
    )]
    spoilt.append({**good, "show_working": "yes"})
    # A schedule setting with no schedule changes nothing and is echoed.
    idle = {**_valid(), "schedule_readings": {"negative_differential": "nil"}}
    # Records with a payment missing are not refused: the contract's payments are used.
    partial = {**good, "payment_schedule": row(3, paid_date=due[3], paid_pence=25_112),
               "early_settlement": [{**full[0], "paid_pence": 500_000}]}
    answered = [good, idle, partial]
    answers = _answers([*answered, *spoilt])
    assert answers[:3] == [{"answer": _by_hand(facts)} for facts in answered]
    assert answers[2]["answer"]["payment_option"] == 2
    for facts, entry in zip(spoilt, answers[3:], strict=True):
        assert set(entry) == {"refused"}, facts
        assert isinstance(entry["refused"], str) and entry["refused"], facts


def test_the_largest_figures_the_runner_takes() -> None:
    """At the edges of what the runner lets through, where the module's whole numbers are
    largest: the most credit and the most commission it takes, an APR of 100%, a term of
    one month and of 120, interest from 2007 to the end of 2028, under every switch that
    reaches the payment. A commission of a third of the charge for credit is not high, so the
    discretionary arrangement alone counts and the hybrid remedy works the payments out; the
    whole charge is very high, and gives commission repayment. Each answer must still be the
    Python working's, to the penny, and the payments must have been worked out."""
    most_credit, most = 2_147_483_647, 68_719_476_735
    agreements = []
    for term in (1, 2, 60, 120):
        for apr, commission in ((1_500, most // 3), (10_000, most // 3), (10_000, most)):
            for readings in ({}, {"apr_adjustment": "by_year"},
                             {"compensatory_interest": "eight_percent"},
                             {"commission_repayment_remedy": "every_case"}):
                for agree, credit in (("2017-03-31", most_credit), ("2007-04-06", most_credit),
                                      ("2007-04-06", 1)):
                    facts = {
                        "agreement_date": agree, "first_payment_date": agree, "term_months": term,
                        "total_amount_of_credit_pence": credit,
                        "total_charge_for_credit_pence": most, "commission_pence": commission,
                        "apr_basis_points": apr, "redress_date": "2028-12-31",
                        "discretionary_commission": {"rate_basis_points": apr, "lowest_rate_basis_points": 0},
                        "adapted_vehicle": True, "total_payments_made_pence": most,
                    }
                    if readings:
                        facts["readings"] = readings
                    agreements.append(facts)
    # The most commission with no discretionary arrangement and no tie: the high commission
    # alone, undisclosed, is very high, but commission repayment needs a tie or a
    # discretionary arrangement as well, so the hybrid remedy works the payments out.
    for term in (1, 60, 120):
        for apr in (1_500, 10_000):
            for interest in ("table", "eight_percent"):
                for agree, credit in (("2017-03-31", most_credit), ("2008-04-06", most_credit)):
                    agreements.append({
                        "agreement_date": agree, "first_payment_date": agree, "term_months": term,
                        "total_amount_of_credit_pence": credit,
                        "total_charge_for_credit_pence": most, "commission_pence": most,
                        "apr_basis_points": apr, "redress_date": "2028-12-31",
                        "adapted_vehicle": True, "total_payments_made_pence": most,
                        "readings": {"compensatory_interest": interest},
                    })
    worked_out = 0
    hybrids = 0
    for facts, entry in zip(agreements, _answers(agreements), strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts
        worked_out += entry["answer"]["monthly_payment_pence"] is not None
        hybrids += (facts["commission_pence"] == most and "discretionary_commission" not in facts
                    and entry["answer"]["remedy"] == "hybrid")
    assert worked_out >= 40
    assert hybrids == 24


def test_every_year_s_credit_limit_and_5th_percentile() -> None:
    """For each year of each scheme: credit at the limit is in and a penny over is out,
    and an APR at the 5th percentile gives £0 in a hybrid case where a hundredth of a
    percent more gives a figure. 2014 is tested under both schemes. Before 6 April 2008
    CONRED 6 has no table limit but credit over £25,000 is not a regulated agreement."""
    agreements = []
    at_fifth, over_fifth, at_limit, over_limit = [], [], [], []
    for year in range(2007, 2025):
        for scheme, limits, fifths, first_day in (
            (6, CAP6, P5_6, max(date(year, 6, 1), CONRED_6_FIRST)),
            (5, CAP5, P5_5, date(year, 6, 1) if year > 2014 else date(2014, 6, 1)),
        ):
            if year not in fifths:
                continue
            agreed = first_day if scheme == 5 or year < 2014 else date(2014, 2, 1)
            base = {
                "agreement_date": agreed.isoformat(),
                "first_payment_date": (agreed + timedelta(days=30)).isoformat(),
                "term_months": 48, "total_amount_of_credit_pence": 1_000_000,
                "total_charge_for_credit_pence": 300_000, "commission_pence": 60_000,
                "discretionary_commission": {"rate_basis_points": 250, "lowest_rate_basis_points": 0},
                "redress_date": "2027-06-01",
            }
            for apr, kept in ((fifths[year], at_fifth), (fifths[year] + 1, over_fifth)):
                kept.append(len(agreements))
                agreements.append({**base, "apr_basis_points": apr})
            if year in limits:
                for credit, kept in ((limits[year] * 100, at_limit), (limits[year] * 100 + 1, over_limit)):
                    kept.append(len(agreements))
                    agreements.append({**base, "apr_basis_points": 990,
                                       "total_amount_of_credit_pence": credit})
    # Every year of both schemes, 2014 under each.
    assert len(at_fifth) == len(P5_5) + len(P5_6) and len(at_limit) == len(CAP5) + len(CAP6)
    assert any(a["agreement_date"] == "2014-02-01" for a in agreements)
    assert any(a["agreement_date"] == "2014-06-01" for a in agreements)
    # Before 6 April 2008: GBP 25,000 is in, a penny over is not, whatever the vehicle; from
    # 6 April 2008 the year's table limit applies (GBP 38,000 for 2008).
    pre_2008 = []
    for day, credit, extra in (
        ("2007-04-06", 2_500_000, {}), ("2007-04-06", 2_500_001, {}),
        ("2008-04-05", 2_500_000, {}), ("2008-04-05", 2_500_001, {}),
        ("2008-04-05", 2_500_001, {"adapted_vehicle": True}),
        ("2008-04-05", 4_000_000, {"adapted_vehicle": True}),
        ("2008-04-06", 3_000_000, {}), ("2008-04-06", 3_800_000, {}), ("2008-04-06", 3_800_001, {}),
        ("2008-04-06", 3_800_001, {"adapted_vehicle": True}),
    ):
        agreed = date.fromisoformat(day)
        pre_2008.append(len(agreements))
        agreements.append({
            "agreement_date": day, "first_payment_date": (agreed + timedelta(days=30)).isoformat(),
            "term_months": 48, "total_amount_of_credit_pence": credit,
            "total_charge_for_credit_pence": 300_000, "commission_pence": 60_000,
            "apr_basis_points": 990, "redress_date": "2027-06-01", **extra,
        })
    answers = [entry["answer"] for entry in _answers(agreements)]
    assert len(answers) > 60
    for facts, answer in zip(agreements, answers, strict=True):
        assert answer == _by_hand(facts), facts
    for i in at_fifth:
        assert answers[i]["minimal_cost_of_credit"] is True and answers[i]["redress_pence"] == 0, agreements[i]
    for i in over_fifth:
        assert answers[i]["minimal_cost_of_credit"] is False, agreements[i]
        assert answers[i]["redress_pence"] > 0, agreements[i]
    for i in at_limit:
        assert answers[i]["scheme_case"] is True, agreements[i]
    for i in over_limit:
        assert answers[i]["scheme_case"] is False, agreements[i]
        assert answers[i]["not_a_scheme_case_because"] == "credit_above_the_limit", agreements[i]
        assert answers[i]["redress_pence"] == 0
    expected = [
        (True, None), (False, "not_a_regulated_agreement"),
        (True, None), (False, "not_a_regulated_agreement"),
        (False, "not_a_regulated_agreement"), (False, "not_a_regulated_agreement"),
        (True, None), (True, None), (False, "credit_above_the_limit"), (True, None),
    ]
    for i, (scheme_case, why) in zip(pre_2008, expected, strict=True):
        assert (answers[i]["scheme_case"], answers[i]["not_a_scheme_case_because"]) == (scheme_case, why), agreements[i]


def _with(facts: dict, **switch: str) -> dict:
    return {**facts, "readings": {**facts.get("readings", {}), **switch}}


def _check_switch(key: str, value: str, bases: list, made: list, runs: list) -> None:
    """What claims 13 to 18 of LAWS.bend prove about one switch, off the answers: ``made``
    is each agreement's answer with the switch as made (and whatever other readings the
    agreement carries), ``runs`` the same agreements with the switch set to ``value``."""

    def figure(answer: dict) -> int | None:
        return answer["redress_pence"]

    for facts, before, after in zip(bases, made, runs, strict=True):
        same = {**before, "readings": after["readings"]}
        if key == "scheme_1":
            # 13: CONRED 6 quashed takes every CONRED 6 figure away and changes nothing else.
            if before["scheme"] == "CONRED 6":
                assert after["no_figure_because"] == "scheme_1_quashed" and figure(after) is None, facts
            else:
                assert after == same, facts
        elif key == "liability_rules":
            # 14: the liability rules quashed take away every figure of a scheme case.
            if before["scheme_case"]:
                assert figure(after) is None, facts
            else:
                assert after == same, facts
        elif key == "redress_rules":
            # 14: the redress rules quashed take away exactly the figures of an unfair
            # relationship that caused loss, and change nothing else.
            if before["loss"]:
                assert figure(after) is None, facts
            else:
                assert after == same, facts
        elif key in ("commission_repayment_remedy", "compensatory_interest", "high_commission"):
            # 15 to 18: where both give a figure, the switch moves it only one way.
            if figure(before) is not None and figure(after) is not None:
                if key == "high_commission":
                    assert figure(after) <= figure(before), facts
                else:
                    assert figure(after) >= figure(before), facts
        else:
            year = date.fromisoformat(facts["agreement_date"]).year
            if before["remedy"] == "hybrid" and not before["minimal_cost_of_credit"] and figure(before) is not None:
                if year in (2017, 2018):
                    assert figure(after) >= figure(before), facts
                elif year in (2019, 2020):
                    assert figure(after) <= figure(before), facts
                else:
                    assert figure(after) is None
                    assert after["no_figure_because"] == "no_table_11_figure_for_the_year"
            else:
                assert after == same, facts


def test_what_the_proofs_say_about_the_switches_holds() -> None:
    """On 600 made-up agreements, each switch set on its own and then on top of the other
    six set at random, straight off the module's answers: what claims 13 to 18 of
    LAWS.bend prove. The proofs hold with the other readings arbitrary, so the second pass
    compares wherever both answers give a figure."""
    rng = random.Random(16)
    base = []
    for _ in range(600):
        facts = _random_agreement(rng)
        facts.pop("readings", None)
        base.append(facts)
    plain = [entry["answer"] for entry in _answers(base)]
    for key, values in READINGS.items():
        for value in values[1:]:
            # The rules as made for the other switches.
            runs = [entry["answer"] for entry in _answers([_with(facts, **{key: value}) for facts in base])]
            _check_switch(key, value, base, plain, runs)
            # The other switches at random.
            others = [{k: rng.choice(v) for k, v in READINGS.items() if k != key} for _ in base]
            bases = [{**facts, "readings": {**mix, key: values[0]}} for facts, mix in zip(base, others)]
            toggled = [{**facts, "readings": {**mix, key: value}} for facts, mix in zip(base, others)]
            made = [entry["answer"] for entry in _answers(bases)]
            runs = [entry["answer"] for entry in _answers(toggled)]
            _check_switch(key, value, bases, made, runs)


def test_what_the_proofs_say_about_the_rules_as_made_holds() -> None:
    """On 1,500 made-up agreements under the rules as made, straight off the answers: the
    hybrid figure is the least of the formula and the caps and never above the commission
    repayment figure; very high commission is high commission; commission repayment is
    never less than the commission."""
    rng = random.Random(11)
    agreements = []
    for _ in range(1_500):
        facts = _random_agreement(rng)
        facts.pop("readings", None)
        agreements.append(facts)
    for facts, entry in zip(agreements, _answers(agreements), strict=True):
        answer = entry["answer"]
        if answer["very_high_commission"]:
            assert answer["high_commission"], facts
        if answer["commission_repayment_pence"] is not None:
            assert answer["commission_repayment_pence"] >= facts["commission_pence"]
        if answer["caps"] is not None:
            figures = [answer["hybrid_formula_pence"],
                       *(cap for cap in answer["caps"].values() if cap is not None)]
            assert answer["redress_pence"] == min(figures)
            assert answer["redress_pence"] <= answer["commission_repayment_pence"]
        if not answer["unfair_relationship"]:
            assert answer["redress_pence"] == 0, facts


def _valid() -> dict:
    return {
        "agreement_date": "2018-05-14", "first_payment_date": "2018-06-14", "term_months": 48,
        "total_amount_of_credit_pence": 1_000_000, "total_charge_for_credit_pence": 210_000,
        "commission_pence": 80_000, "apr_basis_points": 990,
        "discretionary_commission": {"rate_basis_points": 690, "lowest_rate_basis_points": 290},
        "redress_date": "2027-06-01",
    }


def _spoilt() -> list[dict]:
    """Agreements the wrapper must refuse, each spoilt in one way."""
    good = _valid()
    spoilt = []
    for key in ("agreement_date", "first_payment_date", "term_months",
                "total_amount_of_credit_pence", "total_charge_for_credit_pence",
                "commission_pence", "apr_basis_points", "redress_date"):
        spoilt.append({k: v for k, v in good.items() if k != key})
    for key, value in (
        ("agreement_date", "2018-02-30"), ("agreement_date", "14/05/2018"), ("agreement_date", 20180514),
        ("first_payment_date", "2018-05-13"), ("term_months", 0), ("term_months", 121),
        ("term_months", 48.5), ("total_amount_of_credit_pence", 0),
        ("total_amount_of_credit_pence", -1), ("total_charge_for_credit_pence", -1),
        ("commission_pence", -1), ("commission_pence", 1.5), ("apr_basis_points", -1),
        ("apr_basis_points", "990"), ("redress_date", "2018-05-13"), ("redress_date", "2029-01-01"),
        ("discretionary_commission", {"rate_basis_points": 690, "lowest_rate_basis_points": 691}),
        ("discretionary_commission", {"rate_basis_points": 1200, "lowest_rate_basis_points": 991}),
        ("discretionary_commission", {"rate_basis_points": 690}),
        ("discretionary_commission", {"rate_basis_points": 690, "lowest_rate_basis_points": 290, "other": 1}),
        ("tied", "yes"), ("adapted_vehicle", 1), ("loss_rebuttal_shown", None),
        ("adequately_disclosed", ["dca"]), ("adequately_disclosed", "tied"),
        ("total_amount_of_credit_pence", 2_147_483_648),
        ("total_charge_for_credit_pence", 68_719_476_736), ("commission_pence", 68_719_476_736),
        ("total_payments_made_pence", 68_719_476_736), ("apr_basis_points", 10001),
        ("discretionary_commission", {"rate_basis_points": -1, "lowest_rate_basis_points": 0}),
        ("discretionary_commission", {"rate_basis_points": 10001, "lowest_rate_basis_points": 0}),
        ("discretionary_commission", {"rate_basis_points": 690, "lowest_rate_basis_points": -1}),
        ("discretionary_commission", {"rate_basis_points": 10001, "lowest_rate_basis_points": 10001}),
        ("agreement_date", "1899-12-31"), ("agreement_date", "2200-01-01"),
        ("agreement_date", "2019-02-29"), ("agreement_date", "1900-02-29"),
        ("first_payment_date", "2019-02-29"), ("first_payment_date", "2018-02-30"),
        ("first_payment_date", "2200-01-01"), ("redress_date", "2019-02-29"),
        ("redress_date", "2018-02-30"), ("redress_date", "2200-01-01"),
        ("redress_date", "1899-12-31"),
        ("discretionary_commission", None), ("readings", None), ("adequately_disclosed", None),
        ("total_payments_made_pence", None), ("unfairness_rebuttal_shown", None),
        ("unfairness_rebuttal_shown", 1), ("unfairness_rebuttal_shown", "true"),
        ("adequately_disclosed", ["tied", "tied"]),
        ("adequately_disclosed", ["tied", "high_commission", "tied"]),
        ("adequately_disclosed", ["tied", "high_commission", "discretionary_commission", "tied"]),
        ("total_payments_made_pence", -1), ("readings", {"scheme_1": "upheld"}),
        ("readings", {"scheme_2": "quashed"}), ("readings", "as_made"), ("unknown_fact", True),
    ):
        spoilt.append({**good, key: value})
    return spoilt


def test_the_runner_refuses_what_it_cannot_answer() -> None:
    """An agreement the wrapper cannot answer is refused, never guessed at; the valid one
    beside them is answered."""
    spoilt = _spoilt()
    answers = _answers([_valid(), *spoilt, None, [], 7, "an agreement"])
    assert answers[0] == {"answer": _by_hand(_valid())}
    for facts, entry in zip([*spoilt, None, [], 7, "an agreement"], answers[1:], strict=True):
        assert set(entry) == {"refused"}, facts
        assert isinstance(entry["refused"], str) and entry["refused"], facts


def test_the_unfairness_rebuttal() -> None:
    """CONRED 5.3.14R and 5.3.15R: with the rebuttal shown there is no unfair relationship,
    no loss, no remedy and £0, and the arrangements not disclosed are still listed; the
    liability rules quashed still give no figure first; without it the same agreement
    is unfair."""
    one = _valid()
    two = {**one, "commission_pence": 240_000, "total_charge_for_credit_pence": 420_000,
           "apr_basis_points": 1990, "tied": True}
    for facts, listed in ((one, ["discretionary_commission"]),
                          (two, ["discretionary_commission", "high_commission", "tied"])):
        plain, rebutted, liability, redress, loss = (
            entry["answer"] for entry in _answers([
                facts, {**facts, "unfairness_rebuttal_shown": True},
                {**facts, "unfairness_rebuttal_shown": True, "readings": {"liability_rules": "quashed"}},
                {**facts, "unfairness_rebuttal_shown": True, "readings": {"redress_rules": "quashed"}},
                {**facts, "unfairness_rebuttal_shown": True, "loss_rebuttal_shown": True},
            ])
        )
        assert plain["unfair_relationship"] is True and plain["loss"] is True
        assert plain["undisclosed_arrangements"] == listed and plain["redress_pence"] > 0
        for answer in (rebutted, redress, loss):
            assert answer["scheme_case"] is True
            assert answer["undisclosed_arrangements"] == listed
            assert answer["unfair_relationship"] is False and answer["loss"] is False
            assert answer["remedy"] is None and answer["redress_pence"] == 0
            assert answer["no_figure_because"] is None
        assert liability["scheme_case"] is True and liability["redress_pence"] is None
        assert liability["no_figure_because"] == "liability_rules_quashed"
        assert rebutted == _by_hand({**facts, "unfairness_rebuttal_shown": True})
        assert liability == _by_hand({**facts, "unfairness_rebuttal_shown": True,
                                      "readings": {"liability_rules": "quashed"}})


def test_the_command_line_lists_the_worked_examples() -> None:
    """``node run_model.mjs examples.json`` prints one line for each worked case, and a
    fact given as null in a case is left out."""
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    out = _node([str(MODEL_DIR / "run_model.mjs"), str(MODEL_DIR / "examples.json")], "")
    lines = out.splitlines()
    assert len(lines) == len(doc["cases"])
    for line, case in zip(lines, doc["cases"], strict=True):
        assert line.endswith("\t" + case["name"]), line


def test_the_runner_refuses_objects_that_are_not_plain() -> None:
    """A Date, Map, Set or regular expression has no own keys, but is not the object of facts
    that was asked for: it is refused as the agreement, as readings and as the discretionary
    commission, not read as an empty one."""
    script = """
import { assess } from './run_model.mjs';
const good = JSON.parse(process.env.FACTS);
const refused = facts => { try { assess(facts); return false; } catch (e) { return e instanceof RangeError; } };
const odd = () => [new Date(), new Map(), new Set(), /re/, Object.create({ inherited: 1 })];
const out = { plain: !refused(good) && !refused({ ...good, readings: Object.create(null) }) };
out.agreement = odd().map(refused);
out.readings = odd().map(x => refused({ ...good, readings: x }));
out.discretionary = odd().map(x => refused({ ...good, discretionary_commission: x }));
console.log(JSON.stringify(out));
"""
    completed = subprocess.run(
        ["node", "--input-type=module", "-e", script], capture_output=True, text=True,
        check=True, cwd=MODEL_DIR, env={**os.environ, "FACTS": json.dumps(_valid())},
    )
    got = json.loads(completed.stdout)
    assert got == {"plain": True, "agreement": [True] * 5, "readings": [True] * 5,
                   "discretionary": [True] * 5}


def test_the_runner_reads_each_fact_once() -> None:
    """An input whose properties answer differently each time they are read must not pass
    the checks with one value and reach the module with another: every property gives its
    real value the first time and garbage after (the answer is the plain one), or the
    other way about (it is refused). The redress date alone, too."""
    script = """
import { assess } from './run_model.mjs';
const real = JSON.parse(process.env.FACTS);
const trick = (object, first, later) => {
  const wrapped = {};
  for (const key of Object.keys(object)) {
    let reads = 0;
    const value = object[key];
    const nested = value !== null && typeof value === 'object' && !Array.isArray(value);
    Object.defineProperty(wrapped, key, { enumerable: true, get() {
      reads += 1;
      const v = nested ? trick(value, first, later) : value;
      return reads === 1 ? (first ? v : later(key, value)) : (first ? later(key, value) : v);
    } });
  }
  return wrapped;
};
const garbage = (key, value) => (typeof value === 'string' ? '2029-06-01' : -1);
const out = {};
out.plain = assess(real);
out.firstRealThenGarbage = assess(trick(real, true, garbage));
try { assess(trick(real, false, garbage)); out.garbageFirst = 'answered'; }
catch (error) { out.garbageFirst = error instanceof RangeError ? 'refused' : String(error); }
let reads = 0;
const dated = { ...real };
Object.defineProperty(dated, 'redress_date', { enumerable: true, get() { reads += 1; return reads <= 2 ? '2029-06-01' : '2027-06-01'; } });
try { assess(dated); out.dated = 'answered'; } catch (error) { out.dated = error instanceof RangeError ? 'refused' : String(error); }
console.log(JSON.stringify(out));
"""
    facts = {**_valid(), "tied": True, "adequately_disclosed": ["tied"],
             "readings": {"apr_adjustment": "by_year"}, "total_payments_made_pence": 1_100_000}
    completed = subprocess.run(
        ["node", "--input-type=module", "-e", script], capture_output=True, text=True,
        check=True, cwd=MODEL_DIR, env={**os.environ, "FACTS": json.dumps(facts)},
    )
    got = json.loads(completed.stdout)
    assert got["plain"] == _by_hand(facts)
    assert got["firstRealThenGarbage"] == got["plain"]
    assert got["garbageFirst"] == "refused"
    assert got["dated"] == "refused"


def test_the_switches_echo_and_default() -> None:
    """Every switch left out is the rules as made, and every answer names all seven."""
    combos = list(itertools.product(*READINGS.values()))
    rng = random.Random(3)
    agreements = [{**_valid(), "readings": dict(zip(READINGS, combo))}
                  for combo in rng.sample(combos, 40)]
    agreements.append(_valid())
    for facts, entry in zip(agreements, _answers(agreements), strict=True):
        assert entry["answer"]["readings"] == {**AS_MADE, **facts.get("readings", {})}


def _contract(first: str, amounts: list[int]) -> list[dict]:
    return [{"due_date": _payment_day(date.fromisoformat(first), i).isoformat(), "due_pence": pence}
            for i, pence in enumerate(amounts)]


def test_the_runner_refuses_a_schedule_not_a_month_apart() -> None:
    """The rule works a contract again, and a settlement balance, as one row to a month, so
    a row dated anything else is refused, and the reason names it and the day it must be."""
    rows = _contract("2018-06-14", [25_112] * 48)
    good = {**_valid(), "payment_schedule": rows}
    start = date(2018, 6, 14)

    def dated(days: list[date]) -> list[dict]:
        return [{"due_date": day.isoformat(), "due_pence": 25_112} for day in days]

    balloon = {"due_pence": 100_000, "fixed_pence": 100_000}
    spoilt = {
        "payment_schedule[1].due_date must be 2018-07-14": dated([start + timedelta(weeks=i) for i in range(48)]),
        "payment_schedule[1].due_date must be 2018-07-14, not 2019-06-14": dated([date(2018 + i, 6, 14) for i in range(48)]),
        "payment_schedule[48].due_date must be 2022-06-14, not 2030-01-14": [*rows, {**balloon, "due_date": "2030-01-14"}],
        "payment_schedule[48].due_date must be 2022-06-14, not 2022-07-14": [*rows, {**balloon, "due_date": "2022-07-14"}],
        "payment_schedule[20].due_date must be 2020-02-14, not 2020-02-15": [
            {**row, "due_date": "2020-02-15"} if i == 20 else row for i, row in enumerate(rows)],
    }
    answers = _answers([{**good, "payment_schedule": schedule} for schedule in spoilt.values()])
    for reason, entry in zip(spoilt, answers, strict=True):
        assert reason in entry.get("refused", ""), (reason, entry)
    # The last day of a month stands for a day it does not have (reading 4), and the day
    # comes back in the months that have it.
    ends = [_payment_day(date(2018, 1, 31), i) for i in range(48)]
    assert [ends[0], ends[1], ends[2], ends[3]] == [date(2018, 1, 31), date(2018, 2, 28),
                                                    date(2018, 3, 31), date(2018, 4, 30)]
    amount = _instalment(1_000_000, 990, False, _months_to_first(date(2017, 12, 31), ends[0]), [0] * 48, 48)
    month_end = {**_valid(), "agreement_date": "2017-12-31", "first_payment_date": "2018-01-31",
                 "payment_schedule": [{"due_date": day.isoformat(), "due_pence": amount} for day in ends]}
    for facts, entry in zip((good, month_end), _answers([good, month_end]), strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts


def test_the_runner_refuses_a_contract_that_does_not_fit_its_apr() -> None:
    """The payments, fees and balloon with them, must be worth the credit at the APR stated
    to within 0.1 of a percentage point, or every difference would go into D."""
    def facts(amounts: list[int], first: str = "2018-06-14", **changes: object) -> dict:
        return {**_valid(), "first_payment_date": first, "payment_schedule": _contract(first, amounts), **changes}

    # £10,000 at 9.9% over 48 months is £251.12.
    answered = [
        facts([25_112] * 48),
        # The APR is stated to one place: just under a tenth of a point away is taken.
        facts([25_112] * 48, apr_basis_points=980),
        facts([25_112] * 48, apr_basis_points=999),
        # £253.15 is what 9.9% divided by 12 gives, and is taken where that is the reading.
        facts([25_315] * 48, schedule_readings={"contract_rate": "twelfth"}),
    ]
    for each, entry in zip(answered, _answers(answered), strict=True):
        assert entry == {"answer": _by_hand(each)}, each
    spoilt = [
        (facts([30_000] * 48), "an APR of 20.97%, not the 9.90% stated"),
        (facts([25_112] * 48, apr_basis_points=970), "an APR of 9.90%, not the 9.70% stated"),
        (facts([25_112] * 48, apr_basis_points=1005), "an APR of 9.90%, not the 10.05% stated"),
        (facts([25_315] * 48), "set schedule_readings.contract_rate"),
        # A balloon left off, and a fee left out of the payments.
        (facts([25_112] * 47 + [200]), "does not fit"),
        (facts([25_112] * 48, total_amount_of_credit_pence=1_015_000), "does not fit"),
    ]
    for (each, reason), entry in zip(spoilt, _answers([each for each, _ in spoilt]), strict=True):
        assert reason in entry.get("refused", ""), (reason, entry)


def test_the_runner_refuses_a_fee_or_a_settlement_day_it_cannot_place() -> None:
    """A fee at signing too large and a settlement's day with no place are refused, and so
    is an APR on a credit with no charge. With no schedule a fee is not used, and said so."""
    signed = {**_valid(), "term_months": 12, "total_amount_of_credit_pence": 200_000,
              "total_charge_for_credit_pence": 26_072, "commission_pence": 25_000, "apr_basis_points": 2990,
              "tied": True, "fee_paid_at_signing_pence": 25_000,
              "payment_schedule": _contract("2018-06-14", [16_756] * 12)}
    signed.pop("discretionary_commission")
    full = {"date": "2018-11-14", "kind": "full", "paid_pence": 93_213}
    part = {"date": "2018-11-14", "kind": "part", "paid_pence": 10_000}
    formula = {k: v for k, v in signed.items() if k != "payment_schedule"} | {"show_working": True}
    answered = [signed, {**signed, "early_settlement": [{**full, "paid_date": "2018-11-01"}]}, formula]
    answers = _answers(answered)
    for facts, entry in zip(answered, answers, strict=True):
        assert entry == {"answer": _by_hand(facts)}, facts
    assert answers[2]["answer"]["working"]["facts_not_used"] == ["fee_paid_at_signing"]
    without = _answers([{k: v for k, v in formula.items() if k != "fee_paid_at_signing_pence"}])[0]
    assert without["answer"]["redress_pence"] == answers[2]["answer"]["redress_pence"]
    unsigned = {k: v for k, v in signed.items() if k != "fee_paid_at_signing_pence"}
    first_row = _contract("2018-06-14", [41_756] + [16_756] * 11)
    first_row[0]["fixed_pence"] = 25_000

    def settled(*entries: dict) -> dict:
        return {**signed, "early_settlement": list(entries)}

    spoilt = [
        ({**unsigned, "payment_schedule": first_row}, "give one paid at signing as fee_paid_at_signing_pence"),
        ({**signed, "fee_paid_at_signing_pence": 200_000}, "less than total_amount_of_credit_pence"),
        (settled({**part, "paid_date": "2018-11-01"}), "used only for a full settlement"),
        (settled({"date": "2018-11-14", "kind": "full", "paid_date": "2018-11-01"}), "without paid_pence"),
        (settled({**full, "paid_date": "2018-05-13"}), "paid_date is before agreement_date"),
        (settled({**full, "paid_date": "2027-06-02"}), "paid_date is after redress_date"),
        ({**_valid(), "total_charge_for_credit_pence": 0}, "a credit with no charge has an APR of 0"),
    ]
    for (facts, reason), entry in zip(spoilt, _answers([facts for facts, _ in spoilt]), strict=True):
        assert reason in entry.get("refused", ""), (reason, entry)


def _fitted(first: str, agreed: str = "2018-05-14") -> dict:
    """GBP 10,000 over 48 months at 9.9%, its level instalment fitted to the APR with the
    first period counted by months and days."""
    lead = _months_to_first(date.fromisoformat(agreed), date.fromisoformat(first))
    amount = _instalment(1_000_000, 990, False, lead, [0] * 48, 48)
    return {**_valid(), "agreement_date": agreed, "first_payment_date": first, "tied": True,
            "payment_schedule": _contract(first, [amount] * 48), "show_working": True}


def test_a_first_period_is_counted_by_its_months_and_days() -> None:
    """Reading 17's figures: the same loan with its first payment 31, 45 and 61 days on,
    and two weeks on. Each contract is worked again with its own first period, so D moves
    only by what that period costs at the two rates."""
    cases = [_fitted(first) for first in ("2018-06-14", "2018-06-28", "2018-07-14", "2018-05-28")]
    answers = [entry["answer"] for entry in _answers(cases)]
    assert answers == [_by_hand(each) for each in cases]
    assert [each["payment_schedule"][0]["due_pence"] for each in cases] == [25_112, 25_203, 25_311, 25_006]
    assert [a["apr_adjustment_pence"] for a in answers] == [46_261, 47_352, 48_622, 45_111]
    assert [a["redress_pence"] for a in answers] == [78_034, 78_579, 79_214, 77_459]
    # The instalment at the contract's own APR comes back, within a penny, whatever the
    # first period: nothing but the difference in rates is left.
    for each in cases:
        rows = each["payment_schedule"]
        lead = _lead(date.fromisoformat(each["agreement_date"]), date.fromisoformat(rows[0]["due_date"]))
        amount, _ = _reworked(1_000_000, _monthly_rate(990_000), rows, lead)
        assert abs(amount - rows[0]["due_pence"]) <= 1, (amount, rows[0]["due_pence"])


def test_a_settlement_counts_the_first_period_by_its_months_and_days() -> None:
    """Regulation 4(1) on a loan with a long, a whole-months and a short first period,
    settled before the first payment, on it and after it, with a schedule and by the
    formula."""
    cases = []
    for first, days in (("2018-06-28", (20, 31, 38, 45, 70)), ("2018-08-14", (10, 45, 92, 120)),
                        ("2018-05-24", (4, 10, 25)), ("2018-05-14", (0, 17))):
        for gone in days:
            full = {"date": (date(2018, 5, 14) + timedelta(days=gone)).isoformat(), "kind": "full"}
            with_rows = {**_fitted(first), "early_settlement": [full]}
            cases.append(with_rows)
            cases.append({key: value for key, value in with_rows.items() if key != "payment_schedule"})
    for each, entry in zip(cases, _answers(cases), strict=True):
        assert entry == {"answer": _by_hand(each)}, each
