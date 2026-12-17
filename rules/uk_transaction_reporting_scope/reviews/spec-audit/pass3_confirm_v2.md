## Gate Verdict

**NO-GO as written.** The blocking set is small and bounded: two HIGH defects (one legal regression, one Step 4 interaction bug) and a `LAWS.bend` list in which about ten claims are false, vacuous or unstated. All Pass 1 and Pass 2 CRITICALs are resolved. Once the edits below are applied, a diff-only recheck of §4 Step 4 (`Mar14` branch) and §5 is enough.

**Blocking edits (before `MODEL.bend` / `LAWS.bend` / `PROOF.bend`):**
1. **EEA venues.** Redefine `eu_trading_venue` as EU/EEA RM/MTF/OTF (Art. 2(1)(16B) read with Art. 2(1)(62)(e)). Delete "(not non-EU EEA)" from Reading 13. Register that Table 1 "EU trading venues" is read in the same sense.
2. **`Mar14` status across all limbs.** Resolve status over every matching limb and take the strongest. Safe harbour or Reading 6 optionality applies only if no other matched limb is `Required` (R1 below).
3. **Restate the laws** listed in R3 with their preconditions.
4. **Fix three quotations** (see Quotation Check).
5. **Reconcile Reading 6** text with the pipeline (R4).
6. **Define `instrument_absent_t7` for limb (d)** as the referenced instrument's FIRDS record.

**Blocking edits (before `studies/mifir_blotter/`):**
7. Correct the Panel 3 "EU-only direct relief → Required" line (R5).
8. Specify the `unknown` → `Bool` mapping for the two T+7 columns (suggest `unknown` → `False`, with an exception tag).
9. Specify where the three `Flexibility` flags come from for Panels 1–4; there is no CLI or blotter input for them.

## Defect Resolution Check

**Pass 1**

| ID | Status | Note |
|---|---|---|
| C1 | Resolved | `uk_emir_reported_same_txn`, Reading 11, Law 13, mutant 11. |
| H1 | Resolved | EU-only relief is tested before the FX gate; Law 12. |
| H2 | Resolved (residual LOW) | `totv_match: Venues`. No field records which test produced it (ESMA opinion or `MAR 14.5.4G`), yet Panels 3 and 4 reuse one column at both dates. |
| H3 | Partial | `LimbAAdmissionRequested` and the switch exist. The `False` branch does not return `Required` as Reading 6 says (R4). |
| H4 | Resolved in logic | Law 20 is false as stated (R3). |
| H5 | Partial | The flag is split, but `Mar14` status is first-match-only (R1) and the limb (d) flag is undefined (R6). |
| H6 | Resolved | §8.1 and Reading 4. Documentation only, which is acceptable. |
| M1, M2, M3, M5, M6, M7 | Resolved | |
| M4 | Partial | Old failures are fixed; new ones are introduced (Quotation Check). |

**Pass 2**

| ID | Status | Note |
|---|---|---|
| C1 | Mostly resolved | Laws 2–8 pin the limbs. Mutants 19 and 20 rely on Law 24, which has no content. Mutant 4 survives Law 9 as worded. |
| C2 | Resolved in logic | Law 20 defect (R3). |
| C3 | Resolved | |
| H1 | Partial | All-limb nexus plus Readings 12 and 13 fix the logic. Panel 3 text contradicts it (R5). Reading 13 has no switch (R7). |
| H2, H7 | Resolved | |
| H3 | Resolved (residual LOW) | As Pass 1 H2. |
| H4 | Partial | As Pass 1 H5. The TOTV contradiction is handled. |
| H5 | **Not resolved** | The new claim set repeats the same defect class (R3). |
| H6 | Mostly resolved | `event_in_scope`, `reporting_outcome` and the UTC timestamp are added. The flexibility flags used by Panel 1 are undefined. |
| M1, M3, M4, M5, M8 | Resolved | |
| M2 | Resolved | The Reading 6 toggle is near-inert at defaults (R4). |
| M6 | Partial | Evaluation dates per panel are defined; the flag source is not. |
| M7 | Partial | Art. 2 and RAO art. 89 are registered; splice and redline issues are fixed. New quote failures. |
| M9 | Partial | Columns are added. Still missing: `unknown` → `Bool` mapping, underlying ISIN, operator lookup for `uk_overseas_mtf_otf`. |

## Remaining or Newly Introduced Defects

### CRITICAL
None.

### HIGH

**R1 — `Mar14` status is resolved on the first-matched limb only.** v2 fixed this pattern for EU-only relief (Reading 13) but not for Reading 5 or Reading 6.
- **Case A:** `2028-05-02`, non-FX, `admission_requested={uk}`, `SingleChain{immediate={uk}}`, `instrument_absent_t7=T`, `underlying_absent_t7=F`, default readings. This is a pre-admission warrant on an LSE share.
  - Model: `OptionalVoluntaryReporting` / `LimbAAdmissionRequested`.
  - Source: limb (b) is satisfied by an underlying that is in FIRDS, so `Required`.
- **Case B:** `direct={uk}`, `immediate={uk}`, same flags (a newly listed convertible, which the blotter maps to `single_chain`).
  - Model: `OptionalUnderFirdsSafeHarbour`.
  - Source: `Required` via limb (b).
- **Case C:** `admission_requested={uk}`, `totv_match={uk}`, `instrument_absent_t7=T`.
  - Model: `OptionalVoluntaryReporting`, because priority 2 shadows priority 3.
  - The spec itself says a TOTV match is never suppressed.
- Law 23 does not catch any of these; it only tests a pure limb (b) CFD. Add a law and a mutant for the fix.

**R2 — Regression: pre-2028 "EU trading venue" is narrowed to exclude the non-EU EEA.**
- Reading 13 and the `Venues` comment cite Art. 2(1)(16B) only.
- `sources/mifir_art2.txt`, Art. 2(1)(62)(e), says references "to an EU regulated market, EU MTF or EU OTF include EU regulated markets, MTFs and OTFs in EEA countries".
- MW65 ("EEA trading venue") and MW70 ("EEA trading venues and SIs") are consistent with this.
- **Case:** `2027-01-15`, CFD on a share admitted only on a Norwegian regulated market. The blotter enum has no value for it, so it is entered as `none`.
  - Model: `NotRequired` / `OutOfScope`.
  - Source: `Required` under Art. 26(2)(b).
- This is a systematic false negative for every pre-2028 row. Law 7 would not detect it.

### MEDIUM

**R3 — Claims that are false, vacuous or unstated.**

| Law | Problem | Counter-case or fix |
|---|---|---|
| 3 | No non-FX precondition. | `is_fx=T`: flex gives `Relief`; `Mar14` gives `ExcludedFxDerivative`. |
| 4 | Missing `admission_requested=∅`; second limb also needs `NoUnderlying` and no Art. 89 right. | See R1 Case C. |
| 9 | Middle clause says the window "allows" flexibility. That is permissive, so mutant 4 (`2026-08-04`) survives. | State `regime == UkMiFirWithFlexibility` iff any flag is set, else `UkMiFirStrict`. |
| 11 | "Is `Required`" fails for a fractional basis. | `LimbDFractionalRight`, R9 `False` → `IndeterminatePre2028Fractional`. |
| 14 | No non-FX precondition. | `is_fx=T`, `flex.fx=T`, EMIR conditions met → `Relief` via the FX gate. |
| 19 | "Gives `LimbCBasket`" fails under `Mar14` for FX. | Basis is `ExcludedFxDerivative`. Also needs `admission_requested` not matching. |
| 20 | **False.** Contradicts Step 3 and Law 16. | `2028-05-02`, `is_fx=T`, `InstrumentIndex{[], confirmed=False}` → `NotRequired`/`OutOfScope`. Add `!(Mar14 && fx_carveout)`. |
| 21 | Needs non-FX and no direct or fractional match. | |
| 23 | Second clause ("ignores both flags") is false. | R5 `False`, R6 `True`, `admission_requested={uk}`: `instrument_absent_t7` still flips `Required` ↔ `OptionalVoluntaryReporting`. |
| 24 | No statement at all; mutants 19 and 20 have no killing claim. | `2027`, `flex.eu_only`, `direct={gib}`: R3 flips `Required` ↔ `Relief`. `2027`, `direct={uk_overseas_mtf_otf}`: R7 flips `NotRequired` ↔ `Required`. |

Missing claims:
- Status by regime for the unconfirmed index (`IndeterminateMustConfirm` versus `IndeterminateConfirmOrVoluntaryReport`).
- Confirmed-zero index in the flex window is `OptionalVoluntaryReporting` iff `index_over_reporting`.
- Law 10 should add that `OptionalVoluntaryReporting` and `IndeterminateConfirmOrVoluntaryReport` are impossible under `UkMiFirStrict`.

**R4 — Reading 6 text contradicts Step 4.**
- With R6 `False` and R5 at default `True`, the row falls into the safe-harbour branch and returns `OptionalUnderFirdsSafeHarbour`. Reading 6 says it returns `Required`.
- So the R6 toggle only relabels one optional status as another, and Panel 4 will show affected rows with no practical change.
- Reading 6 is also keyed on the T+7 flag. `MAR 14.5.5G(1)` is keyed on "not yet admitted and included" at trade time. Trades under 7 working days old therefore come out `Required`. That is conservative, but state it.

**R5 — Panel 3 contradicts Reading 13 and Law 14.**
- Panel 3 lists EU-listed options on UK shares as "moving from EU-only direct relief … to `Required`".
- Under v2 these rows are `Required` throughout 2026–2028. Only the basis changes (`LimbADirectVenue` → `LimbBImmediateUnderlying`).

**R6 — Limb (d) uses `instrument_absent_t7` without saying which record it means.**
- If it means the traded fractional right, the flag is always true, as it was for CFDs in Pass 2 H4.
- Every `Mar14` fractional row then becomes `OptionalUnderFirdsSafeHarbour`, and Panel 3's "Indeterminate → Required" never happens.
- Law 22 hides this by fixing `absent=False`.

**R7 — Reading 13 is a purposive reading with no switch.**
- Read literally, Table 1 and its "Upcoming RCA" test relieve a Eurex-only option on a UK share (Pass 1 said so).
- The model hard-codes `Required`, so Panel 1 will flag firms that follow the FCA's own RCA heuristic.
- The `upcoming_rca` cross-check will disagree with the model on these rows.
- Add a switch, or tag these exceptions as reading-dependent.

**R8 — EU-only relief on an unconfirmed index (only when R12 is `True`).**
- **Case:** `InstrumentIndex{[{eu}], confirmed=False}`, `flex.eu_only`.
  - Model: `Relief`.
  - Problem: the unconfirmed remainder may include UK constituents.
- Require `constituents_confirmed` before granting relief on `LimbCIndex`.

### LOW
- **Lower date bound.** The source gives IP completion as "31 December 2020 11.00 p.m."; the model accepts all of `2020-12-31`. Use `2020-12-31T23:00:00Z` or `2021-01-01`.
- **§8.2 commencement.** The draft "UK trading venue" amendment is in Annex A and commences on `[date 1]`. Only `MAR TP 5` (Annex D Part 2) is `[date 2]`.
- **Mutant mapping.** "20 Mutants — 1:1 with Killing Laws" is not true (3 and 4 → Law 9; 6 and 7 → Law 18; 19 and 20 → Law 24). There are no mutants for the R12, R6, R9 or R10 switches, TOTV-limb deletion, or the index flex flag.
- **`uk_trading_venue` comment.** "UK RIE" is the CP draft Glossary wording. Before 2028, Art. 2(1)(13A) and (16A) say "UK regulated market".
- **Paragraph citation.** The "para 3.13" quotes are in the response box after para 3.13.
- **Column conflict.** Behaviour is undefined if `asset_class=adr_gdr` and `underlying_kind=none`.

## Quotation Check

Every double-quoted string in §2 matches its source after whitespace and quote-style normalisation, **except**:

1. **`MAR 14.5.5G(4)` fails.** The spec has "reportable financial instruments not included in the list…". The source has "reportable financial instruments **are** not included in the list of financial information reference data published by the FCA."
2. **`MAR 14.14.1R(7)` fails.** There is an ellipsis inside a single quoted string. Split it into two strings, as was done for Glossary limb (a). Both halves match on their own.
3. **Art. 26(2) block is conditional.** The source reads "a [F3UK, Gibraltar or EU trading venue]" and "(a)financial". The quote matches only if `check_quotations.py` strips `[Fn …]` annotation markers and ignores the missing space after limb letters. Punctuation stripping alone leaves "F3UK". Add that rule or split the quote. The short §1 substring "UK, Gibraltar or EU trading venue" does match.

Everything else in §2 passes, including the Glossary redline substrings (all eight) and both halves of the previously spliced FX quote. Page and paragraph references are correct, subject to the para 3.13 note above. The §2 header claim that all strings "match the source text directly" is false until items 1–3 are fixed.
