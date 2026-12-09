"""The Faster Payments scam reimbursement model gives the hand-worked answers.

The model is ``rules/app_scam_reimbursement/MODEL.bend``, run here through the ES module
``bend`` emits from it and the wrapper ``run_model.mjs``. There is no second program of
ours to compare it with, so this pins the module to its source and to the worked examples,
and checks every answer key against the plain arithmetic written out again in Python, with
the properties the proofs establish checked straight off the answers.
"""

from __future__ import annotations

import hashlib
import json
import os
import random
import shutil
import subprocess
from fractions import Fraction
from pathlib import Path

import pytest

MODEL_DIR = Path(__file__).resolve().parent

# The figures the regulator has set, in force from 7 October 2024.
MAXIMUM_ON_FILE = 8_500_000
MAXIMUM_EXCESS_ON_FILE = 10_000
# No single payment to a receiving firm is made larger than this in the random claims,
# so nothing the model must answer is too large for it to work out exactly.
SENT_CAP = 30_000_000
# The largest whole number the built module holds exactly: 2^48 - 1.
LARGEST = 2**48 - 1

_FLAG_NAMES = (
    "vulnerable",
    "gross_negligence_shown",
    "victim_party_to_fraud_or_dishonest",
    "private_civil_dispute",
    "unlawful_purpose",
    "reported_late",
)


_GROUND_NAMES = (
    "consumer_standard_of_caution",
    "victim_party_to_fraud_or_dishonest",
    "private_civil_dispute",
    "unlawful_purpose",
    "reported_late",
)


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
    """MODEL.bend and the built module must be the two files the hash record names.

    This catches one changed without the other. It does not rebuild the module: the
    library's check (``check.py``) does that, and compares the result byte for byte.
    """
    recorded: dict[str, str] = {}
    for line in (
        (MODEL_DIR / "app_scam_reimbursement.mjs.sha256").read_text().splitlines()
    ):
        digest, _, filename = line.partition("  ")
        recorded[filename] = digest
    for name in ("MODEL.bend", "app_scam_reimbursement.mjs"):
        actual = hashlib.sha256((MODEL_DIR / name).read_bytes()).hexdigest()
        assert actual == recorded[name], (
            f"{name} drifted from app_scam_reimbursement.mjs.sha256: "
            "run rules/app_scam_reimbursement/build.sh"
        )


def test_worked_examples_give_the_hand_worked_answers() -> None:
    """The hand-worked cases in examples.json, all run through the wrapper at once.

    Each case's input is the defaults with the case's own facts over them; every key the
    case says to expect must come back with the answer worked out by hand.
    """
    doc = json.loads((MODEL_DIR / "examples.json").read_text())
    skip = ("name", "source", "working", "expect")
    cases = [
        {**doc["defaults"], **{k: v for k, v in case.items() if k not in skip}}
        for case in doc["cases"]
    ]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(cases)))
    for case, answer in zip(doc["cases"], answers, strict=True):
        for key, value in case["expect"].items():
            assert answer[key] == value, (case["name"], key)
    assert len({case["name"] for case in doc["cases"]}) == len(doc["cases"])
    assert len(doc["cases"]) >= 25


def _by_hand(claim: dict[str, object]) -> dict[str, object]:
    """The contract's plain arithmetic for one claim, worked out again in Python."""
    sent = list(claim["sent_to_receiving_firms_pence"])
    maximum = claim["maximum_reimbursement_pence"]
    maximum_excess = claim["maximum_excess_pence"]
    chosen = claim["excess_chosen_pence"]
    vulnerable = claim["vulnerable"]
    refused = (
        (claim["gross_negligence_shown"] and not vulnerable)
        or claim["victim_party_to_fraud_or_dishonest"]
        or claim["private_civil_dispute"]
        or claim["unlawful_purpose"]
        or claim["reported_late"]
    )
    loss = sum(sent)
    capped = min(loss, maximum)
    excess_allowed = 0 if vulnerable else min(chosen, maximum_excess)
    required = 0 if refused else max(capped - excess_allowed, 0)
    shared = 0 if refused else max(capped - (0 if vulnerable else maximum_excess), 0)
    owe = [(shared * s) // (2 * loss) for s in sent] if loss else [0] * len(sent)
    grounds = [
        name
        for name, applies in zip(
            _GROUND_NAMES,
            (
                claim["gross_negligence_shown"] and not vulnerable,
                claim["victim_party_to_fraud_or_dishonest"],
                claim["private_civil_dispute"],
                claim["unlawful_purpose"],
                claim["reported_late"],
            ),
        )
        if applies
    ]
    return {
        "reimbursable": not refused,
        "grounds_for_refusal": grounds,
        "loss_pence": loss,
        "required_reimbursement_pence": required,
        "excess_taken_pence": 0 if refused else min(excess_allowed, capped),
        "above_maximum_pence": 0 if refused else max(loss - maximum, 0),
        "receiving_firms_owe_pence": owe,
        "receiving_firms_owe_total_pence": sum(owe),
        "sending_firm_bears_pence": required - sum(owe),
    }


def _share(rng: random.Random, loss: int, firms: int) -> list[int]:
    """Split the loss at random among the firms, none above SENT_CAP, some often nought."""
    if loss == 0:
        return [0] * firms
    cuts = sorted(rng.randrange(0, loss + 1) for _ in range(firms - 1))
    parts = [b - a for a, b in zip([0, *cuts], [*cuts, loss])]
    for i, part in enumerate(parts):
        if part > SENT_CAP:
            spill = part - SENT_CAP
            parts[i] = SENT_CAP
            while spill:
                j = rng.randrange(firms)
                if j != i and parts[j] < SENT_CAP:
                    give = min(SENT_CAP - parts[j], spill)
                    parts[j] += give
                    spill -= give
    return parts


def _random_claim(rng: random.Random, firms_at_least: int = 1) -> dict[str, object]:
    """One made-up claim: the figures on file or any others, and losses round the edges."""
    if rng.random() < 0.3:
        maximum, maximum_excess = MAXIMUM_ON_FILE, MAXIMUM_EXCESS_ON_FILE
    else:
        maximum = rng.randrange(0, 9_000_001)
        maximum_excess = rng.randrange(0, 50_001)
        if rng.random() < 0.1:
            maximum_excess = maximum + 1 + rng.randrange(0, 50_000)
    kind = rng.randrange(5)
    if kind == 0:
        chosen = 0
    elif kind == 1:
        chosen = rng.randrange(0, maximum_excess + 1)
    elif kind == 2:
        chosen = maximum_excess
    else:
        chosen = maximum_excess + 1 + rng.randrange(0, 50_001)
    kind = rng.randrange(9)
    if kind == 0:
        loss = 0
    elif kind == 1:
        loss = rng.randrange(0, max(maximum_excess, chosen, 1))
    elif kind == 2:
        loss = max(maximum - 1, 0)
    elif kind == 3:
        loss = maximum
    elif kind == 4:
        loss = maximum + 1
    elif kind == 5 and maximum_excess + 1 < maximum:
        loss = rng.randrange(maximum_excess + 1, maximum)
    else:
        loss = maximum + 1 + rng.randrange(0, 90_000_000)
    firms = max(rng.randrange(firms_at_least, 7), -(-loss // SENT_CAP))
    vulnerable, negligent = rng.choice(
        ((False, False), (False, True), (True, False), (True, True))
    )
    return {
        "maximum_reimbursement_pence": maximum,
        "maximum_excess_pence": maximum_excess,
        "excess_chosen_pence": chosen,
        "sent_to_receiving_firms_pence": _share(rng, loss, firms),
        "vulnerable": vulnerable,
        "gross_negligence_shown": negligent,
        "victim_party_to_fraud_or_dishonest": rng.random() < 0.2,
        "private_civil_dispute": rng.random() < 0.2,
        "unlawful_purpose": rng.random() < 0.2,
        "reported_late": rng.random() < 0.2,
    }


def test_answers_match_exact_arithmetic_on_random_claims() -> None:
    """At least 3,000 seeded random claims, all sent in one call, match Python exactly.

    The claims cover the figures on file and others, losses of nought, below the excess,
    between the excess and the maximum, just below, at and just above the maximum and
    well above it, one to six receiving
    firms with some sent nought, every flag true somewhere and every pairing of a
    vulnerable victim with shown gross negligence, and excesses of nought, below, at and
    above the maximum excess.
    """
    rng = random.Random(2024)
    claims = [_random_claim(rng) for _ in range(3_000)]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, answer in zip(claims, answers, strict=True):
        assert answer == _by_hand(claim), claim


def test_what_the_proofs_say_holds_on_random_claims() -> None:
    """What PROOF.bend establishes must hold of every answer, checked straight off it.

    The required amount never passes the maximum or the loss; on a reimbursable claim
    the payment, the excess taken and the part above the maximum make the loss, and on a
    refused claim all three are nought; the receiving firms owe at most
    half of what is shared, each within a penny of its exact share; and the sending firm
    bears the rest, never below nought.
    """
    rng = random.Random(2024)
    claims = [_random_claim(rng) for _ in range(3_000)]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, answer in zip(claims, answers, strict=True):
        loss = answer["loss_pence"]
        required = answer["required_reimbursement_pence"]
        taken = answer["excess_taken_pence"]
        maximum = claim["maximum_reimbursement_pence"]
        assert required <= maximum
        assert required <= loss
        above = answer["above_maximum_pence"]
        owe = answer["receiving_firms_owe_pence"]
        owed_total = answer["receiving_firms_owe_total_pence"]
        bears = answer["sending_firm_bears_pence"]
        assert 2 * owed_total <= required
        assert bears >= 0
        assert bears + owed_total == required
        if answer["reimbursable"]:
            assert required + taken == min(loss, maximum)
            assert required + taken + above == loss
            assert answer["grounds_for_refusal"] == []
            if loss > 0:
                shared = max(
                    min(loss, maximum)
                    - (0 if claim["vulnerable"] else claim["maximum_excess_pence"]),
                    0,
                )
                for i, sent in enumerate(claim["sent_to_receiving_firms_pence"]):
                    exact = Fraction(shared * sent, 2 * loss)
                    assert owe[i] <= exact < owe[i] + 1
        else:
            assert required == 0
            assert taken == 0
            assert above == 0
            assert owe == [0] * len(owe)
            assert answer["grounds_for_refusal"]
        if claim["vulnerable"]:
            assert taken == 0


def test_the_order_of_the_firms_makes_no_difference() -> None:
    """Listing the same firms the other way round only reverses their contributions."""
    rng = random.Random(2024)
    claims = []
    while len(claims) < 200:
        claims.append(_random_claim(rng, firms_at_least=2))
    backwards = [
        {
            **claim,
            "sent_to_receiving_firms_pence": [
                *reversed(claim["sent_to_receiving_firms_pence"])
            ],
        }
        for claim in claims
    ]
    answers = json.loads(
        _node(
            [str(MODEL_DIR / "run_model.mjs")],
            json.dumps([*claims, *backwards]),
        )
    )
    for answer, other in zip(answers[:200], answers[200:], strict=True):
        expect = {
            **answer,
            "receiving_firms_owe_pence": [
                *reversed(answer["receiving_firms_owe_pence"])
            ],
        }
        assert other == expect


# Runs each case through ``assess`` and writes the name of what it threw, or "answered".
REFUSE = """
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
// What JSON cannot carry: the first case is a good claim, spoilt here one way at a time.
const good = cases[0];
const sent = 'sent_to_receiving_firms_pence';
const spoilt = [
  null, undefined, 'claim', 7, [good],
  { ...good, [sent]: [100000, , 200000] },
  { ...good, [sent]: new Array(2) },
  { ...good, [sent]: { 0: 100000, length: 1 } },
  { ...good, [sent]: [NaN] },
  { ...good, [sent]: [Infinity] },
  { ...good, maximum_excess_pence: NaN },
  { ...good, excess_chosen_pence: Infinity },
  { ...good, maximum_reimbursement_pence: null },
];
process.stdout.write(JSON.stringify([cases.map(outcome), spoilt.map(outcome)]));
"""


def test_the_runner_refuses_what_it_cannot_answer() -> None:
    """A claim the wrapper cannot answer is refused with a RangeError, never guessed at.

    Covers a missing, negative, fractional or wrongly typed amount or finding, an empty
    list, a fact that is not one of the ten, and, made in JavaScript because JSON cannot
    carry them, something that is not an object, a list with a gap in it, a list that is
    not an array, and amounts that are not numbers at all.
    """
    base = {
        "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
        "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
        "excess_chosen_pence": 0,
        "sent_to_receiving_firms_pence": [100_000],
        **{name: False for name in _FLAG_NAMES},
    }
    amounts = (
        "maximum_reimbursement_pence",
        "maximum_excess_pence",
        "excess_chosen_pence",
    )
    cases = [base]
    for name in amounts:
        cases.append({k: v for k, v in base.items() if k != name})
        for bad in (-1, 1.5, "100"):
            cases.append({**base, name: bad})
    sent = "sent_to_receiving_firms_pence"
    cases.append({k: v for k, v in base.items() if k != sent})
    cases.append({**base, sent: []})
    cases.append({**base, sent: [100_000, -1]})
    cases.append({**base, sent: [100_000, 1.5]})
    for name in _FLAG_NAMES:
        cases.append({k: v for k, v in base.items() if k != name})
    cases.append({**base, "vulnerable": "true"})
    cases.append({**base, "vulnerable": 0})
    cases.append({**base, "vulnerable": None})
    cases.append({**base, "extra_field": 1})
    cases.append({**base, sent: None})
    cases.append({**base, sent: 100_000})
    given, spoilt = json.loads(
        _node(["--input-type=module", "-e", REFUSE], json.dumps(cases))
    )
    assert given == ["answered"] + ["RangeError"] * (len(cases) - 1)
    assert spoilt == ["RangeError"] * 13


# Runs each claim through ``assess`` and writes what it threw and the message, or the answer.
TOO_LARGE = """
import { assess } from './run_model.mjs';
import { readFileSync } from 'node:fs';
const outcome = input => {
  try {
    return ['answered', assess(input)];
  } catch (error) {
    return [error.constructor.name, error.message];
  }
};
process.stdout.write(JSON.stringify(JSON.parse(readFileSync(0, 'utf8')).map(outcome)));
"""


def test_a_sum_too_large_is_refused_not_answered_wrongly() -> None:
    """A claim sent to one firm is answered up to the largest number the module holds,
    and one penny more is refused. A claim spread over two firms is answered while what
    is shared times what one firm was sent still fits, and while twice the value of the
    claim still fits, and one penny more is refused each time. A refusal is a RangeError,
    never an answer worked out wrongly."""
    one_firm = {
        "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
        "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
        "excess_chosen_pence": 0,
        "sent_to_receiving_firms_pence": [LARGEST],
        "vulnerable": True,
        "gross_negligence_shown": False,
        "victim_party_to_fraud_or_dishonest": False,
        "private_civil_dispute": False,
        "unlawful_purpose": False,
        "reported_late": False,
    }
    one_firm_over = {**one_firm, "sent_to_receiving_firms_pence": [LARGEST + 1]}
    two_firms = {**one_firm, "sent_to_receiving_firms_pence": [33_114_703, 1]}
    two_firms_over = {**one_firm, "sent_to_receiving_firms_pence": [33_114_704, 1]}
    assert MAXIMUM_ON_FILE * 33_114_703 <= LARGEST < MAXIMUM_ON_FILE * 33_114_704
    # With two firms listed, twice the value of the claim must fit as well, even on a
    # refused claim where there is nothing to share.
    late = {**one_firm, "reported_late": True}
    half = {**late, "sent_to_receiving_firms_pence": [2**47 - 2, 1]}
    half_over = {**late, "sent_to_receiving_firms_pence": [2**47 - 1, 1]}
    outcomes = json.loads(
        _node(
            ["--input-type=module", "-e", TOO_LARGE],
            json.dumps(
                [one_firm, one_firm_over, two_firms, two_firms_over, half, half_over]
            ),
        )
    )
    assert outcomes[0] == ["answered", _by_hand(one_firm)]
    assert outcomes[2] == ["answered", _by_hand(two_firms)]
    assert outcomes[4] == ["answered", _by_hand(half)]
    for name, message in (outcomes[1], outcomes[3], outcomes[5]):
        assert name == "RangeError"
        assert message.startswith("too large to work out exactly")


def test_a_large_claim_sent_to_one_firm_is_answered_exactly() -> None:
    """Sent to one firm, a claim of any size the module can hold matches Python exactly,
    for a vulnerable victim and for another, with the excess and without."""
    rng = random.Random(85_000)
    sizes = [40_000_000, 400_000_000, 10**12, LARGEST - 1, LARGEST]
    sizes += [rng.randrange(SENT_CAP, LARGEST) for _ in range(200)]
    claims = [
        {
            "maximum_reimbursement_pence": MAXIMUM_ON_FILE,
            "maximum_excess_pence": MAXIMUM_EXCESS_ON_FILE,
            "excess_chosen_pence": chosen,
            "sent_to_receiving_firms_pence": [size],
            "vulnerable": vulnerable,
            "gross_negligence_shown": False,
            "victim_party_to_fraud_or_dishonest": False,
            "private_civil_dispute": False,
            "unlawful_purpose": False,
            "reported_late": False,
        }
        for size in sizes
        for vulnerable in (False, True)
        for chosen in (0, MAXIMUM_EXCESS_ON_FILE)
    ]
    answers = json.loads(_node([str(MODEL_DIR / "run_model.mjs")], json.dumps(claims)))
    for claim, answer in zip(claims, answers, strict=True):
        assert answer == _by_hand(claim), claim
