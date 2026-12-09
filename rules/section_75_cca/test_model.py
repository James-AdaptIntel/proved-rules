"""Sections 75 and 75A of the Consumer Credit Act 1974: a second working.

The model is ``MODEL.bend``, run here as a black box through ``run_model.mjs``. This
pins the built module to its source, checks it against the hand-worked cases in
``examples.json``, and compares it with a second working of the rule written in Python
from the statute, on made-up purchases and at every boundary.

Where the texts do not settle a point, the second working takes the same reading as the
rule, so it does not test those readings.
"""

from __future__ import annotations

import copy
import hashlib
import json
import os
import random
import shutil
import subprocess
from collections import Counter
from datetime import date, timedelta
from pathlib import Path
from typing import Any

import pytest

MODEL_DIR = Path(__file__).resolve().parent

Facts = dict[str, Any]

# Sections 75(3)(b) as substituted by S.I. 1983/1878, and 75A(6)(a) and (b), in pence.
LOWEST_NOT_COVERED = 100_00
HIGHEST_COVERED = 30_000_00
CASH_VALUE_NOT_ENOUGH = 30_000_00
MOST_CREDIT = 60_260_00

# The 20th of May 1985: art. 4 of S.I. 1983/1878. Earlier agreements are refused.
FIRST_AGREEMENT = date(1985, 5, 20)
# S.I. 2010/1010, regulations 99, 100(1), 100(3) and (4), 101 and 101A.
EARLY_FIRST = date(2010, 4, 30)
LINKED_FIRST = date(2010, 6, 11)
IN_FORCE = date(2011, 2, 1)
# Section 189(1), residential renovation agreement.
RENOVATION_FIRST = date(2016, 3, 21)

SECTION_75_REASONS = (
    "agreement_not_regulated",
    "agreement_outside_section_12_b_and_c",
    "non_commercial_agreement",
    "repaid_in_one_payment_each_period",
    "no_misrepresentation_or_breach",
    "credit_did_not_finance_the_transaction",
)
SECTION_75A_REASONS = (
    "agreement_not_regulated",
    "agreement_made_before_section_75a_applied",
    "not_a_linked_credit_agreement",
    "secured_on_land",
    "cash_value_30000_pounds_or_less",
    "credit_over_60260_pounds",
    "business_borrowing",
    "no_breach_of_contract",
    "credit_did_not_finance_the_transaction",
    "supplier_not_pursued_enough",
)
PRICE_REASONS = ("cash_price_100_pounds_or_less", "cash_price_over_30000_pounds")
ROUTES = ("section_75", "section_75a", "section_75_and_section_75a", "neither")
# Section 12(a): where the lender is the seller the answer says the claim is against it.
LENDER_SELLS = (
    "The lender is itself the seller under this agreement, so a claim about what it sold is "
    "made against the lender directly. This rule does not decide that claim."
)


def _node(stdin: str) -> str:
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    completed = subprocess.run(
        ["node", str(MODEL_DIR / "run_model.mjs")],
        input=stdin,
        capture_output=True,
        text=True,
        check=True,
        cwd=MODEL_DIR,
        timeout=120,
    )
    return completed.stdout


def _answers(cases: list[Any]) -> list[Facts]:
    """Every purchase run through the wrapper in one call, as answers or refusals."""
    return json.loads(_node(json.dumps(cases)))


# ---- the second working ------------------------------------------------------------------


def _section_12(agreement: Facts) -> str:
    """Sections 11, 12 and 187: which paragraph of section 12, leaving aside whether
    the agreement is regulated."""
    arrangements = agreement["arrangements_with_the_supplier"]
    # Section 187(3) and (3A): these arrangements are disregarded.
    if agreement.get("arrangements_only_pay_suppliers_generally") or agreement.get(
        "arrangements_only_move_money_from_a_current_account"
    ):
        arrangements = "none"
    use = agreement["credit_use"]
    # Section 12(a), with 11(1)(a): the transaction is with the lender.
    if use == "buys_from_the_lender":
        return "a"
    # Section 12(b), with 11(1)(b): pre-existing or contemplated arrangements.
    if use == "pays_a_supplier" and arrangements in ("made_before", "expected"):
        return "b"
    # Section 12(c), with 11(3): pre-existing arrangements only, and knowledge.
    if (
        use == "free_to_spend"
        and arrangements == "made_before"
        and agreement["lender_knew_what_the_credit_was_for"]
    ):
        return "c"
    # Refinancing, 11(1)(c), is in no paragraph of section 12.
    return "none"


def _early(agreement: Facts) -> bool:
    """S.I. 2010/1010, regulations 101 and 101A."""
    made = date.fromisoformat(agreement["made_on"])
    return EARLY_FIRST <= made < IN_FORCE and agreement.get(
        "applied_early_under_regulation_101_or_101a", False
    )


def _section_75_reasons(agreement: Facts, transaction: Facts, within: str) -> list[str]:
    made = date.fromisoformat(agreement["made_on"])
    periods = agreement.get("repayment_by_periods")
    # Section 75(3)(c), inserted by regulation 24 (regulations 100(1) and 101). The three
    # months of sub-paragraph (i) bind only an agreement which is not secured on land.
    charge = (
        (made >= IN_FORCE or _early(agreement))
        and agreement["running_account"]
        and periods is not None
        and periods["must_clear_each_period_in_one_payment"]
        and (agreement.get("secured_on_land", False) or periods["longest_period_months"] <= 3)
    )
    holds = (
        not agreement["regulated"],  # section 12
        within not in ("b", "c"),  # section 75(1)
        agreement.get("non_commercial", False),  # section 75(3)(a)
        charge,
        # Section 75(1): a claim in respect of a misrepresentation or breach of contract,
        not (transaction["misrepresentation"] or transaction["breach_of_contract"]),
        # in relation to a transaction financed by the agreement.
        not transaction["paid_with_this_credit"],
    )
    return [reason for reason, applies in zip(SECTION_75_REASONS, holds, strict=True) if applies]


def _section_75a_reasons(agreement: Facts, transaction: Facts, linked: Facts) -> list[str]:
    made = date.fromisoformat(agreement["made_on"])
    secured = agreement.get("secured_on_land", False)
    only = linked["finances_only_this_supply"]
    # Section 75A(5), with the reading that the lender's own sale and refinancing are out.
    is_linked = (
        only
        and agreement["credit_use"] not in ("buys_from_the_lender", "refinances_a_debt")
        and (
            linked["supplier_helped_arrange_the_credit"]
            or linked["agreement_names_the_goods_or_service"]
        )
    )
    reasons = {
        "agreement_not_regulated": not agreement["regulated"],  # 75A(5)
        "agreement_made_before_section_75a_applied": not (
            made >= LINKED_FIRST or _early(agreement)
        ),
        "not_a_linked_credit_agreement": not is_linked,
        "secured_on_land": secured,  # 75A(8)
        "no_breach_of_contract": not transaction["breach_of_contract"],  # 75A(1)
        "credit_did_not_finance_the_transaction": not transaction["paid_with_this_credit"],
    }
    if only:
        # Section 189(1): entered into on or after 21 March 2016, unsecured (no security of
        # any kind, as section 189(1) defines security), and for renovation.
        renovation = (
            made >= RENOVATION_FIRST
            and not secured
            and not linked.get("other_security_given", False)
            and linked.get("for_renovating_residential_property", False)
        )
        supplier = linked["supplier"]
        # Section 75A(2); (4) deems an accepted settlement to be satisfaction for (d) only.
        satisfied = supplier.get("satisfaction_obtained", False) or supplier.get(
            "settlement_accepted", False
        )
        pursued = (
            supplier.get("cannot_be_traced", False)
            or supplier.get("contacted_but_no_response", False)
            or supplier.get("insolvent", False)
            or (supplier.get("reasonable_steps_taken", False) and not satisfied)
        )
        reasons |= {
            # 75A(6)(a), (b) and (c).
            "cash_value_30000_pounds_or_less": linked["cash_value_pence"] <= CASH_VALUE_NOT_ENOUGH,
            "credit_over_60260_pounds": linked["amount_of_credit_pence"] > MOST_CREDIT
            and not renovation,
            "business_borrowing": linked["mainly_for_business"],
            "supplier_not_pursued_enough": not pursued,
        }
    return [reason for reason in SECTION_75A_REASONS if reasons.get(reason)]


def _by_hand(facts: Facts) -> Facts:
    """The whole answer but the fixed sentence about chargeback. Section 75(4): going
    over the limit or breaking a term makes no difference, so it is never read."""
    agreement, transaction = facts["agreement"], facts["transaction"]
    within = _section_12(agreement)
    general = _section_75_reasons(agreement, transaction, within)
    lines = []
    for item in facts["items"]:
        price = item["cash_price_pence"]
        # Section 75(3)(b): not exceeding 100 pounds, or more than 30,000 pounds.
        outside = [
            reason
            for reason, applies in zip(
                PRICE_REASONS,
                (price <= LOWEST_NOT_COVERED, price > HIGHEST_COVERED),
                strict=True,
            )
            if applies
        ]
        lines.append(
            {
                "cash_price_pence": price,
                "covered": not general and not outside,
                "price_outside_the_limits_because": outside,
            }
        )
    liable = any(line["covered"] for line in lines)
    against = _section_75a_reasons(agreement, transaction, facts["linked_credit"])
    route = {
        (True, False): "section_75",
        (False, True): "section_75a",
        (True, True): "section_75_and_section_75a",
        (False, False): "neither",
    }[(liable, not against)]
    return {
        "route": route,
        "agreement_within_section_12": within,
        **({"lender_as_seller": LENDER_SELLS} if within == "a" else {}),
        "section_75": {
            "creditor_jointly_and_severally_liable": liable,
            "not_reached_because": general,
            "items": lines,
        },
        "section_75a": {
            "claim_may_be_pursued_against_the_creditor": not against,
            "not_because": against,
        },
    }


def _without_chargeback(entry: Facts) -> Facts:
    assert set(entry) == {"answer"}, entry
    answer = dict(entry["answer"])
    sentence = answer.pop("chargeback")
    assert "chargeback" in sentence.lower() and "card scheme" in sentence
    return answer


def _agree(cases: list[Facts]) -> list[Facts]:
    """The model's answers, each the same as the second working's. Every disagreement
    is counted and the first few are shown."""
    answers = _answers(cases)
    assert len(answers) == len(cases)
    got = [_without_chargeback(entry) for entry in answers]
    wrong = [
        {"facts": facts, "model": model, "by_hand": _by_hand(facts)}
        for facts, model in zip(cases, got, strict=True)
        if model != _by_hand(facts)
    ]
    assert not wrong, f"{len(wrong)} disagreements: {json.dumps(wrong[:3])}"
    assert len({entry["answer"]["chargeback"] for entry in answers}) == 1
    return got


# ---- the built module and the worked examples --------------------------------------------


def test_module_matches_the_committed_bend_source() -> None:
    """MODEL.bend and the built module must be the two files the hash record names."""
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "section_75_cca.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "section_75_cca.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from section_75_cca.mjs.sha256: run rules/section_75_cca/build.sh"
        )


def test_worked_examples_give_the_hand_worked_answers() -> None:
    cases = json.loads((MODEL_DIR / "examples.json").read_text())["cases"]
    keys = ("agreement", "transaction", "items", "linked_credit")
    facts = [{key: case[key] for key in keys} for case in cases]
    for case, one, entry in zip(cases, facts, _answers(facts), strict=True):
        assert _without_chargeback(entry) == case["expect"], case["name"]
        assert _by_hand(one) == case["expect"], case["name"]
    names = [case["name"] for case in cases]
    assert len(set(names)) == len(names) >= 18


# ---- made-up purchases -------------------------------------------------------------------

# Each day a provision turns on, a day each side, and days in an earlier or later month of
# the same year.
DATES = (
    "1985-05-20", "1985-05-21", "1985-06-01", "2010-04-29", "2010-04-30", "2010-05-01",
    "2010-05-15", "2010-06-10", "2010-06-11", "2010-07-01", "2011-01-31", "2011-02-01",
    "2016-02-01", "2016-03-20", "2016-03-21", "2016-04-01",
)
PRICES = (0, 1, 9_999, 10_000, 10_001, 12_000, 2_999_999, 3_000_000, 3_000_001, 4_500_000)
CASH_VALUES = (0, 10_000, 2_999_999, 3_000_000, 3_000_001, 4_500_000, 9_000_000)
CREDITS = (0, 500_000, 4_000_000, 6_025_999, 6_026_000, 6_026_001, 8_000_000)
SUPPLIER_FACTS = (
    "cannot_be_traced", "contacted_but_no_response", "insolvent",
    "reasonable_steps_taken", "satisfaction_obtained", "settlement_accepted",
)


def _maybe(rng: random.Random, target: Facts, key: str, chance: float) -> None:
    """An optional yes or no: true, written as false, or left out."""
    roll = rng.random()
    if roll < chance:
        target[key] = True
    elif roll < chance + 0.3:
        target[key] = False


def _random_purchase(rng: random.Random) -> Facts:
    if rng.random() < 0.7:
        made = rng.choice(DATES)
    else:
        span = (date(2030, 12, 31) - FIRST_AGREEMENT).days
        made = (FIRST_AGREEMENT + timedelta(days=rng.randrange(span + 1))).isoformat()
    use = rng.choices(
        ("pays_a_supplier", "free_to_spend", "buys_from_the_lender", "refinances_a_debt"),
        (70, 18, 7, 5),
    )[0]
    agreement: Facts = {
        "made_on": made,
        "regulated": rng.random() < 0.9,
        "credit_use": use,
        "arrangements_with_the_supplier": rng.choices(
            ("made_before", "expected", "none"), (75, 15, 10)
        )[0],
        "running_account": rng.random() < 0.5,
    }
    if use == "free_to_spend" or rng.random() < 0.05:
        agreement["lender_knew_what_the_credit_was_for"] = rng.random() < 0.75
    _maybe(rng, agreement, "arrangements_only_pay_suppliers_generally", 0.04)
    _maybe(rng, agreement, "arrangements_only_move_money_from_a_current_account", 0.04)
    _maybe(rng, agreement, "non_commercial", 0.06)
    _maybe(rng, agreement, "secured_on_land", 0.1)
    # True is refused for an agreement made outside the window, so is only made up inside.
    in_window = EARLY_FIRST <= date.fromisoformat(made) < IN_FORCE
    _maybe(rng, agreement, "applied_early_under_regulation_101_or_101a", 0.45 if in_window else 0)
    # Needed for a running account. How long the periods are may be left out where no
    # period has to be cleared in one payment.
    if agreement["running_account"] or rng.random() < 0.2:
        periods: Facts = {"must_clear_each_period_in_one_payment": rng.random() < 0.4}
        if periods["must_clear_each_period_in_one_payment"] or rng.random() < 0.5:
            periods["longest_period_months"] = rng.choice((1, 2, 3, 3, 4, 4, 12, 1200))
        agreement["repayment_by_periods"] = periods
    transaction: Facts = {
        "paid_with_this_credit": rng.random() < 0.92,
        "misrepresentation": rng.random() < 0.3,
        "breach_of_contract": rng.random() < 0.82,
    }
    _maybe(rng, transaction, "exceeded_credit_limit_or_broke_a_term", 0.3)
    items = [
        {
            "cash_price_pence": rng.choice(PRICES)
            if rng.random() < 0.8
            else rng.randrange(0, 6_000_000)
        }
        for _ in range(rng.choices((1, 2, 4), (70, 20, 10))[0])
    ]
    linked: Facts = {"finances_only_this_supply": rng.random() < 0.65}
    if linked["finances_only_this_supply"]:
        supplier: Facts = {}
        for key in SUPPLIER_FACTS:
            _maybe(rng, supplier, key, 0.2)
        linked |= {
            "supplier_helped_arrange_the_credit": rng.random() < 0.7,
            "agreement_names_the_goods_or_service": rng.random() < 0.6,
            "cash_value_pence": rng.choices(CASH_VALUES, (3, 5, 8, 12, 30, 30, 15))[0],
            "amount_of_credit_pence": rng.choice(CREDITS),
            "mainly_for_business": rng.random() < 0.1,
            "supplier": supplier,
        }
        _maybe(rng, linked, "for_renovating_residential_property", 0.35)
        _maybe(rng, linked, "other_security_given", 0.15)
        # Both must be said where leaving them out would favour the borrower.
        agreement.setdefault("secured_on_land", False)
        if linked.get("for_renovating_residential_property"):
            linked.setdefault("other_security_given", False)
    return {"agreement": agreement, "transaction": transaction, "items": items,
            "linked_credit": linked}


def test_answers_match_the_second_working_on_random_purchases() -> None:
    """12,000 made-up purchases, with every route and every reason occurring often."""
    rng = random.Random(1974)
    cases = [_random_purchase(rng) for _ in range(12_000)]
    answers = _agree(cases)
    routes = Counter(answer["route"] for answer in answers)
    within = Counter(answer["agreement_within_section_12"] for answer in answers)
    first = Counter(r for a in answers for r in a["section_75"]["not_reached_because"])
    second = Counter(r for a in answers for r in a["section_75a"]["not_because"])
    price = Counter(
        r
        for a in answers
        for line in a["section_75"]["items"]
        for r in line["price_outside_the_limits_because"]
    )
    for counted, wanted in (
        (routes, ROUTES),
        (within, ("a", "b", "c", "none")),
        (first, SECTION_75_REASONS),
        (second, SECTION_75A_REASONS),
        (price, PRICE_REASONS),
    ):
        for name in wanted:
            assert counted[name] >= 100, (name, counted[name])


# ---- boundaries --------------------------------------------------------------------------


def _purchase(made_on: str = "2018-06-01", price: int = 50_000, **agreement: Any) -> Facts:
    if agreement.get("running_account", True):
        agreement.setdefault(
            "repayment_by_periods", {"must_clear_each_period_in_one_payment": False}
        )
    return {
        "agreement": {
            "made_on": made_on,
            "regulated": True,
            "credit_use": "pays_a_supplier",
            "arrangements_with_the_supplier": "made_before",
            "running_account": True,
            **agreement,
        },
        "transaction": {
            "paid_with_this_credit": True,
            "misrepresentation": False,
            "breach_of_contract": True,
        },
        "items": [{"cash_price_pence": price}],
        "linked_credit": {"finances_only_this_supply": False},
    }


def _linked(
    made_on: str = "2018-06-01",
    value: int = 4_500_000,
    credit: int = 4_000_000,
    supplier: Facts | None = None,
    agreement: Facts | None = None,
    **linked: Any,
) -> Facts:
    facts = _purchase(
        made_on, value, running_account=False, **{"secured_on_land": False, **(agreement or {})}
    )
    facts["linked_credit"] = {
        "finances_only_this_supply": True,
        "supplier_helped_arrange_the_credit": True,
        "agreement_names_the_goods_or_service": False,
        "cash_value_pence": value,
        "amount_of_credit_pence": credit,
        "mainly_for_business": False,
        "supplier": {"insolvent": True} if supplier is None else supplier,
        **linked,
    }
    if linked.get("for_renovating_residential_property"):
        facts["linked_credit"].setdefault("other_security_given", False)
    return facts


def test_price_limits() -> None:
    prices = (0, 10_000, 10_001, 3_000_000, 3_000_001)
    answers = _agree([_purchase(price=price) for price in prices])
    assert [a["section_75"]["creditor_jointly_and_severally_liable"] for a in answers] == [
        False, False, True, True, False,
    ]


def test_cash_value_and_credit_limits() -> None:
    answers = _agree(
        [
            _linked(value=3_000_000),
            _linked(value=3_000_001),
            _linked(credit=6_026_000),
            _linked(credit=6_026_001),
        ]
    )
    assert [a["section_75a"]["claim_may_be_pursued_against_the_creditor"] for a in answers] == [
        False, True, True, False,
    ]


def test_dates_of_the_2010_changes() -> None:
    """Section 75(3)(c) and section 75A at each of their dates, with and without
    early application."""
    charge = {"longest_period_months": 1, "must_clear_each_period_in_one_payment": True}
    cases = []
    for made in DATES:
        in_window = EARLY_FIRST <= date.fromisoformat(made) < IN_FORCE
        for early in (False, True) if in_window else (False,):
            flag = {"applied_early_under_regulation_101_or_101a": early}
            cases.append(_purchase(made, repayment_by_periods=charge, **flag))
            cases.append(_linked(made, agreement=flag))
    _agree(cases)


def test_early_application_outside_its_window_is_refused() -> None:
    """Regulations 101 and 101A reach only agreements made from 30 April 2010 to 31
    January 2011."""
    _refused(
        [
            _purchase(made, applied_early_under_regulation_101_or_101a=True)
            for made in ("1985-05-20", "2010-04-29", "2011-02-01", "2030-01-01")
        ]
    )


def test_renovation_exception_dates_and_security() -> None:
    cases = [
        _linked(made, credit=7_000_000, agreement={"secured_on_land": secured},
                for_renovating_residential_property=True, other_security_given=other)
        for made in ("2016-02-29", "2016-03-20", "2016-03-21")
        for secured in (False, True)
        for other in (False, True)
    ]
    answers = _agree(cases)
    open_ = [a["section_75a"]["claim_may_be_pursued_against_the_creditor"] for a in answers]
    # Only the first day on, and with no security of either kind.
    assert open_ == [False] * 8 + [True, False, False, False]


def test_periods_of_three_and_four_months() -> None:
    """Section 75(3)(c)(i), including the agreement secured on land, whose periods the
    three months do not bind."""
    cases = [
        _purchase(
            secured_on_land=secured,
            running_account=running,
            repayment_by_periods={
                "longest_period_months": months,
                "must_clear_each_period_in_one_payment": once,
            },
        )
        for months in (3, 4, 1200)
        for secured in (False, True)
        for running in (False, True)
        for once in (False, True)
    ]
    _agree(cases)


def test_every_way_of_pursuing_the_supplier() -> None:
    """All 64 combinations of the six facts of section 75A(2) to (4)."""
    _agree(
        [
            _linked(supplier={key: bool(n >> i & 1) for i, key in enumerate(SUPPLIER_FACTS)})
            for n in range(64)
        ]
    )


def test_every_arrangement_under_section_12() -> None:
    cases = []
    for use in ("buys_from_the_lender", "pays_a_supplier", "free_to_spend", "refinances_a_debt"):
        for arrangements in ("made_before", "expected", "none"):
            for knew in (False, True):
                for flag in (None, "arrangements_only_pay_suppliers_generally",
                             "arrangements_only_move_money_from_a_current_account"):
                    extra = {flag: True} if flag else {}
                    for regulated in (False, True):
                        cases.append(
                            _purchase(
                                credit_use=use,
                                arrangements_with_the_supplier=arrangements,
                                lender_knew_what_the_credit_was_for=knew,
                                regulated=regulated,
                                **extra,
                            )
                        )
    _agree(cases)


# ---- refusals ----------------------------------------------------------------------------

GONE = object()


def _changed(base: Facts, path: tuple[Any, ...], value: Any) -> Facts:
    facts = copy.deepcopy(base)
    target: Any = facts
    for part in path[:-1]:
        target = target[part]
    if value is GONE:
        del target[path[-1]]
    else:
        target[path[-1]] = value
    return facts


def _refused(cases: list[Any]) -> None:
    answered = [
        case for case, entry in zip(cases, _answers(cases), strict=True)
        if set(entry) != {"refused"} or not entry["refused"]
    ]
    assert not answered, f"{len(answered)} not refused: {json.dumps(answered)}"


def test_the_runner_refuses_what_it_cannot_answer() -> None:
    card = _purchase()
    loan = _linked()
    period = {"longest_period_months": 3, "must_clear_each_period_in_one_payment": True}
    cases: list[Any] = [None, [], 7, "a purchase"]
    for key in ("agreement", "transaction", "items", "linked_credit"):
        cases.append(_changed(card, (key,), GONE))
        cases.append(_changed(card, (key,), None))
    for path in (("extra",), ("agreement", "extra"), ("transaction", "extra"),
                 ("items", 0, "extra"), ("linked_credit", "extra")):
        cases.append(_changed(card, path, 1))
    cases.append(_changed(loan, ("linked_credit", "supplier", "extra"), True))
    for key in ("made_on", "regulated", "credit_use", "arrangements_with_the_supplier",
                "running_account"):
        cases.append(_changed(card, ("agreement", key), GONE))
        cases.append(_changed(card, ("agreement", key), None))
    for made in ("1985-05-19", "1985-04-30", "1985-01-01", "1899-12-31", "2200-01-01", "2019-02-29", "2100-02-29",
                 "2018-6-1", "2018-06-01T00:00:00Z", 20180601):
        cases.append(_changed(card, ("agreement", "made_on"), made))
    cases.append(_changed(card, ("agreement", "credit_use"), "other"))
    cases.append(_changed(card, ("agreement", "arrangements_with_the_supplier"), "later"))
    for key in ("arrangements_only_pay_suppliers_generally",
                "arrangements_only_move_money_from_a_current_account",
                "lender_knew_what_the_credit_was_for", "non_commercial", "secured_on_land",
                "applied_early_under_regulation_101_or_101a"):
        cases.append(_changed(card, ("agreement", key), None))
        cases.append(_changed(card, ("agreement", key), "yes"))
    cases.append(_changed(card, ("agreement", "credit_use"), "free_to_spend"))
    for months in (0, 1201, 1.5, "3", None):
        cases.append(_changed(card, ("agreement", "repayment_by_periods"),
                              {**period, "longest_period_months": months}))
    for key in period:
        cases.append(_changed(card, ("agreement", "repayment_by_periods"),
                              {k: v for k, v in period.items() if k != key}))
    for key in ("paid_with_this_credit", "misrepresentation", "breach_of_contract"):
        cases.append(_changed(card, ("transaction", key), GONE))
        cases.append(_changed(card, ("transaction", key), None))
    cases.append(_changed(card, ("transaction", "exceeded_credit_limit_or_broke_a_term"), None))
    cases.append(_changed(card, ("items",), []))
    cases.append(_changed(card, ("items",), [{"cash_price_pence": 1}] * 101))
    cases.append(_changed(card, ("items", 0, "cash_price_pence"), GONE))
    for amount in (-1, 1.5, "100", None, True, 100_000_000_000_001):
        cases.append(_changed(card, ("items", 0, "cash_price_pence"), amount))
        cases.append(_changed(loan, ("linked_credit", "cash_value_pence"), amount))
        cases.append(_changed(loan, ("linked_credit", "amount_of_credit_pence"), amount))
    cases.append(_changed(card, ("linked_credit", "finances_only_this_supply"), GONE))
    cases.append(_changed(card, ("linked_credit", "finances_only_this_supply"), None))
    for key in ("supplier_helped_arrange_the_credit", "agreement_names_the_goods_or_service",
                "cash_value_pence", "amount_of_credit_pence", "mainly_for_business",
                "supplier"):
        cases.append(_changed(loan, ("linked_credit", key), GONE))
        cases.append(_changed(loan, ("linked_credit", key), None))
    cases.append(_changed(loan, ("linked_credit", "for_renovating_residential_property"), None))
    cases.append(_changed(loan, ("linked_credit", "other_security_given"), None))
    for key in SUPPLIER_FACTS:
        cases.append(_changed(loan, ("linked_credit", "supplier", key), None))
    # A running account must say how each period is repaid.
    cases.append(_changed(card, ("agreement", "repayment_by_periods"), GONE))
    for value in (None, [], 1, {**period, "extra": 1},
                  {"must_clear_each_period_in_one_payment": "yes"}):
        cases.append(_changed(card, ("agreement", "repayment_by_periods"), value))
    # A list where an object is wanted, and other wrong kinds.
    for key in ("agreement", "transaction", "linked_credit"):
        cases.append(_changed(card, (key,), []))
    cases.append(_changed(loan, ("linked_credit", "supplier"), []))
    for items in ([None], [1], {}):
        cases.append(_changed(card, ("items",), items))
    cases.append(_changed(card, ("agreement", "regulated"), "true"))
    cases.append(_changed(card, ("transaction", "paid_with_this_credit"), 1))
    for word in ("toString", "constructor", "__proto__"):
        cases.append(_changed(card, ("agreement", "credit_use"), word))
        cases.append(_changed(card, ("agreement", "arrangements_with_the_supplier"), word))
    # Left out, these would be read in the borrower's favour.
    cases.append(_changed(loan, ("agreement", "secured_on_land"), GONE))
    renovation = _linked(for_renovating_residential_property=True)
    cases.append(_changed(renovation, ("linked_credit", "other_security_given"), GONE))
    _refused(cases)


def test_well_formed_section_75a_facts_change_nothing_where_not_needed() -> None:
    card = _purchase()
    extra = _changed(card, ("linked_credit",), {**_linked()["linked_credit"],
                                               "finances_only_this_supply": False,
                                               "for_renovating_residential_property": True})
    plain, filled = _agree([card, extra])
    assert plain == filled


def test_what_json_cannot_carry_is_refused_too() -> None:
    """A caller in JavaScript can pass things no JSON holds."""
    if shutil.which("node") is None:
        assert not os.environ.get("CI"), "Node is needed to run the model"
        pytest.skip("Node is needed to run the model")
    script = """
      import { run } from './run_model.mjs';
      const base = JSON.parse(process.argv[1]);
      const tries = {
        a_date_as_the_supplier: f => { f.linked_credit.supplier = new Date(); },
        a_map_as_the_supplier: f => { f.linked_credit.supplier = new Map(); },
        an_inherited_fact: f => { f.agreement = Object.assign(Object.create({ non_commercial: true }), f.agreement); },
        a_fact_inherited_from_a_bare_parent: f => {
          const parent = Object.assign(Object.create(null), { non_commercial: true });
          f.agreement = Object.assign(Object.create(parent), f.agreement);
        },
        not_a_number: f => { f.items[0].cash_price_pence = NaN; },
        no_end: f => { f.items[0].cash_price_pence = Infinity; },
        a_gap_in_the_list: f => { f.items = [f.items[0], , f.items[0]]; },
      };
      const out = {};
      for (const [name, change] of Object.entries(tries)) {
        const facts = structuredClone(base);
        change(facts);
        try { run(facts); out[name] = 'answered'; }
        catch (error) { out[name] = error instanceof RangeError ? 'refused' : String(error); }
      }
      const nought = structuredClone(base);
      nought.items[0].cash_price_pence = -0;
      out.negative_nought = Object.is(run(nought).section_75.items[0].cash_price_pence, 0);
      const bare = Object.assign(Object.create(null), structuredClone(base));
      out.an_object_with_no_parent = typeof run(bare).route;
      console.log(JSON.stringify(out));
    """
    completed = subprocess.run(
        ["node", "--input-type=module", "-e", script, json.dumps(_linked())],
        capture_output=True, text=True, check=True, cwd=MODEL_DIR, timeout=60,
    )
    assert json.loads(completed.stdout) == {
        "a_date_as_the_supplier": "refused",
        "a_map_as_the_supplier": "refused",
        "an_inherited_fact": "refused",
        "a_fact_inherited_from_a_bare_parent": "refused",
        "not_a_number": "refused",
        "no_end": "refused",
        "a_gap_in_the_list": "refused",
        "negative_nought": True,
        "an_object_with_no_parent": "string",
    }


def test_a_badly_formed_fact_is_refused_even_where_it_is_not_needed() -> None:
    """rule.json gives each fact of linked_credit a type whether or not
    finances_only_this_supply is true, and null is not a boolean."""
    card = _purchase()
    _refused(
        [
            _changed(card, ("linked_credit", key), value)
            for key, value in (
                ("supplier_helped_arrange_the_credit", None),
                ("agreement_names_the_goods_or_service", "yes"),
                ("cash_value_pence", "100"),
                ("amount_of_credit_pence", -1),
                ("for_renovating_residential_property", None),
                ("other_security_given", "yes"),
                ("mainly_for_business", None),
                ("supplier", 7),
                ("supplier", {"extra": True}),
            )
        ]
    )


def test_the_largest_values_are_answered() -> None:
    cases = [
        _purchase("2199-12-31", 100_000_000_000_000),
        _linked(value=100_000_000_000_000, credit=100_000_000_000_000),
        _changed(_purchase(), ("items",), [{"cash_price_pence": 10_001}] * 100),
        _purchase(repayment_by_periods={
            "longest_period_months": 1200, "must_clear_each_period_in_one_payment": True}),
    ]
    _agree(cases)
