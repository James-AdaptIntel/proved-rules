# Formal claims stated over MODEL.bend. Every claim is open here and proved in PROOF.bend,
# then rechecked with Lean via bend PROOF.bend --verdict. Read alongside README.md.
# Fixed statutory and policy dates are written literally here: 2026-08-03 and 2028-04-03.

import Base
import ./MODEL.bend as M
import ../../base/DATE.bend as D

# Literal boundaries & reference constructors
# -------------------------------------------

def flex_date_lit() -> D.Date:
  D.Date{2026n, 8n, 3n}

def mar14_date_lit() -> D.Date:
  D.Date{2028n, 4n, 3n}

def empty_venues() -> M.Venues:
  M.Venues{False{}, False{}, False{}, False{}}

def uk_venues() -> M.Venues:
  M.Venues{True{}, False{}, False{}, False{}}

def uk_os_venues() -> M.Venues:
  M.Venues{False{}, True{}, False{}, False{}}

def gib_venues() -> M.Venues:
  M.Venues{False{}, False{}, True{}, False{}}

def eu_venues() -> M.Venues:
  M.Venues{False{}, False{}, False{}, True{}}

def empty_direct() -> M.DirectStatus:
  M.DirectStatus{empty_venues(), empty_venues(), empty_venues()}

def no_flex() -> M.Flexibility:
  M.Flexibility{False{}, False{}, False{}}

def non_frac_flags(fx: Bool, crypto: Bool) -> M.InstrumentFlags:
  M.InstrumentFlags{fx, crypto, False{}, empty_venues(), empty_venues()}

# Projection helpers
# ------------------

def assess_regime(a: M.Assessment) -> M.Regime:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      reg

def assess_status(a: M.Assessment) -> M.Status:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      st

def assess_basis(a: M.Assessment) -> M.Basis:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      bas

def assess_imm_only(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      imm

def assess_fx_gate(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      gate

# Independent predicates for laws
# -------------------------------

def regime_is_mar14(r: M.Regime) -> Bool:
  match r:
    case M.Mar14{}:
      True{}
    case _:
      False{}

def regime_is_strict(r: M.Regime) -> Bool:
  match r:
    case M.UkMiFirStrict{}:
      True{}
    case _:
      False{}

def regime_is_flex(r: M.Regime) -> Bool:
  match r:
    case M.UkMiFirWithFlexibility{}:
      True{}
    case _:
      False{}

def status_is_required(st: M.Status) -> Bool:
  match st:
    case M.Required{}:
      True{}
    case _:
      False{}

def status_is_not_required(st: M.Status) -> Bool:
  match st:
    case M.NotRequired{}:
      True{}
    case _:
      False{}

def status_is_relief(st: M.Status) -> Bool:
  match st:
    case M.ReliefUnderSupervisoryFlexibility{}:
      True{}
    case _:
      False{}

def status_is_voluntary(st: M.Status) -> Bool:
  match st:
    case M.OptionalVoluntaryReporting{}:
      True{}
    case _:
      False{}

def status_is_ind_must(st: M.Status) -> Bool:
  match st:
    case M.IndeterminateMustConfirm{}:
      True{}
    case _:
      False{}

def status_is_ind_conf_vol(st: M.Status) -> Bool:
  match st:
    case M.IndeterminateConfirmOrVoluntaryReport{}:
      True{}
    case _:
      False{}

def status_is_optional_firds(st: M.Status) -> Bool:
  match st:
    case M.OptionalUnderFirdsSafeHarbour{}:
      True{}
    case _:
      False{}

def basis_is_totv(b: M.Basis) -> Bool:
  match b:
    case M.LimbAOtcTotvMatch{}:
      True{}
    case _:
      False{}

def basis_is_out_of_scope(b: M.Basis) -> Bool:
  match b:
    case M.OutOfScope{}:
      True{}
    case _:
      False{}

def basis_is_limb_b(b: M.Basis) -> Bool:
  match b:
    case M.LimbBImmediateUnderlying{}:
      True{}
    case _:
      False{}

def basis_is_limb_c_basket(b: M.Basis) -> Bool:
  match b:
    case M.LimbCBasket{}:
      True{}
    case _:
      False{}

def fx_gate_check(subj: Bool, fx_same: Bool, same: Bool, st: M.Status) -> Bool:
  match st:
    case M.ReliefUnderSupervisoryFlexibility{}:
      Bool.and(subj, Bool.or(Bool.not(fx_same), same))
    case M.Required{}:
      Bool.not(Bool.and(subj, Bool.or(Bool.not(fx_same), same)))
    case _:
      False{}

def frac_strict_check(is_m14: Bool, st: M.Status) -> Bool:
  match st:
    case M.Required{}:
      is_m14
    case M.IndeterminatePre2028Fractional{}:
      Bool.not(is_m14)
    case _:
      False{}

def is_uk_or_os_venue(v: M.Venues) -> Bool:
  match v:
    case M.Venues{uk, os, gib, eu}:
      Bool.or(uk, os)

def all_venues_non_uk(xs: M.VenueList) -> Bool:
  match xs:
    case M.VNil{}:
      True{}
    case M.VCons{v, rest}:
      Bool.and(Bool.not(is_uk_or_os_venue(v)), all_venues_non_uk(rest))

def all_direct_non_uk(d: M.DirectStatus) -> Bool:
  match d:
    case M.DirectStatus{traded, req, totv}:
      Bool.and(Bool.not(is_uk_or_os_venue(traded)), Bool.and(Bool.not(is_uk_or_os_venue(req)), Bool.not(is_uk_or_os_venue(totv))))

def all_underlying_non_uk(u: M.Underlying) -> Bool:
  match u:
    case M.NoUnderlying{}:
      True{}
    case M.SingleChain{imm, deeper}:
      Bool.not(is_uk_or_os_venue(imm))
    case M.InstrumentIndex{cs, conf}:
      all_venues_non_uk(cs)
    case M.Basket{cs}:
      all_venues_non_uk(cs)

def all_flags_non_uk(fl: M.InstrumentFlags) -> Bool:
  match fl:
    case M.InstrumentFlags{fx, crypto, is_art89, ref_v, ref_req}:
      Bool.and(Bool.not(is_uk_or_os_venue(ref_v)), Bool.not(is_uk_or_os_venue(ref_req)))

def venue_list_snoc(xs: M.VenueList, x: M.Venues) -> M.VenueList:
  match xs:
    case M.VNil{}:
      M.VCons{x, M.VNil{}}
    case M.VCons{h, t}:
      M.VCons{h, venue_list_snoc(t, x)}

def venue_list_reverse(xs: M.VenueList) -> M.VenueList:
  match xs:
    case M.VNil{}:
      M.VNil{}
    case M.VCons{h, t}:
      venue_list_snoc(venue_list_reverse(t), h)

def status_allowed_in_strict(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      match st:
        case M.ReliefUnderSupervisoryFlexibility{}:
          False{}
        case M.OptionalVoluntaryReporting{}:
          False{}
        case M.OptionalUnderFirdsSafeHarbour{}:
          False{}
        case M.IndeterminateConfirmOrVoluntaryReport{}:
          False{}
        case _:
          True{}

def status_allowed_in_flex(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      match st:
        case M.OptionalUnderFirdsSafeHarbour{}:
          False{}
        case _:
          True{}

def status_allowed_in_mar14(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      match st:
        case M.ReliefUnderSupervisoryFlexibility{}:
          False{}
        case M.IndeterminateMustConfirm{}:
          False{}
        case M.IndeterminatePre2028Fractional{}:
          False{}
        case _:
          True{}

def status_is_consistent_with_regime(a: M.Assessment) -> Bool:
  match a:
    case M.Assessment{reg, st, bas, imm, gate}:
      match reg:
        case M.UkMiFirStrict{}:
          status_allowed_in_strict(M.Assessment{M.UkMiFirStrict{}, st, bas, imm, gate})
        case M.UkMiFirWithFlexibility{}:
          status_allowed_in_flex(M.Assessment{M.UkMiFirWithFlexibility{}, st, bas, imm, gate})
        case M.Mar14{}:
          status_allowed_in_mar14(M.Assessment{M.Mar14{}, st, bas, imm, gate})

def is_excluded_fx_basis(b: M.Basis) -> Bool:
  match b:
    case M.ExcludedFxDerivative{}:
      True{}
    case _:
      False{}

# Law 1: Market Watch 65 immediate-underlying invariance
# --------------------------------------------------------

law immediate_underlying_invariance:
  for +ctx: M.Context
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +imm: M.Venues
  for d1: M.VenueList
  for d2: M.VenueList
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{ctx, fl, dir, M.SingleChain{imm, d1}, firds}) == M.assess(M.Case{ctx, fl, dir, M.SingleChain{imm, d2}, firds}) : M.Assessment}

# Law 2: Direct limb (a) positive (UK trading venue, non-FX, FIRDS present)
# -------------------------------------------------------------------------

law direct_limb_a_positive_status:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +os: Bool
  for +gib: Bool
  for +eu: Bool
  for +req: M.Venues
  for +totv: M.Venues
  for +u: M.Underlying
  for +ref_abs: Bool
  {assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, M.FirdsAbsence{False{}, ref_abs}})) == M.Required{} : M.Status}

law direct_limb_a_positive_basis:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +os: Bool
  for +gib: Bool
  for +eu: Bool
  for +req: M.Venues
  for +totv: M.Venues
  for +u: M.Underlying
  for +ref_abs: Bool
  {assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, M.FirdsAbsence{False{}, ref_abs}})) == M.LimbADirectVenue{} : M.Basis}

# Law 3: Admission requested positive pre-2028 and optional/required flip under MAR 14
# ------------------------------------------------------------------------------------

law admission_requested_pre2028_positive:
  for +td: D.Date
  for +h: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +totv: M.Venues
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{empty_venues(), uk_venues(), totv}, u, firds})) == M.Required{} : M.Status}

law admission_requested_pre2028_witness:
  {assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, False{}}})) == M.Required{} : M.Status}

law admission_requested_mar14_optional_flip:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +ref_abs: Bool
  {Bool.and(
    status_is_voluntary(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, False{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

law admission_requested_mar14_witness:
  {Bool.and(
    status_is_voluntary(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, False{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.Readings{False{}, True{}, False{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, False{}}})))
  ) == True{} : Bool}

# Law 4: OTC TOTV match positive for UK and EU out-of-scope under MAR 14
# ---------------------------------------------------------------------

law totv_match_positive_uk:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{empty_venues(), empty_venues(), uk_venues()}, u, firds}))),
    basis_is_totv(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{empty_venues(), empty_venues(), uk_venues()}, u, firds})))
  ) == True{} : Bool}

law totv_match_mar14_eu_out_of_scope:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +fx: Bool
  for +crypto: Bool
  for +firds: M.FirdsAbsence
  {Bool.and(
    status_is_not_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(fx, crypto), M.DirectStatus{empty_venues(), empty_venues(), eu_venues()}, M.NoUnderlying{}, firds}))),
    basis_is_out_of_scope(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(fx, crypto), M.DirectStatus{empty_venues(), empty_venues(), eu_venues()}, M.NoUnderlying{}, firds})))
  ) == True{} : Bool}

law totv_match_mar14_witness:
  {assess_basis(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{empty_venues(), empty_venues(), eu_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})) == M.OutOfScope{} : M.Basis}

# Law 5: Limb (b) immediate underlying positive
# ---------------------------------------------

law limb_b_immediate_underlying_positive:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +deeper: M.VenueList
  for +inst_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.determine_regime(td, flex), M.Required{}, M.LimbBImmediateUnderlying{}, True{}, False{}} : M.Assessment}

# Law 6: Limb (c) index and basket positive
# -----------------------------------------

law limb_c_index_positive:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +cs: M.VenueList
  for +conf: Bool
  for +inst_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.InstrumentIndex{M.VCons{uk_venues(), cs}, conf}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.determine_regime(td, flex), M.Required{}, M.LimbCIndex{}, False{}, False{}} : M.Assessment}

law limb_c_basket_positive:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +cs: M.VenueList
  for +inst_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.Basket{M.VCons{uk_venues(), cs}}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.determine_regime(td, flex), M.Required{}, M.LimbCBasket{}, False{}, False{}} : M.Assessment}

# Law 7: Pre-2028 EU and Gibraltar positive under strict UK MiFIR
# ---------------------------------------------------------------

law pre_2028_eu_and_gibraltar_positive:
  for +td: D.Date
  for +h: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +firds: M.FirdsAbsence
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{gib_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, firds}))),
    Bool.and(
      status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, firds}))),
      Bool.and(
        status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.SingleChain{gib_venues(), M.VNil{}}, firds}))),
        status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.Basket{M.VCons{eu_venues(), M.VNil{}}}, firds})))
      )
    )
  ) == True{} : Bool}

law pre_2028_eu_and_gibraltar_witness:
  {status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2026n, 7n, 6n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{gib_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))) == True{} : Bool}

# Law 8: MAR 14 overseas-firm MTF/OTF positive across limbs (a)-(d)
# -----------------------------------------------------------------

law mar14_overseas_mtf_otf_positive:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +conf: Bool
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_os_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    Bool.and(
      status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{uk_os_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))),
      Bool.and(
        status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), empty_direct(), M.InstrumentIndex{M.VCons{uk_os_venues(), M.VNil{}}, conf}, M.FirdsAbsence{False{}, False{}}}))),
        status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, uk_os_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
      )
    )
  ) == True{} : Bool}

law mar14_overseas_mtf_otf_witness:
  {status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{uk_os_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))) == True{} : Bool}

# Law 9: Date-quantified regime determination
# -------------------------------------------

law date_before_flex_is_strict:
  for +td: D.Date
  for +h: {D.earlier(td, flex_date_lit()) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {assess_regime(M.assess(M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds})) == M.UkMiFirStrict{} : M.Regime}

law date_flex_window_is_flex_iff:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {regime_is_flex(assess_regime(M.assess(M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, r}, fl, dir, u, firds}))) == Bool.or(f_eu, Bool.or(f_fx, f_idx)) : Bool}

law date_mar14_is_mar14:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {assess_regime(M.assess(M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds})) == M.Mar14{} : M.Regime}

law date_regime_boundary_witnesses:
  {Bool.and(
    regime_is_strict(assess_regime(M.assess(M.Case{M.Context{D.Date{2026n, 8n, 2n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    Bool.and(
      regime_is_flex(assess_regime(M.assess(M.Case{M.Context{D.Date{2026n, 8n, 3n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
      Bool.and(
        regime_is_flex(assess_regime(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 2n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
        regime_is_mar14(assess_regime(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
      )
    )
  ) == True{} : Bool}

# Law 10: Status-regime exclusion invariants (all cases)
# -------------------------------------------------------

law status_regime_invariants:
  for +c: M.Case
  {status_is_consistent_with_regime(M.assess(c)) == True{} : Bool}

# Law 11: Strict mode FX stays Required
# --------------------------------------

law strict_mode_fx_stays_required:
  for +td: D.Date
  for +h: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +os: Bool
  for +gib: Bool
  for +eu: Bool
  for +req: M.Venues
  for +totv: M.Venues
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, r}, M.InstrumentFlags{True{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, firds}))) == True{} : Bool}

law strict_mode_fx_witness:
  {status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2026n, 7n, 6n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))) == True{} : Bool}

# Law 12: EU-only relief pre-empts UK-branch FX gate
# --------------------------------------------------

law eu_relief_preempts_uk_branch_fx_gate:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_idx: Bool
  for +same: Bool
  for +r: M.Readings
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{M.Context{td, M.Flexibility{True{}, True{}, f_idx}, False{}, same, r}, non_frac_flags(True{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.ReliefUnderSupervisoryFlexibility{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}

law eu_relief_preempts_fx_witness:
  {M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, True{}, False{}}, False{}, False{}, M.default_readings()}, non_frac_flags(True{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.ReliefUnderSupervisoryFlexibility{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}

# Law 13: UK-branch FX gate asymmetry (per-trade & firm-level EMIR switches)
# --------------------------------------------------------------------------

law uk_branch_fx_gate_asymmetry:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_eu: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {Bool.and(
    assess_fx_gate(M.assess(M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, u, firds})),
    fx_gate_check(subj, fx_same, same, assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, u, firds})))
  ) == True{} : Bool}

law uk_branch_fx_gate_witness:
  {Bool.and(
    assess_fx_gate(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{False{}, True{}, False{}}, True{}, False{}, M.default_readings()}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})),
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{False{}, True{}, False{}}, True{}, False{}, M.default_readings()}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 14: Multi-limb UK nexus blocks EU-only relief (default Reading 13)
# ----------------------------------------------------------------------

law multi_limb_uk_nexus_blocks_eu_relief:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +crypto: Bool
  for +deeper: M.VenueList
  for +firds: M.FirdsAbsence
  {status_is_required(assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, True{}}}, non_frac_flags(False{}, crypto), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), deeper}, firds}))) == True{} : Bool}

law multi_limb_uk_nexus_witness:
  {status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))) == True{} : Bool}

# Law 15: EU-relief OTC switch and unconfirmed index guard
# --------------------------------------------------------

law eu_relief_otc_switch_and_unconfirmed_index_guard:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +deeper: M.VenueList
  for +firds: M.FirdsAbsence
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, False{}, eu_blk}}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{eu_venues(), deeper}, firds}))),
    Bool.and(
      status_is_relief(assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{eu_venues(), deeper}, firds}))),
      status_is_required(assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, non_frac_flags(False{}, crypto), empty_direct(), M.InstrumentIndex{M.VCons{eu_venues(), M.VNil{}}, False{}}, firds})))
    )
  ) == True{} : Bool}

law eu_relief_otc_witness:
  {status_is_relief(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, True{}, True{}}}, non_frac_flags(False{}, False{}), empty_direct(), M.SingleChain{eu_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))) == True{} : Bool}

# Law 16: MAR 14 FX excluded iff matching a MAR 14 limb
# -----------------------------------------------------

law mar14_fx_excluded_when_in_scope_only:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +conf: Bool
  for +firds: M.FirdsAbsence
  {Bool.and(
    Bool.and(
      status_is_not_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, firds}))),
      is_excluded_fx_basis(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, firds})))
    ),
    Bool.and(
      status_is_not_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(True{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds}))),
      basis_is_out_of_scope(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(True{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds})))
    )
  ) == True{} : Bool}

law mar14_fx_excluded_witness:
  {Bool.and(
    is_excluded_fx_basis(assess_basis(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(True{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    basis_is_out_of_scope(assess_basis(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(True{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 17: Crypto-derivative precedence over FX carve-out and FX gate (all cases)
# ------------------------------------------------------------------------------

law crypto_never_fx_relieved_or_excluded:
  for +ctx: M.Context
  for +fx: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +firds: M.FirdsAbsence
  {Bool.and(
    Bool.not(is_excluded_fx_basis(assess_basis(M.assess(M.Case{ctx, M.InstrumentFlags{fx, True{}, art89, rv, rr}, dir, u, firds})))),
    Bool.not(assess_fx_gate(M.assess(M.Case{ctx, M.InstrumentFlags{fx, True{}, art89, rv, rr}, dir, u, firds})))
  ) == True{} : Bool}

# Law 18: MAR 14 EU and Gibraltar out of scope when no UK or UK-overseas venue
# ----------------------------------------------------------------------------

law mar14_eu_and_gibraltar_out_of_scope:
  for +td: D.Date
  for +hd: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +fl: M.InstrumentFlags
  for +hf: {all_flags_non_uk(fl) == True{} : Bool}
  for +dir: M.DirectStatus
  for +hdir: {all_direct_non_uk(dir) == True{} : Bool}
  for +u: M.Underlying
  for +hu: {all_underlying_non_uk(u) == True{} : Bool}
  for +firds: M.FirdsAbsence
  {status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}))) == False{} : Bool}

law mar14_eu_and_gibraltar_witness:
  {status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))) == False{} : Bool}

# Law 19: Basket order invariance and constituent prepend properties
# ------------------------------------------------------------------

law basket_order_invariance:
  for +ctx: M.Context
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +cs: M.VenueList
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{ctx, fl, dir, M.Basket{venue_list_reverse(cs)}, firds}) == M.assess(M.Case{ctx, fl, dir, M.Basket{cs}, firds}) : M.Assessment}

law basket_prepend_uk_gives_limb_c:
  for +ctx: M.Context
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for +cs: M.VenueList
  for +firds: M.FirdsAbsence
  {assess_basis(M.assess(M.Case{ctx, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, empty_direct(), M.Basket{M.VCons{uk_venues(), cs}}, firds})) == M.LimbCBasket{} : M.Basis}

law basket_prepend_empty_neutral:
  for +ctx: M.Context
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +cs: M.VenueList
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{ctx, fl, dir, M.Basket{M.VCons{empty_venues(), cs}}, firds}) == M.assess(M.Case{ctx, fl, dir, M.Basket{cs}, firds}) : M.Assessment}

# Law 20: Unconfirmed financial-instrument index invariants
# ---------------------------------------------------------

def all_venues_non_strict(+mar14: Bool, +os_pre28: Bool, xs: M.VenueList) -> Bool:
  match xs:
    case M.VNil{}:
      True{}
    case M.VCons{v, rest}:
      Bool.and(Bool.not(M.strict_qualifies(mar14, os_pre28, v)), all_venues_non_strict(mar14, os_pre28, rest))

def expected_unconfirmed_status(reg: M.Regime, idx_over: Bool, fx_carve: Bool) -> M.Status:
  match reg fx_carve:
    case M.Mar14{} True{}:
      M.NotRequired{}
    case M.Mar14{} False{}:
      M.IndeterminateConfirmOrVoluntaryReport{}
    case M.UkMiFirStrict{} _:
      M.IndeterminateMustConfirm{}
    case M.UkMiFirWithFlexibility{} _:
      match idx_over:
        case True{}:
          M.IndeterminateConfirmOrVoluntaryReport{}
        case False{}:
          M.IndeterminateMustConfirm{}

law unconfirmed_index_invariants:
  for +td: D.Date
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre28: Bool
  for +frac_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +fx: Bool
  for +crypto: Bool
  for +cs: M.VenueList
  for +hc: {all_venues_non_strict(M.is_mar14(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx})), os_pre28, cs) == True{} : Bool}
  for +firds: M.FirdsAbsence
  {assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(fx, crypto), empty_direct(), M.InstrumentIndex{cs, False{}}, firds})) == expected_unconfirmed_status(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), f_idx, Bool.and(fx, Bool.not(crypto))) : M.Status}

law unconfirmed_index_witness:
  {Bool.and(
    status_is_ind_must(assess_status(M.assess(M.Case{M.Context{D.Date{2026n, 7n, 6n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_ind_conf_vol(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 21: Confirmed-zero index vs basket across all regimes and switches
# ----------------------------------------------------------------------

def expected_confirmed_zero_index_status(reg: M.Regime, idx_over: Bool, zero_opt: Bool) -> M.Status:
  match reg idx_over zero_opt:
    case M.UkMiFirStrict{} _ _:
      M.NotRequired{}
    case M.UkMiFirWithFlexibility{} True{} _:
      M.OptionalVoluntaryReporting{}
    case M.UkMiFirWithFlexibility{} False{} _:
      M.NotRequired{}
    case M.Mar14{} _ True{}:
      M.OptionalVoluntaryReporting{}
    case M.Mar14{} _ False{}:
      M.NotRequired{}

law confirmed_zero_basket_not_required:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre28: Bool
  for +frac_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +cs: M.VenueList
  for +hc: {all_venues_non_strict(M.is_mar14(M.determine_regime(td, flex)), os_pre28, cs) == True{} : Bool}
  for +firds: M.FirdsAbsence
  {assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), empty_direct(), M.Basket{cs}, firds})) == M.NotRequired{} : M.Status}

law confirmed_zero_index_status:
  for +td: D.Date
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre28: Bool
  for +frac_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +cs: M.VenueList
  for +hc: {all_venues_non_strict(M.is_mar14(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx})), os_pre28, cs) == True{} : Bool}
  for +firds: M.FirdsAbsence
  {assess_status(M.assess(M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), empty_direct(), M.InstrumentIndex{cs, True{}}, firds})) == expected_confirmed_zero_index_status(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), f_idx, zero_idx) : M.Status}

law confirmed_zero_index_vs_basket_witness:
  {Bool.and(
    status_is_not_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{False{}, False{}, True{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.Basket{M.VCons{empty_venues(), M.VNil{}}}, M.FirdsAbsence{False{}, False{}}}))),
    Bool.and(
      status_is_voluntary(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{False{}, False{}, True{}}, True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.InstrumentIndex{M.VCons{empty_venues(), M.VNil{}}, True{}}, M.FirdsAbsence{False{}, False{}}}))),
      status_is_voluntary(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, True{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), empty_direct(), M.InstrumentIndex{M.VNil{}, True{}}, M.FirdsAbsence{False{}, False{}}})))
    )
  ) == True{} : Bool}

# Law 22: Fractional limb (d) pre-2028 indeterminate / required and MAR 14 required
# ---------------------------------------------------------------------------------

law fractional_limb_d_pre_and_post_2028:
  for +td: D.Date
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +inst_abs: Bool
  {Bool.and(
    frac_strict_check(M.is_mar14(M.determine_regime(td, no_flex())), assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, False{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, True{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}})))
  ) == True{} : Bool}

# Law 23: FIRDS T+7 per-limb flag specificity and switch off invariance
# ---------------------------------------------------------------------

law firds_t7_limb_b_unaffected_by_instrument_absent:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +deeper: M.VenueList
  {status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))) == True{} : Bool}

law firds_t7_off_ref_flag_irrelevant:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +os_pre28: Bool
  for +frac_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +inst_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{inst_abs, True{}}}) == M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{inst_abs, False{}}}) : M.Assessment}

law firds_t7_and_adm_opt_off_inst_flag_irrelevant:
  for +td: D.Date
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +os_pre28: Bool
  for +frac_pre28: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +ref_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, False{}, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{True{}, ref_abs}}) == M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, False{}, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{False{}, ref_abs}}) : M.Assessment}

# Law 24: MAR 14 multi-limb strongest status (warrant, convertible, adm+totv)
# -------------------------------------------------------------------------

law mar14_multi_limb_strongest_status:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +deeper: M.VenueList
  for +ref_abs: Bool
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
    Bool.and(
      status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
      status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, r}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
    )
  ) == True{} : Bool}

law mar14_multi_limb_witness:
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.SingleChain{uk_venues(), M.VNil{}}, M.FirdsAbsence{True{}, False{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), M.VNil{}}, M.FirdsAbsence{True{}, False{}}})))
  ) == True{} : Bool}

# Law 25: Reading 3 Gibraltar flexibility switch witness
# ------------------------------------------------------

law reading_3_gibraltar_flex_witness:
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{gib_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_relief(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{True{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{gib_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 26: Reading 7 overseas MTF/OTF pre-2028 switch witness
# ------------------------------------------------------------

law reading_7_overseas_mtf_pre2028_witness:
  {Bool.and(
    status_is_not_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, no_flex(), True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{uk_os_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, no_flex(), True{}, True{}, M.Readings{False{}, True{}, True{}, True{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{uk_os_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 27: Reading 13 multi-limb EU relief switch witness
# ------------------------------------------------------

law reading_13_multi_limb_switch_witness:
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_relief(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, False{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 28: MAR 14 T+7 safe harbour on limb (d) uses referenced-instrument flag
# ---------------------------------------------------------------------------

law firds_t7_limb_d_uses_ref_flag:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +inst_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.Mar14{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

law firds_t7_limb_d_witness:
  {M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, M.InstrumentFlags{False{}, False{}, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{True{}, False{}}}) == M.Assessment{M.Mar14{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

# Law 29: MAR 14 FIRDS T+7 safe harbour positive obligation-relief law
# ---------------------------------------------------------------------

law firds_t7_safe_harbour_positive:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +crypto: Bool
  for +ref_abs: Bool
  {M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}) == M.Assessment{M.Mar14{}, M.OptionalUnderFirdsSafeHarbour{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}

# Law 30: Unconfirmed index blocks EU-only relief under Reading 13 default
# ------------------------------------------------------------------------

law unconfirmed_index_blocks_eu_relief_default:
  {Bool.and(
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_relief(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, False{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{eu_venues(), empty_venues(), empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 31: Reading 7 overseas MTF/OTF pre-2028 consistency in continuing nexus
# ---------------------------------------------------------------------------

law cont_qualifies_respects_reading_7:
  {Bool.and(
    status_is_relief(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{M.Venues{False{}, True{}, False{}, True{}}, empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{D.Date{2027n, 1n, 15n}, M.Flexibility{True{}, False{}, False{}}, True{}, True{}, M.Readings{False{}, True{}, True{}, True{}, False{}, False{}, True{}, False{}, True{}}}, non_frac_flags(False{}, False{}), M.DirectStatus{M.Venues{False{}, True{}, False{}, True{}}, empty_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
  ) == True{} : Bool}

# Law 32: EU admission-request-only stays required under flexibility (P1-1)
# ------------------------------------------------------------------------

law eu_admission_requested_not_relieved:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +r: M.Readings
  for +crypto: Bool
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, r}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), eu_venues(), empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}

# Law 33: Unconfirmed index dominates optional MAR 14 limbs (P1-2)
# ----------------------------------------------------------------

law mar14_unconfirmed_index_dominates_optional_limbs:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +ref_abs: Bool
  {Bool.and(
    status_is_ind_conf_vol(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}}))),
    status_is_ind_conf_vol(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

# Law 34: Admitted instrument ignores historical admission request (P1-4)
# -----------------------------------------------------------------------

law mar14_admitted_instrument_ignores_historical_admission_request:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +os_pre: Bool
  for +frac_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +ref_abs: Bool
  {Bool.and(
    status_is_optional_firds(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), uk_venues(), empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

# Law 35: OTC EU-only relief switch excludes Art. 89 fractional rights (P1-10)
# --------------------------------------------------------------------------

law eu_otc_relief_excludes_limb_d_fractional:
  for +td: D.Date
  for +h1: {D.no_later(flex_date_lit(), td) == True{} : Bool}
  for +h2: {D.earlier(td, mar14_date_lit()) == True{} : Bool}
  for +f_fx: Bool
  for +f_idx: Bool
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +firds_safe: Bool
  for +adm_opt: Bool
  for +os_pre: Bool
  for +zero_idx: Bool
  for +fx_same: Bool
  for +eu_otc: Bool
  for +eu_blk: Bool
  for +crypto: Bool
  for +firds: M.FirdsAbsence
  {M.assess(M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, True{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, eu_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

# Law 36: FIRDS T+7 safe harbour positive across limbs (b), (c), and (d) (P1-R6)
# ------------------------------------------------------------------------------

law firds_t7_limb_b_safe_harbour:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +crypto: Bool
  for +deeper: M.VenueList
  for +inst_abs: Bool
  {Bool.and(
    status_is_optional_firds(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

law firds_t7_limb_c_index_safe_harbour:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +crypto: Bool
  for +cs: M.VenueList
  for +inst_abs: Bool
  {Bool.and(
    status_is_optional_firds(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.InstrumentIndex{M.VCons{uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.InstrumentIndex{M.VCons{uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

law firds_t7_limb_c_basket_safe_harbour:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +crypto: Bool
  for +cs: M.VenueList
  for +inst_abs: Bool
  {Bool.and(
    status_is_optional_firds(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.Basket{M.VCons{uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), empty_direct(), M.Basket{M.VCons{uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

law firds_t7_limb_d_safe_harbour:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +crypto: Bool
  for +inst_abs: Bool
  {Bool.and(
    status_is_optional_firds(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}}))),
    status_is_required(assess_status(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, uk_venues(), empty_venues()}, empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

# Law 37: MAR 14 multi-limb winning basis and second-position index check (P1-R5, P1-R8)
# --------------------------------------------------------------------------------------

law mar14_multi_limb_strongest_basis:
  for +td: D.Date
  for +h: {D.no_later(mar14_date_lit(), td) == True{} : Bool}
  for +flex: M.Flexibility
  for +subj: Bool
  for +same: Bool
  for +gib_f: Bool
  for +adm_opt: Bool
  for +op: Bool
  for +fp: Bool
  for +zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +firds_safe: Bool
  for +crypto: Bool
  for +deeper: M.VenueList
  for +ref_abs: Bool
  {Bool.and(
    basis_is_limb_b(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), M.DirectStatus{uk_venues(), empty_venues(), empty_venues()}, M.SingleChain{uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
    basis_is_totv(assess_basis(M.assess(M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, op, fp, zi, fxs, eo, eb}}, non_frac_flags(False{}, crypto), M.DirectStatus{empty_venues(), uk_venues(), uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

law limb_c_index_second_position_positive:
  {M.assess(M.Case{M.Context{D.Date{2028n, 4n, 3n}, no_flex(), True{}, True{}, M.default_readings()}, non_frac_flags(False{}, False{}), empty_direct(), M.InstrumentIndex{M.VCons{eu_venues(), M.VCons{uk_venues(), M.VNil{}}}, True{}}, M.FirdsAbsence{False{}, False{}}}) == M.Assessment{M.Mar14{}, M.Required{}, M.LimbCIndex{}, False{}, False{}} : M.Assessment}

law default_readings_values:
  {M.default_readings() == M.Readings{False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}, True{}} : M.Readings}
