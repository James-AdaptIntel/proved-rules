## Confirmed Defects

Notation: `{uk,eu}` is a `Venues` value with those flags true; `flex` is `use_supervisory_flexibility`; `emir` is `subject_to_uk_emir`; `und` is `underlying`. Readings are at spec defaults unless stated.

### CRITICAL

**C1 — The 14 claims do not pin the core scope limbs; deletion mutants survive.**
No claim asserts any of the following:
- a limb (b) match is ever `Required`;
- an in-scope `Index` is `Required`;
- `otc_firds_totv_match` has any effect;
- EU or Gibraltar venues qualify pre-2028;
- `uk_overseas_mtf_otf` qualifies under `Mar14`.

Law 1 holds trivially if limb (b) is deleted outright.
- **Test (Infinox pattern):** `2027-01-15, flex=F, direct=∅, und=SingleChain{immediate={uk}}`. A "delete priority 3" mutant returns `NotRequired/OutOfScope` and passes Laws 1–14.
- **Test (MW65 p.4):** `2027-01-15, flex=F, und=Index{[{third_country},{eu}]}`. A mutant that applies the Mar14 venue set in every regime returns `NotRequired` and passes everything.

Three planted mutants have no killing claim:

| Mutant | Why it survives |
|---|---|
| 4 (drop Gibraltar pre-2028) | No claim says a Gibraltar-only instrument is in scope pre-2028. |
| 9 (FX exclusion under strict) | Law 2 excludes FX; Law 5 needs `flex=T`; Law 6 is Mar14 only. |
| 10 (drop overseas MTF/OTF in Mar14) | Law 8 only says what is out, never what is in. |

**C2 — Unknown index composition collapses into "no qualifying constituents".**
`constituents_confirmed` is never read by steps 1–5. An index row with an unpopulated constituent list is `NotRequired` under strict and `OptionalVoluntaryReporting` under flex/Mar14.
- **Test:** FTSE 100 CFD, `2026-07-01, direct=∅, und=Index{[], confirmed=False}` → `NotRequired/OutOfScope`. The same case at `2028-04-03` → `Optional`.
- **Source answer:** limb (c) applies on the facts, not on the firm's knowledge. `MAR 14.5.5G(3)` lets a firm over-report instead of doing diligence; it gives no cover for not reporting. This is the exact failure in MW65 p.4.
- **Fix:** add an `Indeterminate`/`RequiredUnlessConfirmedOut` status, or reject `confirmed=False` with no qualifying constituent.

**C3 — The FX relief gate is entity-level, but the PS condition is transaction-level.**
PS26/15 para 3.13 grants relief "provided these firms submit UK EMIR data for the same transactions". The model uses `Context.subject_to_uk_emir`, set once per blotter from `--firm-type`. The spec quotes both wordings (3.13 and Table 1) and silently picks the looser one; this is not in the Readings Register.
- **Test:** `2027-02-01, flex=T, emir=T, is_fx=T, direct={uk}`, firm acting AOTC (not a counterparty, so it submits no EMIR report for the trade) → model `Relief`; para 3.13 → `Required`.
- **Caveat:** EMIR's counterparty-only reporting perimeter is not in the supplied sources; confirm it before sign-off.
- **Fix:** a per-row `uk_emir_reported_same_txn` input.

### HIGH

**H1 — The EU-only relief predicate is an undisclosed hybrid of two readings and matches neither.**
Table 1 relieves "financial instruments which are only tradeable on EU trading venues", identified by the instrument's own `Upcoming RCA`. The model grants relief whenever the first-matched limb has no UK venue.
- **Extension to limbs (b)/(c):** `2027-01-15, flex=T, direct=∅, und=SingleChain{immediate={eu}}` (CFD on an EU share) → `Relief`. Read literally, the CFD is tradeable on no venue and has no FIRDS RCA, so there is no relief.
- **First-match-wins hides a UK nexus:** `2027-01-15, flex=T, direct={eu}, und=SingleChain{immediate={uk}}` (EU-listed option on a UK share) → `Relief` via `LimbADirectVenue`. The same case at `2028-04-03` → `Required/LimbB`.
- A literal reading relieves the second case and not the first; a purposive "out of MAR 14 scope" reading does the reverse. The model relieves both.
- Panel 3's "entering" list omits the second population (EU-listed warrants and options on UK underlyings).
- **Fix:** make this a numbered Reading with a switch, and test relief across all matching limbs, not only the first.

**H2 — The FX branch shadows EU-only relief.**
Step 4 tests `fx_carveout_applies` before EU-only relief, yet Table 1's EU-only relief carries no EMIR condition.
- **Test:** `2027-01-15, flex=T, emir=F, is_fx=T, direct={eu}` (FX forward admitted only on an EU MTF, UK branch) → model `Required` with `uk_emir_fx_gate_triggered=True`; Table 1 → relief.
- Law 5 encodes this bug as a theorem, and Panel 2's "UK-branch FX trap" count is inflated by it.

**H3 — `otc_firds_totv_match` carries no venue attribution and no regime semantics.**
- **Flex is undefined:** step 4's "UK venue on the matched basis" cannot be evaluated for `LimbAOtcTotvMatch`. `2027-01-15, flex=T, direct=∅, totv=T` (match is to an EU-only listed derivative) gives `Required` or `Relief` depending on the implementer.
- **Mar14 projection is wrong:** the same row re-run at `2028-04-03` for Panel 3 → `Required`, although the matched instrument is EU-only and out of scope.
- **The test differs by regime:** `MAR 14.5.4G` (Field 3 plus derivative fields) is Mar14 guidance. `MAR 14.5.4G(3)` disapplies the ESMA TOTV opinion only from 2028, and CP26/34 para 2.6 keeps that opinion live until then. One Bool cannot serve both tests.
- **Fix:** replace the Bool with `totv_match: Venues` (venues of the matched FIRDS record) and state which test produced it.

**H4 — `absent_from_firds_after_7_working_days` is one Bool for "an instrument or any underlying instrument".**
- **Test (Reading 5 on):** `2028-05-02, direct=∅, und=SingleChain{immediate={uk}}, absent=T`, populated as "traded ISIN not in FIRDS" (always true for a CFD) → `NotRequiredUnderFirdsSafeHarbour`. Every limb (b) CFD is silenced.
- **Test (basket):** `und=Basket[{uk},{third_country}], absent=T`, populated as "any constituent absent" → safe harbour. This contradicts limb (c) "at least one" and `MAR 14.13.24G`.
- **Contradictory input accepted:** `totv=T, absent=T` → safe harbour, although a TOTV match means a FIRDS record exists.
- **Fix:** split the flag by limb (instrument; immediate underlying; all constituents) and reject contradictions.

**H5 — Claims that are false as stated, vacuous, or weaker than described.**
- **Law 11a** ("impossible by type") is not a theorem. It is also untrue in spirit: `fractional_ref_admission_requested: Venues` exists, and nothing stops a caller folding request venues into `immediate`.
- **Law 11b** is false without preconditions. `2028-04-03, admission_requested={eu}` → `OutOfScope`. `2028-04-03, is_fx=T, admission_requested={uk}` → `ExcludedFxDerivative`.
- **Law 12** omits `¬otc_firds_totv_match`. `2028-04-03, art89=T, ref={uk}, totv=T` → `LimbAOtcTotvMatch`.
- **Law 7** constrains only `basis`. A mutant that uses `is_fx_derivative` instead of `fx_carveout_applies` in the flex branch survives: `2027-01-15, flex=T, emir=T, is_fx=T, is_crypto=T, direct={uk}` → `Relief`.
- **Laws 3–4** are four point checks. A component-wise date comparison (`y>=2028 && m>=4 && d>=3`) passes them and misclassifies `2028-05-01` and `2027-01-15`. It survives unless Laws 5, 6, 8 and 12 are genuinely quantified over all dates.

Other realistic survivors (no claim, no mutant):
- Reading 3 or Reading 7 switch ignored or inverted.
- Safe harbour applied pre-2028 when the switch is on (Law 14 covers only switch off).
- `Relief` returned under `Mar14`, or `Optional` under strict. No claim ties status to regime.
- Relief granted on limb (b)/(c) despite a UK venue: `flex=T, und=SingleChain{immediate={uk,eu}}` → `Relief`. Law 2 is limb (a) only; Law 9 asserts basis, not status.
- `all` instead of `any` on the `Index` path, and the limb-priority order, which changes status under flex.

**H6 — Panel 1 gives systematic false negatives and false positives.**
- **Excluded events and transmission:** these are `not_covered`, but OMS blotters contain corporate actions, collateral and custody transfers, and orders reported by a receiving firm. Row `direct_venues=uk, currently_reported=false` (custody transfer) → flagged as an under-reporting blind spot. A per-row `reportable_event` flag or `report_basis` enum is needed or the panel misleads.
- **`currently_reported` as a boolean** cannot express rejected, pending T+1, or one trade mapping to several reports. Reconcile against the FCA data extract by TRN (MW65/MW70 cite RTS 22 Art 15(3)), not an OMS flag.
- **Date-only `trade_date`:** `MAR TP 5.1.4G` fixes 00:00 UTC. A UK-branch FX derivative executed 00:30 BST on Monday 3 April 2028 is 23:30 UTC on 2 April and still UK MiFIR `Required`; an OMS local date gives `Mar14/Excluded`. Require a UTC timestamp.
- **Strict baseline versus current relief:** legitimately switched-off EU-only rows show as false negatives. Tolerated index over-reports show as "waste" although Table 1 takes no action on them.

**H7 — The `<= 500` constituent cap has undefined behaviour on real indices.**
S&P 500 (503 lines), STOXX 600 and MSCI World exceed it. Truncation would be a silent false negative.
- **Test:** `und=Index{[501 × {third_country}, {uk}]}` → `OutOfScope` if truncated.
- **Fix:** hard-fail, or pre-reduce to qualifying constituents per regime.

### MEDIUM

**M1 — The `Status` enum misstates voluntary reporting.**
- `MAR 14.5.5G(1)` and `(4)` make pre-admission and any FIRDS-absent instrument electively reportable, but only `(3)` is modelled.
- `NotRequiredUnderFirdsSafeHarbour` and `OptionalVoluntaryReporting` are mutually exclusive, yet a safe-harboured instrument is optional under `(4)`.
- The distinction matters because `MAR 14.14.1R(7)` and `MAR 14.15.3R(3)` require firms to avoid or cancel non-reportable reports except where `14.5.5G` applies.
- **Test:** `2028-05-02, R5=T, direct={uk}, absent=T, currently_reported=true` → Panel 1 cannot say whether to cancel.

**M2 — Readings 6 and 10 have no field in `Readings`; Panel 4 cannot run as specified.**
- Panel 4 promises a Reading 10 toggle, but no switch exists and `constituents_confirmed` is dead.
- Reading 6 is hard-coded to `Required`.
- The Reading 5 toggle has zero effect on any row dated before `2028-04-03`. State whether Panel 4 evaluates at trade date or at the projected date.

**M3 — The relief predicate is undefined for two inputs.**
- `2027-01-15, flex=T, R7=T, direct={uk_overseas_mtf_otf}`: the spec's "no UK venue qualifies" clause gives `Relief`; its "i.e. only via EU" gloss gives `Required`. `Required` is correct, because the instrument is not EU-only.
- `direct={eu}, admission_requested={uk}` under flex is not addressed at all.

**M4 — `Index` does not distinguish instrument indices from rate or benchmark indices.**
`MAR 14.5.5G(3)` covers "an index composed of multiple instruments".
- **Test:** `2028-05-02, und=Index{[], confirmed=True}` (non-TOTV SONIA swap) → `Optional`; it should be `NotRequired`.

**M5 — Fractional rights before 2028 are output as `NotRequired`.**
With `asset_class=fractional` and `direct_venues=none`, the row `2027-01-15, art89=T, ref={uk}` → `NotRequired/OutOfScope`. The synthetic demo presents non-reporting as compliant until 2028. PS26/15 paras 3.34–3.36 describe a clarification ("firms are already reporting"), not a scope extension. Output `Indeterminate`, not `NotRequired`.

**M6 — `--as-of` versus `trade_date` is undefined.**
- The column "determines active legal regime", yet Panels 1 and 3 evaluate at as-of.
- PS26/15 para 6.13 drops the expectation to correct errors in flexibility areas during the window, which arguably reaches older trades. The model keys only on trade date.
- **Test:** `2026-07-15, direct={eu}, currently_reported=false`, as-of `2026-12-11` → flagged `Required`.

**M7 — Source register and `check_quotations.py` problems.**
- **Spliced quote:** the FX quote beginning "Firms which are not subject to UK EMIR reporting requirements, such as UK branches…" merges para 3.13 and Table 1. It is verbatim in neither.
- **Redline reconstruction:** the `reportable financial instrument` quote is rebuilt from marked-up text; the extract reads "financial instruments which are a financial instrument which is…". It will not match without redline-aware handling.
- **Field numbering:** `MAR 14.5.4G(2)` cites "fields 20-37", but the made MAR 15 Annex 1 Table 3 runs Expiry date = 19 to IR term of leg 2 = 36. Field 37 does not exist, and a literal match omits expiry date. The spec copies the numbering into the `otc_firds_totv_match` definition.
- **Wrong cross-reference:** `not_covered` cites branch rules as `MAR 14.13.25R–31G`; in the made instrument they are `14.13.26R–32G`.
- **Unregistered sources:** the "complete" register omits documents that Readings 1, 7 and 9 and the pre-2028 TOTV test depend on: the ESMA Guidelines, the ESMA TOTV opinion, UK MiFIR Art 2(1)(16A) and RAO art 89.
- **Unverifiable date:** the "2 October 2026" publication date is not in the supplied CP text.

**M8 — Row-to-instrument mapping traps.**
- **Multi-leg rows:** `MAR 14.13.22G` is per leg. A row for an equity option plus FX hedge booked as one line with `is_fx_derivative=true` at `2028-05-02` → whole row `Excluded`. Add `package_id` and require leg-level rows.
- **ADRs and convertibles:** MAR 14 Annex 1 field 45 treats ADRs, GDRs and convertibles as having an underlying. `asset_class=equity, underlying_kind=none` for a US-listed ADR on a UK share → `OutOfScope`; it should be limb (b).
- **`asset_class=cfd`** cannot infer FX or crypto.

**M9 — Column populatability from OMS + FIRDS.**

| Column | Realistic? | Problem |
|---|---|---|
| `direct_venues` (`uk`/`eu`/`gibraltar`) | Yes | Needs per-MIC FIRDS records as at trade date, not a current snapshot. PS says EU-only implies non-GB RCA, not the converse, so do not derive from RCA alone. |
| `uk_overseas_mtf_otf` | No | MIC country is GB for both types; needs an operator lookup. |
| `third_country` | No | Not in FIRDS, and a dead input (Law 13). Drop it. |
| `direct_admission_requested_venues` | No | FIRDS records are created only on admission or first trade (PS paras 5.22, 5.29; `MAR 15.2.2R`). |
| `otc_firds_totv_match` | Hard | A multi-attribute match across millions of FIRDS records. Require the matched ISIN and MIC alongside. |
| `immediate_venues` | Mostly | Index CFDs priced off futures are ambiguous between `Index` and `SingleChain`. |
| `ultimate_venues` | Rarely | Firms do not hold look-through chains. |
| `constituent_venues` | No | Needs licensed index composition as at trade date. Use `index_id` plus a side table. |
| `absent_from_firds_after_7_working_days` | Partly | Unknowable for trades under 7 working days old; needs a tri-state. |

Missing columns: UTC execution timestamp, CFI, execution MIC, underlying ISIN, `upcoming_rca` (as a cross-check exception), per-row legal entity or branch, and FIRDS snapshot date.

Not in the supplied sources, but verify: many US shares are also traded on EU venues, so labelling "US share" as `third_country` in the synthetic mix teaches the wrong nexus test.

### LOW

- **L1 — Unqualified admission request pre-2028.** Art 26(2)(a) reads "or for which a request for admission to trading has been made", with no venue qualifier. The model requires a UK/Gibraltar/EU request venue. `2027-01-15, admission_requested={third_country}` → `OutOfScope`. This is an unlisted reading.
- **L2 — `ExcludedFxDerivative` for instruments never in scope.** `2028-05-02, is_fx=T, direct=∅, und=NoUnderlying` → `ExcludedFxDerivative`. Panel 3 over-counts "dropping out" if keyed on basis.
- **L3 — Output fields unspecified on some paths.** `immediate_underlying_only_applied` and `uk_emir_fx_gate_triggered` are not defined on the step 2 and step 5 paths, yet Laws 1, 9, 13 and 14 assert whole-`Assessment` equality. The first is also `False` in the MW65 inverse trap (`immediate={third_country}, deeper=[{uk}]`), where the immediate-only rule decided the result.
- **L4 — Undeclared dependencies.** `MAR TP 5` is draft text (commencement "[date 2]"). The `Mar14` regime assumes the Treasury repeals Art 26 by `2028-04-03`. Neither is a declared assumption.

## Open Design Trade-offs

- **Reading 5 (audit question).** `MAR 14.5.3G` says "an instrument or any underlying instrument", and PS26/15's response after para 5.14 says "irrespective of where the transaction was executed". So it reaches all limbs, including on-venue limb (a). Keep it Mar14-only: T+7 is absent from Table 1, and MW70 governs before then. It is guidance ("may conclude") set against a rule-level definition, with a T+1 deadline against a T+7 determination. I would model it as optional, not `NotRequired`.
- **Reading 6 (audit question).** The Glossary limb (a) is rule-level and `MAR 14.5.5G(1)` itself calls these "reportable financial instruments" while saying "may elect". They are FIRDS-absent by construction. I would return `Required` in rule with an explicit `OptionalUnderGuidance` status behind a switch, rather than a silent `Required`.
- **Reading 7 (audit question).** This cannot be resolved from the supplied sources because the Art 2(1)(16A) text is not registered. The drafting points to `False` as the literal reading: limb (b) of `qualifying trading venue` is separate from "UK trading venue", which CP26/34 defines as "a UK RIE, a UK MTF or a UK OTF". `True` is safer against under-reporting. Register the text before choosing.
- **Reading 10.** Handbook guidance (`14.5.5G(3)`, "has not confirmed") outranks CP narrative. Treating confirmed-zero as optional leans on Table 1 until 2028 and only on para 2.31 after. Keep it switchable.
- **Single `use_supervisory_flexibility` Bool.** Relief is per area (EU-only, FX, index over-reporting). Firms may take FX relief and keep EU-only reporting because their logic is FIRDS-driven.
- **Early FIRDS removal of EU data (CP26/34 Q13).** This would turn optional relief into forced switch-off through rejections, and remove the firm's data source for `eu` flags. No date input exists for it.
- **Reading 3.** Fine as a switch. Practical exposure looks small; confirm whether any Gibraltar venue records exist in FIRDS before spending law budget on it.

## Verified Strengths

- **Regime boundaries** match FCA 2026/52 Commencement C and `MAR TP 5.1.4G`. Reading 4 correctly discounts the loose "on and including" in para 3.13.
- **Mar14 FX-first ordering** matches the trailing "but excluding…" clause, which applies across limbs (a)–(d). Crypto precedence matches para 3.13.
- **Immediate-only limb (b)** matches MW65 p.5. Law 1 kills both the look-through and the fallback-look-through variants.
- **`any` for limb (c)** matches MW65 p.4 ("one or more") and the Glossary ("at least one").
- **Dual-listed UK+EU direct instruments** stay `Required` under flex, consistent with "only tradeable on EU trading venues".
- **Mar14 venue set** (UK trading venue plus overseas-firm UK MTF/OTF, no Gibraltar or EU) matches the Glossary and the derivation table ("Art 26(11) — Not restated").
- **Request for admission** is confined to limb (a), and reaches (d) through its reference to (a). This matches both texts.
- **Basket/index asymmetry** on voluntary reporting is grounded in `MAR 14.5.5G(3)` (index only) against `MAR 14.13.24G` and the Table 1 basket condition.
- **Quotes verified verbatim** (after whitespace and annotation normalisation): Art 26(1)–(2), MW65 pp.4–5, MW70, the Table 1 EU-only text, para 3.13 on crypto, `MAR 14.5.3G`, `14.5.5G(3)`, CP26/34 para 2.31, and `TP 5.1.4G`.
