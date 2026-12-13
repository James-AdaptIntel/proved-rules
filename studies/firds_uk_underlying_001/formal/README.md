# Formal Proof: Single-Field Upcoming RCA Insufficiency Theorem

## Overview

[`rca_insufficiency.bend`](./rca_insufficiency.bend) is a standalone, self-contained **Bend 2** formal proof establishing that no deterministic classifier seeing only `TechAttrbts/RlvntCmptntAuthrty` (`Upcoming RCA`) can decide relationship-aware UK transaction reporting scope under **FCA MAR 14** (`FCA 2026/52`, commencing `2028-04-03`).

The proof depends only on Bend's built-in `Base` library and runs from any working directory.

## Real-World Counterexample Grounding (`FCA FIRDS 2026-12-12`)

The theorem is instantiated directly on two verified active `XEUR` single-instrument equity options from the `2026-12-12` FCA FIRDS snapshot (Gate 2). Both contracts expired on `2026-12-18`; all regime comparisons (`2026-01-15`, `2026-12-12`, and prospective `2028-04-03`+) hold these selected `2026-12-12` instrument relationships constant as policy counterfactuals rather than asserting contract availability on each simulated date. Note also that `inst_a()` and `inst_b()` are manually encoded empirical witnesses inside `rca_insufficiency.bend` rather than values imported through a formally verified XML extraction pipeline.

| Symbol | Option ISIN | FIRDS Name | Expiry | Option Venue (`TradgVnRltdAttrbts/Id`) | `Upcoming RCA` | Immediate Underlying (`Sngl/ISIN`) | Underlying Active UK Venues | Prospective MAR 14 Scope (`2028-04-03`+) |
|---|---|---|---|---|---|---|---|---|
| `inst_a` | `DE000F1P2C22` | `GNS SI 20261218 PS AM C 1400 0` | `2026-12-18` | `XEUR` (`DE`, `RMKT`) | `DE` | `GB0002374006` (Diageo plc) | `XLON` (`RMKT`) + 27 UK `MLTF`s | **`InScope`** (Limb `(b)`) |
| `inst_b` | `DE000C6JPUT0` | `CEC SI 20261218 PS AM C 2.40 0` | `2026-12-18` | `XEUR` (`DE`, `RMKT`) | `DE` | `DE000A40ZVV0` (Ceconomy AG tendered-shares line; ordinary share `DE0007257503` trades on UK MTFs) | `0` UK venues (`XEMA` `DE`, `TWEM` `NL` only) | **`OutOfScope`** |

## Proved Laws

1. **`rca_equal`**:
   `{rca(inst_a()) == rca(inst_b()) : Rca}`
   Both `DE000F1P2C22` and `DE000C6JPUT0` carry `Upcoming RCA = DE`.
2. **`scope_a_in` & `scope_b_out` & `scope_differs`**:
   `scope(inst_a()) == InScope{}` and `scope(inst_b()) == OutOfScope{}`, yielding `for e: {scope(inst_a()) == scope(inst_b()) : Scope} -> Empty`.
3. **`single_field_insufficiency`** (general lemma):
   For any types `X, R, S`, projection `r : X -> R`, target predicate `s : X -> S`, and pair `a, b : X` with `r(a) == r(b)` and `{s(a) == s(b) : S} -> Empty`, there exists no function `f : R -> S` satisfying `{f(r(a)) == s(a) : S} & {f(r(b)) == s(b) : S}`.
4. **`no_rca_classifier`** (concrete theorem):
   Instantiates `single_field_insufficiency` at `(Instrument, Rca, Scope, rca, scope, inst_a(), inst_b())`:
   ```bend
   law no_rca_classifier:
     for f: Rca -> Scope
     for p: {f(rca(inst_a())) == scope(inst_a()) : Scope} & {f(rca(inst_b())) == scope(inst_b()) : Scope}
     Empty
   ```

## Machine Verification

Verified with `bend 2.0.41` from `studies/firds_uk_underlying_001/`:

### 1. Type-check & execute (`bend formal/rca_insufficiency.bend`)
- **Exit code:** `0`
- **Observed stdout:**
  ```text
  (InScope{}, OutOfScope{})
  ```

### 2. Static proof check (`bend formal/rca_insufficiency.bend --check-only`)
- **Exit code:** `0`
- **Observed stdout:**
  ```text
  ALL PROOFS CHECK
  Use --verdict for mathematical validity.
  ```

### 3. Kernel verdict check (`bend formal/rca_insufficiency.bend --verdict`)
- **Exit code:** `0`
- **Observed stdout:**
  ```text
  ALL PROOFS CHECK
  ```
