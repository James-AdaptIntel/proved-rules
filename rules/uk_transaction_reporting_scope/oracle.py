"""Independent oracle for UK transaction reporting instrument scope (UK MiFIR Art. 26(2) and FCA MAR 14)."""

from __future__ import annotations

import datetime
import re
from typing import Any

_DATE_RE = re.compile(r"^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
_MIN_DATE = "2021-01-01"
_MAX_DATE = "2199-12-31"
_FLEX_START_DATE = "2026-08-03"
_FLEX_END_DATE = "2028-04-02"
_MAR14_START_DATE = "2028-04-03"

_VENUE_KEYS = frozenset({
    "uk_trading_venue",
    "uk_overseas_mtf_otf",
    "gibraltar_trading_venue",
    "eu_trading_venue",
})

_TOP_REQUIRED = frozenset({
    "trade_date",
    "subject_to_uk_emir",
    "uk_emir_reported_same_txn",
    "direct",
    "underlying",
    "instrument_flags",
    "firds",
})
_TOP_OPTIONAL = frozenset({"flexibility", "readings"})

_FLEX_DEFAULTS: dict[str, bool] = {
    "eu_only": False,
    "fx": False,
    "index_over_reporting": False,
}

_READINGS_DEFAULTS: dict[str, bool] = {
    "gibraltar_in_2026_flexibility": False,
    "apply_firds_t7_safe_harbour": True,
    "mar14_admission_requested_optional": True,
    "uk_overseas_mtf_otf_pre_2028": False,
    "pre_2028_fractional_in_scope": False,
    "mar14_confirmed_zero_index_optional": False,
    "fx_relief_requires_same_txn_emir": True,
    "eu_relief_covers_otc_underlyings": False,
    "eu_relief_blocked_by_other_uk_limb": True,
}

# Status precedence for MAR 14 multi-limb resolution: stronger obligations win.
_MAR14_STATUS_RANK = {
    "required": 3,
    "optional_voluntary_reporting": 2,
    "optional_under_firds_safe_harbour": 1,
}


def _require_bool(val: Any, path: str) -> bool:
    """Validate that val is strictly a bool (rejecting int and other types)."""
    if not isinstance(val, bool):
        raise ValueError(f"{path} must be a boolean")
    return val


def _require_dict(val: Any, path: str) -> dict[str, Any]:
    """Validate that val is a dict."""
    if not isinstance(val, dict):
        raise ValueError(f"{path} must be an object")
    return val


def _check_keys(
    obj: dict[str, Any],
    required: frozenset[str],
    optional: frozenset[str],
    path: str,
) -> None:
    """Enforce required keys and additionalProperties: false."""
    keys = set(obj.keys())
    missing = required - keys
    if missing:
        raise ValueError(f"{path} missing required keys: {sorted(missing)}")
    unknown = keys - (required | optional)
    if unknown:
        raise ValueError(f"{path} has unexpected keys: {sorted(unknown)}")


def _validate_venues(obj: Any, path: str) -> dict[str, bool]:
    """Validate a Venues object."""
    d = _require_dict(obj, path)
    _check_keys(d, _VENUE_KEYS, frozenset(), path)
    return {k: _require_bool(d[k], f"{path}.{k}") for k in _VENUE_KEYS}


def _validate_trade_date(val: Any) -> str:
    """Validate trade_date is a real calendar YYYY-MM-DD in [2021-01-01, 2199-12-31]."""
    if not isinstance(val, str) or not _DATE_RE.fullmatch(val):
        raise ValueError("trade_date must be a YYYY-MM-DD string")
    year, month, day = (int(part) for part in val.split("-"))
    datetime.date(year, month, day)  # raises ValueError on impossible calendar dates
    if val < _MIN_DATE or val > _MAX_DATE:
        raise ValueError(f"trade_date must be between {_MIN_DATE} and {_MAX_DATE}")
    return val


def _validate_bool_options(
    obj: Any, defaults: dict[str, bool], path: str
) -> dict[str, bool]:
    """Validate an optional dict of boolean switches with defaults."""
    if obj is None:
        raise ValueError(f"{path} must be an object if provided")
    d = _require_dict(obj, path)
    allowed = frozenset(defaults.keys())
    _check_keys(d, frozenset(), allowed, path)
    out = dict(defaults)
    for k, v in d.items():
        out[k] = _require_bool(v, f"{path}.{k}")
    return out


def _validate_venues_list(obj: Any, max_items: int, path: str) -> list[dict[str, bool]]:
    """Validate a list of Venues objects with a maximum length."""
    if not isinstance(obj, list):
        raise ValueError(f"{path} must be an array")
    if len(obj) > max_items:
        raise ValueError(f"{path} must have at most {max_items} items")
    return [_validate_venues(item, f"{path}[{i}]") for i, item in enumerate(obj)]


def _validate_underlying(obj: Any) -> dict[str, Any]:
    """Validate underlying with discriminated rules for each kind."""
    d = _require_dict(obj, "underlying")
    if "kind" not in d:
        raise ValueError("underlying missing required key: kind")
    kind = d["kind"]
    if not isinstance(kind, str) or kind not in {
        "none",
        "single_chain",
        "instrument_index",
        "basket",
    }:
        raise ValueError("underlying.kind must be one of none, single_chain, instrument_index, basket")

    if kind == "none":
        _check_keys(d, frozenset({"kind"}), frozenset(), "underlying")
        return {"kind": "none"}

    if kind == "single_chain":
        _check_keys(d, frozenset({"kind", "immediate"}), frozenset({"deeper"}), "underlying")
        immediate = _validate_venues(d["immediate"], "underlying.immediate")
        deeper = (
            _validate_venues_list(d["deeper"], 20, "underlying.deeper")
            if "deeper" in d
            else []
        )
        return {"kind": "single_chain", "immediate": immediate, "deeper": deeper}

    if kind == "instrument_index":
        _check_keys(
            d,
            frozenset({"kind", "constituents", "constituents_confirmed"}),
            frozenset(),
            "underlying",
        )
        constituents = _validate_venues_list(d["constituents"], 2000, "underlying.constituents")
        confirmed = _require_bool(d["constituents_confirmed"], "underlying.constituents_confirmed")
        return {
            "kind": "instrument_index",
            "constituents": constituents,
            "constituents_confirmed": confirmed,
        }

    # kind == "basket"
    _check_keys(d, frozenset({"kind", "constituents"}), frozenset(), "underlying")
    constituents = _validate_venues_list(d["constituents"], 2000, "underlying.constituents")
    return {"kind": "basket", "constituents": constituents}


def _validate_and_normalize(facts: Any) -> dict[str, Any]:
    """Strictly validate facts against rule.json and normalize defaults."""
    d = _require_dict(facts, "facts")
    _check_keys(d, _TOP_REQUIRED, _TOP_OPTIONAL, "facts")

    trade_date = _validate_trade_date(d["trade_date"])
    flexibility = (
        _validate_bool_options(d["flexibility"], _FLEX_DEFAULTS, "flexibility")
        if "flexibility" in d
        else dict(_FLEX_DEFAULTS)
    )
    readings = (
        _validate_bool_options(d["readings"], _READINGS_DEFAULTS, "readings")
        if "readings" in d
        else dict(_READINGS_DEFAULTS)
    )

    subject_to_uk_emir = _require_bool(d["subject_to_uk_emir"], "subject_to_uk_emir")
    uk_emir_reported_same_txn = _require_bool(
        d["uk_emir_reported_same_txn"], "uk_emir_reported_same_txn"
    )

    direct_raw = _require_dict(d["direct"], "direct")
    _check_keys(
        direct_raw,
        frozenset({"traded_or_admitted", "admission_requested", "totv_match"}),
        frozenset(),
        "direct",
    )
    direct = {
        k: _validate_venues(direct_raw[k], f"direct.{k}")
        for k in ("traded_or_admitted", "admission_requested", "totv_match")
    }

    underlying = _validate_underlying(d["underlying"])

    flags_raw = _require_dict(d["instrument_flags"], "instrument_flags")
    _check_keys(
        flags_raw,
        frozenset({
            "is_fx_derivative",
            "is_crypto_derivative",
            "is_article_89_fractional_right",
            "fractional_ref_venues",
            "fractional_ref_admission_requested",
        }),
        frozenset(),
        "instrument_flags",
    )
    instrument_flags = {
        "is_fx_derivative": _require_bool(
            flags_raw["is_fx_derivative"], "instrument_flags.is_fx_derivative"
        ),
        "is_crypto_derivative": _require_bool(
            flags_raw["is_crypto_derivative"], "instrument_flags.is_crypto_derivative"
        ),
        "is_article_89_fractional_right": _require_bool(
            flags_raw["is_article_89_fractional_right"],
            "instrument_flags.is_article_89_fractional_right",
        ),
        "fractional_ref_venues": _validate_venues(
            flags_raw["fractional_ref_venues"], "instrument_flags.fractional_ref_venues"
        ),
        "fractional_ref_admission_requested": _validate_venues(
            flags_raw["fractional_ref_admission_requested"],
            "instrument_flags.fractional_ref_admission_requested",
        ),
    }

    firds_raw = _require_dict(d["firds"], "firds")
    _check_keys(
        firds_raw,
        frozenset({"instrument_absent_t7", "underlying_or_ref_absent_t7"}),
        frozenset(),
        "firds",
    )
    firds = {
        "instrument_absent_t7": _require_bool(
            firds_raw["instrument_absent_t7"], "firds.instrument_absent_t7"
        ),
        "underlying_or_ref_absent_t7": _require_bool(
            firds_raw["underlying_or_ref_absent_t7"], "firds.underlying_or_ref_absent_t7"
        ),
    }

    return {
        "trade_date": trade_date,
        "flexibility": flexibility,
        "readings": readings,
        "subject_to_uk_emir": subject_to_uk_emir,
        "uk_emir_reported_same_txn": uk_emir_reported_same_txn,
        "direct": direct,
        "underlying": underlying,
        "instrument_flags": instrument_flags,
        "firds": firds,
    }


def _determine_regime(trade_date: str, flexibility: dict[str, bool]) -> str:
    """Select governing regime from UTC execution date and flexibility switches."""
    if trade_date >= _MAR14_START_DATE:
        return "mar_14"
    if _FLEX_START_DATE <= trade_date <= _FLEX_END_DATE and any(flexibility.values()):
        return "uk_mifir_with_flexibility"
    return "uk_mifir_strict"


def _qualifies_mar14(venues: dict[str, bool]) -> bool:
    """MAR 14 Glossary 'qualifying trading venue': UK venue or overseas-firm UK MTF/OTF."""
    return venues["uk_trading_venue"] or venues["uk_overseas_mtf_otf"]


def _qualifies_pre2028(venues: dict[str, bool], readings: dict[str, bool]) -> bool:
    """Pre-2028 UK MiFIR Art. 26(2) qualifying venue check."""
    return (
        venues["uk_trading_venue"]
        or (venues["uk_overseas_mtf_otf"] and readings["uk_overseas_mtf_otf_pre_2028"])
        or venues["gibraltar_trading_venue"]
        or venues["eu_trading_venue"]
    )


def _has_unrelieved_nexus_pre2028(
    venues: dict[str, bool], readings: dict[str, bool]
) -> bool:
    """True when a Venues object has UK (or unrelieved Gibraltar) nexus during 2026-2028."""
    return (
        venues["uk_trading_venue"]
        or (venues["uk_overseas_mtf_otf"] and readings["uk_overseas_mtf_otf_pre_2028"])
        or (venues["gibraltar_trading_venue"] and not readings["gibraltar_in_2026_flexibility"])
    )


def _evaluate_mar14(norm: dict[str, Any]) -> dict[str, Any]:
    """Evaluate scope under FCA MAR 14 (from 2028-04-03 onward)."""
    direct = norm["direct"]
    underlying = norm["underlying"]
    flags = norm["instrument_flags"]
    firds = norm["firds"]
    readings = norm["readings"]

    direct_traded_ok = _qualifies_mar14(direct["traded_or_admitted"])
    direct_admission_ok = _qualifies_mar14(direct["admission_requested"])
    direct_totv_ok = _qualifies_mar14(direct["totv_match"])

    no_direct_match = not (direct_traded_ok or direct_admission_ok or direct_totv_ok)
    immediate_only_applied = (underlying["kind"] == "single_chain") and no_direct_match

    safe_harbour = readings["apply_firds_t7_safe_harbour"]
    inst_absent = firds["instrument_absent_t7"]
    ref_absent = firds["underlying_or_ref_absent_t7"]

    # Collect matching limbs with their MAR 14 FIRDS/admission statuses in canonical order.
    matches: list[tuple[str, str]] = []

    if direct_traded_ok:
        st = (
            "optional_under_firds_safe_harbour"
            if (safe_harbour and inst_absent)
            else "required"
        )
        matches.append(("limb_a_direct_venue", st))

    if direct_admission_ok:
        pre_adm_req = not direct_traded_ok
        if pre_adm_req and inst_absent and readings["mar14_admission_requested_optional"]:
            st = "optional_voluntary_reporting"
            matches.append(("limb_a_admission_requested", st))
        elif pre_adm_req:
            matches.append(("limb_a_admission_requested", "required"))

    if direct_totv_ok:
        matches.append(("limb_a_otc_totv_match", "required"))

    if underlying["kind"] == "single_chain" and _qualifies_mar14(underlying["immediate"]):
        st = (
            "optional_under_firds_safe_harbour"
            if (safe_harbour and ref_absent)
            else "required"
        )
        matches.append(("limb_b_immediate_underlying", st))

    if underlying["kind"] == "instrument_index" and any(
        _qualifies_mar14(c) for c in underlying["constituents"]
    ):
        st = (
            "optional_under_firds_safe_harbour"
            if (safe_harbour and ref_absent)
            else "required"
        )
        matches.append(("limb_c_index", st))

    if underlying["kind"] == "basket" and any(
        _qualifies_mar14(c) for c in underlying["constituents"]
    ):
        st = (
            "optional_under_firds_safe_harbour"
            if (safe_harbour and ref_absent)
            else "required"
        )
        matches.append(("limb_c_basket", st))

    if flags["is_article_89_fractional_right"] and (
        _qualifies_mar14(flags["fractional_ref_venues"])
        or _qualifies_mar14(flags["fractional_ref_admission_requested"])
    ):
        st = (
            "optional_under_firds_safe_harbour"
            if (safe_harbour and ref_absent)
            else "required"
        )
        matches.append(("limb_d_fractional_right", st))

    fx_carveout = flags["is_fx_derivative"] and not flags["is_crypto_derivative"]

    if matches:
        if fx_carveout:
            return {
                "regime": "mar_14",
                "status": "not_required",
                "basis": "excluded_fx_derivative",
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }
        best_basis, best_status = max(
            matches, key=lambda item: _MAR14_STATUS_RANK[item[1]]
        )
        if (
            best_status != "required"
            and underlying["kind"] == "instrument_index"
            and not underlying["constituents_confirmed"]
        ):
            # P1-2: Unresolved index uncertainty dominates optional MAR 14 limbs,
            # keeping the primary basis (first matching limb in canonical order).
            return {
                "regime": "mar_14",
                "status": "indeterminate_confirm_or_voluntary_report",
                "basis": matches[0][0],
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }
        return {
            "regime": "mar_14",
            "status": best_status,
            "basis": best_basis,
            "immediate_underlying_only_applied": immediate_only_applied,
            "uk_emir_fx_gate_triggered": False,
        }

    # No limb matched. Handle unconfirmed or confirmed-zero instrument_index.
    if underlying["kind"] == "instrument_index" and not fx_carveout:
        if not underlying["constituents_confirmed"]:
            return {
                "regime": "mar_14",
                "status": "indeterminate_confirm_or_voluntary_report",
                "basis": "out_of_scope",
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }
        if readings["mar14_confirmed_zero_index_optional"]:
            return {
                "regime": "mar_14",
                "status": "optional_voluntary_reporting",
                "basis": "out_of_scope",
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }

    return {
        "regime": "mar_14",
        "status": "not_required",
        "basis": "out_of_scope",
        "immediate_underlying_only_applied": immediate_only_applied,
        "uk_emir_fx_gate_triggered": False,
    }


def _eu_only_relief_applies(
    primary_basis: str, norm: dict[str, Any]
) -> bool:
    """Check whether PS26/15 Table 1 EU-only relief applies for an in-scope instrument."""
    direct = norm["direct"]
    underlying = norm["underlying"]
    flags = norm["instrument_flags"]
    readings = norm["readings"]

    # P1-1 & P1-10: Admission-requested-only and Art. 89 fractional rights are excluded
    # from EU-only relief; Reading 12 covers OTC limbs (b)/(c) only.
    if primary_basis in {
        "limb_a_admission_requested",
        "limb_d_fractional_right",
    }:
        return False
    if primary_basis in {
        "limb_b_immediate_underlying",
        "limb_c_basket",
    }:
        if not readings["eu_relief_covers_otc_underlyings"]:
            return False
    elif primary_basis == "limb_c_index":
        if (
            not readings["eu_relief_covers_otc_underlyings"]
            or not underlying["constituents_confirmed"]
        ):
            return False

    # Check continuing UK (and unrelieved Gibraltar) nexus.
    if readings["eu_relief_blocked_by_other_uk_limb"]:
        if (
            _has_unrelieved_nexus_pre2028(direct["traded_or_admitted"], readings)
            or _has_unrelieved_nexus_pre2028(direct["admission_requested"], readings)
            or _has_unrelieved_nexus_pre2028(direct["totv_match"], readings)
        ):
            return False
        if underlying["kind"] == "single_chain" and _has_unrelieved_nexus_pre2028(
            underlying["immediate"], readings
        ):
            return False
        if underlying["kind"] == "instrument_index" and (
            not underlying["constituents_confirmed"]
            or any(_has_unrelieved_nexus_pre2028(c, readings) for c in underlying["constituents"])
        ):
            return False
        if underlying["kind"] == "basket" and any(
            _has_unrelieved_nexus_pre2028(c, readings) for c in underlying["constituents"]
        ):
            return False
        if (
            readings["pre_2028_fractional_in_scope"]
            and flags["is_article_89_fractional_right"]
            and (
                _has_unrelieved_nexus_pre2028(flags["fractional_ref_venues"], readings)
                or _has_unrelieved_nexus_pre2028(
                    flags["fractional_ref_admission_requested"], readings
                )
            )
        ):
            return False
        return True

    # Literal Table 1 / Upcoming RCA reading: check continuing nexus only on primary_basis.
    if primary_basis == "limb_a_direct_venue":
        return not _has_unrelieved_nexus_pre2028(direct["traded_or_admitted"], readings)
    if primary_basis == "limb_a_admission_requested":
        return not _has_unrelieved_nexus_pre2028(direct["admission_requested"], readings)
    if primary_basis == "limb_a_otc_totv_match":
        return not _has_unrelieved_nexus_pre2028(direct["totv_match"], readings)
    if primary_basis == "limb_b_immediate_underlying":
        return not _has_unrelieved_nexus_pre2028(underlying["immediate"], readings)
    if primary_basis in {"limb_c_index", "limb_c_basket"}:
        return not any(
            _has_unrelieved_nexus_pre2028(c, readings)
            for c in underlying["constituents"]
        )
    return not (
        _has_unrelieved_nexus_pre2028(flags["fractional_ref_venues"], readings)
        or _has_unrelieved_nexus_pre2028(
            flags["fractional_ref_admission_requested"], readings
        )
    )


def _evaluate_pre2028(norm: dict[str, Any], regime: str) -> dict[str, Any]:
    """Evaluate scope under pre-2028 UK MiFIR (strict or with supervisory flexibility)."""
    direct = norm["direct"]
    underlying = norm["underlying"]
    flags = norm["instrument_flags"]
    readings = norm["readings"]
    flexibility = norm["flexibility"]

    direct_traded_ok = _qualifies_pre2028(direct["traded_or_admitted"], readings)
    direct_admission_ok = _qualifies_pre2028(direct["admission_requested"], readings)
    direct_totv_ok = _qualifies_pre2028(direct["totv_match"], readings)

    no_direct_match = not (direct_traded_ok or direct_admission_ok or direct_totv_ok)
    immediate_only_applied = (underlying["kind"] == "single_chain") and no_direct_match

    matched_abc: list[str] = []
    if direct_traded_ok:
        matched_abc.append("limb_a_direct_venue")
    if direct_admission_ok:
        matched_abc.append("limb_a_admission_requested")
    if direct_totv_ok:
        matched_abc.append("limb_a_otc_totv_match")
    if underlying["kind"] == "single_chain" and _qualifies_pre2028(
        underlying["immediate"], readings
    ):
        matched_abc.append("limb_b_immediate_underlying")
    if underlying["kind"] == "instrument_index" and any(
        _qualifies_pre2028(c, readings) for c in underlying["constituents"]
    ):
        matched_abc.append("limb_c_index")
    if underlying["kind"] == "basket" and any(
        _qualifies_pre2028(c, readings) for c in underlying["constituents"]
    ):
        matched_abc.append("limb_c_basket")

    fractional_matches = flags["is_article_89_fractional_right"] and (
        _qualifies_pre2028(flags["fractional_ref_venues"], readings)
        or _qualifies_pre2028(flags["fractional_ref_admission_requested"], readings)
    )

    if matched_abc:
        primary_basis = matched_abc[0]
    elif fractional_matches:
        if not readings["pre_2028_fractional_in_scope"]:
            return {
                "regime": regime,
                "status": "indeterminate_pre2028_fractional",
                "basis": "limb_d_fractional_right",
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }
        primary_basis = "limb_d_fractional_right"
    else:
        if underlying["kind"] == "instrument_index":
            if not underlying["constituents_confirmed"]:
                status = (
                    "indeterminate_confirm_or_voluntary_report"
                    if (
                        regime == "uk_mifir_with_flexibility"
                        and flexibility["index_over_reporting"]
                    )
                    else "indeterminate_must_confirm"
                )
                return {
                    "regime": regime,
                    "status": status,
                    "basis": "out_of_scope",
                    "immediate_underlying_only_applied": immediate_only_applied,
                    "uk_emir_fx_gate_triggered": False,
                }
            if regime == "uk_mifir_with_flexibility" and flexibility["index_over_reporting"]:
                return {
                    "regime": regime,
                    "status": "optional_voluntary_reporting",
                    "basis": "out_of_scope",
                    "immediate_underlying_only_applied": immediate_only_applied,
                    "uk_emir_fx_gate_triggered": False,
                }
        return {
            "regime": regime,
            "status": "not_required",
            "basis": "out_of_scope",
            "immediate_underlying_only_applied": immediate_only_applied,
            "uk_emir_fx_gate_triggered": False,
        }

    # Instrument is in scope (required) before supervisory flexibility checks.
    if regime == "uk_mifir_with_flexibility":
        if flexibility["eu_only"] and _eu_only_relief_applies(primary_basis, norm):
            return {
                "regime": regime,
                "status": "relief_under_supervisory_flexibility",
                "basis": primary_basis,
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": False,
            }

        is_non_crypto_fx = (
            flags["is_fx_derivative"] and not flags["is_crypto_derivative"]
        )
        if flexibility["fx"] and is_non_crypto_fx:
            emir_ok = (
                norm["subject_to_uk_emir"] and norm["uk_emir_reported_same_txn"]
                if readings["fx_relief_requires_same_txn_emir"]
                else norm["subject_to_uk_emir"]
            )
            return {
                "regime": regime,
                "status": (
                    "relief_under_supervisory_flexibility" if emir_ok else "required"
                ),
                "basis": primary_basis,
                "immediate_underlying_only_applied": immediate_only_applied,
                "uk_emir_fx_gate_triggered": True,
            }

    return {
        "regime": regime,
        "status": "required",
        "basis": primary_basis,
        "immediate_underlying_only_applied": immediate_only_applied,
        "uk_emir_fx_gate_triggered": False,
    }


def evaluate(facts: dict) -> dict:
    """Evaluate UK transaction reporting instrument scope for the given facts."""
    norm = _validate_and_normalize(facts)
    regime = _determine_regime(norm["trade_date"], norm["flexibility"])
    if regime == "mar_14":
        return _evaluate_mar14(norm)
    return _evaluate_pre2028(norm, regime)
