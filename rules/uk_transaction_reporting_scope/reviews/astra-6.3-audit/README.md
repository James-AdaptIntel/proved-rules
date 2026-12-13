# Astra 6.3 Independent Audit Disposition

## Audit Metadata

- **Model:** OpenRouter `openai/gpt-6.3-astra` (`reasoning.effort = "high"`, `max_tokens = 64000`)
- **Completed at:** `2026-12-13T01:06:21.041184+00:00`
- **Artifacts:**
  - [`pass1_rule_legal_formal.md`](pass1_rule_legal_formal.md) — Pass 1: Legal, Formal Specification, Oracle, Schema & Mutation Audit (`48,439` chars; `221,192` prompt / `14,309` completion / `3,018` reasoning tokens; `finish_reason: "stop"`; `212.18s`; `$2.784274`)
  - [`pass2_blotter_pipeline_site.md`](pass2_blotter_pipeline_site.md) — Pass 2: MiFIR Blotter Study, MAR 14 Reporting Pipeline & Web Calculator Audit (`47,437` chars; `156,610` prompt / `12,429` completion / `1,796` reasoning tokens; `finish_reason: "stop"`; `206.92s`; `$2.063254`)
  - [`usage.json`](usage.json) & [`manifest.json`](manifest.json) — Combined API cost: `$4.847528`

---

## Pass 1 Disposition (`P1-1`..`P1-13`, `P1-R1`..`P1-R10`, `P1-O1`..`P1-O7`)

### Legal & Logic Findings (`P1-1`..`P1-13`)

| ID | Summary | Status | Action & Reference |
|---|---|---|---|
| `P1-1` | Admission request alone incorrectly establishes EU-only supervisory relief | **Fixed** | `is_direct_or_totv_basis` returns `False{}` for `LimbAAdmissionRequested{}` in `MODEL.bend` and `_eu_only_relief_applies` in `oracle.py`; proved `eu_admission_requested_not_relieved`; added worked example & mutant. |
| `P1-2` | Unconfirmed index in MAR 14 hidden behind optional limb | **Fixed** | Added `unconf_idx` to `mar14_non_fx_pick` & `resolve_mar14_in_scope` in `MODEL.bend` and `oracle.py` so unconfirmed index yields `IndeterminateConfirmOrVoluntaryReport{}` when `req_basis == OutOfScope{}`, dominating optional limbs; proved `mar14_unconfirmed_index_dominates_optional_limbs`; added example & mutant. |
| `P1-3` | Single shared FIRDS absence boolean vs independent multi-limb resolution | **Held / Disclosed** | Explicit schema limitation documented in `README.md`, `rule.json`, and `challenges.json` (Challenge 13); multi-limb precedence tested and proved via `mar14_multi_limb_strongest_basis`. |
| `P1-4` | MAR 14 voluntary admission treatment lacks pre-admission condition | **Fixed** | Updated `resolve_mar14_in_scope` in `MODEL.bend` & `oracle.py` (`Bool.and(m_a_req, Bool.not(m_a_dir))`) so already-admitted instruments do not receive voluntary admission status from a historical request; proved `mar14_admitted_instrument_ignores_historical_admission_request`; added example & mutant. |
| `P1-5` | EU-only status inferred from absence of represented UK/Gibraltar/overseas venues | **Held / Disclosed** | Explicit four-venue universe assumption documented in `README.md` & `rule.json`. |
| `P1-6` | Per-limb FIRDS interpretation vs facial wording alternative | **Held / Disclosed** | Documented as normative statutory reading choice in `README.md` & `challenges.json` (Challenge 13). |
| `P1-7` | EU-only relief preemption of FX EMIR restriction | **Held / Disclosed** | Documented under Reading 11 / Reading 13 interaction and `PS26/15 Table 1` in `README.md` & `challenges.json` (Challenge 13). |
| `P1-8` | Article 89 referenced-instrument attributes vs issuer/event facts | **Held / Disclosed** | Documented in `rule.json` exclusions and `README.md` Reading 9 / `challenges.json` (Challenge 13). |
| `P1-9` | MAR 14 index election does not check multi-instrument cardinality | **Held / Disclosed** | Upstream instrument classification (`instrument_index` vs `basket`) documented in `README.md` & `rule.json`. |
| `P1-10` | Reading 12 silently extended OTC EU relief to fractional rights | **Fixed** | Added `is_otc_underlying_basis` in `MODEL.bend` and `_eu_only_relief_applies` in `oracle.py` so `eu_relief_covers_otc_underlyings` covers `LimbBImmediateUnderlying{}`, `LimbCIndex{}`, `LimbCBasket{}` only; proved `eu_otc_relief_excludes_limb_d_fractional`; added example & mutant. |
| `P1-11` | MAR 14 commencement caveat conflated commencement with repeal | **Fixed** | Clarified HM Treasury repeal vs FCA commencement wording across `README.md` & `rule.json`. |
| `P1-12` | FIRDS T+7 timing description vs bounded lookback window | **Fixed** | Clarified FCA FIRDS T+7 safe-harbour snapshot wording in `README.md` & `rule.json`. |
| `P1-13` | Source provenance and outstanding-amendment inconsistencies | **Fixed** | Tightened `README.md` Reading 7 & Reading 9 provenance and `rule.json` metadata. |

### Verification, Schema & Refusal Gaps (`P1-R1`..`P1-R10`)

| ID | Summary | Status | Action & Reference |
|---|---|---|---|
| `P1-R1` | Refusal fixtures tested only generic error instead of exact cause | **Fixed** | Added exact refusal message assertions across JS (`run_model.mjs`), Python `oracle.py`, and `lib/schema.mjs` in `test_model.py`. |
| `P1-R2` | Example merging differed between Python and JS (`reason` key, nested docs) | **Fixed** | Updated `stripDocKeys` in `run_model.mjs` for nested objects and added `"reason"` to `DOC_KEYS` in `test_model.py` and `differential.py`. |
| `P1-R3` | Malformed differential corpus inflated with duplicate padding | **Fixed** | Updated `generate_malformed_cases` in `differential.py` to generate 2,000 distinct schema-path mutations (`2000 distinct; failures: 0`). |
| `P1-R4` | Differential rejection checks accepted internal exceptions | **Fixed** | Narrowed Python oracle exception catch to `ValueError` and required explicit `isinstance(rec.get("refused"), list) and rec["refused"] and "answer" not in rec` in `differential.py`. |
| `P1-R5` | `MUTANTS[11]` duplicated another defect | **Fixed** | Repaired `MUTANTS[11]` and added 9 new mutants in `mistakes.py` (`36/36` caught by Bend/Lean & differential probe). |
| `P1-R6` | FIRDS positive suppression tests missing for limbs (b), (c), (d) | **Fixed** | Proved `firds_t7_limb_b_safe_harbour`, `firds_t7_limb_c_index_safe_harbour`, `firds_t7_limb_c_basket_safe_harbour`, `firds_t7_limb_d_safe_harbour`; added examples & mutants. |
| `P1-R7` | Formal claim names overstated quantification | **Fixed** | Proved general `mar14_multi_limb_strongest_basis`, `limb_c_index_second_position_positive`, and converted helper theorems to `law`+`def` pairs in `LAWS.bend`/`PROOF.bend` (`70` laws total with `P1-O5`). |
| `P1-R8` | Index traversal & deduplication independent properties | **Fixed** | Added second-position index positivity law & test coverage across `LAWS.bend`, `PROOF.bend`, and `differential.py`. |
| `P1-R9` | Audit history misdescribed `lib/schema.mjs` guarantees | **Fixed** | Updated Challenge 9 historical note & added Challenge 11 in `challenges.json`. |
| `P1-R10` | Direct JS callers could bypass optional/array checks via sparse arrays / own `undefined` | **Fixed** | Replaced `Array.prototype.some` sparse-array scan with dense `for` loop in `lib/schema.mjs`, switched `run_model.mjs` `flexibility`/`readings` checks to `Object.hasOwn`, and added JS edge tests in `test_model.py`. |

### Pass 1 Architectural Optimisations (`P1-O1`..`P1-O7`)

| ID | Summary | Status | Notes |
|---|---|---|---|
| `P1-O1`, `P1-O2` | Separate evidence/relief state machine into multi-status verdict schema | **Deferred** | Deferred to avoid breaking changes to the published 9-field verdict schema; current model extended safely with 11 new laws and `36/36` mutants. |
| `P1-O5` | Reduce oracle/schema/differential key & default coupling | **Fixed** | Added `law default_readings_values` in `LAWS.bend`/`PROOF.bend` (`70` laws total) and updated `differential.py` to derive reading/flex keys & defaults from `rule.json` with split worked-example vs generated mutant hit reporting (`proved-rules@0.3.1`). |
| `P1-O3`, `P1-O4`, `P1-O6`, `P1-O7` | General multi-limb ranking proof, finite exhaustion, hardened refusals, explicit portability/boundaries | **Fixed / Addressed** | Added `mar14_multi_limb_strongest_basis`, expanded differential coverage (`6,049` valid + `2,000` distinct malformed), hardened refusals (`P1-R1`..`P1-R4`), and rebuilt `browser.mjs`. |

---

## Pass 2 Disposition (`P2-1`..`P2-24`, `P2-S1`..`P2-S8`, `P2-O1`..`P2-O8`)

### Blotter CLI, Browser Calculator & MAR 14 Pipeline Findings (`P2-1`..`P2-24`)

| ID | Summary | Status | Action & Reference |
|---|---|---|---|
| `P2-1` | Offline CSV normalization converted `'unknown'` venue/EMIR inputs into `false` | **Fixed** | Added tri-state `'unknown'` detection & `enrichment_incomplete` kernel exclusion in `studies/mifir_blotter/blotter.mjs`, matching `blotter-engine.mjs` (while keeping `ultimate_venues='unknown'` informational and supporting `'unknown'` on `index_constituents_confirmed` across both repos). |
| `P2-2` | Browser exports could mix old report metrics with new blotter provenance | **Fixed** | Captured atomic `completedRun` snapshot inside `renderBlotterReport()` in `uk-transaction-reporting-scope.js` for all export buttons. |
| `P2-3` | MAR 14 projection reused legacy ESMA 2017 TOTV without flagging re-test in Panel 1 | **Fixed** | Tracked `panel1.esma_totv_retest_pending` alongside `panel3.esma_2017_mar14_warnings` across `blotter.mjs`, `blotter-engine.mjs`, and reports. |
| `P2-4` | Panel 2 relief split used venue heuristic instead of kernel FX gate | **Fixed** | Switched Panel 2 `relieved_fx` vs `relieved_eu_only` classification to `a2.uk_emir_fx_gate_triggered` across `blotter.mjs` and `blotter-engine.mjs`. |
| `P2-5` | Panel 3 dropout buckets fabricated `!hasAnyVenue(direct_venues)` as OTC on EU | **Fixed** | Partitioned Panel 3 dropouts into 5 mutually exclusive buckets summing strictly to `dropping_out_total` (including `dropping_out_mixed_other`) across `blotter.mjs` and `blotter-engine.mjs`. |
| `P2-6` | Panel 3 EU-option/UK-share metric counted non-options | **Fixed** | Restricted `eu_opt_uk_share_basis_shift` to `asset_class === 'option' && direct.eu_trading_venue && !direct.uk_trading_venue && immediate.uk_trading_venue`, adding `direct_to_immediate_basis_shift` for all Limb A->B shifts. |
| `P2-7` | HTML report grouped indeterminate verdicts under relieved/optional | **Fixed** | Added dedicated `indeterminate` bucket in `regime_summary` and `bar-seg--ind` visual segment in `blotter-engine.mjs`. |
| `P2-8` | Reading 7 inverted operator vs UK-establishment relationship | **Fixed** | Corrected wording to "MTFs/OTFs operated by overseas firms from a UK establishment" across `blotter.mjs`, `blotter-engine.mjs`, `uk-transaction-reporting-scope.{js,html}`, and `studies/mifir_blotter/README.md`. |
| `P2-9` | Pipeline displayed granted FX relief as "Yes — relief blocked" | **Fixed** | Updated `renderKernelColumn` in `pipeline.js` to render `Not reached`, `Triggered — passed (relief granted)`, or `Triggered — blocked (remains required)`. |
| `P2-10` | Pipeline collapsed generic `event_in_scope=false` into `excluded_sft_pre_kernel` | **Fixed** | Separated `excluded_event_pre_kernel` from `excluded_sft_pre_kernel` across `pipeline-engine.mjs`, `pipeline.js`, `uk-transaction-reporting-pipeline.html`, and `uk-transaction-reporting-pipeline.test.mjs`. |
| `P2-11` | Whole-book audit wording overstated candidate discrepancies | **Fixed** | Adopted "candidate missed reports" / "candidate over-reports" wording in summaries and docs. |
| `P2-12` | Trade-date reconciliation did not distinguish pre-window from flex-eligible omissions | **Fixed** | Added `panel1.unrelieved_candidate_missed_reports` and `trade_date_flex_status` exception column across `blotter.mjs` and `blotter-engine.mjs`. |
| `P2-13` | Counterfactual projections carried historical reference data without expiry disclosure | **Fixed** | Added constant-facts replay disclosures on Panels 2 & 3 (`blotter.mjs`, `blotter-engine.mjs`) plus `expiredBefore2028Records` and `constantFactsReplayNote` in `pipeline-engine.mjs` / `pipeline.js`. |
| `P2-14` | RCA discrepancy missed indirect limbs and read stale `immediate_venues` | **Fixed** | Added `collectFactualUkNexus(row, readings)` checking all applicable limbs (and ignoring `immediate_venues` unless `underlying_kind === 'single_chain'`). |
| `P2-15` | MW65 inverse traps lacked `out_of_scope && immediate_underlying_only_applied` / Reading 7 gate | **Fixed** | Gated `mw65_inverse_traps` on `a1.basis === 'out_of_scope' && a1.immediate_underlying_only_applied` and threaded active Reading 7 into `isPre2028StrictQualifying`. |
| `P2-16` | Panel 4 conflated status changes with basis-only shifts and missed execution-date flex context | **Fixed** | Split `status_changed_as_of` / `basis_only_changed_as_of` and `status_changed_mar14` / `basis_only_changed_mar14` in `panel4` while keeping `changed_*` totals. |
| `P2-17` | Offline CLI could not reproduce browser reading selections | **Fixed** | Added `--readings-json` flag and `readings` propagation into `runBlotterScan` & `summary.md` in `studies/mifir_blotter/run.mjs`. |
| `P2-18` | CLI vs browser CSV contract mismatch | **Fixed** | Aligned `parseBlotterCsv`, `validateAndNormalizeRow`, `formatConstituents` (`'none'`), ISIN check, outcome aliases, and duplicate/unknown column checks across `blotter.mjs` and `blotter-engine.mjs`; verified via cross-repo parity test. |
| `P2-19` | Single-trade checker lacked `fractional_ref_admission_requested` UI inputs | **Fixed** | Added `fref_req` checkbox group inside `#mf-frac-section` in `uk-transaction-reporting-scope.html` and wired it in `uk-transaction-reporting-scope.js`. |
| `P2-20` | Partial reading objects produced `undefined` reading keys in `computeTradeSensitivity` | **Fixed** | Merged `{ ...DEFAULT_READINGS, ...(baseFacts.readings || {}), ...(activeReadings || {}) }` in `uk-transaction-reporting-scope.js`. |
| `P2-21` | Pipeline tri-state validator skipped prototype/cycle/primitive edge cases | **Fixed** | Hardened `collectUnknownTriStates` (cycle WeakSet, arrays, primitives) and `applyTriStateOverrides` (prototype-key & unknown-path `RangeError`) in `pipeline-engine.mjs`. |
| `P2-22` | Kernel/documented Reading 12 fractional interaction diverged | **Fixed** | Fixed alongside `P1-10` across `MODEL.bend`, `oracle.py`, `LAWS.bend`, `README.md`. |
| `P2-23` | Checksum verification wording overclaimed beyond SHA-256 integrity | **Fixed** | Updated `formatSummaryHtml` (including missing-manifest warning banner) and `uk-transaction-reporting-scope.html` FAQ to state SHA-256 verifies compiled JS integrity only. |
| `P2-24` | Incorrect legal labels (`BASIS_LABEL`, phantom `excluded_crypto_derivative`) & contradictory `unconfirmed-index-eu` preset | **Fixed** | Removed phantom key, added regime-aware `formatBasisLabel` (`Art. 26(2)` vs `MAR 14.3.2R`) in `pipeline.js`, and fixed `unconfirmed-index-eu` in `uk-transaction-reporting-scope.js`. |

### Security, Performance, UX/A11y & Optimisations (`P2-S1`..`P2-S8`, `P2-O1`..`P2-O8`)

| ID | Summary | Status | Action & Reference |
|---|---|---|---|
| `P2-S1` | Full `JSON.stringify` cache keys per row | **Fixed** | Replaced with compact bitmask `factCacheKey(facts)` in both `blotter.mjs` and `blotter-engine.mjs`. |
| `P2-S2`, `P2-S3` | Streaming CLI & Web Worker UI offload | **Fixed** | Added `createCsvRecordFeeder` + `createSyntheticBlotterStream` + bounded chunk/cache streaming in `studies/mifir_blotter/run.mjs` (`P2-S2`) and off-thread `runAuditOffThread` Web Worker runner with `auditGeneration` cancellation & sync fallback in `uk-transaction-reporting-scope.js` (`P2-S3`). |
| `P2-S4` | Reading switch lost keyboard focus on re-render | **Fixed** | Preserved `[data-reading-key]` focus and wired `aria-describedby` in `uk-transaction-reporting-scope.js`. |
| `P2-S5` | Basis/switch display mismatch between workspaces | **Fixed** | Unified Reading 7 labels & regime-aware statutory basis labels across both calculators. |
| `P2-S6` | HTML report max-intensity heatmap contrast | **Fixed** | Darkened `.hm-warn-4` (`#b45309`) and `.hm-good-4` (`#15803d`) in `blotter-engine.mjs` inline report styles. |
| `P2-S7` | Pipeline mobile chain-node flex basis & table overflow | **Fixed** | Added `flex: 1 1 100%` on `.pl-chain-node` and `overflow-wrap: anywhere` on `.pl-state-table` inside `@media (max-width: 42rem)` in `pipeline.css`. |
| `P2-S8` | Invalid playground inputs left stale verdicts and lacked `aria-invalid` | **Fixed** | Set `aria-invalid="true"` and cleared stale `#mf-status`/`#mf-regime`/`#mf-basis`/`#mf-imm`/`#mf-fxgate`/`#mf-trade-sensitivity` on validation errors in `uk-transaction-reporting-scope.js`. |
| `P2-O4`, `P2-O5`, `P2-O7`, `P2-O8` | Prune regime-irrelevant Panel 4 evals, reconcile bucket sums/denominators, strict CLI arg validation, align disclosures | **Fixed** | Implemented `isReadingRelevantForRegime` pruning (verified 1-to-1 against unpruned), mutually exclusive Panel 3 buckets & `indeterminate` bucket sum, strict `/^\d+$/` + `Date.UTC` `--as-of` calendar checks in `run.mjs`, and aligned disclosures + cross-repo parity test (`uk-transaction-reporting-scope.test.mjs`). |
| `P2-O1` | Single shared blotter package | **Deferred (Intentional)** | Site build stays a zero-runtime-dependency ES module bundle; cross-repo parity test (`uk-transaction-reporting-scope.test.mjs`) guarantees semantic lockstep between `blotter.mjs` and `blotter-engine.mjs`. |
| `P2-O2`, `P2-O3`, `P2-O6` | Explicit per-row decision records, projection-evidence ledger, streaming CSV & manifest exports | **Fixed** | Added `createOnlineAggregator`, `classifyProjectionEvidenceStatus`, optional `collectDecisionRecords`, and streamed exports (`reading-differences.csv`, `enrichment-holds.csv`, `projection-retests.csv`, `manifest.json`) in `blotter.mjs`/`run.mjs` and ported CSV formatters + evidence classifier to `blotter-engine.mjs`. |
