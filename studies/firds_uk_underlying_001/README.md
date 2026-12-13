[← Back to studies](../README.md)

# Proved Rules Empirical Research Note 001: Beyond Upcoming RCA — Cross-Jurisdictional Underlying Exposure in FCA FIRDS

**DOI:** [`10.5281/zenodo.25153156`](https://doi.org/10.5281/zenodo.25153156) · **Author & Publisher:** James Nash — **Proved Rules** ([full interactive study](https://provedrules.com/research/firds-uk-underlyings))

Reproducible empirical extraction, SQLite crosscheck, standalone raw-XML spot check, Bend 2 insufficiency proof, and 60-scenario counterfactual audit for the `2026-12-12` FCA FIRDS snapshot.

> [!NOTE]
> All empirical option-population counts in this study measure public `2026-12-12` FCA FIRDS reference-data observations—not executed trades, live trading volume, firm reporting obligations, or reporting breaches. Encoded legal readings in `uk_transaction_reporting_scope` carry `status: "proved"` and `reviewed_by: null` (pending independent external counsel review).

## Headline Findings (`2026-12-12` Snapshot)

- **Scope parsed:** `5,136,685` FCA FIRDS `<RefData>` records across the 8 selected `FULINS` full-reference-data archives (`O`, `E`, `C`, `F`, `D`; `0` rejected; `363,239,975` archive bytes) joined against `2,893` ISO 10383 MICs (`manifests/sources.json`). Across all `669,019` Eurex (`XEUR`) option records (`655,918` active-on-snapshot), explicit zero-filled 3-way `option_rca` checks confirm `0` `unknown` (`NULL`/empty), `0` `GB`, and `669,019` `non_GB` (`535,329` `single_isin`, `525,584` active-on-snapshot).
- **Complete 4-way `XEUR` XML structure decomposition (`669,019` records):** `535,329` single-instrument (`Sngl/ISIN`), `130,830` single-index (`Sngl/Indx`), `2,538` basket (`Bskt`), and `322` `other / unclassified` (records lacking a recognised `Sngl/ISIN`, `Sngl/Indx`, or `Bskt` XML structure), reconciling to `669,019` exact. Note that `firds_verify.py` performs streaming `xml.etree.ElementTree.iterparse` extraction with `0` rejected records rather than full XSD schema validation.
- **Gate 1 (`64,584` `XEUR` + `GB%` decomposition):** `DE: 54,590`, `NL: 5,458`, `FR: 3,346`, `IT: 1,166`, `SE: 24`, `GB: 0` decompose into `19,890` `Sngl/ISIN` (`37` underlyings on `XLON`; `19,595` active-on-snapshot), `44,198` `Sngl/Indx/ISIN` (`2,304` `FTSE 100` + `41,894` options referencing `23` `MSCI` indices), and `496` `Bskt` (`NL` RCA).
- **Gate 2 (Full `XEUR` `Sngl/ISIN` sequential funnel, `SINT`/`NSPD` excluded):** Across `535,329` total / **`525,584` active-on-snapshot** `XEUR` single-instrument options (`912` total / `896` active underlyings; `0` `GB` RCA; `0` direct UK option venue rows), **`478,111`** active-on-snapshot options (**90.97%** of `525,584`; `484,741` total records across `11` EU/EEA Upcoming RCAs in `results/active_confirmed_rca_distribution.csv`) reference **`631`** distinct underlying instruments (shares, ETFs, and ETCs) with active-on-snapshot qualifying UK venue observations under our operational ISO 10383 proxy (`ISO COUNTRY CODE = 'GB'`, `STATUS = 'ACTIVE'`, `RMKT`/`MLTF`/`OTFS`, treating omitted/`NULL` `TermntnDt` bounds as open-ended; `30/30` positive internal SQLite consistency checks in a seeded `40`-underlying stratified inspection sample (`30` positive + `10` negative/unresolved controls) published in `results/sample_adjudication.csv` for manual inspection with no independent external adjudication performed; `8/8` verbatim raw-XML vs. SQLite match in `scripts/spot_check_xml.py`; `0` active `single_isin` options past `XpryDt` or missing `TermntnDt`; `11,873` inactive `XEUR` records past `XpryDt`).
- **Recorded-date April 2028 (`MAR 14`) screen (`results/population_funnel.csv` stage `09b`):** Of those `478,111` active-on-snapshot options, **`111,378`** (`4,668` `GB`-prefixed; `106,710` non-`GB`-prefixed across `605` underlyings) have both `TermntnDt >= 2028-04-03` and `XpryDt >= 2028-04-03` (`0` missing dates). Recorded expiry and termination dates do not guarantee future trading or venue continuity through April 2028.
- **Bidirectional inverse finding:** Filtering by `GB%` underlying-ISIN prefix misses **`464,851`** confirmed non-`GB` underlying options (**`458,516` active-on-snapshot — 95.9%** of `478,111`, including `26,069` active / `26,239` total on `XLON` `RMKT` across `31` `IE`/`JE`/`ES`/`FR`/`LU`/`XS` underlyings).
- **UK MTF/OTF venue concentration & leave-one-operator-out sensitivity (`results/uk_venue_concentration.csv`, `results/uk_operating_mic_concentration.csv`):** Only `45,664` active-on-snapshot (`46,129` total) confirmed options rest on a UK Regulated Market (`RMKT`: `XLON` is the sole observed contributor, `68` underlyings); the remaining **`432,447` active-on-snapshot (`90.45%`; `438,612` total)** depend on UK `MLTF`/`OTFS` observations without `XLON` `RMKT`:
  - **Major UK venue operators (`results/uk_operating_mic_concentration.csv`):** Cboe Europe (`BCXE`, `625` underlyings / `475,077` active options), Aquis Exchange (`AQXE`, `614` / `468,927`), Turquoise (`TRQX`, `613` / `465,223`), Goldman Sachs Sigma X (`SGMX`, `620` / `462,925`), Instinet BlockMatch (`XIEL`, `612` / `458,663`), LSE plc (`XLON` `RMKT` + `XLOM`/`XLOX` `MLTF`, `595` / `457,695`), and TP ICAP UK MTF (`ICPM`, `577` / `445,429`).
  - **Leave-one-venue-out resilience:** Removing any single segment MIC drops `0` underlyings for 37 of 39 active UK MICs; only `IMCE` (`1` underlying / `1,016` active options) and `BMTF` (`1` / `694`) are sole venues. Across all `631` underlyings, `615` (`469,277` active options = `98.15%`) have observations across **5 or more** distinct UK operating MICs (noting operating MICs identify distinct venue operators in ISO 10383 rather than corporate-group consolidation); within the **`563` non-`RMKT` underlyings** (`432,447` active options), **`548`** (`423,957` active options = **`98.04%`**) likewise appear across **5 or more** distinct UK operating MICs (`320` on `7` and `254` on `8`–`12` overall).
  - **3-tier evidence sensitivity:** (a) Observed UK `RMKT` (`XLON`): `45,664` (`9.55%`, `68` underlyings); (b) `XLON` `RMKT` + LSE MTF (`XLOM`/`XLOX`) + `BCXE` + `AQXE` + `TRQX`: `475,943` (**99.55%**, `626` underlyings; `476,369` / `628` adding `SGMX` and `XIEL`); (c) Full ISO 10383 UK qualifying proxy (`RMKT`/`MLTF`/`OTFS`): `478,111` (`100.00%`, `631` underlyings).
- **Counterfactual matrix (`results/counterfactual_matrix.{json,csv}`):** `60` counterfactual scenario rows (`51` kernel-backed scenario rows in `uk_transaction_reporting_scope` and `9` `non_kernel_shortcut` rows using `method_or_scenario = rca_only_shortcut`; `83` total kernel invocations including degraded-path and Reading 5 sensitivity checks; `16` distinct kernel evaluations across the `24` FIRDS-removal rows since `both_present` ≡ `within_t7` and `both_absent` ≡ `after_t7` at kernel input level; Stage 2 completeness labels are stipulated FIRDS-availability scenarios rather than an executed enrichment pipeline), evaluating Diageo (`DE000F1P2C22`, exp. `2026-12-18`, short-dated static counterfactual) and Ceconomy (`DE000C6JPUT0`, exp. `2026-12-18`, short-dated static control) alongside Shell (`DE000F3CNNG6`, exp. `2030-12-20`, passing the recorded-date April 2028 screen) under fixed `2026-12-12` relationships.

## `CP26/34` Q13 & `MAR 14.5.3G` T+7 Interpretive Boundary

When an EU-only derivative row is removed from FCA FIRDS under `CP26/34` Q13 (`derivative_absent`) while its UK-traded underlying remains in FIRDS:
1. **Pre-safe-harbour statutory scope (`MAR 14` Limb `(b)`):** If the firm still knows the derivative-to-underlying link from exchange/vendor static data, the instrument satisfies Limb `(b)` (`required` under our model).
2. **Default reading (`apply_firds_t7_safe_harbour = true` checked per limb):** Under our default per-limb model (`results/counterfactual_matrix.csv`), `MAR 14.5.3G` safe harbour applies to Limb `(b)` only where the *underlying* is absent from FIRDS after T+7 (`underlying_or_ref_absent_t7 = true`), so modelled Limb `(b)` output remains `required` while the UK underlying stays in FIRDS. *(Toggling `Reading 5 = false` in Section 6.2 disables the safe harbour entirely rather than executing the alternative derivative-absent reading.)*
3. **Alternative reading (open question for external counsel & FCA TRUP):** Under an alternative literal reading of `"Where an instrument or any underlying instrument is not present..."` (`MAR 14.5.3G`), continued absence of the *derivative itself* from FCA FIRDS after T+7 may permit concluding non-reportability even if the underlying remains present.

## Assurance Boundary of `formal/rca_insufficiency.bend`

`formal/rca_insufficiency.bend` is **a machine-checked information-insufficiency theorem instantiated with two empirical instrument relationships** (`DE000F1P2C22` on Diageo `GB0002374006` vs `DE000C6JPUT0` on Ceconomy `DE000A40ZVV0`, both expiring `2026-12-18` and evaluated counterfactually). Checked with Bend 2 and BendTT (`--verdict`), it proves that no deterministic function `f : Rca -> Scope` can match both verdicts under the simplified direct/immediate-underlying model in that file. It does **not** formally prove legal correctness of `MAR 14` interpretations, validity of FIRDS XML extraction, or full semantic equivalence with `rules/uk_transaction_reporting_scope`.

## Reproduce Locally & Licensing Boundary

Code, SQL queries, Bend 2 proof, and derived numerical tables are **MIT-licensed**; companion Research Note 001 prose and PDF are licensed under **CC BY 4.0** (see [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md)). Raw FCA FIRDS (`FULINS_*`) and ISO 10383 MIC source archives remain governed by their publisher terms; `results/uk_venue_concentration.csv` and `results/uk_operating_mic_concentration.csv` omit ISO descriptive `market_name`/`legal_entity_name` text strings. Raw archives are cached in an external directory (default `~/.cache/proved-rules/firds_20261212/`) outside git. Note that the ISO 10383 MIC CSV URL (`ISO10383_MIC.csv`) is not date-versioned by the publisher; exact historical replication requires the `ISO10383_MIC.csv` matching the pinned SHA-256 digest in `manifests/sources.json` (a newer `--fetch` download after an ISO update will fail fail-closed verification — a deliberate digest failure, not permission to pass `--write-manifest`). Tested toolchain: **Python 3.12+**, **SQLite 3**, **Node >= 18**, and **`bend 2.0.41`**.

The standalone Zenodo replication archive packages this study directory together with root `index.mjs`, `package.json`, `LICENSE`, `lib/{envelope,schema}.mjs`, and `rules/uk_transaction_reporting_scope/` so all commands below run cleanly from an extracted ZIP without external checkout dependencies.

- **SQL aggregation verification vs. end-to-end replication:** Running `crosscheck.sql` verifies the SQLite aggregation and venue joins inside `firds_20261212.sqlite` (`--skip-db` exports CSVs from an existing DB without re-verifying source archives). End-to-end replication from raw archives runs `firds_verify.py` (fail-closed against `manifests/sources.json` for all 9 sources) and `scripts/spot_check_xml.py` (`8/8` independent `xml.etree.ElementTree.iterparse` check across `FULINS_O` and `FULINS_E` ZIP archives, verifying `raw_xml_total_obs > 0` and full active non-UK MIC sets including Ceconomy's `TWEM(NL),XEMA(DE)`).

```bash
# 1. Fetch (if missing) & stream-parse 2026-12-12 FCA FIRDS + ISO 10383 MIC archives, verifying SHA-256 against manifests/sources.json
python3 studies/firds_uk_underlying_001/scripts/firds_verify.py --fetch

# 2. Run independent raw-XML vs SQLite 8-underlying spot check
python3 studies/firds_uk_underlying_001/scripts/spot_check_xml.py

# 3. Run standalone SQL crosschecks (RCA split, 4-way kind, funnel, April 2028 audit, segment & operating-MIC sensitivity)
sqlite3 -header -column ~/.cache/proved-rules/firds_20261212/firds_20261212.sqlite < studies/firds_uk_underlying_001/sql/crosscheck.sql

# 4. Check the standalone Bend 2 single-field RCA insufficiency proof (DE000F1P2C22 vs DE000C6JPUT0)
bend studies/firds_uk_underlying_001/formal/rca_insufficiency.bend --verdict

# 5. Run the 60-row regime/method/FIRDS-availability counterfactuals (51 kernel-backed + 9 non_kernel_shortcut baselines)
node studies/firds_uk_underlying_001/scripts/run_counterfactuals.mjs
```

## Directory Contents

- `CITATION.cff` — CFF 1.2.0 citation metadata (`Nash, James`, `Proved Rules`, DOI `10.5281/zenodo.25153156`, MIT code + CC BY 4.0 report).
- `THIRD_PARTY_NOTICES.md` — Licensing split (MIT code/proof/tables, CC BY 4.0 report, excluded FCA/ISO raw files & ISO strings).
- `manifests/sources.json` — Archive & streaming XML SHA-256 hashes and record counts (`5,136,685` parsed, `0` rejected, `363,239,975` archive bytes).
- `scripts/firds_verify.py` & `sql/crosscheck.sql` — Manifest-verified streaming XML extraction and standalone SQL verification (zero-filled 3-way RCA check, 4-way `underlying_kind` reconciliation, sequential funnel + Stage `09b`, April 2028 survival audit, UK segment & operating-MIC concentration & 3-tier sensitivity, and Section 7 supplemental checks).
- `scripts/spot_check_xml.py` — Independent raw-XML (`xml.etree.ElementTree.iterparse`) vs. SQLite 8-underlying spot check (`results/raw_xml_spot_check.csv`).
- `formal/rca_insufficiency.bend` & `formal/README.md` — Standalone Bend 2 information-insufficiency theorem instantiated on `DE000F1P2C22` and `DE000C6JPUT0`.
- `scripts/run_counterfactuals.mjs` — Portable Node runner (enforcing published kernel SHA-256 digests) producing `results/counterfactual_matrix.{json,csv}`.
- `results/*.csv` & `results/*.json` — Committed empirical outputs (`rca_distribution.csv`, `active_confirmed_rca_distribution.csv`, `population_funnel.csv`, `bidirectional_matrix.csv`, `uk_venue_concentration.csv`, `uk_operating_mic_concentration.csv`, `sample_adjudication.csv`, `raw_xml_spot_check.csv`, `counterfactual_matrix.csv`, `counterfactual_matrix.json`).
