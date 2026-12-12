# UK transaction reporting instrument scope (UK MiFIR Art. 26(2) and FCA MAR 14)

When an investment firm executes an in-scope transaction, is the financial instrument within the scope of UK transaction reporting on that UTC execution date, under which statutory limb, and with what optional, indeterminate, or supervisory-flexibility treatment? This rule models instrument scope across **UK MiFIR** (Regulation (EU) No 600/2014, Article 26(2) and Article 2(1)), **FCA Market Watch 65 and 70**, the FCA's transitional **supervisory flexibility window** (3 August 2026 to 2 April 2028 under **PS26/15** Chapter 3 and Chapter 6 Table 1), and the replacement FCA Handbook regime (**MAR 14**, Glossary definitions, and **MAR 15** cross-references made in **FCA 2026/52** and supplemented by consultation **CP26/34** / draft **MAR TP 5**), taking effect on **3 April 2028**.

**This is not legal advice and decides no firm's regulatory obligation.** No financial-markets or regulatory lawyer has checked this reading yet (`reviewed_by: null` in [`rule.json`](rule.json)). Every place where the wording leaves a choice is listed under [Readings taken](#readings-taken), and nine of those choices are exposed as formal switches (`readings`) in the rule's input.

**Pending legislation and upcoming TRUP watch.** Commencement of the `MAR 14` instrument-scope narrowing on 3 April 2028 depends on HM Treasury repealing the statutory UK MiFIR transaction-reporting scope provisions before that date (`PS26/15` para. 3.7 response; `CP26/34` para. 3.13). In addition, `CP26/34` para. 2.6 states that legacy EU Level 3 guidance (including ESMA Guidelines §5.32 on immediate underlyings) will be withdrawn on 3 April 2028 and replaced by the FCA's new Transaction Reporting User Pack (TRUP), due in final form by **3 April 2027** (`review_by: 2027-04-30`).

## Sources

Read on 11 December 2026. [`sources.json`](sources.json) records the day each was read and the SHA-256 of what was read. Every passage in double quotation marks on this page, in `rule.json`, in `examples.json`, and in the comments of the `.bend` files is a verbatim quotation from one of these seven sources, and [`check_quotations.py`](../../check_quotations.py) checks every quotation word for word (`not_quotations: []`).

1. **UK MiFIR — Regulation (EU) No 600/2014, Article 26** ([legislation.gov.uk/eur/2014/600/article/26](https://www.legislation.gov.uk/eur/2014/600/article/26)).
   - *Version type:* Revised assimilated EU law as amended by UK statutory instruments.
   - *Point-in-time date:* In force as at `11 December 2026`; latest applied amendment is `6 July 2026` (Financial Services and Markets Act 2023, Sch. 2 para. 50(c)(i), commenced by `S.I. 2024/1071`, reg. 9(b)(v)). The `"UK, Gibraltar or EU trading venue"` wording took effect on IP completion day (`31 December 2020 11.00 p.m.`, `S.I. 2018/1403`).
   - *Territorial extent:* United Kingdom (with cross-references to Gibraltar and EU/EEA trading venues).
   - *Commencement & outstanding changes:* In force. `legislation.gov.uk` carries an outstanding-changes notice for FSMA 2023 (`2023 c. 29`, s. 86(3), Sch. 1 Pt. 1, prospective revocation of retained MiFIR pending HM Treasury commencement SI ahead of `3 April 2028`, plus unapplied Sch. 2 para. 23 on Art. 26(3)).
2. **UK MiFIR — Regulation (EU) No 600/2014, Article 2(1)** ([legislation.gov.uk/eur/2014/600/article/2](https://www.legislation.gov.uk/eur/2014/600/article/2)).
   - *Version type:* Revised assimilated EU law.
   - *Point-in-time date:* In force as at `11 December 2026` (`S.I. 2018/1403`, reg. 26(2)(a), effective `31 December 2020`).
   - *Territorial extent:* United Kingdom.
   - *Commencement & outstanding changes:* In force; same prospective FSMA 2023 Sch. 1 Pt. 1 revocation notice and prospective `Art. 2.1(17)` amendment (`2023 c. 29 Sch. 2 para. 19(a)`).
3. **Financial Services and Markets Act 2000 (Regulated Activities) Order 2001 (`S.I. 2001/544`), Article 89** ([legislation.gov.uk/uksi/2001/544/article/89](https://www.legislation.gov.uk/uksi/2001/544/article/89)).
   - *Version type:* Revised UK Statutory Instrument.
   - *Point-in-time date:* As revised and checked on `11 December 2026` (Art. 89(1) as amended by `S.I. 2006/2383` and `S.I. 2009/1342`).
   - *Territorial extent:* United Kingdom.
   - *Commencement & outstanding changes:* In force; `legislation.gov.uk` lists prospective revocation of the whole Order by `2023 c. 29 Sch. 1 Pt. 5` and cryptoasset amendments (`S.I. 2026/102`, `S.I. 2026/1219`).
4. **FCA Market Watch 65** (September 2020) ([fca.org.uk/publication/newsletters/market-watch-65.pdf](https://www.fca.org.uk/publication/newsletters/market-watch-65.pdf)).
   - *Version type:* Published FCA supervisory newsletter (non-Handbook guidance).
   - *Point-in-time date:* September 2020 (read `11 December 2026`).
   - *Territorial extent & status:* UK firms subject to MiFIR transaction reporting; references Section 5.32 of the ESMA Guidelines (active EU Level 3 material until `3 April 2028` per `CP26/34` para. 2.6).
5. **FCA Market Watch 70** (October 2022) ([fca.org.uk/publications/newsletters/market-watch-70](https://www.fca.org.uk/publications/newsletters/market-watch-70)).
   - *Version type:* Published FCA supervisory newsletter.
   - *Point-in-time date:* Published October 2022 (webpage system-updated `05/10/2026` with no content change; read `11 December 2026`).
   - *Territorial extent & status:* UK firms, trading venues, and SIs; note `PS26/15` p. 42 confirms SI instrument reference data obligations ceased in practice post-`PS25/17` and are removed in `MAR 15`.
6. **FCA Policy Statement PS26/15: Improving the UK transaction reporting regime** (August 2026, including Appendix 2 made legal instrument **FCA 2026/52**) ([fca.org.uk/publication/policy/ps26-15.pdf](https://www.fca.org.uk/publication/policy/ps26-15.pdf)).
   - *Version type:* Published FCA Policy Statement and made FCA Handbook legal instrument (`Markets in Financial Instruments (Record Keeping, Transaction Reporting and Financial Instrument Reference Data) Instrument 2026`, made by the Board on `30 July 2026`).
   - *Point-in-time date:* Published August 2026; supervisory flexibility applies from `3 August 2026` until commencement.
   - *Territorial extent:* United Kingdom.
   - *Commencement & outstanding changes:* Legal commencement of `FCA 2026/52` is `3 April 2028`, contingent on HM Treasury repealing statutory UK MiFIR transaction-reporting scope.
7. **FCA Consultation Paper CP26/34: Preparing for the new transaction reporting regime** (October 2026, including Appendix 1 draft instrument `FCA 202X/YY` and draft `MAR TP 5`) ([fca.org.uk/publication/consultation/cp26-34.pdf](https://www.fca.org.uk/publication/consultation/cp26-34.pdf)).
   - *Version type:* Published FCA Consultation Paper and **draft** Handbook instrument (`FCA 202X/YY`).
   - *Point-in-time date:* October 2026 (consultation closed `6 November 2026`; read `11 December 2026`).
   - *Territorial extent:* United Kingdom.
   - *Commencement & outstanding changes:* Not yet made law; draft `UK trading venue` Glossary amendment sits in Annex A (`[date 1]`), and draft `MAR TP 5` sits in Annex D Part 2 (`[date 2]`).

### Key passages quoted verbatim

**UK MiFIR Article 26:**

- **Article 26(1):** "Investment firms which execute transactions in financial instruments shall report complete and accurate details of such transactions to the competent authority as quickly as possible, and no later than the close of the following working day."
- **Article 26(2):** "The obligation laid down in paragraph 1 shall apply to:"
  - Limb (a): "financial instruments which are admitted to trading or traded on a" ... "UK, Gibraltar or EU trading venue" ... "or for which a request for admission to trading has been made;"
  - Limb (b): "financial instruments where the underlying is a financial instrument traded on a" ... "UK, Gibraltar or EU trading venue"
  - Limb (c): "financial instruments where the underlying is an index or a basket composed of financial instruments traded on a" ... "UK, Gibraltar or EU trading venue"
  - Off-venue application: "The obligation shall apply to transactions in financial instruments referred to in points (a) to (c) irrespective of whether or not such transactions are carried out on the" ... "UK, Gibraltar or EU trading venue"
- **Article 26(11):** Defines a Gibraltar trading venue as a "Gibraltar regulated market, a Gibraltar multilateral trading facility or a Gibraltar organised trading facility" under Gibraltar's Financial Services (Markets in Financial Instruments) Act 2018.

**UK MiFIR Article 2(1) and RAO Article 89:**

- **Article 2(1)(14A) (`UK MTF`) and (15A) (`UK OTF`):** A multilateral system "operated by a UK investment firm or market operator", where "an investment firm or market operator is a UK investment firm or market operator if it has its head office in the United Kingdom".
- **Article 2(1)(16A):** `UK trading venue` "means a UK regulated market, a UK MTF or a UK OTF;"
- **Article 2(1)(16B) and (62)(e):** `EU trading venue` "means an EU regulated market, an EU MTF or an EU OTF;" and references "to an EU regulated market, EU MTF or EU OTF include EU regulated markets, MTFs and OTFs in EEA countries;"
- **RAO Article 89(1):** "Subject to paragraphs (2) to (4), any right to or interest in anything which is specified by any other provision of this Part" (subject to exclusions in paragraphs (2)–(4)).

**FCA Market Watch 65 (pp. 4–5) and Market Watch 70:**

- **Non-EEA indices and baskets (`Market Watch 65`, p. 4):** "Some firms have misinterpreted these requirements and failed to submit transaction reports for transactions executed in non-EEA listed indices or baskets composed of one or more financial instruments admitted to trading on an EEA trading venue. We expect firms to have arrangements in place to determine when an instrument is in scope for transaction reporting."
- **Immediate vs ultimate underlying (`Market Watch 65`, p. 5):** "For transactions executed in derivatives and other financial instruments with an underlying, the underlying instrument code (RTS 22 Field 47) should be reported with the ISIN of the immediate underlying instrument. We have observed transaction reports where the 'ultimate' underlying instrument has been identified and erroneously used to determine whether the financial instrument is in scope for transaction reporting." And: "For example, where a transaction is executed in a CFD on an equity option, the option contract should be reported as the underlying instrument, and used as the basis for determining scope for transaction reporting. As set out in Section 5.32 of the Guidelines on transaction reporting, order record keeping and clock synchronisation under MiFID II, the underlying equity should not be used to make this determination."
- **FIRDS vs statutory scope (`Market Watch 70`):** "FCA FIRDS also includes instrument reference data reported to ESMA by EEA trading venues and SIs." And: "the scope of transaction reporting requirements is determined by whether an instrument is admitted to trading or traded on a trading venue, and not whether it is reported by an SI or is in FCA FIRDS."

**FCA PS26/15 and Made Instrument FCA 2026/52 (Glossary, MAR 14, Chapter 3, Chapter 6 Table 1):**

- **Derivation table (Appendix 1, p. 61):** `Art 26(2)` maps to Glossary `reportable financial instrument`; `Art 26(11)` (`Definition of Gibraltar qualifying trading venue`) is "Not restated."
- **Glossary `qualifying trading venue` (`FCA 2026/52` Annex A, p. 3):** "(a) a UK trading venue; or" and "(b) an MTF or OTF operated by an overseas firm from an establishment in the UK."
- **Glossary `reportable financial instrument` (`FCA 2026/52` Annex A, pp. 4–5; note Appendix 2 prints redline deletions inline beside underlined insertions):** applies "in SUP 17A, MAR 13, MAR 14 and MAR 15" to:
  - `(a)` an instrument "admitted to trading or" ... "traded on a qualifying trading venue," or where "admission to trading to a qualifying trading venue has been made;"
  - `(b)` "a financial instrument where the underlying is a financial instrument traded on a qualifying trading venue; and"
  - `(c)` "a financial instrument where the underlying is an index or a basket composed of" ... "at least one financial instrument traded on a qualifying trading venue.; or"
  - `(d)` "an instrument which constitutes a right or interest under article 89 of the Regulated Activities Order in a financial instrument included in paragraph (a),"
  - Tail carve-out: "but excluding options, futures, swaps, forward rate agreements and any other derivative contracts relating to currencies which may be settled physically or in cash."
- **Cryptoasset derivatives (`PS26/15` response after para. 3.13, p. 12):** "This change applies to options, futures, swaps, forward rate agreements and any other derivative contracts relating to currencies which may be settled physically or in cash. It does not apply to derivative contracts relating to cryptoassets."
- **Glossary `request for admission to trading` (`FCA 2026/52` Annex A, p. 3):** "in MAR 14 and MAR 15, where a request for admission to trading has been initiated in accordance with the rules of that qualifying trading venue."
- **`MAR 14.5.3G` (T+7 FIRDS golden source) and `PS26/15` para. 5.14 response:** "A transaction reporting firm should use the financial instrument reference data published by the FCA to determine whether an instrument is a reportable financial instrument. Where an instrument or any underlying instrument is not present in the financial instrument reference data within 7 working days of the execution of a transaction, a transaction reporting firm may conclude that the instrument is not a reportable financial instrument." And `PS26/15` p. 39: "If the instrument (or its underlying) is not in FCA FIRDS by T+7, there would be no obligation to report. This is clarified in MAR 14.5.3G." ("irrespective of where the transaction was executed.")
- **`MAR 14.5.4G(2)` (OTC TOTV matching):** Refers to "instrument classification (field 3) and applicable derivative fields (fields 20-37)" in FCA FIRDS (note: made `MAR 15 Annex 1` Table 3 runs derivative fields 19–36) and disapplies the ESMA 22 May 2017 TOTV opinion.
- **`MAR 14.5.5G(3)` and `(4)` (Voluntary reporting):** `(3)` covers "Transactions in financial instruments where the underlying is an index composed of multiple instruments and the transaction reporting firm has not confirmed that at least one of those instruments is traded on a qualifying trading venue." And `(4)` covers cases where "reportable financial instruments are not included in the list of financial information reference data published by the FCA."
- **`MAR 14.14.1R(7)` and `MAR 14.15.3R(3)` (Avoidance and cancellation):** Firms must keep "mechanisms to avoid reporting any transaction where there is no obligation to report under MAR 14" ... "except where the firm has elected to submit a transaction report where it is not required to (see the guidance in MAR 14.5.5G);" and must cancel a submitted report "for which there is no obligation to report", "subject to MAR 14.5.5R" (a drafting cross-reference to `MAR 14.5.5G`).
- **`MAR 14 Annex 1` Field 45:** Treats depositary receipts using "the ISIN of the financial instrument on which those instruments are based" and convertible bonds using "the ISIN of the instrument the bond can be converted to" as having underlyings.
- **Supervisory flexibility (`3 August 2026` – `2 April 2028`, `PS26/15` response after para. 3.13, para. 6.13, and Table 1, pp. 12, 48–49):**
  - EU-only: "We will not take action against firms which do not report transactions in financial instruments which are only tradeable on EU trading venues during the implementation period. These instruments can be identified by their 'Upcoming RCA' value in FCA FIRDS. EU-only financial instruments have a non-GB value in this field."
  - FX (para. 3.13 response): "We will not take supervisory action against firms that do not submit transaction reports for FX derivatives during the implementation period (from 3 August 2026 until the new rules come into force on and including 3 April 2028), provided these firms submit UK EMIR data for the same transactions." And: "Firms which do not submit UK EMIR data, such as UK branches of third country firms, must continue to meet applicable requirements during the implementation period."
  - FX (Table 1): "We will not take action against firms which do not report transactions in FX instruments during the implementation period, provided these firms are subject to UK EMIR reporting requirements. Firms which are not subject to UK EMIR reporting requirements must continue to meet applicable MiFIR transaction reporting requirements."
  - Index over-reporting (Table 1): "We will not take action against firms which over-report transactions where the underlying is an index and none of the financial instruments in the index are reportable"
  - Basket reporting (Table 1): "We will not take action against firms which report underlying financial instruments within a basket which are not in FCA FIRDS, provided that at least one of the underlying financial instruments reported is in FCA FIRDS."
  - Historic flexibility errors (`para. 6.13`): "We do not expect firms to correct errors or omissions and notify us about issues affecting areas where we are taking a flexible supervisory approach during this period."

**FCA CP26/34 (October 2026):**

- **Level 3 withdrawal (`para. 2.6`):** "The final Transaction Reporting User Pack will replace the existing EU non-legislative materials listed in paragraph 2.2 from 3 April 2028. We will withdraw these in April 2028."
- **Index over-reporting narrative (`para. 2.31`):** "firms may voluntarily submit transaction reports for index-based transactions, even if the index does not contain any reportable financial instruments."
- **Draft `MAR TP 5.1.4G` (`Appendix 1`, p. 15 of 18):** Defines implementation date as "00:00 UTC, 3 April 2028" (with pre-implementation execution dates up to `23:59:59 UTC on 2 April 2028` governed by MiFIR scope under `TP 5.2.1G`).
- **Draft `'UK trading venue'` Glossary amendment (`Appendix 1`, p. 3):** Defines it as "a UK RIE, a UK MTF or a UK OTF" (incorporating `FCA 2025/61`).
- **Early FIRDS EU removal (`para. 3.14`):** "dependent on the Treasury changing the underlying legislation".

## Facts the rule takes as inputs & possible verdicts

### Inputs

Every venue field is a `Venues` object with four booleans (`uk_trading_venue`, `uk_overseas_mtf_otf`, `gibraltar_trading_venue`, `eu_trading_venue`); all four false means third-country-only or no venue.

| Input | Type | Meaning |
|---|---|---|
| `trade_date` | `YYYY-MM-DD` (UTC) | UTC execution date, on or after `2021-01-01` (Model requires `>= 2021-01-01`; `2028-04-03` or later selects `Mar14`). |
| `flexibility` | `{eu_only, fx, index_over_reporting}` | Optional per-area switches activating PS26/15 supervisory flexibility during `2026-08-03` to `2028-04-02` (all default `false`). |
| `subject_to_uk_emir` | `Bool` | Whether the executing firm is subject to UK EMIR reporting requirements (Table 1). |
| `uk_emir_reported_same_txn` | `Bool` | Whether UK EMIR data is submitted for this specific transaction (`PS26/15` para. 3.13 response). |
| `direct` | `{traded_or_admitted, admission_requested, totv_match}` | Three `Venues` objects: where the instrument is admitted/traded, where admission has been requested, and where a matching FIRDS TOTV record sits (`ESMA 2017 opinion` pre-2028 / `MAR 14.5.4G` from 2028). |
| `underlying` | `{kind, ...}` | `none`; `single_chain` (`immediate` `Venues` + optional `deeper` list); `instrument_index` (`constituents` list + `constituents_confirmed` boolean); or `basket` (`constituents` list). |
| `instrument_flags` | `{is_fx_derivative, is_crypto_derivative, is_article_89_fractional_right, fractional_ref_venues, fractional_ref_admission_requested}` | Currency-derivative flag, cryptoasset-derivative override, and RAO Art. 89 fractional-right flag with the referenced limb-(a) instrument's venues and admission-request venues. |
| `firds` | `{instrument_absent_t7, underlying_or_ref_absent_t7}` | Whether the traded instrument (for limb (a)) or its immediate underlying / all qualifying constituents / referenced limb-(a) instrument (for limbs (b)–(d)) is absent from FCA FIRDS at T+7 working days. |
| `readings` | `Object` *(optional)* | Nine formal switches exposing Readings 3, 5, 6, 7, 9, 10, 11, 12, and 13 (defaults listed below). |

### Outputs

- **`regime`:** `uk_mifir_strict`, `uk_mifir_with_flexibility`, or `mar_14`.
- **`status`:** `required`, `not_required`, `relief_under_supervisory_flexibility`, `optional_voluntary_reporting`, `optional_under_firds_safe_harbour`, `indeterminate_must_confirm`, `indeterminate_confirm_or_voluntary_report`, or `indeterminate_pre2028_fractional`.
- **`basis`:** `limb_a_direct_venue`, `limb_a_admission_requested`, `limb_a_otc_totv_match`, `limb_b_immediate_underlying`, `limb_c_index`, `limb_c_basket`, `limb_d_fractional_right`, `excluded_fx_derivative`, or `out_of_scope`.
- **`immediate_underlying_only_applied`:** `true` whenever `underlying` is `single_chain` and no direct/TOTV match qualified (whether the immediate underlier was in scope or out of scope).
- **`uk_emir_fx_gate_triggered`:** `true` when during `2026-08-03`..`2028-04-02` (`flexibility.fx = true`), an in-scope non-crypto FX derivative that did not already obtain EU-only relief entered the UK-EMIR FX relief gate (whether granted or blocked).

## Readings taken

1. **Immediate vs ultimate underlying under `MAR 14` (TRUP-contingent; no switch):** Under UK MiFIR, `Market Watch 65` (p. 5) and ESMA Guidelines §5.32 restrict limb `(b)` to the immediate underlying. Because `CP26/34` para. 2.6 withdraws EU Level 3 materials on `3 April 2028`, applying the same immediate-only rule to `MAR 14` limb `(b)` is contingent on the final `3 April 2027` TRUP retaining it (`review_by: 2027-04-30`).
2. **Multi-layer chain ending in an index or basket (no switch):** Limb `(c)` applies only when an index or basket is the immediate underlying. A CFD on an equity option over an index is tested under limb `(b)` on the option's immediate venues, not under limb `(c)`.
3. **Gibraltar during `2026-08-03`..`2028-04-02` supervisory flexibility (`gibraltar_in_2026_flexibility`, default `false`):** Default `false` reads `PS26/15` Table 1 literally (relieves only instruments on EU trading venues, so Gibraltar-only instruments remain `required` until `2028-04-03`). Setting `true` models the operational extension of Table 1's non-GB `Upcoming RCA` test in FCA FIRDS to Gibraltar-only instruments.
4. **Exact `2028-04-03` (`00:00 UTC`) commencement boundary (no switch):** `FCA 2026/52` Commencement C fixes commencement on `3 April 2028`, while draft `MAR TP 5.1.4G` states `00:00 UTC, 3 April 2028`, rather than the loose phrase `"on and including 3 April 2028"` in the response after `PS26/15` para. 3.13. Execution date in UTC governs scope (so trades executed on 31 July–2 August 2026 whose T+1 deadline falls on 3 August 2026 stay pre-flexibility), subject to HM Treasury repealing Art. 26 by `2028-04-03`.
5. **FCA FIRDS T+7 safe harbour under `MAR 14` (`apply_firds_t7_safe_harbour`, default `true`):** Under `mar_14` (`2028-04-03`+), default `true` applies `MAR 14.5.3G` and the `PS26/15` para. 5.14 response across all limbs: limb `(a)` checks `instrument_absent_t7`; limbs `(b)`/`(c)`/`(d)` check `underlying_or_ref_absent_t7` (for limb `(d)`, the referenced limb-(a) instrument's FIRDS record, never the fractional right itself); `limb_a_otc_totv_match` is never suppressed (since a TOTV match presupposes a FIRDS record). Status is resolved across **all** matching `mar_14` limbs and the strongest status wins (`required` > `optional_voluntary_reporting` > `optional_under_firds_safe_harbour`). When triggered, the rule returns `optional_under_firds_safe_harbour` (capturing both `14.5.3G` no-obligation and `14.5.5G(4)` voluntary election). Setting `false` evaluates strict venue-only statutory scope. Safe harbour never applies pre-`2028-04-03`.
6. **Request for admission to trading (`mar14_admission_requested_optional`, default `true`):** Preserves the textual difference between limb `(a)` (which includes admission requests, carried into limb `(d)` for scope matching, though the `MAR 14.5.5G(1)` voluntary treatment itself applies only to limb `(a)` admission requests) and limbs `(b)`/`(c)` (which say traded on), and filters pre-2028 requests by UK/Gibraltar/EU-EEA venues rather than reading Art. 26(2)(a) without a venue qualifier. Under `mar_14`, when `limb_a_admission_requested` matches and `instrument_absent_t7` is `true`, default `true` returns `optional_voluntary_reporting` (`MAR 14.5.5G(1)` and `MAR 14.14.1R(7)`), whereas `false` returns `required` strictly under Glossary limb `(a)` (without being overridden by `apply_firds_t7_safe_harbour`). Trades under 7 working days old (`unknown` mapped to `false`) conservatively return `required`.
7. **Overseas-firm MTF/OTF operated from a UK establishment pre-2028 (`uk_overseas_mtf_otf_pre_2028`, default `false`):** Default `false` follows `UK MiFIR` Art. 2(1)(14A), (15A), (16A), which require a `UK MTF`/`UK OTF` operator to have its head office in the United Kingdom, whereas `FCA 2026/52` places overseas-firm UK-branch MTFs/OTFs in separate limb `(b)` of `qualifying trading venue`. Both strict scope and continuing UK nexus under EU-only flexibility respect this switch consistently. Setting `true` treats them as already in scope pre-2028.
8. **Crypto-FX precedence (no switch):** Where both `is_fx_derivative` and `is_crypto_derivative` are `true`, `is_crypto_derivative` overrides (`PS26/15` response after para. 3.13) so the FX carve-out/relief never applies.
9. **Fractional instruments (`limb (d)`) pre- vs post-2028 (`pre_2028_fractional_in_scope`, default `false`):** From `2028-04-03`, an Art. 89 RAO right/interest triggers `limb_d_fractional_right` whenever the referenced instrument meets limb `(a)` (evaluated after the FX exclusion). Before `2028-04-03`, `PS26/15` para. 3.36 reports respondents noting that `"firms are already reporting fractional instruments, but with divergent interpretations"`; default `false` returns `indeterminate_pre2028_fractional` (never `not_required`), while `true` returns `required` (subject to EU-only relief if applicable).
10. **Financial-instrument indices, unconfirmed indices, and confirmed-zero indices (`mar14_confirmed_zero_index_optional`, default `false`):** Applies only to indices composed of financial instruments (not interest-rate benchmarks). An unconfirmed index (`constituents_confirmed = false`) with no known qualifying constituent returns `indeterminate_must_confirm` under `uk_mifir_strict` (or when `flexibility.index_over_reporting = false`) and `indeterminate_confirm_or_voluntary_report` under `mar_14` or `flexibility.index_over_reporting = true`, unless an FX carve-out (`fx_carveout`) applies under `mar_14`: because `primary_basis` is `out_of_scope`, that case returns `status = not_required` and `basis = out_of_scope` (not `excluded_fx_derivative`). For a confirmed-zero index (`constituents_confirmed = true`, zero qualifying constituents) under `mar_14`, default `false` follows literal `MAR 14.5.5G(3)` (`has not confirmed`) and `MAR 14.14.1R(7)` to return `not_required`, whereas `true` follows `CP26/34` para. 2.31 narrative (`optional_voluntary_reporting`). Confirmed-zero `basket` returns `not_required` in every regime.
11. **Per-trade vs firm-level UK EMIR gate on FX flexibility (`fx_relief_requires_same_txn_emir`, default `true`):** Default `true` enforces the strict per-transaction requirement in the `PS26/15` para. 3.13 response (both `subject_to_uk_emir` and `uk_emir_reported_same_txn` must be `true`); `false` applies Table 1's looser firm-level phrasing.
12. **Whether Table 1 EU-only relief covers OTC derivatives on EU underlyings (`eu_relief_covers_otc_underlyings`, default `false`):** Default `false` reads Table 1 literally (EU-only relief covers only instruments qualifying directly or by TOTV match on EU/EEA venues, not off-venue limb `(b)`/`(c)` derivatives which have no FIRDS `Upcoming RCA`). Setting `true` extends EU-only relief to limb `(b)`/`(c)` instruments with EU/EEA-only qualifying venues, except unconfirmed `instrument_index` (`constituents_confirmed = false`), which stays `required`.
13. **Multi-limb UK nexus under EU-only relief (`eu_relief_blocked_by_other_uk_limb`, default `true`) and EU/EEA scope:** Default `true` checks continuing UK (and un-relieved Gibraltar) venue nexus across all matching limbs (`direct`, `admission_requested`, `totv_match`, `immediate`, `constituents` — plus unconfirmed `instrument_index`, which blocks relief conservatively — and `fractional_ref` when `pre_2028_fractional_in_scope = true`), keeping an EU-listed option on a UK share `required` across `2026–2028`. Setting `false` models the literal Table 1 / `Upcoming RCA` reading checking continuing nexus only on the first-matched direct/TOTV limb. Both pre-2028 `EU trading venue` (Art. 2(1)(16B) with Art. 2(1)(62)(e)) and Table 1 cover EU and EEA regulated markets, MTFs, and OTFs; pre-2028 `at least one` constituent follows `Market Watch 65` p. 4; `admitted to trading` on an underlying is treated alongside `traded on` (`MAR 14.13.23R(1)` and Field 45).

## What is left out

- **Entity scope (beyond `subject_to_uk_emir`):** Whether the firm is a `transaction reporting firm` (MiFID investment firm vs exempt firm, UCITS management company, or AIFM).
- **Event-level `"transaction"` test and exclusions:** Whether an event is an acquisition/disposal or excluded under RTS 22 Art. 2(5) / `MAR 14.2.4R` (SFTs, clearing/settlement, custodial transfers, corporate actions, collateral, or eligible post-trade risk reduction services).
- **Conditional single-sided reporting (`CSSR`) and venue Art. 26(5) / `MAR 14.8` reporting:** Transmission exemptions (`MAR 14.10` / RTS 22 Art. 4) and trading venue operator obligations.
- **Branch execution attribution:** `MAR 14.13.26R`–`14.13.32G` (as numbered in `FCA 2026/52`).
- **Transaction report fields and XML formatting:** Population of the 65 (`RTS 22`) or 52 (`MAR 14`) fields, ISO 20022 XML, and TVTIC rules.
- **Live FCA FIRDS lookups and OTC TOTV attribute comparison:** Querying FIRDS or determining whether an OTC derivative matches Field 3 and derivative fields under the ESMA 22 May 2017 TOTV opinion or `MAR 14.5.4G` (`MAR 15 Annex 1` Table 3 runs derivative fields 19–36, while `MAR 14.5.4G(2)` cross-references `fields 20-37`).
- **Back-reporting window:** Calculating 3-year default / 5-year exceptional error-correction periods (`MAR 14.15.4G`).
- **Dates before `2021-01-01`:** Refused by `run_model.mjs` (IP completion day `31 December 2020 11.00 p.m.` introduced the UK/Gibraltar/EU venue wording).
- **Multi-layer nested indices/baskets and multi-leg packages:** Leg-level assessment is assumed (`MAR 14.13.22G`); nested derivatives-on-indices are governed by Reading 2.

## Claims proved about the rule

Fifty-nine formal properties in `LAWS.bend` are proved against `MODEL.bend` in `PROOF.bend` and checked with Bend 2 and Lean 4 (`bend PROOF.bend --verdict`):

- **Immediate underlying and primary limbs (`immediate_underlying_invariance`, direct/admission/TOTV/limb (b)/limb (c) positives):** Ignoring deeper underlyings beyond the immediate underlying in a `single_chain` never changes the assessment; direct UK trading/admission, pre-2028 vs `mar_14` admission requests, OTC TOTV matches on qualifying venues, immediate single-chain underlyings, qualifying index constituents, and qualifying baskets resolve to the expected status and basis.
- **Pre-2028 vs `mar_14` territorial and date boundaries (`pre_2028_eu_and_gibraltar_positive`, `mar14_overseas_mtf_otf_positive`, `date_*`, `mar14_eu_and_gibraltar_out_of_scope`):** Before `2028-04-03`, EU and Gibraltar venues bring an instrument in scope; from `2028-04-03`, non-UK/non-UK-overseas EU and Gibraltar venues leave an instrument out of scope, while overseas MTFs/OTFs operated from a UK establishment bring it in scope; exact UTC date boundaries select `uk_mifir_strict`, `uk_mifir_with_flexibility`, or `mar_14`.
- **Status/regime invariants and supervisory flexibility interactions (`status_regime_invariants`, `strict_mode_fx_stays_required`, `eu_relief_preempts_uk_branch_fx_gate`, `uk_branch_fx_gate_asymmetry`, `multi_limb_uk_nexus_blocks_eu_relief`, `eu_relief_otc_switch_and_unconfirmed_index_guard`):** Output statuses never cross regime boundaries; strict-mode FX derivatives on UK venues remain `required`; EU-only relief pre-empts the UK EMIR FX gate; EMIR-subject vs non-EMIR firms diverge on UK-venue FX derivatives during flexibility; continuing UK nexus on another limb blocks EU-only relief when `eu_relief_blocked_by_other_uk_limb = true`; OTC EU-relief respects its switch and keeps unconfirmed indices `required`.
- **FX exclusion, crypto precedence, indices, baskets, fractional rights, and FIRDS safe harbour (`mar14_fx_excluded_when_in_scope_only`, `crypto_never_fx_relieved_or_excluded`, `basket_*`, `unconfirmed_index_invariants`, `unconfirmed_index_blocks_eu_relief_default`, `confirmed_zero_*`, `fractional_limb_d_pre_and_post_2028`, `firds_t7_*`, `mar14_multi_limb_strongest_status`, `cont_qualifies_respects_reading_7`, `reading_*_witness`):** Under `mar_14`, in-scope FX derivatives are excluded (`excluded_fx_derivative`), while out-of-scope FX cases remain `out_of_scope`; cryptoasset derivatives override FX relief/exclusion; basket evaluation is invariant to constituent order and empty venue entries, and prepending a UK venue yields `limb_c_basket`; unconfirmed and confirmed-zero indices follow their regime and reading rules, and unconfirmed indices block EU-only relief under Reading 13 default; `cont_qualifies` respects Reading 7 (`uk_overseas_mtf_otf_pre_2028`); RAO Art. 89 fractional rights obey pre- vs post-2028 switches and use `underlying_or_ref_absent_t7` under `mar_14`; `firds_t7_safe_harbour_positive` returns `optional_under_firds_safe_harbour` on absent UK direct equities, while turning both FIRDS safe harbour and admission-requested voluntary treatment off makes `instrument_absent_t7` irrelevant; multi-limb `mar_14` resolution selects the strongest active status.

## Run it

From this folder (built with Bend 2.0.41, Lean 4.34.0, Node, and Python 3.12 with pytest):

```bash
bend PROOF.bend
bend PROOF.bend --verdict
node run_model.mjs examples.json
python3 ../../mutation_check.py .
```

From the top of the repository:

```bash
python3 check.py rules/uk_transaction_reporting_scope
python3 check_quotations.py rules/uk_transaction_reporting_scope
```
