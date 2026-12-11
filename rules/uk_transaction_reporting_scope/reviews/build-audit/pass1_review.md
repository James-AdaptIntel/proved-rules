# Pass 1 — Legal & Primary Sources audit: `uk_transaction_reporting_scope`

**Verdict:** the quotations, dates and venue definitions check out against the attached texts, but nine valid-input findings remain. The two highest-impact ones are an unswitched legislative contingency behind every post-2028 `not_required`, and a flexibility-window boundary keyed on a date the source text does not use.

Nothing was executed. Every "model returns" below is a hand trace through `MODEL.bend`, cross-read against `oracle.py`, which agrees in each case.

## Blocked items (not in the bundle)

| Missing | What it blocks |
|---|---|
| `sources.json`, `check_quotations.py` | SHA-256 confirmation and the automated quotation check. Quotations were checked by hand instead. |
| `base/DATE.bend`, `base/BOOL.bend` | Exact semantics of `D.earlier` / `D.no_later`. I assumed `no_later(a,b) ⇔ a ≤ b`, as `PROOF.bend` uses it. |
| `lib/batch.mjs`, `check.py`, `mutation_check.py` | How `id` is stripped before `decide()`, and the mutant run. |
| RTS 22 (2017/590) Art. 2(5) and Field 47; ESMA Guidelines §5.32; ESMA TOTV opinion of 22 May 2017 | Any check of the pre-2028 `limb_a_otc_totv_match` limb, which has no textual hook in the attached Art. 26(2). Also blocks first-hand confirmation of the immediate-underlying rule beyond Market Watch 65's paraphrase. |
| RAO Sch. 2 Pt 1 (what "financial instrument" covers under Art. 2(1)(9)) | Whether an Art. 89 right is already a financial instrument before 2028 (Reading 9; finding V5). |
| FCA Glossary as in force ("overseas firm", "UK RIE", "UK MTF", "UK OTF"); FCA 2025/61 | Characterising `uk_overseas_mtf_otf` under MAR 14. |
| UK EMIR Art. 9 | The meaning of "subject to UK EMIR reporting requirements". |
| Any FSMA 2023 commencement SI revoking Art. 26 | Finding V1. |

## What verified clean

- **Quotations.** Every double-quoted passage I checked in `README.md`, plus the `source` strings in `examples.json`, matches the attached texts apart from curly/straight quote marks. This covers Art. 26(1), (2), (11); Art. 2(1)(14A), (15A), (16A), (16B), (62)(e); RAO Art. 89(1); Market Watch 65 pp. 4–5; Market Watch 70; the PS26/15 Glossary, MAR 14.5.3G, 14.5.4G(2), 14.5.5G(3)–(4), 14.14.1R(7), 14.15.3R(3), Field 45, Table 1, and paras 3.13 and 6.13; and CP26/34 paras 2.6, 2.31, 3.14 and draft TP 5.1.4G.
- **Cross-references.** The note that MAR 14.5.4G(2) says "fields 20-37" while MAR 15 Annex 1 Table 3 runs 19–36 is correct. The made numbering MAR 14.13.26R–14.13.32G is correct.
- **Dates.** `2026-08-03` matches PS26/15 paras 1.19 and 6.13. `2028-04-03` matches Commencement C. `2021-01-01` is conservative against "IP completion day (31 December 2020 11.00 p.m.)".
- **Venue sets.** Before 2028: UK, Gibraltar, and EU including EEA. Under MAR 14: UK trading venue plus "an MTF or OTF operated by an overseas firm from an establishment in the UK". Gibraltar "Not restated". All match.
- **Carve-outs.** The FX tail applies to limbs (a)–(d), crypto overrides FX, and limb (d) refers to paragraph (a) only. All match.
- **Law count.** `LAWS.bend` contains 56 laws, as the README says.

Four attribution slips, none a misquotation:

1. Reading 4 says Commencement C fixes "00:00 UTC". Commencement C says only "This instrument comes into force on 3 April 2028." The UTC time comes solely from draft, unmade MAR TP 5.1.4G.
2. README source 6 calls FCA 2026/52's commencement "contingent on HM Treasury". The instrument's commencement is unconditional; the contingency sits on the statutory side (see V1).
3. The first example is labelled "Inveena / Market Watch 65 canonical example", and its working attributes an EU-traded option and a US share to Market Watch 65. The newsletter says only "a CFD on an equity option". "Inveena" appears in no source.
4. Reading 9 paraphrases paras 3.34–3.36 as practice "without a bright-line rule". The text is: "firms are already reporting fractional instruments, but with divergent interpretations" (see V5).

## Valid-input findings (highest impact first)

Inputs are overrides on `examples.json` → `defaults`, replacing whole top-level keys as `stripDocKeys` does. `Z` stands for the all-false Venues object.

### V1 — High: every post-2028 `not_required` assumes a repeal that is not in the bundle, with no switch

```json
{"trade_date":"2028-04-03",
 "direct":{"traded_or_admitted":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":true},
           "admission_requested":Z,"totv_match":Z}}
```

- **Model returns:** `mar_14 / not_required / out_of_scope`.
- **Text still in force at the read date:** Art. 26(2)(a), "financial instruments which are admitted to trading or traded on a [UK, Gibraltar or EU trading venue]". The revocation annotation F1 lists commencement only for Sch. 3 paragraphs, Art. 18b and Arts. 4 and 4a.
- **What the FCA says:** PS26/15 (response after para 3.7): "The scope of the transaction reporting regime is set in legislation, which the Treasury has confirmed they will repeal ahead of our new rules coming into effect". CP26/34 para 3.13 says "intends to amend".
- **Why it matters:** if no repeal is commenced, the statutory answer for this input is `required`. The same holds for Gibraltar-only instruments and for UK-venue FX derivatives (`excluded_fx_derivative`).
- **Gap:** the dependency appears in `caution` and in passing in Reading 4, but it is hardcoded in `determine_regime`. It is not one of the nine switches, the alternative outcome is not stated, and the output carries no marker.
- **Mirror risk:** CP26/34 para 3.14 contemplates Treasury "changing the underlying legislation" before April 2028. The model would then over-state `required` or `relief` for EU-only instruments.

### V2 — High/Medium: the flexibility window is keyed on execution date; the text keys on non-submission

```json
{"trade_date":"2026-07-31","flexibility":{"eu_only":true,"fx":false,"index_over_reporting":false},
 "direct":{"traded_or_admitted":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":true},
           "admission_requested":Z,"totv_match":Z}}
```

- **Model returns:** `uk_mifir_strict / required / limb_a_direct_venue`. The existing example dated 2026-08-02 returns the same.
- **Calendar:** 31 July 2026 is a Friday and 2 August a Sunday. Art. 26(1) sets the deadline at "no later than the close of the following working day", which is Monday 3 August, inside the window.
- **Text:** PS26/15 (response after 3.13): "firms that do not submit transaction reports for FX derivatives during the implementation period". Table 1: "do not report transactions in financial instruments which are only tradeable on EU trading venues during the implementation period". Para 6.13: "We do not expect firms to correct errors or omissions ... affecting areas where we are taking a flexible supervisory approach during this period."
- **Gap:** "during the implementation period" can attach to the non-submission rather than the execution. Reading 4 addresses only the 2028 end. The start-side choice, and whether it is UTC or UK time, is an unstated reading baked into `flex_start`.

### V3 — Medium: default Reading 13 gives relief to an EU-listed derivative on an unconfirmed index

```json
{"trade_date":"2027-01-15","flexibility":{"eu_only":true,"fx":false,"index_over_reporting":false},
 "direct":{"traded_or_admitted":{"uk_trading_venue":false,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":true},
           "admission_requested":Z,"totv_match":Z},
 "underlying":{"kind":"instrument_index","constituents":[],"constituents_confirmed":false}}
```

- **Model returns:** `uk_mifir_with_flexibility / relief_under_supervisory_flexibility / limb_a_direct_venue`.
- **Why:** `continuing_nexus_all` sees no known UK constituent, so nothing blocks the relief.
- **Inconsistency:** Reading 13's default exists to keep required anything with a UK limb elsewhere, here Art. 26(2)(c): "an index or a basket composed of financial instruments traded on a [UK ... trading venue]". Market Watch 65 p. 4 expects firms "to determine when an instrument is in scope". Remove the EU listing and the same instrument returns `indeterminate_must_confirm`.
- **Example:** an EU-listed future on a UK equity index with constituents unconfirmed is relieved under the supposedly strict default. The README is silent on this.

### V4 — Medium: Reading 6 = `false` contradicts MAR 14.5.3G while the safe harbour is on

```json
{"trade_date":"2028-05-02",
 "direct":{"traded_or_admitted":Z,
           "admission_requested":{"uk_trading_venue":true,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false},
           "totv_match":Z},
 "firds":{"instrument_absent_t7":true,"underlying_or_ref_absent_t7":false},
 "readings":{"mar14_admission_requested_optional":false}}
```

- **Model returns:** `mar_14 / required / limb_a_admission_requested`.
- **Comparison:** move the UK flag to `traded_or_admitted` and the result is `optional_under_firds_safe_harbour`.
- **Text:** MAR 14.5.3G draws no such distinction: "Where an instrument or any underlying instrument is not present in the financial instrument reference data within 7 working days ... a transaction reporting firm may conclude that the instrument is not a reportable financial instrument."
- **Gap:** a pending-admission instrument is treated more strictly than a trading one. The README states the non-override but gives no textual basis for it.

### V5 — Medium, partly blocked: Reading 9's default leans against the text it cites

- **Input:** the existing example "Art. 89 fractional right over UK share before 3 April 2028" returns `indeterminate_pre2028_fractional`.
- **Text:** PS26/15 para 3.34: "We proposed to clarify the treatment of fractional instruments". Para 3.36: "firms are already reporting fractional instruments, but with divergent interpretations".
- **Reading:** "clarify" and "already reporting" point towards existing scope, with the divergence being about how to report (para 3.37 covers decimals and rounding). The README presents the passage as neutral.
- **Blocked:** resolution needs RAO Sch. 2 Pt 1.

### V6 — Low/Medium: an overseas-firm MTF/OTF counts as "UK nexus" while Reading 7 says it is not a UK venue

- **Input:** as V3 without `underlying`, with `traded_or_admitted` = `{"uk_trading_venue":false,"uk_overseas_mtf_otf":true,"gibraltar_trading_venue":false,"eu_trading_venue":true}`.
- **Model returns:** `required / limb_a_direct_venue`. With only `uk_overseas_mtf_otf` true it returns `not_required / out_of_scope`.
- **Cause:** `cont_qualifies` hardcodes `use_os = True` regardless of `uk_overseas_mtf_otf_pre_2028`.
- **Text:** Art. 2(1)(14A) requires "its head office in the United Kingdom". Table 1 tests "only tradeable on EU trading venues" by the Upcoming RCA value.
- **Gap:** the same venue is "not UK" for scope and "UK" for blocking relief. This is undocumented.

### V7 — Low/Medium: non-EU EEA venues are folded into Table 1 relief with no switch

- **Text:** Art. 2(1)(62)(e) extends "EU regulated market, EU MTF or EU OTF" to "EEA countries" for UK MiFIR. Table 1 is FCA prose saying "EU trading venues".
- **Model:** Reading 13's last sentence asserts Table 1 covers the EEA, and the single `eu_trading_venue` flag makes the literal alternative unselectable.
- **Inconsistency:** Gibraltar gets the literal reading by default (Reading 3). Norway, Iceland and Liechtenstein get the purposive one, with no option.

### V8 — Low: limb (d) ignores Reading 6 when the referenced share is only admission-requested

```json
{"trade_date":"2028-05-02",
 "instrument_flags":{"is_fx_derivative":false,"is_crypto_derivative":false,"is_article_89_fractional_right":true,
   "fractional_ref_venues":Z,
   "fractional_ref_admission_requested":{"uk_trading_venue":true,"uk_overseas_mtf_otf":false,"gibraltar_trading_venue":false,"eu_trading_venue":false}},
 "firds":{"instrument_absent_t7":false,"underlying_or_ref_absent_t7":true},
 "readings":{"apply_firds_t7_safe_harbour":false}}
```

- **Model returns:** `required / limb_d_fractional_right`.
- **Comparison:** the whole share under the same readings, with `instrument_absent_t7` true, is `optional_voluntary_reporting` under MAR 14.5.5G(1).
- **Text:** limb (d) covers a right "in a financial instrument included in paragraph (a)". The derivative right ends up mandatory while its referent is elective.

### V9 — Low: the UK EMIR FX gate on a contradictory fact pair

- **Input:** `trade_date` 2027-02-10, `flexibility.fx` true, a UK-venue FX derivative, `subject_to_uk_emir:false`, `uk_emir_reported_same_txn:true`.
- **Model returns:** `required`, gate triggered.
- **Text:** the para 3.13 condition is "provided these firms submit UK EMIR data for the same transactions", which this input literally satisfies.
- **Gap:** neither value of Reading 11 yields relief, and the pair is not refused.

## Refusal findings

**R1 — `rule.json` accepts what the runtime refuses.** The schema for `underlying` requires only `kind`. These conform to the published schema but throw `RangeError` (and `ValueError` in the oracle):

```json
{"underlying":{"kind":"single_chain"}}
{"underlying":{"kind":"basket"}}
{"underlying":{"kind":"none","deeper":[]}}
```

`examples.json` lists the first as an intended refusal, so the defect is the schema, which lacks the per-kind requirements.

**R2 — Contradictory facts are accepted silently.** Examples are the V9 pair, and `is_article_89_fractional_right:false` with a populated `fractional_ref_venues`, which is ignored. Neither is refused or documented.

**R3 — `"trade_date":"2020-12-31"` is refused.** The substituted wording applied from "31.12.2020" at 11.00 p.m. The refusal is one hour over-broad but conservative. No change needed if the README's statement stands.

**Checked and correct.** Timestamps and offsets are refused, as are `2026-02-29` and unknown venue keys. Flexibility flags outside the window are ignored rather than refused, which is consistent with the README.

## Readings and switches: residual silent assumptions

Beyond V1–V9:

- **FIRDS absence for indices and baskets.** MAR 14.5.3G says "any underlying instrument". The model's input means all qualifying constituents are absent. That choice appears only in the README input table, not in Readings, and `rule.json` gives the `firds` fields no description at all.
- **Baskets cannot be unconfirmed.** Market Watch 65 p. 4 speaks of "indices or baskets". The model has no unconfirmed-basket state.
- **Depositary receipts and convertibles.** Field 45 treats them as having underlyings. The README quotes this but never tells a caller to model them as `single_chain`.
- **Reading 1.** The immediate-only rule under MAR 14 is hardcoded with no switch. It is documented as contingent on the new Transaction Reporting User Pack, which is adequate.

## Omitted provisions affecting instrument scope

- **Request for admission on MTFs.** PS26/15 para 5.19 and its response "extend the concept of ‘admission to trading’ to MTFs which undertake primary market activities". Whether a pre-2028 admission request on an MTF counts under Art. 26(2)(a) is therefore open. `admission_requested` does not distinguish regulated markets from MTFs, and the README does not mention it. The pre-2028 concept itself is blocked (RTS 23 is not attached).
- **Timing of constituent and venue status.** MAR 14.2.4R(11) excludes "a change in the composition of an index or a basket that occurs after the execution of a transaction". The README never states that venue and constituent facts are taken at execution.
- **Historic omissions.** Para 6.13's no-correction expectation for flexibility areas is quoted but not reflected in any status (it ties to V2).

## Blind boundary vectors

Expected values are derived from the text. The model column is a hand trace.

| # | Facts (on defaults) | Text-derived expectation | Model | In `examples.json`? |
|---|---|---|---|---|
| 1 | Gibraltar-only equity, 2028-04-02, no flexibility | strict / required / limb_a (Art. 26(2)(a), (11)) | same | No (04-03 only) |
| 2 | Same, 2028-04-03 | mar_14 / not_required / out_of_scope, subject to V1 | same | Yes |
| 3 | CFD whose immediate underlying is on an overseas-firm UK MTF only, 2028-04-02 then 04-03 | strict / not_required / out_of_scope, then mar_14 / required / limb_b; immediate-only `true` both | same | No (direct limb only) |
| 4 | UK-venue share, 2028-04-03, `instrument_absent_t7:true` | mar_14 / optional_under_firds_safe_harbour / limb_a_direct_venue (MAR 14.5.3G) | same | No |
| 5 | Basket with one UK and one non-qualifying constituent, 2028-05-02, `underlying_or_ref_absent_t7:true` | optional_under_firds_safe_harbour / limb_c_basket | same | No |
| 6 | CFD on UK share, FX, non-crypto, 2028-04-03; then add crypto | not_required / excluded_fx_derivative; then required / limb_b | same | Direct limb only |
| 7 | Index with one EU constituent, unconfirmed, 2026-07-06 | strict / required / limb_c_index (the known constituent wins) | same | No |
| 8 | Gibraltar-venue FX, 2027-02-10, `fx` flexibility only, EMIR both true | relief, gate `true` | same | No |
| 9 | EU-only admission request, 2027-01-15, `eu_only` | relief / limb_a_admission_requested | same | No |
| 10 | V3 input | Table 1 literal: relief. README Reading 13 default: not relief | relief | No |
| 11 | V2 input (2026-07-31) | arguably relief on the "do not submit ... during" wording | strict / required | 08-02 variant expects `required` |

Coverage notes:

- `optional_under_firds_safe_harbour` appears in no example, and no law in `LAWS.bend` asserts it positively. The default-on Reading 5 branch is exercised only by the differential oracle.
- The case "Confirmed-zero instrument index in 2027 flexibility..." appears twice in `examples.json`, identically.

## Five hardest edge cases checked

1. **Trade executed Fri 31 July or Sun 2 Aug 2026, deadline Mon 3 Aug.** Fault found (V2).
2. **The 23:00–24:00 UTC hour on 2 April 2028.** The instrument commences "on 3 April 2028", and the UTC cut-over rests only on draft TP 5.1.4G. A date-only input cannot expose this. Unresolved, noted under attribution slip 1.
3. **MAR 14 multi-limb case: pre-admission warrant on a UK share already in FIRDS.** Returns `required / limb_b`, immediate-only `false`. Correct against Glossary (a) and (b) and MAR 14.5.3G.
4. **EU-listed derivative with an unconfirmed index under default Reading 13.** Fault found (V3).
5. **Instrument flagged both FX and crypto on a UK venue, 2028-04-03.** Returns `required`, not excluded. Correct against "It does not apply to derivative contracts relating to cryptoassets."

Also checked clean: an out-of-scope FX instrument stays `out_of_scope` rather than `excluded_fx_derivative`, and a TOTV match is never suppressed by the safe harbour.

## Leads (unverified, from memory)

- I cannot confirm from memory that PS26/15, FCA 2026/52 or CP26/34 exist. They post-date my knowledge, and the bundle is treated as authoritative.
- A Treasury commencement SI under FSMA 2023 s. 86 / Sch. 1 Pt 1 revoking UK MiFIR Arts 25–27, possibly with savings. Its existence and date decide V1.
- Whether the instrument consulted on in CP26/34 has been made since 6 November 2026 (final MAR TP 5 and the "UK trading venue" Glossary change).
- ESMA Guidelines ESMA/2016/1452 §5.32 and ESMA opinion ESMA70-156-117 on TOTV. I recall the opinion keying on shared reference data, but this is unchecked.
- Market Watch 74, 81 and 82 (PS26/15 cites 81 and 82) may bear on scope or back-reporting.
- The prospective revocation of the RAO (FSMA 2023 Sch. 1 Pt 5) and the cryptoasset SIs noted on the Art. 89 page could disturb limb (d)'s cross-reference.
- Gibraltar market-access legislation (the Gibraltar Authorisation Regime under the Financial Services Act 2021) could affect venue treatment independently of Art. 26(11).
- I recall the FCA's 2020 temporary transitional power directions not relieving transaction reporting from 31 December 2020. If that is wrong, 2021 outputs are affected.
- I know of no binding case law on Art. 26(2) instrument scope. FCA final notices on transaction reporting exist but are not precedent.
