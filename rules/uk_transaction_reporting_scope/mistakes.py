"""Planted mistakes against MODEL.bend, each paired with a proved law in LAWS.bend.

Run with ``python3 mutation_check.py rules/uk_transaction_reporting_scope`` from the top of the library.
All numeric literals stay below 3000 (Bend literal limit).
"""

MUTANTS: list[tuple[str, str, str, str]] = [
    (
        "shift flex_start date one day late (2026-08-03 -> 2026-08-04)",
        "def flex_start() -> D.Date:\n  D.Date{2026n, 8n, 3n}",
        "def flex_start() -> D.Date:\n  D.Date{2026n, 8n, 4n}",
        "date_regime_boundary_witnesses",
    ),
    (
        "shift mar14_start date one day late (2028-04-03 -> 2028-04-04)",
        "def mar14_start() -> D.Date:\n  D.Date{2028n, 4n, 3n}",
        "def mar14_start() -> D.Date:\n  D.Date{2028n, 4n, 4n}",
        "date_regime_boundary_witnesses",
    ),
    (
        "keep EU trading venues in scope under MAR 14",
        "def strict_use_eu(mar14: Bool) -> Bool:\n  match mar14:\n    case True{}:\n      False{}\n    case False{}:\n      True{}",
        "def strict_use_eu(mar14: Bool) -> Bool:\n  True{}",
        "totv_match_mar14_eu_out_of_scope",
    ),
    (
        "keep Gibraltar trading venues in scope under MAR 14",
        "def strict_use_gib(mar14: Bool) -> Bool:\n  match mar14:\n    case True{}:\n      False{}\n    case False{}:\n      True{}",
        "def strict_use_gib(mar14: Bool) -> Bool:\n  True{}",
        "mar14_eu_and_gibraltar_out_of_scope",
    ),
    (
        "treat UK overseas MTF/OTF as always qualifying pre-2028",
        "def strict_use_os(mar14: Bool, overseas_pre28: Bool) -> Bool:\n  match mar14:\n    case True{}:\n      True{}\n    case False{}:\n      overseas_pre28",
        "def strict_use_os(mar14: Bool, overseas_pre28: Bool) -> Bool:\n  True{}",
        "reading_7_overseas_mtf_pre2028_witness",
    ),
    (
        "check deeper chain instead of immediate underlying on limb (b)",
        "def limb_b_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:\n  match u:\n    case SingleChain{imm, deeper}:\n      strict_qualifies(mar14, overseas_pre28, imm)",
        "def limb_b_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:\n  match u:\n    case SingleChain{imm, deeper}:\n      any_strict_qualifies(mar14, overseas_pre28, deeper)",
        "immediate_underlying_invariance",
    ),
    (
        "ignore Reading 3 Gibraltar flexibility switch in cont_qualifies",
        "def cont_qualifies(gib_flex: Bool, os_pre28: Bool, v: Venues) -> Bool:\n  venue_matches(os_pre28, Bool.not(gib_flex), False{}, v)",
        "def cont_qualifies(gib_flex: Bool, os_pre28: Bool, v: Venues) -> Bool:\n  venue_matches(os_pre28, True{}, False{}, v)",
        "reading_3_gibraltar_flex_witness",
    ),
    (
        "suppress limb_a_otc_totv_match via FIRDS T+7 safe harbour in MAR 14",
        "          Bool.and(m_a_req, Bool.not(Bool.and(adm_opt, inst_abs))),\n          m_a_totv,",
        "          Bool.and(m_a_req, Bool.not(Bool.and(adm_opt, inst_abs))),\n          Bool.and(m_a_totv, Bool.not(Bool.and(firds_safe, inst_abs))),",
        "totv_match_positive_uk",
    ),
    (
        "ignore mar14_admission_requested_optional switch in resolve_mar14_in_scope",
        "          Bool.and(m_a_req, Bool.not(Bool.and(adm_opt, inst_abs))),\n          m_a_totv,\n          Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_c_idx, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_c_bsk, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))\n        ),\n        Bool.and(m_a_req, Bool.and(adm_opt, inst_abs)),",
        "          Bool.and(m_a_req, Bool.not(Bool.and(firds_safe, inst_abs))),\n          m_a_totv,\n          Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_c_idx, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_c_bsk, Bool.not(Bool.and(firds_safe, ref_abs))),\n          Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))\n        ),\n        False{},",
        "admission_requested_mar14_optional_flip",
    ),
    (
        "use instrument_absent_t7 instead of underlying_or_ref_absent_t7 on limb (b)",
        "          Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs))),",
        "          Bool.and(m_b, Bool.not(Bool.and(firds_safe, inst_abs))),",
        "firds_t7_limb_b_unaffected_by_instrument_absent",
    ),
    (
        "use instrument_absent_t7 instead of underlying_or_ref_absent_t7 on limb (d)",
        "          Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))\n        ),\n        Bool.and(m_a_req,",
        "          Bool.and(m_d, Bool.not(Bool.and(firds_safe, inst_abs)))\n        ),\n        Bool.and(m_a_req,",
        "firds_t7_limb_d_uses_ref_flag",
    ),
    (
        "drop strongest-status ranking when adm_opt triggers voluntary admission reporting alongside active limb (b)",
        "      match vol_a_req:\n        case True{}:\n          Assessment{regime, OptionalVoluntaryReporting{}, LimbAAdmissionRequested{}, imm_only, False{}}\n        case False{}:\n          Assessment{regime, OptionalUnderFirdsSafeHarbour{}, primary_basis, imm_only, False{}}\n    case _:\n      Assessment{regime, Required{}, req_basis, imm_only, False{}}",
        "      match vol_a_req:\n        case True{}:\n          Assessment{regime, OptionalVoluntaryReporting{}, LimbAAdmissionRequested{}, imm_only, False{}}\n        case False{}:\n          Assessment{regime, OptionalUnderFirdsSafeHarbour{}, primary_basis, imm_only, False{}}\n    case _:\n      Assessment{regime, OptionalUnderFirdsSafeHarbour{}, req_basis, imm_only, False{}}",
        "mar14_multi_limb_strongest_status",
    ),
    (
        "omit FX carve-out in MAR 14 in-scope resolution",
        "  match firds fx_carveout:\n    case _ True{}:\n      Assessment{regime, NotRequired{}, ExcludedFxDerivative{}, imm_only, False{}}",
        "  match firds fx_carveout:\n    case _ True{}:\n      Assessment{regime, Required{}, primary_basis, imm_only, False{}}",
        "mar14_fx_excluded_when_in_scope_only",
    ),
    (
        "let crypto flag fail to override FX carve-out",
        "            firds,\n            Bool.and(fx, Bool.not(crypto))\n          )",
        "            firds,\n            fx\n          )",
        "crypto_never_fx_relieved_or_excluded",
    ),
    (
        "return not_required instead of indeterminate_pre2028_fractional for pre-2028 Art. 89 fractional right",
        "    case LimbDFractionalRight{} False{}:\n      Assessment{UkMiFirStrict{}, IndeterminatePre2028Fractional{}, LimbDFractionalRight{}, imm_only, False{}}",
        "    case LimbDFractionalRight{} False{}:\n      Assessment{UkMiFirStrict{}, NotRequired{}, LimbDFractionalRight{}, imm_only, False{}}",
        "fractional_limb_d_pre_and_post_2028",
    ),
    (
        "skip Reading 13 multi-limb UK continuing nexus check",
        "def has_continuing_nexus(eu_blk: Bool, gib_flex: Bool, os_pre28: Bool, frac_pre28: Bool, primary_basis: Basis, d: DirectStatus, u: Underlying, fl: InstrumentFlags) -> Bool:\n  match eu_blk:\n    case True{}:\n      continuing_nexus_all(gib_flex, os_pre28, frac_pre28, d, u, fl)\n    case False{}:\n      continuing_nexus_primary(gib_flex, os_pre28, primary_basis, d, u, fl)",
        "def has_continuing_nexus(eu_blk: Bool, gib_flex: Bool, os_pre28: Bool, frac_pre28: Bool, primary_basis: Basis, d: DirectStatus, u: Underlying, fl: InstrumentFlags) -> Bool:\n  continuing_nexus_primary(gib_flex, os_pre28, primary_basis, d, u, fl)",
        "multi_limb_uk_nexus_blocks_eu_relief",
    ),
    (
        "allow EU-only relief for OTC derivatives regardless of eu_relief_covers_otc_underlyings",
        "Bool.or(is_direct_or_totv_basis(primary_basis), Bool.and(eu_otc, Bool.not(Bool.and(is_index_basis(primary_basis), underlying_index_unconfirmed(u)))))",
        "Bool.or(is_direct_or_totv_basis(primary_basis), Bool.not(Bool.and(is_index_basis(primary_basis), underlying_index_unconfirmed(u))))",
        "eu_relief_otc_switch_and_unconfirmed_index_guard",
    ),
    (
        "allow EU-only relief for unconfirmed instrument index when eu_otc is enabled",
        "Bool.and(eu_otc, Bool.not(Bool.and(is_index_basis(primary_basis), underlying_index_unconfirmed(u))))",
        "eu_otc",
        "eu_relief_otc_switch_and_unconfirmed_index_guard",
    ),
    (
        "ignore same-transaction UK EMIR requirement when fx_relief_requires_same_txn_emir is true",
        "Bool.and(subj_emir, Bool.or(Bool.not(fx_same), same_txn_emir)),",
        "subj_emir,",
        "uk_branch_fx_gate_asymmetry",
    ),
    (
        "fire UK EMIR FX gate even when EU-only relief preempts it",
        "    case True{} _ _:\n      Assessment{regime, ReliefUnderSupervisoryFlexibility{}, primary_basis, imm_only, False{}}",
        "    case True{} _ _:\n      Assessment{regime, ReliefUnderSupervisoryFlexibility{}, primary_basis, imm_only, fx_relieved}",
        "eu_relief_preempts_uk_branch_fx_gate",
    ),
    (
        "route unconfirmed index in uk_mifir_strict to not_required",
        "    case UkMiFirStrict{} _ _ _ True{} True{}:\n      IndeterminateMustConfirm{}",
        "    case UkMiFirStrict{} _ _ _ True{} True{}:\n      NotRequired{}",
        "unconfirmed_index_invariants",
    ),
    (
        "route unconfirmed index in mar_14 to not_required",
        "    case Mar14{} _ _ False{} True{} True{}:\n      IndeterminateConfirmOrVoluntaryReport{}",
        "    case Mar14{} _ _ False{} True{} True{}:\n      NotRequired{}",
        "unconfirmed_index_invariants",
    ),
    (
        "ignore index_over_reporting for confirmed-zero index in uk_mifir_with_flexibility",
        "    case UkMiFirWithFlexibility{} True{} _ _ True{} False{}:\n      OptionalVoluntaryReporting{}",
        "    case UkMiFirWithFlexibility{} True{} _ _ True{} False{}:\n      NotRequired{}",
        "confirmed_zero_index_status",
    ),
    (
        "ignore constituent list in limb_c_bsk_strict",
        "def limb_c_bsk_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:\n  match u:\n    case Basket{cs}:\n      any_strict_qualifies(mar14, overseas_pre28, cs)\n    case _:\n      False{}",
        "def limb_c_bsk_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:\n  False{}",
        "basket_prepend_uk_gives_limb_c",
    ),
    (
        "return required instead of optional_under_firds_safe_harbour in mar14_non_fx_pick",
        "        case False{}:\n          Assessment{regime, OptionalUnderFirdsSafeHarbour{}, primary_basis, imm_only, False{}}",
        "        case False{}:\n          Assessment{regime, Required{}, primary_basis, imm_only, False{}}",
        "firds_t7_safe_harbour_positive",
    ),
    (
        "ignore unconfirmed index check in continuing_nexus_all",
        "Bool.or(Bool.or(limb_c_idx_cont(gib_flex, os_pre28, u), underlying_index_unconfirmed(u)), limb_c_bsk_cont(gib_flex, os_pre28, u))",
        "Bool.or(limb_c_idx_cont(gib_flex, os_pre28, u), limb_c_bsk_cont(gib_flex, os_pre28, u))",
        "unconfirmed_index_blocks_eu_relief_default",
    ),
    (
        "ignore Reading 7 os_pre28 in cont_qualifies",
        "def cont_qualifies(gib_flex: Bool, os_pre28: Bool, v: Venues) -> Bool:\n  venue_matches(os_pre28, Bool.not(gib_flex), False{}, v)",
        "def cont_qualifies(gib_flex: Bool, os_pre28: Bool, v: Venues) -> Bool:\n  venue_matches(True{}, Bool.not(gib_flex), False{}, v)",
        "cont_qualifies_respects_reading_7",
    ),
]
