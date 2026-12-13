# UK transaction reporting instrument scope under UK MiFIR Article 26(2), RAO Article 89,
# FCA Market Watch 65 and 70, FCA PS26/15 (FCA 2026/52 Glossary and MAR 14), and FCA CP26/34
# (draft MAR TP 5), covering UTC execution dates from 1 January 2021 onward.
#
# README.md quotes the primary legal texts beside each part, lists all nine switchable
# readings, and states what is left out. This is not legal advice.

import Base
import ../../base/DATE.bend as D

# Input types
# -----------

type Venues is Data:
  Venues{
    uk_trading_venue: Bool,
    uk_overseas_mtf_otf: Bool,
    gibraltar_trading_venue: Bool,
    eu_trading_venue: Bool
  }

type VenueList is Data:
  VNil{}
  VCons{head: Venues, tail: VenueList}

type Underlying is Data:
  NoUnderlying{}
  SingleChain{immediate: Venues, deeper: VenueList}
  InstrumentIndex{constituents: VenueList, constituents_confirmed: Bool}
  Basket{constituents: VenueList}

type FirdsAbsence is Data:
  FirdsAbsence{
    instrument_absent_t7: Bool,
    underlying_or_ref_absent_t7: Bool
  }

type InstrumentFlags is Data:
  InstrumentFlags{
    is_fx_derivative: Bool,
    is_crypto_derivative: Bool,
    is_article_89_fractional_right: Bool,
    fractional_ref_venues: Venues,
    fractional_ref_admission_requested: Venues
  }

type DirectStatus is Data:
  DirectStatus{
    traded_or_admitted: Venues,
    admission_requested: Venues,
    totv_match: Venues
  }

type Flexibility is Data:
  Flexibility{
    eu_only: Bool,
    fx: Bool,
    index_over_reporting: Bool
  }

type Readings is Data:
  Readings{
    gibraltar_in_2026_flexibility: Bool,
    apply_firds_t7_safe_harbour: Bool,
    mar14_admission_requested_optional: Bool,
    uk_overseas_mtf_otf_pre_2028: Bool,
    pre_2028_fractional_in_scope: Bool,
    mar14_confirmed_zero_index_optional: Bool,
    fx_relief_requires_same_txn_emir: Bool,
    eu_relief_covers_otc_underlyings: Bool,
    eu_relief_blocked_by_other_uk_limb: Bool
  }

def default_readings() -> Readings:
  Readings{
    False{},
    True{},
    True{},
    False{},
    False{},
    False{},
    True{},
    False{},
    True{}
  }

type Context is Data:
  Context{
    trade_date: D.Date,
    flexibility: Flexibility,
    subject_to_uk_emir: Bool,
    uk_emir_reported_same_txn: Bool,
    readings: Readings
  }

type Case is Data:
  Case{
    context: Context,
    flags: InstrumentFlags,
    direct: DirectStatus,
    underlying: Underlying,
    firds: FirdsAbsence
  }

# Output types
# ------------

type Regime is Data:
  UkMiFirStrict{}
  UkMiFirWithFlexibility{}
  Mar14{}

type Status is Data:
  Required{}
  NotRequired{}
  ReliefUnderSupervisoryFlexibility{}
  OptionalVoluntaryReporting{}
  OptionalUnderFirdsSafeHarbour{}
  IndeterminateMustConfirm{}
  IndeterminateConfirmOrVoluntaryReport{}
  IndeterminatePre2028Fractional{}

type Basis is Data:
  LimbADirectVenue{}
  LimbAAdmissionRequested{}
  LimbAOtcTotvMatch{}
  LimbBImmediateUnderlying{}
  LimbCIndex{}
  LimbCBasket{}
  LimbDFractionalRight{}
  ExcludedFxDerivative{}
  OutOfScope{}

type Assessment is Data:
  Assessment{
    regime: Regime,
    status: Status,
    basis: Basis,
    immediate_underlying_only_applied: Bool,
    uk_emir_fx_gate_triggered: Bool
  }

# Regime determination
# --------------------

def flex_start() -> D.Date:
  D.Date{2026n, 8n, 3n}

def mar14_start() -> D.Date:
  D.Date{2028n, 4n, 3n}

def any_flexibility(f: Flexibility) -> Bool:
  match f:
    case Flexibility{eu_only, fx, index_over_reporting}:
      Bool.or(eu_only, Bool.or(fx, index_over_reporting))

def pick_regime(is_mar14_date: Bool, is_flex_date: Bool, any_flex: Bool) -> Regime:
  match is_mar14_date is_flex_date any_flex:
    case True{} _ _:
      Mar14{}
    case False{} True{} True{}:
      UkMiFirWithFlexibility{}
    case _ _ _:
      UkMiFirStrict{}

def determine_regime(+trade_date: D.Date, f: Flexibility) -> Regime:
  pick_regime(D.no_later(mar14_start(), trade_date), D.no_later(flex_start(), trade_date), any_flexibility(f))

def is_mar14(r: Regime) -> Bool:
  match r:
    case Mar14{}:
      True{}
    case UkMiFirWithFlexibility{}:
      False{}
    case UkMiFirStrict{}:
      False{}

# Venue qualification & continuing UK/Gibraltar nexus
# ---------------------------------------------------

def venue_matches(use_os: Bool, use_gib: Bool, use_eu: Bool, v: Venues) -> Bool:
  match v:
    case Venues{uk, os, gib, eu}:
      Bool.or(uk, Bool.or(Bool.and(use_os, os), Bool.or(Bool.and(use_gib, gib), Bool.and(use_eu, eu))))

def any_venue_matches(+use_os: Bool, +use_gib: Bool, +use_eu: Bool, xs: VenueList) -> Bool:
  match xs:
    case VNil{}:
      False{}
    case VCons{x, rest}:
      Bool.or(venue_matches(use_os, use_gib, use_eu, x), any_venue_matches(use_os, use_gib, use_eu, rest))

def strict_use_os(mar14: Bool, overseas_pre28: Bool) -> Bool:
  match mar14:
    case True{}:
      True{}
    case False{}:
      overseas_pre28

def strict_use_gib(mar14: Bool) -> Bool:
  match mar14:
    case True{}:
      False{}
    case False{}:
      True{}

def strict_use_eu(mar14: Bool) -> Bool:
  match mar14:
    case True{}:
      False{}
    case False{}:
      True{}

def strict_qualifies(+mar14: Bool, overseas_pre28: Bool, v: Venues) -> Bool:
  venue_matches(strict_use_os(mar14, overseas_pre28), strict_use_gib(mar14), strict_use_eu(mar14), v)

def any_strict_qualifies(+mar14: Bool, overseas_pre28: Bool, xs: VenueList) -> Bool:
  any_venue_matches(strict_use_os(mar14, overseas_pre28), strict_use_gib(mar14), strict_use_eu(mar14), xs)

def cont_qualifies(gib_flex: Bool, os_pre28: Bool, v: Venues) -> Bool:
  venue_matches(os_pre28, Bool.not(gib_flex), False{}, v)

def any_cont_qualifies(gib_flex: Bool, os_pre28: Bool, xs: VenueList) -> Bool:
  any_venue_matches(os_pre28, Bool.not(gib_flex), False{}, xs)

# Limb predicates & primary basis selection
# -----------------------------------------

def first_true_basis(m_a_dir: Bool, m_a_req: Bool, m_a_totv: Bool, m_b: Bool, m_c_idx: Bool, m_c_bsk: Bool, m_d: Bool) -> Basis:
  match m_a_dir m_a_req m_a_totv m_b m_c_idx m_c_bsk m_d:
    case True{} _ _ _ _ _ _:
      LimbADirectVenue{}
    case False{} True{} _ _ _ _ _:
      LimbAAdmissionRequested{}
    case False{} False{} True{} _ _ _ _:
      LimbAOtcTotvMatch{}
    case False{} False{} False{} True{} _ _ _:
      LimbBImmediateUnderlying{}
    case False{} False{} False{} False{} True{} _ _:
      LimbCIndex{}
    case False{} False{} False{} False{} False{} True{} _:
      LimbCBasket{}
    case False{} False{} False{} False{} False{} False{} True{}:
      LimbDFractionalRight{}
    case _ _ _ _ _ _ _:
      OutOfScope{}

def underlying_single_chain(u: Underlying) -> Bool:
  match u:
    case SingleChain{imm, deeper}:
      True{}
    case _:
      False{}

def underlying_index_unconfirmed(u: Underlying) -> Bool:
  match u:
    case InstrumentIndex{cs, conf}:
      Bool.not(conf)
    case _:
      False{}

def underlying_is_index(u: Underlying) -> Bool:
  match u:
    case InstrumentIndex{cs, conf}:
      True{}
    case _:
      False{}

def limb_b_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case SingleChain{imm, deeper}:
      strict_qualifies(mar14, overseas_pre28, imm)
    case _:
      False{}

def limb_c_idx_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case InstrumentIndex{cs, conf}:
      any_strict_qualifies(mar14, overseas_pre28, cs)
    case _:
      False{}

def limb_c_bsk_strict(mar14: Bool, overseas_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case Basket{cs}:
      any_strict_qualifies(mar14, overseas_pre28, cs)
    case _:
      False{}

def limb_d_strict(+mar14: Bool, +overseas_pre28: Bool, fl: InstrumentFlags) -> Bool:
  match fl:
    case InstrumentFlags{fx, crypto, is_art89, ref_v, ref_req}:
      Bool.and(is_art89, Bool.or(strict_qualifies(mar14, overseas_pre28, ref_v), strict_qualifies(mar14, overseas_pre28, ref_req)))

# Step 5: Out-of-scope resolution
# -------------------------------

def out_of_scope_status(regime: Regime, index_over: Bool, zero_idx_opt: Bool, fx_carveout: Bool, is_idx: Bool, unconf: Bool) -> Status:
  match regime index_over zero_idx_opt fx_carveout is_idx unconf:
    case Mar14{} _ _ True{} _ _:
      NotRequired{}
    case Mar14{} _ _ False{} False{} _:
      NotRequired{}
    case Mar14{} _ _ False{} True{} True{}:
      IndeterminateConfirmOrVoluntaryReport{}
    case Mar14{} _ True{} False{} True{} False{}:
      OptionalVoluntaryReporting{}
    case Mar14{} _ False{} False{} True{} False{}:
      NotRequired{}
    case UkMiFirStrict{} _ _ _ True{} True{}:
      IndeterminateMustConfirm{}
    case UkMiFirWithFlexibility{} True{} _ _ True{} True{}:
      IndeterminateConfirmOrVoluntaryReport{}
    case UkMiFirWithFlexibility{} False{} _ _ True{} True{}:
      IndeterminateMustConfirm{}
    case UkMiFirWithFlexibility{} True{} _ _ True{} False{}:
      OptionalVoluntaryReporting{}
    case UkMiFirWithFlexibility{} False{} _ _ True{} False{}:
      NotRequired{}
    case _ _ _ _ _ _:
      NotRequired{}

# Branch A: MAR 14 resolution (strongest status across all matching limbs)
# ------------------------------------------------------------------------

def mar14_non_fx_pick(regime: Regime, primary_basis: Basis, req_basis: Basis, unconf_idx: Bool, vol_a_req: Bool, imm_only: Bool) -> Assessment:
  match req_basis:
    case OutOfScope{}:
      match unconf_idx:
        case True{}:
          Assessment{regime, IndeterminateConfirmOrVoluntaryReport{}, primary_basis, imm_only, False{}}
        case False{}:
          match vol_a_req:
            case True{}:
              Assessment{regime, OptionalVoluntaryReporting{}, LimbAAdmissionRequested{}, imm_only, False{}}
            case False{}:
              Assessment{regime, OptionalUnderFirdsSafeHarbour{}, primary_basis, imm_only, False{}}
    case _:
      Assessment{regime, Required{}, req_basis, imm_only, False{}}

def resolve_mar14_in_scope(
  regime: Regime,
  primary_basis: Basis,
  +m_a_dir: Bool,
  +m_a_req: Bool,
  m_a_totv: Bool,
  m_b: Bool,
  m_c_idx: Bool,
  m_c_bsk: Bool,
  m_d: Bool,
  +firds_safe: Bool,
  +adm_opt: Bool,
  firds: FirdsAbsence,
  fx_carveout: Bool,
  imm_only: Bool,
  unconf_idx: Bool
) -> Assessment:
  match firds fx_carveout:
    case _ True{}:
      Assessment{regime, NotRequired{}, ExcludedFxDerivative{}, imm_only, False{}}
    case FirdsAbsence{+inst_abs, +ref_abs} False{}:
      mar14_non_fx_pick(
        regime,
        primary_basis,
        first_true_basis(
          Bool.and(m_a_dir, Bool.not(Bool.and(firds_safe, inst_abs))),
          Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(adm_opt, inst_abs))),
          m_a_totv,
          Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs))),
          Bool.and(m_c_idx, Bool.not(Bool.and(firds_safe, ref_abs))),
          Bool.and(m_c_bsk, Bool.not(Bool.and(firds_safe, ref_abs))),
          Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))
        ),
        unconf_idx,
        Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(adm_opt, inst_abs)),
        imm_only
      )

# Branch C: Supervisory flexibility helpers
# -----------------------------------------

def limb_b_cont(gib_flex: Bool, os_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case SingleChain{imm, deeper}:
      cont_qualifies(gib_flex, os_pre28, imm)
    case _:
      False{}

def limb_c_idx_cont(gib_flex: Bool, os_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case InstrumentIndex{cs, conf}:
      any_cont_qualifies(gib_flex, os_pre28, cs)
    case _:
      False{}

def limb_c_bsk_cont(gib_flex: Bool, os_pre28: Bool, u: Underlying) -> Bool:
  match u:
    case Basket{cs}:
      any_cont_qualifies(gib_flex, os_pre28, cs)
    case _:
      False{}

def limb_d_cont(+gib_flex: Bool, +os_pre28: Bool, fl: InstrumentFlags) -> Bool:
  match fl:
    case InstrumentFlags{fx, crypto, is_art89, ref_v, ref_req}:
      Bool.and(is_art89, Bool.or(cont_qualifies(gib_flex, os_pre28, ref_v), cont_qualifies(gib_flex, os_pre28, ref_req)))

def continuing_nexus_primary(gib_flex: Bool, os_pre28: Bool, b: Basis, d: DirectStatus, u: Underlying, fl: InstrumentFlags) -> Bool:
  match b:
    case LimbADirectVenue{}:
      match d:
        case DirectStatus{traded, req, totv}:
          cont_qualifies(gib_flex, os_pre28, traded)
    case LimbAAdmissionRequested{}:
      match d:
        case DirectStatus{traded, req, totv}:
          cont_qualifies(gib_flex, os_pre28, req)
    case LimbAOtcTotvMatch{}:
      match d:
        case DirectStatus{traded, req, totv}:
          cont_qualifies(gib_flex, os_pre28, totv)
    case LimbBImmediateUnderlying{}:
      limb_b_cont(gib_flex, os_pre28, u)
    case LimbCIndex{}:
      limb_c_idx_cont(gib_flex, os_pre28, u)
    case LimbCBasket{}:
      limb_c_bsk_cont(gib_flex, os_pre28, u)
    case LimbDFractionalRight{}:
      limb_d_cont(gib_flex, os_pre28, fl)
    case _:
      False{}

def continuing_nexus_all(+gib_flex: Bool, +os_pre28: Bool, frac_pre28: Bool, d: DirectStatus, +u: Underlying, fl: InstrumentFlags) -> Bool:
  match d:
    case DirectStatus{traded, req, totv}:
      Bool.or(
        Bool.or(cont_qualifies(gib_flex, os_pre28, traded), Bool.or(cont_qualifies(gib_flex, os_pre28, req), cont_qualifies(gib_flex, os_pre28, totv))),
        Bool.or(
          Bool.or(limb_b_cont(gib_flex, os_pre28, u), Bool.or(Bool.or(limb_c_idx_cont(gib_flex, os_pre28, u), underlying_index_unconfirmed(u)), limb_c_bsk_cont(gib_flex, os_pre28, u))),
          Bool.and(frac_pre28, limb_d_cont(gib_flex, os_pre28, fl))
        )
      )

def has_continuing_nexus(eu_blk: Bool, gib_flex: Bool, os_pre28: Bool, frac_pre28: Bool, primary_basis: Basis, d: DirectStatus, u: Underlying, fl: InstrumentFlags) -> Bool:
  match eu_blk:
    case True{}:
      continuing_nexus_all(gib_flex, os_pre28, frac_pre28, d, u, fl)
    case False{}:
      continuing_nexus_primary(gib_flex, os_pre28, primary_basis, d, u, fl)

def is_direct_or_totv_basis(b: Basis) -> Bool:
  match b:
    case LimbADirectVenue{}:
      True{}
    case LimbAOtcTotvMatch{}:
      True{}
    case _:
      False{}

def is_otc_underlying_basis(b: Basis) -> Bool:
  match b:
    case LimbBImmediateUnderlying{}:
      True{}
    case LimbCIndex{}:
      True{}
    case LimbCBasket{}:
      True{}
    case _:
      False{}

def is_index_basis(b: Basis) -> Bool:
  match b:
    case LimbCIndex{}:
      True{}
    case _:
      False{}

def pick_flex_in_scope(
  regime: Regime,
  primary_basis: Basis,
  eu_relieved: Bool,
  fx_relieved: Bool,
  emir_ok: Bool,
  imm_only: Bool
) -> Assessment:
  match eu_relieved fx_relieved emir_ok:
    case True{} _ _:
      Assessment{regime, ReliefUnderSupervisoryFlexibility{}, primary_basis, imm_only, False{}}
    case False{} True{} True{}:
      Assessment{regime, ReliefUnderSupervisoryFlexibility{}, primary_basis, imm_only, True{}}
    case False{} True{} False{}:
      Assessment{regime, Required{}, primary_basis, imm_only, True{}}
    case _ _ _:
      Assessment{regime, Required{}, primary_basis, imm_only, False{}}

# Branch dispatch
# ---------------

def pick_strict_in_scope(primary_basis: Basis, frac_pre28: Bool, imm_only: Bool) -> Assessment:
  match primary_basis frac_pre28:
    case LimbDFractionalRight{} False{}:
      Assessment{UkMiFirStrict{}, IndeterminatePre2028Fractional{}, LimbDFractionalRight{}, imm_only, False{}}
    case _ _:
      Assessment{UkMiFirStrict{}, Required{}, primary_basis, imm_only, False{}}

def pick_flex_branch(
  +primary_basis: Basis,
  +frac_pre28: Bool,
  f_eu: Bool,
  f_fx: Bool,
  eu_blk: Bool,
  gib_flex: Bool,
  os_pre28: Bool,
  eu_otc: Bool,
  fx_same: Bool,
  subj_emir: Bool,
  same_txn_emir: Bool,
  fx_carveout: Bool,
  dir: DirectStatus,
  +u: Underlying,
  fl: InstrumentFlags,
  imm_only: Bool
) -> Assessment:
  match primary_basis frac_pre28:
    case LimbDFractionalRight{} False{}:
      Assessment{UkMiFirWithFlexibility{}, IndeterminatePre2028Fractional{}, LimbDFractionalRight{}, imm_only, False{}}
    case _ _:
      pick_flex_in_scope(
        UkMiFirWithFlexibility{},
        primary_basis,
        Bool.and(
          f_eu,
          Bool.and(
            Bool.not(has_continuing_nexus(eu_blk, gib_flex, os_pre28, frac_pre28, primary_basis, dir, u, fl)),
            Bool.or(
              is_direct_or_totv_basis(primary_basis),
              Bool.and(
                eu_otc,
                Bool.and(
                  is_otc_underlying_basis(primary_basis),
                  Bool.not(Bool.and(is_index_basis(primary_basis), underlying_index_unconfirmed(u)))
                )
              )
            )
          )
        ),
        Bool.and(fx_carveout, f_fx),
        Bool.and(subj_emir, Bool.or(Bool.not(fx_same), same_txn_emir)),
        imm_only
      )

def resolve_in_scope(
  regime: Regime,
  primary_basis: Basis,
  m_a_dir: Bool,
  m_a_req: Bool,
  m_a_totv: Bool,
  m_b: Bool,
  m_c_idx: Bool,
  m_c_bsk: Bool,
  m_d: Bool,
  flex: Flexibility,
  subj_emir: Bool,
  same_txn_emir: Bool,
  r: Readings,
  dir: DirectStatus,
  u: Underlying,
  fl: InstrumentFlags,
  firds: FirdsAbsence,
  fx_carveout: Bool,
  imm_only: Bool
) -> Assessment:
  match regime flex r:
    case Mar14{} _ Readings{gib_flex, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx_opt, fx_same, eu_otc, eu_blk}:
      resolve_mar14_in_scope(Mar14{}, primary_basis, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, firds_safe, adm_opt, firds, fx_carveout, imm_only, underlying_index_unconfirmed(u))
    case UkMiFirStrict{} _ Readings{gib_flex, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx_opt, fx_same, eu_otc, eu_blk}:
      pick_strict_in_scope(primary_basis, frac_pre28, imm_only)
    case UkMiFirWithFlexibility{} Flexibility{f_eu, f_fx, f_idx} Readings{gib_flex, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx_opt, fx_same, eu_otc, eu_blk}:
      pick_flex_branch(primary_basis, frac_pre28, f_eu, f_fx, eu_blk, gib_flex, os_pre28, eu_otc, fx_same, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only)

def assess_after_basis(
  +regime: Regime,
  primary_basis: Basis,
  m_a_dir: Bool,
  m_a_req: Bool,
  m_a_totv: Bool,
  m_b: Bool,
  m_c_idx: Bool,
  m_c_bsk: Bool,
  m_d: Bool,
  flex: Flexibility,
  subj_emir: Bool,
  same_txn_emir: Bool,
  r: Readings,
  dir: DirectStatus,
  +u: Underlying,
  fl: InstrumentFlags,
  firds: FirdsAbsence,
  fx_carveout: Bool,
  imm_only: Bool
) -> Assessment:
  match primary_basis flex r:
    case OutOfScope{} Flexibility{f_eu, f_fx, f_idx} Readings{gib_flex, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx_opt, fx_same, eu_otc, eu_blk}:
      Assessment{
        regime,
        out_of_scope_status(regime, f_idx, zero_idx_opt, fx_carveout, underlying_is_index(u), underlying_index_unconfirmed(u)),
        OutOfScope{},
        imm_only,
        False{}
      }
    case _ _ _:
      resolve_in_scope(regime, primary_basis, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)

def assess_with_matches(
  regime: Regime,
  +m_a_dir: Bool,
  +m_a_req: Bool,
  +m_a_totv: Bool,
  +m_b: Bool,
  +m_c_idx: Bool,
  +m_c_bsk: Bool,
  +m_d: Bool,
  flex: Flexibility,
  subj_emir: Bool,
  same_txn_emir: Bool,
  r: Readings,
  dir: DirectStatus,
  +u: Underlying,
  fl: InstrumentFlags,
  firds: FirdsAbsence,
  fx_carveout: Bool
) -> Assessment:
  assess_after_basis(
    regime,
    first_true_basis(m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d),
    m_a_dir,
    m_a_req,
    m_a_totv,
    m_b,
    m_c_idx,
    m_c_bsk,
    m_d,
    flex,
    subj_emir,
    same_txn_emir,
    r,
    dir,
    u,
    fl,
    firds,
    fx_carveout,
    Bool.and(underlying_single_chain(u), Bool.not(Bool.or(m_a_dir, Bool.or(m_a_req, m_a_totv))))
  )

def assess_in_regime(+regime: Regime, +c: Case) -> Assessment:
  match c:
    case Case{Context{trade_date, +flex, subj_emir, same_txn_emir, +r}, +fl, +dir, +u, firds}:
      match r fl dir:
        case Readings{gib_flex, firds_safe, adm_opt, +os_pre28, frac_pre28, zero_idx_opt, fx_same, eu_otc, eu_blk} InstrumentFlags{fx, crypto, is_art89, ref_v, ref_req} DirectStatus{traded, req, totv}:
          assess_with_matches(
            regime,
            strict_qualifies(is_mar14(regime), os_pre28, traded),
            strict_qualifies(is_mar14(regime), os_pre28, req),
            strict_qualifies(is_mar14(regime), os_pre28, totv),
            limb_b_strict(is_mar14(regime), os_pre28, u),
            limb_c_idx_strict(is_mar14(regime), os_pre28, u),
            limb_c_bsk_strict(is_mar14(regime), os_pre28, u),
            limb_d_strict(is_mar14(regime), os_pre28, fl),
            flex,
            subj_emir,
            same_txn_emir,
            r,
            dir,
            u,
            fl,
            firds,
            Bool.and(fx, Bool.not(crypto))
          )

def assess(+c: Case) -> Assessment:
  match c:
    case Case{Context{trade_date, +flex, subj_emir, same_txn_emir, r}, fl, dir, u, firds}:
      assess_in_regime(determine_regime(trade_date, flex), c)
