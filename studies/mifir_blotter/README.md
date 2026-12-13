[← Back to Studies](../README.md) · [← Back to README](../../README.md)

# UK MiFIR & FCA MAR 14 transaction reporting

The [UK transaction reporting scope rule](../../rules/uk_transaction_reporting_scope/) checks
whether a financial instrument falls within UK transaction reporting on a given UTC
execution date across three periods: current UK MiFIR Article 26(2), temporary FCA
PS26/15 supervisory relief (3 August 2026 to 2 April 2028), and the 3 April 2028 FCA
Handbook MAR 14 cutover (assuming HM Treasury repeals statutory UK MiFIR Article 26(2)).
It exposes **9 switchable legal readings** over 69 proved claims, 46 worked examples and
36 planted mistakes, all refused (`reviewed_by: null`, not legal advice).

## 4-panel whole-book blotter audit

Both the [browser workspace](https://provedrules.com/uk-transaction-reporting-scope) and
the local multi-core runner [`run.mjs`](run.mjs)
audit a normalised 31-column trade blotter CSV (or a seeded synthetic book) with zero
trade-data egress, producing four panels (plus `exceptions.csv` and `summary.md`):

1. **Panel 1 — Live reconciliation (UTC execution date):** Compares what UK rules require
   against what was reported to an ARM or the FCA, surfacing candidate missed reports (such
   as Market Watch 65 multi-layer immediate-underlying blind spots, broken out between
   pre-window/unrelieved missed reports and trade-date-eligible flexibility cases), candidate
   over-reports (such as deep-underlying traps), excluded non-reportable events (such as
   repos/SFTs), `enrichment_incomplete` holds for `'unknown'` tri-state inputs, and FCA FIRDS
   `Upcoming RCA` / T+7 / legacy ESMA 2017 TOTV flags. On the 10,000-trade synthetic book
   (`seed 2026`, planted rates rather than market prevalence): `995` candidate missed reports
   (`995` unrelieved on trade date; all `995` MW65 chains), `1,510` candidate over-reports
   (`810` MW65 inverse traps), and `126` excluded events still reported.
2. **Panel 2 — Constant-facts rule replay: Temporary FCA relief (PS26/15, 3 Aug 2026–2 Apr 2028):**
   Replays the normalized facts at `2026-09-01` (without modelling contract expiry or mid-life
   FIRDS updates) to separate trades eligible for supervisory flexibility (`1,633` / `17.0%`:
   `990` EU-only and `643` UK EMIR FX via the proved kernel EMIR gate) from FX and crypto
   red flags that must still be reported (`403` FX trades without UK EMIR cover — `133` non-EMIR
   UK branch and `270` EMIR same-trade match missing — plus `554` cryptoasset derivatives).
3. **Panel 3 — Constant-facts rule replay: 3 April 2028 cutover (MAR 14):** Replays the same
   normalized facts onto `2028-04-03`: `3,516` trades leave scope (grouped into mutually
   exclusive buckets: `990` direct EU-only, `995` OTC on EU underlyings, `485` Gibraltar-only,
   `1,046` FX derivatives, `0` mixed/other), `816` synthetic EU-listed options on UK shares
   stay reportable under a shifted legal trigger (Limb A → Limb B via the underlying UK share),
   and `812` legacy ESMA 2017 OTC TOTV rows require re-testing under MAR 14.5.4G.
4. **Panel 4 — 9 legal readings sensitivity:** Flips each of the 9 unresolved readings (e.g.,
   Reading 7 on whether MTFs/OTFs operated by overseas firms from a UK establishment count
   pre-2028) live from the active reading set, splitting status changes from basis-only changes
   across Panels 2 and 3.

Separately from the synthetic `seed 2026` book above, inspection of the FCA FIRDS
reference-data snapshot (`FULINS_O_20261212_01of02` / `02of02`) found `64,584` `XEUR`
option **candidate reference-data records** carrying a `GB`-prefixed underlying ISIN
(including contracts referencing UK shares such as HSBC, Diageo and Rio Tinto), of which
`54,590` carry `RlvntCmptntAuthrty = DE` (`5,458` `NL`, `3,346` `FR`, `1,166` `IT`, `24`
`SE`) and `0` carry `GB`. Filtering solely on FCA `Upcoming RCA = GB` therefore drops all
such candidate contracts; however, those counts reflect candidate reference-data records
only — a `GB`-prefixed underlying ISIN does **not** by itself establish an active
qualifying UK trading venue relationship or a reportable trade without dated underlying
venue resolution.

Run the blotter audit locally across all CPU cores (from the repository root):

```bash
node studies/mifir_blotter/run.mjs --synthetic --size 10000 --seed 2026 --cores all
node studies/mifir_blotter/run.mjs --csv your_blotter.csv --cores all --out out/
node studies/mifir_blotter/run.mjs --csv your_blotter.csv --readings-json '{"uk_overseas_mtf_otf_pre_2028":true}' --cores all --out out/
```

## 4-stage reporting pipeline and proved boundary

The [4-stage pipeline walkthrough](https://provedrules.com/uk-transaction-reporting-pipeline)
shows how raw trading and reference data flow into the proved scope rule and where the
formal proof boundary sits:

- **Stage 1 — Extracts & reference data** *(deterministic, not proved)*: OMS/FIX trade
  extracts, entity master, FCA/ESMA FIRDS snapshots, and a dated MIC register dropping
  systematic internaliser (SI) firm MIC rows per Market Watch 70.
- **Stage 2 — Completeness & excluded events** *(deterministic, tested, not proved)*:
  Tri-state enrichment (`true` / `false` / `unknown`) halts at `enrichment_incomplete` when
  a required lookup is missing instead of silently returning `not_required`, and screens out
  non-reportable events such as commercial repos under RTS 22 Art. 2(5)(a) / MAR 14.2.4R(1).
- **Stage 3 — Instrument scope** *(proved model `uk_transaction_reporting_scope.mjs` via
  tested JS wrapper `run_model.mjs`)*: Evaluates normalised facts side by side on the
  execution date and projected onto `2028-04-03` under the active legal readings.
- **Stage 4 — Reconciliation** *(deterministic, tested, not proved)*: Reconciles all 9 scope
  states (the 8 kernel statuses plus Stage 2's `enrichment_incomplete`, alongside
  `excluded_sft_pre_kernel`) against ARM or FCA report status (`accepted`, `pending`,
  `rejected`, `no_report_found`).

What the open MIT rule leaves out (entity exemptions beyond UK EMIR status, full RTS 22 /
MAR 14.2.4R event exclusions, CSSR/branch attribution, populating the 65/52 XML report fields,
and live OMS/FIRDS/EMIR connectors) is listed in [`rules/uk_transaction_reporting_scope/rule.json`](../../rules/uk_transaction_reporting_scope/rule.json).
