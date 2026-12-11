**Verdict:** not ready for the briefing as it stands. The kernel, counts and quotations are internally consistent, but the OpenText simulation, the integration snippet, the per-record "proved laws" attribution and two of the four economic pillars would each be challenged quickly by the target audience.

**Basis:** static read only; nothing was executed. The bundle omits `eu_record_disposition.mjs`, its `.sha256`, `reviews/`, `check_quotations.py` and the site's copies of `run_model.mjs`/`examples.json`, so I could not verify hashes, the compiled module or the review queue. Statements about OpenText RM behaviour, TFEU, the Financial Regulation, Reg. 883/2013, GDPR and the MCP SDK come from outside the five bundled sources; confirm them before relying on them.

## Confirmed Defects

### CRITICAL

**C1. The Shadow Audit compares against something OpenText does not have.** (`eu-record-disposition.js`: `SYNTHETIC_OPENTEXT_RECORDS`, `classifyMismatch`)
- `opentext_scheduled_action` uses the rule's own verdict strings (`DELETE_REQUIRED_1725`, `HOLD_SUSPEND_DISPOSAL`). Content Server RM schedules RSI stage actions (Destroy, Review, Export and similar) on a calculated date.
- In RM a hold is a separate object applied to the record. It blocks execution of the RSI action; it does not replace it. A held record still shows "Destroy" as its next action, so `OT-SYN-006` (scheduled `HOLD_SUSPEND_DISPOSAL`) is not a state the system has.
- The headline case `OT-SYN-001` (hold flag set, destroy scheduled, flagged `SPOLIATION RISK`) is the normal, safe state when the hold lives in RM. The real risk is a hold recorded outside OpenText, which the Honest Boundary box says the tool cannot detect.
- HAEU deposit is not an automated scheduled action. Reg. 354/83 Annex pt 2 (inserted by Reg. 2015/496) provides for annual instalments under normal archival processing. `OT-SYN-003`/`004` model a workflow that does not exist.
- Remediation: model three separate things: RSI code, next stage action and calculated date; a list of hold objects with type and source system; and a per-fact source field. Reposition the audit as reconciliation between external hold registers and RM holds. Map RSI actions to verdict classes explicitly instead of using string equality.

**C2. The MCP guard treats lifecycle state as access authorisation.** (`eu-record-disposition.html`, Tab 3 snippet; Pillar 1)
- `verdict !== 'RETAIN_ACTIVE'` blocks retrieval of held records, which are exactly what OLAF, ECA and litigation teams need. Art. 20(2) expressly permits processing restricted data for legal claims.
- It also blocks `ARCHIVE_TRANSFER_HAEU` records, which are public.
- It allows every active personal-data record through. A disposition verdict says nothing about ACLs, classification, need-to-know or purpose limitation (Art. 4(1)(b), Art. 6).
- Remediation: delete the retrieval guard. Limit the AI claim to "excludes records due for erasure from indexing and propagates erasure to derived indexes", and say that access control is out of scope.

### HIGH

**H1. "Proved Bend laws guaranteeing this outcome" is a per-verdict lookup, not a per-record derivation, and it is written into the audit log.** (`lawsForVerdict`; log field `proved_laws`)
- Default readings: an OLAF-only hold cites `eca_hold_forces_suspend`. A closed in-window record cites both open-case laws. Any erasure cites `retention_boundary_at`, which only holds when `elapsed_years == retention_years`.
- Non-default readings: any `DELETE_REQUIRED_1725` verdict lists only `all_readings_total`, which proves totality, not the outcome. `LAWS.bend` has no all-readings erasure law.
- Non-default readings: a cleared personal-data archive with only the holds switch flipped cites `switch_option_a_transfers_uncleared_non_personal`.
- Remediation: select laws by checking each law's hypotheses against facts and readings. Where none applies, print "no proved law fixes this verdict under the selected readings". Rename the heading "Proved laws whose premises this record satisfies".

**H2. Hold citations are legally mis-grounded.** (`citationsForVerdict`; `examples.json` `provision`; HTML law table rows 1–3)
- Art. 25 lets legal acts or OJ-published internal rules (Art. 25(5)) restrict data-subject rights. It is not a preservation basis for ECA or OLAF holds. Within this Regulation the retention basis is Art. 19(3)(b); the underlying duties sit in instruments not in `sources.json` (Reg. 883/2013; the Financial Regulation).
- For the EIB, ECA access is limited to its management of Union expenditure and revenue and is governed by the tripartite agreement (Art. 287(3) TFEU). A blanket "ECA audit hold" on an EIB procurement file (`OT-SYN-006`) is unrealistic.
- Non-personal held records are cited to Reg. 2018/1725 Arts. 20 and 25 (examples.json case 4), contradicting Art. 2(1) and README Reading 4.
- Reg. 354/83 Art. 3 covers only documents classified under Euratom Regulation No 3, Art. 10. It does not support Option B for EIB-classified records. The correct hooks are Art. 5 ("classified in accordance with the rules of the institution concerned"), Art. 2(1) and Art. 2(3). Affects README Reading 2, the HTML specialist row 1 and the JS citations.
- `hold_legal_claim` cites Art. 20(1)(c), which is a restriction requested by the data subject for their own claims, and it overlaps `hold_art20_or_25_restriction`.
- Remediation: cite Art. 19(3)(b) plus the external instrument per hold type; add those instruments to `sources.json`; suppress Reg. 2018/1725 citations when `contains_personal_data` is false; replace Art. 3 with Art. 5.

**H3. `declassification_cleared` merges unrelated gates and misreads "post-ARP".** (`README.md` inputs table; `rule.json`; `MODEL.bend` `archive_after_30_with`)
- One boolean covers security declassification, the privacy exception, the commercial-interest exception, the Art. 2(3) third-party consultation duty (not mentioned anywhere) and "post-ARP actions".
- In EU records practice (assumed here to be the usage in s. 9), ARP is the administrative retention period and post-ARP actions are the disposition outcomes: transfer to historical archives, sample or select, eliminate. They are not a clearance step.
- The model then uses `contains_personal_data` as a proxy for why clearance is missing. A still-classified record containing a name returns `ARCHIVE_REDACT_BEFORE_HAEU`, although redaction does not declassify it.
- Remediation: replace the boolean with a set of blockers (classification, privacy, commercial consultation pending, sensitive). Add `ARCHIVE_REVIEW_PENDING`. Make redaction an access-copy outcome; Annex pt 3 forbids altering deposited documents.

**H4. Pillars 2 and 3 contradict the page's own disclaimers.** (`#economic-case`)
- Pillar 2 says the module "replaces duplicated retention and hold mapping logic". The notice says no retention schedule is embedded. The mapping from record type to N is exactly what is absent, and RM still needs its RSIs to execute anything.
- Pillar 3 promises "confidence to run automated disposal safely". `rule.json` has `"reviewed_by": null` and the README says the rule "decides no real record's disposition".
- Institutions hold back auto-deletion mainly because of metadata quality and sign-off requirements, which the Honest Boundary box excludes.
- "10–20 integrating applications" and "opaque vendor configuration screens" are unsourced; the second is gratuitous.
- Remediation: restate Pillar 2 as "one testable precedence check alongside RM configuration". Restate Pillar 3 as "shadow reconciliation ahead of human-approved disposition lists". Drop the figures or source them.

**H5. The integration snippet does not match the shipped API and fails open.** (HTML Tab 3; `run_model.mjs`; `rule.json`)
- `run_model.mjs` exports `run(facts)` returning `{ verdict }`. The snippet calls `run('eu_record_disposition', recordMetadata)` and reads `.answer.verdict`.
- `decide()` rejects any unknown key. A `recordMetadata` object carrying `doc_id` (which the snippet itself reads) throws `RangeError`.
- Line 1 acts only on `HOLD_SUSPEND_DISPOSAL`. `RETAIN_ACTIVE` and `ARCHIVE_RETAIN_INTERNAL` records proceed to disposal.
- `mcpClient.callTool(name, args)` does not match the MCP TypeScript SDK signature as I know it (`callTool({ name, arguments })`).
- Remediation: show an explicit metadata-to-facts mapping function. Allow destruction only on `DELETE_REQUIRED_1725` or `DISPOSE_STANDARD`. Handle validation errors as "do not dispose".

**H6. `classifyMismatch` ignores direction and states legal conclusions.**
- Scheduled destroy against a proved `RETAIN_ACTIVE` (premature destruction of an open file) is labelled `POLICY MISMATCH`, the mildest flag.
- Scheduled destroy of a historical archive is not counted in the "Spoliation risks" tile.
- Any deviation from `DELETE_REQUIRED_1725` is labelled `REG. 2018/1725 BREACH`. That includes a system honouring a hold the input lacks, and over-retention pending review, which the page itself lists as open Reading #5.
- Under Option A, cautious internal retention (`OT-SYN-010`) becomes `ARCHIVE GATE VIOLATION`; the test file asserts this as intended.
- "Spoliation" and "anti-spoliation practice" are US e-discovery vocabulary.
- Remediation: use asymmetric classes (irreversible action not supported by the rule; over-retention to review; label difference only). Remove "BREACH".

### MEDIUM

**M1. The upload parser gives wrong results on realistic exports.** (`parseRecordsUpload`, `normalizeRecord`, `toInt`)
- A blank `retention_years` cell becomes 0 (`Number('')`), which means immediate disposal.
- A missing scheduled action defaults silently to `RETAIN_ACTIVE`.
- `split(',')` has no quoted-field handling. The tool's own synthetic titles contain commas and cannot be round-tripped.
- Semicolon-delimited CSV (the default for many continental Excel locales) and a UTF-8 BOM are not handled.
- Duplicate `doc_id` values collapse in `renderAuditTable`'s `Map`.
- Remediation: use an RFC 4180 parser with delimiter sniffing; reject blanks and unknown actions; key rows by index.

**M2. The audit log does not support "exact point-in-time replay".** (`runShadowAudit`, download handler)
- `module_sha256` is text fetched from a sidecar file, not a digest of the loaded module. It is `'unavailable'` if the audit runs before the fetch resolves.
- `RULE_VERSION` is a hard-coded date string. `offline_mode: true` is a constant. Citations and laws in the log are UI heuristics (H1, H2).
- The log cannot be re-imported: it uses `inputs`, the parser expects `facts`.
- "Load edge case" resets the switch bar without re-running the audit. A later download has top-level `readings` at defaults while each record's `readings_used` is the old non-default set.
- Remediation: digest the module with `crypto.subtle` and block download on mismatch; stamp readings at audit time; call `onSwitchesChanged()` in the edge-case handler; add an import path for the log.

**M3. Reading tags claim switches the model does not have.** (HTML switch bar and `#specialist-review`)
- "Readings #3 & #4" on `holds_on_non_personal_data`: Reading 3 (hold precedence) is not switchable.
- "Readings #6 & #8" on `boundary_comparison`: Reading 8 (clock origin) is not switchable.
- README priority 5 is the single 30-year clock (Reading 8). The page's row 5 and its edge case demonstrate Reading 6.

**M4. HAEU transfer is not modelled beyond a verdict name.** No instalment, no package, no deposited state.
- Annex pt 1: for digital archives the EUI gets permanent access and the institution remains responsible for preservation. "Transfer" is the wrong word for OpenText-native content.
- Art. 8(1), second subparagraph (deposit of copies in place of originals) is absent.
- A deposited record returns `ARCHIVE_TRANSFER_HAEU` on every later run.

**M5. A record-level `contains_personal_data` boolean barely discriminates.** Almost every file contains staff or signatory names, which are personal data under Art. 3(1). The priority-1 specialist question (Option A or B) therefore concerns a near-empty population.

**M6. Fine and scope framing.** (HTML Pillar 4; `rule.json` `not_covered`)
- "EUR 25,000–50,000 / 250,000–500,000" blurs two tiers. Infringements of Art. 4 and Arts. 14–24 fall under Art. 66(3): 50,000 and 500,000. The site test asserts the blurred string.
- The Art. 66(1) precondition (non-compliance with an EDPS order) is in the README but not on the page.
- GDPR "up to 4%" omits the EUR 20 million alternative. "Translates directly to commercial banks" ignores different article numbering and the absence of Reg. 354/83.
- "Roughly 70" bodies is unsourced and ignores the Art. 2(2)–(4) exclusions.

**M7. The source labelled "EIB Historical Archives Policy (February 2018)" is the EIB Q&A web page about the policy.** Quotations are attributed to the policy itself. Cite the policy document or relabel.

**M8. The Honest Boundary box omits unproved layers.** These are the Bend-to-JS compilation (parity-tested, not proved), `run_model.mjs`, every UI function, and the mismatch between `elapsed_years` and `years_since_closure`. "Statutory invariant" and "without hidden branches" overstate what 39 author-written laws show. Outside the default readings only the 9 all-readings laws and 5 switch laws apply.

**M9. The page never states plainly that no specialist has reviewed the reading.** The README does. "Queued for" is softer.

### LOW

- `computeReadingSensitivity` tests single flips only. Example: a cleared archive with `elapsed_years == retention_years` and `years_since_closure` of 31 shows no flips, yet becomes `RETAIN_ACTIVE` when both the archive and boundary switches flip. Enumerate all 16.
- The Reading #8 note is attached to held archives whose verdict does not depend on it.
- Boundary labels read "Trigger at exact boundary year (< N, < 30)"; the inequality describes the retain condition.
- The form allows `elapsed_years` with the trigger unchecked. A blank number field becomes 0. The static badge reads `HOLD_SUSPEND_DISPOSAL` without JS.
- "100% offline" while the page fetches two same-origin assets.
- `rule.json` says Art. 19(1)(b)–(f); the README lists (b)–(d).
- No test asserts that `{{eu_records.*}}` placeholders resolve to 39, 26 and 17.
- The README link targets the `feat/eu-record-disposition` branch.
- The package is `uk-proved-rules` in `uk-law-proofs`. There is no OpenText non-affiliation statement.
- "Lean-verified kernel", "Lean-proven kernel" and "Lean 4.34.0 kernel" are three different wordings.
- `read_on` is 2026-12-11, but the captured EIB page footer reads "© European Investment Bank 2025". Verify the provenance date.

## Open Judgment Calls

1. **Option A or B (Reading 2).** Option A releases records that have not been declassified. The EIB page says records may be made public "once declassified", so A is not a defensible alternative for classified material. The real question is whether an absent clearance flag should block records that were never classified. The switch does not frame it that way.
2. **Holds on non-personal records (Reading 4).** The alternative is framed as a data-protection scope point. A litigation or audit hold on non-personal records never rested on Reg. 2018/1725. The honest alternative is "this flag is invalid on non-personal records", not "dispose".
3. **Proactive erasure or periodic review (Reading 5).** Ranked third but has no switch, and the `BREACH` flag pre-judges it. Recital 20 offers "erasure or ... periodic review" as alternatives.
4. **Archive status bypassing retention (Reading 10).** Statement s. 9 sequences disclosure after "finalisation of post-ARP actions", which fits `after_retention_window` better than the default. A reasonable archivist could ask for the default to be reversed.
5. **Boundary comparison (Reading 6).** One switch moves two independent conventions. For Art. 1(1) ("after the expiry of a period of 30 years"), 30 completed years is hard to dispute. The retention boundary depends on schedule convention such as year-end cut-off.
6. **Clock origin (Reading 8).** Art. 1(1) runs from document creation; the EIB statement uses file closure for files. Leaving the choice upstream is defensible, but then the two year inputs should be named for what they are.
7. **Whether Reg. 354/83 binds the EIB directly.** Art. 1(1) covers bodies "set up by the legislator". Reg. 2015/496 recital 5 records a separate EIB convention. The EIB page says it "is now required". The README's "each covered institution" is careful; the page's citations are not.
8. **Holds blocking HAEU deposit and overriding open status (Reading 3).** Conservative and defensible, but not switchable despite the page tag.

## Verified Strengths

- The article mapping (access 17, rectification 18, erasure 19, restriction 20, restrictions 25, fines 66) matches the Regulation text.
- The README quotations I checked match the bundled sources: Arts. 2(1), 4(1)(e), 13, 19(1)(a), 19(3), 20, 25(1) and (5), 66(1)–(3), 99 and Recital 20; Reg. 354/83 Arts. 1, 2, 3, 5, 7 and 8 as amended; Reg. 2015/496 recital 5; EIB statement ss. 2 and 9.
- Counts reconcile: 39 laws in 14 groups; 26 examples (20 default, 6 switch); 17 mutants; 6,144 + 36,864 = 43,008 parity cases; 2^48 − 1 = 281474976710655.
- The precedence order is identical in the README steps, `MODEL.bend` and `reference_disposition`.
- All five presets and all ten synthetic records give the verdicts the tests assert, traced by hand.
- Dates are consistent across `sources.json`, `rule.json`, the README, the page front matter and `RULE_VERSION`.
- Switch values and defaults agree across `rule.json`, `run_model.mjs` and the HTML selects.
- Uploaded content is rendered with `textContent`, and files are read with `file.text()` without any upload call.
- Sensitivity callouts are computed through the compiled module, not re-implemented.
- The Honest Boundary box correctly states that an unrecorded hold cannot be detected.
- The README's description of Art. 66 is accurate: an order precondition, two tiers, and no turnover basis.
