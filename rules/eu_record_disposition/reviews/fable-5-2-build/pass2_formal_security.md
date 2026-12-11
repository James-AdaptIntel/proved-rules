No CRITICAL defect found. By hand-trace, `MODEL.bend` matches the README decision table, all 26 examples and the Python reference under all 16 switch settings, and the site JS has no HTML-injection sink. The material problems are three:

- Proof coverage collapses once any reading switch leaves its default.
- The UI and the exported audit log attest proof coverage and a module hash that nothing computes.
- The upload path coerces blank numerics to 0 and mis-joins duplicate IDs.

**Limits.** Nothing was executed (no Bend, Node or pytest run); every finding is from reading the bundle. The following are not in the bundle, so claims that depend on them are unverified:

- Proof base and build: `eu_record_disposition.mjs`, `.sha256`, `build.sh`, `base/NAT.bend`, `base/BOOL.bend`.
- Checkers: `mutation_check.py`, `check_quotations.py`, `check.py`.
- Other: `reviews/`, the site layout template, the `uk-proved-rules` package.

## Confirmed Defects

### CRITICAL

None found, subject to the limits above.

### HIGH

**H1. Off-default readings are almost unspecified by `LAWS.bend`; the runtime never calls the function Laws 1–12 are about.**

- Laws 1–12 (25 claims) quantify over `M.disposition`, i.e. `Readings{True,True,True,True}` only.
- `run_model.mjs` calls `model['disposition_with']` with a wrapper-built `Readings`. The proved entry point `M.disposition` is not executed, and the string-to-Bool mapping is covered only by tests.
- Under the other 15 combinations, the only proved facts are the 9 `all_readings_*` laws and 5 `switch_*` point slices.

The following properties hold in the model by inspection but are not proved off-default:

| Unproved property (for all `r` unless noted) | Current coverage |
|---|---|
| `Nat.is_lt(el, ret)` ⇒ not `is_destruction` (README Law 5) | Default only. Flipping the unrelated Option A switch leaves premature destruction constrained by no law. |
| `historical_archive == False` ⇒ not `is_public_transfer` | Not a law at any reading; only implied at default by the pointwise laws. |
| Expired, unheld, non-archival ⇒ `DeleteRequired1725` / `DisposeStandard` | Default only. |
| `Readings{np, True, ai, ex}`: `legal_claim` or `art20_or_25` hold on a non-personal record ⇒ `HoldSuspendDisposal` | Default only. |
| `Readings{True, dpr, ai, ex}`: un-cleared archive never transfers (Option B) | Default only, plus the personal-data case. |
| Upper side of the alternate boundary: `after_threshold_year`, `el = 1+ret` ⇒ destroy; `ysc = 31` cleared ⇒ transfer | None. |
| Hold monotonicity (`holds_le`) for arbitrary `r` | Law 11 is default only. |
| Interaction `{archive_immediate_on_closure=False, expire_at_threshold=False}` | None; every `switch_*` law pins at least one other switch to default except `…keeps_year_n_active`. |
| Frame conditions (a switch changes nothing outside its slice) | None. |

Realistic defects that leave all 39 law statements true and pass all 26 examples (only the parity grid catches them):

- `within_threshold` `case False{}` → `True{}` or `Nat.is_le(elapsed, 1n+limit)`. The alternate reading then never expires, or is off by one.
- `any_hold_with` rewritten so `legal_claim` ignores `dpr_holds_apply`.
- `archive_wait_pick` `case False{}` passing `True{}` for `expire_at_threshold` or for `non_personal_archive_clearance`.
- `closed_disposition_with` `case True{} False{}` using `Nat.is_lt(elapsed_years, retention_years)` instead of `within_threshold(expire_at_threshold, …)`.

*Remediation:* add an independent flat decision-table `spec(r, rec)` in `LAWS.bend` and prove `M.disposition_with(r, rec) == spec(r, rec)` for all `r, rec`. Alternatively add the rows above as `all_readings_*` laws plus necessary-and-sufficient conditions for `is_destruction` and `is_public_transfer`.

**H2. `lawsForVerdict` (`eu-record-disposition.js`) emits false proof attestations, shown under "Proved Bend laws guaranteeing this outcome" and exported as `proved_laws`.**

The list is keyed on the verdict label, not on the facts. Listed laws often have hypotheses the record does not satisfy:

- Open-case `RETAIN_ACTIVE` lists `closed_within_retention_retains` and `retention_boundary_before`.
- OT-SYN-009 (35 years) lists `archive_boundary_year_30`.
- OT-SYN-010 (33 years, un-cleared) lists `archive_under_30_retains_internal`.
- With any switch flipped, `DELETE_REQUIRED_1725` lists only `all_readings_total`, which is vacuous (see M1).
- With any switch flipped, a `HOLD` from a legal-claim flag on a non-personal record lists four laws, none of which covers it.

*Remediation:* compute the list from facts and readings by evaluating each law's hypotheses. Show "no proved law covers this input under the active readings" when the list is empty. Remove `proved_laws` from the export until then.

**H3. The "pinned module hash" is displayed and exported but never computed; nothing ties the executing JS to the proved source.**

- `eu-record-disposition.js` fetches `eu_record_disposition.mjs.sha256` and prints its text into `#eu-sha256` and into every `module_sha256` field. A modified `.mjs` served beside the original sidecar shows the "pinned" hash.
- `test_module_matches_the_committed_bend_source` compares files to the same recorded list. It does not rebuild.
- The kernel checks Bend terms, not the Bend-to-JS emission. No test asserts that the site's copies equal the proofs-repo artifacts.
- If the audit runs before the fetch resolves, the log records `'unavailable'`.
- `RULE_VERSION` and `offline_mode: true` are literals, not measurements.

*Remediation:*
- In the browser, fetch the module bytes, hash them with `crypto.subtle.digest('SHA-256', …)`, and compare against a hash embedded in the HTML at build time (or use import-map `integrity`). Block verdict rendering on mismatch.
- In CI, run `build.sh` and byte-compare the output; assert the site copies match the pinned hashes.
- Relabel the tile "recorded hash (not verified in this browser)" until the above is done.

**H4. Upload parsing coerces blank numerics to 0 and defaults a missing action (`toInt`, `normalizeRecord`).**

- `Number(String(v).trim())` turns `''`, `' '` and JSON `[]` into 0. Hex (`0x10`) and exponent (`1e2`) strings are also accepted.
- Example: a CSV row with an empty `retention_years` cell, closed, personal data, scheduled `DELETE_REQUIRED_1725`. It is audited as `retention_years = 0`, gets `DELETE_REQUIRED_1725`, and is flagged `MATCH`. A record with no schedule is certified as correctly scheduled for erasure.
- A JSON record with no `opentext_scheduled_action` key defaults to `'RETAIN_ACTIVE'`.
- Action strings are not validated against `VERDICTS` (see M3).
- Unknown columns are ignored silently.

*Remediation:* require `/^(0|[1-9]\d*)$/` for strings and `typeof === 'number'` otherwise. Require the action field and check it against `VERDICTS`. Reject unknown columns. Route each record through `run()`.

**H5. `renderAuditTable` joins results to rows by `doc_id` through a `Map`, so duplicate or blank IDs show another record's verdict and flag.**

- `String(raw.doc_id ?? …)` keeps `''`, so a CSV with blank `doc_id` cells collides on every row.
- A row that is a true `SPOLIATION RISK` can display the last duplicate's `MATCH`. The summary counts and the JSON export stay correct, so the table contradicts them.

*Remediation:* join by index, and reject duplicate or empty IDs at parse time.

### MEDIUM

**M1. "39 universal claims" overstates independent content, and two law-group names promise more than is stated.**

- `disposition_is_one_of_seven_verdicts` and `all_readings_total` are type-level tautologies. `is_valid_verdict` returns `True{}` on every constructor.
- Law 10's four claims are instances of Laws 5, 6 and 8.
- Laws 1 and 2 follow from Law 3 by case split.
- "Time monotonicity" (Law 10) contains no monotonicity statement.
- "Exact effect of each reading switch" (Law 14; HTML row 14 "Exact outcome verified") is five point slices with no frame law.

*Remediation:* drop or relabel the tautologies, report independent claims separately, and rename groups 10 and 14.

**M2. `computeReadingSensitivity` flips one switch at a time and misses interactions.**

- Example: archival, closed, unheld, cleared, `elapsed_years == retention_years`, `years_since_closure = 35`.
- Every single flip gives `ARCHIVE_TRANSFER_HAEU`.
- Flipping `after_retention_window` and `after_threshold_year` together gives `RETAIN_ACTIVE`.
- The panel reports no switch sensitivity for this record.

*Remediation:* evaluate all 16 combinations (16 `decide` calls).

**M3. `classifyMismatch` and `flagClass` mis-rank destruction risks.**

- Proved `RETAIN_ACTIVE` (open case or in-retention) with scheduled `DELETE_REQUIRED_1725` or `DISPOSE_STANDARD` is `POLICY MISMATCH`, styled as grey `eu-flag--pending`, and is not counted under "Spoliation risks".
- Proved `ARCHIVE_RETAIN_INTERNAL` with scheduled deletion (destroying a permanent archive) is the amber `ARCHIVE GATE VIOLATION`, the same class as a mistimed transfer.
- Proved `HOLD` with scheduled `ARCHIVE_REDACT_BEFORE_HAEU` (altering held data; Art. 20(2) permits only storage) is not flagged as spoliation.
- An unrecognised action string such as `DELETE` or `Destroy` against a proved `HOLD` degrades to `POLICY MISMATCH`.
- `REG. 2018/1725 BREACH` states a legal conclusion that depends on unreviewed Reading #5. Recital (20) allows "a periodic review".

*Remediation:* classify by the action class of the scheduled and proved verdicts (destroy, release, alter, retain). Treat any scheduled destroy or release against a proved non-destroy or non-release as top severity. Rename the breach label to something like "erasure due under default reading".

**M4. Validation paths and numeric range are untested, and the proof's `Nat` is unbounded while the runtime is capped.**

- No test calls `run()`.
- The CLI path's `extractFacts` strips unknown keys, so `only()`'s refusal is never exercised. A misspelt `readings` key silently yields default readings.
- No negative tests exist (wrong types, floats, negatives, bad enums, non-plain objects). Replacing `yesOrNo` with `!!value`, or deleting the `LARGEST_YEARS` check, survives every suite.
- No case exceeds 31 years. Fidelity of the compiled comparison on `[32, 2^48)` rests on an unseen artifact.

*Remediation:* add refusal tests through `run()`. Add boundary cases at 2^24±1, 2^31±1, 2^32±1, 2^48−2 and 2^48−1, and a rejection at 2^48. Add non-default sweeps with `retention_years` in `{0, 1, 30, 31}`.

**M5. `mistakes.py` measures each law against its own negation, not specification adequacy.**

- All 17 mutants are single edits paired 1:1 with a law written for them.
- No mutants cover argument swaps (`elapsed_years`/`years_since_closure`, `retention_years`/`elapsed_years`), precedence reorder, switch-threading (the H1 list), or field-order changes in `type Record`, `Holds` or `Readings`. `LAWS.bend` builds these positionally while `run_model.mjs` binds by name, so a field-name reorder leaves every proof intact.
- If `mutation_check.py` (not in the bundle) counts "PROOF.bend fails to check" as caught, it conflates proof-script breakage with a falsified claim. The first H1 mutant breaks helper `within_threshold_when_lt` while every `LAWS.bend` statement stays true.

*Remediation:* add the H1 mutants. Require a counter-example or a failed re-proof of the named law's statement, not just a script failure.

**M6. `citationsForVerdict` and `examples.json` `provision` fields cite Regulation (EU) 2018/1725 where its own scope excludes it.**

- Non-personal records under `hold_art20_or_25_restriction` (example 4, the `all_records` reading) display "Art. 20(2), (4) … & Art. 25(1)". Art. 2(1) and Art. 3(1) confine the Regulation to personal data.
- ECA and OLAF holds are cited to Art. 25(1)(b), (c), (g). Art. 25 permits restricting data-subject rights via instruments meeting Art. 25(5); it is not a preservation duty. None of the five sources establishes an audit or investigation hold. The EIB statement s. 7 lists ECA, OLAF and EPPO only as recipients.
- `HOLD` citations list every raised flag, even one ineffective under `personal_data_only_for_dpr_holds`.
- This is unproved hand-written JS rendered directly under "Proved verdict".

*Remediation:* cite "caller-asserted institutional hold (no basis in the listed sources)" for these cases. Make citations depend on the effective hold. Label citations as editorial.

**M7. Playground `readFacts` silently coerces blank, non-numeric and negative input to 0 and truncates decimals.**

An emptied `retention_years` on a closed record yields `DELETE_REQUIRED_1725` or `DISPOSE_STANDARD`.

*Remediation:* show a validation error and withhold the verdict.

**M8. The integration snippet in `eu-record-disposition.html` contradicts `rule.json`.**

- It passes `recordMetadata` (which carries `doc_id`) to a schema with `additionalProperties: false`. `only()` throws on it.
- Nothing catches the throw, so `suspendWorkflow` never runs. As written this is a fail-open pattern.
- It reads `.answer.verdict`, while `run()` returns `{verdict}`. The package wrapper is unseen.

*Remediation:* pass only the eleven facts, wrap in try/catch that suspends on error, and align the result shape.

**M9. "Zero external API calls", "zero data egress" and "100% offline" are true only by inspection of this one script.**

- The script issues two same-origin `fetch` calls (`.sha256`, `examples.json`) with no user data.
- No CSP appears in the bundle and the layout template is unseen.
- There is no service worker, and `file://` loading breaks module import and both fetches.

*Remediation:* ship `Content-Security-Policy: default-src 'none'; script-src 'self'; style-src 'self'; connect-src 'self'; base-uri 'none'; form-action 'none'`. The page's own markup and script are compatible with it. Reword the claim to "no network requests carrying record data; requires initial page load".

**M10. Overclaims in the Proof Certificate tab and the Honest Boundary box.**

- Honest Boundary says the kernel "obeys every statutory invariant in `LAWS.bend` without hidden branches or precedence bugs".
  - The laws are the authors' formalised readings. README Reading 3 concedes there is no statutory precedence table.
  - Absence of other bugs is not a theorem; see the H1 survivors.
  - The box names only upstream data entry as unproved. It omits compile fidelity, the wrapper mapping, off-default coverage, and all site JS (citations, flags, sensitivity, parser).
- "Proved verdict" label: verdicts are computed. Proofs concern `MODEL.bend`, and for non-default switches mostly do not apply.
- Row 12 "exactly one of the 7 mutually exclusive verdicts" is determinism plus typing.
- The "Bend 2.0.40 + Lean 4.34.0 kernel" tile: the proofs are Bend terms. The Lean verification of the kernel is asserted, not evidenced in the bundle.
- "43k parity" counts 2,304 cases twice. Sweep 2 at default readings repeats sweep 1 on `(5,4)`, `(5,5)`, `(5,6)` × `29`, `30`, `31`.
- Economic pillars: "Eliminates rule-logic defects" and "confidence to run automated disposal safely" exceed the stated boundary.

### LOW

- **L1. `run_model.mjs` hardening.**
  - `-0` is accepted.
  - `facts.readings` is read without `Object.hasOwn`, so a polluted `Object.prototype.readings` is honoured.
  - `DEFAULT_READINGS`, `READING_OPTIONS` and `VERDICTS` are exported unfrozen. A mutated default bypasses `parseReadings` validation, and any non-default string maps to the alternative reading.
  - `VERDICT_MAP` is a plain-object lookup.
  - Duplicate JSON keys resolve last-wins.
  - All refusals throw `RangeError`.
- **L2. Export and state consistency.**
  - "Load edge case" resets the switches without re-auditing. The table and the export's top-level `readings` then disagree with per-record `readings_used`.
  - `URL.revokeObjectURL` runs immediately after `click()`.
  - `SPECIALIST_REVIEW_READINGS[2].edgeFacts` aliases `PRESETS[1].facts`.
- **L3. Labelling.**
  - The HTML tags the hold-scope switch "Readings #3 & #4" and the boundary switch "#6 & #8". Reading 3 (precedence) and Reading 8 (clock origin) are not switchable.
  - README Reading 10 says the alternative "changes only the internal label". It also blocks transfer or redaction when `elapsed_years < retention_years` and `years_since_closure >= 30`.
  - A link targets the `feat/eu-record-disposition` branch.
- **L4. Parser.** CSV handling is a bare `split(',')`: no quoted fields, no `;` delimiter. It fails closed. There is no file-size cap.
- **L5. Provenance.**
  - Every date stamp is `2026-12-11`, while the captured EIB page footer reads "© European Investment Bank 2025".
  - The "EIB Historical Archives Policy" source is the web Q&A page, not the policy document.
  - Two README quotations are ellipsis-spliced (Art. 3 in Reading 2; Art. 4(1)(e) in Reading 10) while `not_quotations` is empty. Whether `check_quotations.py` accepts splices and straight-versus-curly apostrophes is unverified.
  - The ELI label "32015/496" is malformed.
- **L6. Test reference.** `reference_disposition` is a structural transliteration of the model, so it shares common-mode risk.

## Open Judgment Calls

1. **`declassification_cleared` merges three gates** (Reg. 354/83 Art. 2(1) privacy, Art. 2(1)/(3) commercial interests, Art. 3 classification), and personal data takes priority. A still-classified personal-data archive gets `ARCHIVE_REDACT_BEFORE_HAEU`, though redaction does not lift classification. The Option A/B switch only addresses the non-personal branch. Not fairly handled; it needs separate inputs or a distinct verdict.
2. **Hold semantics.** One flag covers Art. 20 (data-subject-initiated; Art. 20(2) still permits processing "for reasons of important public interest") and Art. 25 (a controller-side restriction of rights, not a preservation order). One verdict covers both "no erasure" and "no release". The switch tests scope only. Precedence over open cases and archives is hard-wired, although the HTML implies it is switchable.
3. **Proactive erasure (Reading 5)** has no switch, yet the audit labels divergence a "BREACH". Under the Recital (20) periodic-review reading that label is wrong.
4. **`boundary_comparison` couples two thresholds.** An institution could reasonably read "30 years passed" as ≥ 30 while its retention schedule is inclusive. The single switch cannot express that.
5. **Two unlinked clocks.** `elapsed_years` and `years_since_closure` may be the same quantity or not (file closure versus document creation, Reg. 354/83 Art. 1(1) versus EIB statement s. 9). This is disclosed, but inconsistent inputs are accepted silently.
6. **Whether Reg. 354/83 binds the EIB.** Art. 1(1) covers institutions and bodies "set up by the legislator". Recital (5) of Reg. 2015/496 records the EIB depositing under a separate Convention. The EIB page says it "is now required". The README presents this as statutory without flagging it.
7. **Art. 7 as the basis for `DISPOSE_STANDARD`.** Art. 7 describes initial sorting on transfer to historical archives within 15 years. It is not disposal authority at schedule expiry.
8. **Unconditional archive non-destruction** against Art. 19(3)(d) ("in so far as … likely to render impossible or seriously impair") and the mandatory de-identification limb of Art. 13.
9. **`ARCHIVE_TRANSFER_HAEU` equates deposit with public opening.** Art. 8(1) deposits documents the institution "has opened to the public", so the ordering is arguable.
10. **Zero-year retention** under `after_threshold_year` retains through year 0. This is consistent but undocumented.

## Verified Strengths

- **Model fidelity:** all 26 `examples.json` verdicts reproduce by hand-trace of `MODEL.bend`; `reference_disposition` agrees with the model's structure for all 16 `Readings` values.
- **Default-reading completeness:** the default laws jointly fix `M.disposition` pointwise (held; open; archival <30 / ≥30 cleared / un-cleared personal / un-cleared non-personal; non-archival `<` / `>=`), using literal `30n` and predicates defined in `LAWS.bend`.
- **Law hygiene:** no hypothesis-bearing law has an unsatisfiable hypothesis; the claim count is 39; the nine `all_readings_*` laws quantify over an arbitrary `Readings` value.
- **Mutants:** all 17 search strings occur exactly once in `MODEL.bend`; each named law is falsified by its mutant; each mutant changes at least one example.
- **Counts:** 256×6×4 = 6,144 and 16×256×3×3 = 36,864; `LARGEST_YEARS` = 2^48−1 = `rule.json` maximum 281474976710655; verdict and reading enums match across `rule.json`, `run_model.mjs` and `MODEL.bend`.
- **Wrapper validation (`run_model.mjs`):**
  - booleans by `typeof`;
  - years by `Number.isSafeInteger`, non-negative, bounded;
  - unknown and missing keys refused, including a JSON `__proto__` key;
  - `readings` values checked by strict enum membership;
  - non-plain objects refused.
- **DOM safety:** no `innerHTML`, `insertAdjacentHTML`, `document.write` or `eval`; all user-derived strings reach the DOM via `textContent`; class names come from constants; selectors are built only from constant field names; export uses `JSON.stringify`.
- **CSP and storage:** no inline handlers or style attributes in the HTML; no storage APIs; uploads are read with `File.text()` only.
- **Citations:** the README's article-numbering note and Art. 66 caps match the Regulation text; the spot-checked quotations (Art. 2(1), 4(1)(e), 13, 19(1)(a), 19(3), 20(1)(c)/(2)/(4), 66(1)–(3), 99; Reg. 354/83 Arts. 1(1), 1(2)(b), 1(3), 3, 7, 8(1)/(4)/(11)/(12); EIB statement s. 2, s. 9) match the supplied sources modulo whitespace and apostrophe style.
- **Review status:** `rule.json` records `reviewed_by: null`; the README and HTML state that no specialist review has occurred.
