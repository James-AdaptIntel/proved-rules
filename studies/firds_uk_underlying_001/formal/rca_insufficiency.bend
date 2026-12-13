# Standalone Bend 2 proof of the Single-Field Upcoming RCA Insufficiency Theorem.
#
# Grounded in two active XEUR single-instrument equity options from the 2026-12-12
# FCA FIRDS snapshot (Gate 2 verified):
#   - inst_a = DE000F1P2C22 ("GNS SI 20261218 PS AM C 1400 0"):
#       RlvntCmptntAuthrty = DE, traded on XEUR (EU RMKT), immediate underlying
#       GB0002374006 (Diageo plc, active-on-snapshot observations on XLON + 27 UK MTF segment MICs).
#   - inst_b = DE000C6JPUT0 ("CEC SI 20261218 PS AM C 2.40 0"):
#       RlvntCmptntAuthrty = DE, traded on XEUR (EU RMKT), immediate underlying
#       DE000A40ZVV0 (Ceconomy AG tendered-shares line "CECONOMY AG z.Verkauf eing. Inhaber-Aktien", distinct from ordinary share DE0007257503; active only on XEMA [DE] and TWEM [NL], 0 UK venues).
#
# Under relationship-aware FCA MAR 14 scope (commencing 2028-04-03), inst_a is
# InScope (Limb (b) immediate underlying on qualifying UK venues) whereas inst_b
# is OutOfScope, even though both share RlvntCmptntAuthrty = DE. Therefore no
# deterministic function f : Rca -> Scope can classify both instruments accurately.

import Base

# Abstract domain
# ---------------

type Rca is Data:
  GB{}
  DE{}
  NL{}
  FR{}
  IT{}
  SE{}
  OtherRca{}

type Venues is Data:
  Venues{
    uk_trading_venue: Bool,
    uk_overseas_mtf_otf: Bool,
    gibraltar_trading_venue: Bool,
    eu_trading_venue: Bool
  }

type Scope is Data:
  InScope{}
  OutOfScope{}

type Instrument is Data:
  Instrument{
    upcoming_rca: Rca,
    direct_venues: Venues,
    immediate_underlying: Venues
  }

def rca(inst: Instrument) -> Rca:
  match inst:
    case Instrument{r, _, _}:
      r

# FCA 2026/52 Glossary "qualifying trading venue": UK trading venue or overseas-firm
# MTF/OTF operated from a UK establishment (MAR 14 regime, 2028-04-03 onward).
def mar14_qualifies(v: Venues) -> Bool:
  match v:
    case Venues{uk, os, _, _}:
      Bool.or(uk, os)

def bool_to_scope(b: Bool) -> Scope:
  match b:
    case True{}:
      InScope{}
    case False{}:
      OutOfScope{}

def scope(inst: Instrument) -> Scope:
  match inst:
    case Instrument{_, dir, imm}:
      bool_to_scope(Bool.or(mar14_qualifies(dir), mar14_qualifies(imm)))

# Verified Gate 2 counterexample pair (FCA FIRDS 2026-12-12)
# ----------------------------------------------------------

# DE000F1P2C22 (Diageo option on XEUR, RCA = DE, underlying GB0002374006 on XLON + UK MTFs)
def inst_a() -> Instrument:
  Instrument{
    DE{},
    Venues{False{}, False{}, False{}, True{}},
    Venues{True{}, False{}, False{}, True{}}
  }

# DE000C6JPUT0 (Ceconomy option on XEUR, RCA = DE, underlying tendered-shares line DE000A40ZVV0 on XEMA/TWEM only)
def inst_b() -> Instrument:
  Instrument{
    DE{},
    Venues{False{}, False{}, False{}, True{}},
    Venues{False{}, False{}, False{}, True{}}
  }

# Discrimination lemma for Scope
# ------------------------------

def Scope.disc(s: Scope) -> Type:
  match s:
    case InScope{}:
      Unit
    case OutOfScope{}:
      Empty

def Scope.in_is_not_out(e: {InScope{} == OutOfScope{} : Scope}) -> Empty:
  %e : Scope.disc(_)
  Unit{}

# Concrete claims on the verified FIRDS counterexample pair
# ---------------------------------------------------------

law rca_equal:
  {rca(inst_a()) == rca(inst_b()) : Rca}

def rca_equal():
  {==}

law scope_a_in:
  {scope(inst_a()) == InScope{} : Scope}

def scope_a_in():
  {==}

law scope_b_out:
  {scope(inst_b()) == OutOfScope{} : Scope}

def scope_b_out():
  {==}

law scope_differs:
  for e: {scope(inst_a()) == scope(inst_b()) : Scope}
  Empty

def scope_differs(e):
  Scope.in_is_not_out(e)

# General Single-Field Insufficiency Lemma
# ----------------------------------------
# Any projection r : X -> R that collides on two elements a, b : X whose target
# classification s : X -> S differs cannot factor through any deterministic f : R -> S.

law single_field_insufficiency:
  for -X: Type
  for -R: Type
  for -S: Type
  for -r: X -> R
  for -s: X -> S
  for -a: X
  for -b: X
  for eq_r: {r(a) == r(b) : R}
  for neq_s: {s(a) == s(b) : S} -> Empty
  for f: R -> S
  for p: {f(r(a)) == s(a) : S} & {f(r(b)) == s(b) : S}
  Empty

def single_field_insufficiency(X, R, S, r, s, a, b, eq_r, neq_s, f, p):
  (ha, hb) = p
  h_fa_fb = Equal.cong(R, S, f, r(a), r(b), eq_r)
  h_sa_fb = Equal.trans(S, s(a), f(r(a)), f(r(b)), Equal.sym(S, f(r(a)), s(a), ha), h_fa_fb)
  h_sa_sb = Equal.trans(S, s(a), f(r(b)), s(b), h_sa_fb, hb)
  neq_s(h_sa_sb)

# Single-Field Upcoming RCA Insufficiency Theorem (instantiated at DE000F1P2C22, DE000C6JPUT0)
# --------------------------------------------------------------------------------------------

law no_rca_classifier:
  for f: Rca -> Scope
  for p: {f(rca(inst_a())) == scope(inst_a()) : Scope} & {f(rca(inst_b())) == scope(inst_b()) : Scope}
  Empty

def no_rca_classifier(f, p):
  single_field_insufficiency(
    Instrument,
    Rca,
    Scope,
    rca,
    scope,
    inst_a(),
    inst_b(),
    rca_equal(),
    scope_differs,
    f,
    p
  )

# Executable entry point
def main() -> Scope & Scope:
  (scope(inst_a()), scope(inst_b()))
