"""The CHAPS scam reimbursement model, reworked around each payment.

The rule works out, for one CHAPS scam claim, which of the payments are reimbursable
and what each side owes. The model is ``MODEL.bend``, a layer over the Faster Payments
model beside it, run here through the ES module ``bend`` emits from it,
``chaps_scam_reimbursement.mjs``, and the wrapper ``run_model.mjs``. There is no second
program of ours to compare it with, so this pins the module and the model beneath it
to their sources, checks it against the hand-worked cases in ``examples.json``, works the whole of every answer out again in Python from the plain
arithmetic of the contract, checks the properties the proofs establish straight off the
answers, and sets the answers beside the Faster Payments rule on the same claims.
"""

from __future__ import annotations

import hashlib
import json
import os
import random
import shutil
import subprocess
from calendar import monthrange
from datetime import date, timedelta
from fractions import Fraction
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent

# The figures the CHAPS rules have set, in force from 7 October 2024.
MAXIMUM_ON_FILE = 8_500_000
MAXIMUM_EXCESS_ON_FILE = 10_000
FIGURES_FROM = date(2024, 10, 7)
# No single payment in the random claims is larger than this, so no random claim comes
# anywhere near the size at which the module may refuse to answer.
SENT_CAP = 30_000_000
# The largest whole number the built module holds exactly: 2^48 - 1.
LARGEST = 2**48 - 1

# The grounds for refusing one payment, in the fixed order the contract gives.
_GROUND_NAMES = (
    "consumer_standard_of_caution",
    "party_to_the_fraud",
    "claiming_dishonestly",
    "private_civil_dispute",
    "unlawful_purpose",
    "reported_late",
    "before_7_october_2024",
)
# The five yes-or-no findings that can refuse a payment outright.
_REFUSAL_FINDINGS = (
    "gross_negligence_shown",
    "victim_party_to_fraud",
    "claiming_dishonestly",
    "private_civil_dispute",
    "unlawful_purpose",
)
# The three vulnerability facts, in every combination the wrapper allows: the second and
# third may only be true when the first is.
_VULNERABILITY_COMBOS = (
    (False, False, False),
    (True, False, False),
    (True, True, False),
    (True, False, True),
    (True, True, True),
)
_FIRM_LABELS = ("Firm A", "Firm B", "Firm C", "Firm D", "Firm E")
_SPECIAL_DAYS = ("2024-10-06", "2024-10-07", "2024-10-08", "2028-02-29")
_FIRST_DAY = date(2024, 9, 1)
_LAST_DAY = date(2028, 2, 29)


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


def test_module_matches_the_committed_bend_source() -> None:
    """The sources and the built module must be the three files the hash record names.

    This model is a layer over the Faster Payments model, so the hash record covers that
    source too: it catches any of the three changed without the others. It does not
    rebuild the module: the library's check (``check.py``) does that, and compares the
    result byte for byte.
    """
    recorded: dict[str, str] = {}
    for line in (
        (MODEL_DIR / "chaps_scam_reimbursement.mjs.sha256").read_text().splitlines()
    ):
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in (
        "MODEL.bend",
        "chaps_scam_reimbursement.mjs",
        "../app_scam_reimbursement/MODEL.bend",
    ):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from chaps_scam_reimbursement.mjs.sha256: "
            "run rules/chaps_scam_reimbursement/build.sh"
        )


def _thirteen_months_on(day: date) -> date:
    """The last day for reporting: the same day 13 calendar months on, or the last day
    of that month when it has no such day."""
    months = day.month - 1 + 13
    year = day.year + months // 12
    month = months % 12 + 1
    return date(year, month, min(day.day, monthrange(year, month)[1]))


def _figures(claim: dict[str, object]) -> tuple[int, int]:
    """The maximum and the maximum excess a claim is worked with: the figure given, or
    else the figure on file. Only a claim reported on or after 7 October 2024 may leave
    one out."""
    maximum = claim.get("maximum_reimbursement_pence")
    maximum_excess = claim.get("maximum_excess_pence")
    if maximum is None or maximum_excess is None:
        assert date.fromisoformat(str(claim["reported_on"])) >= FIGURES_FROM
    return (
        MAXIMUM_ON_FILE if maximum is None else int(maximum),
        MAXIMUM_EXCESS_ON_FILE if maximum_excess is None else int(maximum_excess),
    )


def _used(claim: dict[str, object], name: str, pence: int) -> dict[str, object]:
    """What the answer says of one figure: the pence, whether it was given or on file,
    and for one on file the day the figures on file begin."""
    if claim.get(name) is not None:
        return {"pence": pence, "source": "given"}
    return {"pence": pence, "source": "on_file", "period_from": "2024-10-07"}


def _beside(actual: int, ruled: int) -> dict[str, object]:
    """A figure the firm used, beside the figure the rules give."""
    return {
        "agrees": actual == ruled,
        "more_pence": max(actual - ruled, 0),
        "less_pence": max(ruled - actual, 0),
    }


# What a line about a claim says where the victim has been paid less than required,
# written out again here. The CHAPS rules give no figure to set the claim beside.
_SHORT_LINE = {
    "agrees": False,
    "status": "not_yet_payable",
    "reason": (
        "The victim has been paid less than the rules require, so the contribution "
        "is not yet payable (rule 5.1). The CHAPS rules give no figure for a victim "
        "paid in part."
    ),
}


def _by_hand(claim: dict[str, object]) -> dict[str, object]:
    """The contract's plain arithmetic for one claim, worked out again in Python.

    Every answer key, in the contract's order, including the two optional comparisons
    when the matching input was given, the object about the earlier linked claims on
    a linked claim, and the object about money recovered when that was given.
    """
    payments = claim["payments"]
    assert isinstance(payments, list)
    reported = date.fromisoformat(str(claim["reported_on"]))
    in_time = reported <= _thirteen_months_on(
        max(date.fromisoformat(str(p["made_on"])) for p in payments)
    )
    lifted = any(
        p["vulnerable_when_made"] and p["vulnerability_material_impact"]
        for p in payments
    )
    barred = any(
        p["vulnerable_when_made"] and p["vulnerability_affected_ability"]
        for p in payments
    )
    grounds = [
        [
            name
            for name, holds in zip(
                _GROUND_NAMES,
                (
                    # Under the CHAPS rule the exception refuses a payment wherever it
                    # is not lifted from the claim, whether or not the victim was
                    # vulnerable when that payment was made.
                    p["gross_negligence_shown"] and not lifted,
                    p["victim_party_to_fraud"],
                    p["claiming_dishonestly"],
                    p["private_civil_dispute"],
                    p["unlawful_purpose"],
                    not in_time,
                    date.fromisoformat(str(p["made_on"])) < date(2024, 10, 7),
                ),
            )
            if holds
        ]
        for p in payments
    ]
    firms: list[str] = []
    for p in payments:
        if p["receiving_firm"] not in firms:
            firms.append(str(p["receiving_firm"]))
    sent = [
        sum(
            int(p["amount_pence"])
            for p, refused in zip(payments, grounds)
            if not refused and p["receiving_firm"] == firm
        )
        for firm in firms
    ]
    claimed = sum(int(p["amount_pence"]) for p in payments)
    value = sum(sent)
    maximum, maximum_excess = _figures(claim)
    chosen = int(claim["excess_chosen_pence"])
    capped = min(value, maximum)
    linked = "earlier_linked_claims" in claim
    if linked:
        earlier = claim["earlier_linked_claims"]
        assert isinstance(earlier, dict)
        # What the earlier linked claims paid and took. Nothing more than that is left
        # of the maximum, no excess is taken again, and each firm owes half of what
        # this claim pays, to the penny.
        paid_before = int(earlier["required_reimbursement_pence"])
        taken_before = int(earlier["excess_taken_pence"])
        left = max(maximum - (paid_before + taken_before), 0)
        excess_allowed = 0
        required = min(value, left)
        owes = (
            [(required * s) // (2 * value) for s in sent] if value else [0] * len(sent)
        )
        owe_total = sum(owes)
        above_maximum = max(value - left, 0)
        taken = 0
    else:
        excess_allowed = 0 if barred else min(chosen, maximum_excess)
        shared = max(capped - (0 if barred else maximum_excess), 0)
        owes = [(shared * s) // (2 * value) for s in sent] if value else [0] * len(sent)
        owe_total = sum(owes)
        required = max(capped - excess_allowed, 0)
        above_maximum = max(value - maximum, 0)
        taken = min(excess_allowed, capped)
    answer: dict[str, object] = {
        "figures_used": {
            "maximum_reimbursement": _used(claim, "maximum_reimbursement_pence", maximum),
            "maximum_excess": _used(claim, "maximum_excess_pence", maximum_excess),
        },
        "claim_reported_in_time": in_time,
        "caution_exception_lifted": lifted,
        "excess_barred": barred,
        "payments": [
            {"reimbursable": not refused, "grounds_for_refusal": refused}
            for refused in grounds
        ],
        "claimed_pence": claimed,
        "not_reimbursable_pence": claimed - value,
        "reimbursable_pence": value,
        "required_reimbursement_pence": required,
        "excess_allowed_pence": excess_allowed,
        "excess_not_allowed_pence": chosen - excess_allowed,
        "excess_above_the_maximum_excess": (
            (not barred)
            and "earlier_linked_claims" not in claim
            and chosen > maximum_excess
        ),
        "excess_entered_where_none_is_allowed": barred and chosen > 0,
        "excess_entered_on_a_linked_claim": linked and chosen > 0,
        "excess_taken_pence": taken,
        "above_maximum_pence": above_maximum,
        "receiving_firms": [
            {"receiving_firm": firm, "reimbursable_sent_pence": s, "owes_pence": o}
            for firm, s, o in zip(firms, sent, owes)
        ],
        "receiving_firms_owe_total_pence": owe_total,
        "sending_firm_bears_pence": required - owe_total,
    }
    if linked:
        answer["linked_claims"] = {
            "maximum_left_pence": left,
            "reimbursed_across_linked_claims_pence": paid_before + required,
            "excess_across_linked_claims_pence": taken_before,
            "earlier_claims_above_the_maximum": (paid_before + taken_before) > maximum,
            "earlier_excess_above_the_maximum_excess": taken_before > maximum_excess,
        }
    if "recovered_funds" in claim:
        recovered = claim["recovered_funds"]
        assert isinstance(recovered, dict)
        amount = int(recovered["amount_pence"])
        if str(recovered["when"]) == "after_the_victim_and_the_contribution_were_paid":
            # Rule 6.3 gives the receiving firm its contribution back, the sending firm
            # the rest of what it paid the victim, and the victim what is left. Where
            # less than the required reimbursement was recovered the rule does not say
            # how the money is divided, and _by_hand is only asked about claims the
            # runner answers.
            to_receiving = owe_total
            to_sending = required - owe_total
            to_victim = amount - required
        else:
            to_victim, to_sending, to_receiving = amount, 0, 0
        answer["recovered_funds"] = {
            "to_victim_pence": to_victim,
            "to_sending_firm_pence": to_sending,
            "to_receiving_firm_pence": to_receiving,
        }
    if "paid_to_victim_pence" in claim:
        answer["paid_to_victim"] = _beside(int(claim["paid_to_victim_pence"]), required)
    if "claimed_from_receiving_firms_pence" in claim:
        firm_claims = {
            str(c["receiving_firm"]): int(c["claimed_pence"])
            for c in claim["claimed_from_receiving_firms_pence"]
        }
        paid = claim.get("paid_to_victim_pence")
        short = paid is not None and int(paid) < required
        answer["claimed_from_receiving_firms"] = [
            {
                "receiving_firm": firm,
                **(_SHORT_LINE if short else _beside(firm_claims[firm], o)),
            }
            for firm, o in zip(firms, owes)
        ]
    return answer


_CLAIM_KEYS = (
    "reported_on",
    "payments",
    "excess_chosen_pence",
    "maximum_reimbursement_pence",
    "maximum_excess_pence",
    "paid_to_victim_pence",
    "claimed_from_receiving_firms_pence",
    "earlier_linked_claims",
    "recovered_funds",
)


def test_worked_examples_give_the_hand_worked_answers() -> None:
    """The hand-worked cases in examples.json, all run through the wrapper at once.

    Each case's input is the defaults with the case's own facts over them, the payment
    defaults written out on every payment, and only the claim keys kept; every key
    the case says to expect must come back with the answer worked out by hand.
    """
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    skip = ("name", "source", "working", "expect")

    def expanded(case: dict[str, object]) -> dict[str, object]:
        claim = {
            **doc["defaults"],
            **{k: v for k, v in case.items() if k not in skip},
        }
        claim = {k: v for k, v in claim.items() if k in _CLAIM_KEYS}
        claim["payments"] = [
            {**doc["defaults"]["payment_defaults"], **payment}
            for payment in claim["payments"]
        ]
        return claim

    cases = [expanded(case) for case in doc["cases"]]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(cases)))
    for case, entry in zip(doc["cases"], answers, strict=True):
        assert "answer" in entry, case["name"]
        for key, value in case["expect"].items():
            assert entry["answer"][key] == value, (case["name"], key)
    names = [case["name"] for case in doc["cases"]]
    assert len(set(names)) == len(names)
    assert len(names) >= 20


def _share(rng: random.Random, total: int, parts: int) -> list[int]:
    """Split a total at random among the payments, none above SENT_CAP."""
    if total == 0:
        return [0] * parts
    cuts = sorted(rng.randrange(0, total + 1) for _ in range(parts - 1))
    amounts = [b - a for a, b in zip([0, *cuts], [*cuts, total])]
    for i, amount in enumerate(amounts):
        if amount > SENT_CAP:
            spill = amount - SENT_CAP
            amounts[i] = SENT_CAP
            while spill:
                j = rng.randrange(parts)
                if j != i and amounts[j] < SENT_CAP:
                    give = min(SENT_CAP - amounts[j], spill)
                    amounts[j] += give
                    spill -= give
    return amounts


def _mixed(rng: random.Random, payments: int) -> list[bool]:
    """A finding true on some payments and false on the others, or false throughout."""
    if payments == 1 or rng.random() < 0.15:
        return [False] * payments
    trues = rng.randrange(1, payments)
    pattern = [False] * payments
    for i in rng.sample(range(payments), trues):
        pattern[i] = True
    return pattern


def _random_day(rng: random.Random) -> str:
    """A day the random claims are made on: some named days, some month ends, the rest
    anywhere in the range."""
    span = (_LAST_DAY - _FIRST_DAY).days
    roll = rng.random()
    if roll < 0.08:
        return rng.choice(_SPECIAL_DAYS)
    if roll < 0.2:
        any_day = _FIRST_DAY + timedelta(days=rng.randrange(span + 1))
        return date(
            any_day.year, any_day.month, monthrange(any_day.year, any_day.month)[1]
        ).isoformat()
    return (_FIRST_DAY + timedelta(days=rng.randrange(span + 1))).isoformat()


def _near(rng: random.Random, figure: int) -> int:
    """The right figure, or one a little off either way, but never below nought,
    which the wrapper refuses."""
    return max(
        0, figure + rng.choice((0, 0, rng.randrange(1, 101), -rng.randrange(1, 101)))
    )


def _random_claim(rng: random.Random, payments_at_least: int = 1) -> dict[str, object]:
    """One made-up claim, covering every edge the contract names (see the docstrings
    of the tests that use it)."""
    count = rng.randrange(payments_at_least, 9)
    firms = rng.sample(_FIRM_LABELS, rng.randrange(1, 6))
    on_file = rng.random() < 0.3
    if on_file:
        maximum, maximum_excess = MAXIMUM_ON_FILE, MAXIMUM_EXCESS_ON_FILE
    else:
        maximum = rng.randrange(0, 9_000_001)
        maximum_excess = rng.randrange(0, 50_001)
    kind = rng.randrange(5)
    if kind == 0:
        chosen = 0
    elif kind == 1:
        chosen = rng.randrange(0, maximum_excess + 1)
    elif kind == 2:
        chosen = maximum_excess
    else:
        chosen = maximum_excess + 1 + rng.randrange(0, 50_001)
    # The value of the claim below the excess, just below, at and just above the maximum,
    # and well above it; or else amounts off the menu, and the value what it is.
    kind = rng.randrange(9)
    if kind == 0:
        total = 0
    elif kind == 1:
        total = rng.randrange(0, max(chosen, 1))
    elif kind == 2:
        total = max(maximum - 1, 0)
    elif kind == 3:
        total = maximum
    elif kind == 4:
        total = maximum + 1
    elif kind == 5 and chosen + 1 < maximum:
        total = rng.randrange(chosen + 1, maximum)
    else:
        total = maximum + 1 + rng.randrange(0, 90_000_000)
    # No payment larger than SENT_CAP, so the total must fit the count of payments.
    total = min(total, count * SENT_CAP)
    if rng.random() < 0.4:
        amounts = _share(rng, total, count)
    else:
        amounts = []
        for _ in range(count):
            kind = rng.randrange(4)
            if kind == 0:
                amounts.append(0)
            elif kind == 1:
                amounts.append(1 + rng.randrange(500))
            elif kind == 2:
                amounts.append(max(0, chosen + rng.randrange(-10, 11)))
            else:
                amounts.append(1 + rng.randrange(SENT_CAP))
    patterns = {name: _mixed(rng, count) for name in _REFUSAL_FINDINGS}
    payments: list[dict[str, object]] = []
    for i, amount in enumerate(amounts):
        vulnerable, impact, affected = rng.choice(_VULNERABILITY_COMBOS)
        payments.append(
            {
                "made_on": _random_day(rng),
                "amount_pence": amount,
                "receiving_firm": rng.choice(firms),
                **{name: patterns[name][i] for name in _REFUSAL_FINDINGS},
                "vulnerable_when_made": vulnerable,
                "vulnerability_material_impact": impact,
                "vulnerability_affected_ability": affected,
            }
        )
    # The one case where the two rules differ must be common: gross negligence shown
    # at a payment made while vulnerable, with no material impact. Over a third of the
    # claims carry it; some claims have no vulnerability at all, and some have the
    # exception lifted from the whole claim.
    scene = rng.random()
    if scene < 0.35:
        payment = rng.choice(payments)
        payment["gross_negligence_shown"] = True
        payment["vulnerable_when_made"] = True
        payment["vulnerability_material_impact"] = False
        payment["vulnerability_affected_ability"] = rng.random() < 0.3
    elif scene < 0.5:
        for payment in payments:
            payment["vulnerable_when_made"] = False
            payment["vulnerability_material_impact"] = False
            payment["vulnerability_affected_ability"] = False
    elif scene < 0.65:
        payment = rng.choice(payments)
        payment["vulnerable_when_made"] = True
        payment["vulnerability_material_impact"] = True
        payment["vulnerability_affected_ability"] = rng.random() < 0.3
    last = max(date.fromisoformat(str(p["made_on"])) for p in payments)
    limit = _thirteen_months_on(last)
    roll = rng.random()
    if roll < 0.25:
        reported = limit
    elif roll < 0.4:
        reported = limit - timedelta(days=1)
    elif roll < 0.55:
        reported = limit + timedelta(days=1)
    else:
        # Otherwise anywhere from the last payment to 16 months on.
        reported = last + timedelta(days=rng.randrange(0, 497))
    claim: dict[str, object] = {
        "reported_on": reported.isoformat(),
        "excess_chosen_pence": chosen,
        "maximum_reimbursement_pence": maximum,
        "maximum_excess_pence": maximum_excess,
        "payments": payments,
    }
    if on_file and reported >= FIGURES_FROM:
        # Where the figures given are the figures on file, a claim reported on or after
        # the day they begin leaves out both, or either, or neither, by the day.
        left_out = reported.toordinal() % 4
        if left_out in (0, 1):
            del claim["maximum_reimbursement_pence"]
        if left_out in (0, 2):
            del claim["maximum_excess_pence"]
    if rng.random() < 0.33:
        worked = _by_hand(claim)
        give_paid = rng.random() < 0.5
        give_claimed = rng.random() < 0.5 or not give_paid
        if give_paid:
            claim["paid_to_victim_pence"] = _near(
                rng, int(worked["required_reimbursement_pence"])
            )
        if give_claimed:
            claim["claimed_from_receiving_firms_pence"] = [
                {
                    "receiving_firm": firm["receiving_firm"],
                    "claimed_pence": _near(rng, int(firm["owes_pence"])),
                }
                for firm in worked["receiving_firms"]
            ]
    if rng.random() < 0.33:
        # A claim linked to earlier claims for the same scam. What was paid and taken
        # before sits well below the maximum, exactly at it, just under it by less than
        # this claim, or above it, and the excess already taken is nought, at the
        # maximum excess, or above it.
        kind = rng.randrange(3)
        if kind == 0:
            taken_before = 0
        elif kind == 1:
            taken_before = maximum_excess
        else:
            taken_before = maximum_excess + 1 + rng.randrange(0, 50_001)
        kind = rng.randrange(4)
        if kind == 0:
            target = rng.randrange(0, max(maximum // 2, 1))
        elif kind == 1:
            target = maximum
        elif kind == 2:
            short = rng.randrange(1, total + 1) if total else 1
            target = maximum - short
        else:
            target = maximum + rng.randrange(1, 10_000_001)
        claim["earlier_linked_claims"] = {
            "required_reimbursement_pence": max(target, taken_before) - taken_before,
            "excess_taken_pence": taken_before,
        }
    if rng.random() < 0.33:
        # Money recovered from the payments. Before the victim was paid: nought, all of
        # it, or round twice what the firms owe in all and round what is required, one
        # penny either side. After the victim and the contribution were paid the rule
        # answers only a claim with one receiving firm and at least the required
        # reimbursement recovered, so the amount runs from that up to the reimbursable
        # total, often exactly it, exactly the total, and one penny above it when that
        # fits.
        worked = _by_hand(claim)
        value_here = int(worked["reimbursable_pence"])
        owed_here = int(worked["receiving_firms_owe_total_pence"])
        needed_here = int(worked["required_reimbursement_pence"])
        when = "before_the_victim_was_paid"
        if (
            rng.random() < 0.5
            and len({str(p["receiving_firm"]) for p in payments}) == 1
        ):
            when = "after_the_victim_and_the_contribution_were_paid"
        if when == "after_the_victim_and_the_contribution_were_paid":
            kind = rng.randrange(4)
            if kind == 0:
                amount = needed_here
            elif kind == 1:
                amount = value_here
            elif kind == 2 and needed_here + 1 <= value_here:
                amount = needed_here + 1
            else:
                amount = rng.randrange(needed_here, value_here + 1)
        else:
            kind = rng.randrange(8)
            if kind == 0:
                amount = 0
            elif kind == 1:
                amount = value_here
            elif kind == 2:
                amount = 2 * owed_here
            elif kind == 3:
                amount = 2 * owed_here - 1
            elif kind == 4:
                amount = 2 * owed_here + 1
            elif kind == 5:
                amount = needed_here
            elif kind == 6:
                amount = needed_here - 1
            else:
                amount = needed_here + 1
        claim["recovered_funds"] = {
            "amount_pence": max(0, min(amount, value_here)),
            "when": when,
        }
        # Paid short, the rule answers only money coming back before the victim was paid
        # that leaves them with no more than they lost. Elsewhere nothing is said here of
        # what was paid: test_money_recovered_while_the_victim_is_paid_short covers it.
        paid = claim.get("paid_to_victim_pence")
        if (
            paid is not None
            and int(paid) < needed_here
            and (
                when != "before_the_victim_was_paid"
                or int(paid) + max(0, min(amount, value_here)) > value_here
            )
        ):
            del claim["paid_to_victim_pence"]
    return claim


def test_answers_match_exact_arithmetic_on_random_claims() -> None:
    """At least 4,000 seeded random claims, all sent in one call, match Python exactly.

    The claims cover one to eight payments over one to five receiving firms with several
    payments to one firm, amounts of nought, small, round the excess and large, days
    before 7 October 2024 and on the named days, reported on the limit, the day either
    side and anywhere up to 16 months on, every finding mixed within a claim, the three
    vulnerability facts in every allowed combination, the figures on file and any
    others, excesses of nought, below, at and above the maximum excess, the firm's own
    figures beside the rules' on a third of the claims, a third of the claims linked to
    earlier claims for the same scam, and a third carrying money recovered.
    """
    rng = random.Random(2024)
    claims = [_random_claim(rng) for _ in range(4_000)]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, entry in zip(claims, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim


def test_what_the_proofs_say_holds_on_random_claims() -> None:
    """What the proofs establish must hold of every answer, checked straight off it.

    The loss splits into what is paid, the excess taken and the part above the maximum;
    the required amount passes neither the maximum nor the loss; the firms owe no more
    than half of what is shared, each within a penny of its exact share; and a refused
    claim leaves every firm owing nought. A linked claim takes no excess and stays
    within what is left of the maximum, and recovered money is shared among the victim,
    the sending firm and the receiving firm as the contract says.
    """
    rng = random.Random(2024)
    claims = [_random_claim(rng) for _ in range(4_000)]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, entry in zip(claims, answers, strict=True):
        answer = entry["answer"]
        maximum, maximum_excess = _figures(claim)
        chosen = int(claim["excess_chosen_pence"])
        required = answer["required_reimbursement_pence"]
        assert (
            answer["claimed_pence"]
            == answer["reimbursable_pence"] + answer["not_reimbursable_pence"]
        )
        assert answer["reimbursable_pence"] == (
            required + answer["excess_taken_pence"] + answer["above_maximum_pence"]
        )
        assert required <= maximum
        assert required <= answer["reimbursable_pence"]
        assert answer["excess_taken_pence"] <= maximum_excess
        if answer["excess_barred"]:
            assert answer["excess_taken_pence"] == 0
        assert (
            answer["excess_allowed_pence"] + answer["excess_not_allowed_pence"]
            == chosen
        )
        if not (
            answer["excess_above_the_maximum_excess"]
            or answer["excess_entered_where_none_is_allowed"]
            or "earlier_linked_claims" in claim
        ):
            assert answer["excess_allowed_pence"] == chosen
        if answer["excess_above_the_maximum_excess"]:
            assert answer["excess_allowed_pence"] == maximum_excess
            assert "earlier_linked_claims" not in claim
        assert (
            sum(f["reimbursable_sent_pence"] for f in answer["receiving_firms"])
            == answer["reimbursable_pence"]
        )
        assert (
            sum(f["owes_pence"] for f in answer["receiving_firms"])
            == answer["receiving_firms_owe_total_pence"]
        )
        assert 2 * answer["receiving_firms_owe_total_pence"] <= required
        assert answer["sending_firm_bears_pence"] >= 0
        assert (
            answer["sending_firm_bears_pence"]
            + answer["receiving_firms_owe_total_pence"]
            == required
        )
        if answer["reimbursable_pence"] > 0:
            if "earlier_linked_claims" in claim:
                # On a linked claim it is the required amount that is shared out.
                shared = required
            else:
                shared = max(
                    min(answer["reimbursable_pence"], maximum)
                    - (0 if answer["excess_barred"] else maximum_excess),
                    0,
                )
            for firm in answer["receiving_firms"]:
                exact = Fraction(
                    shared * firm["reimbursable_sent_pence"],
                    2 * answer["reimbursable_pence"],
                )
                assert firm["owes_pence"] <= exact < firm["owes_pence"] + 1
        for payment in answer["payments"]:
            assert payment["reimbursable"] == (payment["grounds_for_refusal"] == [])
        if not answer["claim_reported_in_time"]:
            for payment in answer["payments"]:
                assert not payment["reimbursable"]
                assert "reported_late" in payment["grounds_for_refusal"]
        if not any(p["reimbursable"] for p in answer["payments"]):
            assert required == 0
            assert answer["excess_taken_pence"] == 0
            assert answer["above_maximum_pence"] == 0
            assert all(f["owes_pence"] == 0 for f in answer["receiving_firms"])
        if "earlier_linked_claims" in claim:
            earlier = claim["earlier_linked_claims"]
            assert isinstance(earlier, dict)
            paid = int(earlier["required_reimbursement_pence"])
            taken = int(earlier["excess_taken_pence"])
            linked = answer["linked_claims"]
            left = linked["maximum_left_pence"]
            assert answer["excess_taken_pence"] == 0
            assert answer["excess_allowed_pence"] == 0
            assert answer["excess_not_allowed_pence"] == chosen
            assert required <= left
            if paid + taken <= maximum:
                assert paid + taken + required <= maximum
                assert paid + taken + required == min(
                    paid + taken + answer["reimbursable_pence"], maximum
                )
                assert linked["earlier_claims_above_the_maximum"] is False
            else:
                assert linked["earlier_claims_above_the_maximum"] is True
                assert required == 0
        if "recovered_funds" in claim:
            given = claim["recovered_funds"]
            assert isinstance(given, dict)
            recovered = int(given["amount_pence"])
            owed = answer["receiving_firms_owe_total_pence"]
            parts = answer["recovered_funds"]
            to_victim = parts["to_victim_pence"]
            to_sending = parts["to_sending_firm_pence"]
            to_receiving = parts["to_receiving_firm_pence"]
            assert to_victim + to_sending + to_receiving == recovered
            assert to_receiving <= owed
            assert to_sending <= required - owed
            if str(given["when"]) == "before_the_victim_was_paid":
                assert (to_victim, to_sending, to_receiving) == (recovered, 0, 0)
            else:
                # After the victim and the contribution were paid, the receiving firm
                # gets its contribution back, the sending firm the rest of what it paid
                # the victim, and the victim what is left.
                assert to_receiving == owed
                assert to_sending == required - owed
                assert to_victim == recovered - required
                assert required + to_victim <= answer["reimbursable_pence"]


def _short_paid_claim(rng: random.Random) -> tuple[dict[str, object], int] | None:
    """One made-up claim on which the victim was paid less than required, with a claim
    on every receiving firm, and what was required; None where nothing was required."""
    claim = _random_claim(rng)
    for key in ("recovered_funds", "paid_to_victim_pence"):
        claim.pop(key, None)
    claim.pop("claimed_from_receiving_firms_pence", None)
    if rng.random() < 0.5:
        payments = claim["payments"]
        assert isinstance(payments, list)
        for payment in payments:
            payment["receiving_firm"] = "Firm A"
    worked = _by_hand(claim)
    required = int(worked["required_reimbursement_pence"])
    if required == 0:
        return None
    paid = rng.choice((0, required - 1, rng.randrange(0, required)))
    claim["paid_to_victim_pence"] = paid
    claimed = []
    for firm in worked["receiving_firms"]:
        owes = int(firm["owes_pence"])
        cap = min(paid // 2, owes)
        claimed.append(
            {
                "receiving_firm": firm["receiving_firm"],
                "claimed_pence": rng.choice(
                    (0, owes, cap, cap + 1, max(cap - 1, 0), rng.randrange(0, required))
                ),
            }
        )
    claim["claimed_from_receiving_firms_pence"] = claimed
    return claim, required


def test_a_claim_on_a_firm_never_agrees_while_the_victim_is_paid_short() -> None:
    """2,000 claims on which the victim was paid less than required: nothing, a penny
    short, or any sum between, with one receiving firm on half of them. No line agrees
    and none carries a figure. The whole answer also matches Python."""
    rng = random.Random(5_1)
    made: list[dict[str, object]] = []
    while len(made) < 2_000:
        one = _short_paid_claim(rng)
        if one is not None:
            made.append(one[0])
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(made)))
    for claim, entry in zip(made, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim
        for line in entry["answer"]["claimed_from_receiving_firms"]:
            assert line["agrees"] is False, claim
            assert line["status"] == "not_yet_payable", claim
            assert set(line) == {"receiving_firm", "agrees", "status", "reason"}


def test_money_recovered_on_a_short_payment_is_refused_by_name() -> None:
    """Each of the two refusals for a victim paid short is a RangeError, and more recovered
    than the claim's payments is still said first. Paid the largest figure that can be
    entered, money recovered before is answered: nothing is added to what was paid unless
    the victim is short."""
    claim = _valid_claim()
    worked = _by_hand(claim)
    required = int(worked["required_reimbursement_pence"])
    value = int(worked["reimbursable_pence"])
    assert required >= 2

    def with_money(paid: int, amount: int, when: str) -> dict[str, object]:
        return {
            **claim,
            "paid_to_victim_pence": paid,
            "recovered_funds": {"amount_pence": amount, "when": when},
        }

    before = "before_the_victim_was_paid"
    after = "after_the_victim_and_the_contribution_were_paid"
    cases = [
        with_money(required - 1, 0, after),
        with_money(required - 1, value, before),
        with_money(required - 1, value + 1, before),
        with_money(required - 1, value + 1, after),
        with_money(LARGEST, 1, before),
    ]
    script = (
        "import { assess } from './run_model.mjs';"
        "import { readFileSync } from 'node:fs';"
        "process.stdout.write(JSON.stringify(JSON.parse(readFileSync(0, 'utf8')).map(input => {"
        "  try { return ['answered', assess(input).recovered_funds.to_victim_pence]; }"
        "  catch (error) { return [error.constructor.name, error.message]; }"
        "})));"
    )
    shared, together, over_before, over_after, largest = json.loads(
        _node(["--input-type=module", "-e", script], json.dumps(cases))
    )
    assert shared[0] == together[0] == over_before[0] == over_after[0] == "RangeError"
    assert shared[1].startswith("money recovered after the victim was paid")
    assert together[1].startswith("recovered_funds.amount_pence and paid_to_victim_pence")
    for refused in (over_before, over_after):
        assert refused[1].startswith("recovered_funds.amount_pence is more than")
    assert largest == ["answered", 1]


def test_money_recovered_while_the_victim_is_paid_short() -> None:
    """2,000 claims on which the victim was paid less than required and money came back.
    Entered as recovered after the victim was paid, none is answered. Entered as before,
    all of it goes to the victim where it and what was paid are no more than the
    reimbursable payments, and nothing is answered past that. The amounts include nought,
    what would make the victim exactly whole, a penny more and the whole claim."""
    rng = random.Random(6_2)
    claims: list[dict[str, object]] = []
    while len(claims) < 2_000:
        one = _short_paid_claim(rng)
        if one is None:
            continue
        claim = one[0]
        value = int(_by_hand(claim)["reimbursable_pence"])
        left = value - int(claim["paid_to_victim_pence"])
        claim["recovered_funds"] = {
            "amount_pence": rng.choice(
                (0, left, min(left + 1, value), value, rng.randrange(0, value + 1))
            ),
            "when": rng.choice(
                (
                    "before_the_victim_was_paid",
                    "after_the_victim_and_the_contribution_were_paid",
                )
            ),
        }
        claims.append(claim)
    entries = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    seen: set[str] = set()
    for claim, entry in zip(claims, entries, strict=True):
        given = claim["recovered_funds"]
        assert isinstance(given, dict)
        amount = int(given["amount_pence"])
        paid = int(claim["paid_to_victim_pence"])
        if given["when"] != "before_the_victim_was_paid":
            assert entry["refused"].startswith(
                "money recovered after the victim was paid is not worked out while "
                "paid_to_victim_pence is less than the rules require"
            ), claim
            seen.add("after")
        elif paid + amount > int(_by_hand(claim)["reimbursable_pence"]):
            assert entry["refused"].startswith(
                "recovered_funds.amount_pence and paid_to_victim_pence together are "
                "more than the reimbursable payments"
            ), claim
            seen.add("past the loss")
        else:
            assert entry == {"answer": _by_hand(claim)}, claim
            assert entry["answer"]["recovered_funds"] == {
                "to_victim_pence": amount,
                "to_sending_firm_pence": 0,
                "to_receiving_firm_pence": 0,
            }, claim
            seen.add("to the victim")
    assert seen == {"after", "past the loss", "to the victim"}


def test_money_recovered_after_payment_matches_exact_arithmetic() -> None:
    """Money recovered after the victim and the contribution were paid.

    On 2,000 claims with one receiving firm, since that is the case the rule answers,
    the amount recovered runs from what the victim was paid up to the whole of the
    reimbursable payments, with the two ends and one penny above the required amount
    among them. The whole answer is compared with the arithmetic worked out again in
    Python, and the three figures with the plain shares: the receiving firm its
    contribution, the sending firm the rest of what it paid the victim, and the victim
    what is left. On 300 claims with one penny recovered short of what the victim was
    paid, the rule does not say how the money is divided, so each is refused.
    """
    rng = random.Random(6_3)
    claims: list[dict[str, object]] = []
    while len(claims) < 2_000:
        claim = _random_claim(rng)
        for key in (
            "recovered_funds",
            "claimed_from_receiving_firms_pence",
            "paid_to_victim_pence",
        ):
            claim.pop(key, None)
        payments = claim["payments"]
        assert isinstance(payments, list)
        for payment in payments:
            payment["receiving_firm"] = "Firm A"
        worked = _by_hand(claim)
        value = int(worked["reimbursable_pence"])
        required = int(worked["required_reimbursement_pence"])
        if rng.random() < 0.5:
            claim["paid_to_victim_pence"] = required + rng.choice((0, 0, 1, 10_000))
        roll = rng.random()
        if roll < 0.25:
            amount = required
        elif roll < 0.5:
            amount = value
        elif roll < 0.75 and required + 1 <= value:
            amount = required + 1
        else:
            amount = rng.randrange(required, value + 1)
        claim["recovered_funds"] = {
            "amount_pence": amount,
            "when": "after_the_victim_and_the_contribution_were_paid",
        }
        claims.append(claim)
    entries = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    assert len(entries) == len(claims)
    to_the_victim = 0
    for claim, entry in zip(claims, entries, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim
        answer = entry["answer"]
        given = claim["recovered_funds"]
        assert isinstance(given, dict)
        recovered = int(given["amount_pence"])
        owed = answer["receiving_firms_owe_total_pence"]
        required = answer["required_reimbursement_pence"]
        parts = answer["recovered_funds"]
        assert parts["to_receiving_firm_pence"] == owed
        assert parts["to_sending_firm_pence"] == required - owed
        assert parts["to_victim_pence"] == recovered - required
        assert sum(parts.values()) == recovered
        to_the_victim += parts["to_victim_pence"] > 0
    # Some of the claims must leave something over for the victim.
    assert to_the_victim > 50
    # One penny short of what the victim was paid: not answered.
    short: list[dict[str, object]] = []
    while len(short) < 300:
        claim = _random_claim(rng)
        for key in (
            "recovered_funds",
            "claimed_from_receiving_firms_pence",
            "paid_to_victim_pence",
        ):
            claim.pop(key, None)
        payments = claim["payments"]
        assert isinstance(payments, list)
        for payment in payments:
            payment["receiving_firm"] = "Firm A"
        required = int(_by_hand(claim)["required_reimbursement_pence"])
        if required < 1:
            continue
        claim["recovered_funds"] = {
            "amount_pence": required - 1,
            "when": "after_the_victim_and_the_contribution_were_paid",
        }
        short.append(claim)
    entries = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(short)))
    for entry in entries:
        assert set(entry) == {"refused"}
        message = entry["refused"]
        assert isinstance(message, str)
        assert message.startswith(
            "money recovered after the victim was paid is worked out only when at "
            "least the required reimbursement has been recovered"
        ), message


def test_beside_the_faster_payments_rule() -> None:
    """The answers of this rule beside the Faster Payments answers on the same claims.

    On 2,000 random claims without recovered money, each run through this runner and
    the Faster Payments runner, the CHAPS rule never pays more: its reimbursable total
    and its required reimbursement are never above the Faster Payments ones. Payment
    by payment, its grounds for refusal are the Faster Payments grounds with the
    consumer standard of caution added exactly on the payments where gross negligence
    is shown at a payment made while vulnerable and the exception is not lifted from
    the claim, which is the one clause the two texts word differently, and the Faster
    Payments answer never has that ground there. Where the exception is lifted, or no
    payment was made while vulnerable, the two whole answers are the same, but for the
    lines about claims on receiving firms where the victim was paid short: there the
    Faster Payments rule can set a claim beside a cap and this rule cannot. Both sides
    of that must be exercised: some claims differ and some agree.
    """
    rng = random.Random(7_3)
    claims: list[dict[str, object]] = []
    while len(claims) < 2_000:
        claim = _random_claim(rng)
        claim.pop("recovered_funds", None)
        claims.append(claim)
    here = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    there = json.loads(
        _node(
            [str(MODEL_DIR.parent / "app_scam_reimbursement" / "run_model.mjs")],
            json.dumps(claims),
        )
    )
    differing = 0
    for claim, own, other in zip(claims, here, there, strict=True):
        assert "answer" in own and "answer" in other, claim
        payments = claim["payments"]
        assert isinstance(payments, list)
        lifted = any(
            p["vulnerable_when_made"] and p["vulnerability_material_impact"]
            for p in payments
        )
        assert (
            own["answer"]["reimbursable_pence"] <= other["answer"]["reimbursable_pence"]
        ), claim
        assert (
            own["answer"]["required_reimbursement_pence"]
            <= other["answer"]["required_reimbursement_pence"]
        ), claim
        for payment, mine, theirs in zip(
            payments,
            own["answer"]["payments"],
            other["answer"]["payments"],
            strict=True,
        ):
            saved = (
                payment["gross_negligence_shown"] and payment["vulnerable_when_made"]
            )
            expected = (
                ["consumer_standard_of_caution", *theirs["grounds_for_refusal"]]
                if saved and not lifted
                else theirs["grounds_for_refusal"]
            )
            assert mine["grounds_for_refusal"] == expected, claim
            if saved and not lifted:
                assert (
                    "consumer_standard_of_caution" not in theirs["grounds_for_refusal"]
                )
        if lifted or not any(p["vulnerable_when_made"] for p in payments):
            mine_all, theirs_all = dict(own["answer"]), dict(other["answer"])
            paid = claim.get("paid_to_victim_pence")
            if paid is not None and paid < mine_all["required_reimbursement_pence"]:
                lines = mine_all.pop("claimed_from_receiving_firms", [])
                others = theirs_all.pop("claimed_from_receiving_firms", [])
                assert [(f["receiving_firm"], f["agrees"]) for f in lines] == [
                    (f["receiving_firm"], f["agrees"]) for f in others
                ], claim
                assert not any("cap_pence" in f for f in lines), claim
            assert mine_all == theirs_all, claim
        if own != other:
            differing += 1
    assert differing >= 100
    assert len(claims) - differing >= 500


def test_linked_claims_stay_within_one_maximum_and_one_excess() -> None:
    """A scam's linked claims share one maximum and one excess between them.

    Each of 300 seeded scams is a first claim followed by one to four linked claims,
    each told what the claim before it paid and took; in about half of them, those where
    the claims before the last have money to pay, the maximum is placed within that
    money, so it is reached part-way through, and every claim of a scam keeps the first
    claim's maximum and maximum excess. No excess is then taken but on the first claim,
    the scam as a whole stays within the one maximum, and what is paid across the linked
    claims is the claims' reimbursable payments together, up to the one maximum, less
    the excess taken on the first claim. That is not always what one claim of the same
    payments would be paid; the Faster Payments README's table of where the two differ
    is checked for this rule separately.
    """
    rng = random.Random(2025)
    scams: list[list[dict[str, object]]] = []
    while len(scams) < 300:
        first = _random_claim(rng)
        first.pop("earlier_linked_claims", None)
        first.pop("recovered_funds", None)
        scam = [first]
        for _ in range(rng.randrange(1, 5)):
            claim = _random_claim(rng)
            claim.pop("recovered_funds", None)
            claim.pop("earlier_linked_claims", None)
            claim["maximum_reimbursement_pence"], claim["maximum_excess_pence"] = _figures(first)
            scam.append(claim)
        # In about half the scams the maximum is placed within what the claims before
        # the last of them can pay, so it is reached part-way through.
        within = sum(int(_by_hand(claim)["reimbursable_pence"]) for claim in scam[:-1])
        if within and rng.random() < 0.5:
            small = rng.randrange(0, within + 1)
            for claim in scam:
                claim["maximum_reimbursement_pence"] = small
        scams.append(scam)
    answers: list[list[dict[str, object]]] = [[] for _ in scams]
    entries = json.loads(
        _node([str(MODEL_DIR / "run_model.mjs")], json.dumps([s[0] for s in scams]))
    )
    for chain, entry in zip(answers, entries, strict=True):
        chain.append(entry["answer"])
    # Each linked claim needs the answer to the claim before it, so the claims are run
    # batch by batch: all the first claims, then all the second claims, and so on.
    for place in range(1, max(len(s) for s in scams)):
        at = [i for i, s in enumerate(scams) if len(s) > place]
        for i in at:
            before = answers[i][place - 1]
            if place == 1:
                paid, taken = (
                    before["required_reimbursement_pence"],
                    before["excess_taken_pence"],
                )
            else:
                linked = before["linked_claims"]
                paid = linked["reimbursed_across_linked_claims_pence"]
                taken = linked["excess_across_linked_claims_pence"]
            scams[i][place]["earlier_linked_claims"] = {
                "required_reimbursement_pence": paid,
                "excess_taken_pence": taken,
            }
        entries = json.loads(
            _node(
                [str(MODEL_DIR / "run_model.mjs")],
                json.dumps([scams[i][place] for i in at]),
            )
        )
        for i, entry in zip(at, entries, strict=True):
            answers[i].append(entry["answer"])
    for scam, chain in zip(scams, answers, strict=True):
        maximum, maximum_excess = _figures(scam[0])
        first = chain[0]
        assert first["excess_taken_pence"] <= maximum_excess
        for later in chain[1:]:
            assert later["excess_taken_pence"] == 0
        across = chain[-1]["linked_claims"]["reimbursed_across_linked_claims_pence"]
        assert across + first["excess_taken_pence"] <= maximum
        whole_scam = sum(a["reimbursable_pence"] for a in chain)
        assert across == min(whole_scam, maximum) - first["excess_taken_pence"]


# Each row of the Faster Payments README's table of linked claims and one claim: the payments as one
# claim, then as a first claim and a linked claim, and what each is paid and what the
# receiving firm owes. Amounts in pence; each payment is (made on, amount, findings).
_VULNERABLE_AFFECTED = {
    "vulnerable_when_made": True,
    "vulnerability_material_impact": True,
    "vulnerability_affected_ability": True,
}
_LINKED_AND_ONE_CLAIM = [
    # (name, excess chosen, first claim's report, its payments, the linked claim's report,
    #  its payments, one claim's (paid, owed), the first claim's (paid, owed), the linked
    #  claim's (paid, owed))
    ("a first claim smaller than the excess", 10_000,
     "2025-03-01", [("2025-02-01", 4_000, {})],
     "2025-03-05", [("2025-02-02", 100_000, {})],
     (94_000, 47_000), (0, 0), (100_000, 50_000)),
    ("a first claim with nothing reimbursable", 10_000,
     "2025-03-01", [("2025-02-01", 50_000, {"private_civil_dispute": True})],
     "2025-03-05", [("2025-02-02", 100_000, {})],
     (90_000, 45_000), (0, 0), (100_000, 50_000)),
    ("no excess, and a first claim smaller than the maximum excess", 0,
     "2025-03-01", [("2025-02-01", 6_000, {})],
     "2025-03-05", [("2025-02-02", 100_000, {})],
     (106_000, 48_000), (6_000, 0), (100_000, 50_000)),
    ("the caution exception lifted by a later payment", 10_000,
     "2025-03-01", [("2025-02-01", 100_000, {"gross_negligence_shown": True})],
     "2025-03-05", [("2025-02-02", 100_000, _VULNERABLE_AFFECTED)],
     (200_000, 100_000), (0, 0), (100_000, 50_000)),
    ("the excess barred by a later payment", 10_000,
     "2025-03-01", [("2025-02-01", 100_000, {})],
     "2025-03-05", [("2025-02-02", 100_000, _VULNERABLE_AFFECTED)],
     (200_000, 100_000), (90_000, 45_000), (100_000, 50_000)),
    ("the excess barred by a later payment, at the maximum", 10_000,
     "2025-03-01", [("2025-02-01", 5_000_000, {})],
     "2025-03-05", [("2025-02-02", 4_000_000, _VULNERABLE_AFFECTED)],
     (8_500_000, 4_250_000), (4_990_000, 2_495_000), (3_500_000, 1_750_000)),
    ("a first claim reported late", 0,
     "2026-03-01", [("2025-01-10", 100_000, {})],
     "2026-03-05", [("2025-12-20", 50_000, {})],
     (150_000, 70_000), (0, 0), (50_000, 25_000)),
]


def _claim(reported: str, payments: list, excess: int) -> dict[str, object]:
    findings = {
        name: False
        for name in (
            "gross_negligence_shown", "victim_party_to_fraud", "claiming_dishonestly",
            "private_civil_dispute", "unlawful_purpose", "vulnerable_when_made",
            "vulnerability_material_impact", "vulnerability_affected_ability",
        )
    }
    return {
        "reported_on": reported,
        "excess_chosen_pence": excess,
        "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
        "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
        "payments": [
            {"made_on": made, "amount_pence": amount, "receiving_firm": "Firm A",
             **findings, **found}
            for made, amount, found in payments
        ],
    }


def _paid_and_owed(answer: dict[str, object]) -> tuple[int, int]:
    return int(answer["required_reimbursement_pence"]), int(answer["receiving_firms_owe_total_pence"])


@pytest.mark.parametrize("row", _LINKED_AND_ONE_CLAIM, ids=[row[0] for row in _LINKED_AND_ONE_CLAIM])
def test_where_linked_claims_and_one_claim_differ(row: tuple) -> None:
    """Each row of the Faster Payments README's table "Linked claims and one claim",
    worked by this rule, which reads linked claims as that rule does and gives the same.

    Linked claims share one maximum and take the excess once, but each is its own claim
    for the time limit, the caution exception, the excess and rule 5.6's deduction. So in
    these cases what they are paid between them differs from what one claim holding all
    the payments would be paid. The figures are that README's; if a reading changes, the
    table and this test change together.
    """
    _, excess, first_on, first, linked_on, later, one, first_figures, linked_figures = row
    whole = _claim(first_on, first + later, excess)
    opening = _claim(first_on, first, excess)
    one_answer, first_answer = (
        entry["answer"]
        for entry in json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps([whole, opening])))
    )
    follow = _claim(linked_on, later, excess)
    follow["earlier_linked_claims"] = {
        "required_reimbursement_pence": first_answer["required_reimbursement_pence"],
        "excess_taken_pence": first_answer["excess_taken_pence"],
    }
    (entry,) = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps([follow])))
    linked_answer = entry["answer"]
    assert _paid_and_owed(one_answer) == one
    assert _paid_and_owed(first_answer) == first_figures
    assert _paid_and_owed(linked_answer) == linked_figures
    assert linked_answer["excess_taken_pence"] == 0
    # They differ: what the victim is paid between the two claims is not what one claim
    # pays, or the receiving firm owes a different sum.
    assert (first_figures[0] + linked_figures[0], first_figures[1] + linked_figures[1]) != one


def _firms_sorted(answer: dict[str, object]) -> dict[str, object]:
    """The answer with the firms sorted by label, for comparing claims listed in
    another order."""
    out = dict(answer)
    out["receiving_firms"] = sorted(
        answer["receiving_firms"], key=lambda f: str(f["receiving_firm"])
    )
    if "claimed_from_receiving_firms" in answer:
        out["claimed_from_receiving_firms"] = sorted(
            answer["claimed_from_receiving_firms"],
            key=lambda f: str(f["receiving_firm"]),
        )
    return out


def test_the_order_of_the_payments_makes_no_difference() -> None:
    """Listing the payments in another order only moves their own rows about.

    For about 300 random claims with at least two payments, the payments are shuffled
    and the answer is the same once its own rows are put back in the original order and
    the firms are sorted by label.
    """
    rng = random.Random(2024)
    claims: list[dict[str, object]] = []
    orders: list[list[int]] = []
    while len(claims) < 300:
        claim = _random_claim(rng, payments_at_least=2)
        order = list(range(len(claim["payments"])))
        rng.shuffle(order)
        claims.append(claim)
        orders.append(order)
    shuffled = [
        {
            **claim,
            "payments": [claim["payments"][i] for i in order],  # type: ignore[index]
        }
        for claim, order in zip(claims, orders)
    ]
    answers = json.loads(
        _node(
            [str(MODEL_DIR / "run_model.mjs")],
            json.dumps([*claims, *shuffled]),
        )
    )
    for claim, order, first, second in zip(
        claims, orders, answers[:300], answers[300:], strict=True
    ):
        expected = _firms_sorted(first["answer"])
        other = _firms_sorted(second["answer"])
        restored: list[object] = [None] * len(order)
        for place, original in enumerate(order):
            restored[original] = other["payments"][place]
        other["payments"] = restored
        assert other == expected, claim


def test_the_labels_of_the_firms_make_no_difference() -> None:
    """Renaming every receiving firm leaves every figure as it was.

    For about 100 random claims, each label is renamed through a one-to-one mapping and
    the answer carries the new labels and the same figures.
    """
    mapping = {label: f"zz-{i}" for i, label in enumerate(_FIRM_LABELS, start=1)}
    rng = random.Random(2024)
    claims = [_random_claim(rng) for _ in range(100)]
    renamed = [
        {
            **claim,
            "payments": [
                {**p, "receiving_firm": mapping[str(p["receiving_firm"])]}
                for p in claim["payments"]  # type: ignore[attr-defined]
            ],
            **(
                {
                    "claimed_from_receiving_firms_pence": [
                        {
                            **c,
                            "receiving_firm": mapping[str(c["receiving_firm"])],
                        }
                        for c in claim["claimed_from_receiving_firms_pence"]
                    ]
                }
                if "claimed_from_receiving_firms_pence" in claim
                else {}
            ),
        }
        for claim in claims
    ]
    answers = json.loads(
        _node(
            [str(MODEL_DIR / "run_model.mjs")],
            json.dumps([*claims, *renamed]),
        )
    )
    for first, second in zip(answers[:100], answers[100:], strict=True):
        expected = dict(first["answer"])
        expected["receiving_firms"] = [
            {**f, "receiving_firm": mapping[str(f["receiving_firm"])]}
            for f in expected["receiving_firms"]
        ]
        if "claimed_from_receiving_firms" in expected:
            expected["claimed_from_receiving_firms"] = [
                {**f, "receiving_firm": mapping[str(f["receiving_firm"])]}
                for f in expected["claimed_from_receiving_firms"]
            ]
        assert second["answer"] == expected


def _clean_claim(made: list[str], reported: str) -> dict[str, object]:
    """A clean claim of 100,000 pence to each of one or more firms, figures on file."""
    return {
        "reported_on": reported,
        "excess_chosen_pence": 0,
        "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
        "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
        "payments": [
            {
                "made_on": day,
                "amount_pence": 100_000,
                "receiving_firm": "Firm A",
                "gross_negligence_shown": False,
                "victim_party_to_fraud": False,
                "claiming_dishonestly": False,
                "private_civil_dispute": False,
                "unlawful_purpose": False,
                "vulnerable_when_made": False,
                "vulnerability_material_impact": False,
                "vulnerability_affected_ability": False,
            }
            for day in made
        ],
    }


# The last payment, the last day for reporting, and the first day too late.
_CALENDAR_CASES = (
    ("2024-12-31", "2026-01-31", "2026-02-01"),
    ("2025-01-30", "2026-02-28", "2026-03-01"),
    ("2025-01-29", "2026-02-28", "2026-03-01"),
    ("2027-01-31", "2028-02-29", "2028-03-01"),
    ("2025-03-15", "2026-04-15", "2026-04-16"),
    ("2024-11-30", "2025-12-30", "2025-12-31"),
    ("2025-12-05", "2027-01-05", "2027-01-06"),
)


def test_the_time_limit_follows_the_calendar() -> None:
    """The 13 calendar months to report run to the same day 13 months on, or the last
    day of that month, and the later of two payments governs."""
    claims: list[dict[str, object]] = []
    expected: list[bool] = []
    for made, in_time, late in _CALENDAR_CASES:
        for reported, answer in ((in_time, True), (late, False)):
            claims.append(_clean_claim([made], reported))
            expected.append(answer)
    for reported, answer in (("2026-07-20", True), ("2026-07-21", False)):
        claims.append(_clean_claim(["2025-01-10", "2025-06-20"], reported))
        expected.append(answer)
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, want, entry in zip(claims, expected, answers, strict=True):
        assert entry["answer"]["claim_reported_in_time"] == want, claim


def _valid_claim() -> dict[str, object]:
    """A clean claim over two firms, for building the spoilt claims from."""
    claim = _clean_claim(["2025-02-03", "2025-02-04"], "2025-03-03")
    claim["payments"][1]["receiving_firm"] = "Firm B"
    return claim


def _without(claim: dict[str, object], key: str) -> dict[str, object]:
    return {k: v for k, v in claim.items() if k != key}


def _first_payment_without(claim: dict[str, object], key: str) -> dict[str, object]:
    payments = [
        {k: v for k, v in payment.items() if not (i == 0 and k == key)}
        for i, payment in enumerate(claim["payments"])
    ]
    return {**claim, "payments": payments}


def _first_payment_changed(
    claim: dict[str, object], change: dict[str, object]
) -> dict[str, object]:
    """The claim with its first payment carrying the one change."""
    payments = list(claim["payments"])
    payments[0] = {**payments[0], **change}
    return {**claim, "payments": payments}


def _spoilt_claims() -> list[dict[str, object]]:
    """The valid claim, then one spoilt in each of the ways the wrapper must refuse."""
    good = _valid_claim()
    bad_dates = (
        "2025-02-30",
        "2025-13-01",
        "25-01-01",
        "2025-1-5",
        20250105,
        "2025-01-05T00:00:00Z",
    )
    cases: list[dict[str, object]] = [good]
    for key in (
        "reported_on",
        "payments",
        "excess_chosen_pence",
    ):
        cases.append(_without(good, key))
    cases.append({**good, "extra_field": 1})
    for key in (
        "excess_chosen_pence",
        "maximum_reimbursement_pence",
        "maximum_excess_pence",
        "paid_to_victim_pence",
    ):
        cases.append({**good, key: LARGEST + 1})
    cases.append({**good, "payments": [good["payments"][0]] * 1001})
    cases.append({**good, "payments": []})
    cases.append({**good, "payments": 7})
    cases.append({**good, "payments": [None]})
    for key in (
        "made_on",
        "amount_pence",
        "receiving_firm",
        "gross_negligence_shown",
        "victim_party_to_fraud",
        "claiming_dishonestly",
        "private_civil_dispute",
        "unlawful_purpose",
        "vulnerable_when_made",
        "vulnerability_material_impact",
        "vulnerability_affected_ability",
    ):
        cases.append(_first_payment_without(good, key))
    cases.append(_first_payment_changed(good, {"extra_field": 1}))
    for key in (
        "excess_chosen_pence",
        "maximum_reimbursement_pence",
        "maximum_excess_pence",
    ):
        for bad in (-1, 1.5, "100"):
            cases.append({**good, key: bad})
    for bad in (-1, 1.5, "100"):
        cases.append(_first_payment_changed(good, {"amount_pence": bad}))
    for bad in ("true", 0):
        cases.append(_first_payment_changed(good, {"gross_negligence_shown": bad}))
    for bad in ("", "  ", 7):
        cases.append(_first_payment_changed(good, {"receiving_firm": bad}))
    for bad in bad_dates:
        cases.append({**good, "reported_on": bad})
        cases.append(_first_payment_changed(good, {"made_on": bad}))
    for key in ("vulnerability_material_impact", "vulnerability_affected_ability"):
        cases.append(_first_payment_changed(good, {key: True}))
    claimed = [
        {"receiving_firm": "Firm A", "claimed_pence": 1},
        {"receiving_firm": "Firm B", "claimed_pence": 2},
    ]
    for bad in (
        claimed[:1],
        [claimed[0], claimed[0]],
        [claimed[0], {"receiving_firm": "Firm Z", "claimed_pence": 3}],
        [{**claimed[0], "extra_field": 1}, claimed[1]],
        7,
    ):
        cases.append({**good, "claimed_from_receiving_firms_pence": bad})
    cases.append({**good, "paid_to_victim_pence": -1})
    # The two optional objects: not objects, a key too many, a key missing, figures
    # below nought and not whole, and money recovered in ways the rule does not answer.
    cases.append({**good, "earlier_linked_claims": 7})
    cases.append(
        {
            **good,
            "earlier_linked_claims": {
                "required_reimbursement_pence": 50_000,
                "excess_taken_pence": 5_000,
                "extra_field": 1,
            },
        }
    )
    cases.append(
        {
            **good,
            "earlier_linked_claims": {"required_reimbursement_pence": 50_000},
        }
    )
    cases.append(
        {
            **good,
            "earlier_linked_claims": {
                "required_reimbursement_pence": -1,
                "excess_taken_pence": 0,
            },
        }
    )
    cases.append(
        {
            **good,
            "earlier_linked_claims": {
                "required_reimbursement_pence": 1.5,
                "excess_taken_pence": 0,
            },
        }
    )
    cases.append({**good, "recovered_funds": 7})
    cases.append(
        {
            **good,
            "recovered_funds": {
                "amount_pence": 100_000,
                "when": "before_the_victim_was_paid",
                "extra_field": 1,
            },
        }
    )
    cases.append({**good, "recovered_funds": {"amount_pence": 100_000}})
    cases.append(
        {
            **good,
            "recovered_funds": {
                "amount_pence": -1,
                "when": "before_the_victim_was_paid",
            },
        }
    )
    cases.append(
        {
            **good,
            "recovered_funds": {
                "amount_pence": 1.5,
                "when": "before_the_victim_was_paid",
            },
        }
    )
    cases.append(
        {
            **good,
            "recovered_funds": {"amount_pence": 100_000, "when": "whenever"},
        }
    )
    # The good claim is reimbursable up to 200,000 pence and has two receiving firms.
    cases.append(
        {
            **good,
            "recovered_funds": {
                "amount_pence": 200_001,
                "when": "before_the_victim_was_paid",
            },
        }
    )
    cases.append(
        {
            **good,
            "recovered_funds": {
                "amount_pence": 100_000,
                "when": "after_the_victim_and_the_contribution_were_paid",
            },
        }
    )
    # The same claim with one receiving firm would pay the victim 200,000 pence, of
    # which the firm owes 95,000: one penny short of that is not divided by the rule.
    single = _valid_claim()
    for payment in single["payments"]:
        payment["receiving_firm"] = "Firm A"
    cases.append(
        {
            **single,
            "recovered_funds": {
                "amount_pence": 199_999,
                "when": "after_the_victim_and_the_contribution_were_paid",
            },
        }
    )
    # A report dated before one of its payments (the second was made on 2025-02-04).
    cases.append({**good, "reported_on": "2025-02-03"})
    return cases


# Runs each claim through ``assess`` and writes the name of what it threw, or "answered".
# The last case is a list with a gap in it, which JSON cannot carry.
_REFUSES = """
import { assess } from './run_model.mjs';
import { readFileSync } from 'node:fs';
const outcome = input => {
  try {
    assess(input);
    return 'answered';
  } catch (error) {
    return error.constructor.name;
  }
};
const cases = JSON.parse(readFileSync(0, 'utf8'));
const good = cases[0];
const gapped = { ...good, payments: [, good.payments[0]] };
// What JSON cannot carry: no claim at all, and numbers that are not numbers of pence.
const odd = [
  null, undefined, [], 7, 'a claim',
  { ...good, excess_chosen_pence: NaN },
  { ...good, excess_chosen_pence: Infinity },
  { ...good, maximum_reimbursement_pence: 2 ** 53 },
  { ...good, excess_chosen_pence: '100' },
  { ...good, earlier_linked_claims: null },
  { ...good, recovered_funds: [] },
  { ...good, payments: {} },
];
process.stdout.write(JSON.stringify([cases.map(outcome), outcome(gapped), odd.map(outcome)]));
"""


def test_the_runner_refuses_what_it_cannot_answer() -> None:
    """A claim the wrapper cannot answer is refused, never guessed at.

    One node call takes a list of the valid claim and one spoilt in each of the ways
    named in the contract; a second checks through ``assess`` that what is thrown for
    three of them is a RangeError, and that a list with a gap in it is refused.
    """
    cases = _spoilt_claims()
    entries = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(cases)))
    assert "answer" in entries[0]
    for entry in entries[1:]:
        assert set(entry) == {"refused"}
        assert entry["refused"]
    # Three of the spoilt claims, and the valid claim beside them, through ``assess``.
    amount = _first_payment_changed(_valid_claim(), {"amount_pence": -1})
    chosen = {**_valid_claim(), "excess_chosen_pence": 1.5}
    unknown = {**_valid_claim(), "extra_field": 1}
    outcomes, gapped, odd = json.loads(
        _node(
            ["--input-type=module", "-e", _REFUSES],
            json.dumps([_valid_claim(), amount, chosen, unknown]),
        )
    )
    assert outcomes == ["answered", "RangeError", "RangeError", "RangeError"]
    assert gapped == "RangeError"
    assert odd == ["RangeError"] * 12


def _big_claim(
    sent: list[tuple[str, int]], vulnerable: bool = False, chosen: int = 0
) -> dict[str, object]:
    """A clean claim of the given amounts, with the figures on file."""
    return {
        "reported_on": "2026-01-01",
        "excess_chosen_pence": chosen,
        "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
        "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
        "payments": [
            {
                "made_on": "2025-06-01",
                "amount_pence": amount,
                "receiving_firm": firm,
                "gross_negligence_shown": False,
                "victim_party_to_fraud": False,
                "claiming_dishonestly": False,
                "private_civil_dispute": False,
                "unlawful_purpose": False,
                "vulnerable_when_made": vulnerable,
                "vulnerability_material_impact": False,
                "vulnerability_affected_ability": False,
            }
            for firm, amount in sent
        ],
    }


def test_a_thousand_payments_and_odd_labels_are_answered() -> None:
    """The most payments the wrapper takes, and firm labels that are also names every
    JavaScript object carries, are answered as the plain arithmetic gives."""
    one = _big_claim([("Firm A", 100)])["payments"]
    assert isinstance(one, list)
    long = {**_big_claim([("Firm A", 100)], chosen=5000), "payments": one * 1000}
    labels = ("__proto__", "constructor", "toString", "hasOwnProperty", "Firm A")
    odd = _big_claim([(label, 100_000 + i) for i, label in enumerate(labels)])
    claims = [long, odd]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, entry in zip(claims, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}
    assert [
        f["receiving_firm"] for f in answers[1]["answer"]["receiving_firms"]
    ] == list(labels)


def test_a_claim_of_any_real_size_is_answered_to_the_penny() -> None:
    """Claims up to the size the module promises to answer exactly match Python to the
    penny, whatever the number of digits, with the excess levied and without."""
    scenarios: list[tuple[list[tuple[str, int]], bool]] = [
        ([("Firm A", 40_000_000_000)], False),
        ([("Firm A", 20_000_000_000), ("Firm B", 20_000_000_000)], True),
        ([("Firm A", 33_114_704), ("Firm B", 1)], False),
        ([("Firm A", 28_147_497_671_065), ("Firm B", 28_147_497_671_066)], False),
        (
            [
                ("Firm A", 18_764_998_447_377),
                ("Firm B", 18_764_998_447_377),
                ("Firm C", 18_764_998_447_377),
            ],
            False,
        ),
    ]
    claims = [
        _big_claim(sent, vulnerable, chosen)
        for sent, vulnerable in scenarios
        for chosen in (0, MAXIMUM_EXCESS_ON_FILE)
    ]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, entry in zip(claims, answers, strict=True):
        assert entry == {"answer": _by_hand(claim)}, claim


def test_the_size_answered_counts_every_payment_and_earlier_linked_claims() -> None:
    """The size every claim is answered up to counts the payments that are not
    reimbursable, and on a linked claim the earlier claims' figures: claims at that size
    are answered, and the two that an outside review found refused beyond it come back
    with the message that says so."""
    bound = 56_294_995_342_131
    third = bound // 3
    refused_payment = {"gross_negligence_shown": True}
    at_the_bound = _big_claim([("Firm A", third), ("Firm B", third), ("Firm A", bound - 2 * third)])
    at_the_bound["payments"][2].update(refused_payment)
    linked = _big_claim([("Firm A", third), ("Firm B", third)])
    linked["maximum_reimbursement_pence"] = LARGEST
    linked["earlier_linked_claims"] = {
        "required_reimbursement_pence": bound - 2 * third - 10_000,
        "excess_taken_pence": 10_000,
    }
    big_refused = _big_claim([("Firm X", 100_000), ("Firm X", 200_000_000_000_000), ("Firm X", 200_000_000_000_000)])
    for payment in big_refused["payments"][1:]:
        payment.update(refused_payment)
    big_earlier = _big_claim([("Firm X", 10_000)])
    big_earlier["earlier_linked_claims"] = {"required_reimbursement_pence": LARGEST, "excess_taken_pence": 10_000}
    claims = [at_the_bound, linked, big_refused, big_earlier]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    assert "answer" in answers[0] and "answer" in answers[1], answers[:2]
    assert answers[0]["answer"]["claimed_pence"] == bound
    assert answers[1]["answer"]["linked_claims"]["reimbursed_across_linked_claims_pence"] == bound - 10_000
    for entry in answers[2:]:
        assert set(entry) == {"refused"}, entry
        assert entry["refused"].startswith("this claim is too large"), entry
        assert "payments come to £562,949,953,421.31 or less in all" in entry["refused"], entry
        assert "not reimbursable" in entry["refused"] and "linked claim" in entry["refused"], entry


def test_a_claim_too_large_is_refused_not_answered_wrongly() -> None:
    """A claim larger than the module can work out comes back refused with the plain
    message, never with an answer worked out wrongly; and no amount above 2^48 - 1 is
    taken at all."""
    huge = [
        _big_claim([("Firm A", 140_737_488_355_327), ("Firm B", 140_737_488_355_327)]),
        _big_claim([("Firm A", LARGEST), ("Firm B", 1)]),
        _big_claim([("Firm A", 28_147_497_671_066), ("Firm B", 28_147_497_671_066)]),
        _big_claim([("Firm A", 200_000_000_000_000), ("Firm B", 200_000_000_000_000)]),
    ]
    over = _big_claim([("Firm A", LARGEST + 1)])
    answers = json.loads(
        _node([str(MODEL_DIR / "run_model.mjs")], json.dumps([*huge, over]))
    )
    for claim, entry in zip(huge, answers[:-1], strict=True):
        if "answer" in entry:
            assert entry == {"answer": _by_hand(claim)}, claim
        else:
            assert set(entry) == {"refused"}
            message = entry["refused"]
            assert message.startswith("this claim is too large"), message
            assert not any(word in message for word in ("Bend", "2^48", "nat")), message
    assert set(answers[-1]) == {"refused"}


# The figures on file
# -------------------
# A maximum or a maximum excess left out is the figure on file for the day the claim was
# reported; a claim reported on a day no figure on file covers is refused when one is left
# out; a figure given is used in place of the one on file. README, reading 6.


def _run_claims(claims: list[dict[str, object]]) -> list[dict[str, object]]:
    return json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))


def _left_out(claim: dict[str, object], *names: str) -> dict[str, object]:
    return {k: v for k, v in claim.items() if k not in names}


_BOTH = ("maximum_reimbursement_pence", "maximum_excess_pence")


def test_leaving_the_figures_out_gives_the_answer_the_figures_on_file_give() -> None:
    """For every worked example, the answer with the maximum and the maximum excess left
    out is the answer with 8,500,000 and 10,000 pence given, apart from what it says of
    where the figures came from. An example that gives a figure of its own keeps it."""
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    skip = ("name", "source", "working", "expect")
    claims = []
    for case in doc["cases"]:
        claim = {**doc["defaults"], **{k: v for k, v in case.items() if k not in skip}}
        claim = {k: v for k, v in claim.items() if k in _CLAIM_KEYS}
        claim["payments"] = [
            {**doc["defaults"]["payment_defaults"], **payment}
            for payment in claim["payments"]
        ]
        claims.append(claim)
    left = [_left_out(c, *[n for n in _BOTH if n in doc["defaults"]]) for c in claims]
    given = [
        {
            "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
            "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
            **c,
        }
        for c in claims
    ]
    for a, b, c, entry in zip(
        _run_claims(left), _run_claims(given), claims, _run_claims(claims), strict=True
    ):
        if "answer" not in a:
            # Only a claim reported before the figures on file begin refuses; it gives
            # both figures in its worked example, as the other answer shows.
            assert str(c["reported_on"]) < "2024-10-07", c
            assert "answer" in entry, c
            continue
        assert {k: v for k, v in a["answer"].items() if k != "figures_used"} == {
            k: v for k, v in b["answer"].items() if k != "figures_used"
        }, c
        assert entry == {"answer": _by_hand(c)}, c
        for name in _BOTH:
            assert a["answer"]["figures_used"][
                "maximum_reimbursement" if name == _BOTH[0] else "maximum_excess"
            ]["source"] == ("given" if name in c else "on_file"), c


def test_a_figure_left_out_is_refused_where_none_is_on_file() -> None:
    """A claim reported before 7 October 2024 that leaves a figure out is refused, with
    a message that names the figure, the day, and the day the figures begin. The same
    claim with both figures given is answered, on any day. 7 October 2024 is covered."""
    refused = {
        "2024-10-06": "2024-10-06",
        "2024-09-30": "2024-09-30",
        "2023-12-31": "2023-12-31",
    }
    claims: list[dict[str, object]] = []
    for day in refused:
        base = _clean_claim([day], day)
        claims += [
            _left_out(base, *_BOTH),
            _left_out(base, _BOTH[0]),
            _left_out(base, _BOTH[1]),
            base,
        ]
    claims += [
        _left_out(_clean_claim(["2024-10-07"], "2024-10-07"), *_BOTH),
        _left_out(_clean_claim(["2024-10-06"], "2024-10-07"), *_BOTH),
    ]
    entries = _run_claims(claims)
    for i, day in enumerate(refused):
        both, maximum_only, excess_only, given = entries[4 * i : 4 * i + 4]
        message = (
            "{} was not given, and no figure is on file for a claim reported on "
            "{}: the figures on file are for claims reported on or after 2024-10-07. "
            "Give {}."
        )
        assert both == {"refused": message.format(_BOTH[0], day, _BOTH[0])}
        assert maximum_only == both
        assert excess_only == {"refused": message.format(_BOTH[1], day, _BOTH[1])}
        # Given figures are never refused for the day: the payment, made on the day
        # of the report, is before 7 October 2024 and so is not reimbursable.
        assert "answer" in given
        assert given["answer"]["figures_used"] == {
            "maximum_reimbursement": {"pence": MAXIMUM_ON_FILE, "source": "given"},
            "maximum_excess": {"pence": MAXIMUM_EXCESS_ON_FILE, "source": "given"},
        }
        assert given["answer"]["required_reimbursement_pence"] == 0
    assert "answer" in entries[-2] and "answer" in entries[-1]
    assert entries[-2]["answer"]["required_reimbursement_pence"] == 100_000


def test_the_answer_says_which_figure_was_used() -> None:
    """figures_used is right in all four combinations of given and left out: the pence,
    the source, and for one on file the day the figures begin; and a figure given is
    used in place of the one on file."""
    base = _clean_claim(["2025-02-03"], "2025-03-03")
    base["payments"][0]["amount_pence"] = 9_000_000
    base["excess_chosen_pence"] = 50_000
    given = {"maximum_reimbursement_pence": 5_000_000, "maximum_excess_pence": 2_000}
    combos = [
        ({**base, **given}, "given", "given"),
        (_left_out({**base, **given}, _BOTH[1]), "given", "on_file"),
        (_left_out({**base, **given}, _BOTH[0]), "on_file", "given"),
        (_left_out(base, *_BOTH), "on_file", "on_file"),
    ]
    entries = _run_claims([c for c, _, _ in combos])
    for (claim, maximum_source, excess_source), entry in zip(combos, entries, strict=True):
        answer = entry["answer"]
        maximum = given["maximum_reimbursement_pence"] if maximum_source == "given" else MAXIMUM_ON_FILE
        excess = given["maximum_excess_pence"] if excess_source == "given" else MAXIMUM_EXCESS_ON_FILE
        expected: dict[str, object] = {}
        for key, source, pence in (
            ("maximum_reimbursement", maximum_source, maximum),
            ("maximum_excess", excess_source, excess),
        ):
            expected[key] = (
                {"pence": pence, "source": "given"}
                if source == "given"
                else {"pence": pence, "source": "on_file", "period_from": "2024-10-07"}
            )
        assert answer["figures_used"] == expected
        # A figure given is the figure worked with, not the one on file.
        assert answer["required_reimbursement_pence"] == min(9_000_000, maximum) - min(
            50_000, excess
        )
        assert answer["above_maximum_pence"] == 9_000_000 - maximum
        assert entry == {"answer": _by_hand(claim)}
