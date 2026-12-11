# Mode 4 confirming pass — `uk_transaction_reporting_scope`

**Verdict:** the three "Taken" fix groups are present and sound by reading, and I found no behavioural regression. Nothing was executed here, so proof checking and the differential run are unconfirmed. Seven minor items remain open, all listed below.

## Blocked or missing material

- **`base/DATE.bend`, `base/BOOL.bend`, compiled `uk_transaction_reporting_scope.mjs`, and any `bend` / `--verdict` / `differential.py` / `mutation_check.py` output.** I could not confirm that `PROOF.bend` still type-checks after the `cont_qualifies` signature change, nor the "0 mismatches" and "27/27 killed" claims. By reading, every call site uses the new arities consistently.
- **`sources.json`, `check_quotations.py`.** SHA and read-date checks are blocked. I checked quotations directly against Part B instead.
- **`lib/schema.mjs`, `lib/batch.mjs`.** The held item R1 ("intentionally excludes `oneOf`/`pattern`", `RuleInputError`) is unverifiable. `run_model.mjs` itself throws only `RangeError`.
- **`reviews/build-audit/`.** `challenges.json` id 9 names V4, V7, V8 and Pass 2 V2 but describes only V1, V2, R1 and R2, and has no `reason` field, although its own `about` says held items carry one. Those four dispositions are unconfirmable.
- **"29-column mifir_blotter pipeline"** (`challenges.json` id 4): no such file is in the bundle.

## Dispositions

| # | Fix | Result |
|---|---|---|
| 1 | Unconfirmed index blocks EU-only relief | **Confirmed.** `continuing_nexus_all` ORs in `underlying_index_unconfirmed(u)`; the oracle mirrors it. With `eu_relief_blocked_by_other_uk_limb = false` relief survives for a direct/TOTV basis, and the Reading 12 guard still blocks a `limb_c_index` basis. Law 30, mutant 26 and the example agree. Law 30 is a two-point witness, not a quantified law. |
| 2 | Reading 7 threaded into continuing nexus | **Confirmed.** `cont_qualifies` is `venue_matches(os_pre28, not gib_flex, false, v)`, used by all `limb_*_cont` helpers and by `_has_unrelieved_nexus_pre2028`. Mutants 7 and 27 share one `old` string but each applies cleanly. Law 31 is also a point witness. |
| 3 | Law 29, examples, README, harness | **Mostly confirmed.** Law 29 is correctly stated and pinned to `non_frac_flags`. The mutant 9 snippet matches `MODEL.bend` exactly. The 2,000-item case exists. README Readings 4, 7, 9 and 13 match the code. Residue: findings V1 and V3–V7. |
| 4 | Held items | V1, V2, R1 and R2 are documented as stated (README Reading 4, `rule.json` caution). The remainder is blocked as above. |

I compared `MODEL.bend` and `oracle.py` branch by branch (regime, limb matching, MAR 14 ranking, out-of-scope table, EU-only relief, FX gate) and found no divergence. All 27 `old` snippets in `mistakes.py` occur in `MODEL.bend`. All 59 laws have a `def Laws.*` in `PROOF.bend`. Every README quotation I checked is verbatim in Part B.

## Valid-input findings

**V1. F1 is only partly closed: the safe harbour is pinned only for limb (a).**
- MAR 14.5.3G reads: "Where an instrument **or any underlying instrument** is not present in the financial instrument reference data within 7 working days … may conclude that the instrument is not a reportable financial instrument."
- Law 29 fixes `M.DirectStatus{uk_venues(), …}` with `NoUnderlying`. No law or example has `underlying_or_ref_absent_t7 = true` on a matching limb (b), (c) or (d).
- Replacing `Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs)))` with `m_b` (likewise `m_c_idx`, `m_c_bsk`, `m_d`) breaks none of the 59 laws. Every law touching those limbs has `ref_abs = False`, `firds_safe = False`, or asserts only basis.
- That branch of Reading 5 rests on the oracle alone.

**V2. Limb (d) over a request-only instrument is stricter than the instrument itself (non-default).**
- Glossary (d) covers an Art. 89 right "in a financial instrument included in paragraph (a)", which includes "a request for admission to trading … has been made". MAR 14.5.5G(1) makes reporting elective for instruments "not yet … admitted … but for which a request for admission has been made".
- Inputs: `2028-05-02`, `is_article_89_fractional_right = true`, `fractional_ref_admission_requested.uk_trading_venue = true`, `underlying_or_ref_absent_t7 = true`, `apply_firds_t7_safe_harbour = false`, `mar14_admission_requested_optional = true`.
- Result: `required` / `limb_d_fractional_right`. The referenced instrument on the same facts returns `optional_voluntary_reporting`.
- Model and oracle agree, so this is a reading gap. README Reading 6 says admission requests are "carried into limb (d)", but the `adm_opt` treatment is not.

**V3. Stale counts.**
- README says "Fifty-six formal properties"; `LAWS.bend` declares 59 (56 plus Laws 29–31).
- The `differential.py` comment says "all 24 mutants"; `MUTANTS` has 27.

**V4. Orphaned name in `examples.json` case 2.**
- The case is still called "Same Inveena CFD on 3 April 2028". Case 1 was renamed, and "Inveena" appears in no source.

**V5. Wrong pinpoint on the new safe-harbour example.**
- "UK equity on UK venue under MAR 14 absent from FIRDS at T+7" cites "PS26/15 para. 5.29 response".
- The T+7 sentence ("If the instrument (or its underlying) is not in FCA FIRDS by T+7, there would be no obligation to report") is in the response after para. 5.14. The 5.29 response concerns admission to trading.

**V6. Reading 9 attribution.**
- README says PS26/15 para. 3.36 "states" that "firms are already reporting fractional instruments, but with divergent interpretations".
- The paragraph reports respondents: "They highlighted that firms are already reporting…".

**V7. Smaller residue.**
- The `examples.json` `about` still says all cases were derived "before MODEL.bend was written", which the post-audit cases contradict.
- Mutant 12 is labelled "drop strongest-status ranking" but in fact turns every MAR 14 `Required` into safe harbour.

## Refusal findings

**R1. The malformed corpus is 92 distinct payloads, not 2,000.**
- `generate_malformed_cases` pads by `copy.deepcopy(rng.choice(cases[:80]))` with no perturbation.
- "Malformed cases checked: 2000" is therefore 92 targeted cases plus 1,908 verbatim duplicates, and the 12 `instrument_flags`/`firds` cases are never resampled.

**No refusal divergence found** between `run_model.mjs` and `oracle.py`. I compared date regex, range and calendar checks, strict booleans, the per-kind `underlying` key rules, the 20 and 2,000 length caps (applied before dedup), and null or unknown-key options. All six `refusals` entries are refused by both.

## Five hardest edge cases checked

1. **EU-listed derivative on an unconfirmed empty index, `2027-01-15`, `eu_only`.** Default gives `required` / `limb_a_direct_venue`. With Reading 13 off it gives relief. Adding non-crypto FX with `flexibility.fx` and same-transaction EMIR gives relief through the FX gate (`uk_emir_fx_gate_triggered = true`) even with Reading 13 on.
2. **Instrument on an EU venue and an overseas-firm UK MTF.** On `2028-04-02` with `eu_only` it gets relief (Reading 7 false) or `required` (true). On `2028-04-03` it is `mar_14` / `required` under qualifying trading venue limb (b).
3. **MAR 14, traded on a UK venue and UK admission requested, instrument absent, default readings.** Direct is suppressed and the request is voluntary, giving `optional_voluntary_reporting` / `limb_a_admission_requested`. Model and oracle `max` agree on the tie-break.
4. **MAR 14 FX derivative over an unconfirmed index with no limb match.** Result is `not_required` / `out_of_scope`. With the crypto flag it is `indeterminate_confirm_or_voluntary_report`.
5. **Art. 89 right.** Pre-2028 with EU and UK reference venues, `pre_2028_fractional_in_scope`, OTC relief on and Reading 13 off gives `required`; EU-only reference gives relief. Under MAR 14 with a request-only reference that is absent, see V2.

Boundaries also checked: `2026-08-02` versus `08-03`, `2024-02-29` valid, `2026-02-29` refused, 2,000 versus 2,001 constituents.

## Leads (unverified, from memory)

- PS26/15, FCA 2026/52 and CP26/34 post-date what I can corroborate from memory. I recall CP25/32 only. Everything above rests on the attached text.
- ESMA Guidelines §5.32 and the 22 May 2017 TOTV opinion are relied on through Market Watch 65 and MAR 14.5.4G(3) but are not in the bundle. My recollection is that §5.32 does state the immediate-underlying rule.
- Whether an overseas-firm UK-branch MTF/OTF currently feeds FCA FIRDS with a GB "Upcoming RCA" would bear on the Reading 7 default for Table 1 relief.
- Whether Gibraltar-venue instruments carry a non-GB RCA in FCA FIRDS bears on the Reading 3 default.
- MAR 14.5.3G "7 working days" uses the Glossary "working day" (UK bank holidays). The caller-supplied `*_absent_t7` flags hide that computation.
