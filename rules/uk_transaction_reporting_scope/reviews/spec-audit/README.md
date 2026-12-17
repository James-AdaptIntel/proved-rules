# Pre-Build Mode 1 Spec & Source Audit (`claude-fable-5-2`)

Three independent audit passes were run against `claude-fable-5-2` (`effort="high"`, `max_tokens=128000`, total spend \$12.4092 across 141,138 output tokens) over the primary source bundle:

- **Pass 1 (`pass1_legal.md`):** UK MiFIR & FCA MAR 14 Legal / Regulatory Auditor (against 5 primary sources and v1 spec).
- **Pass 2 (`pass2_formal_blotter.md`):** Formal Spec (Bend 2 / Laws / Mutants) & Mid-Tier Compliance Desk Auditor (against 5 primary sources and v1 spec).
- **Pass 3 (`pass3_confirm_v2.md`):** Confirming Verification Auditor (against all 7 primary sources—including UK MiFIR Art. 2(1) and RAO Art. 89—and v2 spec).

Every finding from Passes 1–3 was verified against the verbatim primary texts and resolved into the v3 specification and Phase 1 `README.md`, `sources.json`, `rule.json`, and `examples.json` before any `MODEL.bend` code was written.

## Dispositions Summary

### Pass 1 Findings

| ID | Summary | Disposition | Action taken |
|---|---|---|---|
| **C1** | FX relief gated at firm level only (`subject_to_uk_emir`) vs `PS26/15` para. 3.13 per-transaction condition | **Taken** | Added `uk_emir_reported_same_txn` and Reading 11 (`fx_relief_requires_same_txn_emir`, default `true`). |
| **H1** | FX gate pre-empted EU-only relief (wrongly blocking EU-only FX trades by non-EMIR UK branches) | **Taken** | Evaluated EU-only relief before the FX EMIR gate. |
| **H2** | `otc_firds_totv_match` boolean lacked venue attribution and pre-/post-2028 TOTV test distinction | **Taken** | Replaced boolean with typed `direct.totv_match` (`Venues`) and added `totv_test_basis` in the blotter schema. |
| **H3** | `MAR 14` admission-requested-only hardcoded `required` despite `MAR 14.5.5G(1)` and `MAR 14.14.1R(7)` | **Taken** | Split `limb_a_admission_requested` from `limb_a_direct_venue` and added Reading 6 (`mar14_admission_requested_optional`). |
| **H4** | Unconfirmed `instrument_index` collapsed to `not_required` / `optional_voluntary_reporting` | **Taken** | Added `indeterminate_must_confirm` and `indeterminate_confirm_or_voluntary_report` statuses. |
| **H5** | Single FIRDS T+7 boolean did not distinguish instrument vs underlying absence | **Taken** | Split `firds.instrument_absent_t7` vs `firds.underlying_or_ref_absent_t7`. |
| **H6** | `Mar14` depends on pending HM Treasury repeal SI | **Taken** | Added pending Treasury SI to `README.md` sources watch notice and `rule.json` `caution`. |
| **M1** | Reading 5 default mis-justified for `MAR 14` (`MAR 14.5.3G` first sentence omitted) | **Taken** | Quoted full `MAR 14.5.3G` and set `apply_firds_t7_safe_harbour` default to `true` under `mar_14`. |
| **M2** | Confirmed-zero index under `MAR 14` returned `optional_voluntary_reporting` by default | **Taken** | Changed default to `not_required` per literal `MAR 14.5.5G(3)` with Reading 10 switch (`mar14_confirmed_zero_index_optional`). |
| **M3** | Pre-2028 fractional rights defaulted to `not_required` despite `PS26/15` para. 3.36 | **Taken** | Added `indeterminate_pre2028_fractional` and Reading 9 (`pre_2028_fractional_in_scope`). |
| **M4** | Spliced FX quote, redlined Glossary reconstruction, and draft `MAR TP 5` status | **Taken** | Separated all quotes verbatim (`check_quotations.py` passes 61/61 with `not_quotations: []`) and marked `MAR TP 5` as consultation draft. |
| **M5** | Reading 1 wording contradicted `CP26/34` para. 2.6 withdrawal of ESMA Guidelines | **Taken** | Labelled `MAR 14` immediate-underlying continuity as TRUP-contingent (`review_by: 2027-04-30`). |
| **M6** | ADR/convertible mapping lost limb `(b)`, and Panel 1 label misstated `Market Watch 65` inverse case | **Taken** | Fixed Panel 1 label (`off-venue CFD on a US option over a UK share`) and enforced `single_chain` validation for ADRs/convertibles in blotter schema. |
| **M7** | Undefined `uk_overseas_mtf_otf` in flexibility continuing-nexus check | **Taken** | Defined `continuing_qualifies` using `mar_14` qualifying venues plus un-relieved Gibraltar. |
| **L1–L7** | Branch citation (`14.13.26R`–`32G`), `MAR TP 5` page numbers, `FSMA 2023` citation, `2021-01-01` date floor, `MAR 15` fields `19-36` note, `14.13.23R(1)` citation | **Taken** | Applied all six corrections in `README.md` and `rule.json`. |
| **Open Readings** | Unregistered EU-only OTC extension, multi-limb UK nexus, EEA scope, etc. | **Taken / Needs specialist** | Formalised as Readings 12 and 13 with switches; flagged for specialist legal sign-off. |

### Pass 2 Findings

| ID | Summary | Disposition | Action taken |
|---|---|---|---|
| **C1** | 14 `LAWS.bend` claims left deletion mutants and mutants 4, 9, 10 alive | **Taken** | Expanded to 28 claims with positive scope laws for every limb/venue and 24 mutants. |
| **C2–C3** | Unconfirmed index collapse; entity-level EMIR gate | **Taken** | Same fixes as Pass 1 H4 and C1. |
| **H1–H4** | EU-only relief hybrid predicate; FX shadowing EU-only; untyped TOTV; single FIRDS T+7 boolean | **Taken** | Fixed via Readings 12–13, EU-before-FX order, typed `totv_match`, and split `firds` flags. |
| **H5** | False/vacuous preconditions in `LAWS.bend` and point-date checks | **Taken** | Restated all 28 laws with full preconditions and universal date quantification. |
| **H6–H7** | Blotter `event_in_scope`, `reporting_outcome`, UTC timestamp, and `>500` constituent cap | **Taken** | Added blotter columns and lossless `<= 16`-mask deduplication in `run_model.mjs`. |
| **M1–M9, L1–L4** | `14.5.5G(4)` status, missing switches in `Readings`, rate benchmarks vs `instrument_index`, pre-2028 fractional, `--as-of` vs execution date, source citations, package/ADR blotter traps, `ExcludedFxDerivative` only when in-scope | **Taken** | Applied all fixes across `README.md`, `rule.json`, and blotter schema; added `UK MiFIR Art. 2(1)` and `RAO Art. 89` to `sources.json`. |

### Pass 3 Findings (Confirming Pass on v2)

| ID | Summary | Disposition | Action taken |
|---|---|---|---|
| **R1** | `Mar14` status resolved on first-matched limb only (pre-admission warrant / convertible / TOTV edge cases) | **Taken** | Updated `mar_14` evaluation to compute strongest status across all matching limbs (`required` > `optional_voluntary_reporting` > `optional_under_firds_safe_harbour`). |
| **R2** | Non-EU EEA venues dropped in v2 Reading 13 despite `UK MiFIR` Art. 2(1)(62)(e) | **Taken** | Restored EU/EEA scope (`eu_trading_venue` covers EU and EEA venues per Art. 2(1)(62)(e)). |
| **R3** | Ten `LAWS.bend` claims missing preconditions or witnesses for switches | **Taken** | Restated Laws 3, 4, 9, 11, 14, 19, 20, 21, 23, and 24–28 with full preconditions and witness claims. |
| **R4** | Reading 6 `false` shadowed by Reading 5 safe harbour | **Taken** | In `mar_14`, `mar14_admission_requested_optional = false` returns `required` directly without safe-harbour override. |
| **R5** | Panel 3 text contradicted Reading 13 on EU-listed options on UK shares | **Taken** | Corrected Panel 3 transition description (basis shift under default `true`; `relief` -> `required` only under `false`). |
| **R6** | Limb `(d)` FIRDS flag needed explicit attribution to referenced instrument | **Taken** | Defined `underlying_or_ref_absent_t7` explicitly as the referenced limb-(a) instrument's FIRDS record. |
| **R7–R8** | Reading 13 needed a switch; unconfirmed EU index blocked from EU-only relief under R12 | **Taken** | Added `eu_relief_blocked_by_other_uk_limb` switch and `!index_unconfirmed` guard. |
| **Quotation Check & LOW** | Three quote mismatches (`14.5.5G(4)`, `14.14.1R(7)` ellipsis, Art. 26(2) tags), `2021-01-01` bound, `unknown` T+7 mapping, CLI `--flex-*` flags | **Taken** | Fixed all 3 quotes (`check_quotations.py` passes 61/61 with `not_quotations: []`) and applied all LOW & blotter edits. |
