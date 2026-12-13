# Third-Party Notices and Licensing Boundary

This replication package distinguishes three licensing boundaries:

## 1. Proved Rules Code, Formal Proof, and Derived Statistical Tables — MIT Licence

Unless noted otherwise below, the software scripts, SQL verification queries, Bend 2 formal model and proof (`formal/rca_insufficiency.bend`), `uk_transaction_reporting_scope` rule kernel and metadata, and derived numerical/count CSV tables are licensed under the **MIT License** (see top-level [`LICENSE`](../../LICENSE)).

Specifically for ISO 10383 fields: `results/uk_venue_concentration.csv` and `results/uk_operating_mic_concentration.csv` retain only ISO 10383 Market Identifier Codes (`MIC`, `operating_mic`, and category codes `RMKT`/`MLTF`/`OTFS`) and omit ISO descriptive `market_name` and `legal_entity_name` text strings so no ISO descriptive directory text is redistributed under MIT.

## 2. Companion Research Paper & Print PDF — CC BY 4.0

**Proved Rules Empirical Research Note 001: Beyond Upcoming RCA — Cross-Jurisdictional Underlying Exposure in FCA FIRDS** (`10.5281/zenodo.25153156`, author: James Nash — Proved Rules) is licensed under **Creative Commons Attribution 4.0 International (CC BY 4.0)** (`https://creativecommons.org/licenses/by/4.0/`).

## 3. Excluded Third-Party Reference Datasets

Raw **FCA FIRDS** full reference-data archives (`FULINS_*.zip` / `.xml`) and the raw **ISO 10383 MIC** register (`ISO10383_MIC.csv`) are **not redistributed** in this repository or Zenodo deposit:

- **FCA FIRDS:** Published by the Financial Conduct Authority (`https://www.fca.org.uk/markets/transaction-reporting/instrument-reference-data`).
- **ISO 10383 MIC:** Published by the ISO 20022 Registration Authority / S.W.I.F.T. SC (`https://www.iso20022.org/sites/default/files/2020-02/ISO10383_Terms_of_use.pdf`). Note that the publisher's `ISO10383_MIC.csv` URL is not date-versioned; exact byte-for-byte replication of the `2026-12-12` snapshot requires the historical `ISO10383_MIC.csv` matching the pinned SHA-256 digest in [`manifests/sources.json`](./manifests/sources.json).
- Public instrument identifiers (`ISIN`, `FullNm`, `CfiCd`) appearing as representative sample rows in `results/sample_adjudication.csv` and `results/raw_xml_spot_check.csv` reflect factual FCA FIRDS fields required for verification of the published witnesses and sample table.
