"""Whether a push payment scam claim is covered at all, payment by payment.

The rule says, for one claim, whether the payer is a Consumer, which payments are
within the Faster Payments reimbursement requirement and why the others are not, which
reason codes of the regulator's reporting standard match what was refused, and what
becomes of the claim. The model is ``MODEL.bend``, run here through the ES module
``bend`` emits from it and the wrapper ``run_model.mjs``. There is no second program of
ours to compare it with, so this pins the module to its source, checks it against the
worked cases in ``examples.json``, writes the rule again in Python from the plain words
of the README and compares whole answers on thousands of random claims, checks the
properties the proofs establish straight off the answers, and checks that the start date
agrees with ``app_scam_reimbursement``.
"""

from __future__ import annotations

import copy
import hashlib
import json
import os
import random
import shutil
import subprocess
from datetime import date, timedelta
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent
REIMBURSEMENT_DIR = MODEL_DIR.parent / "app_scam_reimbursement"
EXAMPLES = MODEL_DIR / "examples.json"

# The largest whole number the built module holds exactly: 2^48 - 1.
LARGEST = 2**48 - 1
# 2 million euros in euro cents; 1 million pounds in pence.
TWO_MILLION_EURO_CENTS = 200_000_000
ONE_MILLION_POUNDS_PENCE = 100_000_000
# The Faster Payments reimbursement rules began on this day (rule 3.2).
START = date(2024, 10, 7)
# The most payments the wrapper takes in one claim.
MOST_PAYMENTS = 1000

# The two facts of a claim, as the wrapper names them.
CLAIM_KEYS = ("payer", "payments")

# The fourteen tests of scope, in the order the answer lists them.
TESTS = (
    "payer_not_a_consumer",
    "made_before_7_october_2024",
    "not_through_faster_payments",
    "not_executed_in_the_uk",
    "not_authorised_by_the_payer",
    "not_an_app_scam",
    "sending_account_not_held_by_the_payer",
    "sending_account_not_held_in_the_uk",
    "sending_account_not_provided_to_a_service_user",
    "sending_account_provided_by_an_excluded_firm",
    "receiving_account_controlled_by_the_payer",
    "receiving_account_not_held_in_the_uk",
    "receiving_account_not_provided_to_a_service_user",
    "receiving_account_provided_by_an_excluded_firm",
)
# The ten reason codes of the regulator's reporting standard, in its order.
CODES = ("i", "ii", "iii", "iv", "v", "vi", "vii", "viii", "ix", "x")
# The grounds app_scam_reimbursement gives that this rule takes.
GROUNDS = (
    "consumer_standard_of_caution",
    "party_to_the_fraud",
    "claiming_dishonestly",
    "private_civil_dispute",
    "unlawful_purpose",
    "reported_late",
)
PROVIDERS = ("credit_union", "municipal_bank", "national_savings_bank", "another_firm")
EXCLUDED = ("credit_union", "municipal_bank", "national_savings_bank")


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


def _answer(claim: dict[str, object]) -> dict[str, object]:
    entry = _answers([claim])[0]
    assert "answer" in entry, entry
    return entry["answer"]


def test_module_matches_the_committed_bend_source() -> None:
    """MODEL.bend and the built module must be the two files the hash record names.

    This catches one changed without the other. It does not rebuild the module: the
    library's check (``check.py``) does that, and compares the result byte for byte.
    """
    recorded: dict[str, str] = {}
    for line in (MODEL_DIR / "app_scam_scope.mjs.sha256").read_text().splitlines():
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "app_scam_scope.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from app_scam_scope.mjs.sha256: "
            "run rules/app_scam_scope/build.sh"
        )


# ---------------------------------------------------------------------------
# The rule written again in Python, from the plain words of the README.
# ---------------------------------------------------------------------------


def _is_consumer(payer: dict[str, object]) -> bool:
    """An individual, a microenterprise or a charity under the income limit: any one.

    A microenterprise employs fewer than ten persons and has either an annual turnover
    or an annual balance sheet total that does not exceed 2 million euros. A charity's
    annual income is less than 1 million pounds.
    """
    if payer["individual"]:
        return True
    enterprise = payer.get("enterprise")
    if enterprise is not None and enterprise["persons_employed"] < 10 and (
        enterprise["annual_turnover_euro_cents"] <= TWO_MILLION_EURO_CENTS
        or enterprise["annual_balance_sheet_euro_cents"] <= TWO_MILLION_EURO_CENTS
    ):
        return True
    charity = payer.get("charity")
    return charity is not None and charity["annual_income_pence"] < ONE_MILLION_POUNDS_PENCE


def _is_relevant(account: dict[str, object]) -> bool:
    """Held in the UK, provided to a service user, and not provided by a credit union,
    a municipal bank or a national savings bank."""
    return bool(
        account["held_in_the_uk"]
        and account["provided_to_a_service_user"]
        and account["provided_by"] not in EXCLUDED
    )


def _failed_tests(consumer: bool, payment: dict[str, object]) -> list[str]:
    sending = payment["sending_account"]
    receiving = payment["receiving_account"]
    failed = {
        "payer_not_a_consumer": not consumer,
        "made_before_7_october_2024": date.fromisoformat(payment["made_on"]) < START,
        "not_through_faster_payments": not payment["through_faster_payments"],
        "not_executed_in_the_uk": not payment["executed_in_the_uk"],
        "not_authorised_by_the_payer": not payment["authorised_by_the_payer"],
        "not_an_app_scam": not payment["app_scam"],
        "sending_account_not_held_by_the_payer": not sending["held_by_the_payer"],
        "sending_account_not_held_in_the_uk": not sending["held_in_the_uk"],
        "sending_account_not_provided_to_a_service_user": not sending[
            "provided_to_a_service_user"
        ],
        "sending_account_provided_by_an_excluded_firm": sending["provided_by"]
        in EXCLUDED,
        "receiving_account_controlled_by_the_payer": receiving[
            "controlled_by_the_payer"
        ],
        "receiving_account_not_held_in_the_uk": not receiving["held_in_the_uk"],
        "receiving_account_not_provided_to_a_service_user": not receiving[
            "provided_to_a_service_user"
        ],
        "receiving_account_provided_by_an_excluded_firm": receiving["provided_by"]
        in EXCLUDED,
    }
    return [name for name in TESTS if failed[name]]


def _payment_codes(failed: list[str], grounds: list[str]) -> list[str]:
    """The code table of the README: what each failure and each ground gives."""
    given = set()
    if "made_before_7_october_2024" in failed:
        given.add("i")
    if "unlawful_purpose" in grounds:
        given.add("ii")
    if "not_through_faster_payments" in failed:
        given.add("iii")
    if {
        "not_executed_in_the_uk",
        "sending_account_not_held_in_the_uk",
        "receiving_account_not_held_in_the_uk",
    } & set(failed):
        given.add("iv")
    if "private_civil_dispute" in grounds:
        given.add("v")
    if "payer_not_a_consumer" in failed:
        given.add("vi")
    if {
        "not_an_app_scam",
        "not_authorised_by_the_payer",
        "receiving_account_controlled_by_the_payer",
    } & set(failed):
        given.add("vii")
    if "consumer_standard_of_caution" in grounds:
        given.add("viii")
    if "reported_late" in grounds:
        given.add("ix")
    if {"party_to_the_fraud", "claiming_dishonestly"} & set(grounds):
        given.add("x")
    return [code for code in CODES if code in given]


def _by_hand(claim: dict[str, object]) -> dict[str, object]:
    """The rule worked out again in Python: the whole answer for one claim."""
    consumer = _is_consumer(claim["payer"])
    entries = []
    for payment in claim["payments"]:
        failed = _failed_tests(consumer, payment)
        grounds = payment.get("grounds_for_refusal", [])
        entries.append((payment, failed, grounds))
    assessed = any("grounds_for_refusal" in payment for payment in claim["payments"])
    payments = []
    for payment, failed, grounds in entries:
        entry: dict[str, object] = {
            "in_scope": not failed,
            "outside_scope_because": failed,
        }
        if assessed:
            entry["reimbursable"] = not failed and not grounds
        entry["cdrs_reason_codes"] = _payment_codes(failed, grounds)
        payments.append(entry)
    if not any(entry["in_scope"] for entry in payments):
        outcome = "no_payment_in_scope"
    elif not assessed:
        outcome = "in_scope"
    elif any(entry["reimbursable"] for entry in payments):
        outcome = "includes_reimbursable_payments"
    else:
        outcome = "rejected"
    codes: list[str] = []
    if outcome in ("no_payment_in_scope", "rejected"):
        together = {code for entry in payments for code in entry["cdrs_reason_codes"]}
        codes = [code for code in CODES if code in together]
    return {
        "payer_is_a_consumer": consumer,
        "payments": payments,
        "claim": outcome,
        "cdrs_reason_codes": codes,
    }


# ---------------------------------------------------------------------------
# Building claims.
# ---------------------------------------------------------------------------


def _account(kind: str, **change: object) -> dict[str, object]:
    """A relevant account: held in the UK, to a service user, by another firm."""
    held = "held_by_the_payer" if kind == "sending" else "controlled_by_the_payer"
    account: dict[str, object] = {
        held: kind == "sending",
        "held_in_the_uk": True,
        "provided_to_a_service_user": True,
        "provided_by": "another_firm",
    }
    account.update(change)
    return account


def _payment(made_on: str = "2025-02-03", **change: object) -> dict[str, object]:
    """A payment that passes every test of scope, with the changes written over it."""
    payment: dict[str, object] = {
        "made_on": made_on,
        "through_faster_payments": True,
        "executed_in_the_uk": True,
        "authorised_by_the_payer": True,
        "app_scam": True,
        "sending_account": _account("sending"),
        "receiving_account": _account("receiving"),
    }
    payment.update(change)
    return payment


def _claim(
    payments: list[dict[str, object]] | None = None, **payer: object
) -> dict[str, object]:
    """A claim by an individual of one payment in scope, unless told otherwise."""
    return {
        "payer": {"individual": True, **payer},
        "payments": [_payment()] if payments is None else payments,
    }


# ---------------------------------------------------------------------------
# The worked examples.
# ---------------------------------------------------------------------------


def _example_facts(doc: dict[str, object], case: dict[str, object]) -> dict[str, object]:
    return {
        key: value
        for key, value in {**doc.get("defaults", {}), **case}.items()
        if key in CLAIM_KEYS
    }


def test_worked_examples_give_the_expected_answers() -> None:
    """The worked cases in examples.json, all run through the wrapper at once.

    Each case's input is the defaults with the case's own facts written over them,
    only the two fact keys kept. Each key in the case's expect must come back equal
    to the answer's, and the whole answer must come out the same worked again in
    Python.
    """
    doc = json.loads(EXAMPLES.read_text())
    cases = [_example_facts(doc, case) for case in doc["cases"]]
    entries = _answers(cases)
    for case, claim, entry in zip(doc["cases"], cases, entries, strict=True):
        assert "answer" in entry, (case["name"], entry)
        for key, value in case["expect"].items():
            assert entry["answer"][key] == value, (case["name"], key)
        assert _by_hand(claim) == entry["answer"], case["name"]
    names = [case["name"] for case in doc["cases"]]
    assert len(set(names)) == len(names)


# ---------------------------------------------------------------------------
# Random claims.
# ---------------------------------------------------------------------------

_BIG_FIGURES = (
    0,
    1,
    9,
    10,
    11,
    99_999_999,
    100_000_000,
    100_000_001,
    199_999_999,
    200_000_000,
    200_000_001,
    300_000_000,
    LARGEST - 1,
    LARGEST,
)


def _figure(rng: random.Random) -> int:
    """A figure near and far from the thresholds, up to the largest the wrapper takes."""
    roll = rng.random()
    if roll < 0.6:
        return rng.choice(_BIG_FIGURES)
    if roll < 0.8:
        return rng.randrange(0, 400_000_000)
    return rng.randrange(0, LARGEST + 1)


def _random_payer(rng: random.Random) -> dict[str, object]:
    payer: dict[str, object] = {"individual": rng.random() < 0.4}
    if rng.random() < 0.5:
        payer["enterprise"] = {
            "persons_employed": rng.choice((0, 1, 8, 9, 10, 11, 250, _figure(rng))),
            "annual_turnover_euro_cents": _figure(rng),
            "annual_balance_sheet_euro_cents": _figure(rng),
        }
    if rng.random() < 0.5:
        payer["charity"] = {"annual_income_pence": _figure(rng)}
    return payer


def _random_day(rng: random.Random) -> str:
    """A day from 2000 to 2199, mostly within a fortnight of 7 October 2024."""
    if rng.random() < 0.5:
        return (START + timedelta(days=rng.randrange(-14, 15))).isoformat()
    if rng.random() < 0.5:
        return (START + timedelta(days=rng.randrange(-800, 800))).isoformat()
    first = date(2000, 1, 1)
    return (first + timedelta(days=rng.randrange((date(2199, 12, 31) - first).days + 1))).isoformat()


def _random_account(rng: random.Random, kind: str) -> dict[str, object]:
    held = "held_by_the_payer" if kind == "sending" else "controlled_by_the_payer"
    # A fact that passes is the likelier one, so that many payments are in scope.
    pass_value = kind == "sending"
    return {
        held: pass_value if rng.random() < 0.9 else not pass_value,
        "held_in_the_uk": rng.random() < 0.9,
        "provided_to_a_service_user": rng.random() < 0.9,
        "provided_by": rng.choice(PROVIDERS) if rng.random() < 0.2 else "another_firm",
    }


def _random_payment(rng: random.Random) -> dict[str, object]:
    return {
        "made_on": _random_day(rng),
        "through_faster_payments": rng.random() < 0.9,
        "executed_in_the_uk": rng.random() < 0.9,
        "authorised_by_the_payer": rng.random() < 0.9,
        "app_scam": rng.random() < 0.9,
        "sending_account": _random_account(rng, "sending"),
        "receiving_account": _random_account(rng, "receiving"),
    }


def _random_claim(rng: random.Random, grounds: bool | None = None) -> dict[str, object]:
    """One made-up claim of up to ten payments. Grounds are given, for the payments in
    scope only, in about half of them (or as told), and left off in the rest."""
    claim: dict[str, object] = {
        "payer": _random_payer(rng),
        "payments": [_random_payment(rng) for _ in range(rng.randrange(1, 11))],
    }
    if rng.random() < 0.3:
        # A claim that is mostly in scope, so that the grounds are exercised often.
        claim["payer"]["individual"] = True
        claim["payments"] = [
            {**_payment(_random_day(rng)), **{"made_on": _random_day(rng)}}
            if rng.random() < 0.7
            else _random_payment(rng)
            for _ in claim["payments"]
        ]
    if grounds is None:
        grounds = rng.random() < 0.5
    if grounds:
        consumer = _is_consumer(claim["payer"])
        for payment in claim["payments"]:
            if not _failed_tests(consumer, payment):
                payment["grounds_for_refusal"] = [
                    name for name in GROUNDS if rng.random() < 0.25
                ]
    return claim


def test_answers_match_the_rule_written_again_on_random_claims() -> None:
    """4,000 made-up claims answered exactly as the rule written again gives.

    The payers are individuals, microenterprises and charities with figures near and
    far from the limits, up to the largest the wrapper takes. The payments are made
    from 2000 to 2199, many within a fortnight of 7 October 2024, and each fact of
    each payment is mostly the passing one. Grounds are given for the payments in
    scope in half the claims. The whole answer must come back the same.
    """
    rng = random.Random(2026)
    claims = [_random_claim(rng) for _ in range(4_000)]
    entries = _answers(claims)
    seen = {"no_payment_in_scope": 0, "in_scope": 0, "rejected": 0, "includes_reimbursable_payments": 0}
    for claim, entry in zip(claims, entries, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim
        seen[entry["answer"]["claim"]] += 1
    # The random claims reach every outcome, and plenty of each.
    assert all(count >= 100 for count in seen.values()), seen


def test_random_claims_without_grounds_are_answered_too() -> None:
    """2,000 made-up claims with no grounds at all: no payment says whether it is
    reimbursable and the claim is never rejected or reimbursable."""
    rng = random.Random(2027)
    claims = [_random_claim(rng, grounds=False) for _ in range(2_000)]
    entries = _answers(claims)
    for claim, entry in zip(claims, entries, strict=True):
        answer = entry["answer"]
        assert answer == _by_hand(claim), claim
        assert answer["claim"] in ("no_payment_in_scope", "in_scope")
        assert all("reimbursable" not in payment for payment in answer["payments"])


# ---------------------------------------------------------------------------
# Properties the proofs establish, checked straight off the answers.
# ---------------------------------------------------------------------------


def test_what_the_proofs_say_holds_on_random_claims() -> None:
    """What the proofs establish must hold of every answer, checked straight off it.

    A payment is in scope exactly when it names no test it failed. A payment in scope
    has no code unless grounds were given and found. A payment is reimbursable only
    when it is in scope. The claim's codes are every code of its payments when it is
    no_payment_in_scope or rejected, and none otherwise.
    """
    rng = random.Random(2028)
    claims = [_random_claim(rng) for _ in range(3_000)]
    entries = _answers(claims)
    for claim, entry in zip(claims, entries, strict=True):
        answer = entry["answer"]
        for payment in answer["payments"]:
            assert payment["in_scope"] == (payment["outside_scope_because"] == []), claim
            if payment["in_scope"] and payment["cdrs_reason_codes"]:
                assert payment["reimbursable"] is False, claim
            if payment.get("reimbursable"):
                assert payment["in_scope"], claim
                assert payment["cdrs_reason_codes"] == [], claim
        union = {code for p in answer["payments"] for code in p["cdrs_reason_codes"]}
        if answer["claim"] in ("no_payment_in_scope", "rejected"):
            assert answer["cdrs_reason_codes"] == [c for c in CODES if c in union], claim
        else:
            assert answer["cdrs_reason_codes"] == [], claim
        assert (answer["claim"] == "no_payment_in_scope") == (
            not any(p["in_scope"] for p in answer["payments"])
        ), claim


def test_a_payment_in_scope_has_a_code_only_through_its_grounds() -> None:
    """Without grounds a payment in scope has no code, and with grounds it has exactly
    the codes of its grounds."""
    rng = random.Random(2029)
    claims = [_random_claim(rng) for _ in range(2_000)]
    entries = _answers(claims)
    for claim, entry in zip(claims, entries, strict=True):
        for given, shown in zip(claim["payments"], entry["answer"]["payments"], strict=True):
            if not shown["in_scope"]:
                continue
            grounds = given.get("grounds_for_refusal", [])
            assert shown["cdrs_reason_codes"] == _payment_codes([], grounds), claim
            if not grounds:
                assert shown["cdrs_reason_codes"] == []


def test_the_order_of_the_payments_does_not_change_the_claim() -> None:
    """The claim's outcome and its codes are the same however the payments are listed,
    and each payment keeps its own answer."""
    rng = random.Random(2030)
    claims = [_random_claim(rng) for _ in range(1_500)]
    shuffled = []
    orders = []
    for claim in claims:
        order = list(range(len(claim["payments"])))
        rng.shuffle(order)
        orders.append(order)
        shuffled.append({**claim, "payments": [claim["payments"][i] for i in order]})
    first = _answers(claims)
    second = _answers(shuffled)
    for one, two, order in zip(first, second, orders, strict=True):
        a, b = one["answer"], two["answer"]
        assert a["claim"] == b["claim"]
        assert a["cdrs_reason_codes"] == b["cdrs_reason_codes"]
        assert a["payer_is_a_consumer"] == b["payer_is_a_consumer"]
        assert [a["payments"][i] for i in order] == b["payments"]


# ---------------------------------------------------------------------------
# The edges at full size.
# ---------------------------------------------------------------------------


def _consumer(payer: dict[str, object]) -> bool:
    answer = _answer({"payer": payer, "payments": [_payment()]})
    return answer["payer_is_a_consumer"]


def test_a_microenterprise_is_under_ten_persons_and_within_two_million_euros() -> None:
    """EUR 2,000,000.00 turnover with nine persons is a Consumer; EUR 2,000,000.01 of
    turnover and of balance sheet is not; ten persons is not. One figure within the
    limit is enough."""

    def enterprise(persons: int, turnover: int, balance: int) -> dict[str, object]:
        return {
            "individual": False,
            "enterprise": {
                "persons_employed": persons,
                "annual_turnover_euro_cents": turnover,
                "annual_balance_sheet_euro_cents": balance,
            },
        }

    assert _consumer(enterprise(9, 200_000_000, LARGEST)) is True
    assert _consumer(enterprise(9, LARGEST, 200_000_000)) is True
    assert _consumer(enterprise(9, 200_000_001, 200_000_001)) is False
    assert _consumer(enterprise(10, 0, 0)) is False
    assert _consumer(enterprise(LARGEST, 0, 0)) is False
    assert _consumer(enterprise(0, 0, 0)) is True
    assert _consumer(enterprise(9, 0, LARGEST)) is True


def test_a_charity_is_under_one_million_pounds() -> None:
    """GBP 999,999.99 of income is a Consumer; GBP 1,000,000.00 and the largest sum the
    wrapper takes are not."""

    def charity(pence: int) -> dict[str, object]:
        return {"individual": False, "charity": {"annual_income_pence": pence}}

    assert _consumer(charity(0)) is True
    assert _consumer(charity(99_999_999)) is True
    assert _consumer(charity(100_000_000)) is False
    assert _consumer(charity(100_000_001)) is False
    assert _consumer(charity(LARGEST)) is False
    assert _consumer({"individual": False}) is False
    assert _consumer({"individual": True}) is True


def test_any_one_of_the_three_makes_a_consumer() -> None:
    """A charity that is also an enterprise is a Consumer if either test is met."""
    big_charity = {"annual_income_pence": 100_000_000}
    small = {
        "persons_employed": 3,
        "annual_turnover_euro_cents": 1,
        "annual_balance_sheet_euro_cents": 1,
    }
    assert _consumer({"individual": False, "charity": big_charity, "enterprise": small})
    assert not _consumer(
        {"individual": False, "charity": big_charity, "enterprise": {**small, "persons_employed": 10}}
    )


def test_the_start_is_7_october_2024() -> None:
    """A payment made on 6 October 2024 is outside, with code i; one made on 7 October
    2024 is in scope."""
    out = _answer(_claim([_payment("2024-10-06")]))
    assert out["payments"][0]["in_scope"] is False
    assert out["payments"][0]["outside_scope_because"] == ["made_before_7_october_2024"]
    assert out["payments"][0]["cdrs_reason_codes"] == ["i"]
    assert out["claim"] == "no_payment_in_scope"
    assert out["cdrs_reason_codes"] == ["i"]
    on = _answer(_claim([_payment("2024-10-07")]))
    assert on["payments"][0]["in_scope"] is True
    assert on["claim"] == "in_scope"
    for later in ("2024-10-08", "2024-11-01", "2025-01-01", "2199-12-31"):
        assert _answer(_claim([_payment(later)]))["payments"][0]["in_scope"] is True
    for earlier in ("2024-10-01", "2024-09-30", "2023-12-31", "2000-01-01"):
        assert _answer(_claim([_payment(earlier)]))["payments"][0]["in_scope"] is False


def test_a_claim_with_one_reimbursable_payment_is_not_rejected() -> None:
    """The four outcomes, one claim each, and the codes that go with them."""
    refused = _payment(grounds_for_refusal=["unlawful_purpose", "party_to_the_fraud"])
    clean = _payment(grounds_for_refusal=[])
    rejected = _answer(_claim([refused]))
    assert rejected["claim"] == "rejected"
    assert rejected["cdrs_reason_codes"] == ["ii", "x"]
    assert rejected["payments"][0]["reimbursable"] is False
    mixed = _answer(_claim([refused, clean]))
    assert mixed["claim"] == "includes_reimbursable_payments"
    assert mixed["cdrs_reason_codes"] == []
    assert [p["reimbursable"] for p in mixed["payments"]] == [False, True]
    assert mixed["payments"][0]["cdrs_reason_codes"] == ["ii", "x"]
    assert _answer(_claim([_payment("2024-10-06")]))["claim"] == "no_payment_in_scope"
    assert _answer(_claim([refused, _payment("2024-10-06")]))["claim"] == "rejected"
    assert _answer(_claim([clean, _payment("2024-10-06")]))["claim"] == "includes_reimbursable_payments"


def test_each_failure_gives_the_code_the_readme_names() -> None:
    """One payment failing one test at a time: the test it names and the code it gives,
    and no code for the failures the standard names none for."""
    cases = [
        ({"through_faster_payments": False}, "not_through_faster_payments", ["iii"]),
        ({"executed_in_the_uk": False}, "not_executed_in_the_uk", ["iv"]),
        ({"authorised_by_the_payer": False}, "not_authorised_by_the_payer", ["vii"]),
        ({"app_scam": False}, "not_an_app_scam", ["vii"]),
        ({"sending_account": _account("sending", held_by_the_payer=False)}, "sending_account_not_held_by_the_payer", []),
        ({"sending_account": _account("sending", held_in_the_uk=False)}, "sending_account_not_held_in_the_uk", ["iv"]),
        ({"sending_account": _account("sending", provided_to_a_service_user=False)}, "sending_account_not_provided_to_a_service_user", []),
        ({"sending_account": _account("sending", provided_by="credit_union")}, "sending_account_provided_by_an_excluded_firm", []),
        ({"receiving_account": _account("receiving", controlled_by_the_payer=True)}, "receiving_account_controlled_by_the_payer", ["vii"]),
        ({"receiving_account": _account("receiving", held_in_the_uk=False)}, "receiving_account_not_held_in_the_uk", ["iv"]),
        ({"receiving_account": _account("receiving", provided_to_a_service_user=False)}, "receiving_account_not_provided_to_a_service_user", []),
        ({"receiving_account": _account("receiving", provided_by="municipal_bank")}, "receiving_account_provided_by_an_excluded_firm", []),
    ]
    for change, test, codes in cases:
        answer = _answer(_claim([_payment(**change)]))
        assert answer["payments"][0]["outside_scope_because"] == [test], test
        assert answer["payments"][0]["cdrs_reason_codes"] == codes, test
        assert answer["cdrs_reason_codes"] == codes, test
    # Not a Consumer is code vi.
    answer = _answer({"payer": {"individual": False}, "payments": [_payment()]})
    assert answer["payments"][0]["outside_scope_because"] == ["payer_not_a_consumer"]
    assert answer["cdrs_reason_codes"] == ["vi"]
    # Each ground, one at a time.
    for ground, code in (
        ("consumer_standard_of_caution", "viii"),
        ("party_to_the_fraud", "x"),
        ("claiming_dishonestly", "x"),
        ("private_civil_dispute", "v"),
        ("unlawful_purpose", "ii"),
        ("reported_late", "ix"),
    ):
        answer = _answer(_claim([_payment(grounds_for_refusal=[ground])]))
        assert answer["payments"][0]["cdrs_reason_codes"] == [code], ground
        assert answer["claim"] == "rejected"


# ---------------------------------------------------------------------------
# The start agrees with app_scam_reimbursement.
# ---------------------------------------------------------------------------

_START_CHECK = """
import { readFileSync } from 'node:fs';
import { run } from %(path)s;
const days = JSON.parse(readFileSync(0, 'utf8'));
const claim = day => ({
  reported_on: day,
  payments: [{
    made_on: day, amount_pence: 10000, receiving_firm: 'Firm A',
    gross_negligence_shown: false, victim_party_to_fraud: false, claiming_dishonestly: false,
    private_civil_dispute: false, unlawful_purpose: false,
    vulnerable_when_made: false, vulnerability_material_impact: false,
    vulnerability_affected_ability: false,
  }],
  excess_chosen_pence: 0, maximum_reimbursement_pence: 8500000, maximum_excess_pence: 10000,
});
process.stdout.write(JSON.stringify(days.map(day =>
  run(claim(day)).payments[0].grounds_for_refusal.includes('before_7_october_2024'))));
"""


def test_the_start_date_agrees_with_app_scam_reimbursement() -> None:
    """For 600 random days, this rule says a payment is made before 7 October 2024
    exactly when app_scam_reimbursement gives it the ground before_7_october_2024, for
    a one-payment claim reported the same day."""
    rng = random.Random(2031)
    days = [_random_day(rng) for _ in range(600)]
    days += ["2024-10-05", "2024-10-06", "2024-10-07", "2024-10-08", "2000-01-01", "2199-12-31"]
    path = json.dumps((REIMBURSEMENT_DIR / "run_model.mjs").as_uri())
    theirs = json.loads(
        _node(["--input-type=module", "-e", _START_CHECK % {"path": path}], json.dumps(days))
    )
    ours = _answers([_claim([_payment(day)]) for day in days])
    assert any(theirs) and not all(theirs)
    for day, before, entry in zip(days, theirs, ours, strict=True):
        shown = "made_before_7_october_2024" in entry["answer"]["payments"][0]["outside_scope_because"]
        assert shown == before == (date.fromisoformat(day) < START), day


# ---------------------------------------------------------------------------
# What the wrapper refuses.
# ---------------------------------------------------------------------------


def _with(claim: dict[str, object], path: list[object], value: object) -> dict[str, object]:
    """A copy of the claim with the value at the path set, or removed if it is the
    marker MISSING."""
    changed = copy.deepcopy(claim)
    node = changed
    for step in path[:-1]:
        node = node[step]
    if value is MISSING:
        del node[path[-1]]
    else:
        node[path[-1]] = value
    return changed


MISSING = object()


def _spoilt() -> list[tuple[str, dict[str, object], str]]:
    """The claims the wrapper must refuse, each with a name and what its message says."""
    good = _claim([_payment(), _payment("2025-03-01")])
    cases: list[tuple[str, dict[str, object], str]] = []

    def add(name: str, claim: dict[str, object], says: str) -> None:
        cases.append((name, claim, says))

    for day in ("2025-02-30", "2025-13-01", "25-01-01", "2025-1-5", 20250105, "2025-01-05T00:00:00Z", "2023-02-29", "2100-02-29", None, ""):
        add(f"date {day!r}", _with(good, ["payments", 1, "made_on"], day), "made_on")
    for number in (-1, 1.5, "5", True, None, LARGEST + 1, 1e300):
        add(f"persons {number!r}", {**good, "payer": {"individual": False, "enterprise": {"persons_employed": number, "annual_turnover_euro_cents": 1, "annual_balance_sheet_euro_cents": 1}}}, "persons_employed")
        add(f"turnover {number!r}", {**good, "payer": {"individual": False, "enterprise": {"persons_employed": 1, "annual_turnover_euro_cents": number, "annual_balance_sheet_euro_cents": 1}}}, "annual_turnover_euro_cents")
        add(f"balance sheet {number!r}", {**good, "payer": {"individual": False, "enterprise": {"persons_employed": 1, "annual_turnover_euro_cents": 1, "annual_balance_sheet_euro_cents": number}}}, "annual_balance_sheet_euro_cents")
        add(f"income {number!r}", {**good, "payer": {"individual": False, "charity": {"annual_income_pence": number}}}, "annual_income_pence")
    for value in ("yes", 1, 0, None, "true"):
        add(f"individual {value!r}", _with(good, ["payer", "individual"], value), "individual")
        add(f"fps {value!r}", _with(good, ["payments", 0, "through_faster_payments"], value), "through_faster_payments")
        add(f"app_scam {value!r}", _with(good, ["payments", 0, "app_scam"], value), "app_scam")
        add(f"held {value!r}", _with(good, ["payments", 0, "sending_account", "held_by_the_payer"], value), "held_by_the_payer")
        add(f"controlled {value!r}", _with(good, ["payments", 0, "receiving_account", "controlled_by_the_payer"], value), "controlled_by_the_payer")
    for value in ("bank", "", None, 3, "Credit_Union"):
        add(f"provider {value!r}", _with(good, ["payments", 0, "sending_account", "provided_by"], value), "provided_by")
        add(f"receiving provider {value!r}", _with(good, ["payments", 0, "receiving_account", "provided_by"], value), "provided_by")
    # Unknown keys at each level.
    add("unknown key in the claim", {**good, "extra": 1}, "extra")
    add("unknown key in the payer", _with(good, ["payer", "extra"], 1), "extra")
    add("unknown key in the enterprise", {**good, "payer": {"individual": False, "enterprise": {"persons_employed": 1, "annual_turnover_euro_cents": 1, "annual_balance_sheet_euro_cents": 1, "extra": 1}}}, "extra")
    add("unknown key in the charity", {**good, "payer": {"individual": False, "charity": {"annual_income_pence": 1, "extra": 1}}}, "extra")
    add("unknown key in a payment", _with(good, ["payments", 1, "extra"], 1), "extra")
    add("unknown key in the sending account", _with(good, ["payments", 0, "sending_account", "extra"], 1), "extra")
    add("unknown key in the receiving account", _with(good, ["payments", 0, "receiving_account", "extra"], 1), "extra")
    # Missing keys at each level.
    add("no payer", {"payments": good["payments"]}, "payer")
    add("no payments", {"payer": good["payer"]}, "payments")
    add("no individual", _with(good, ["payer", "individual"], MISSING), "individual")
    for key in ("persons_employed", "annual_turnover_euro_cents", "annual_balance_sheet_euro_cents"):
        enterprise = {"persons_employed": 1, "annual_turnover_euro_cents": 1, "annual_balance_sheet_euro_cents": 1}
        del enterprise[key]
        add(f"no {key}", {**good, "payer": {"individual": False, "enterprise": enterprise}}, key)
    add("no annual_income_pence", {**good, "payer": {"individual": False, "charity": {}}}, "annual_income_pence")
    for key in ("made_on", "through_faster_payments", "executed_in_the_uk", "authorised_by_the_payer", "app_scam", "sending_account", "receiving_account"):
        add(f"no {key}", _with(good, ["payments", 1, key], MISSING), key)
    for key in ("held_by_the_payer", "held_in_the_uk", "provided_to_a_service_user", "provided_by"):
        add(f"no sending {key}", _with(good, ["payments", 0, "sending_account", key], MISSING), key)
    for key in ("controlled_by_the_payer", "held_in_the_uk", "provided_to_a_service_user", "provided_by"):
        add(f"no receiving {key}", _with(good, ["payments", 0, "receiving_account", key], MISSING), key)
    # Things that are not objects or lists.
    for value in (None, [], "x", 3):
        add(f"payer {value!r}", {**good, "payer": value}, "payer")
        add(f"payments {value!r}" if value != [] else "empty payments", {**good, "payments": value}, "payments")
        add(f"a payment {value!r}", _with(good, ["payments", 0], value), "payment")
        add(f"sending account {value!r}", _with(good, ["payments", 0, "sending_account"], value), "account")
    add("payments is an object", {**good, "payments": {"0": good["payments"][0]}}, "payments")
    add("more than 1000 payments", {**good, "payments": [_payment() for _ in range(MOST_PAYMENTS + 1)]}, "no more than 1000")
    add("enterprise is a number", _with(good, ["payer", "enterprise"], 3), "enterprise")
    add("charity is a list", _with(good, ["payer", "charity"], []), "charity")
    # Grounds.
    add("unknown ground", _with(good, ["payments", 0, "grounds_for_refusal"], ["bad_luck"]), "bad_luck")
    add("ground not a string", _with(good, ["payments", 0, "grounds_for_refusal"], [3]), "grounds_for_refusal")
    add("grounds not a list", _with(good, ["payments", 0, "grounds_for_refusal"], "reported_late"), "must be a list")
    add("grounds null", _with(good, ["payments", 0, "grounds_for_refusal"], None), "must be a list")
    add("a ground twice", _with(good, ["payments", 0, "grounds_for_refusal"], ["reported_late", "reported_late"]), "twice")
    add("before the start as a ground", _with(good, ["payments", 0, "grounds_for_refusal"], ["before_7_october_2024"]), "before_7_october_2024")
    # Grounds on a payment not in scope.
    outside = _claim([_payment("2024-10-06", grounds_for_refusal=[])])
    add("grounds on a payment made before the start", outside, "not in scope")
    add("grounds when the payer is not a Consumer", {"payer": {"individual": False}, "payments": [_payment(grounds_for_refusal=[])]}, "not in scope")
    mixed = _claim([_payment(grounds_for_refusal=[]), _payment("2024-10-06", grounds_for_refusal=["reported_late"])])
    add("grounds on one payment in scope and one outside", mixed, "payments[1]")
    # Grounds for some payments in scope but not all.
    add("grounds for some payments in scope but not all", _claim([_payment(grounds_for_refusal=[]), _payment()]), "every payment in scope")
    add("grounds for the last of two", _claim([_payment(), _payment(grounds_for_refusal=["reported_late"])]), "every payment in scope")
    return cases


def test_the_wrapper_refuses_what_it_cannot_answer() -> None:
    """A claim the wrapper cannot answer is refused with plain words, never guessed at.

    One node call takes the valid claim and then claims spoilt in each of the ways
    named in the contract: bad dates, bad numbers, bad yes-or-no facts, unknown keys and
    missing keys at each level, an empty list or one over 1000 payments, grounds that
    are unknown, repeated, before_7_october_2024, or given for a payment not in scope,
    and grounds given for some payments in scope and not others. Each refusal must say
    what is wrong.
    """
    cases = _spoilt()
    assert len(cases) > 100
    entries = _answers([_claim([_payment(), _payment("2025-03-01")])] + [claim for _, claim, _ in cases])
    assert "answer" in entries[0]
    for (name, _, says), entry in zip(cases, entries[1:], strict=True):
        assert set(entry) == {"refused"}, name
        assert says in entry["refused"], (name, entry["refused"])


def test_a_ground_is_refused_in_plain_words() -> None:
    """The four refusals about grounds name the cause in full."""
    messages = {
        "before": _answers([_claim([_payment(grounds_for_refusal=["before_7_october_2024"])])])[0]["refused"],
        "outside": _answers([_claim([_payment("2024-10-06", grounds_for_refusal=[])])])[0]["refused"],
        "partial": _answers([_claim([_payment(grounds_for_refusal=[]), _payment()])])[0]["refused"],
        "twice": _answers([_claim([_payment(grounds_for_refusal=["reported_late", "reported_late"])])])[0]["refused"],
    }
    assert "made on or after 7 October 2024" in messages["before"]
    assert "app_scam_reimbursement" in messages["before"]
    assert "only the payments in scope" in messages["outside"]
    assert "for every payment in scope or for none" in messages["partial"]
    assert "twice" in messages["twice"]


_GAP = """
import { run } from %(path)s;
const outcome = claim => { try { return {answer: run(claim)}; } catch (e) { return {refused: e instanceof RangeError ? e.message : 'other: ' + e}; } };
const payment = %(payment)s;
const gapped = [payment, , payment];
const list = [payment]; list[3] = payment;
process.stdout.write(JSON.stringify([
  outcome({payer: {individual: true}, payments: gapped}),
  outcome({payer: {individual: true}, payments: list}),
  outcome({payer: {individual: true}, payments: Array.from({length: 1001}, () => payment)}),
  outcome({payer: {individual: true}, payments: Array.from({length: 1000}, () => payment)}).answer.claim,
]));
"""


def test_a_list_with_a_gap_is_refused() -> None:
    """A payments list with an empty slot in it is a RangeError, not skipped. A list of
    exactly 1000 payments is answered and one of 1001 is refused."""
    path = json.dumps((MODEL_DIR / "run_model.mjs").as_uri())
    code = _GAP % {"path": path, "payment": json.dumps(_payment())}
    gapped, spaced, too_many, thousand = json.loads(_node(["--input-type=module", "-e", code], ""))
    for entry in (gapped, spaced):
        assert set(entry) == {"refused"}
        assert not entry["refused"].startswith("other")
    assert "no more than 1000" in too_many["refused"]
    assert thousand == "in_scope"


def test_the_listing_reads_the_examples() -> None:
    """``node run_model.mjs examples.json`` gives one line for each worked case: the
    outcome of the claim, its codes and the case's name."""
    doc = json.loads(EXAMPLES.read_text())
    lines = _node([str(MODEL_DIR / "run_model.mjs"), str(EXAMPLES)], "").splitlines()
    assert len(lines) == len(doc["cases"])
    for line, case in zip(lines, doc["cases"], strict=True):
        assert line.endswith("\t" + case["name"])
