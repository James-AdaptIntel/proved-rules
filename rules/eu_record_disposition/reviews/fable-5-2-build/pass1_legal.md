**Scope.** I checked everything by reading the bundle; I did not run Bend, Node, pytest or `check_quotations.py`. `reviews/`, `build.sh`, the built `.mjs`, the `.sha256` file and `check_quotations.py` are not in the bundle and are unverified. Where I rely on knowledge outside the five sources, I say so.

## Confirmed Defects

### CRITICAL

None. Under the default readings and the documented input semantics, I found no verdict that destroys or publishes a record the bundled sources forbid. H1–H6 are legal-basis and modelling errors; H3 and H6 become destruction or release risks if the inputs are populated naively.

### HIGH

**H1. Holds are made to block public opening without legal basis.**
- **Where:** `README.md` Law 2 and Reading 3; `LAWS.bend` `hold_blocks_public_transfer` and the four `*_hold_forces_suspend` laws; `examples.json` case 3; HTML law table rows 2 and 11.
- **What is wrong:** After 30 years, the only grounds for withholding are privacy, commercial interests, sensitive documents and Euratom-classified documents (Reg. 1700/2003 recital 3; Reg. 354/83 Arts. 2–3 as amended). An ECA audit, OLAF inquiry or legal claim is not one of them.
- **Cited provisions do not support it:** Art. 20(2) of Reg. 2018/1725 permits processing of restricted data for "important public interest" and third-party rights. Art. 25(1) restricts data-subject rights and says nothing about public access. Art. 19(3) concerns erasure only.
- **What the law does allow:** Art. 8(1), second subparagraph (Reg. 2015/496) lets the original be withheld "for legal or administrative reasons" with a copy deposited.
- **Fix:** Make holds block destruction unconditionally. Make "hold blocks public opening" a switch, or limit it to an Art. 20 restriction on personal data. Correct the citations.

**H2. `hold_art20_or_25_restriction` merges two unrelated provisions, and Art. 25 is mis-cited as a hold authority.**
- **Where:** `MODEL.bend` `Holds.art20_or_25_restriction`; `rule.json` field description; `examples.json` cases 1, 2 and 4; `citationsForVerdict` in the JS.
- **Art. 20** is a data-subject right to restriction of *processing* (Art. 3(4)).
- **Art. 25** lets legal acts or OJ-published internal rules (Art. 25(5), with Art. 25(2) content and Art. 25(6) notice) restrict the *application of rights* in Arts. 14–22, 35 and 36. It imposes no preservation duty, and it can restrict Art. 20 itself.
- **ECA/OLAF examples** cite Art. 25(1)(b), (c), (g) as the hold basis. Within the Regulation the relevant provision is Art. 19(3)(b); the real retention duties lie in instruments not among the sources.
- **Omitted:** Art. 25(4) allows archiving derogations from Arts. 17, 18, 20–23. An Art. 20 restriction may therefore not bind historical archives at all, yet the model freezes them unconditionally.
- **Unsourced:** "Ombudsman" appears in no source. No Art. 25 internal rule is pinned.
- **Fix:** Split into `hold_art20_restriction` (reject it when `contains_personal_data` is false) and drop Art. 25 as a hold. Add Art. 25(4) to the readings.

**H3. `declassification_cleared` is one boolean covering several distinct legal states.**
- **Where:** `MODEL.bend` `archive_after_30_with`; `README.md` Reading 2; `examples.json` cases 18 and 19.
- **Conflation:** `false` covers "review not done" and "reviewed, exception applies". It also covers classification, commercial, personal-data and "post-ARP" grounds together ("ARP" is undefined in every source).
- **Consequence for personal-data records:** A classified or commercially confidential record that contains a name returns `ARCHIVE_REDACT_BEFORE_HAEU`. That prescribes redaction and implies a path to deposit.
- **Consequence for non-personal records:** A 33-year-old unreviewed record returns the same `ARCHIVE_RETAIN_INTERNAL` as a 5-year-old archive. This hides an overdue Art. 5 review (first by year 25, then at least every five years, "for the sake of compliance with the 30-year rule") and the Art. 1(1) opening duty.
- **Omitted everywhere:** Art. 2(3) (third-party consultation and overriding public interest for commercial interests) and Art. 2(4) (sensitive documents).
- **"Redact" prejudges the outcome:** Art. 2(1) allows the exception to apply to "all or part" of a document. Art. 2(2) requires disclosure "in accordance with" the data-protection regulation — today Arts. 4, 5 and 9 of Reg. 2018/1725. Art. 9 (transmission to non-institution recipients, including 9(3)) is never cited.
- **Fix:** Use per-ground tri-state inputs. Add verdicts for review pending/overdue, withheld under an exception, and partial opening.

**H4. Art. 3 of Reg. 354/83 is quoted with an elision that changes its scope.**
- **Where:** `README.md` Reading 2: "shall not have access to documents that have been classified... and have not been declassified". It propagates to the `MODEL.bend` header comment, `examples.json` case 19, the JS citations and the HTML.
- **What is wrong:** The omitted words are "in accordance with Article 10 of Council Regulation No 3 of 31 July 1958 implementing Article 24 of the Treaty establishing the European Atomic Energy Community". Art. 3 covers Euratom-classified documents only.
- **Correct provisions:** Classification under the institution's own rules (here the EIB Information Classification Policy) is governed by Art. 5 and, at most, Art. 2(4).
- **Fix:** Cite Art. 3 only for Euratom material. For Option B, cite the EIB page's own sentence that such documents "are not subject to disclosure since they are covered by the derogations set out in Articles 2 and 3", labelled as the EIB's gloss.

**H5. The "closure prerequisite" is presented as proved published law.**
- **Where:** `MODEL.bend` `disposition_after_holds` (`case False{} False{}`); `LAWS.bend` `open_case_never_destroyed_or_transferred` and `all_readings_open_case_safe`; `examples.json` case 6; HTML row 13 ("Published core across all open readings").
- **What is wrong:** Art. 1(1) runs the 30 years "from the date of the creation of the document". Art. 7 requires transfer to the historical archives within 15 years of creation. Neither depends on file closure.
- **The EIB statement does not support it either:** Data Protection Statement s. 9 uses the creation date for "individual documents".
- **Effect:** A 35-year-old document in an open file is due for opening under the Regulation, but the model returns `RETAIN_ACTIVE` under every switch setting.
- **Fix:** Make this a switch with a separate `years_since_creation` input. Remove the "published core" label and the "closure prerequisite" provision string.

**H6. `historical_archive: Bool` cannot distinguish "appraised and rejected" from "never appraised".**
- **Where:** `MODEL.bend` `Record.historical_archive` and `expired_disposition`; `README.md` Law 6.
- **What is wrong:** `false` plus schedule expiry yields a destruction verdict. Art. 7 requires a sorting process under Art. 9 criteria before any separation.
- **Mis-citation:** Art. 7 is cited as authority for `DISPOSE_STANDARD`. It only describes sorting at transfer; it is not a disposal mandate.
- **Fix:** Use a tri-state appraisal input. Return an "appraisal required" verdict when the record is unappraised.

**H7. The site presents a disposition verdict as an AI-access authorisation.**
- **Where:** `eu-record-disposition.html`, the "Primary lever" pillar and the snippet `if (verdict !== 'RETAIN_ACTIVE') blockRetrievalOrRequireReview()`.
- **What is wrong:** `RETAIN_ACTIVE` says nothing about lawfulness (Art. 5), purpose compatibility (Arts. 4(1)(b), 6) or a DPIA for new technology (Art. 39).
- **Perverse result:** The snippet allows retrieval of live KYC files and blocks retrieval of public archives.
- **Fix:** Remove the snippet or qualify it explicitly.

### MEDIUM

**M1. Law 5 cites a retention ceiling as a retention floor.**
- **Where:** `README.md` Law 5; HTML row 5; the `RETAIN_ACTIVE` citations in the JS.
- **What is wrong:** Art. 4(1)(e) limits storage; it does not protect data from deletion inside a schedule. Art. 19(1)(b)–(f) can require earlier erasure.
- **Fix:** Cite the schedule itself, and Art. 19(3)(b) only where a legal retention duty exists.

**M2. Reg. 2018/1725 is cited for records with no personal data.**
- **Where:** `examples.json` case 4 ("Art. 20(2), Art. 25(1)"); HTML row 1 (blocking `DISPOSE_STANDARD`); the JS hold and `RETAIN_ACTIVE` citations.
- **What is wrong:** Art. 2(1) limits the Regulation to personal data. These citations also flow into the downloadable audit log.

**M3. The `holds_on_non_personal_data` alternative is a non sequitur for `hold_legal_claim`.**
- **What is wrong:** A litigation hold on non-personal records never rested on Reg. 2018/1725, so the Regulation's scope cannot lift it. The switch presents destroying litigation evidence as a "reading".
- **Fix:** Classify `hold_legal_claim` with ECA/OLAF as always applying.

**M4. `boundary_comparison` is a questionable switch.**
- **What is wrong:** With inputs defined as completed whole years, "after the expiry of a period of 30 years" is satisfied at 30, so `<` is the only textual reading.
- **Side effects:** `<=` over-retains personal data a year past the schedule. One switch also couples two unrelated thresholds (the retention schedule and Reg. 354/83).

**M5. The 30-year rule is framed as a prohibition.**
- **Where:** Law 8 ("declassification floor"); `examples.json` case 15; OT-SYN-003 flagged "ARCHIVE GATE VIOLATION".
- **What is wrong:** Art. 1(1) sets a duty to open after 30 years. No source forbids earlier release of a cleared record.
- **Sources pointing the other way:** Art. 1(3), and the EIB page ("including those less than 30 years old, shall remain accessible").
- **Naming:** Declassification review is due by year 25 (Art. 5), not year 30.

**M6. `classifyMismatch` labels are legally skewed.**
- **Over-flagging:** Any scheduled action other than deletion, where the proved verdict is `DELETE_REQUIRED_1725`, is a "REG. 2018/1725 BREACH". That includes a scheduled hold the kernel was not told about.
- **Under-flagging:** A scheduled deletion of a `RETAIN_ACTIVE` record is only "POLICY MISMATCH". A scheduled deletion of an archival record is only "ARCHIVE GATE VIOLATION". Both are irreversible destruction.
- **Terminology:** "Breach" collides with "personal data breach" in Art. 3(16).

**M7. `lawsForVerdict` lists laws that do not apply to the record.**
- **Where:** The JS function, shown under "Proved Bend laws guaranteeing this outcome" and exported as `proved_laws`.
- **Examples:** All four single-hold laws are listed for any hold. `switch_option_a_transfers_uncleared_non_personal` is listed for a cleared transfer under any non-default switch.

**M8. Reading 10 mis-describes its alternative.**
- **What is wrong:** It says `after_retention_window` changes "only the internal label". When `retention_years` exceeds 30, it returns `RETAIN_ACTIVE` past year 30 and delays public opening.
- **Where:** `archive_wait_pick` ignores `years_since_closure` when inside the retention window.

**M9. Source provenance is overstated.**
- **Policy quotes:** Passages attributed to the "EIB Historical Archives Policy (February 2018)" come from a web Q&A page, not the policy document.
- **Not pinned:** Consolidated Reg. 354/83, Reg. 1049/2001, the EIB Transparency Policy, and the EIB Group Retention Policy (2022) are relied on but are not sources.
- **Article labels:** "Article 1(1)", "Article 7" and "Article 8" under the 1700/2003 and 2015/496 headings are articles of Reg. 354/83 as amended.

**M10. Relevant provisions are omitted without acknowledgement.**
- Art. 19(3)(a) and (c).
- Art. 20(3) (inform the data subject before lifting a restriction).
- Art. 13, final sentence (de-identify where the purpose allows), against permanent identifiable retention.
- Recital 6 (deceased persons and legal persons are out of scope), which is decisive for archives over 30 years old.
- Art. 2(5) and recital 8 (unstructured paper files are out of scope).

### LOW

- **L1.** Two double-quoted README passages contain "..." elisions (Reading 2 on Art. 3; Reading 10 on Art. 4(1)(e)). The README claims word-for-word checking and `not_quotations` is empty. Source curly quotes are rendered straight.
- **L2.** The README intro says fines follow non-compliance with an order "under Article 58(2)"; the text limits this to points (d)–(h) and (j). "Sanction of last resort" comes from recital 81, not Art. 66. Art. 66(4) is omitted.
- **L3.** The EUR-Lex label "32015/496" should be `32015R0496`.
- **L4.** The site tags the hold switch "Readings #3 & #4" and the boundary switch "#6 & #8"; neither switch controls Reading 3 or 8. README lists erasure grounds (b)–(d); `rule.json` says (b)–(f).
- **L5.** Law 10 is titled "Time monotonicity" but proves four point transitions only. Reading 3 says Art. 20(4) "requires" surfacing a freeze; it requires marking Art. 20-restricted personal data "in principle".
- **L6.** Recital 5 (the 2005 Convention) is presented as the EIB's deposit basis. The Data Protection Statement cites a 2023 framework partnership agreement.
- **L7.** OT-SYN-005 and the `active-loan` preset give `elapsed_years` for open records, contradicting the field definition. Case 16 says "day/year before". OT-SYN-010 treats a "commercial agreement" as free of personal data despite signatories.
- **L8.** Site claims "roughly 70" bodies and "translates directly to commercial banks" are unsourced. Reg. 354/83 does not apply to commercial banks.
- **L9.** `normalizeRecord` defaults a missing `opentext_scheduled_action` to `RETAIN_ACTIVE`, fabricating audit comparisons.

## Open Judgment Calls

- **Option B default.** The outcome (do not release) is defensible. Option A is not a reading of the texts, because Art. 2(3) and Art. 5 preclude releasing unreviewed material. The real fork is the one in H3, which the switch does not capture.
- **Proactive erasure (Reading 5).** The text of Art. 19(1) supports it. Recital 20's "erasure or for a periodic review" means `retention_years` could be a review limit. This is higher-stakes than `boundary_comparison` and deserves a switch or a review verdict.
- **Clock origin (Reading 8).** The EIB's "File closure" clock runs later than the Regulation's creation clock. Leaving the choice upstream hides a possible conflict; see H5.
- **Whether Reg. 354/83 binds the EIB.** Art. 1(1) covers institutions and bodies "set up by the legislator". Recital 5 of 2015/496 describes a "separate Convention". The EIB page says it "is now required" to deposit. The README adopts the EIB view without flagging the tension.
- **HAEU deposit as a Chapter V transfer.** The EUI is, to my knowledge, founded by intergovernmental convention, which would fit Art. 3(21). Art. 8(11) makes it a processor. The Data Protection Statement s. 8 says there are no transfers outside the EU/EEA. The README dismisses Chapter V as out of scope although the transfer verdict directly raises it.
- **"Contains personal data" versus the privacy exception.** The exception turns on harm to "privacy and the integrity of the individual", not on mere presence of names. Routing through a cleared flag is fair; the "redact" label is not.
- **Hold granularity.** Art. 19(3) applies "to the extent that" processing is necessary. Whole-record freezing is conservative and reasonable.
- **`archive_before_retention_expiry`.** Low stakes and fairly framed, apart from M8.
- **Readings 1, 7 and 11.** Sound. Reading 12 is acceptable only if M5 is corrected.

## Verified Strengths

- **Quotations.** Apart from L1, every quotation I compared matches the source text (allowing for line breaks and curly quotes). That covers Reg. 2018/1725 Arts. 2(1), 4(1)(e), 13, 19(1)(a), 19(3)(b)/(d)/(e), 20(1)(c)/(2)/(4), 25(1) and (5), 66(1)–(3), 99 and recital 20. It also covers Reg. 354/83 Arts. 1(1), 1(2)(b), 1(3), 2(1), 5, 7, 8(1)/(4)/(11)/(12), recital 5 of 2015/496, the EIB page passages, and Data Protection Statement ss. 2 and 9.
- **Article numbering.** The mapping (17 access, 18 rectification, 19 erasure, 20 restriction, 25 restrictions, 66 fines) and the fine caps are correct.
- **Erasure duty.** Art. 19(1) imposes a controller obligation independent of any request.
- **Model versus documentation.** `MODEL.bend` precedence matches the README's seven-verdict description. The Python reference in `test_model.py` matches it by inspection.
- **Counts.** 39 laws, 26 examples, 17 mutants, 6,144 + 36,864 = 43,008 sweep cases, and the 2^48 − 1 bound in `rule.json` are all correct.
- **Disclosures.** The no-endorsement notice, the absence of any embedded retention schedule, and the "honest boundary" statement on unrecorded holds are accurate.
