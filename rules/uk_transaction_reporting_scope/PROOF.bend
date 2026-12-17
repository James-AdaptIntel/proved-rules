# Proofs of LAWS.bend over MODEL.bend.
# Run: bend PROOF.bend && bend PROOF.bend --verdict

import Base
import ./LAWS.bend as Laws
import ./MODEL.bend as M
import ../../base/DATE.bend as D
import ../../base/BOOL.bend as B

# Boolean & list helper lemmas
# ----------------------------

def or_assoc(a: Bool, b: Bool, c: Bool) -> {Bool.or(Bool.or(a, b), c) == Bool.or(a, Bool.or(b, c)) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def or_comm(+a: Bool, +b: Bool) -> {Bool.or(a, b) == Bool.or(b, a) : Bool}:
  match a:
    case True{}:
      Equal.sym(Bool, Bool.or(b, True{}), True{}, B.Bool.or_true_r(b))
    case False{}:
      Equal.sym(Bool, Bool.or(b, False{}), b, B.Bool.or_false_r(b))

def any_venue_snoc(+use_os: Bool, +use_gib: Bool, +use_eu: Bool, +xs: M.VenueList, +x: M.Venues) -> {M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_snoc(xs, x)) == Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, xs), M.venue_matches(use_os, use_gib, use_eu, x)) : Bool}:
  match xs:
    case M.VNil{}:
      B.Bool.or_false_r(M.venue_matches(use_os, use_gib, use_eu, x))
    case M.VCons{+h, +t}:
      Equal.trans(
        Bool,
        Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_snoc(t, x))),
        Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, x))),
        Bool.or(Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, t)), M.venue_matches(use_os, use_gib, use_eu, x)),
        Equal.cong(
          Bool,
          Bool,
          z => Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), z),
          M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_snoc(t, x)),
          Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, x)),
          any_venue_snoc(use_os, use_gib, use_eu, t, x)
        ),
        Equal.sym(
          Bool,
          Bool.or(Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, t)), M.venue_matches(use_os, use_gib, use_eu, x)),
          Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, x))),
          or_assoc(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, x))
        )
      )

def any_venue_reverse(+use_os: Bool, +use_gib: Bool, +use_eu: Bool, +xs: M.VenueList) -> {M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_reverse(xs)) == M.any_venue_matches(use_os, use_gib, use_eu, xs) : Bool}:
  match xs:
    case M.VNil{}:
      {==}
    case M.VCons{+h, +t}:
      Equal.trans(
        Bool,
        M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_snoc(Laws.venue_list_reverse(t), h)),
        Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_reverse(t)), M.venue_matches(use_os, use_gib, use_eu, h)),
        Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, t)),
        any_venue_snoc(use_os, use_gib, use_eu, Laws.venue_list_reverse(t), h),
        Equal.trans(
          Bool,
          Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_reverse(t)), M.venue_matches(use_os, use_gib, use_eu, h)),
          Bool.or(M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, h)),
          Bool.or(M.venue_matches(use_os, use_gib, use_eu, h), M.any_venue_matches(use_os, use_gib, use_eu, t)),
          Equal.cong(
            Bool,
            Bool,
            z => Bool.or(z, M.venue_matches(use_os, use_gib, use_eu, h)),
            M.any_venue_matches(use_os, use_gib, use_eu, Laws.venue_list_reverse(t)),
            M.any_venue_matches(use_os, use_gib, use_eu, t),
            any_venue_reverse(use_os, use_gib, use_eu, t)
          ),
          or_comm(M.any_venue_matches(use_os, use_gib, use_eu, t), M.venue_matches(use_os, use_gib, use_eu, h))
        )
      )

def empty_never_matches(use_os: Bool, use_gib: Bool, use_eu: Bool) -> {M.venue_matches(use_os, use_gib, use_eu, Laws.empty_venues()) == False{} : Bool}:
  match use_os use_gib use_eu:
    case False{} False{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} True{} True{}:
      {==}

law non_uk_venue_mar14_false:
  for v: M.Venues
  for h: {Bool.not(Laws.is_uk_or_os_venue(v)) == True{} : Bool}
  {M.strict_qualifies(True{}, True{}, v) == False{} : Bool}

def non_uk_venue_mar14_false(v, h):
  match v:
    case M.Venues{uk, os, gib, eu}:
      match uk os gib eu:
        case True{} _ _ _:
          Empty.absurd({True{} == False{} : Bool}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, B.Bool.not_true(Bool.or(True{}, os), h))))
        case False{} True{} _ _:
          Empty.absurd({True{} == False{} : Bool}, B.Bool.false_is_not_true(Equal.sym(Bool, True{}, False{}, B.Bool.not_true(True{}, h))))
        case False{} False{} _ _:
          {==}

law all_non_uk_strict_zero:
  for xs: M.VenueList
  for os_pre28: Bool
  for +h: {Laws.all_venues_non_uk(xs) == True{} : Bool}
  {M.any_strict_qualifies(True{}, os_pre28, xs) == False{} : Bool}

def all_non_uk_strict_zero(xs, os_pre28, h):
  match xs:
    case M.VNil{}:
      {==}
    case M.VCons{+v, +rest}:
      %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, v), False{}, non_uk_venue_mar14_false(v, B.Bool.and_l(Bool.not(Laws.is_uk_or_os_venue(v)), Laws.all_venues_non_uk(rest), h))) :
        {Bool.or(_, M.any_strict_qualifies(True{}, os_pre28, rest)) == False{} : Bool}
      all_non_uk_strict_zero(rest, os_pre28, B.Bool.and_r(Bool.not(Laws.is_uk_or_os_venue(v)), Laws.all_venues_non_uk(rest), h))

def all_non_strict_zero(+mar14: Bool, +os_pre28: Bool, xs: M.VenueList, +h: {Laws.all_venues_non_strict(mar14, os_pre28, xs) == True{} : Bool}) -> {M.any_strict_qualifies(mar14, os_pre28, xs) == False{} : Bool}:
  match xs:
    case M.VNil{}:
      {==}
    case M.VCons{+v, +rest}:
      %Equal.sym(Bool, M.strict_qualifies(mar14, os_pre28, v), False{}, B.Bool.not_true(M.strict_qualifies(mar14, os_pre28, v), B.Bool.and_l(Bool.not(M.strict_qualifies(mar14, os_pre28, v)), Laws.all_venues_non_strict(mar14, os_pre28, rest), h))) :
        {Bool.or(_, M.any_strict_qualifies(mar14, os_pre28, rest)) == False{} : Bool}
      all_non_strict_zero(mar14, os_pre28, rest, B.Bool.and_r(Bool.not(M.strict_qualifies(mar14, os_pre28, v)), Laws.all_venues_non_strict(mar14, os_pre28, rest), h))

# Date & regime lemmas
# --------------------

def nat_lt_succ_r(+a: Nat, +b: Nat, h: {Nat.is_lt(a, b) == True{} : Bool}) -> {Nat.is_lt(a, 1n+b) == True{} : Bool}:
  match a b:
    case 0n _:
      {==}
    case 1n+ap 0n:
      Empty.absurd({Nat.is_lt(1n+ap, 1n) == True{} : Bool}, B.Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      nat_lt_succ_r(ap, bp, h)

def nat_is_eq_true(+a: Nat, +b: Nat, h: {Nat.is_eq(a, b) == True{} : Bool}) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+bp:
      Empty.absurd({0n == 1n+bp : Nat}, B.Bool.false_is_not_true(h))
    case 1n+ap 0n:
      Empty.absurd({1n+ap == 0n : Nat}, B.Bool.false_is_not_true(h))
    case 1n+ap 1n+bp:
      Equal.cong(Nat, Nat, x => 1n+x, ap, bp, nat_is_eq_true(ap, bp, h))

law lt_2026_split:
  for +b: Bool
  for +y: Nat
  for +m: Nat
  for +d: Nat
  for eq: {Nat.is_lt(y, 2026n) == b : Bool}
  for h: {Bool.or(b, Bool.and(Nat.is_eq(y, 2026n), Bool.or(Nat.is_lt(m, 8n), Bool.and(Nat.is_eq(m, 8n), Nat.is_lt(d, 3n))))) == True{} : Bool}
  {D.earlier(D.Date{y, m, d}, Laws.mar14_date_lit()) == True{} : Bool}

def lt_2026_split(b, y, m, d, eq, h):
  match b:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(y, 2028n), True{}, nat_lt_succ_r(y, 2027n, nat_lt_succ_r(y, 2026n, eq))) :
        {Bool.or(_, Bool.and(Nat.is_eq(y, 2028n), Bool.or(Nat.is_lt(m, 4n), Bool.and(Nat.is_eq(m, 4n), Nat.is_lt(d, 3n))))) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Nat, y, 2026n, nat_is_eq_true(y, 2026n, B.Bool.and_l(Nat.is_eq(y, 2026n), Bool.or(Nat.is_lt(m, 8n), Bool.and(Nat.is_eq(m, 8n), Nat.is_lt(d, 3n))), h))) :
        {Bool.or(Nat.is_lt(_, 2028n), Bool.and(Nat.is_eq(_, 2028n), Bool.or(Nat.is_lt(m, 4n), Bool.and(Nat.is_eq(m, 4n), Nat.is_lt(d, 3n))))) == True{} : Bool}
      {==}

law lt_2026_implies_lt_2028:
  for +td: D.Date
  for h: {D.earlier(td, Laws.flex_date_lit()) == True{} : Bool}
  {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}

def lt_2026_implies_lt_2028(td, h):
  match td:
    case D.Date{y, m, d}:
      lt_2026_split(Nat.is_lt(y, 2026n), y, m, d, {==}, h)

law determine_regime_mar14:
  for +td: D.Date
  for h: {D.no_later(Laws.mar14_date_lit(), td) == True{} : Bool}
  for f: M.Flexibility
  {M.determine_regime(td, f) == M.Mar14{} : M.Regime}

def determine_regime_mar14(td, h, f):
  %Equal.sym(Bool, D.no_later(Laws.mar14_date_lit(), td), True{}, h) :
    {M.pick_regime(_, D.no_later(M.flex_start(), td), M.any_flexibility(f)) == M.Mar14{} : M.Regime}
  {==}

law no_later_mar14_gives_false_when_earlier:
  for +td: D.Date
  for h: {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}
  {D.no_later(Laws.mar14_date_lit(), td) == False{} : Bool}

def no_later_mar14_gives_false_when_earlier(td, h):
  %Equal.sym(Bool, D.earlier(td, Laws.mar14_date_lit()), True{}, h) : {Bool.not(_) == False{} : Bool}
  {==}

law determine_regime_before_flex:
  for +td: D.Date
  for +h: {D.earlier(td, Laws.flex_date_lit()) == True{} : Bool}
  for f: M.Flexibility
  {M.determine_regime(td, f) == M.UkMiFirStrict{} : M.Regime}

def determine_regime_before_flex(td, h, f):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, lt_2026_implies_lt_2028(td, h))) :
    {M.pick_regime(_, Bool.not(D.earlier(td, M.flex_start())), M.any_flexibility(f)) == M.UkMiFirStrict{} : M.Regime}
  %Equal.sym(Bool, D.earlier(td, M.flex_start()), True{}, h) :
    {M.pick_regime(False{}, Bool.not(_), M.any_flexibility(f)) == M.UkMiFirStrict{} : M.Regime}
  {==}

law pick_regime_noflex:
  for b: Bool
  {M.pick_regime(False{}, b, False{}) == M.UkMiFirStrict{} : M.Regime}

def pick_regime_noflex(b):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

law determine_regime_pre2028_noflex:
  for +td: D.Date
  for h: {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}
  {M.determine_regime(td, Laws.no_flex()) == M.UkMiFirStrict{} : M.Regime}

def determine_regime_pre2028_noflex(td, h):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, h)) :
    {M.pick_regime(_, D.no_later(M.flex_start(), td), False{}) == M.UkMiFirStrict{} : M.Regime}
  pick_regime_noflex(D.no_later(M.flex_start(), td))

law pick_regime_flex_iff:
  for f_eu: Bool
  for f_fx: Bool
  for f_idx: Bool
  {Laws.regime_is_flex(M.pick_regime(False{}, True{}, Bool.or(f_eu, Bool.or(f_fx, f_idx)))) == Bool.or(f_eu, Bool.or(f_fx, f_idx)) : Bool}

def pick_regime_flex_iff(f_eu, f_fx, f_idx):
  match f_eu f_fx f_idx:
    case True{} _ _:
      {==}
    case False{} True{} _:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

law determine_regime_flex_window:
  for +td: D.Date
  for h1: {D.no_later(Laws.flex_date_lit(), td) == True{} : Bool}
  for h2: {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  {Laws.regime_is_flex(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx})) == Bool.or(f_eu, Bool.or(f_fx, f_idx)) : Bool}

def determine_regime_flex_window(td, h1, h2, f_eu, f_fx, f_idx):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, h2)) :
    {Laws.regime_is_flex(M.pick_regime(_, D.no_later(M.flex_start(), td), M.any_flexibility(M.Flexibility{f_eu, f_fx, f_idx}))) == Bool.or(f_eu, Bool.or(f_fx, f_idx)) : Bool}
  %Equal.sym(Bool, D.no_later(M.flex_start(), td), True{}, h1) :
    {Laws.regime_is_flex(M.pick_regime(False{}, _, M.any_flexibility(M.Flexibility{f_eu, f_fx, f_idx}))) == Bool.or(f_eu, Bool.or(f_fx, f_idx)) : Bool}
  pick_regime_flex_iff(f_eu, f_fx, f_idx)

law determine_regime_in_flex:
  for +td: D.Date
  for h1: {D.no_later(Laws.flex_date_lit(), td) == True{} : Bool}
  for h2: {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}
  for f_eu: Bool
  for f_fx: Bool
  for f_idx: Bool
  for h_any: {Bool.or(f_eu, Bool.or(f_fx, f_idx)) == True{} : Bool}
  {M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}) == M.UkMiFirWithFlexibility{} : M.Regime}

def determine_regime_in_flex(td, h1, h2, f_eu, f_fx, f_idx, h_any):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, h2)) :
    {M.pick_regime(_, D.no_later(M.flex_start(), td), Bool.or(f_eu, Bool.or(f_fx, f_idx))) == M.UkMiFirWithFlexibility{} : M.Regime}
  %Equal.sym(Bool, D.no_later(M.flex_start(), td), True{}, h1) :
    {M.pick_regime(False{}, _, Bool.or(f_eu, Bool.or(f_fx, f_idx))) == M.UkMiFirWithFlexibility{} : M.Regime}
  %Equal.sym(Bool, Bool.or(f_eu, Bool.or(f_fx, f_idx)), True{}, h_any) :
    {M.pick_regime(False{}, True{}, _) == M.UkMiFirWithFlexibility{} : M.Regime}
  {==}

law pre2028_pick_not_mar14:
  for b: Bool
  for c: Bool
  {M.is_mar14(M.pick_regime(False{}, b, c)) == False{} : Bool}

def pre2028_pick_not_mar14(b, c):
  match b c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} _:
      {==}

law determine_regime_pre2028_not_mar14:
  for +td: D.Date
  for h: {D.earlier(td, Laws.mar14_date_lit()) == True{} : Bool}
  for f: M.Flexibility
  {M.is_mar14(M.determine_regime(td, f)) == False{} : Bool}

def determine_regime_pre2028_not_mar14(td, h, f):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, h)) :
    {M.is_mar14(M.pick_regime(_, D.no_later(M.flex_start(), td), M.any_flexibility(f))) == False{} : Bool}
  pre2028_pick_not_mar14(D.no_later(M.flex_start(), td), M.any_flexibility(f))

# Regime-parameterized helper proofs & main laws 1-16
# -------------------------------------------------

law nexus_single_chain_indep:
  for eb: Bool
  for gib_flex: Bool
  for os_pre28: Bool
  for frac_pre28: Bool
  for pb: M.Basis
  for dir: M.DirectStatus
  for imm: M.Venues
  for d1: M.VenueList
  for d2: M.VenueList
  for fl: M.InstrumentFlags
  {M.has_continuing_nexus(eb, gib_flex, os_pre28, frac_pre28, pb, dir, M.SingleChain{imm, d1}, fl) == M.has_continuing_nexus(eb, gib_flex, os_pre28, frac_pre28, pb, dir, M.SingleChain{imm, d2}, fl) : Bool}

def nexus_single_chain_indep(eb, gib_flex, os_pre28, frac_pre28, pb, dir, imm, d1, d2, fl):
  match eb pb dir:
    case True{} _ M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbADirectVenue{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbAAdmissionRequested{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbAOtcTotvMatch{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbBImmediateUnderlying{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbCIndex{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbCBasket{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbDFractionalRight{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.ExcludedFxDerivative{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.OutOfScope{} M.DirectStatus{tr, rq, tv}:
      {==}

law flex_single_chain_cong:
  for +pb: M.Basis
  for +fe: Bool
  for +ff: Bool
  for +subj: Bool
  for +same: Bool
  for +gf: Bool
  for +op: Bool
  for +fp: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +dir: M.DirectStatus
  for +imm: M.Venues
  for +d1: M.VenueList
  for +d2: M.VenueList
  for +fl: M.InstrumentFlags
  for +fx_carve: Bool
  for +imm_only: Bool
  {M.pick_flex_in_scope(
    M.UkMiFirWithFlexibility{},
    pb,
    Bool.and(
      fe,
      Bool.and(
        Bool.not(M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.SingleChain{imm, d1}, fl)),
        Bool.or(M.is_direct_or_totv_basis(pb), Bool.and(eo, Bool.and(M.is_otc_underlying_basis(pb), True{})))
      )
    ),
    Bool.and(fx_carve, ff),
    Bool.and(subj, Bool.or(Bool.not(fxs), same)),
    imm_only
  ) == M.pick_flex_in_scope(
    M.UkMiFirWithFlexibility{},
    pb,
    Bool.and(
      fe,
      Bool.and(
        Bool.not(M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.SingleChain{imm, d2}, fl)),
        Bool.or(M.is_direct_or_totv_basis(pb), Bool.and(eo, Bool.and(M.is_otc_underlying_basis(pb), True{})))
      )
    ),
    Bool.and(fx_carve, ff),
    Bool.and(subj, Bool.or(Bool.not(fxs), same)),
    imm_only
  ) : M.Assessment}

def flex_single_chain_cong(pb, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, dir, imm, d1, d2, fl, fx_carve, imm_only):
  Equal.cong(
    Bool,
    M.Assessment,
    nx => M.pick_flex_in_scope(
      M.UkMiFirWithFlexibility{},
      pb,
      Bool.and(
        fe,
        Bool.and(
          Bool.not(nx),
          Bool.or(M.is_direct_or_totv_basis(pb), Bool.and(eo, Bool.and(M.is_otc_underlying_basis(pb), True{})))
        )
      ),
      Bool.and(fx_carve, ff),
      Bool.and(subj, Bool.or(Bool.not(fxs), same)),
      imm_only
    ),
    M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.SingleChain{imm, d1}, fl),
    M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.SingleChain{imm, d2}, fl),
    nexus_single_chain_indep(eb, gf, op, fp, pb, dir, imm, d1, d2, fl)
  )

law after_basis_single_chain_non_oos:
  for +reg: M.Regime
  for +pb: M.Basis
  for m1: Bool
  for m2: Bool
  for m3: Bool
  for m4: Bool
  for m5: Bool
  for m6: Bool
  for m7: Bool
  for +fe: Bool
  for +ff: Bool
  for fi: Bool
  for +subj: Bool
  for +same: Bool
  for +gf: Bool
  for fs: Bool
  for ao: Bool
  for op: Bool
  for +fp: Bool
  for zi: Bool
  for +fxs: Bool
  for +eo: Bool
  for +eb: Bool
  for +tr: M.Venues
  for +rq: M.Venues
  for +tv: M.Venues
  for +imm: M.Venues
  for +d1: M.VenueList
  for +d2: M.VenueList
  for +fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for +fx_carve: Bool
  for +imm_only: Bool
  {M.assess_after_basis(reg, pb, m1, m2, m3, m4, m5, m6, m7, M.Flexibility{fe, ff, fi}, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, M.SingleChain{imm, d1}, fl, firds, fx_carve, imm_only) == M.assess_after_basis(reg, pb, m1, m2, m3, m4, m5, m6, m7, M.Flexibility{fe, ff, fi}, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, M.SingleChain{imm, d2}, fl, firds, fx_carve, imm_only) : M.Assessment}

def after_basis_single_chain_non_oos(reg, pb, m1, m2, m3, m4, m5, m6, m7, fe, ff, fi, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, tr, rq, tv, imm, d1, d2, fl, firds, fx_carve, imm_only):
  match reg pb fp:
    case _ M.OutOfScope{} _:
      {==}
    case M.Mar14{} M.LimbADirectVenue{} _:
      {==}
    case M.Mar14{} M.LimbAAdmissionRequested{} _:
      {==}
    case M.Mar14{} M.LimbAOtcTotvMatch{} _:
      {==}
    case M.Mar14{} M.LimbBImmediateUnderlying{} _:
      {==}
    case M.Mar14{} M.LimbCIndex{} _:
      {==}
    case M.Mar14{} M.LimbCBasket{} _:
      {==}
    case M.Mar14{} M.LimbDFractionalRight{} _:
      {==}
    case M.Mar14{} M.ExcludedFxDerivative{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbADirectVenue{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbAAdmissionRequested{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbAOtcTotvMatch{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbBImmediateUnderlying{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbCIndex{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbCBasket{} _:
      {==}
    case M.UkMiFirStrict{} M.LimbDFractionalRight{} True{}:
      {==}
    case M.UkMiFirStrict{} M.LimbDFractionalRight{} False{}:
      {==}
    case M.UkMiFirStrict{} M.ExcludedFxDerivative{} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbADirectVenue{} _:
      flex_single_chain_cong(M.LimbADirectVenue{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbAAdmissionRequested{} _:
      flex_single_chain_cong(M.LimbAAdmissionRequested{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbAOtcTotvMatch{} _:
      flex_single_chain_cong(M.LimbAOtcTotvMatch{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbBImmediateUnderlying{} _:
      flex_single_chain_cong(M.LimbBImmediateUnderlying{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbCIndex{} _:
      flex_single_chain_cong(M.LimbCIndex{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbCBasket{} _:
      flex_single_chain_cong(M.LimbCBasket{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbDFractionalRight{} True{}:
      flex_single_chain_cong(M.LimbDFractionalRight{}, fe, ff, subj, same, gf, op, True{}, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)
    case M.UkMiFirWithFlexibility{} M.LimbDFractionalRight{} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.ExcludedFxDerivative{} _:
      flex_single_chain_cong(M.ExcludedFxDerivative{}, fe, ff, subj, same, gf, op, fp, fxs, eo, eb, M.DirectStatus{tr, rq, tv}, imm, d1, d2, fl, fx_carve, imm_only)

law single_chain_indep_ctx:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for fl: M.InstrumentFlags
  for dir: M.DirectStatus
  for +imm: M.Venues
  for d1: M.VenueList
  for d2: M.VenueList
  for firds: M.FirdsAbsence
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.SingleChain{imm, d1}, firds}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.SingleChain{imm, d2}, firds}) : M.Assessment}

def single_chain_indep_ctx(reg, td, flex, subj, same, r, fl, dir, imm, d1, d2, firds):
  match flex r fl dir:
    case M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb} M.InstrumentFlags{+fx, +cr, +a89, +rv, +rr} M.DirectStatus{+tr, +rq, +tv}:
      after_basis_single_chain_non_oos(
        reg,
        M.first_true_basis(
          M.strict_qualifies(M.is_mar14(reg), op, tr),
          M.strict_qualifies(M.is_mar14(reg), op, rq),
          M.strict_qualifies(M.is_mar14(reg), op, tv),
          M.strict_qualifies(M.is_mar14(reg), op, imm),
          False{},
          False{},
          M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})
        ),
        M.strict_qualifies(M.is_mar14(reg), op, tr),
        M.strict_qualifies(M.is_mar14(reg), op, rq),
        M.strict_qualifies(M.is_mar14(reg), op, tv),
        M.strict_qualifies(M.is_mar14(reg), op, imm),
        False{},
        False{},
        M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
        fe, ff, fi,
        subj,
        same,
        gf, fs, ao, op, fp, zi, fxs, eo, eb,
        tr, rq, tv,
        imm,
        d1,
        d2,
        M.InstrumentFlags{fx, cr, a89, rv, rr},
        firds,
        Bool.and(fx, Bool.not(cr)),
        Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv))))
      )

def Laws.immediate_underlying_invariance(ctx, fl, dir, imm, d1, d2, firds):
  match ctx:
    case M.Context{td, flex, subj, same, r}:
      single_chain_indep_ctx(M.determine_regime(td, flex), td, flex, subj, same, r, fl, dir, imm, d1, d2, firds)

law direct_uk_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for os: Bool
  for gib: Bool
  for eu: Bool
  for req: M.Venues
  for totv: M.Venues
  for u: M.Underlying
  for ref_abs: Bool
  {Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, M.FirdsAbsence{False{}, ref_abs}})) == M.Required{} : M.Status}

def direct_uk_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs):
  match reg flex subj same r:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}

law direct_uk_basis_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for os: Bool
  for gib: Bool
  for eu: Bool
  for req: M.Venues
  for totv: M.Venues
  for u: M.Underlying
  for ref_abs: Bool
  {Laws.assess_basis(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, M.FirdsAbsence{False{}, ref_abs}})) == M.LimbADirectVenue{} : M.Basis}

def direct_uk_basis_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs):
  match reg flex subj same r:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}

def Laws.direct_limb_a_positive_status(td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs):
  direct_uk_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs)

def Laws.direct_limb_a_positive_basis(td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs):
  direct_uk_basis_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, ref_abs)

law adm_req_pre28_pick:
  for b: Bool
  for c: Bool
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for totv: M.Venues
  for u: M.Underlying
  for firds: M.FirdsAbsence
  {Laws.assess_status(M.assess_in_regime(M.pick_regime(False{}, b, c), M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), totv}, u, firds})) == M.Required{} : M.Status}

def adm_req_pre28_pick(b, c, td, flex, subj, same, r, crypto, art89, rv, rr, totv, u, firds):
  match b c flex r:
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{True{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{False{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{True{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{False{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, False{}}:
      {==}
    case True{} True{} M.Flexibility{True{}, _, _} M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, False{}}:
      {==}
    case True{} True{} M.Flexibility{False{}, _, _} M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case True{} True{} M.Flexibility{False{}, _, _} M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}
    case True{} False{} _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case True{} False{} _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}
    case False{} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case False{} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}

def Laws.admission_requested_pre2028_positive(td, h, flex, subj, same, r, crypto, art89, rv, rr, totv, u, firds):
  %Equal.sym(Bool, D.no_later(M.mar14_start(), td), False{}, no_later_mar14_gives_false_when_earlier(td, h)) :
    {Laws.assess_status(M.assess_in_regime(M.pick_regime(_, D.no_later(M.flex_start(), td), M.any_flexibility(flex)), M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), totv}, u, firds})) == M.Required{} : M.Status}
  adm_req_pre28_pick(D.no_later(M.flex_start(), td), M.any_flexibility(flex), td, flex, subj, same, r, crypto, art89, rv, rr, totv, u, firds)

def Laws.admission_requested_pre2028_witness():
  {==}

law adm_mar14_flip_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for ref_abs: Bool
  {Bool.and(Laws.status_is_voluntary(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, False{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))) == True{} : Bool}

def adm_mar14_flip_body(td, flex, subj, same, gib_f, firds_safe, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.admission_requested_mar14_optional_flip(td, h, flex, subj, same, gib_f, firds_safe, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_voluntary(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, False{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
    ) == True{} : Bool}
  adm_mar14_flip_body(td, flex, subj, same, gib_f, firds_safe, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs)

def Laws.admission_requested_mar14_witness():
  {==}

law totv_uk_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for u: M.Underlying
  for firds: M.FirdsAbsence
  {Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.uk_venues()}, u, firds}))), Laws.basis_is_totv(Laws.assess_basis(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.uk_venues()}, u, firds})))) == True{} : Bool}

def totv_uk_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, u, firds):
  match reg flex subj same r firds:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb} M.FirdsAbsence{ia, ra}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, True{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, True{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, False{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, False{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, False{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, False{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb} _:
      {==}

def Laws.totv_match_positive_uk(td, flex, subj, same, r, crypto, art89, rv, rr, u, firds):
  totv_uk_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, u, firds)

law totv_eu_mar14_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for fx: Bool
  for crypto: Bool
  for firds: M.FirdsAbsence
  {Bool.and(Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(fx, crypto), M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.eu_venues()}, M.NoUnderlying{}, firds}))), Laws.basis_is_out_of_scope(Laws.assess_basis(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(fx, crypto), M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.eu_venues()}, M.NoUnderlying{}, firds})))) == True{} : Bool}

def totv_eu_mar14_body(td, flex, subj, same, r, fx, crypto, firds):
  match flex r fx crypto:
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} False{}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} False{}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} False{}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} False{}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} True{}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} True{}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} True{}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} True{}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} False{} _:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} False{} _:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} False{} _:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} False{} _:
      {==}

def Laws.totv_match_mar14_eu_out_of_scope(td, h, flex, subj, same, r, fx, crypto, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(fx, crypto), M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.eu_venues()}, M.NoUnderlying{}, firds}))),
      Laws.basis_is_out_of_scope(Laws.assess_basis(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(fx, crypto), M.DirectStatus{Laws.empty_venues(), Laws.empty_venues(), Laws.eu_venues()}, M.NoUnderlying{}, firds})))
    ) == True{} : Bool}
  totv_eu_mar14_body(td, flex, subj, same, r, fx, crypto, firds)

def Laws.totv_match_mar14_witness():
  {==}

law limb_b_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for deeper: M.VenueList
  for inst_abs: Bool
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{reg, M.Required{}, M.LimbBImmediateUnderlying{}, True{}, False{}} : M.Assessment}

def limb_b_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, deeper, inst_abs):
  match reg flex subj same r:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}

def Laws.limb_b_immediate_underlying_positive(td, flex, subj, same, r, crypto, art89, rv, rr, deeper, inst_abs):
  limb_b_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, deeper, inst_abs)

law limb_c_idx_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for cs: M.VenueList
  for conf: Bool
  for inst_abs: Bool
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_venues(), cs}, conf}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{reg, M.Required{}, M.LimbCIndex{}, False{}, False{}} : M.Assessment}

def limb_c_idx_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, cs, conf, inst_abs):
  match reg flex subj same r conf:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb} _:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, True{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, True{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, False{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, False{}, fp, zi, fxs, eo, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, True{}, False{}} True{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, True{}, False{}} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, True{}, False{}} True{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, True{}, False{}} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, False{}, False{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, False{}, False{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb} _:
      {==}

def Laws.limb_c_index_positive(td, flex, subj, same, r, crypto, art89, rv, rr, cs, conf, inst_abs):
  limb_c_idx_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, cs, conf, inst_abs)

law limb_c_bsk_in_reg:
  for reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for cs: M.VenueList
  for inst_abs: Bool
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{reg, M.Required{}, M.LimbCBasket{}, False{}, False{}} : M.Assessment}

def limb_c_bsk_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, cs, inst_abs):
  match reg flex subj same r:
    case M.Mar14{} _ _ _ M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.Mar14{} _ _ _ M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirStrict{} _ _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, True{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{True{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{False{}, fs, ao, False{}, fp, zi, fxs, eo, True{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{True{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, False{}}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{False{}, _, _} _ _ M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}

def Laws.limb_c_basket_positive(td, flex, subj, same, r, crypto, art89, rv, rr, cs, inst_abs):
  limb_c_bsk_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, cs, inst_abs)

law pre2028_pos_body:
  for td: D.Date
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for firds: M.FirdsAbsence
  {Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirStrict{}, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.gib_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))), Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirStrict{}, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))), Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirStrict{}, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.SingleChain{Laws.gib_venues(), M.VNil{}}, firds}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirStrict{}, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.Basket{M.VCons{Laws.eu_venues(), M.VNil{}}}, firds})))))) == True{} : Bool}

def pre2028_pos_body(td, subj, same, r, crypto, art89, rv, rr, firds):
  match r:
    case M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      {==}
    case M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      {==}

def Laws.pre_2028_eu_and_gibraltar_positive(td, h, subj, same, r, crypto, art89, rv, rr, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, Laws.no_flex()), M.UkMiFirStrict{}, determine_regime_pre2028_noflex(td, h)) :
    {Bool.and(
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.gib_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))),
      Bool.and(
        Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))),
        Bool.and(
          Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.SingleChain{Laws.gib_venues(), M.VNil{}}, firds}))),
          Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.Basket{M.VCons{Laws.eu_venues(), M.VNil{}}}, firds})))
        )
      )
    ) == True{} : Bool}
  pre2028_pos_body(td, subj, same, r, crypto, art89, rv, rr, firds)

def Laws.pre_2028_eu_and_gibraltar_witness():
  {==}

law mar14_os_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for conf: Bool
  {Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_os_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))), Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_os_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))), Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_os_venues(), M.VNil{}}, conf}, M.FirdsAbsence{False{}, False{}}}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_os_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))))) == True{} : Bool}

def mar14_os_body(td, flex, subj, same, r, crypto, conf):
  match flex r:
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}:
      {==}

def Laws.mar14_overseas_mtf_otf_positive(td, h, flex, subj, same, r, crypto, conf):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_os_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}}))),
      Bool.and(
        Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_os_venues(), M.VNil{}}, M.FirdsAbsence{False{}, False{}}}))),
        Bool.and(
          Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_os_venues(), M.VNil{}}, conf}, M.FirdsAbsence{False{}, False{}}}))),
          Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_os_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{False{}, False{}}})))
        )
      )
    ) == True{} : Bool}
  mar14_os_body(td, flex, subj, same, r, crypto, conf)

def Laws.mar14_overseas_mtf_otf_witness():
  {==}

# Regimes invariant helper

law mar14_non_fx_pick_regime:
  for pb: M.Basis
  for rb: M.Basis
  for unconf: Bool
  for vol: Bool
  for imm: Bool
  {Laws.assess_regime(M.mar14_non_fx_pick(M.Mar14{}, pb, rb, unconf, vol, imm)) == M.Mar14{} : M.Regime}

def mar14_non_fx_pick_regime(pb, rb, unconf, vol, imm):
  match rb unconf vol:
    case M.OutOfScope{} True{} _:
      {==}
    case M.OutOfScope{} False{} True{}:
      {==}
    case M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbCIndex{} _ _:
      {==}
    case M.LimbCBasket{} _ _:
      {==}
    case M.LimbDFractionalRight{} _ _:
      {==}
    case M.ExcludedFxDerivative{} _ _:
      {==}

law pick_flex_in_scope_regime:
  for pb: M.Basis
  for eu: Bool
  for fx: Bool
  for emir: Bool
  for imm: Bool
  {Laws.assess_regime(M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, pb, eu, fx, emir, imm)) == M.UkMiFirWithFlexibility{} : M.Regime}

def pick_flex_in_scope_regime(pb, eu, fx, emir, imm):
  match eu fx emir:
    case True{} _ _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} _:
      {==}

def flex_eu_expr(fe: Bool, eb: Bool, gf: Bool, op: Bool, fp: Bool, +pb: M.Basis, dir: M.DirectStatus, +u: M.Underlying, fl: M.InstrumentFlags, eo: Bool) -> Bool:
  Bool.and(fe, Bool.and(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, pb, dir, u, fl)), Bool.or(M.is_direct_or_totv_basis(pb), Bool.and(eo, Bool.and(M.is_otc_underlying_basis(pb), Bool.not(Bool.and(M.is_index_basis(pb), M.underlying_index_unconfirmed(u))))))))

law resolve_mar14_regime:
  for pb: M.Basis
  for +m_a_dir: Bool
  for +m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for +fs: Bool
  for +ao: Bool
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  for unconf_idx: Bool
  {Laws.assess_regime(M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, unconf_idx)) == M.Mar14{} : M.Regime}

def resolve_mar14_regime(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, unconf_idx):
  match firds fx_carveout:
    case _ True{}:
      {==}
    case M.FirdsAbsence{+ia, +ra} False{}:
      mar14_non_fx_pick_regime(
        pb,
        M.first_true_basis(
          Bool.and(m_a_dir, Bool.not(Bool.and(fs, ia))),
          Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia))),
          m_a_totv,
          Bool.and(m_b, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_c_idx, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_c_bsk, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_d, Bool.not(Bool.and(fs, ra)))
        ),
        unconf_idx,
        Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia)),
        imm_only
      )

law pick_strict_regime:
  for pb: M.Basis
  for fp: Bool
  for imm_only: Bool
  {Laws.assess_regime(M.pick_strict_in_scope(pb, fp, imm_only)) == M.UkMiFirStrict{} : M.Regime}

def pick_strict_regime(pb, fp, imm_only):
  match pb fp:
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      {==}
    case M.LimbADirectVenue{} _:
      {==}
    case M.LimbAAdmissionRequested{} _:
      {==}
    case M.LimbAOtcTotvMatch{} _:
      {==}
    case M.LimbBImmediateUnderlying{} _:
      {==}
    case M.LimbCIndex{} _:
      {==}
    case M.LimbCBasket{} _:
      {==}
    case M.ExcludedFxDerivative{} _:
      {==}
    case M.OutOfScope{} _:
      {==}

law pick_flex_branch_regime:
  for pb: M.Basis
  for fp: Bool
  for fe: Bool
  for ff: Bool
  for eb: Bool
  for gf: Bool
  for op: Bool
  for eo: Bool
  for fxs: Bool
  for subj_emir: Bool
  for same_txn_emir: Bool
  for fx_carveout: Bool
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for imm_only: Bool
  {Laws.assess_regime(M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only)) == M.UkMiFirWithFlexibility{} : M.Regime}

def pick_flex_branch_regime(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only):
  match pb fp:
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      pick_flex_in_scope_regime(M.LimbDFractionalRight{}, flex_eu_expr(fe, eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbADirectVenue{} _:
      pick_flex_in_scope_regime(M.LimbADirectVenue{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbADirectVenue{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAAdmissionRequested{} _:
      pick_flex_in_scope_regime(M.LimbAAdmissionRequested{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAOtcTotvMatch{} _:
      pick_flex_in_scope_regime(M.LimbAOtcTotvMatch{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbBImmediateUnderlying{} _:
      pick_flex_in_scope_regime(M.LimbBImmediateUnderlying{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCIndex{} _:
      pick_flex_in_scope_regime(M.LimbCIndex{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCIndex{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCBasket{} _:
      pick_flex_in_scope_regime(M.LimbCBasket{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCBasket{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.ExcludedFxDerivative{} _:
      pick_flex_in_scope_regime(M.ExcludedFxDerivative{}, flex_eu_expr(fe, eb, gf, op, fp, M.ExcludedFxDerivative{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.OutOfScope{} _:
      pick_flex_in_scope_regime(M.OutOfScope{}, flex_eu_expr(fe, eb, gf, op, fp, M.OutOfScope{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)

law resolve_in_scope_regime:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  {Laws.assess_regime(M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)) == reg : M.Regime}

def resolve_in_scope_regime(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only):
  match reg flex r:
    case M.Mar14{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      resolve_mar14_regime(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, M.underlying_index_unconfirmed(u))
    case M.UkMiFirStrict{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      pick_strict_regime(pb, fp, imm_only)
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      pick_flex_branch_regime(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only)

law assess_after_basis_regime:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  {Laws.assess_regime(M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)) == reg : M.Regime}

def assess_after_basis_regime(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only):
  match pb flex r:
    case M.OutOfScope{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.LimbADirectVenue{} _ _:
      resolve_in_scope_regime(reg, M.LimbADirectVenue{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbAAdmissionRequested{} _ _:
      resolve_in_scope_regime(reg, M.LimbAAdmissionRequested{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbAOtcTotvMatch{} _ _:
      resolve_in_scope_regime(reg, M.LimbAOtcTotvMatch{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbBImmediateUnderlying{} _ _:
      resolve_in_scope_regime(reg, M.LimbBImmediateUnderlying{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbCIndex{} _ _:
      resolve_in_scope_regime(reg, M.LimbCIndex{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbCBasket{} _ _:
      resolve_in_scope_regime(reg, M.LimbCBasket{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbDFractionalRight{} _ _:
      resolve_in_scope_regime(reg, M.LimbDFractionalRight{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.ExcludedFxDerivative{} _ _:
      resolve_in_scope_regime(reg, M.ExcludedFxDerivative{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)

law assess_in_regime_regime:
  for +reg: M.Regime
  for +c: M.Case
  {Laws.assess_regime(M.assess_in_regime(reg, c)) == reg : M.Regime}

def assess_in_regime_regime(reg, c):
  match c:
    case M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}:
      match r fl dir:
        case M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb} M.InstrumentFlags{fx, cr, a89, rv, rr} M.DirectStatus{tr, rq, tv}:
          assess_after_basis_regime(
            reg,
            M.first_true_basis(
              M.strict_qualifies(M.is_mar14(reg), op, tr),
              M.strict_qualifies(M.is_mar14(reg), op, rq),
              M.strict_qualifies(M.is_mar14(reg), op, tv),
              M.limb_b_strict(M.is_mar14(reg), op, u),
              M.limb_c_idx_strict(M.is_mar14(reg), op, u),
              M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
              M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})
            ),
            M.strict_qualifies(M.is_mar14(reg), op, tr),
            M.strict_qualifies(M.is_mar14(reg), op, rq),
            M.strict_qualifies(M.is_mar14(reg), op, tv),
            M.limb_b_strict(M.is_mar14(reg), op, u),
            M.limb_c_idx_strict(M.is_mar14(reg), op, u),
            M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
            M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
            flex,
            subj,
            same,
            M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb},
            M.DirectStatus{tr, rq, tv},
            u,
            M.InstrumentFlags{fx, cr, a89, rv, rr},
            firds,
            Bool.and(fx, Bool.not(cr)),
            Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv)))))
          )

def Laws.date_before_flex_is_strict(td, h, flex, subj, same, r, fl, dir, u, firds):
  Equal.trans(
    M.Regime,
    Laws.assess_regime(M.assess_in_regime(M.determine_regime(td, flex), M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds})),
    M.determine_regime(td, flex),
    M.UkMiFirStrict{},
    assess_in_regime_regime(M.determine_regime(td, flex), M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}),
    determine_regime_before_flex(td, h, flex)
  )

def Laws.date_flex_window_is_flex_iff(td, h1, h2, f_eu, f_fx, f_idx, subj, same, r, fl, dir, u, firds):
  Equal.trans(
    Bool,
    Laws.regime_is_flex(Laws.assess_regime(M.assess_in_regime(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, r}, fl, dir, u, firds}))),
    Laws.regime_is_flex(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx})),
    Bool.or(f_eu, Bool.or(f_fx, f_idx)),
    Equal.cong(
      M.Regime,
      Bool,
      rg => Laws.regime_is_flex(rg),
      Laws.assess_regime(M.assess_in_regime(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, r}, fl, dir, u, firds})),
      M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}),
      assess_in_regime_regime(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, r}, fl, dir, u, firds})
    ),
    determine_regime_flex_window(td, h1, h2, f_eu, f_fx, f_idx)
  )

def Laws.date_mar14_is_mar14(td, h, flex, subj, same, r, fl, dir, u, firds):
  Equal.trans(
    M.Regime,
    Laws.assess_regime(M.assess_in_regime(M.determine_regime(td, flex), M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds})),
    M.determine_regime(td, flex),
    M.Mar14{},
    assess_in_regime_regime(M.determine_regime(td, flex), M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}),
    determine_regime_mar14(td, h, flex)
  )

def Laws.date_regime_boundary_witnesses():
  {==}


# Law 10: Status-regime exclusion invariants
# -----------------------------------------

law mar14_non_fx_consistent:
  for pb: M.Basis
  for rb: M.Basis
  for unconf: Bool
  for vol: Bool
  for imm: Bool
  {Laws.status_is_consistent_with_regime(M.mar14_non_fx_pick(M.Mar14{}, pb, rb, unconf, vol, imm)) == True{} : Bool}

def mar14_non_fx_consistent(pb, rb, unconf, vol, imm):
  match rb unconf vol:
    case M.OutOfScope{} True{} _:
      {==}
    case M.OutOfScope{} False{} True{}:
      {==}
    case M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbCIndex{} _ _:
      {==}
    case M.LimbCBasket{} _ _:
      {==}
    case M.LimbDFractionalRight{} _ _:
      {==}
    case M.ExcludedFxDerivative{} _ _:
      {==}

law pick_flex_consistent:
  for pb: M.Basis
  for eu: Bool
  for fx: Bool
  for emir: Bool
  for imm: Bool
  {Laws.status_is_consistent_with_regime(M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, pb, eu, fx, emir, imm)) == True{} : Bool}

def pick_flex_consistent(pb, eu, fx, emir, imm):
  match eu fx emir:
    case True{} _ _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} _:
      {==}

law out_of_scope_consistent:
  for reg: M.Regime
  for idx_over: Bool
  for zopt: Bool
  for fx_carve: Bool
  for is_idx: Bool
  for unconf: Bool
  for imm: Bool
  {Laws.status_is_consistent_with_regime(M.Assessment{reg, M.out_of_scope_status(reg, idx_over, zopt, fx_carve, is_idx, unconf), M.OutOfScope{}, imm, False{}}) == True{} : Bool}

def out_of_scope_consistent(reg, idx_over, zopt, fx_carve, is_idx, unconf, imm):
  match reg idx_over zopt fx_carve is_idx unconf:
    case M.Mar14{} _ _ True{} _ _:
      {==}
    case M.Mar14{} _ _ False{} False{} _:
      {==}
    case M.Mar14{} _ _ False{} True{} True{}:
      {==}
    case M.Mar14{} _ True{} False{} True{} False{}:
      {==}
    case M.Mar14{} _ False{} False{} True{} False{}:
      {==}
    case M.UkMiFirStrict{} _ _ _ True{} True{}:
      {==}
    case M.UkMiFirStrict{} _ _ _ True{} False{}:
      {==}
    case M.UkMiFirStrict{} _ _ _ False{} _:
      {==}
    case M.UkMiFirWithFlexibility{} True{} _ _ True{} True{}:
      {==}
    case M.UkMiFirWithFlexibility{} False{} _ _ True{} True{}:
      {==}
    case M.UkMiFirWithFlexibility{} True{} _ _ True{} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} False{} _ _ True{} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} _ _ _ False{} _:
      {==}

law resolve_mar14_consistent:
  for pb: M.Basis
  for +m_a_dir: Bool
  for +m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for +fs: Bool
  for +ao: Bool
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  for unconf_idx: Bool
  {Laws.status_is_consistent_with_regime(M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, unconf_idx)) == True{} : Bool}

def resolve_mar14_consistent(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, unconf_idx):
  match firds fx_carveout:
    case _ True{}:
      {==}
    case M.FirdsAbsence{+ia, +ra} False{}:
      mar14_non_fx_consistent(
        pb,
        M.first_true_basis(
          Bool.and(m_a_dir, Bool.not(Bool.and(fs, ia))),
          Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia))),
          m_a_totv,
          Bool.and(m_b, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_c_idx, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_c_bsk, Bool.not(Bool.and(fs, ra))),
          Bool.and(m_d, Bool.not(Bool.and(fs, ra)))
        ),
        unconf_idx,
        Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia)),
        imm_only
      )

law pick_strict_consistent:
  for pb: M.Basis
  for fp: Bool
  for imm_only: Bool
  {Laws.status_is_consistent_with_regime(M.pick_strict_in_scope(pb, fp, imm_only)) == True{} : Bool}

def pick_strict_consistent(pb, fp, imm_only):
  match pb fp:
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      {==}
    case M.LimbADirectVenue{} _:
      {==}
    case M.LimbAAdmissionRequested{} _:
      {==}
    case M.LimbAOtcTotvMatch{} _:
      {==}
    case M.LimbBImmediateUnderlying{} _:
      {==}
    case M.LimbCIndex{} _:
      {==}
    case M.LimbCBasket{} _:
      {==}
    case M.ExcludedFxDerivative{} _:
      {==}
    case M.OutOfScope{} _:
      {==}

law pick_flex_branch_consistent:
  for pb: M.Basis
  for fp: Bool
  for fe: Bool
  for ff: Bool
  for eb: Bool
  for gf: Bool
  for op: Bool
  for eo: Bool
  for fxs: Bool
  for subj_emir: Bool
  for same_txn_emir: Bool
  for fx_carveout: Bool
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for imm_only: Bool
  {Laws.status_is_consistent_with_regime(M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only)) == True{} : Bool}

def pick_flex_branch_consistent(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only):
  match pb fp:
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      pick_flex_consistent(M.LimbDFractionalRight{}, flex_eu_expr(fe, eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbADirectVenue{} _:
      pick_flex_consistent(M.LimbADirectVenue{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbADirectVenue{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAAdmissionRequested{} _:
      pick_flex_consistent(M.LimbAAdmissionRequested{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAOtcTotvMatch{} _:
      pick_flex_consistent(M.LimbAOtcTotvMatch{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbBImmediateUnderlying{} _:
      pick_flex_consistent(M.LimbBImmediateUnderlying{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCIndex{} _:
      pick_flex_consistent(M.LimbCIndex{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCIndex{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCBasket{} _:
      pick_flex_consistent(M.LimbCBasket{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCBasket{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.ExcludedFxDerivative{} _:
      pick_flex_consistent(M.ExcludedFxDerivative{}, flex_eu_expr(fe, eb, gf, op, fp, M.ExcludedFxDerivative{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.OutOfScope{} _:
      pick_flex_consistent(M.OutOfScope{}, flex_eu_expr(fe, eb, gf, op, fp, M.OutOfScope{}, dir, u, fl, eo), Bool.and(fx_carveout, ff), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)

law resolve_in_scope_consistent:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  {Laws.status_is_consistent_with_regime(M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)) == True{} : Bool}

def resolve_in_scope_consistent(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only):
  match reg flex r:
    case M.Mar14{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      resolve_mar14_consistent(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, fx_carveout, imm_only, M.underlying_index_unconfirmed(u))
    case M.UkMiFirStrict{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      pick_strict_consistent(pb, fp, imm_only)
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      pick_flex_branch_consistent(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, fx_carveout, dir, u, fl, imm_only)

law after_basis_consistent:
  for +reg: M.Regime
  for +pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for +u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_carveout: Bool
  for imm_only: Bool
  {Laws.status_is_consistent_with_regime(M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)) == True{} : Bool}

def after_basis_consistent(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only):
  match pb flex r:
    case M.OutOfScope{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      out_of_scope_consistent(reg, fi, zi, fx_carveout, M.underlying_is_index(u), M.underlying_index_unconfirmed(u), imm_only)
    case M.LimbADirectVenue{} _ _:
      resolve_in_scope_consistent(reg, M.LimbADirectVenue{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbAAdmissionRequested{} _ _:
      resolve_in_scope_consistent(reg, M.LimbAAdmissionRequested{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbAOtcTotvMatch{} _ _:
      resolve_in_scope_consistent(reg, M.LimbAOtcTotvMatch{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbBImmediateUnderlying{} _ _:
      resolve_in_scope_consistent(reg, M.LimbBImmediateUnderlying{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbCIndex{} _ _:
      resolve_in_scope_consistent(reg, M.LimbCIndex{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbCBasket{} _ _:
      resolve_in_scope_consistent(reg, M.LimbCBasket{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.LimbDFractionalRight{} _ _:
      resolve_in_scope_consistent(reg, M.LimbDFractionalRight{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)
    case M.ExcludedFxDerivative{} _ _:
      resolve_in_scope_consistent(reg, M.ExcludedFxDerivative{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, fx_carveout, imm_only)

law assess_in_reg_consistent:
  for +reg: M.Regime
  for +c: M.Case
  {Laws.status_is_consistent_with_regime(M.assess_in_regime(reg, c)) == True{} : Bool}

def assess_in_reg_consistent(reg, c):
  match c:
    case M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}:
      match r fl dir:
        case M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb} M.InstrumentFlags{fx, cr, a89, rv, rr} M.DirectStatus{tr, rq, tv}:
          after_basis_consistent(
            reg,
            M.first_true_basis(
              M.strict_qualifies(M.is_mar14(reg), op, tr),
              M.strict_qualifies(M.is_mar14(reg), op, rq),
              M.strict_qualifies(M.is_mar14(reg), op, tv),
              M.limb_b_strict(M.is_mar14(reg), op, u),
              M.limb_c_idx_strict(M.is_mar14(reg), op, u),
              M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
              M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})
            ),
            M.strict_qualifies(M.is_mar14(reg), op, tr),
            M.strict_qualifies(M.is_mar14(reg), op, rq),
            M.strict_qualifies(M.is_mar14(reg), op, tv),
            M.limb_b_strict(M.is_mar14(reg), op, u),
            M.limb_c_idx_strict(M.is_mar14(reg), op, u),
            M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
            M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
            flex,
            subj,
            same,
            M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb},
            M.DirectStatus{tr, rq, tv},
            u,
            M.InstrumentFlags{fx, cr, a89, rv, rr},
            firds,
            Bool.and(fx, Bool.not(cr)),
            Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv)))))
          )

def Laws.status_regime_invariants(c):
  match c:
    case M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}:
      assess_in_reg_consistent(M.determine_regime(td, flex), M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds})

# Laws 11-16
# ----------

law strict_fx_body:
  for td: D.Date
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for os: Bool
  for gib: Bool
  for eu: Bool
  for req: M.Venues
  for totv: M.Venues
  for u: M.Underlying
  for firds: M.FirdsAbsence
  {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirStrict{}, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{True{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, firds}))) == True{} : Bool}

def strict_fx_body(td, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, firds):
  match r:
    case M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}

def Laws.strict_mode_fx_stays_required(td, h, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, Laws.no_flex()), M.UkMiFirStrict{}, determine_regime_pre2028_noflex(td, h)) :
    {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, Laws.no_flex(), subj, same, r}, M.InstrumentFlags{True{}, crypto, art89, rv, rr}, M.DirectStatus{M.Venues{True{}, os, gib, eu}, req, totv}, u, firds}))) == True{} : Bool}
  strict_fx_body(td, subj, same, r, crypto, art89, rv, rr, os, gib, eu, req, totv, u, firds)

def Laws.strict_mode_fx_witness():
  {==}

law eu_preempts_fx_body:
  for td: D.Date
  for f_idx: Bool
  for same: Bool
  for r: M.Readings
  for firds: M.FirdsAbsence
  {M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, True{}, f_idx}, False{}, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.ReliefUnderSupervisoryFlexibility{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}

def eu_preempts_fx_body(td, f_idx, same, r, firds):
  match r:
    case M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      match gf op fp eb:
        case True{} True{} _ False{}:
          {==}
        case True{} False{} _ False{}:
          {==}
        case False{} True{} _ False{}:
          {==}
        case False{} False{} _ False{}:
          {==}
        case True{} True{} True{} True{}:
          {==}
        case True{} False{} True{} True{}:
          {==}
        case True{} True{} False{} True{}:
          {==}
        case True{} False{} False{} True{}:
          {==}
        case False{} True{} True{} True{}:
          {==}
        case False{} False{} True{} True{}:
          {==}
        case False{} True{} False{} True{}:
          {==}
        case False{} False{} False{} True{}:
          {==}

def Laws.eu_relief_preempts_uk_branch_fx_gate(td, h1, h2, f_idx, same, r, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{True{}, True{}, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, True{}, True{}, f_idx, {==})) :
    {M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, True{}, f_idx}, False{}, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.ReliefUnderSupervisoryFlexibility{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}
  eu_preempts_fx_body(td, f_idx, same, r, firds)

def Laws.eu_relief_preempts_fx_witness():
  {==}

law uk_fx_gate_body:
  for td: D.Date
  for f_eu: Bool
  for f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for u: M.Underlying
  for firds: M.FirdsAbsence
  {Bool.and(Laws.assess_fx_gate(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, u, firds})), Laws.fx_gate_check(subj, fx_same, same, Laws.assess_status(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, u, firds})))) == True{} : Bool}

def uk_fx_gate_body(td, f_eu, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, u, firds):
  match f_eu subj same fx_same eu_blk:
    case True{} True{} _ False{} True{}:
      {==}
    case True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} False{} True{} True{}:
      {==}
    case True{} False{} _ _ True{}:
      {==}
    case True{} True{} _ False{} False{}:
      {==}
    case True{} True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{} False{}:
      {==}
    case True{} False{} _ _ False{}:
      {==}
    case False{} True{} _ False{} _:
      {==}
    case False{} True{} True{} True{} _:
      {==}
    case False{} True{} False{} True{} _:
      {==}
    case False{} False{} _ _ _:
      {==}

def Laws.uk_branch_fx_gate_asymmetry(td, h1, h2, f_eu, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, u, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{f_eu, True{}, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, f_eu, True{}, f_idx, B.Bool.or_r(f_eu, Bool.or(True{}, f_idx), {==}))) :
    {Bool.and(
      Laws.assess_fx_gate(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, u, firds})),
      Laws.fx_gate_check(subj, fx_same, same, Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{f_eu, True{}, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, u, firds})))
    ) == True{} : Bool}
  uk_fx_gate_body(td, f_eu, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, u, firds)

def Laws.uk_branch_fx_gate_witness():
  {==}

law multi_limb_nexus_body:
  for td: D.Date
  for f_fx: Bool
  for f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for crypto: Bool
  for deeper: M.VenueList
  for firds: M.FirdsAbsence
  {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, True{}}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, firds}))) == True{} : Bool}

def multi_limb_nexus_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, crypto, deeper, firds):
  match gib_f os_pre frac_pre:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def Laws.multi_limb_uk_nexus_blocks_eu_relief(td, h1, h2, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, crypto, deeper, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{True{}, f_fx, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, True{}, f_fx, f_idx, {==})) :
    {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, True{}}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.eu_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, firds}))) == True{} : Bool}
  multi_limb_nexus_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, crypto, deeper, firds)

def Laws.multi_limb_uk_nexus_witness():
  {==}

law eu_otc_body:
  for td: D.Date
  for f_fx: Bool
  for f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_blk: Bool
  for crypto: Bool
  for deeper: M.VenueList
  for firds: M.FirdsAbsence
  {Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, False{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.eu_venues(), deeper}, firds}))), Bool.and(Laws.status_is_relief(Laws.assess_status(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.eu_venues(), deeper}, firds}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.eu_venues(), M.VNil{}}, False{}}, firds}))))) == True{} : Bool}

def eu_otc_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_blk, crypto, deeper, firds):
  match gib_f os_pre frac_pre eu_blk:
    case True{} True{} _ False{}:
      {==}
    case True{} False{} _ False{}:
      {==}
    case False{} True{} _ False{}:
      {==}
    case False{} False{} _ False{}:
      {==}
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} True{}:
      {==}

def Laws.eu_relief_otc_switch_and_unconfirmed_index_guard(td, h1, h2, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_blk, crypto, deeper, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{True{}, f_fx, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, True{}, f_fx, f_idx, {==})) :
    {Bool.and(
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, False{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.eu_venues(), deeper}, firds}))),
      Bool.and(
        Laws.status_is_relief(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.eu_venues(), deeper}, firds}))),
        Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, True{}, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.eu_venues(), M.VNil{}}, False{}}, firds})))
      )
    ) == True{} : Bool}
  eu_otc_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_blk, crypto, deeper, firds)

def Laws.eu_relief_otc_witness():
  {==}

law mar14_fx_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for conf: Bool
  for firds: M.FirdsAbsence
  {Bool.and(Bool.and(Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))), Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds})))), Bool.and(Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), Laws.empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds}))), Laws.basis_is_out_of_scope(Laws.assess_basis(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), Laws.empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds}))))) == True{} : Bool}

def mar14_fx_body(td, flex, subj, same, r, conf, firds):
  match flex r conf firds:
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} False{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, True{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} False{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} True{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, True{}, fxs, eo, eb} False{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} True{} M.FirdsAbsence{ia, ra}:
      {==}
    case M.Flexibility{fe, ff, False{}} M.Readings{gf, fs, ao, op, fp, False{}, fxs, eo, eb} False{} M.FirdsAbsence{ia, ra}:
      {==}

def Laws.mar14_fx_excluded_when_in_scope_only(td, h, flex, subj, same, r, conf, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Bool.and(
        Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}))),
        Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds})))
      ),
      Bool.and(
        Laws.status_is_not_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), Laws.empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds}))),
        Laws.basis_is_out_of_scope(Laws.assess_basis(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(True{}, False{}), Laws.empty_direct(), M.InstrumentIndex{M.VNil{}, conf}, firds})))
      )
    ) == True{} : Bool}
  mar14_fx_body(td, flex, subj, same, r, conf, firds)

def Laws.mar14_fx_excluded_witness():
  {==}

# Law 17: Crypto-derivative precedence
# --------------------------------------

law no_fx_mar14_pick:
  for pb: M.Basis
  for rb: M.Basis
  for unconf: Bool
  for vol: Bool
  for imm: Bool
  {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.or(Laws.is_excluded_fx_basis(rb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.mar14_non_fx_pick(M.Mar14{}, pb, rb, unconf, vol, imm)))), Bool.not(Laws.assess_fx_gate(M.mar14_non_fx_pick(M.Mar14{}, pb, rb, unconf, vol, imm)))))) == True{} : Bool}

def no_fx_mar14_pick(pb, rb, unconf, vol, imm):
  match pb rb unconf vol:
    case M.ExcludedFxDerivative{} _ _ _:
      {==}
    case M.OutOfScope{} M.OutOfScope{} True{} _:
      {==}
    case M.OutOfScope{} M.OutOfScope{} False{} True{}:
      {==}
    case M.OutOfScope{} M.OutOfScope{} False{} False{}:
      {==}
    case M.OutOfScope{} M.LimbADirectVenue{} _ _:
      {==}
    case M.OutOfScope{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.OutOfScope{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.OutOfScope{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.OutOfScope{} M.LimbCIndex{} _ _:
      {==}
    case M.OutOfScope{} M.LimbCBasket{} _ _:
      {==}
    case M.OutOfScope{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.OutOfScope{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbADirectVenue{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbADirectVenue{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbADirectVenue{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbADirectVenue{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbADirectVenue{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbADirectVenue{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbAAdmissionRequested{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbAAdmissionRequested{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbAAdmissionRequested{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbAOtcTotvMatch{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbAOtcTotvMatch{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbAOtcTotvMatch{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbBImmediateUnderlying{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbBImmediateUnderlying{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbBImmediateUnderlying{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbCIndex{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbCIndex{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbCIndex{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbCIndex{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbCIndex{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbCIndex{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbCBasket{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbCBasket{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbCBasket{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbCBasket{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbCBasket{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbCBasket{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.OutOfScope{} True{} _:
      {==}
    case M.LimbDFractionalRight{} M.OutOfScope{} False{} True{}:
      {==}
    case M.LimbDFractionalRight{} M.OutOfScope{} False{} False{}:
      {==}
    case M.LimbDFractionalRight{} M.LimbADirectVenue{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbCIndex{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbCBasket{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.LimbDFractionalRight{} _ _:
      {==}
    case M.LimbDFractionalRight{} M.ExcludedFxDerivative{} _ _:
      {==}

def no_fx_flex_pick(pb: M.Basis, eu: Bool, emir: Bool, imm: Bool) -> {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, pb, eu, False{}, emir, imm)))), Bool.not(Laws.assess_fx_gate(M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, pb, eu, False{}, emir, imm))))) == True{} : Bool}:
  match pb eu emir:
    case M.ExcludedFxDerivative{} _ _:
      {==}
    case M.OutOfScope{} True{} _:
      {==}
    case M.OutOfScope{} False{} _:
      {==}
    case M.LimbADirectVenue{} True{} _:
      {==}
    case M.LimbADirectVenue{} False{} _:
      {==}
    case M.LimbAAdmissionRequested{} True{} _:
      {==}
    case M.LimbAAdmissionRequested{} False{} _:
      {==}
    case M.LimbAOtcTotvMatch{} True{} _:
      {==}
    case M.LimbAOtcTotvMatch{} False{} _:
      {==}
    case M.LimbBImmediateUnderlying{} True{} _:
      {==}
    case M.LimbBImmediateUnderlying{} False{} _:
      {==}
    case M.LimbCIndex{} True{} _:
      {==}
    case M.LimbCIndex{} False{} _:
      {==}
    case M.LimbCBasket{} True{} _:
      {==}
    case M.LimbCBasket{} False{} _:
      {==}
    case M.LimbDFractionalRight{} True{} _:
      {==}
    case M.LimbDFractionalRight{} False{} _:
      {==}

law no_fx_mar14_ft:
  for pb: M.Basis
  for +b1: Bool
  for +b2: Bool
  for +b3: Bool
  for +b4: Bool
  for +b5: Bool
  for +b6: Bool
  for +b7: Bool
  for unconf: Bool
  for vol: Bool
  for imm: Bool
  {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(b1, b2, b3, b4, b5, b6, b7), unconf, vol, imm)))), Bool.not(Laws.assess_fx_gate(M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(b1, b2, b3, b4, b5, b6, b7), unconf, vol, imm))))) == True{} : Bool}

def no_fx_mar14_ft(pb, b1, b2, b3, b4, b5, b6, b7, unconf, vol, imm):
  match b1 b2 b3 b4 b5 b6 b7:
    case True{} _ _ _ _ _ _:
      no_fx_mar14_pick(pb, M.LimbADirectVenue{}, unconf, vol, imm)
    case False{} True{} _ _ _ _ _:
      no_fx_mar14_pick(pb, M.LimbAAdmissionRequested{}, unconf, vol, imm)
    case False{} False{} True{} _ _ _ _:
      no_fx_mar14_pick(pb, M.LimbAOtcTotvMatch{}, unconf, vol, imm)
    case False{} False{} False{} True{} _ _ _:
      no_fx_mar14_pick(pb, M.LimbBImmediateUnderlying{}, unconf, vol, imm)
    case False{} False{} False{} False{} True{} _ _:
      no_fx_mar14_pick(pb, M.LimbCIndex{}, unconf, vol, imm)
    case False{} False{} False{} False{} False{} True{} _:
      no_fx_mar14_pick(pb, M.LimbCBasket{}, unconf, vol, imm)
    case False{} False{} False{} False{} False{} False{} True{}:
      no_fx_mar14_pick(pb, M.LimbDFractionalRight{}, unconf, vol, imm)
    case False{} False{} False{} False{} False{} False{} False{}:
      no_fx_mar14_pick(pb, M.OutOfScope{}, unconf, vol, imm)

law no_fx_resolve_mar14:
  for pb: M.Basis
  for +m_a_dir: Bool
  for +m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for +fs: Bool
  for +ao: Bool
  for firds: M.FirdsAbsence
  for imm_only: Bool
  for unconf_idx: Bool
  {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, False{}, imm_only, unconf_idx)))), Bool.not(Laws.assess_fx_gate(M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, False{}, imm_only, unconf_idx))))) == True{} : Bool}

def no_fx_resolve_mar14(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, imm_only, unconf_idx):
  match firds:
    case M.FirdsAbsence{+ia, +ra}:
      no_fx_mar14_ft(
        pb,
        Bool.and(m_a_dir, Bool.not(Bool.and(fs, ia))),
        Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia))),
        m_a_totv,
        Bool.and(m_b, Bool.not(Bool.and(fs, ra))),
        Bool.and(m_c_idx, Bool.not(Bool.and(fs, ra))),
        Bool.and(m_c_bsk, Bool.not(Bool.and(fs, ra))),
        Bool.and(m_d, Bool.not(Bool.and(fs, ra))),
        unconf_idx,
        Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia)),
        imm_only
      )

def no_fx_pick_strict(pb: M.Basis, fp: Bool, imm_only: Bool) -> {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.pick_strict_in_scope(pb, fp, imm_only)))), Bool.not(Laws.assess_fx_gate(M.pick_strict_in_scope(pb, fp, imm_only))))) == True{} : Bool}:
  match pb fp:
    case M.ExcludedFxDerivative{} _:
      {==}
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      {==}
    case M.LimbADirectVenue{} _:
      {==}
    case M.LimbAAdmissionRequested{} _:
      {==}
    case M.LimbAOtcTotvMatch{} _:
      {==}
    case M.LimbBImmediateUnderlying{} _:
      {==}
    case M.LimbCIndex{} _:
      {==}
    case M.LimbCBasket{} _:
      {==}
    case M.OutOfScope{} _:
      {==}

def no_fx_pick_flex_branch(pb: M.Basis, fp: Bool, fe: Bool, ff: Bool, eb: Bool, gf: Bool, op: Bool, eo: Bool, fxs: Bool, subj_emir: Bool, same_txn_emir: Bool, dir: M.DirectStatus, u: M.Underlying, fl: M.InstrumentFlags, imm_only: Bool) -> {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, False{}, dir, u, fl, imm_only)))), Bool.not(Laws.assess_fx_gate(M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, False{}, dir, u, fl, imm_only))))) == True{} : Bool}:
  match pb fp:
    case M.ExcludedFxDerivative{} _:
      {==}
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      no_fx_flex_pick(M.LimbDFractionalRight{}, flex_eu_expr(fe, eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbADirectVenue{} _:
      no_fx_flex_pick(M.LimbADirectVenue{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbADirectVenue{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAAdmissionRequested{} _:
      no_fx_flex_pick(M.LimbAAdmissionRequested{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbAOtcTotvMatch{} _:
      no_fx_flex_pick(M.LimbAOtcTotvMatch{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbBImmediateUnderlying{} _:
      no_fx_flex_pick(M.LimbBImmediateUnderlying{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCIndex{} _:
      no_fx_flex_pick(M.LimbCIndex{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCIndex{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.LimbCBasket{} _:
      no_fx_flex_pick(M.LimbCBasket{}, flex_eu_expr(fe, eb, gf, op, fp, M.LimbCBasket{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)
    case M.OutOfScope{} _:
      no_fx_flex_pick(M.OutOfScope{}, flex_eu_expr(fe, eb, gf, op, fp, M.OutOfScope{}, dir, u, fl, eo), Bool.and(subj_emir, Bool.or(Bool.not(fxs), same_txn_emir)), imm_only)

law no_fx_resolve_in_scope:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for imm_only: Bool
  {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only)))), Bool.not(Laws.assess_fx_gate(M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only))))) == True{} : Bool}

def no_fx_resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only):
  match reg flex r:
    case M.Mar14{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      no_fx_resolve_mar14(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, fs, ao, firds, imm_only, M.underlying_index_unconfirmed(u))
    case M.UkMiFirStrict{} _ M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      no_fx_pick_strict(pb, fp, imm_only)
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      no_fx_pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj_emir, same_txn_emir, dir, u, fl, imm_only)

law no_fx_when_false_carveout:
  for reg: M.Regime
  for +pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for +u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for imm_only: Bool
  {Bool.or(Laws.is_excluded_fx_basis(pb), Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only)))), Bool.not(Laws.assess_fx_gate(M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only))))) == True{} : Bool}

def no_fx_when_false_carveout(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only):
  match pb flex r:
    case M.OutOfScope{} M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      {==}
    case M.ExcludedFxDerivative{} _ _:
      {==}
    case M.LimbADirectVenue{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbADirectVenue{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbAAdmissionRequested{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbAAdmissionRequested{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbAOtcTotvMatch{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbAOtcTotvMatch{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbBImmediateUnderlying{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbBImmediateUnderlying{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbCIndex{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbCIndex{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbCBasket{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbCBasket{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case M.LimbDFractionalRight{} _ _:
      no_fx_resolve_in_scope(reg, M.LimbDFractionalRight{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)

law no_fx_with_matches:
  for reg: M.Regime
  for +m_a_dir: Bool
  for +m_a_req: Bool
  for +m_a_totv: Bool
  for +m_b: Bool
  for +m_c_idx: Bool
  for +m_c_bsk: Bool
  for +m_d: Bool
  for flex: M.Flexibility
  for subj_emir: Bool
  for same_txn_emir: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for +u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for imm_only: Bool
  {Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_after_basis(reg, M.first_true_basis(m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d), m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only)))), Bool.not(Laws.assess_fx_gate(M.assess_after_basis(reg, M.first_true_basis(m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d), m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, False{}, imm_only)))) == True{} : Bool}

def no_fx_with_matches(reg, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only):
  match m_a_dir m_a_req m_a_totv m_b m_c_idx m_c_bsk m_d:
    case True{} _ _ _ _ _ _:
      no_fx_when_false_carveout(reg, M.LimbADirectVenue{}, True{}, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} True{} _ _ _ _ _:
      no_fx_when_false_carveout(reg, M.LimbAAdmissionRequested{}, False{}, True{}, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} True{} _ _ _ _:
      no_fx_when_false_carveout(reg, M.LimbAOtcTotvMatch{}, False{}, False{}, True{}, m_b, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} False{} True{} _ _ _:
      no_fx_when_false_carveout(reg, M.LimbBImmediateUnderlying{}, False{}, False{}, False{}, True{}, m_c_idx, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} False{} False{} True{} _ _:
      no_fx_when_false_carveout(reg, M.LimbCIndex{}, False{}, False{}, False{}, False{}, True{}, m_c_bsk, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} False{} False{} False{} True{} _:
      no_fx_when_false_carveout(reg, M.LimbCBasket{}, False{}, False{}, False{}, False{}, False{}, True{}, m_d, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} False{} False{} False{} False{} True{}:
      no_fx_when_false_carveout(reg, M.LimbDFractionalRight{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)
    case False{} False{} False{} False{} False{} False{} False{}:
      no_fx_when_false_carveout(reg, M.OutOfScope{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, flex, subj_emir, same_txn_emir, r, dir, u, fl, firds, imm_only)

law crypto_assess_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for +fx: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for dir: M.DirectStatus
  for +u: M.Underlying
  for firds: M.FirdsAbsence
  {Bool.and(Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{fx, True{}, art89, rv, rr}, dir, u, firds})))), Bool.not(Laws.assess_fx_gate(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{fx, True{}, art89, rv, rr}, dir, u, firds})))) == True{} : Bool}

def crypto_assess_in_reg(reg, td, flex, subj, same, r, fx, art89, rv, rr, dir, u, firds):
  match r dir:
    case M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb} M.DirectStatus{+tr, +rq, +tv}:
      %Equal.sym(Bool, Bool.and(fx, False{}), False{}, B.Bool.and_false_r(fx)) :
        {Bool.and(
          Bool.not(Laws.is_excluded_fx_basis(Laws.assess_basis(M.assess_after_basis(
            reg,
            M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv), M.limb_b_strict(M.is_mar14(reg), op, u), M.limb_c_idx_strict(M.is_mar14(reg), op, u), M.limb_c_bsk_strict(M.is_mar14(reg), op, u), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, True{}, art89, rv, rr})),
            M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv),
            M.limb_b_strict(M.is_mar14(reg), op, u), M.limb_c_idx_strict(M.is_mar14(reg), op, u), M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
            M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, True{}, art89, rv, rr}),
            flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, u,
            M.InstrumentFlags{fx, True{}, art89, rv, rr}, firds, _,
            Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv)))))
          )))),
          Bool.not(Laws.assess_fx_gate(M.assess_after_basis(
            reg,
            M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv), M.limb_b_strict(M.is_mar14(reg), op, u), M.limb_c_idx_strict(M.is_mar14(reg), op, u), M.limb_c_bsk_strict(M.is_mar14(reg), op, u), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, True{}, art89, rv, rr})),
            M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv),
            M.limb_b_strict(M.is_mar14(reg), op, u), M.limb_c_idx_strict(M.is_mar14(reg), op, u), M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
            M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, True{}, art89, rv, rr}),
            flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, u,
            M.InstrumentFlags{fx, True{}, art89, rv, rr}, firds, _,
            Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv)))))
          )))
        ) == True{} : Bool}
      no_fx_with_matches(
        reg,
        M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv),
        M.limb_b_strict(M.is_mar14(reg), op, u), M.limb_c_idx_strict(M.is_mar14(reg), op, u), M.limb_c_bsk_strict(M.is_mar14(reg), op, u),
        M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, True{}, art89, rv, rr}),
        flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, u,
        M.InstrumentFlags{fx, True{}, art89, rv, rr}, firds,
        Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv)))))
      )

def Laws.crypto_never_fx_relieved_or_excluded(ctx, fx, art89, rv, rr, dir, u, firds):
  match ctx:
    case M.Context{td, flex, subj, same, r}:
      crypto_assess_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, fx, art89, rv, rr, dir, u, firds)

# Law 18: MAR 14 EU and Gibraltar out of scope when no UK or UK-overseas venue
# ----------------------------------------------------------------------------

law mar14_oos_never_req:
  for fi: Bool
  for zi: Bool
  for fx_carve: Bool
  for u: M.Underlying
  {Laws.status_is_required(M.out_of_scope_status(M.Mar14{}, fi, zi, fx_carve, M.underlying_is_index(u), M.underlying_index_unconfirmed(u))) == False{} : Bool}

def mar14_oos_never_req(fi, zi, fx_carve, u):
  match zi fx_carve u:
    case _ True{} _:
      {==}
    case _ False{} M.NoUnderlying{}:
      {==}
    case _ False{} M.SingleChain{im, dp}:
      {==}
    case _ False{} M.Basket{cs}:
      {==}
    case True{} False{} M.InstrumentIndex{cs, True{}}:
      {==}
    case False{} False{} M.InstrumentIndex{cs, True{}}:
      {==}
    case _ False{} M.InstrumentIndex{cs, False{}}:
      {==}

law mar14_oos_after_any:
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_carve: Bool
  for imm_only: Bool
  {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(M.Mar14{}, M.OutOfScope{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, flex, subj, same, r, dir, u, fl, firds, fx_carve, imm_only))) == False{} : Bool}

def mar14_oos_after_any(flex, subj, same, r, dir, u, fl, firds, fx_carve, imm_only):
  match flex r:
    case M.Flexibility{fe, ff, fi} M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}:
      mar14_oos_never_req(fi, zi, fx_carve, u)

law mar14_non_uk_step:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for +tr: M.Venues
  for +rq: M.Venues
  for +tv: M.Venues
  for mb: Bool
  for mc: Bool
  for mk: Bool
  for md: Bool
  for fl: M.InstrumentFlags
  for +u: M.Underlying
  for firds: M.FirdsAbsence
  for fx_carve: Bool
  for htr: {M.strict_qualifies(True{}, True{}, tr) == False{} : Bool}
  for hrq: {M.strict_qualifies(True{}, True{}, rq) == False{} : Bool}
  for htv: {M.strict_qualifies(True{}, True{}, tv) == False{} : Bool}
  for hmb: {mb == False{} : Bool}
  for hmc: {mc == False{} : Bool}
  for hmk: {mk == False{} : Bool}
  for hmd: {md == False{} : Bool}
  {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
    M.Mar14{},
    M.first_true_basis(M.strict_qualifies(True{}, True{}, tr), M.strict_qualifies(True{}, True{}, rq), M.strict_qualifies(True{}, True{}, tv), mb, mc, mk, md),
    M.strict_qualifies(True{}, True{}, tr),
    M.strict_qualifies(True{}, True{}, rq),
    M.strict_qualifies(True{}, True{}, tv),
    mb,
    mc,
    mk,
    md,
    flex,
    subj,
    same,
    r,
    M.DirectStatus{tr, rq, tv},
    u,
    fl,
    firds,
    fx_carve,
    Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(True{}, True{}, tr), Bool.or(M.strict_qualifies(True{}, True{}, rq), M.strict_qualifies(True{}, True{}, tv)))))
  ))) == False{} : Bool}

def mar14_non_uk_step(td, flex, subj, same, r, tr, rq, tv, mb, mc, mk, md, fl, u, firds, fx_carve, htr, hrq, htv, hmb, hmc, hmk, hmd):
  %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, tr), False{}, htr) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(_, M.strict_qualifies(True{}, True{}, rq), M.strict_qualifies(True{}, True{}, tv), mb, mc, mk, md),
      _, M.strict_qualifies(True{}, True{}, rq), M.strict_qualifies(True{}, True{}, tv), mb, mc, mk, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(_, Bool.or(M.strict_qualifies(True{}, True{}, rq), M.strict_qualifies(True{}, True{}, tv)))))
    ))) == False{} : Bool}
  %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, rq), False{}, hrq) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, _, M.strict_qualifies(True{}, True{}, tv), mb, mc, mk, md),
      False{}, _, M.strict_qualifies(True{}, True{}, tv), mb, mc, mk, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(False{}, Bool.or(_, M.strict_qualifies(True{}, True{}, tv)))))
    ))) == False{} : Bool}
  %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, tv), False{}, htv) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, False{}, _, mb, mc, mk, md),
      False{}, False{}, _, mb, mc, mk, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(False{}, Bool.or(False{}, _))))
    ))) == False{} : Bool}
  %Equal.sym(Bool, mb, False{}, hmb) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, False{}, False{}, _, mc, mk, md),
      False{}, False{}, False{}, _, mc, mk, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), True{})
    ))) == False{} : Bool}
  %Equal.sym(Bool, mc, False{}, hmc) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, False{}, False{}, False{}, _, mk, md),
      False{}, False{}, False{}, False{}, _, mk, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), True{})
    ))) == False{} : Bool}
  %Equal.sym(Bool, mk, False{}, hmk) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, False{}, False{}, False{}, False{}, _, md),
      False{}, False{}, False{}, False{}, False{}, _, md,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), True{})
    ))) == False{} : Bool}
  %Equal.sym(Bool, md, False{}, hmd) :
    {Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
      M.Mar14{},
      M.first_true_basis(False{}, False{}, False{}, False{}, False{}, False{}, _),
      False{}, False{}, False{}, False{}, False{}, False{}, _,
      flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve,
      Bool.and(M.underlying_single_chain(u), True{})
    ))) == False{} : Bool}
  mar14_oos_after_any(flex, subj, same, r, M.DirectStatus{tr, rq, tv}, u, fl, firds, fx_carve, Bool.and(M.underlying_single_chain(u), True{}))

law mar14_limb_b_zero:
  for os_pre28: Bool
  for u: M.Underlying
  for h: {Laws.all_underlying_non_uk(u) == True{} : Bool}
  {M.limb_b_strict(True{}, os_pre28, u) == False{} : Bool}

def mar14_limb_b_zero(os_pre28, u, h):
  match u:
    case M.NoUnderlying{}:
      {==}
    case M.SingleChain{imm, deeper}:
      non_uk_venue_mar14_false(imm, h)
    case M.InstrumentIndex{cs, conf}:
      {==}
    case M.Basket{cs}:
      {==}

law mar14_limb_c_idx_zero:
  for os_pre28: Bool
  for u: M.Underlying
  for h: {Laws.all_underlying_non_uk(u) == True{} : Bool}
  {M.limb_c_idx_strict(True{}, os_pre28, u) == False{} : Bool}

def mar14_limb_c_idx_zero(os_pre28, u, h):
  match u:
    case M.NoUnderlying{}:
      {==}
    case M.SingleChain{imm, deeper}:
      {==}
    case M.InstrumentIndex{cs, conf}:
      all_non_uk_strict_zero(cs, os_pre28, h)
    case M.Basket{cs}:
      {==}

law mar14_limb_c_bsk_zero:
  for os_pre28: Bool
  for u: M.Underlying
  for h: {Laws.all_underlying_non_uk(u) == True{} : Bool}
  {M.limb_c_bsk_strict(True{}, os_pre28, u) == False{} : Bool}

def mar14_limb_c_bsk_zero(os_pre28, u, h):
  match u:
    case M.NoUnderlying{}:
      {==}
    case M.SingleChain{imm, deeper}:
      {==}
    case M.InstrumentIndex{cs, conf}:
      {==}
    case M.Basket{cs}:
      all_non_uk_strict_zero(cs, os_pre28, h)

law mar14_limb_d_zero:
  for os_pre28: Bool
  for fl: M.InstrumentFlags
  for +h: {Laws.all_flags_non_uk(fl) == True{} : Bool}
  {M.limb_d_strict(True{}, os_pre28, fl) == False{} : Bool}

def mar14_limb_d_zero(os_pre28, fl, h):
  match fl:
    case M.InstrumentFlags{fx, cr, a89, +rv, +rr}:
      %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, rv), False{}, non_uk_venue_mar14_false(rv, B.Bool.and_l(Bool.not(Laws.is_uk_or_os_venue(rv)), Bool.not(Laws.is_uk_or_os_venue(rr)), h))) :
        {Bool.and(a89, Bool.or(_, M.strict_qualifies(True{}, True{}, rr))) == False{} : Bool}
      %Equal.sym(Bool, M.strict_qualifies(True{}, True{}, rr), False{}, non_uk_venue_mar14_false(rr, B.Bool.and_r(Bool.not(Laws.is_uk_or_os_venue(rv)), Bool.not(Laws.is_uk_or_os_venue(rr)), h))) :
        {Bool.and(a89, Bool.or(False{}, _)) == False{} : Bool}
      B.Bool.and_false_r(a89)

law mar14_non_uk_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for +fl: M.InstrumentFlags
  for hf: {Laws.all_flags_non_uk(fl) == True{} : Bool}
  for +dir: M.DirectStatus
  for +hdir: {Laws.all_direct_non_uk(dir) == True{} : Bool}
  for +u: M.Underlying
  for +hu: {Laws.all_underlying_non_uk(u) == True{} : Bool}
  for firds: M.FirdsAbsence
  {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}))) == False{} : Bool}

def mar14_non_uk_body(td, flex, subj, same, r, fl, hf, dir, hdir, u, hu, firds):
  match r fl dir:
    case M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb} M.InstrumentFlags{+fx, +cr, +a89, +rv, +rr} M.DirectStatus{+tr, +rq, +tv}:
      mar14_non_uk_step(
        td,
        flex,
        subj,
        same,
        M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb},
        tr,
        rq,
        tv,
        M.limb_b_strict(True{}, op, u),
        M.limb_c_idx_strict(True{}, op, u),
        M.limb_c_bsk_strict(True{}, op, u),
        M.limb_d_strict(True{}, op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
        M.InstrumentFlags{fx, cr, a89, rv, rr},
        u,
        firds,
        Bool.and(fx, Bool.not(cr)),
        non_uk_venue_mar14_false(tr, B.Bool.and_l(Bool.not(Laws.is_uk_or_os_venue(tr)), Bool.and(Bool.not(Laws.is_uk_or_os_venue(rq)), Bool.not(Laws.is_uk_or_os_venue(tv))), hdir)),
        non_uk_venue_mar14_false(rq, B.Bool.and_l(Bool.not(Laws.is_uk_or_os_venue(rq)), Bool.not(Laws.is_uk_or_os_venue(tv)), B.Bool.and_r(Bool.not(Laws.is_uk_or_os_venue(tr)), Bool.and(Bool.not(Laws.is_uk_or_os_venue(rq)), Bool.not(Laws.is_uk_or_os_venue(tv))), hdir))),
        non_uk_venue_mar14_false(tv, B.Bool.and_r(Bool.not(Laws.is_uk_or_os_venue(rq)), Bool.not(Laws.is_uk_or_os_venue(tv)), B.Bool.and_r(Bool.not(Laws.is_uk_or_os_venue(tr)), Bool.and(Bool.not(Laws.is_uk_or_os_venue(rq)), Bool.not(Laws.is_uk_or_os_venue(tv))), hdir))),
        mar14_limb_b_zero(op, u, hu),
        mar14_limb_c_idx_zero(op, u, hu),
        mar14_limb_c_bsk_zero(op, u, hu),
        mar14_limb_d_zero(op, M.InstrumentFlags{fx, cr, a89, rv, rr}, hf)
      )

def Laws.mar14_eu_and_gibraltar_out_of_scope(td, hd, flex, subj, same, r, fl, hf, dir, hdir, u, hu, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, hd, flex)) :
    {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, u, firds}))) == False{} : Bool}
  mar14_non_uk_body(td, flex, subj, same, r, fl, hf, dir, hdir, u, hu, firds)

def Laws.mar14_eu_and_gibraltar_witness():
  {==}

# Law 19: Basket order invariance & prepends
# ------------------------------------------

def cont_nexus_basket_eq(
  eb: Bool,
  +gf: Bool,
  +op: Bool,
  fp: Bool,
  pb: M.Basis,
  dir: M.DirectStatus,
  fl: M.InstrumentFlags,
  +cs1: M.VenueList,
  +cs2: M.VenueList,
  h_cont: {M.any_venue_matches(op, Bool.not(gf), False{}, cs1) == M.any_venue_matches(op, Bool.not(gf), False{}, cs2) : Bool}
) -> {M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.Basket{cs1}, fl) == M.has_continuing_nexus(eb, gf, op, fp, pb, dir, M.Basket{cs2}, fl) : Bool}:
  match eb pb dir:
    case True{} _ M.DirectStatus{tr, rq, tv}:
      %Equal.sym(Bool, M.any_venue_matches(op, Bool.not(gf), False{}, cs1), M.any_venue_matches(op, Bool.not(gf), False{}, cs2), h_cont) :
        {Bool.or(Bool.or(M.cont_qualifies(gf, op, tr), Bool.or(M.cont_qualifies(gf, op, rq), M.cont_qualifies(gf, op, tv))), Bool.or(Bool.or(False{}, Bool.or(False{}, _)), Bool.and(fp, M.limb_d_cont(gf, op, fl)))) == M.has_continuing_nexus(True{}, gf, op, fp, pb, M.DirectStatus{tr, rq, tv}, M.Basket{cs2}, fl) : Bool}
      {==}
    case False{} M.LimbCBasket{} _:
      h_cont
    case False{} M.LimbADirectVenue{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbAAdmissionRequested{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbAOtcTotvMatch{} M.DirectStatus{tr, rq, tv}:
      {==}
    case False{} M.LimbBImmediateUnderlying{} _:
      {==}
    case False{} M.LimbCIndex{} _:
      {==}
    case False{} M.LimbDFractionalRight{} _:
      {==}
    case False{} M.ExcludedFxDerivative{} _:
      {==}
    case False{} M.OutOfScope{} _:
      {==}

law basket_pick_flex_branch_eq:
  for +pb: M.Basis
  for +fp: Bool
  for fe: Bool
  for ff: Bool
  for +eb: Bool
  for +gf: Bool
  for +op: Bool
  for eo: Bool
  for fxs: Bool
  for subj: Bool
  for same: Bool
  for fx_c: Bool
  for +dir: M.DirectStatus
  for +fl: M.InstrumentFlags
  for +cs1: M.VenueList
  for +cs2: M.VenueList
  for h_cont: {M.any_venue_matches(op, Bool.not(gf), False{}, cs1) == M.any_venue_matches(op, Bool.not(gf), False{}, cs2) : Bool}
  for imm: Bool
  {M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs1}, fl, imm) == M.pick_flex_branch(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}

def basket_pick_flex_branch_eq(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, fl, cs1, cs2, h_cont, imm):
  match pb fp:
    case M.LimbDFractionalRight{} False{}:
      {==}
    case M.LimbDFractionalRight{} True{}:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, True{}, M.LimbDFractionalRight{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbDFractionalRight{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbDFractionalRight{}, True{}, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbADirectVenue{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbADirectVenue{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbADirectVenue{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbADirectVenue{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbADirectVenue{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(True{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbADirectVenue{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbAAdmissionRequested{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbAAdmissionRequested{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbAAdmissionRequested{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbAAdmissionRequested{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbAOtcTotvMatch{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbAOtcTotvMatch{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbAOtcTotvMatch{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(True{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbAOtcTotvMatch{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbBImmediateUnderlying{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbBImmediateUnderlying{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbBImmediateUnderlying{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, True{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbBImmediateUnderlying{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbCIndex{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbCIndex{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbCIndex{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbCIndex{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbCIndex{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, True{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbCIndex{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.LimbCBasket{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.LimbCBasket{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.LimbCBasket{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.LimbCBasket{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbCBasket{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, True{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.LimbCBasket{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.ExcludedFxDerivative{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.ExcludedFxDerivative{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.ExcludedFxDerivative{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.ExcludedFxDerivative{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.ExcludedFxDerivative{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.ExcludedFxDerivative{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}
    case M.OutOfScope{} _:
      %Equal.sym(Bool, M.has_continuing_nexus(eb, gf, op, fp, M.OutOfScope{}, dir, M.Basket{cs1}, fl), M.has_continuing_nexus(eb, gf, op, fp, M.OutOfScope{}, dir, M.Basket{cs2}, fl), cont_nexus_basket_eq(eb, gf, op, fp, M.OutOfScope{}, dir, fl, cs1, cs2, h_cont)) :
        {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.OutOfScope{}, Bool.and(fe, Bool.and(Bool.not(_), Bool.or(False{}, Bool.and(eo, False{})))), Bool.and(fx_c, ff), Bool.and(subj, Bool.or(Bool.not(fxs), same)), imm) == M.pick_flex_branch(M.OutOfScope{}, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, M.Basket{cs2}, fl, imm) : M.Assessment}
      {==}

def basket_pick_strict_eq(pb: M.Basis, fp: Bool, imm: Bool) -> {M.pick_strict_in_scope(pb, fp, imm) == M.pick_strict_in_scope(pb, fp, imm) : M.Assessment}:
  {==}

law basket_resolve_eq:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for +gf: Bool
  for fs: Bool
  for ao: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for dir: M.DirectStatus
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_c: Bool
  for +cs1: M.VenueList
  for +cs2: M.VenueList
  for h_cont: {M.any_venue_matches(op, Bool.not(gf), False{}, cs1) == M.any_venue_matches(op, Bool.not(gf), False{}, cs2) : Bool}
  for imm: Bool
  {M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, dir, M.Basket{cs1}, fl, firds, fx_c, imm) == M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, dir, M.Basket{cs2}, fl, firds, fx_c, imm) : M.Assessment}

def basket_resolve_eq(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm):
  match reg flex:
    case M.Mar14{} _:
      {==}
    case M.UkMiFirStrict{} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, fi}:
      basket_pick_flex_branch_eq(pb, fp, fe, ff, eb, gf, op, eo, fxs, subj, same, fx_c, dir, fl, cs1, cs2, h_cont, imm)

law basket_after_basis_eq:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for +gf: Bool
  for fs: Bool
  for ao: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for dir: M.DirectStatus
  for fl: M.InstrumentFlags
  for firds: M.FirdsAbsence
  for fx_c: Bool
  for +cs1: M.VenueList
  for +cs2: M.VenueList
  for h_cont: {M.any_venue_matches(op, Bool.not(gf), False{}, cs1) == M.any_venue_matches(op, Bool.not(gf), False{}, cs2) : Bool}
  for imm: Bool
  {M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, dir, M.Basket{cs1}, fl, firds, fx_c, imm) == M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, dir, M.Basket{cs2}, fl, firds, fx_c, imm) : M.Assessment}

def basket_after_basis_eq(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm):
  match pb flex:
    case M.OutOfScope{} M.Flexibility{fe, ff, fi}:
      {==}
    case M.LimbADirectVenue{} _:
      basket_resolve_eq(reg, M.LimbADirectVenue{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbAAdmissionRequested{} _:
      basket_resolve_eq(reg, M.LimbAAdmissionRequested{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbAOtcTotvMatch{} _:
      basket_resolve_eq(reg, M.LimbAOtcTotvMatch{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbBImmediateUnderlying{} _:
      basket_resolve_eq(reg, M.LimbBImmediateUnderlying{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbCIndex{} _:
      basket_resolve_eq(reg, M.LimbCIndex{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbCBasket{} _:
      basket_resolve_eq(reg, M.LimbCBasket{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.LimbDFractionalRight{} _:
      basket_resolve_eq(reg, M.LimbDFractionalRight{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)
    case M.ExcludedFxDerivative{} _:
      basket_resolve_eq(reg, M.ExcludedFxDerivative{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, dir, fl, firds, fx_c, cs1, cs2, h_cont, imm)

law basket_assess_eq:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for +gf: Bool
  for fs: Bool
  for ao: Bool
  for +op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +cs1: M.VenueList
  for +cs2: M.VenueList
  for firds: M.FirdsAbsence
  for h_strict: {M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs1) == M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2) : Bool}
  for h_cont: {M.any_venue_matches(op, Bool.not(gf), False{}, cs1) == M.any_venue_matches(op, Bool.not(gf), False{}, cs2) : Bool}
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}}, fl, dir, M.Basket{cs1}, firds}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}}, fl, dir, M.Basket{cs2}, firds}) : M.Assessment}

def basket_assess_eq(reg, td, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, fl, dir, cs1, cs2, firds, h_strict, h_cont):
  match fl dir:
    case M.InstrumentFlags{+fx, +cr, +a89, +rv, +rr} M.DirectStatus{+tr, +rq, +tv}:
      %Equal.sym(Bool, M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs1), M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2), h_strict) :
        {M.assess_after_basis(
          reg,
          M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv), False{}, False{}, _, M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})),
          M.strict_qualifies(M.is_mar14(reg), op, tr),
          M.strict_qualifies(M.is_mar14(reg), op, rq),
          M.strict_qualifies(M.is_mar14(reg), op, tv),
          False{},
          False{},
          _,
          M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
          flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, M.Basket{cs1}, M.InstrumentFlags{fx, cr, a89, rv, rr}, firds, Bool.and(fx, Bool.not(cr)), False{}
        ) == M.assess_after_basis(
          reg,
          M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv), False{}, False{}, M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})),
          M.strict_qualifies(M.is_mar14(reg), op, tr),
          M.strict_qualifies(M.is_mar14(reg), op, rq),
          M.strict_qualifies(M.is_mar14(reg), op, tv),
          False{},
          False{},
          M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2),
          M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
          flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, M.DirectStatus{tr, rq, tv}, M.Basket{cs2}, M.InstrumentFlags{fx, cr, a89, rv, rr}, firds, Bool.and(fx, Bool.not(cr)), False{}
        ) : M.Assessment}
      basket_after_basis_eq(
        reg,
        M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, tr), M.strict_qualifies(M.is_mar14(reg), op, rq), M.strict_qualifies(M.is_mar14(reg), op, tv), False{}, False{}, M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr})),
        M.strict_qualifies(M.is_mar14(reg), op, tr),
        M.strict_qualifies(M.is_mar14(reg), op, rq),
        M.strict_qualifies(M.is_mar14(reg), op, tv),
        False{},
        False{},
        M.any_venue_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs2),
        M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{fx, cr, a89, rv, rr}),
        flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb,
        M.DirectStatus{tr, rq, tv}, M.InstrumentFlags{fx, cr, a89, rv, rr}, firds, Bool.and(fx, Bool.not(cr)),
        cs1, cs2, h_cont, False{}
      )

law basket_rev_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for +r: M.Readings
  for fl: M.InstrumentFlags
  for dir: M.DirectStatus
  for +cs: M.VenueList
  for firds: M.FirdsAbsence
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.Basket{Laws.venue_list_reverse(cs)}, firds}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.Basket{cs}, firds}) : M.Assessment}

def basket_rev_in_reg(reg, td, flex, subj, same, r, fl, dir, cs, firds):
  match r:
    case M.Readings{+gf, fs, ao, +op, fp, zi, fxs, eo, eb}:
      basket_assess_eq(
        reg, td, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, fl, dir,
        Laws.venue_list_reverse(cs), cs, firds,
        any_venue_reverse(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs),
        any_venue_reverse(op, Bool.not(gf), False{}, cs)
      )

def Laws.basket_order_invariance(ctx, fl, dir, cs, firds):
  match ctx:
    case M.Context{td, flex, subj, same, r}:
      basket_rev_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, fl, dir, cs, firds)

def basket_flex_basis(pb: M.Basis, eu: Bool, fx: Bool, emir: Bool, imm: Bool) -> {Laws.assess_basis(M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, pb, eu, fx, emir, imm)) == pb : M.Basis}:
  match eu fx emir:
    case True{} _ _:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} _:
      {==}

def basket_uk_mar14_safe(ia: Bool, ao: Bool, +md: Bool, imm: Bool) -> {Laws.assess_basis(M.mar14_non_fx_pick(M.Mar14{}, M.LimbCBasket{}, M.first_true_basis(False{}, False{}, False{}, False{}, False{}, False{}, Bool.and(md, False{})), False{}, False{}, imm)) == M.LimbCBasket{} : M.Basis}:
  %Equal.sym(Bool, Bool.and(md, False{}), False{}, B.Bool.and_false_r(md)) :
    {Laws.assess_basis(M.mar14_non_fx_pick(M.Mar14{}, M.LimbCBasket{}, M.first_true_basis(False{}, False{}, False{}, False{}, False{}, False{}, _), False{}, False{}, imm)) == M.LimbCBasket{} : M.Basis}
  {==}

law basket_uk_done:
  for reg: M.Regime
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gf: Bool
  for fs: Bool
  for ao: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for cs: M.VenueList
  for firds: M.FirdsAbsence
  for md: Bool
  for imm: Bool
  {Laws.assess_basis(M.assess_after_basis(
  reg,
  M.LimbCBasket{},
  False{}, False{}, False{}, False{}, False{}, True{}, md,
  flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, firds, False{}, imm
)) == M.LimbCBasket{} : M.Basis}

def basket_uk_done(reg, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, crypto, art89, rv, rr, cs, firds, md, imm):
  match reg flex fs firds:
    case M.Mar14{} M.Flexibility{fe, ff, fi} True{} M.FirdsAbsence{ia, True{}}:
      basket_uk_mar14_safe(ia, ao, md, imm)
    case M.Mar14{} M.Flexibility{fe, ff, fi} True{} M.FirdsAbsence{ia, False{}}:
      {==}
    case M.Mar14{} M.Flexibility{fe, ff, fi} False{} M.FirdsAbsence{ia, True{}}:
      {==}
    case M.Mar14{} M.Flexibility{fe, ff, fi} False{} M.FirdsAbsence{ia, False{}}:
      {==}
    case M.UkMiFirStrict{} M.Flexibility{fe, ff, fi} _ _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, fi} _ _:
      basket_flex_basis(
        M.LimbCBasket{},
        Bool.and(fe, Bool.and(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, M.LimbCBasket{}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.InstrumentFlags{False{}, crypto, art89, rv, rr})), Bool.or(False{}, Bool.and(eo, True{})))),
        Bool.and(False{}, ff),
        Bool.and(subj, Bool.or(Bool.not(fxs), same)),
        imm
      )

law basket_uk_step:
  for +reg: M.Regime
  for +op: Bool
  for fs: Bool
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gf: Bool
  for ao: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for +crypto: Bool
  for +art89: Bool
  for +rv: M.Venues
  for +rr: M.Venues
  for cs: M.VenueList
  for firds: M.FirdsAbsence
  for h_empty: {M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()) == False{} : Bool}
  {Laws.assess_basis(M.assess_after_basis(
  reg,
  M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), False{}, False{}, Bool.or(True{}, M.any_strict_qualifies(M.is_mar14(reg), op, cs)), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{False{}, crypto, art89, rv, rr})),
  M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()),
  False{}, False{}, Bool.or(True{}, M.any_strict_qualifies(M.is_mar14(reg), op, cs)), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{False{}, crypto, art89, rv, rr}),
  flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, firds, False{},
  Bool.and(False{}, Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), Bool.or(M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues())))))
)) == M.LimbCBasket{} : M.Basis}

def basket_uk_step(reg, op, fs, flex, subj, same, gf, ao, fp, zi, fxs, eo, eb, crypto, art89, rv, rr, cs, firds, h_empty):
  %Equal.sym(Bool, M.strict_qualifies(M.is_mar14(reg), op, Laws.empty_venues()), False{}, h_empty) :
    {Laws.assess_basis(M.assess_after_basis(
      reg,
      M.first_true_basis(_, _, _, False{}, False{}, Bool.or(True{}, M.any_strict_qualifies(M.is_mar14(reg), op, cs)), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{False{}, crypto, art89, rv, rr})),
      _, _, _, False{}, False{}, Bool.or(True{}, M.any_strict_qualifies(M.is_mar14(reg), op, cs)), M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{False{}, crypto, art89, rv, rr}),
      flex, subj, same, M.Readings{gf, fs, ao, op, fp, zi, fxs, eo, eb}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, firds, False{},
      Bool.and(False{}, Bool.not(Bool.or(_, Bool.or(_, _))))
    )) == M.LimbCBasket{} : M.Basis}
  basket_uk_done(reg, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, crypto, art89, rv, rr, cs, firds, M.limb_d_strict(M.is_mar14(reg), op, M.InstrumentFlags{False{}, crypto, art89, rv, rr}), False{})

law basket_uk_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for art89: Bool
  for rv: M.Venues
  for rr: M.Venues
  for cs: M.VenueList
  for firds: M.FirdsAbsence
  {Laws.assess_basis(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, art89, rv, rr}, Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, firds})) == M.LimbCBasket{} : M.Basis}

def basket_uk_in_reg(reg, td, flex, subj, same, r, crypto, art89, rv, rr, cs, firds):
  match r:
    case M.Readings{gf, fs, ao, +op, fp, zi, fxs, eo, eb}:
      basket_uk_step(reg, op, fs, flex, subj, same, gf, ao, fp, zi, fxs, eo, eb, crypto, art89, rv, rr, cs, firds, empty_never_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg))))

def Laws.basket_prepend_uk_gives_limb_c(ctx, crypto, art89, rv, rr, cs, firds):
  match ctx:
    case M.Context{td, flex, subj, same, r}:
      basket_uk_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, crypto, art89, rv, rr, cs, firds)

def prepend_empty_matches(+os: Bool, +gib: Bool, +eu: Bool, cs: M.VenueList) -> {M.any_venue_matches(os, gib, eu, M.VCons{Laws.empty_venues(), cs}) == M.any_venue_matches(os, gib, eu, cs) : Bool}:
  %Equal.sym(Bool, M.venue_matches(os, gib, eu, Laws.empty_venues()), False{}, empty_never_matches(os, gib, eu)) :
    {Bool.or(_, M.any_venue_matches(os, gib, eu, cs)) == M.any_venue_matches(os, gib, eu, cs) : Bool}
  {==}

law basket_empty_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for +r: M.Readings
  for fl: M.InstrumentFlags
  for dir: M.DirectStatus
  for +cs: M.VenueList
  for firds: M.FirdsAbsence
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.Basket{M.VCons{Laws.empty_venues(), cs}}, firds}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, r}, fl, dir, M.Basket{cs}, firds}) : M.Assessment}

def basket_empty_in_reg(reg, td, flex, subj, same, r, fl, dir, cs, firds):
  match r:
    case M.Readings{+gf, fs, ao, +op, fp, zi, fxs, eo, eb}:
      basket_assess_eq(
        reg, td, flex, subj, same, gf, fs, ao, op, fp, zi, fxs, eo, eb, fl, dir,
        M.VCons{Laws.empty_venues(), cs}, cs, firds,
        prepend_empty_matches(M.strict_use_os(M.is_mar14(reg), op), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)), cs),
        prepend_empty_matches(op, Bool.not(gf), False{}, cs)
      )

def Laws.basket_prepend_empty_neutral(ctx, fl, dir, cs, firds):
  match ctx:
    case M.Context{td, flex, subj, same, r}:
      basket_empty_in_reg(M.determine_regime(td, flex), td, flex, subj, same, r, fl, dir, cs, firds)

# Laws 20-28
# ----------

law unconf_idx_split:
  for reg: M.Regime
  for f_idx: Bool
  for zero_idx: Bool
  for fx: Bool
  for crypto: Bool
  {M.out_of_scope_status(reg, f_idx, zero_idx, Bool.and(fx, Bool.not(crypto)), True{}, True{}) == Laws.expected_unconfirmed_status(reg, f_idx, Bool.and(fx, Bool.not(crypto))) : M.Status}

def unconf_idx_split(reg, f_idx, zero_idx, fx, crypto):
  match reg f_idx zero_idx fx crypto:
    case M.Mar14{} True{} True{} True{} False{}:
      {==}
    case M.Mar14{} True{} False{} True{} False{}:
      {==}
    case M.Mar14{} False{} True{} True{} False{}:
      {==}
    case M.Mar14{} False{} False{} True{} False{}:
      {==}
    case M.Mar14{} True{} True{} True{} True{}:
      {==}
    case M.Mar14{} True{} False{} True{} True{}:
      {==}
    case M.Mar14{} False{} True{} True{} True{}:
      {==}
    case M.Mar14{} False{} False{} True{} True{}:
      {==}
    case M.Mar14{} True{} True{} False{} _:
      {==}
    case M.Mar14{} True{} False{} False{} _:
      {==}
    case M.Mar14{} False{} True{} False{} _:
      {==}
    case M.Mar14{} False{} False{} False{} _:
      {==}
    case M.UkMiFirStrict{} True{} _ _ _:
      {==}
    case M.UkMiFirStrict{} False{} _ _ _:
      {==}
    case M.UkMiFirWithFlexibility{} True{} _ _ _:
      {==}
    case M.UkMiFirWithFlexibility{} False{} _ _ _:
      {==}

law unconf_idx_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for +os_pre28: Bool
  for frac_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for +fx: Bool
  for +crypto: Bool
  for cs: M.VenueList
  for hc: {Laws.all_venues_non_strict(M.is_mar14(reg), os_pre28, cs) == True{} : Bool}
  for firds: M.FirdsAbsence
  {Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(fx, crypto), Laws.empty_direct(), M.InstrumentIndex{cs, False{}}, firds})) == Laws.expected_unconfirmed_status(reg, f_idx, Bool.and(fx, Bool.not(crypto))) : M.Status}

def unconf_idx_in_reg(reg, td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fx, crypto, cs, hc, firds):
  %Equal.sym(Bool, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()), False{}, empty_never_matches(M.strict_use_os(M.is_mar14(reg), os_pre28), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)))) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(_, _, _, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, False{}),
      _, _, _, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, False{},
      M.Flexibility{f_eu, f_fx, f_idx}, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.InstrumentIndex{cs, False{}}, Laws.non_frac_flags(fx, crypto), firds,
      Bool.and(fx, Bool.not(crypto)), False{}
    )) == Laws.expected_unconfirmed_status(reg, f_idx, Bool.and(fx, Bool.not(crypto))) : M.Status}
  %Equal.sym(Bool, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, all_non_strict_zero(M.is_mar14(reg), os_pre28, cs, hc)) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(False{}, False{}, False{}, False{}, _, False{}, False{}),
      False{}, False{}, False{}, False{}, _, False{}, False{},
      M.Flexibility{f_eu, f_fx, f_idx}, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.InstrumentIndex{cs, False{}}, Laws.non_frac_flags(fx, crypto), firds,
      Bool.and(fx, Bool.not(crypto)), False{}
    )) == Laws.expected_unconfirmed_status(reg, f_idx, Bool.and(fx, Bool.not(crypto))) : M.Status}
  unconf_idx_split(reg, f_idx, zero_idx, fx, crypto)

def Laws.unconfirmed_index_invariants(td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fx, crypto, cs, hc, firds):
  unconf_idx_in_reg(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fx, crypto, cs, hc, firds)

def Laws.unconfirmed_index_witness():
  {==}

law conf_zero_basket_oos:
  for reg: M.Regime
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre28: Bool
  for frac_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for cs: M.VenueList
  for firds: M.FirdsAbsence
  {Laws.assess_status(M.assess_after_basis(reg, M.OutOfScope{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, flex, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}, Laws.empty_direct(), M.Basket{cs}, Laws.non_frac_flags(False{}, crypto), firds, False{}, False{})) == M.NotRequired{} : M.Status}

def conf_zero_basket_oos(reg, flex, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, firds):
  match reg flex zero_idx:
    case M.Mar14{} M.Flexibility{fe, ff, True{}} True{}:
      {==}
    case M.Mar14{} M.Flexibility{fe, ff, True{}} False{}:
      {==}
    case M.Mar14{} M.Flexibility{fe, ff, False{}} True{}:
      {==}
    case M.Mar14{} M.Flexibility{fe, ff, False{}} False{}:
      {==}
    case M.UkMiFirStrict{} M.Flexibility{fe, ff, True{}} _:
      {==}
    case M.UkMiFirStrict{} M.Flexibility{fe, ff, False{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, True{}} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.Flexibility{fe, ff, False{}} _:
      {==}

law conf_zero_basket_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for +os_pre28: Bool
  for frac_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for +cs: M.VenueList
  for hc: {Laws.all_venues_non_strict(M.is_mar14(reg), os_pre28, cs) == True{} : Bool}
  for firds: M.FirdsAbsence
  {Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.Basket{cs}, firds})) == M.NotRequired{} : M.Status}

def conf_zero_basket_in_reg(reg, td, flex, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds):
  %Equal.sym(Bool, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()), False{}, empty_never_matches(M.strict_use_os(M.is_mar14(reg), os_pre28), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)))) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(_, _, _, False{}, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}),
      _, _, _, False{}, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{},
      flex, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.Basket{cs}, Laws.non_frac_flags(False{}, crypto), firds,
      False{}, False{}
    )) == M.NotRequired{} : M.Status}
  %Equal.sym(Bool, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, all_non_strict_zero(M.is_mar14(reg), os_pre28, cs, hc)) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(False{}, False{}, False{}, False{}, False{}, _, False{}),
      False{}, False{}, False{}, False{}, False{}, _, False{},
      flex, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.Basket{cs}, Laws.non_frac_flags(False{}, crypto), firds,
      False{}, False{}
    )) == M.NotRequired{} : M.Status}
  conf_zero_basket_oos(reg, flex, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, firds)

def Laws.confirmed_zero_basket_not_required(td, flex, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds):
  conf_zero_basket_in_reg(M.determine_regime(td, flex), td, flex, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds)

law conf_zero_idx_split:
  for reg: M.Regime
  for f_idx: Bool
  for zero_idx: Bool
  {M.out_of_scope_status(reg, f_idx, zero_idx, False{}, True{}, False{}) == Laws.expected_confirmed_zero_index_status(reg, f_idx, zero_idx) : M.Status}

def conf_zero_idx_split(reg, f_idx, zero_idx):
  match reg f_idx zero_idx:
    case M.UkMiFirStrict{} True{} _:
      {==}
    case M.UkMiFirStrict{} False{} _:
      {==}
    case M.UkMiFirWithFlexibility{} True{} _:
      {==}
    case M.UkMiFirWithFlexibility{} False{} _:
      {==}
    case M.Mar14{} True{} True{}:
      {==}
    case M.Mar14{} True{} False{}:
      {==}
    case M.Mar14{} False{} True{}:
      {==}
    case M.Mar14{} False{} False{}:
      {==}

law conf_zero_idx_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for +f_eu: Bool
  for +f_fx: Bool
  for +f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for +os_pre28: Bool
  for frac_pre28: Bool
  for +zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for cs: M.VenueList
  for hc: {Laws.all_venues_non_strict(M.is_mar14(reg), os_pre28, cs) == True{} : Bool}
  for firds: M.FirdsAbsence
  {Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, M.Flexibility{f_eu, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{cs, True{}}, firds})) == Laws.expected_confirmed_zero_index_status(reg, f_idx, zero_idx) : M.Status}

def conf_zero_idx_in_reg(reg, td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds):
  %Equal.sym(Bool, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()), False{}, empty_never_matches(M.strict_use_os(M.is_mar14(reg), os_pre28), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)))) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(_, _, _, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, False{}),
      _, _, _, False{}, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, False{},
      M.Flexibility{f_eu, f_fx, f_idx}, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.InstrumentIndex{cs, True{}}, Laws.non_frac_flags(False{}, crypto), firds,
      False{}, False{}
    )) == Laws.expected_confirmed_zero_index_status(reg, f_idx, zero_idx) : M.Status}
  %Equal.sym(Bool, M.any_strict_qualifies(M.is_mar14(reg), os_pre28, cs), False{}, all_non_strict_zero(M.is_mar14(reg), os_pre28, cs, hc)) :
    {Laws.assess_status(M.assess_after_basis(
      reg,
      M.first_true_basis(False{}, False{}, False{}, False{}, _, False{}, False{}),
      False{}, False{}, False{}, False{}, _, False{}, False{},
      M.Flexibility{f_eu, f_fx, f_idx}, subj, same,
      M.Readings{gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk},
      Laws.empty_direct(), M.InstrumentIndex{cs, True{}}, Laws.non_frac_flags(False{}, crypto), firds,
      False{}, False{}
    )) == Laws.expected_confirmed_zero_index_status(reg, f_idx, zero_idx) : M.Status}
  conf_zero_idx_split(reg, f_idx, zero_idx)

def Laws.confirmed_zero_index_status(td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds):
  conf_zero_idx_in_reg(M.determine_regime(td, M.Flexibility{f_eu, f_fx, f_idx}), td, f_eu, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, cs, hc, firds)

def Laws.confirmed_zero_index_vs_basket_witness():
  {==}

law frac_limb_d_done:
  for reg: M.Regime
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for inst_abs: Bool
  {Bool.and(Laws.frac_strict_check(M.is_mar14(reg), Laws.assess_status(M.assess_after_basis(reg, M.LimbDFractionalRight{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, False{}, zero_idx, fx_same, eu_otc, eu_blk}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, M.FirdsAbsence{inst_abs, False{}}, False{}, False{}))), Laws.status_is_required(Laws.assess_status(M.assess_after_basis(reg, M.LimbDFractionalRight{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, True{}, zero_idx, fx_same, eu_otc, eu_blk}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, M.FirdsAbsence{inst_abs, False{}}, False{}, False{})))) == True{} : Bool}

def frac_limb_d_done(reg, subj, same, gib_f, firds_safe, adm_opt, os_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, inst_abs):
  match reg firds_safe:
    case M.Mar14{} True{}:
      {==}
    case M.Mar14{} False{}:
      {==}
    case M.UkMiFirStrict{} _:
      {==}
    case M.UkMiFirWithFlexibility{} _:
      {==}

law frac_limb_d_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for +os_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for inst_abs: Bool
  {Bool.and(Laws.frac_strict_check(M.is_mar14(reg), Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, False{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(reg, M.Case{M.Context{td, Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, True{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}})))) == True{} : Bool}

def frac_limb_d_in_reg(reg, td, subj, same, gib_f, firds_safe, adm_opt, os_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, inst_abs):
  %Equal.sym(Bool, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()), False{}, empty_never_matches(M.strict_use_os(M.is_mar14(reg), os_pre28), M.strict_use_gib(M.is_mar14(reg)), M.strict_use_eu(M.is_mar14(reg)))) :
    {Bool.and(
      Laws.frac_strict_check(M.is_mar14(reg), Laws.assess_status(M.assess_after_basis(
        reg,
        M.first_true_basis(_, _, _, False{}, False{}, False{}, Bool.or(True{}, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()))),
        _, _, _, False{}, False{}, False{}, Bool.or(True{}, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues())),
        Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, False{}, zero_idx, fx_same, eu_otc, eu_blk},
        Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()},
        M.FirdsAbsence{inst_abs, False{}}, False{}, False{}
      ))),
      Laws.status_is_required(Laws.assess_status(M.assess_after_basis(
        reg,
        M.first_true_basis(_, _, _, False{}, False{}, False{}, Bool.or(True{}, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues()))),
        _, _, _, False{}, False{}, False{}, Bool.or(True{}, M.strict_qualifies(M.is_mar14(reg), os_pre28, Laws.empty_venues())),
        Laws.no_flex(), subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre28, True{}, zero_idx, fx_same, eu_otc, eu_blk},
        Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()},
        M.FirdsAbsence{inst_abs, False{}}, False{}, False{}
      )))
    ) == True{} : Bool}
  frac_limb_d_done(reg, subj, same, gib_f, firds_safe, adm_opt, os_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, inst_abs)

def Laws.fractional_limb_d_pre_and_post_2028(td, subj, same, gib_f, firds_safe, adm_opt, os_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, inst_abs):
  frac_limb_d_in_reg(M.determine_regime(td, Laws.no_flex()), td, subj, same, gib_f, firds_safe, adm_opt, os_pre28, zero_idx, fx_same, eu_otc, eu_blk, crypto, inst_abs)

def Laws.firds_t7_limb_b_unaffected_by_instrument_absent(td, h, flex, subj, same, r, crypto, deeper):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))) == True{} : Bool}
  %Equal.sym(
    M.Assessment,
    M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}),
    M.Assessment{M.Mar14{}, M.Required{}, M.LimbBImmediateUnderlying{}, True{}, False{}},
    limb_b_in_reg(M.Mar14{}, td, flex, subj, same, r, crypto, False{}, Laws.empty_venues(), Laws.empty_venues(), deeper, True{})
  ) :
    {Laws.status_is_required(Laws.assess_status(_)) == True{} : Bool}
  {==}

law firds_mar14_fs_false_eq:
  for pb: M.Basis
  for +m_a_dir: Bool
  for +m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for ao: Bool
  for ia1: Bool
  for ra1: Bool
  for ia2: Bool
  for ra2: Bool
  for fx_c: Bool
  for imm_only: Bool
  for unconf_idx: Bool
  for eq_adm: {Bool.and(ao, ia1) == Bool.and(ao, ia2) : Bool}
  for eq_req_inv: {Bool.not(Bool.and(ao, ia1)) == Bool.not(Bool.and(ao, ia2)) : Bool}
  {M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, False{}, ao, M.FirdsAbsence{ia1, ra1}, fx_c, imm_only, unconf_idx) == M.resolve_mar14_in_scope(M.Mar14{}, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, False{}, ao, M.FirdsAbsence{ia2, ra2}, fx_c, imm_only, unconf_idx) : M.Assessment}

def firds_mar14_fs_false_eq(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, ao, ia1, ra1, ia2, ra2, fx_c, imm_only, unconf_idx, eq_adm, eq_req_inv):
  match fx_c:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Bool.and(ao, ia1), Bool.and(ao, ia2), eq_adm) :
        {M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(Bool.and(m_a_dir, True{}), Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia1))), m_a_totv, Bool.and(m_b, True{}), Bool.and(m_c_idx, True{}), Bool.and(m_c_bsk, True{}), Bool.and(m_d, True{})), unconf_idx, Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), _), imm_only) == M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(Bool.and(m_a_dir, True{}), Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia2))), m_a_totv, Bool.and(m_b, True{}), Bool.and(m_c_idx, True{}), Bool.and(m_c_bsk, True{}), Bool.and(m_d, True{})), unconf_idx, Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia2)), imm_only) : M.Assessment}
      %Equal.sym(Bool, Bool.not(Bool.and(ao, ia1)), Bool.not(Bool.and(ao, ia2)), eq_req_inv) :
        {M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(Bool.and(m_a_dir, True{}), Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), _), m_a_totv, Bool.and(m_b, True{}), Bool.and(m_c_idx, True{}), Bool.and(m_c_bsk, True{}), Bool.and(m_d, True{})), unconf_idx, Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia2)), imm_only) == M.mar14_non_fx_pick(M.Mar14{}, pb, M.first_true_basis(Bool.and(m_a_dir, True{}), Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.not(Bool.and(ao, ia2))), m_a_totv, Bool.and(m_b, True{}), Bool.and(m_c_idx, True{}), Bool.and(m_c_bsk, True{}), Bool.and(m_d, True{})), unconf_idx, Bool.and(Bool.and(m_a_req, Bool.not(m_a_dir)), Bool.and(ao, ia2)), imm_only) : M.Assessment}
      {==}

law firds_resolve_fs_false_eq:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gf: Bool
  for ao: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for ia1: Bool
  for ra1: Bool
  for ia2: Bool
  for ra2: Bool
  for fx_c: Bool
  for imm_only: Bool
  for eq_adm: {Bool.and(ao, ia1) == Bool.and(ao, ia2) : Bool}
  for eq_req_inv: {Bool.not(Bool.and(ao, ia1)) == Bool.not(Bool.and(ao, ia2)) : Bool}
  {M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}, dir, u, fl, M.FirdsAbsence{ia1, ra1}, fx_c, imm_only) == M.resolve_in_scope(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}, dir, u, fl, M.FirdsAbsence{ia2, ra2}, fx_c, imm_only) : M.Assessment}

def firds_resolve_fs_false_eq(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv):
  match reg pb flex fp:
    case M.Mar14{} _ _ _:
      firds_mar14_fs_false_eq(pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, ao, ia1, ra1, ia2, ra2, fx_c, imm_only, M.underlying_index_unconfirmed(u), eq_adm, eq_req_inv)
    case M.UkMiFirStrict{} M.LimbDFractionalRight{} _ False{}:
      {==}
    case M.UkMiFirStrict{} M.LimbDFractionalRight{} _ True{}:
      {==}
    case M.UkMiFirStrict{} M.LimbADirectVenue{} _ _:
      {==}
    case M.UkMiFirStrict{} M.LimbAAdmissionRequested{} _ _:
      {==}
    case M.UkMiFirStrict{} M.LimbAOtcTotvMatch{} _ _:
      {==}
    case M.UkMiFirStrict{} M.LimbBImmediateUnderlying{} _ _:
      {==}
    case M.UkMiFirStrict{} M.LimbCIndex{} _ _:
      {==}
    case M.UkMiFirStrict{} M.LimbCBasket{} _ _:
      {==}
    case M.UkMiFirStrict{} M.ExcludedFxDerivative{} _ _:
      {==}
    case M.UkMiFirStrict{} M.OutOfScope{} _ _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbDFractionalRight{} M.Flexibility{fe, ff, fi} False{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbDFractionalRight{} M.Flexibility{fe, ff, fi} True{}:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbADirectVenue{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbAAdmissionRequested{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbAOtcTotvMatch{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbBImmediateUnderlying{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbCIndex{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.LimbCBasket{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.ExcludedFxDerivative{} M.Flexibility{fe, ff, fi} _:
      {==}
    case M.UkMiFirWithFlexibility{} M.OutOfScope{} M.Flexibility{fe, ff, fi} _:
      {==}

law firds_after_basis_fs_false_eq:
  for reg: M.Regime
  for pb: M.Basis
  for m_a_dir: Bool
  for m_a_req: Bool
  for m_a_totv: Bool
  for m_b: Bool
  for m_c_idx: Bool
  for m_c_bsk: Bool
  for m_d: Bool
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gf: Bool
  for ao: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for dir: M.DirectStatus
  for u: M.Underlying
  for fl: M.InstrumentFlags
  for ia1: Bool
  for ra1: Bool
  for ia2: Bool
  for ra2: Bool
  for fx_c: Bool
  for imm_only: Bool
  for eq_adm: {Bool.and(ao, ia1) == Bool.and(ao, ia2) : Bool}
  for eq_req_inv: {Bool.not(Bool.and(ao, ia1)) == Bool.not(Bool.and(ao, ia2)) : Bool}
  {M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}, dir, u, fl, M.FirdsAbsence{ia1, ra1}, fx_c, imm_only) == M.assess_after_basis(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, M.Readings{gf, False{}, ao, op, fp, zi, fxs, eo, eb}, dir, u, fl, M.FirdsAbsence{ia2, ra2}, fx_c, imm_only) : M.Assessment}

def firds_after_basis_fs_false_eq(reg, pb, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv):
  match pb flex:
    case M.OutOfScope{} M.Flexibility{fe, ff, fi}:
      {==}
    case M.LimbADirectVenue{} _:
      firds_resolve_fs_false_eq(reg, M.LimbADirectVenue{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbAAdmissionRequested{} _:
      firds_resolve_fs_false_eq(reg, M.LimbAAdmissionRequested{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbAOtcTotvMatch{} _:
      firds_resolve_fs_false_eq(reg, M.LimbAOtcTotvMatch{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbBImmediateUnderlying{} _:
      firds_resolve_fs_false_eq(reg, M.LimbBImmediateUnderlying{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbCIndex{} _:
      firds_resolve_fs_false_eq(reg, M.LimbCIndex{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbCBasket{} _:
      firds_resolve_fs_false_eq(reg, M.LimbCBasket{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.LimbDFractionalRight{} _:
      firds_resolve_fs_false_eq(reg, M.LimbDFractionalRight{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)
    case M.ExcludedFxDerivative{} _:
      firds_resolve_fs_false_eq(reg, M.ExcludedFxDerivative{}, m_a_dir, m_a_req, m_a_totv, m_b, m_c_idx, m_c_bsk, m_d, flex, subj, same, gf, ao, op, fp, zi, fxs, eo, eb, dir, u, fl, ia1, ra1, ia2, ra2, fx_c, imm_only, eq_adm, eq_req_inv)

law ref_irrel_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for +os_pre28: Bool
  for frac_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +inst_abs: Bool
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{inst_abs, True{}}}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{inst_abs, False{}}}) : M.Assessment}

def ref_irrel_in_reg(reg, td, flex, subj, same, gib_f, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, inst_abs):
  match fl dir:
    case M.InstrumentFlags{fx, cr, a89, rv, rr} M.DirectStatus{+tr, +rq, +tv}:
      firds_after_basis_fs_false_eq(
        reg,
        M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv), M.limb_b_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_idx_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_bsk_strict(M.is_mar14(reg), os_pre28, u), M.limb_d_strict(M.is_mar14(reg), os_pre28, M.InstrumentFlags{fx, cr, a89, rv, rr})),
        M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv),
        M.limb_b_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_idx_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_bsk_strict(M.is_mar14(reg), os_pre28, u),
        M.limb_d_strict(M.is_mar14(reg), os_pre28, M.InstrumentFlags{fx, cr, a89, rv, rr}),
        flex, subj, same, gib_f, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk,
        M.DirectStatus{tr, rq, tv}, u, M.InstrumentFlags{fx, cr, a89, rv, rr},
        inst_abs, True{}, inst_abs, False{}, Bool.and(fx, Bool.not(cr)),
        Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv))))),
        {==}, {==}
      )

def Laws.firds_t7_off_ref_flag_irrelevant(td, flex, subj, same, gib_f, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, inst_abs):
  ref_irrel_in_reg(M.determine_regime(td, flex), td, flex, subj, same, gib_f, adm_opt, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, inst_abs)

law inst_irrel_in_reg:
  for +reg: M.Regime
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for +os_pre28: Bool
  for frac_pre28: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for +fl: M.InstrumentFlags
  for +dir: M.DirectStatus
  for +u: M.Underlying
  for +ref_abs: Bool
  {M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, False{}, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{True{}, ref_abs}}) == M.assess_in_regime(reg, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, False{}, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk}}, fl, dir, u, M.FirdsAbsence{False{}, ref_abs}}) : M.Assessment}

def inst_irrel_in_reg(reg, td, flex, subj, same, gib_f, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, ref_abs):
  match fl dir:
    case M.InstrumentFlags{fx, cr, a89, rv, rr} M.DirectStatus{+tr, +rq, +tv}:
      firds_after_basis_fs_false_eq(
        reg,
        M.first_true_basis(M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv), M.limb_b_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_idx_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_bsk_strict(M.is_mar14(reg), os_pre28, u), M.limb_d_strict(M.is_mar14(reg), os_pre28, M.InstrumentFlags{fx, cr, a89, rv, rr})),
        M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv),
        M.limb_b_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_idx_strict(M.is_mar14(reg), os_pre28, u), M.limb_c_bsk_strict(M.is_mar14(reg), os_pre28, u),
        M.limb_d_strict(M.is_mar14(reg), os_pre28, M.InstrumentFlags{fx, cr, a89, rv, rr}),
        flex, subj, same, gib_f, False{}, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk,
        M.DirectStatus{tr, rq, tv}, u, M.InstrumentFlags{fx, cr, a89, rv, rr},
        True{}, ref_abs, False{}, ref_abs, Bool.and(fx, Bool.not(cr)),
        Bool.and(M.underlying_single_chain(u), Bool.not(Bool.or(M.strict_qualifies(M.is_mar14(reg), os_pre28, tr), Bool.or(M.strict_qualifies(M.is_mar14(reg), os_pre28, rq), M.strict_qualifies(M.is_mar14(reg), os_pre28, tv))))),
        {==}, {==}
      )

def Laws.firds_t7_and_adm_opt_off_inst_flag_irrelevant(td, flex, subj, same, gib_f, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, ref_abs):
  inst_irrel_in_reg(M.determine_regime(td, flex), td, flex, subj, same, gib_f, os_pre28, frac_pre28, zero_idx, fx_same, eu_otc, eu_blk, fl, dir, u, ref_abs)

law mar14_multi_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for deeper: M.VenueList
  for ref_abs: Bool
  {Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))), Bool.and(Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))), Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))))) == True{} : Bool}

def mar14_multi_body(td, flex, subj, same, r, crypto, deeper, ref_abs):
  match flex r ref_abs:
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, True{}, op, fp, zi, fxs, eo, eb} _:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, False{}, op, fp, zi, fxs, eo, eb} _:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, True{}, op, fp, zi, fxs, eo, eb} _:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, False{}, op, fp, zi, fxs, eo, eb} _:
      {==}

def Laws.mar14_multi_limb_strongest_status(td, h, flex, subj, same, r, crypto, deeper, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
      Bool.and(
        Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
        Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
      )
    ) == True{} : Bool}
  mar14_multi_body(td, flex, subj, same, r, crypto, deeper, ref_abs)

def Laws.mar14_multi_limb_witness():
  {==}

def Laws.reading_3_gibraltar_flex_witness():
  {==}

def Laws.reading_7_overseas_mtf_pre2028_witness():
  {==}

def Laws.reading_13_multi_limb_switch_witness():
  {==}

law limb_d_ref_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for inst_abs: Bool
  {M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.Mar14{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

def limb_d_ref_body(td, flex, subj, same, r, crypto, inst_abs):
  match flex r inst_abs:
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, True{}, op, fp, zi, fxs, eo, eb} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, True{}, op, fp, zi, fxs, eo, eb} False{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, False{}, op, fp, zi, fxs, eo, eb} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, True{}, False{}, op, fp, zi, fxs, eo, eb} False{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, True{}, op, fp, zi, fxs, eo, eb} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, True{}, op, fp, zi, fxs, eo, eb} False{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, False{}, op, fp, zi, fxs, eo, eb} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} M.Readings{gf, False{}, False{}, op, fp, zi, fxs, eo, eb} False{}:
      {==}

def Laws.firds_t7_limb_d_uses_ref_flag(td, h, flex, subj, same, r, crypto, inst_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, r}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, False{}}}) == M.Assessment{M.Mar14{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}
  limb_d_ref_body(td, flex, subj, same, r, crypto, inst_abs)

def Laws.firds_t7_limb_d_witness():
  {==}

law firds_safe_harbour_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for ref_abs: Bool
  {M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}) == M.Assessment{M.Mar14{}, M.OptionalUnderFirdsSafeHarbour{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}

def firds_safe_harbour_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, ref_abs):
  match flex adm_opt ref_abs:
    case M.Flexibility{fe, ff, fi} True{} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} True{} False{}:
      {==}
    case M.Flexibility{fe, ff, fi} False{} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} False{} False{}:
      {==}

def Laws.firds_t7_safe_harbour_positive(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}) == M.Assessment{M.Mar14{}, M.OptionalUnderFirdsSafeHarbour{}, M.LimbADirectVenue{}, False{}, False{}} : M.Assessment}
  firds_safe_harbour_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, ref_abs)

def Laws.unconfirmed_index_blocks_eu_relief_default():
  {==}

def Laws.cont_qualifies_respects_reading_7():
  {==}

# Laws 32-37 (Astra 6.3 audit additions)
# --------------------------------------

law eu_adm_req_flex_body:
  for td: D.Date
  for f_fx: Bool
  for f_idx: Bool
  for subj: Bool
  for same: Bool
  for r: M.Readings
  for crypto: Bool
  for firds: M.FirdsAbsence
  {M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}

law eu_adm_req_flex_done:
  for subj: Bool
  for same: Bool
  for gf: Bool
  for op: Bool
  for fp: Bool
  for fxs: Bool
  for +eo: Bool
  for eb: Bool
  for crypto: Bool
  {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbAAdmissionRequested{}, Bool.and(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, False{}, Laws.empty_venues(), Laws.empty_venues()})), Bool.and(eo, False{})), False{}, Bool.and(subj, Bool.or(Bool.not(fxs), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}

def eu_adm_req_flex_done(subj, same, gf, op, fp, fxs, eo, eb, crypto):
  %Equal.sym(Bool, Bool.and(eo, False{}), False{}, B.Bool.and_false_r(eo)) :
    {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbAAdmissionRequested{}, Bool.and(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, False{}, Laws.empty_venues(), Laws.empty_venues()})), _), False{}, Bool.and(subj, Bool.or(Bool.not(fxs), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}
  %Equal.sym(Bool, Bool.and(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, False{}, Laws.empty_venues(), Laws.empty_venues()})), False{}), False{}, B.Bool.and_false_r(Bool.not(M.has_continuing_nexus(eb, gf, op, fp, M.LimbAAdmissionRequested{}, M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, False{}, Laws.empty_venues(), Laws.empty_venues()})))) :
    {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbAAdmissionRequested{}, _, False{}, Bool.and(subj, Bool.or(Bool.not(fxs), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}
  {==}

def eu_adm_req_flex_body(td, f_fx, f_idx, subj, same, r, crypto, firds):
  match r:
    case M.Readings{gf, fs, ao, True{}, fp, zi, fxs, eo, eb}:
      eu_adm_req_flex_done(subj, same, gf, True{}, fp, fxs, eo, eb, crypto)
    case M.Readings{gf, fs, ao, False{}, fp, zi, fxs, eo, eb}:
      eu_adm_req_flex_done(subj, same, gf, False{}, fp, fxs, eo, eb, crypto)

def Laws.eu_admission_requested_not_relieved(td, h1, h2, f_fx, f_idx, subj, same, r, crypto, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{True{}, f_fx, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, True{}, f_fx, f_idx, {==})) :
    {M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, r}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.eu_venues(), Laws.empty_venues()}, M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbAAdmissionRequested{}, False{}, False{}} : M.Assessment}
  eu_adm_req_flex_body(td, f_fx, f_idx, subj, same, r, crypto, firds)

law unconf_opt_mar14_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for ref_abs: Bool
  {Bool.and(
    Laws.status_is_ind_conf_vol(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}}))),
    Laws.status_is_ind_conf_vol(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

def unconf_opt_mar14_body(td, flex, subj, same, gib_f, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.mar14_unconfirmed_index_dominates_optional_limbs(td, h, flex, subj, same, gib_f, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_ind_conf_vol(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}}))),
      Laws.status_is_ind_conf_vol(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, True{}, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.InstrumentIndex{M.VNil{}, False{}}, M.FirdsAbsence{True{}, ref_abs}})))
    ) == True{} : Bool}
  unconf_opt_mar14_body(td, flex, subj, same, gib_f, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs)

law adm_hist_mar14_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for os_pre: Bool
  for frac_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for ref_abs: Bool
  {Bool.and(
    Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))),
    Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

def adm_hist_mar14_body(td, flex, subj, same, gib_f, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  match flex adm_opt:
    case M.Flexibility{fe, ff, fi} True{}:
      {==}
    case M.Flexibility{fe, ff, fi} False{}:
      {==}

def Laws.mar14_admitted_instrument_ignores_historical_admission_request(td, h, flex, subj, same, gib_f, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.uk_venues(), Laws.empty_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
    ) == True{} : Bool}
  adm_hist_mar14_body(td, flex, subj, same, gib_f, adm_opt, os_pre, frac_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, ref_abs)

law eu_otc_frac_flex_body:
  for td: D.Date
  for f_fx: Bool
  for f_idx: Bool
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for firds_safe: Bool
  for adm_opt: Bool
  for os_pre: Bool
  for zero_idx: Bool
  for fx_same: Bool
  for eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  for firds: M.FirdsAbsence
  {M.assess_in_regime(M.UkMiFirWithFlexibility{}, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, True{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

law eu_otc_frac_flex_done:
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for os_pre: Bool
  for fx_same: Bool
  for +eu_otc: Bool
  for eu_blk: Bool
  for crypto: Bool
  {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbDFractionalRight{}, Bool.and(Bool.not(M.has_continuing_nexus(eu_blk, gib_f, os_pre, True{}, M.LimbDFractionalRight{}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()})), Bool.and(eu_otc, False{})), False{}, Bool.and(subj, Bool.or(Bool.not(fx_same), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}

def eu_otc_frac_flex_done(subj, same, gib_f, os_pre, fx_same, eu_otc, eu_blk, crypto):
  %Equal.sym(Bool, Bool.and(eu_otc, False{}), False{}, B.Bool.and_false_r(eu_otc)) :
    {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbDFractionalRight{}, Bool.and(Bool.not(M.has_continuing_nexus(eu_blk, gib_f, os_pre, True{}, M.LimbDFractionalRight{}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()})), _), False{}, Bool.and(subj, Bool.or(Bool.not(fx_same), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}
  %Equal.sym(Bool, Bool.and(Bool.not(M.has_continuing_nexus(eu_blk, gib_f, os_pre, True{}, M.LimbDFractionalRight{}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()})), False{}), False{}, B.Bool.and_false_r(Bool.not(M.has_continuing_nexus(eu_blk, gib_f, os_pre, True{}, M.LimbDFractionalRight{}, Laws.empty_direct(), M.NoUnderlying{}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()})))) :
    {M.pick_flex_in_scope(M.UkMiFirWithFlexibility{}, M.LimbDFractionalRight{}, _, False{}, Bool.and(subj, Bool.or(Bool.not(fx_same), same)), False{}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}
  {==}

def eu_otc_frac_flex_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, firds):
  match os_pre:
    case True{}:
      eu_otc_frac_flex_done(subj, same, gib_f, True{}, fx_same, eu_otc, eu_blk, crypto)
    case False{}:
      eu_otc_frac_flex_done(subj, same, gib_f, False{}, fx_same, eu_otc, eu_blk, crypto)

def Laws.eu_otc_relief_excludes_limb_d_fractional(td, h1, h2, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, firds):
  %Equal.sym(M.Regime, M.determine_regime(td, M.Flexibility{True{}, f_fx, f_idx}), M.UkMiFirWithFlexibility{}, determine_regime_in_flex(td, h1, h2, True{}, f_fx, f_idx, {==})) :
    {M.assess_in_regime(_, M.Case{M.Context{td, M.Flexibility{True{}, f_fx, f_idx}, subj, same, M.Readings{gib_f, firds_safe, adm_opt, os_pre, True{}, zero_idx, fx_same, eu_otc, eu_blk}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.eu_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, firds}) == M.Assessment{M.UkMiFirWithFlexibility{}, M.Required{}, M.LimbDFractionalRight{}, False{}, False{}} : M.Assessment}
  eu_otc_frac_flex_body(td, f_fx, f_idx, subj, same, gib_f, firds_safe, adm_opt, os_pre, zero_idx, fx_same, eu_otc, eu_blk, crypto, firds)

law firds_limb_b_sh_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for deeper: M.VenueList
  for inst_abs: Bool
  {Bool.and(
    Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}}))),
    Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

def firds_limb_b_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, deeper, inst_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.firds_t7_limb_b_safe_harbour(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, deeper, inst_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{inst_abs, True{}}})))
    ) == True{} : Bool}
  firds_limb_b_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, deeper, inst_abs)

law firds_limb_c_idx_sh_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for cs: M.VenueList
  for inst_abs: Bool
  {Bool.and(
    Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}}))),
    Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

def firds_limb_c_idx_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.firds_t7_limb_c_index_safe_harbour(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.InstrumentIndex{M.VCons{Laws.uk_venues(), cs}, True{}}, M.FirdsAbsence{inst_abs, True{}}})))
    ) == True{} : Bool}
  firds_limb_c_idx_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs)

law firds_limb_c_bsk_sh_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for cs: M.VenueList
  for inst_abs: Bool
  {Bool.and(
    Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}}))),
    Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

def firds_limb_c_bsk_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.firds_t7_limb_c_basket_safe_harbour(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), Laws.empty_direct(), M.Basket{M.VCons{Laws.uk_venues(), cs}}, M.FirdsAbsence{inst_abs, True{}}})))
    ) == True{} : Bool}
  firds_limb_c_bsk_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, cs, inst_abs)

law firds_limb_d_sh_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for crypto: Bool
  for inst_abs: Bool
  {Bool.and(
    Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}}))),
    Laws.status_is_required(Laws.assess_status(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}})))
  ) == True{} : Bool}

def firds_limb_d_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, inst_abs):
  match flex:
    case M.Flexibility{fe, ff, fi}:
      {==}

def Laws.firds_t7_limb_d_safe_harbour(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, inst_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.status_is_optional_firds(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}}))),
      Laws.status_is_required(Laws.assess_status(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, False{}, adm_opt, op, fp, zi, fxs, eo, eb}}, M.InstrumentFlags{False{}, crypto, True{}, Laws.uk_venues(), Laws.empty_venues()}, Laws.empty_direct(), M.NoUnderlying{}, M.FirdsAbsence{inst_abs, True{}}})))
    ) == True{} : Bool}
  firds_limb_d_sh_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, crypto, inst_abs)

law mar14_multi_basis_body:
  for td: D.Date
  for flex: M.Flexibility
  for subj: Bool
  for same: Bool
  for gib_f: Bool
  for adm_opt: Bool
  for op: Bool
  for fp: Bool
  for zi: Bool
  for fxs: Bool
  for eo: Bool
  for eb: Bool
  for firds_safe: Bool
  for crypto: Bool
  for deeper: M.VenueList
  for ref_abs: Bool
  {Bool.and(
    Laws.basis_is_limb_b(Laws.assess_basis(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
    Laws.basis_is_totv(Laws.assess_basis(M.assess_in_regime(M.Mar14{}, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
  ) == True{} : Bool}

def mar14_multi_basis_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, firds_safe, crypto, deeper, ref_abs):
  match flex firds_safe ref_abs:
    case M.Flexibility{fe, ff, fi} True{} _:
      {==}
    case M.Flexibility{fe, ff, fi} False{} _:
      {==}

def Laws.mar14_multi_limb_strongest_basis(td, h, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, firds_safe, crypto, deeper, ref_abs):
  %Equal.sym(M.Regime, M.determine_regime(td, flex), M.Mar14{}, determine_regime_mar14(td, h, flex)) :
    {Bool.and(
      Laws.basis_is_limb_b(Laws.assess_basis(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, True{}, adm_opt, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.uk_venues(), Laws.empty_venues(), Laws.empty_venues()}, M.SingleChain{Laws.uk_venues(), deeper}, M.FirdsAbsence{True{}, False{}}}))),
      Laws.basis_is_totv(Laws.assess_basis(M.assess_in_regime(_, M.Case{M.Context{td, flex, subj, same, M.Readings{gib_f, firds_safe, True{}, op, fp, zi, fxs, eo, eb}}, Laws.non_frac_flags(False{}, crypto), M.DirectStatus{Laws.empty_venues(), Laws.uk_venues(), Laws.uk_venues()}, M.NoUnderlying{}, M.FirdsAbsence{True{}, ref_abs}})))
    ) == True{} : Bool}
  mar14_multi_basis_body(td, flex, subj, same, gib_f, adm_opt, op, fp, zi, fxs, eo, eb, firds_safe, crypto, deeper, ref_abs)

def Laws.limb_c_index_second_position_positive():
  {==}

def Laws.default_readings_values():
  {==}
