# Mode 4 — Confirming Pass: Post-Fix Audit (`uk_transaction_reporting_scope`)

You are conducting a Mode 4 confirming pass on `rules/uk_transaction_reporting_scope` after applying fixes from the 2-pass Mode 2 build audit (`reviews/build-audit/`).

## Auditor Contract
- Work strictly from the attached updated files and primary sources (`sources.json`). If a needed file or provision is missing, name it and mark dependent findings blocked.
- Include a **`Leads (unverified, from memory)`** section.
- Split any remaining concrete issues into **Valid-input findings** and **Refusal findings**, each citing exact provision text and numbers.
- Omit style advice and feature requests. Always list the **5 hardest edge cases checked**.

## Prior Audit Dispositions to Confirm
1. **Pass 1 V3 & Pass 2 V1 (Taken -> `MODEL.bend`, `oracle.py`, `LAWS.bend`, `PROOF.bend`, `mistakes.py`, `examples.json`, `README.md`):**
   - `continuing_nexus_all` now includes `underlying_index_unconfirmed(u)` so an EU-listed derivative on an unconfirmed `instrument_index` blocks EU-only relief under default `eu_relief_blocked_by_other_uk_limb = true`, while still allowing relief when `eu_relief_blocked_by_other_uk_limb = false`.
   - Added `Law 30` (`unconfirmed_index_blocks_eu_relief_default`), matching mutant, and worked example.
2. **Pass 1 V6 (Taken -> `MODEL.bend`, `oracle.py`, `LAWS.bend`, `PROOF.bend`, `mistakes.py`, `examples.json`, `README.md`):**
   - Threaded `uk_overseas_mtf_otf_pre_2028` (`os_pre28`) into `cont_qualifies` and `has_continuing_nexus` (`MODEL.bend`) and `_has_unrelieved_nexus_pre2028` (`oracle.py`) so Reading 7 is consistent across strict scope and continuing nexus.
   - Added `Law 31` (`cont_qualifies_respects_reading_7`), matching mutant, and worked example.
3. **Pass 2 F1/F4/F7/D1/D3 & Pass 1 Slips (Taken -> `LAWS.bend`, `PROOF.bend`, `mistakes.py`, `examples.json`, `README.md`, `differential.py`):**
   - Added `Law 29` (`firds_t7_safe_harbour_positive` for `OptionalUnderFirdsSafeHarbour`), matching mutant, and worked example (pinning `non_frac_flags` so an active Art. 89 UK fractional right still takes priority when `ref_abs = false`).
   - Deduplicated `examples.json` confirmed-zero case and corrected Case 1's Market Watch 65 attribution.
   - Fixed `README.md` Reading 4 (`Commencement C` vs draft `MAR TP 5.1.4G` and `2026-07-31` T+1 edge), Reading 7, Reading 9 (`PS26/15 para. 3.36` verbatim quote), Reading 13, and `Claims proved about the rule` FIRDS wording.
   - Fixed Mutant 9 trailing comma in `mistakes.py` and expanded `differential.py` date weighting, malformed element checks, and a 2,000-constituent boundary case.
4. **Held Items (`challenges.json` id 9):**
   - `rule.json` `oneOf`/`pattern` (`R1`): `lib/schema.mjs` intentionally excludes `oneOf`/`pattern`, and `run_model.mjs` enforces them via `RangeError` (`RuleInputError`).
   - `V1` (HM Treasury Art. 26 repeal), `V2` (`2026-07-31` T+1 edge), `V4`/`V7`/`V8`/`Pass 2 V2`, and `R2` (unused/contradictory fields): retained as documented boundaries/switches.

Confirm whether all fixes are complete, sound, and free of regressions, and note any remaining defect introduced or left open.
