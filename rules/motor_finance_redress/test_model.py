"""Motor finance commission redress (CONRED 5 and 6), worked out a second time.

The model is ``MODEL.bend``, run here through the ES module ``bend`` emits from it and the
wrapper ``run_model.mjs``. This file holds a second working of the whole rule, written in
Python from the rule text and the contract, not from MODEL.bend: whole numbers throughout,
the amortisation formula multiplied out, interest kept exact in units of 1/K of a penny and
rounded once. The Python working is itself checked against the textbook formula and against
interest summed day by day.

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


def _by_hand(facts: dict) -> dict:
    """The whole answer for one agreement, worked out again in Python."""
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

    # (a) The scheme, by the day the agreement was entered into.
    if CONRED_6_FIRST <= agreed < CONRED_5_FIRST:
        scheme = 6
    elif CONRED_5_FIRST <= agreed <= CONRED_5_LAST:
        scheme = 5
    else:
        answer.update(not_a_scheme_case_because="outside_both_schemes", redress_pence=0)
        return answer
    answer["scheme"] = f"CONRED {scheme}"
    # (b) CONRED 6 quashed.
    if scheme == 6 and readings["scheme_1"] == "quashed":
        answer["no_figure_because"] = "scheme_1_quashed"
        return answer
    # (c) Commission payable, and the credit limit.
    # A CONRED 6 agreement made before 6 April 2008 with credit over GBP 25,000 was not
    # regulated (the Note to the table in CONRED 6.1.18R), whatever the vehicle.
    if scheme == 6 and agreed < date(2008, 4, 6) and credit > 2_500_000:
        answer.update(not_a_scheme_case_because="not_a_regulated_agreement", redress_pence=0)
        return answer
    if commission == 0:
        answer.update(not_a_scheme_case_because="no_commission", redress_pence=0)
        return answer
    if not facts.get("adapted_vehicle", False):
        limit = None
        if scheme == 5:
            limit = CAP5[agreed.year]
        elif agreed >= date(2008, 4, 6):
            limit = CAP6[agreed.year]
        if limit is not None and credit > limit * 100:
            answer.update(not_a_scheme_case_because="credit_above_the_limit", redress_pence=0)
            return answer
    answer["scheme_case"] = True
    # (d) The liability rules quashed.
    if readings["liability_rules"] == "quashed":
        answer["no_figure_because"] = "liability_rules_quashed"
        return answer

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
        return answer
    # (f) The redress rules quashed.
    if readings["redress_rules"] == "quashed":
        answer["no_figure_because"] = "redress_rules_quashed"
        return answer

    # (g) Commission repayment.
    repaid = commission + _rounded(_interest_units(commission, agreed, redress_day, eight))
    repayment = (
        "high_commission" in undisclosed and very_high
        and ("tied" in undisclosed or "discretionary_commission" in undisclosed)
    )
    if repayment or readings["commission_repayment_remedy"] == "every_case":
        answer.update(remedy="commission_repayment", commission_repayment_pence=repaid,
                      redress_pence=repaid)
        return answer

    # (h) The hybrid remedy.
    answer.update(remedy="hybrid", commission_repayment_pence=repaid)
    fifth = (P5_5 if scheme == 5 else P5_6)[agreed.year]
    if apr <= fifth:
        answer.update(minimal_cost_of_credit=True, redress_pence=0)
        return answer
    if readings["apr_adjustment"] == "by_year":
        if agreed.year not in TABLE_11:
            answer["no_figure_because"] = "no_table_11_figure_for_the_year"
            return answer
        multiplier = TABLE_11[agreed.year]
    else:
        multiplier = 830 if scheme == 5 else 790
    adjusted = max(apr * multiplier, 1000 * dca["lowest_rate_basis_points"] if dca else 0)
    days = [_payment_day(first, k) for k in range(months)]

    def with_interest(each: int) -> int:
        return months * each + _rounded(
            sum(_interest_units(each, day, redress_day, eight) for day in days)
        )

    at_apr = _payment(credit, 1000 * apr, months)
    at_market = _payment(credit, adjusted, months)
    adjustment = with_interest(at_apr - at_market)
    hybrid = (repaid + adjustment + 1) // 2
    caps = {
        "adjusted_commission_plus_interest_pence": (9 * repaid + 5) // 10,
        "adjusted_realised_cost_of_credit_pence": with_interest(
            at_apr - _payment(credit, 1000 * fifth, months)
        ),
        "total_realised_cost_of_credit_pence": None,
    }
    if facts.get("total_payments_made_pence") is not None:
        over = max(facts["total_payments_made_pence"] - credit, 0)
        caps["total_realised_cost_of_credit_pence"] = over + _rounded(
            _interest_units(over, agreed, redress_day, eight)
        )
    answer.update(
        monthly_payment_pence=at_apr, market_adjusted_payment_pence=at_market,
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
    if roll < 0.04:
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
