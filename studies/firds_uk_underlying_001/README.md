[← Back to studies](../README.md)

# Research Note 001 — FCA FIRDS UK Underlying Exposure (`2026-12-12`)

Reproducible empirical extraction, SQLite crosscheck, Bend 2 insufficiency proof, and 60-scenario counterfactual audit for **Proved Rules Empirical Research Note 001** ([full note](https://provedrules.com/research/firds-uk-underlyings)).

> [!NOTE]
> Every count in this study measures public `2026-12-12` FCA FIRDS reference-data listings—not executed trades, firm reporting obligations, or reporting breaches. Encoded legal readings in `uk_transaction_reporting_scope` carry `status: "proved"` and `reviewed_by: null` (pending independent legal review).

## Headline Findings (`2026-12-12` Snapshot)

- **Scope parsed:** `5,136,685` FCA FIRDS `<RefData>` records across `FULINS_O`, `E`, `C`, `F`, and `D` (`0` rejected) joined against `2,893` ISO 10383 MICs (`manifests/sources.json`). Across all `669,019` Eurex (`XEUR`) option records (`655,918` active), explicit 3-way `option_rca` checks confirm `0` `unknown` (`NULL`/empty), `0` `GB`, and `669,019` `non_GB` (`535,329` `single_isin`, `525,584` active).
- **Gate 1 (`64,584` `XEUR` + `GB%` decomposition):** `DE: 54,590`, `NL: 5,458`, `FR: 3,346`, `IT: 1,166`, `SE: 24`, `GB: 0` decompose into `19,890` `Sngl/ISIN` (`37` underlyings on `XLON`; `19,595` active), `44,198` `Sngl/Indx/ISIN` (`24` indices including non-UK MSCI benchmarks), and `496` `Bskt` (`NL` RCA).
- **Gate 2 (Full `XEUR` `Sngl/ISIN` sequential funnel, `SINT`/`NSPD` excluded):** Across `535,329` total / **`525,584` active** `XEUR` single-instrument options (`912` total / `896` active underlyings; `0` `GB` RCA; `0` direct UK option listings), **`478,111`** active options (**91.0%** of the `525,584` active single-instrument denominator; `484,741` total records) reference **`631`** distinct underlyings with confirmed active qualifying UK trading venues (`0` false positives in a 40-underlying stratified sample `seed=20261212`).
- **Recorded-date April 2028 (`MAR 14`) survival screen:** Of those `478,111` active contracts, **`111,378`** (`4,668` `GB`-prefixed; `106,710` non-`GB`-prefixed across `605` underlyings) are contracts passing the recorded-date `3 April 2028` survival screen (both `TermntnDt >= 2028-04-03` and `XpryDt >= 2028-04-03`; `0` missing dates). Recorded expiry and termination dates do not guarantee that a contract or its underlying UK venues remain active through April 2028.
- **Bidirectional inverse finding:** Filtering by `GB%` prefix misses **`464,851`** confirmed non-`GB` underlying options (**`458,516` active — 95.9%** of the `478,111` confirmed active nexus, including `26,069` active / `26,239` total on `XLON` `RMKT` across `31` `IE`/`JE`/`ES`/`FR`/`LU`/`XS` underlyings).
- **UK MTF/OTF venue concentration & leave-one-venue-out sensitivity (`results/uk_venue_concentration.csv`):** Only `45,664` active (`46,129` total) confirmed options rest on a UK Regulated Market (`RMKT`: `XLON`, `68` underlyings); the remaining **`432,447` active (`90.5%`; `438,612` total)** depend on UK `MLTF`/`OTFS` venues without an `XLON` `RMKT` listing. Per-MIC and leave-one-venue-out checks confirm this is not a fragile tail artefact:
  - **Major UK venue operators:** Cboe Europe (`BCXE`, `625` underlyings / `475,077` active options), Aquis Exchange (`AQXE`, `614` / `468,927`), Turquoise (`TRQX`, `613` / `465,223`), Goldman Sachs Sigma X (`SGMX`, `620` / `462,925`), Instinet BlockMatch (`XIEL`, `612` / `458,663`), London Stock Exchange (`XLON` `RMKT` + `XLOM`/`XLOX` `MLTF`, `595` / `457,695`), and TP ICAP UK MTF (`ICPM`, `577` / `445,429`).
  - **Leave-one-venue-out resilience:** Removing any single segment MIC drops `0` underlyings for 37 of 39 active UK MICs; only `IMCE` (`1` underlying / `1,016` active options) and `BMTF` (`1` / `694`) are sole venues. Across all `631` underlyings, `615` (`469,277` active options = `98.15%`) trade across **5 or more** distinct UK operating MICs.
  - **3-tier evidence sensitivity:** (a) `XLON` `RMKT` only: `45,664` (`9.55%`, `68` underlyings); (b) `XLON` `RMKT` + LSE MTF (`XLOM`/`XLOX`) + `BCXE` + `AQXE` + `TRQX`: `475,943` (**99.55%**, `626` underlyings; `476,369` / `628` adding `SGMX` and `XIEL`); (c) Full ISO 10383 UK qualifying set (`RMKT`/`MLTF`/`OTFS`): `478,111` (`100.0%`, `631` underlyings).

## `CP26/34` Q13 & `MAR 14.5.3G` T+7 Interpretive Boundary

When an EU-only derivative row is removed from FCA FIRDS under `CP26/34` Q13 (`derivative_absent`) while its UK-traded underlying remains in FIRDS:
1. **Pre-safe-harbour statutory scope (`MAR 14` Limb `(b)`):** If the firm still knows the derivative-to-underlying link from exchange/vendor static data, the instrument satisfies Limb `(b)` (`required`).
2. **Default reading (`apply_firds_t7_safe_harbour = true` checked per limb):** `MAR 14.5.3G` safe harbour applies to Limb `(b)` only where the *underlying* is absent from FIRDS after T+7 (`underlying_or_ref_absent_t7 = true`), so reporting remains `required` while the UK underlying stays in FIRDS (`results/counterfactual_matrix.csv`).
3. **Alternative reading (flagged for counsel & FCA TRUP clarification):** Under an alternative literal reading of `"Where an instrument or any underlying instrument is not present..."` (`MAR 14.5.3G`), absence of the *derivative itself* from FCA FIRDS after T+7 might permit concluding non-reportability even if the underlying remains present.

## Assurance Boundary of `formal/rca_insufficiency.bend`

`formal/rca_insufficiency.bend` is **a machine-checked information-insufficiency theorem instantiated with two instrument relationships identified in the empirical study** (`DE000F1P2C22` on Diageo `GB0002374006` vs `DE000C6JPUT0` on Ceconomy `DE000A40ZVV0`). Checked with Bend 2 and BendTT (`--verdict`), it proves that no deterministic function `f : Rca -> Scope` can match both verdicts under the simplified direct/immediate-underlying model in that file. It does **not** formally prove legal correctness of `MAR 14` interpretations, validity of FIRDS XML extraction, or full semantic equivalence with `rules/uk_transaction_reporting_scope`.

## Reproduce Locally

Code, SQL queries, Bend 2 proof, and derived CSV outputs are MIT-licensed; raw FCA FIRDS (`FULINS_*`) and ISO 10383 MIC source files are fetched directly from their publishers into an external cache directory (default `/tmp/firds_20261212/`) under their respective source terms.

- **SQL aggregation verification vs. end-to-end replication:** Running `crosscheck.sql` verifies the SQLite aggregation and venue joins inside `firds_20261212.sqlite`. End-to-end replication from raw archives runs `firds_verify.py --fetch` (verified against `manifests/sources.json` SHA-256 digests) or independent streaming XML checks (`xml.etree.ElementTree`) directly on the `FULINS_*.zip` files.

```bash
# 1. Fetch 2026-12-12 FCA FIRDS + ISO 10383 MIC archives and run SQLite verification
python3 studies/firds_uk_underlying_001/scripts/firds_verify.py --fetch

# 2. Run standalone SQL crosschecks (RCA split, sequential funnel, April 2028 audit, venue concentration)
sqlite3 -header -column /tmp/firds_20261212/firds_20261212.sqlite < studies/firds_uk_underlying_001/sql/crosscheck.sql

# 3. Check the standalone Bend 2 single-field RCA insufficiency proof (DE000F1P2C22 vs DE000C6JPUT0)
bend studies/firds_uk_underlying_001/formal/rca_insufficiency.bend --verdict

# 4. Run the 60-scenario regime/method/FIRDS-availability counterfactuals against uk_transaction_reporting_scope
node studies/firds_uk_underlying_001/scripts/run_counterfactuals.mjs
```

## Directory Contents

- `CITATION.cff` — Citation metadata.
- `manifests/sources.json` — Archive & streaming XML SHA-256 hashes and record counts (`5,136,685` parsed, `0` rejected).
- `scripts/firds_verify.py` & `sql/crosscheck.sql` — Streaming XML extraction and standalone SQL verification (3-way RCA check, sequential funnel, April 2028 survival audit, UK venue concentration & 3-tier sensitivity).
- `formal/rca_insufficiency.bend` & `formal/README.md` — Standalone Bend 2 information-insufficiency theorem instantiated on `DE000F1P2C22` and `DE000C6JPUT0`.
- `scripts/run_counterfactuals.mjs` — Portable Node runner producing `results/counterfactual_matrix.{json,csv}`.
- `results/*.csv` — Committed empirical outputs (`rca_distribution.csv`, `population_funnel.csv`, `bidirectional_matrix.csv`, `uk_venue_concentration.csv`, `sample_adjudication.csv`, `counterfactual_matrix.csv`).
