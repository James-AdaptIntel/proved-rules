## Confirmed Defects

### CRITICAL

**C1. FX relief is gated at firm level; PS26/15 para 3.13 gates it per transaction.**
- **Case:** `Context{trade_date: 2027-02-10, use_supervisory_flexibility: True, subject_to_uk_emir: True}`, `is_fx_derivative: True`, `direct.traded_or_admitted.uk_trading_venue: True`. The firm files no UK EMIR report for this trade (for example it acts as agent; whether a report arises turns on UK EMIR Art. 9, which is not in the bundle).
- **Model:** `ReliefUnderSupervisoryFlexibility`; Panel 2 says "switch off immediately".
- **Source:** `Required`. Para 3.13: "We will not take supervisory action against firms that do not submit transaction reports for FX derivatives during the implementation period (…), **provided these firms submit UK EMIR data for the same transactions**."
- **Conflict the spec hides:** Table 1 uses a looser, firm-level test ("provided these firms are subject to UK EMIR reporting requirements"). The spec adopts the looser test without registering it as a Reading.
- **Fix:** add a per-trade `uk_emir_reported` fact to `Case` and require both conditions.

### HIGH

**H1. The FX branch pre-empts EU-only relief.**
- **Case:** `--firm-type uk_branch_non_emir`, `trade_date=2027-02-10`, `is_fx_derivative=true`, `direct_venues=eu`.
- **Model:** `Required`, flagged as the "UK-branch FX trap".
- **Source:** relief. The EU-only row of Table 1 has no EMIR condition: "We will not take action against firms which do not report transactions in financial instruments which are only tradeable on EU trading venues during the implementation period."
- **Consequence:** Law 5 as drafted would machine-prove this bug.

**H2. `otc_firds_totv_match` carries no venue attribution.**
- **Case:** `trade_date=2028-05-02`, non-FX OTC derivative, `direct_venues=none`, `otc_firds_totv_match=true`, where the matching FIRDS record comes from an EU venue.
- **Model:** `Required` / `LimbAOtcTotvMatch`.
- **Source:** out of scope. Limb (a) requires "traded on a qualifying trading venue".
- **Why the flag is unsafe:** FIRDS is not UK-only. MW70: "FCA FIRDS also includes instrument reference data reported to ESMA by EEA trading venues and SIs." Removal of EU records is only under consideration (CP26/34 para 3.14: "we are considering removing these instruments from FCA FIRDS ahead of 3 April 2028"). SI-submitted records are also retained (PS para 5.30).
- **Flexibility regime:** the same trade in 2027 has no relief path. Step 4's "UK venue on the matched basis" test is undefined for this basis.
- **Pre-2028 test differs:** the governing TOTV test is the ESMA opinion of 22 May 2017 (CP para 2.6; not in the bundle), not the `MAR 14.5.4G` field-subset test.
- **Fix:** replace the Bool with `totv_match: Venues`.

**H3. Reading 6: admission-requested-only under `Mar14` is hard-coded `Required`.**
- **Case:** `trade_date=2028-06-01`, `direct_admission_requested_venues=uk`, `direct_venues=none`, instrument not in FIRDS, default readings.
- **Model:** `Required` / `LimbADirectVenue`.
- **Source:** elective.
  - `MAR 14.5.5G(1)`: a firm "may elect to submit a transaction report" for instruments "that have not yet been admitted to trading and included in the list … but for which a request for admission has been made".
  - `MAR 14.14.1R(7)`, a rule, describes the 14.5.5G cases as ones "where the firm has elected to submit a transaction report where it is not required to".
  - PS response after para 5.29: "Allow firms to submit transaction reports … before they are admitted to trading without first determining the reportability of the instrument." Reference data is only owed "when the instrument is admitted to trading", so these instruments are structurally absent from FIRDS.
- **Tension:** Glossary limb (a) points the other way. This needs a switch and a distinct basis (`LimbAAdmissionRequested`). Today the two cases share one `Basis` and cannot be told apart.
- **Pre-2028:** `Required` is correct under Art. 26(2)(a).

**H4. Reading 10: an unconfirmed index is treated as known-out-of-scope.**
- **Case:** `underlying_kind=index`, `constituent_venues=none` (firm has not decomposed the index), `index_constituents_confirmed=false`.
- **Model:** `NotRequired` on `2026-07-01`; `OptionalVoluntaryReporting` on `2027-01-10`.
- **Source:** scope is objective and the firm must determine it.
  - Art. 26(2)(c) and Glossary limb (c) do not depend on what the firm has checked.
  - MW65 p.4: "We expect firms to have arrangements in place to determine when an instrument is in scope for transaction reporting."
  - `MAR 14.5.5G(3)` permits reporting without confirming. It does not permit non-reporting without confirming.
- **Required output:** indeterminate ("report or confirm"), never `NotRequired`.
- **Structural cause:** `constituents_confirmed` is never read by `assess`. `Readings` has no Reading-10 switch, although Panel 4 claims to toggle one.

**H5. `absent_from_firds_after_7_working_days` is one Bool; `MAR 14.5.3G` tests "an instrument or any underlying instrument".**
- **Case:** `trade_date=2028-05-10`, `apply_firds_t7_safe_harbour=True`, OTC CFD (never in FIRDS itself), `immediate_venues=uk` (underlying is in FIRDS), flag `true` because the CFD is absent.
- **Model:** `NotRequiredUnderFirdsSafeHarbour`.
- **Source:** `Required` / limb (b). PS response after para 5.14: "If the instrument **(or its underlying)** is not in FCA FIRDS by T+7, there would be no obligation to report."
- **Why it matters:** this is the under-reporting pattern in the spec's own demo mix ("T+7 FIRDS-absent OTC derivatives").
- **Fix:** the flag must refer to the instrument that carries the matched basis.

**H6. The whole `Mar14` branch rests on a legislative act that is not in the register.**
- **Case:** `trade_date=2028-04-03`, `direct_venues=eu`.
- **Model:** `NotRequired`; Laws 6 and 8 state this as proved.
- **Source in the bundle:** Art. 26(2) is still in force on 11 December 2026 with "UK, Gibraltar or EU trading venue". Note F1 shows the FSMA 2023 revocation commenced only for other provisions.
- **What the FCA actually says:** PS para 3.7 response: "The scope of the transaction reporting regime is set in legislation, which the Treasury has confirmed they will repeal". CP para 3.13: the Treasury "intends to amend this legislation".
- **Fix:** add the Treasury commencement or repeal instrument to the register as a pending source, and state the dependency in `rule.json`.

### MEDIUM

**M1. Reading 5's default is mis-justified for `Mar14`.**
- **Case:** `trade_date=2028-05-10`, `direct_venues=uk`, instrument absent from FIRDS at T+7, default readings.
- **Model:** `Required`, described as the "Market Watch 70 posture".
- **Source:** MW70 describes the current regime. For MAR 14 the FCA says the opposite: "We will move ahead with our proposal to make FCA FIRDS a golden source"; "there would be no obligation to report" (response after para 5.14).
- **Omitted text:** the spec leaves out the first sentence of `14.5.3G`: "A transaction reporting firm should use the financial instrument reference data published by the FCA to determine whether an instrument is a reportable financial instrument."
- **Audit question answered:**
  - It covers all limbs ("instrument or any underlying instrument"; "irrespective of where the transaction was executed").
  - It applies only from `2028-04-03`; there is no Table 1 row for it.
  - Its application to limb (d) reference instruments is not addressed.
  - `MAR 14.5.5G(4)` makes the residual status elective rather than prohibited.

**M2. Reading 10: a confirmed-zero index under `Mar14` returns `OptionalVoluntaryReporting`.**
- **Case:** `trade_date=2028-05-02`, index, all constituents `third_country`, `index_constituents_confirmed=true`.
- **Source:** `MAR 14.5.5G(3)` covers only "has not confirmed". The Table 1 over-reporting tolerance ends on 2 April 2028. `MAR 14.14.1R(7)` and `14.15.3R(3)` require firms to avoid and cancel reports with no obligation, outside 14.5.5G.
- **Weight of CP para 2.31:** it is consultation narrative. Its own Example 11 is the unconfirmed case ("has not made an assessment to determine whether the underlying index contains at least one reportable financial instrument").
- **Literal answer:** `NotRequired`. This must be a switch.

**M3. Reading 9 before 2028: a definite `NotRequired` and an "Entering" label are not supported.**
- **Case:** `trade_date=2026-12-11`, `is_article_89_fractional_right=true`, `fractional_ref_venues=uk`, `direct_venues=none`, `underlying_kind=none`.
- **Model:** `NotRequired`; Panel 3 shows it "entering" in 2028; the demo plants these as unreported.
- **Source:** the PS frames limb (d) as clarification, not expansion. Para 3.34: "We proposed to clarify the treatment of fractional instruments within the transaction reporting regime". Para 3.36: "firms are already reporting fractional instruments, but with divergent interpretations". There is no Table 1 relief.
- **Fix:** a pre-2028 switch, and no "entry" message.

**M4. Quotation integrity; several quotes will fail `check_quotations.py`.**
- The "Firms which are not subject to UK EMIR reporting requirements, such as UK branches of third country firms, must continue to meet applicable MiFIR transaction reporting requirements during the implementation period" quote appears nowhere. It splices para 3.13 with Table 1.
- The `reportable financial instrument` block is a reconstruction. The instrument is an amendment mark-up (for example "financial instruments which are a financial instrument which is admitted to trading or are is traded on…").
- "even if the index does not contain any reportable financial instruments" is CP para 2.31 only. PS Table 1 uses different words.
- `MAR TP 5` is cited as operative. It is consultation draft text ("FCA 202X/YY", in force "[date 2]"). The "UK trading venue" glossary amendment is draft too.

**M5. Reading 1 wording is contradicted by CP para 2.6.**
- The spec says ESMA Guidelines §5.32 will "govern … from `2028-04-03` onward".
- CP para 2.6: "The final Transaction Reporting User Pack will replace the existing EU non-legislative materials listed in paragraph 2.2 from 3 April 2028. We will withdraw these in April 2028."
- From commencement the principle survives only if the TRUP carries it over. Law 1 must be labelled TRUP-contingent for `Mar14`.

**M6. The blotter mapping loses limb (b) for depositary receipts and convertibles; a Panel 1 label is wrong.**
- **Case:** `asset_class=equity`, `direct_venues=third_country`, `underlying_kind=none`, for a US-only ADR over a UK-traded share.
- **Model:** `NotRequired`.
- **Source:** `MAR 14 Annex 1` Field 45 treats these as having underlyings: "For American depository receipts, global depository receipts and similar instruments, the ISIN of the financial instrument on which those instruments are based"; "For convertible bonds, the ISIN of the instrument the bond can be converted to". That gives limb (b), `Required`.
- **Panel 1 label:** "US option on a UK share" is listed as over-reporting. That instrument is itself limb (b) and `Required`. Only a CFD on such an option is out of scope under MW65.

**M7. The "UK-continuing" venue set in step 4 is undefined for `uk_overseas_mtf_otf`.**
- **Case:** `trade_date=2027-03-01`, `direct_venues=uk_overseas_mtf_otf;eu`, `uk_overseas_mtf_otf_pre_2028=False`.
- **Model:** the instrument qualifies only through the EU venue, so it gets relief, yet it is in scope under `Mar14`.
- **Source:** the instrument is not "only tradeable on EU trading venues".
- **Fix:** define the set as the `Mar14` qualifying set (plus Gibraltar per Reading 3).

### LOW

- **L1.** `not_covered` cites branch provisions as `MAR 14.13.25R–31G`. In the made instrument they are `14.13.26R–14.13.32G`; `14.13.25R` is "Provision of service to a client without ID". The PS body and Appendix 1 numbering is stale.
- **L2.** `MAR TP 5` is at pp. 14–16 of 18 of the draft instrument, not "pp. 12–15".
- **L3.** Several register items cannot be verified from the bundle:
  - the PS publication day "3 August 2026" (the text says only "August 2026");
  - the CP publication day "2 October 2026";
  - the HTTP 200 claims;
  - the whole Infinox item, which has no source in the bundle.
- **L4.** `S.I. 2024/1071` is the commencement instrument. The Art. 26(3) revocation is by FSMA 2023 Sch. 2 para. 50(c)(i).
- **L5.** `trade_date` has no lower bound. The "UK, Gibraltar or EU trading venue" wording was "substituted (31.12.2020)" (F3), so the model is wrong for earlier dates.
- **L6.** The schema hardcodes "Field 3 & 20–37" from `MAR 14.5.4G`. `MAR 15 Annex 1` Table 3 as made has fields 1–36, with derivative fields at 19–36. The cross-reference in the source is stale.
- **L7.** Reading 10 cites `MAR 14.13.24G` as requiring a qualifying constituent. It only permits non-FIRDS ISINs. The requirement comes from limb (c) and `14.13.23R(1)`.

## Unstated Readings & Open Judgment Calls

**Hidden readings on the default path**

1. **EU-only relief is extended to limb (b)/(c) OTC derivatives.** This affects about 20% of the demo blotter.
   - Table 1 covers "financial instruments which are only tradeable on EU trading venues", identified by their own "Upcoming RCA".
   - A CFD on an EU-only share is not tradeable on any venue and has no FIRDS record.
   - The purposive extension is plausible but unregistered, and it points toward under-reporting. Make it a numbered Reading with a switch.
2. **Relief is tested on the first-matching limb only.**
   - Example: a Eurex-only option on an LSE share is limb (a) via the EU, so the model gives relief. Under `Mar14` it is limb (b) and `Required`.
   - Table 1 read literally supports relief. Its purpose (instruments leaving scope) does not.
3. **Flexibility is gated on `trade_date ≥ 2026-08-03`.**
   - PS para 6.13: "We do not expect firms to correct errors or omissions and notify us about issues affecting areas where we are taking a flexible supervisory approach during this period."
   - Panel 1 will list historic EU-only or FX omissions as live blind spots without this caveat.
4. **"EU trading venue" is modelled as "EU/EEA".** Art. 2(1)(16A) and (16B) are not in the bundle. MW65's "EEA" language pre-dates 31 December 2020.
5. **Pre-2028 `admission_requested` is venue-filtered.** Art. 26(2)(a) has no venue qualifier on "request for admission to trading"; FCA 2026/52 adds "to a qualifying trading venue". Law 13 bakes in the narrower reading.
6. **Pre-2028 "at least one constituent" rests on MW65, not on the text of Art. 26(2)(c).** The model also treats "admitted" as equivalent to "traded" for underlyings. Field 45 and `14.13.23R` support that, but limb (b) says only "traded on".
7. **The perimeter of `is_fx_derivative` is undefined.** Cross-currency swaps and multi-currency swaptions are still referenced in Field 43. CFDs on FX futures are another open case.
8. **Nesting is not representable.** Examples are a basket containing an index, or two-underlying instruments that are not baskets (CP para 2.35).
9. **Legislation or FIRDS may change before 3 April 2028** (CP paras 3.13–3.14). That could move the scope boundary and remove the "Upcoming RCA" test.

**Verdicts on the numbered Readings**

| Reading | Verdict |
|---|---|
| 1 | Defensible as an assumption. Wording is wrong (M5). |
| 2 | Defensible; consistent with the MW65 CFD-on-option example. |
| 3 | Default `False` is defensible and conservative. Table 1 names "EU trading venues" only; the "non-GB" sentence describes EU-only instruments and does not define the class; the PS mentions Gibraltar only at Art. 26(11) "Not restated". Nothing in the bundle shows Gibraltar-only instruments are in FIRDS. `True` is unsupported. |
| 4 | Defensible (PS paras 1.19, 6.13; Commencement C). Relies on draft TP 5 and H6. |
| 5 | See M1 and H5. |
| 6 | See H3. |
| 7 | Cannot be determined from the bundle; Art. 2(1)(16A) and the "UK MTF"/"UK OTF" definitions are absent. Limb (b) of "qualifying trading venue" sits separately from "UK trading venue", which implies such venues are not UK trading venues and favours `False`. The PS discusses no scope expansion, which favours `True`. Do not assert either as legally accurate; report both. |
| 8 | Defensible. It rests on PS narrative (para 3.13), not rule text. |
| 9 | From 2028: correct. The "but excluding" tail is flush text applying to (a)–(d), and (d) picks up the admission-request branch of (a). Before 2028: see M3. |
| 10 | See H4 and M2. |

## Verified Accuracies

- **Art. 26:** paras (1) and (2)(a)–(c) with the closing sentence are verbatim (annotations stripped). The (11) summary is accurate. "Up to date … 11 December 2026" and the 06/07/2026 amendment are confirmed.
- **MW65:** the p.4 indices/baskets quote and the p.5 immediate-underlying quote are verbatim, with correct page references.
- **MW70:** the scope quote is verbatim; published 03/10/2022.
- **PS26/15 narrative and tables:**
  - Derivation table p.61: Art. 26(2) maps to the Glossary; Art. 26(11) is "Not restated".
  - Para 3.13 crypto and currency-derivative wording (p.12).
  - Table 1 EU-only, index and basket rows (pp. 49–50).
  - Para 3.36; the p.42 SI statement; 65 fields reduced to 52.
- **FCA 2026/52:** made 30 July 2026; "comes into force on 3 April 2028".
  - Glossary: `qualifying trading venue`, `request for admission to trading` and `transaction reporting firm` are accurate.
  - Rules and guidance: `MAR 14.5.1R`, `14.5.2G`, the `14.5.3G` second sentence, `14.5.4G` (including disapplication of the ESMA opinion), `14.5.5G(1)` and `(3)`, `14.13.22G`, `14.13.23R`, `14.13.24G` and `14.15.4G` (3 years) are accurate.
- **CP26/34:**
  - Consultation closes 6 November 2026.
  - Paras 1.8–1.10 (TRUP in Q1 2027; final by 3 April 2027).
  - Para 2.6 (Level 3 materials remain until April 2028).
  - Para 2.31 quote.
  - Para 3.14 "dependent on the Treasury changing the underlying legislation".
  - Draft `TP 5.1.4G` wording and the 31 March – 2 April 2028 window in `TP 5.2.1G`.
  - Draft "UK trading venue" definition with the FCA 2025/61 editor's note.
- **Mechanisms:**
  - `Mar14` from `2028-04-03`; flexibility from `2026-08-03`.
  - Gibraltar and EU venues dropped from the `Mar14` set.
  - The FX exclusion applies across all limbs under `Mar14`.
  - Limb (d) is `Mar14`-only and references limb (a).
  - Admission request appears only in limb (a).
  - Third-country-listed derivatives on UK underlyings are caught by limb (b) (Fields 34 and 40).
  - Package legs are assessed individually.
