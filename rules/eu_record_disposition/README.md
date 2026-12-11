# EU and EIB record disposition and hold gating

When may an EU institution or body retain, hold, appraise, retain internally for archives, require review/withhold/partial access copy at year 30, open for public deposit at the Historical Archives of the European Union (HAEU), periodically review, mandatorily erase, or dispose of a record? This rule models disposition and hold-gating logic from **Regulation (EU) 2018/1725**, **Council Regulation (EEC, Euratom) No 354/83** (as amended by Council Regulations (EC, Euratom) No 1700/2003 and (EU) 2015/496), and the published **EIB Historical Archives information & Q&A page** and **Data Protection Statement — EIB Historical Archives**.

**This is not legal advice and decides no real record's disposition.** No specialist in EU data protection or EU archival law has checked this reading yet (`reviewed_by: null` in [`rule.json`](rule.json)). Where the wording leaves a choice, every choice is listed under [Readings taken and the other readings](#readings-taken-and-the-other-readings), and four of those choices are exposed as formal switches (`readings`).

**Independent implementation — no endorsement and no invented internal schedules.** This rule is an independent reading of published EU legislation and published EIB web/statement text. The European Investment Bank (EIB) neither uses nor endorses this tool. No internal EIB Group Retention Policy or Directorate Retention Schedule has been assumed or embedded: the institution's scheduled retention period (`retention_years`) is passed in explicitly by the caller.

**Article numbering note (Regulation (EU) 2018/1725 vs GDPR) and EDPS fine limits.** Unlike Regulation (EU) 2016/679 (GDPR), Regulation (EU) 2018/1725 places the right of access in Article 17, rectification in Article 18, erasure in **Article 19**, restriction of processing in **Article 20**, institutional restrictions in **Article 25**, and administrative fines in **Article 66**. GDPR's turnover-based fines (up to EUR 20,000,000 or 4% of global annual turnover) do not apply to Union institutions and bodies. Under Regulation (EU) 2018/1725 Recital (81) and Article 66, administrative fines are a "sanction of last resort" imposed only following non-compliance with an EDPS order under points `(d)` to `(h)` and `(j)` of Article 58(2), capped at EUR 25,000 per infringement / EUR 250,000 per year (Article 66(2)) or **EUR 50,000 per infringement / EUR 500,000 per year** for Articles 4, 5, 7, 10, 14–24, and 46–50 (Article 66(3)), with linked or continuous infringements capped at the gravest infringement (Article 66(4)).

## Sources

Read on 11 December 2026. [`sources.json`](sources.json) records the day each was read and the SHA-256 of what was read. Every passage in double quotation marks on this page, in `rule.json`, in `examples.json`, and in the comments of the `.bend` files is a contiguous verbatim quotation from one of these sources (with source curly quotes normalized cleanly when needed), and [`check_quotations.py`](../../check_quotations.py) checks every quotation against the fetched texts word for word (`not_quotations: []`).

1. **Regulation (EU) 2018/1725** of the European Parliament and of the Council of 23 October 2018 on the protection of natural persons with regard to the processing of personal data by the Union institutions, bodies, offices and agencies and on the free movement of such data, and repealing Regulation (EC) No 45/2001 and Decision No 1247/2002/EC (OJ L 295, 21.11.2018, p. 39). CELLAR XHTML: [DOC_1](https://publications.europa.eu/resource/cellar/999029ee-ed62-11e8-b690-01aa75ed71a1.0006.03/DOC_1); EUR-Lex ELI: [32018R1725](https://eur-lex.europa.eu/eli/reg/2018/1725/oj).
2. **EIB Historical Archives information & Q&A page** (describing the EIB Historical Archives Policy updated and approved by the EIB Management Committee in February 2018, replacing the April 2005 policy — the underlying internal policy document itself is not separately downloadable on this URL): [eib.org/en/publications/archives/index](https://www.eib.org/en/publications/archives/index).
3. **EIB Data Protection Statement — EIB Historical Archives**: [eib-historical-archives-data-protection-statement-en.pdf](https://www.eib.org/attachments/strategies/eib-historical-archives-data-protection-statement-en.pdf).
4. **Council Regulation (EC, Euratom) No 1700/2003** of 22 September 2003 amending Regulation (EEC, Euratom) No 354/83 concerning the opening to the public of the historical archives of the European Economic Community and the European Atomic Energy Community (OJ L 243, 27.9.2003, p. 1). CELLAR PDF: [DOC_1](https://publications.europa.eu/resource/cellar/3f977f21-9a14-4a4f-bfa5-8537a9baf7f7.0004.02/DOC_1); EUR-Lex ELI: [32003R1700](https://eur-lex.europa.eu/eli/reg/2003/1700/oj).
5. **Council Regulation (EU) 2015/496** of 17 March 2015 amending Regulation (EEC, Euratom) No 354/83 as regards the deposit of the historical archives of the institutions at the European University Institute in Florence (OJ L 79, 25.3.2015, p. 1). CELLAR XHTML: [DOC_1](https://publications.europa.eu/resource/cellar/56f10f9b-d2c0-11e4-9de8-01aa75ed71a1.0006.03/DOC_1); EUR-Lex ELI: [32015R0496](https://eur-lex.europa.eu/eli/reg/2015/496/oj).

### Key passages quoted verbatim

**Regulation (EU) 2018/1725:**

- **Article 2(1) (Scope):** "This Regulation applies to the processing of personal data by all Union institutions and bodies."
- **Recital (20) (Time limits for erasure or periodic review):** "In order to ensure that the personal data are not kept longer than necessary, time limits should be established by the controller for erasure or for a periodic review."
- **Article 4(1)(e) (Storage limitation & archiving):** Personal data shall be "kept in a form which permits identification of data subjects for no longer than is necessary for the purposes for which the personal data are processed; personal data may be stored for longer periods insofar as the personal data will be processed solely for archiving purposes in the public interest, scientific or historical research purposes or statistical purposes in accordance with Article 13 subject to implementation of the appropriate technical and organisational measures required by this Regulation in order to safeguard the rights and freedoms of the data subject ('storage limitation');"
- **Article 13 (Safeguards for archiving):** "Processing for archiving purposes in the public interest, scientific or historical research purposes or statistical purposes, shall be subject to appropriate safeguards, in accordance with this Regulation, for the rights and freedoms of the data subject. Those safeguards shall ensure that technical and organisational measures are in place in particular in order to ensure respect for the principle of data minimisation. Those measures may include pseudonymisation provided that those purposes can be fulfilled in that manner. Where those purposes can be fulfilled by further processing which does not permit or no longer permits the identification of data subjects, those purposes shall be fulfilled in that manner."
- **Article 19(1)(a) (Right to erasure / controller obligation):** "The data subject shall have the right to obtain from the controller the erasure of personal data concerning him or her without undue delay and the controller shall have the obligation to erase personal data without undue delay where one of the following grounds applies: (a) the personal data are no longer necessary in relation to the purposes for which they were collected or otherwise processed;"
- **Article 19(3)(b), (d), (e) (Exceptions to erasure):** "Paragraphs 1 and 2 shall not apply to the extent that processing is necessary:" Under point `(b)`: "(b) for compliance with a legal obligation to which the controller is subject or for the performance of a task carried out in the public interest or in the exercise of official authority vested in the controller;" Under points `(d)` and `(e)`: "(d) for archiving purposes in the public interest, scientific or historical research purposes or statistical purposes, in so far as the right referred to in paragraph 1 is likely to render impossible or seriously impair the achievement of the objectives of that processing; or (e) for the establishment, exercise or defence of legal claims."
- **Article 20(1)(c), (2), (4) (Restriction of processing):** Under Article 20(1)(c), the data subject has the right to obtain restriction where "the controller no longer needs the personal data for the purposes of the processing, but they are required by the data subject for the establishment, exercise or defence of legal claims;" Under Article 20(2), "Where processing has been restricted under paragraph 1, such personal data shall, with the exception of storage, only be processed with the data subject's consent or for the establishment, exercise or defence of legal claims or for the protection of the rights of another natural or legal person or for reasons of important public interest of the Union or of a Member State." Under Article 20(4), "In automated filing systems restriction of processing shall in principle be ensured by technical means. The fact that the personal data are restricted shall be indicated in the system in such a way that it becomes clear that the personal data may not be used."
- **Article 25(1), (4), (5) (Institutional restrictions — context only, not a hold mandate):** Under Article 25(1), legal acts or internal rules "may restrict the application of Articles 14 to 22, 35, and 36, as well as Article 4 in so far as its provisions correspond to the rights and obligations provided for in Articles 14 to 22, when such a restriction respects the essence of the fundamental rights and freedoms and is a necessary and proportionate measure in a democratic society" for listed objectives including `(b)` criminal offences, `(c)` general public / financial interests, `(e)` judicial proceedings, `(g)` monitoring/inspection/regulatory functions, and `(i)` civil-law claims. Under Article 25(4), archiving rules "may provide for derogations from the rights referred to in Articles 17, 18, 20, 21, 22 and 23 subject to the conditions and safeguards referred to in Article 13 in so far as such rights are likely to render impossible or seriously impair the achievement of the specific purposes, and such derogations are necessary for the fulfilment of those purposes." Under Article 25(5), "Internal rules referred to in paragraphs 1, 3 and 4 shall be clear and precise acts of general application, intended to produce legal effects vis-à-vis data subjects, adopted at the highest level of management of the Union institutions and bodies and subject to publication in the Official Journal of the European Union ."
- **Recital (81) and Article 66(1)–(4) (Administrative fines — context only):** Recital (81) describes administrative fines "as a sanction of last resort". Under Article 66(1), "The European Data Protection Supervisor may impose administrative fines on Union institutions and bodies, depending on the circumstances of each individual case, where a Union institution or body fails to comply with an order by the European Data Protection Supervisor pursuant to points (d) to (h) and (j) of Article 58(2)." Article 66(2) caps listed infringements "up to 25 000 EUR per infringement and up to a total of 250 000 EUR per year." Article 66(3) caps infringements of Articles 4, 5, 7, 10, 14–24, and 46–50 "up to 50 000 EUR per infringement and up to a total of 500 000 EUR per year". Under Article 66(4), for linked or continuous operations, "the total amount of the administrative fine shall not exceed the amount specified for the gravest infringement."
- **Article 99 (Repeal):** "Regulation (EC) No 45/2001 and Decision No 1247/2002/EC are repealed with effect from 11 December 2018. References to the repealed Regulation and Decision shall be construed as references to this Regulation."

**Council Regulation (EEC, Euratom) No 354/83, as amended by Council Regulations (EC, Euratom) No 1700/2003 and (EU) 2015/496:**

- **Article 1(1) (30-year opening rule):** Each covered institution "shall establish its historical archives and open them to the public on the terms provided for by this Regulation after the expiry of a period of 30 years starting from the date of the creation of the document."
- **Article 1(2)(b) (Historical archives definition):** They "consist of that part of the archives of the institutions of the European Communities which has been selected, on the terms laid down in Article 7, for permanent preservation."
- **Article 1(3) (Already public):** "All documents available to the public before expiry of the period provided for in paragraph 1 shall remain available without restriction."
- **Article 2(1)–(2) (Privacy and commercial-interest exceptions beyond 30 years):** "In the case of documents covered by the exception relating to privacy and the integrity of the individual, as defined in Article 4(1)(b) of Regulation (EC) No 1049/2001 of the European Parliament and of the Council of 30 May 2001 regarding public access to European Parliament, Council and Commission documents (*) and that relating to the commercial interests of a natural or legal person, including intellectual property, as defined in the first indent of Article 4(2) of Regulation No 1049/2001, the exceptions may continue to apply to all or part of a document after the 30-year period if the relevant conditions for their application are satisfied." Under Article 2(2), such documents "may be disclosed in accordance with Regulation (EC) No 45/2001" (now Regulation (EU) 2018/1725 via Article 99).
- **Article 3 (Euratom-classified documents):** "The public shall not have access to documents that have been classified in accordance with Article 10 of Council Regulation No 3 of 31 July 1958 implementing Article 24 of the Treaty establishing the European Atomic Energy Community (*), and have not been declassified."
- **Article 5 (Institutional classification & 25-year declassification review):** Institutions shall, "not later than the 25th year following the date of the creation of a document, examine all documents classified in accordance with the rules of the institution concerned in order to decide whether or not to declassify them. Documents not declassified at the first such examination shall be re-examined periodically and at least every five years."
- **Article 7 (15-year transfer and initial sorting):** "Each institution shall transfer to its historical archives all documents contained in their current archives no later than 15 years after their date of creation. According to the criteria laid down by each institution pursuant to Article 9, there shall be an initial sorting process with the purpose of separating documents that are to be preserved from those that have no administrative or historical value."
- **Recital (5) of Regulation (EU) 2015/496 (EIB separate Convention):** "The European Investment Bank deposits its historical archives at the EUI under a separate Convention with the EUI which was signed on 1 July 2005 and under the Rules on historical archives which were adopted by the Bank's Management Committee on 7 October 2005" *(EIB's Data Protection Statement s. 6 additionally refers to a Framework Partnership Agreement signed in 2023).*
- **Article 8(1), (4), (11), (12) (HAEU deposit, withheld originals, ownership, EUI as processor, EDPS supervision):** Under Article 8(1), each covered institution (other than CJEU and ECB) "shall deposit at the European University Institute (EUI) in Florence the documents which are part of its historical archives and which it has opened to the public in accordance with this Regulation." Article 8(1) second subparagraph allows originals of documents closed to the public or withheld for legal or administrative reasons to be withheld if a copy is deposited. Under Article 8(4), "The depositing institutions shall retain the ownership of their archives, as well as exclusive responsibility for the composition of the documents and files that are deposited at or otherwise made available to the EUI." Under Article 8(11), "The EUI shall act as processor in accordance with Article 2 of Regulation (EC) No 45/2001, under instructions from the depositing institutions." Under Article 8(12), "The European Data Protection Supervisor shall continue to have supervisory powers over the institutions with respect to the processing of personal data contained in the historical archives deposited with the EUI."

**EIB Historical Archives information & Q&A page:**

- **Designation criteria:** Records describing the mission, governance, organisation, objectives and results of the EIB are designated as `Historical Archives` "if they have been identified for permanent retention in Directorate Retention Schedules and satisfy one or more of the criteria below: if the record is the unique source of information available; if the record provides evidence of the EIB history, structure and/or organisation; if the record provides significant context and background of the efforts and influence of the EIB in implementing its mission and meeting its goals as a financial institution, EU body and public bank."
- **Declassification (case-by-case):** "is the process according to which records, previously classified according to the EIB's Information Classification Policy, cease to be subject to that classification system. Once declassified, records may be made available for public access." The page states: "The declassification process is on a case-by-case basis."
- **Deposit at HAEU:** "Following the amendment of Regulation No 354/83 EU institutions , the EIB is now required to deposit their historical archives at the HAEU."
- **30-year rule and exceptions:** "The 30-year rule is in line with EU law and best practices followed across the EU. The EIB archives are made accessible to the public following a progressive case-by-case basis in compliance with relevant EU Regulations and EIB Policies. Documents covered by exceptions - related to the protection of personal data or commercial interests of a natural or legal person, including intellectual property, as defined in the EIB Transparency Policy - may continue to apply to all or part of a document after the 30-year period, if the relevant conditions for their application are satisfied."

**EIB Data Protection Statement — EIB Historical Archives:**

- **Section 2 (Purpose of the processing):** "Personal data are processed in accordance with Regulation (EC) 2018/1725 of 23 October 2018 on the protection of natural persons with regard to the processing of personal data by the Union institutions, bodies and agencies and on the free movement of such data and repealing Regulation (EC) No 45/2001 and Decision No 1247/2002/EC (hereafter, the EU DPR)." It further notes: "Processing of personal data for archival or historical purposes is foreseen where personal data are an integral and necessary part of authentic historical documents. Such processing should respect the rights and freedoms of data subjects and adhere to the principle of data minimisation."
- **Section 9 (Retention period and 30-year threshold):** "Historical Archives are for permanent conservation; After declassification and finalisation of post-ARP actions, Files or individual documents are disclosed to the public if a time span of 30 years passed since File closure or date of creation of document respectively."

## Facts the rule takes as inputs & possible verdicts

### Inputs

| Input | Type | Meaning |
|---|---|---|
| `contains_personal_data` | `Bool` | Whether the record contains personal data of living natural persons (Reg. 2018/1725 Art. 3(1)). |
| `trigger_closed` | `Bool` | `False` while the underlying loan/contract/matter is active; `True` once the closure trigger starting `retention_years` has occurred. |
| `retention_years` | `Nat` | Institutional scheduled retention period `N` in whole years from `trigger_closed`, supplied by the caller. |
| `elapsed_years` | `Nat` | Whole years elapsed since `trigger_closed` (`0` when active). |
| `hold_eca_audit` | `Bool` | Active European Court of Auditors audit hold (e.g. under Art. 287(3) TFEU / Financial Regulation). |
| `hold_olaf_investigation` | `Bool` | Active OLAF / fraud investigation hold (Reg. (EU, Euratom) No 883/2013). |
| `hold_legal_claim` | `Bool` | Active litigation or legal-claim preservation hold (Reg. 2018/1725 Art. 19(3)(e) / litigation hold). |
| `hold_art20_restriction` | `Bool` | Active processing restriction under Reg. 2018/1725 **Article 20** (valid only when `contains_personal_data == True` under Art. 2(1); rejected by `run_model.mjs` otherwise and ignored inside `MODEL.bend`). |
| `appraisal` | `Appraisal` | Tri-state Reg. 354/83 Art. 7 appraisal: `unappraised`, `not_selected` (operational only), or `selected` (permanent historical archives). |
| `years_since_archival_origin` | `Nat` | Whole years on the 30-year Reg. 354/83 clock (from document creation under Art. 1(1), or file closure under EIB DPS s. 9). |
| `clearance` | `Clearance` | 30-year opening review status: `review_pending` (Art. 5 / 30y review incomplete), `blocked_exception` (Arts. 2/3/5 exception), `partial_redaction_required` (Art. 2(1) access copy), or `cleared`. |
| `readings` | `Object` *(optional)* | Four formal switches (`holds_block_public_opening`, `expiry_requires_erasure`, `open_file_blocks_archival_opening`, `archive_wait_for_retention`). |

### Four switchable open readings (`readings`)

| Switch | Values (default first) | What it changes |
|---|---|---|
| `holds_block_public_opening` | `suspend_opening`, `allow_opening_except_art20` | Whether ECA/OLAF/legal-claim holds also suspend 30-year archival opening, or only Art. 20 personal-data restrictions do (destruction is always suspended by all active holds). |
| `expiry_requires_erasure` | `mandatory_erasure`, `periodic_review` | Whether schedule expiry on `not_selected` personal data emits `DELETE_REQUIRED_1725` (Art. 19(1)(a)) or `REVIEW_PERIODIC_1725` (Recital (20) periodic review). |
| `open_file_blocks_archival_opening` | `require_closure`, `creation_date_clock` | Whether an unclosed file (`trigger_closed == False`) keeps a 30+ year `selected` archive in `RETAIN_ACTIVE` (EIB DPS s. 9) or enters 30-year opening via document-creation age (Reg. 354/83 Art. 1(1)). |
| `archive_wait_for_retention` | `immediate_on_closure`, `after_retention_window` | Whether closed `selected` archives under 30 enter `ARCHIVE_RETAIN_INTERNAL` immediately on closure or wait in `RETAIN_ACTIVE` until `elapsed_years >= retention_years` (never delays year-30 opening). |

### Eleven mutually exclusive verdicts

1. **Archival 30-year opening candidate** (`appraisal == selected`, `years_since_archival_origin >= 30`, and either `trigger_closed == True` or `open_file_blocks_archival_opening == creation_date_clock`):
   - If active opening hold (`opening_hold`, determined by `holds_block_public_opening`) -> **`HOLD_SUSPEND_DISPOSAL`**
   - Else by `clearance`:
     - `review_pending` -> **`ARCHIVE_REVIEW_REQUIRED`** *(overdue/incomplete Art. 5 25-year/5-year review)*
     - `blocked_exception` -> **`ARCHIVE_WITHHOLD_EXCEPTION`** *(withheld under Art. 2(1), (3), (4), Art. 3 Euratom, or Art. 5 institutional classification)*
     - `partial_redaction_required` -> **`ARCHIVE_PARTIAL_ACCESS_COPY`** *(partial opening under Art. 2(1)-(2) via redacted access copy; Reg. 2015/496 Annex pt. 3 leaves originals unaltered)*
     - `cleared` -> **`ARCHIVE_OPEN_DEPOSIT_HAEU`** *(cleared for public opening and HAEU deposit/access under Reg. 354/83 Art. 8)*
2. **Else if any destruction hold is active** (`hold_eca_audit`, `hold_olaf_investigation`, `hold_legal_claim`, or `contains_personal_data && hold_art20_restriction`) -> **`HOLD_SUSPEND_DISPOSAL`**
3. **Else if `trigger_closed == False`** -> **`RETAIN_ACTIVE`**
4. **Else (`trigger_closed == True`, no active hold, not a 30-year opening candidate):**
   - `appraisal == selected` (so `< 30` years): if `archive_wait_for_retention == after_retention_window` and `elapsed_years < retention_years` -> **`RETAIN_ACTIVE`**, else -> **`ARCHIVE_RETAIN_INTERNAL`**
   - `appraisal == unappraised`: if `elapsed_years < retention_years` -> **`RETAIN_ACTIVE`**, else -> **`APPRAISAL_REQUIRED`** *(Reg. 354/83 Art. 7 sorting required before any disposal/erasure)*
   - `appraisal == not_selected`: if `elapsed_years < retention_years` -> **`RETAIN_ACTIVE`**; else if `contains_personal_data == False` -> **`DISPOSE_STANDARD`**; else if `expiry_requires_erasure == mandatory_erasure` -> **`DELETE_REQUIRED_1725`**, else -> **`REVIEW_PERIODIC_1725`**.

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
python3 check.py rules/eu_record_disposition
python3 check_quotations.py rules/eu_record_disposition
```

## Proved laws

`LAWS.bend` states **34 universal claims** (0 single-case tests, 0 vacuous type tautologies), all proved in `PROOF.bend` and rechecked by the Lean-verified kernel (`bend PROOF.bend --verdict`):

- **Full-specification equivalence (all 16 switch combinations):** `model_matches_full_spec` proves `M.disposition_with(r, rec) == spec_disposition(r, rec)` for every `Readings` and every `Record` against an independent flat decision-table specification using literal `30n`.
- **All-readings destruction safety (8 universal claims across all 16 combinations):** `all_readings_eca_hold_never_destroys`, `all_readings_olaf_hold_never_destroys`, `all_readings_legal_claim_hold_never_destroys`, `all_readings_art20_on_pd_never_destroys`, `all_readings_open_case_never_destroys`, `all_readings_within_retention_never_destroys`, `all_readings_unappraised_never_destroys`, `all_readings_selected_archive_never_destroys`.
- **All-readings archival opening safety (7 universal claims across all 16 combinations):** `all_readings_unappraised_never_opens_haeu`, `all_readings_not_selected_never_opens_haeu`, `all_readings_archive_under_30_never_opens_haeu`, `all_readings_archive_review_pending_never_opens_haeu`, `all_readings_archive_exception_never_opens_haeu`, `all_readings_archive_partial_never_opens_haeu`, `all_readings_art20_on_pd_never_opens_haeu`.
- **All-readings hold monotonicity & Art. 20 scope (3 universal claims):** `all_readings_hold_monotonicity_destruction`, `all_readings_hold_monotonicity_opening` (enabling any hold can never move a record into destruction or HAEU public opening under any of the 16 switch states), and `all_readings_art20_ignored_without_personal_data` (Article 2(1) non-personal guard inside `MODEL.bend`).
- **All-readings outcomes & exact year boundaries (9 universal claims):** `all_readings_unappraised_expired_requires_appraisal`, `all_readings_expired_pd_erasure_when_proactive`, `all_readings_expired_pd_review_when_periodic`, `all_readings_expired_non_pd_disposes_standard`, `all_readings_cleared_archive_at_30_opens_when_unheld`, `all_readings_retention_boundary_before`, `all_readings_retention_boundary_at_erasure`, `all_readings_archive_boundary_29`, `all_readings_archive_boundary_30`.
- **Exact switch effects & archive-30 frame guarantees (6 universal claims):** `switch_holds_block_opening_true_suspends`, `switch_holds_block_opening_false_opens_cleared_archive`, `switch_open_file_blocks_at_30`, `switch_open_file_allows_archive_at_30`, `switch_archive_wait_for_retention_under_30`, and `switch_archive_wait_never_delays_at_30` (operational `retention_years > 30` never delays year-30 HAEU opening under any reading).

## Readings taken and the other readings

1. **EU institutional DPR numbering & Art. 25 non-preservation role (adopted: `hold_art20_restriction` only; Art. 25 excluded from holds).**
   - *Wording:* Regulation (EU) 2018/1725 places erasure in Article 19, restriction of processing in Article 20, and institutional restrictions on data-subject rights in Article 25. Unlike GDPR, Article 25 restricts data subjects' rights (and Article 25(4) allows *archiving* derogations from Articles 17, 18, 20–23); Article 25 imposes no record preservation order, and Article 2(1) limits the entire Regulation to personal data.
   - *Reading taken:* Model only `hold_art20_restriction`, ignore/refuse it when `contains_personal_data == False`, and ground ECA, OLAF, and litigation holds in external retention duties (Article 287(3) TFEU / Financial Regulation, Regulation (EU, Euratom) No 883/2013, litigation holds) paired with Article 19(3)(b)/(e).
2. **Holds during 30-year archival opening (switch: `holds_block_public_opening`).**
   - *Wording:* After 30 years, Regulation (EEC, Euratom) No 354/83 (as amended) permits public-opening exceptions for privacy (Art. 2(1)), commercial interests (Art. 2(1)), sensitive docs (Art. 2(4)), Euratom Reg. 3 Art. 10 classification (Art. 3), and institutional classification pending Art. 5 review; Article 8(1) second subparagraph separately permits withholding *originals* for legal or administrative reasons when a copy is deposited. Neither ECA audits nor OLAF inquiries are listed as Art. 2 exceptions.
   - *Default (`suspend_opening`):* Active ECA/OLAF/legal-claim holds freeze 30+ year opening to `HOLD_SUSPEND_DISPOSAL` alongside Art. 20 restrictions.
   - *Alternative (`allow_opening_except_art20`):* Only Art. 20 personal-data restrictions suspend 30+ year opening (destruction remains blocked by all active holds).
3. **30-year declassification, privacy & classification gates (adopted: four `Clearance` states).**
   - *Wording:* Regulation 354/83 Article 3 applies specifically to documents classified under Article 10 of Euratom Council Regulation No 3 ("in accordance with Article 10 of Council Regulation No 3 of 31 July 1958 implementing Article 24 of the Treaty establishing the European Atomic Energy Community (*), and have not been declassified."), while Article 5 governs documents classified under the institution's own rules (reviewed by year 25 and at least every 5 years). Article 2(1) allows privacy or commercial exceptions to apply to "all or part of a document", and Annex point 3 forbids altering deposited documents.
   - *Reading taken:* Separate `clearance` into `review_pending` -> `ARCHIVE_REVIEW_REQUIRED`, `blocked_exception` -> `ARCHIVE_WITHHOLD_EXCEPTION`, `partial_redaction_required` -> `ARCHIVE_PARTIAL_ACCESS_COPY`, and `cleared` -> `ARCHIVE_OPEN_DEPOSIT_HAEU`.
4. **Proactive erasure vs periodic review at schedule expiry (switch: `expiry_requires_erasure`).**
   - *Wording:* Article 19(1)(a) obliges erasure where personal data "are no longer necessary", while Recital (20) states "time limits should be established by the controller for erasure or for a periodic review."
   - *Default (`mandatory_erasure`):* Emits `DELETE_REQUIRED_1725`.
   - *Alternative (`periodic_review`):* Emits `REVIEW_PERIODIC_1725`.
5. **Creation clock vs file-closure prerequisite for 30-year opening (switch: `open_file_blocks_archival_opening`).**
   - *Wording:* Regulation 354/83 Article 1(1) starts the 30-year period "starting from the date of the creation of the document" and Article 7 requires transfer to internal historical archives within 15 years of creation; the EIB Data Protection Statement (s. 9) conditions public disclosure on "After declassification and finalisation of post-ARP actions" and 30 years from file closure (for files) or document creation (for individual documents). Note also that Article 1(1) covers institutions/bodies "set up by the legislator" while Recital (5) of Regulation (EU) 2015/496 records EIB deposit under a separate 2005 Convention (whereas the EIB Q&A page states the EIB "is now required" to deposit).
   - *Default (`require_closure`):* Active unclosed files remain `RETAIN_ACTIVE`.
   - *Alternative (`creation_date_clock`):* Selected 30+ year archives enter the 30-year opening flow regardless of `trigger_closed`.
6. **Pre-30 selected archives while `elapsed_years < retention_years` (switch: `archive_wait_for_retention`).**
   - *Default (`immediate_on_closure`):* Closed selected archives aged `< 30` enter `ARCHIVE_RETAIN_INTERNAL` immediately.
   - *Alternative (`after_retention_window`):* They stay `RETAIN_ACTIVE` while `elapsed_years < retention_years` (and `< 30`), matching s. 9's post-ARP sequencing, without ever delaying opening once `years_since_archival_origin >= 30`.
7. **Operational retention disposal requires negative Art. 7 appraisal (adopted: tri-state `Appraisal`).**
   - *Wording:* Regulation 354/83 Article 7 provides for sorting "with the purpose of separating documents that are to be preserved from those that have no administrative or historical value" rather than being itself an affirmative destruction command. Schedule expiry on `unappraised` records therefore emits `APPRAISAL_REQUIRED`; only `not_selected` expired records proceed to `DELETE_REQUIRED_1725`, `REVIEW_PERIODIC_1725`, or `DISPOSE_STANDARD` (under institutional schedule authority).
8. **Whole-year `Nat` strict `<` boundaries and zero-year schedules.**
   - *Reading taken:* Thresholds use strict `<` (`elapsed < retention`, `archival_origin < 30`) so a record reaches eligibility upon completing `retention_years` or `30` whole years; `retention_years == 0` expires immediately on closure. (`<=` inclusive delays and single-year retention shifts are left out as separate conventions.)

## Facts the model takes as already decided upstream

- **Personal data classification:** Whether a record contains personal data of living natural persons (Regulation (EU) 2018/1725 Art. 3(1)), covers only deceased or legal persons (Recital (6)), is an unstructured paper file (Art. 2(5), Recital (8)), or has been irreversibly anonymised.
- **Closure trigger and whole-year clocks:** Whether `trigger_closed` has occurred, the whole years `elapsed_years` and `years_since_archival_origin`, and the caller-supplied operational schedule `retention_years` (`N`).
- **Active hold completeness:** Whether an ECA audit (Art. 287(3) TFEU / Financial Regulation), OLAF inquiry (Reg. 883/2013), litigation hold, or Article 20 restriction is active in reality; the rule cannot detect an unrecorded hold flag.
- **Archival appraisal and clearance:** Reg. 354/83 Art. 7 selection (`appraisal`: `unappraised`, `not_selected`, `selected`) and 30-year opening review (`clearance`: `review_pending`, `blocked_exception`, `partial_redaction_required`, `cleared`).

## What is left out of this first version

- **Internal EIB Directorate Retention Schedules:** No per-document-type retention numbers (`N`) are hardcoded or inferred.
- **Regulation (EU) 2018/1725 provisions left out:** Article 19(1)(b)–(f), Article 19(3)(a) and (c), Article 20(3) (notify data subject before lifting restriction), Article 13 final sentence (mandatory de-identification where archival purpose allows), Article 9 (transmission to non-institution recipients), Recital (6), Article 2(5) and Recital (8), Article 25(4) archiving derogations, data-subject rights (Arts. 17–18, 21–24), and Article 65–66 damages/fines calculation.
- **Archival workflow & transparency provisions left out:** Reactive access requests under Article 15(3) TFEU, Regulation (EC) No 1049/2001, Regulation (EC) No 1367/2006, or the EIB Transparency Policy (and Reg. 354/83 Art. 1(3)); the 15-year internal archive transfer and 25-year/5-year classification review cadence (Reg. 354/83 Arts. 5, 7); Article 8(1) second subparagraph copy-deposit for withheld originals; CJEU/ECB exclusions; and digital/annual-instalment deposit mechanics under Regulation 2015/496 Annex points 1–3.
- **Calendar precision:** Whole completed years only (`elapsed_years`, `years_since_archival_origin`, `retention_years`).

## Worked examples & checks

- [`examples.json`](examples.json): **30 synthetic worked examples** covering all 11 verdicts, all 4 switches, all `appraisal` and `clearance` states, non-personal Art. 20 checks, `retention_years = 40` at archival year `30`, and exact boundary transitions.
- [`test_model.py`](test_model.py): SHA-256 drift verification against `MODEL.bend`, `eu_record_disposition.mjs`, `NAT.bend`, and `BOOL.bend`; all 30 worked examples; a deduplicated **33,792-case** parity sweep across all 16 switch combinations against an independent Python reference implementation; boundary checks across `2^24 ± 1`, `2^31 ± 1`, `2^32 ± 1`, `2^48 - 2`, `2^48 - 1`; and direct `run()` negative refusal tests.
- [`mistakes.py`](mistakes.py): **23 planted mistakes** verified by `mutation_check.py` (all **23 of 23 caught**, including single-branch hold/appraisal/clearance drops, `<` vs `<=`, `elapsed_years` vs `years_since_archival_origin` swaps, switch-threading errors, and Art. 20 personal-data scope inversion).

## Readings least certain for specialist review

1. **Holds suspending 30-year public opening (`holds_block_public_opening`) & Art. 25(4) interaction.**
2. **File-closure clock vs statutory creation-date clock (`open_file_blocks_archival_opening`), plus EIB deposit legal basis (Reg. 354/83 Art. 1(1) vs 2005 Convention / 2023 FPA).**
3. **Mandatory erasure vs Recital (20) periodic review at schedule expiry (`expiry_requires_erasure`) and Art. 13 mandatory de-identification.**
4. **Operational retention sequencing ahead of `< 30` archival handling (`archive_wait_for_retention`).**
5. **Four-way `clearance` split & Art. 8(1) subpara. 2 copy-deposit vs whole-document withholding/partial access copy.**

## Outside review and challenges

[`reviews/`](reviews/) (including the 3-pass Claude Fable 5.2 audit in [`reviews/fable-5-2-build/`](reviews/fable-5-2-build/)) and [`challenges.json`](challenges.json) record the rule's review state: `11 challenges: 8 changed, 0 held, 3 open` (`reviewed_by: null`).
