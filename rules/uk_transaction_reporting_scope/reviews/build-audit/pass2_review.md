# Pass 2 audit: `rules/uk_transaction_reporting_scope` (formal verification, oracle, differential, wrapper)

Nothing was executed; every finding is from reading the bundle. `MODEL.bend` and `oracle.py` are branch-for-branch equivalent on everything I traced, so the valid-input findings are shared readings the differential cannot see, not model/oracle divergences.

## Blocked (files not in bundle)

| Missing file | What it blocks |
|---|---|
| `lib/batch.mjs` | How the `id` key that `differential.py` injects is stripped (`run_model.mjs` would refuse it), and whether batch validates against `rule.json` or the wrapper |
| `mutation_check.py`, `check.py`, `check_quotations.py`, `sources.json` | Kill criterion (law violation vs. any proof or parse failure); quotation and hash claims |
| `base/DATE.bend`, `base/BOOL.bend` | `D.Date` field names and Nat encoding the wrapper relies on (`{ $:'Date', year, month, day }` with JS numbers) |
| compiled `uk_transaction_reporting_scope.mjs` | Default-export shape, Bool/Nat runtime representation |

## Valid-input findings

### V1. An unconfirmed index unlocks EU-only relief that the default Reading 13 denies once constituents are known

```json
{"trade_date":"2027-01-15",
 "flexibility":{"eu_only":true,"fx":false,"index_over_reporting":false},
 "subject_to_uk_emir":true,"uk_emir_reported_same_txn":true,
 "direct":{
  "traded_or_admitted":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":true},
  "admission_requested":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false},
  "totv_match":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false}},
 "underlying":{"kind":"instrument_index","constituents":[],"constituents_confirmed":false},
 "instrument_flags":{"is_fx_derivative":false,"is_crypto_derivative":false,"is_article_89_fractional_right":false,
  "fractional_ref_venues":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false},
  "fractional_ref_admission_requested":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false}},
 "firds":{"instrument_absent_t7":false,"underlying_or_ref_absent_t7":false}}
```

- **Model and oracle:** `uk_mifir_with_flexibility / relief_under_supervisory_flexibility / limb_a_direct_venue / false / false`.
- **Same instrument with a known UK constituent** (`"constituents":[{"uk_trading_venue":true,…}]`, confirmed or not): `required`.
- **Cause:** `continuing_nexus_all` tests only the listed constituents. The unconfirmed-index guard sits inside the `eu_otc` branch and fires only when the primary basis is `LimbCIndex`.
- **Why it is wrong under the rule's own default:** README Reading 13 says nexus is checked "across all matching limbs", and Reading 10 says an unconfirmed index is never resolved leniently. Here knowing less gives the more lenient answer.
- **Text:**
  - Art. 26(2)(c): "financial instruments where the underlying is an index or a basket composed of financial instruments traded on a [UK, Gibraltar or EU trading venue]".
  - Market Watch 65 p. 4: "We expect firms to have arrangements in place to determine when an instrument is in scope for transaction reporting."
  - PS26/15 Table 1 relieves only instruments "only tradeable on EU trading venues".
- **Expected under default Reading 13:** `required` or an indeterminate status, not relief. Under the literal `eu_relief_blocked_by_other_uk_limb=false` reading, relief is correct.
- **Coverage:** no law, example or mutant touches this combination.

**V1b, same pattern, documented.** Take V1 with `"underlying":{"kind":"none"}`, `is_article_89_fractional_right:true` and `fractional_ref_venues.uk_trading_venue:true`. The result is relief, because the fractional nexus is ignored unless `pre_2028_fractional_in_scope` is true. The same right on its own is `indeterminate_pre2028_fractional`. So an indeterminate limb is treated as definitely no nexus. README Reading 13 states this; nothing tests it.

### V2. MAR 14 "strongest status wins" contradicts the literal T+7 text and is not switchable

V1 JSON with these replacements:
- `"trade_date":"2028-05-02"`
- all `flexibility` flags false
- `traded_or_admitted` changed to `uk_trading_venue:true`, `eu_trading_venue:false`
- `"underlying":{"kind":"single_chain","immediate":{"uk_trading_venue":true,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false},"deeper":[]}`
- `"firds":{"instrument_absent_t7":true,"underlying_or_ref_absent_t7":false}`

- **Model and oracle:** `mar_14 / required / limb_b_immediate_underlying / false / false`. This is fixed by law `mar14_multi_limb_strongest_status`, second conjunct.
- **MAR 14.5.3G:** "Where an instrument or any underlying instrument is not present in the financial instrument reference data within 7 working days of the execution of a transaction, a transaction reporting firm may conclude that the instrument is not a reportable financial instrument."
- **PS26/15 p. 39:** "If the instrument (or its underlying) is not in FCA FIRDS by T+7, there would be no obligation to report."
- **Literal answer:** no obligation, because the traded instrument itself is absent.
- **Status:** the model's reading is defensible, since the literal "or" would gut limb (b) for OTC derivatives. But it is a contested reading baked into a proved law with no switch, while the README says the contested choices are switches.
- **Output oddity in the same case:** basis is `limb_b_immediate_underlying` while `immediate_underlying_only_applied` is `false`.

I found no valid input where the model and oracle disagree, and no `examples.json` expectation the model misses.

## Refusal findings

No schema-malformed JSON slips past `run_model.mjs` or `oracle.py`. I traced null, array, wrong-type and extra-key inputs at every level, the per-kind `underlying` rules, list caps of 20 and 2000, and dates (non-leap, `2100-02-29`, range ends). The two validators agree on all of them.

**R1. `rule.json` alone accepts malformed inputs.** The schema has no discriminated union on `underlying` and no `pattern` on `trade_date`. All of these are schema-valid and refused only by the wrapper and oracle:
- `"underlying":{"kind":"single_chain"}`
- `"underlying":{"kind":"instrument_index"}`
- `"underlying":{"kind":"none","constituents":[],"constituents_confirmed":true}`
- `"trade_date":"not-a-date"`
- `"trade_date":"2020-12-30"`

Whether `lib/batch.mjs` relies on the schema is blocked.

**R2. Contradictory facts are accepted silently.** Take V1 JSON with `trade_date:"2028-04-03"`, all `traded_or_admitted` false, `"underlying":{"kind":"none"}`, `is_article_89_fractional_right:false` and `fractional_ref_venues.uk_trading_venue:true`. The result is `not_required / out_of_scope` with no refusal. The same holds for:
- `subject_to_uk_emir:false` with `uk_emir_reported_same_txn:true`;
- `instrument_index` with `constituents:[]` and `constituents_confirmed:true`, which reads as "confirmed zero" and gives `not_required`.

**R3 (blocked).** A caller-supplied top-level `id` is refused by `run_model.mjs` and `oracle.py`, but batch evidently tolerates it.

## Formal claims and mutation coverage

**F1. No law and no example ever produces `optional_under_firds_safe_harbour`.** This is a default-on status (Reading 5). `LAWS.bend` mentions it only in the exclusion predicates. Every MAR 14 law pins the relevant absence flag to false or asserts `Required`. Deleting safe-harbour suppression for limb (a) direct, or for all limbs, violates no law and no `examples.json` case. Only the same-reading oracle would notice.

**F2. Fractional rights in the flexibility regime are unproved.** `fractional_limb_d_pre_and_post_2028` pins `no_flex()`, UK reference venues, an empty `ref_req` and `ref_abs=False`. These changes survive every law and every example:
- `pick_flex_branch`'s `LimbDFractionalRight/False` case returning `NotRequired`. Mutant 15 hits only the strict twin, and README Reading 9 says "never `not_required`".
- Dropping the `ref_req` disjunct from `limb_d_strict` or `limb_d_cont`.
- Dropping or un-guarding the fractional term in `continuing_nexus_all`.

A fourth, the `LimbD` arm of `continuing_nexus_primary`, has no law but is exercised by the two targeted `differential.py` cases.

**F3. Other survivors.**
- `cont_qualifies` no longer counting `uk_overseas_mtf_otf` as nexus. No flex law or example uses an overseas MTF.
- `imm_only` dropping the "no direct match" negation. `assess_imm_only` is defined but never used; the flag is pinned only by four full-equality laws. Examples do catch this one.
- The voluntary-over-safe-harbour ordering in `mar14_non_fx_pick`.

**F4. README claims versus laws.**

| README claim | What the law proves |
|---|---|
| "turning FIRDS safe harbour off makes the FIRDS absence flags irrelevant" | False as stated. `firds_t7_and_adm_opt_off_inst_flag_irrelevant` also needs `mar14_admission_requested_optional=false`. With the default `true`, `instrument_absent_t7` still flips admission-requested between `required` and `optional_voluntary_reporting`. |
| "in-scope FX derivatives are excluded… out-of-scope FX cases remain out_of_scope" (LAWS header says "iff") | `mar14_fx_excluded_when_in_scope_only` proves two fixed configurations: UK direct with no underlying, and an empty index. |
| "leave an instrument out of scope" | `mar14_eu_and_gibraltar_out_of_scope` proves only that status is not `Required`. Basis is not constrained. |
| "invariant to constituent order" | Reversal only, and basket only. Nothing covers index order or the duplicate removal that `run_model.mjs` performs. The dedup is correct by inspection because the fold is an OR. |
| "selects the strongest active status" | Three configurations, all ending in `Required`. |

**F5. Circular specifications.** The section is headed "Independent predicates", but:
- `all_venues_non_strict` (Laws 20–21) is defined through `M.strict_qualifies`.
- The expected values in Laws 5, 6 and 20–22 use `M.determine_regime` and `M.is_mar14`.

Those laws cannot detect a wrong qualification or regime rule. Only the date laws and the Reading 3 and 7 witnesses are independent there.

**F6. Headline count.** 56 is correct, but 20 are closed-term evaluations, and most of those are instances of a quantified law next to them. No law is vacuous; every hypothesis is satisfiable.

**F7. `mistakes.py`.**
- Mutant 9's replacement text drops the trailing comma: the old text ends `…inst_abs)),` and the new text ends `False{}`. The result is `False{}\n        imm_only`. If Bend requires separators, this mutant dies on a parse error, not on its named law, and `differential.eval_mutant` would report `bend -o failed`. It needs a run to confirm.
- Mutant 12 is labelled a ranking bug but turns every MAR 14 `Required` into safe-harbour. The subtle ranking mutants are absent.
- All 24 pairings are otherwise semantically sound: each named law is falsified by its mutant.

## Differential and wrapper

**D1. The malformed corpus is about 86 unique cases padded to 2,000.** `generate_malformed_cases` pads by `copy.deepcopy(rng.choice(cases[:80]))` with no mutation. There are no malformed items inside `constituents` or `deeper`, and no malformed `fractional_ref_*` or `underlying.immediate`.

**D2. The mutant probe uses only `valid_cases[:160]`.** That is 36 examples (one an exact duplicate), 2 targeted cases and about 122 random ones. Kills are effectively by `examples.json`; the 6,000-case corpus is unused.

**D3. The date generator is skewed.** By my estimate about 70% of cases are MAR 14 and about 10% reach the flexibility regime with a switch on, because years are uniform to 2199. A list of exactly 2,000 items is never tested as accepted.

**D4. Merge semantics differ.** `differential.merge_facts` deep-merges nested objects; `run_model.stripDocKeys` shallow-replaces. This is latent only, since every current case writes nested objects out in full.

**D5. The oracle shares every reading with the model.** Its branches, switch names and even its nexus helper mirror the model's, which is why V1 and V2 are invisible to it.

**W1. Wrapper.**
- There is no numeric surface: the year is bounded 2021–2199 and no other numbers exist, so 2^48 and 2^53 are not reachable.
- At runtime it is browser-safe (`process.argv` guard, `Object.hasOwn`). The guarded `import('node:fs')` can still trip static bundlers.
- The CLI example loop calls `decide` without a try/catch, so one throwing case aborts the run instead of counting as a FAIL.

## Five hardest edge cases checked (all behaved as documented)

1. **Commencement boundary.** `2028-04-02` versus `2028-04-03`, EU-only instrument, all flexibility flags on: relief, then `mar_14 / not_required / out_of_scope`. This matches Commencement C and the literal dates in `LAWS.bend`.
2. **MAR 14 three-limb ranking.** UK direct absent at T+7, plus UK admission requested, plus UK TOTV match: `required / limb_a_otc_totv_match`, the same in model and oracle (first-max tie-break).
3. **Flexibility precedence.** FX derivative that is a fractional-only match, `eu_only` and `fx` both on, `pre_2028_fractional_in_scope=false`: `indeterminate_pre2028_fractional` takes precedence over both reliefs, gate false.
4. **Dedup.** Index of 2,000 constituents with the only UK entry last: the wrapper keeps the first occurrence of each of 16 masks, so the UK mask is retained and the answer equals the oracle's.
5. **Crypto and FX together.** UK venue, `fx` flexibility on, non-EMIR firm: `required`, gate false. At `2028-04-03` the same instrument is `required / limb_a_direct_venue`, not excluded.

Also checked:
- `2100-02-29` is refused by both validators.
- An EU instrument also traded on an overseas-firm UK MTF, with `uk_overseas_mtf_otf_pre_2028=false`: `required`. The MTF counts as nexus but not as a scope venue, which is conservative.
- `2020-12-31` is refused although its final UTC hour falls after IP completion (11.00 p.m. on 31 December 2020).

## Leads (unverified, from memory)

- ESMA Guidelines §5.32 and the ESMA TOTV opinion of 22 May 2017 are not in the bundle. The immediate-underlying rule and the pre-2028 `totv_match` semantics rest on Market Watch 65's paraphrase.
- RTS 22 Art. 2(5) and Field 47, and the ESMA Q&A treatment of depositary receipts and convertibles as "underlying", are not in the bundle.
- Whether "Gibraltar trading venue" in Art. 26(2) survives unchanged to 2028 under the Gibraltar market-access regime.
- FCA 2025/61 and PS25/17 are cited for "UK RIE" and the SI changes but are not in the bundle.
- Table 1 says "FX instruments" while para 3.13 says "FX derivatives"; whether UK EMIR reporting covers every instrument the `is_fx_derivative` flag would be set for.
- The HM Treasury commencement SI repealing Art. 26, and whether the final Transaction Reporting User Pack keeps the immediate-underlying rule (README Reading 1), remain open.
- If `mutation_check.py` treats any `PROOF.bend` failure as a kill, mutants can die from proof-script coupling or parse errors (F7) and not from a violated law.
