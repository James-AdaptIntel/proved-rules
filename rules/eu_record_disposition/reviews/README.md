# Outside reviews

This folder records external model and specialist reviews for `rules/eu_record_disposition/`.

## Automated second-model audit (`fable-5-2-build`, 11 December 2026)

A 3-pass adversarial audit against the full primary texts in `sources.json`, the Bend 2 model/proofs, and the `the-rules-site` preview UI was run using Anthropic `claude-fable-5-2` (`effort="high"`, 188,454 cached input tokens; logged in [`fable-5-2-build/`](fable-5-2-build/)):

- **Pass 1 (`fable-5-2-build/pass1_legal.md`):** EU Institutional & Data Protection Legal Auditor (Reg. 2018/1725, Reg. 354/83 as amended by 1700/2003 and 2015/496, EIB Q&A page & Data Protection Statement).
- **Pass 2 (`fable-5-2-build/pass2_formal_security.md`):** Formal Verification (Bend 2 / Lean 4) & Application Security Auditor.
- **Pass 3 (`fable-5-2-build/pass3_institutional_ux.md`):** EIB Records Management & OpenText Extended ECM Architect.

Every confirmed legal, formal-proof, wrapper, and UI finding was cross-checked directly against primary texts and fixed in Batch B (`MODEL.bend`, `LAWS.bend`, `PROOF.bend`, `run_model.mjs`, `rule.json`, `examples.json`, `test_model.py`, `mistakes.py`, `README.md`) and Batch A (`the-rules-site` preview), re-verified in Bend 2.0.40, Lean 4.34.0 (`--verdict`), `check.py`, and `check_quotations.py` (51/51 verbatim quotations). Dispositions and remaining open items are recorded in [`../challenges.json`](../challenges.json).

**Human specialist legal review status:** `reviewed_by: null` (no human EU data protection or EU archival law specialist has signed off on the readings yet).

## Readings queued for human specialist review (priority order)

1. **Operational holds suspending 30-year HAEU opening (`holds_block_public_opening`) & EIB Reg. 354/83 basis:** Whether ECA/OLAF/legal-claim holds should freeze 30+ year opening (vs Reg. 354/83 Art. 8(1) subpara. 2 copy-deposit and Reg. 2018/1725 Art. 25(4) archival derogations), and the legal basis for EIB deposit (Reg. 354/83 Art. 1(1) vs 2005 Convention / 2023 FPA).
2. **Creation-date clock vs EIB file-closure prerequisite (`open_file_blocks_archival_opening`):** Whether open selected archival files aged 30+ stay `RETAIN_ACTIVE` (EIB DPS s. 9) or enter the Reg. 354/83 Art. 1(1) opening gate.
3. **Proactive mandatory erasure vs periodic review (`expiry_requires_erasure`) & Art. 13 de-identification:** Whether schedule expiry on `not_selected` personal data immediately mandates `DELETE_REQUIRED_1725` or triggers a Recital (20) periodic review (`REVIEW_PERIODIC_1725`).
4. **Pre-30 closed archives inside operational retention (`archive_wait_for_retention`):** Whether `< 30` year selected archives enter `ARCHIVE_RETAIN_INTERNAL` immediately on closure or stay `RETAIN_ACTIVE` until operational `retention_years` elapses (never delaying year 30).
5. **Four-way 30-year opening clearance & Art. 8(1) copy-deposit (`Clearance`):** Whether distinguishing `ARCHIVE_REVIEW_REQUIRED`, `ARCHIVE_WITHHOLD_EXCEPTION`, `ARCHIVE_PARTIAL_ACCESS_COPY`, and `ARCHIVE_OPEN_DEPOSIT_HAEU` requires an additional copy-deposit verdict under Reg. 354/83 Art. 8(1) second subparagraph.
