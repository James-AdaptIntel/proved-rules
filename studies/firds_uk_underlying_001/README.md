[← Back to studies](../README.md)

# Research Note 001 — FCA FIRDS UK Underlying Exposure (`2026-12-12`)

Reproducible empirical extraction, SQLite crosscheck, Bend 2 insufficiency proof, and 60-scenario counterfactual audit for **Proved Rules Empirical Research Note 001** ([full note & PDF](https://provedrules.com/research/firds-uk-underlyings)).

> [!NOTE]
> Every count in this study measures public `2026-12-12` FCA FIRDS reference-data listings—not executed trades, firm reporting obligations, or reporting breaches. Encoded legal readings in `uk_transaction_reporting_scope` carry `status: "proved"` and `reviewed_by: null` (pending independent legal review).

## Headline Findings (`2026-12-12` Snapshot)

- **Scope parsed:** `5,136,685` FCA FIRDS `<RefData>` records across `FULINS_O`, `E`, `C`, `F`, and `D` (`0` rejected) joined against `2,893` ISO 10383 MICs (`manifests/sources.json`).
- **Gate 1 (`64,584` `XEUR` + `GB%` decomposition):** `DE: 54,590`, `NL: 5,458`, `FR: 3,346`, `IT: 1,166`, `SE: 24`, `GB: 0` decompose into `19,890` `Sngl/ISIN` (`37` underlyings on `XLON`), `44,198` `Sngl/Indx/ISIN` (`24` indices including non-UK MSCI benchmarks), and `496` `Bskt` (`NL` RCA).
- **Gate 2 (Full `XEUR` `Sngl/ISIN` funnel, `EXISTS`-deduplicated, `SINT`/`NSPD` excluded):** Across `535,329` `XEUR` single-instrument options (`0` `GB` RCA, `0` direct UK option listings), **`478,111`** active options on `2026-12-12` reference **`631`** distinct underlyings with confirmed active qualifying UK trading venues (`111,378` surviving past `2028-04-03`; `46,129` on UK Regulated Market `XLON` across `68` underlyings; `0` false positives in a 40-underlying stratified sample `seed=20261212`).
- **Bidirectional inverse finding:** Filtering by `GB%` prefix misses **`464,851`** confirmed non-`GB` underlying options (`458,516` active — **95.9%** of the confirmed active single-instrument nexus, including `26,239` on `XLON` `RMKT` across `31` `IE`/`JE`/`ES`/`FR`/`LU`/`XS` underlyings).

## Reproduce Locally

Code, SQL queries, Bend 2 proof, and synthetic results are MIT-licensed; raw FCA FIRDS (`FULINS_*`) and ISO 10383 MIC source files are fetched directly from their publishers into an external cache directory (default `/tmp/firds_20261212/`) under their respective source terms.

```bash
# 1. Fetch 2026-12-12 FCA FIRDS + ISO 10383 MIC archives and run SQLite verification
python3 studies/firds_uk_underlying_001/scripts/firds_verify.py --fetch

# 2. Run standalone boring SQL crosschecks directly against the generated SQLite DB
sqlite3 /tmp/firds_20261212/firds_20261212.sqlite < studies/firds_uk_underlying_001/sql/crosscheck.sql

# 3. Check the standalone Bend 2 single-field RCA insufficiency proof (DE000F1P2C22 vs DE000C6JPUT0)
bend studies/firds_uk_underlying_001/formal/rca_insufficiency.bend --verdict

# 4. Run the 60-scenario regime/method/FIRDS-availability counterfactuals against uk_transaction_reporting_scope
node studies/firds_uk_underlying_001/scripts/run_counterfactuals.mjs
```

## Directory Contents

- `CITATION.cff` — Citation metadata.
- `manifests/sources.json` — Archive & streaming XML SHA-256 hashes and record counts (`5,136,685` parsed, `0` rejected).
- `scripts/firds_verify.py` & `sql/crosscheck.sql` — Streaming XML extraction and standalone `EXISTS` SQL verification.
- `formal/rca_insufficiency.bend` & `formal/README.md` — Standalone Bend 2 proof that no deterministic classifier `f : Rca -> Scope` matches `MAR 14` scope across `DE000F1P2C22` and `DE000C6JPUT0`.
- `scripts/run_counterfactuals.mjs` — Portable Node runner producing `results/counterfactual_matrix.{json,csv}`.
- `results/*.csv` — Committed empirical outputs (`rca_distribution.csv`, `population_funnel.csv`, `bidirectional_matrix.csv`, `sample_adjudication.csv`, `counterfactual_matrix.csv`).
