## Executive Summary

**Audit disposition: Potentially useful as an exploratory instrument-scope diagnostic; not ready for reliance as a whole-book regulatory reconciliation control.**

The principal risks are outside the formally proved kernel: inconsistent fact construction, misleading aggregation, incomplete reconciliation, unqualified counterfactual projections, and discrepancies between calculated outcomes and their presentation.

I identified **24 calculation, parity and compliance findings**, including **two critical and eleven high-severity findings**, plus eight performance, UX and accessibility findings.

| Priority | Principal issue | Consequence |
|---|---|---|
| CRITICAL | Offline CSV ingestion silently accepts missing venue enrichment | Potential false `not_required` results |
| CRITICAL | Browser diagnostic exports can combine stale results with different input provenance | Misleading audit evidence |
| HIGH | Legacy TOTV results reused for MAR 14 | Unsupported projected reporting classifications |
| HIGH | Panel 2 relief attribution inferred from venue flags | Incorrect EU-only versus UK EMIR relief populations |
| HIGH | Panel 3 transition categories inferred from insufficient evidence | Incorrect product and jurisdiction impact figures |
| HIGH | Indeterminate verdicts displayed as relieved/optional | Unresolved obligations presented as reporting savings |
| HIGH | Pipeline event and FX-gate presentation defects | Contradictory regulatory explanations |
| HIGH | Reading 7 reverses the relevant operator/establishment relationship | Users can select the wrong legal interpretation |

**Method and limitations.** This is a static, source-level audit of the supplied files. The reproduction cases below are derived from the actual control flow; I have not executed the compiled kernel, test suites, generated website, offline ZIP, or external FCA datasets. I have not independently authenticated the cited regulatory publications or the claimed formal proofs. Compliance findings therefore distinguish inconsistencies with the supplied legal baseline from questions requiring independent legal review.

I have scoped the security portion to defensive engineering controls and existing test coverage, rather than vulnerability discovery or exploit testing.

**File references used below:**

| Alias | Exact path |
|---|---|
| `K` | `proved-rules/rules/uk_transaction_reporting_scope/MODEL.bend` |
| `R` | `proved-rules/rules/uk_transaction_reporting_scope/run_model.mjs` |
| `L` | `proved-rules/rules/uk_transaction_reporting_scope/README.md` |
| `B` | `proved-rules/studies/mifir_blotter/blotter.mjs` |
| `C` | `proved-rules/studies/mifir_blotter/run.mjs` |
| `D` | `proved-rules/studies/mifir_blotter/README.md` |
| `W` | `the-rules-site/src/calculators/uk-transaction-reporting-scope/blotter-engine.mjs` |
| `U` | `the-rules-site/src/calculators/uk-transaction-reporting-scope/uk-transaction-reporting-scope.js` |
| `H` | `the-rules-site/src/pages/uk-transaction-reporting-scope.html` |
| `P` | `the-rules-site/src/calculators/uk-transaction-reporting-pipeline/pipeline-engine.mjs` |
| `J` | `the-rules-site/src/calculators/uk-transaction-reporting-pipeline/pipeline.js` |
| `T` | `the-rules-site/src/pages/uk-transaction-reporting-pipeline.html` |

For brevity, CSV reproduction cases use field overrides on the first valid row of `W::formatTemplateCsv()`, with unspecified venue columns set to `none`, unless otherwise stated.

## Defects & Parity/Compliance Findings

### CRITICAL

**P2-1 — Offline CSV normalization silently converts missing venue evidence into negative facts**

**Files:** `B::parseBlotterCsv`, `B::validateAndNormalizeRow`, `B::parseVenueSet`, `B::parseConstituents`; compare `W::CORE_VENUE_COLUMNS`, `W::runBrowserBlotterAudit`.

The offline required-header list includes `direct_venues` but omits immediate, ultimate, TOTV and constituent venue columns. Its parser then does:

```js
const immediate_venues = parseVenueSet(rawObj.immediate_venues ?? '', ...);
```

```js
if (!s || s === 'none') return emptyVenues();
```

**Reproduction:**

```text
asset_class=cfd
direct_venues=none
underlying_kind=single_chain
immediate_venues=<column omitted>
reporting_outcome=not_submitted
```

- **Current:** Offline processing constructs an immediate underlying with four false venue flags. With no other qualifying limb, the kernel returns `not_required`. The browser rejects the missing header. Explicit `unknown` venue inputs are held by the browser but generally rejected by the CLI.
- **Expected:** Missing required evidence must never become a confirmed negative venue relationship.
- **Fix:** Share the browser's strict schema and tri-state enrichment gate with the CLI. Distinguish `none`, `unknown`, blank and absent. Add `enrichment_incomplete` to offline reconciliation and exclude held rows from kernel evaluation.

This is especially serious because `D` and `H` direct users towards the offline runner for larger production books.

---

**P2-2 — Browser exports can combine an old report with a new blotter's filename, hash and readings**

**Files:** `U::renderBlotterReport`, `U::handleCsvFile`, `U::buildCurrentDiagnosticBundle`.

The upload handler changes the input state before validating the active projection date:

```js
activeRows = parseBlotterCsv(text);
lastCsvBytes = csvBytes;
inputMeta = { kind: 'csv', ... };
renderBlotterReport();
```

But `renderBlotterReport()` returns early on an invalid date without clearing `lastReport`:

```js
if (asOfErr) {
  ...
  return;
}
```

**Reproduction:**

1. Load the default 10,000-row synthetic report.
2. Enter `2026-02-30` as the Panel 2 date.
3. Upload the valid six-row template.
4. Download the HTML report or Markdown summary.

- **Current:** The report can retain the synthetic results while the manifest identifies and hashes the six-row CSV. Reading toggles during the invalid-date state create another provenance mismatch.
- **Expected:** Every exported result, setting and input hash must belong to exactly one successful evaluation.
- **Fix:** Introduce an immutable `completedRun` object containing the report, source bytes, metadata, readings, flexibility and as-of date. Commit it atomically after successful evaluation. Disable all result exports whenever the displayed run is invalid or outdated.

Also snapshot the completed run before the first `await` in `buildCurrentDiagnosticBundle()`.

### HIGH

**P2-3 — MAR 14 projection reuses legacy ESMA TOTV classification as substantive evidence**

**Files:** `B::rowToFacts`, `B::buildEvaluationRequests`, `W::rowToFacts`, `W::runBrowserBlotterAudit`; `L::What is left out`.

Both engines pass:

```js
totv_match: row.totv_match_venues
```

for every date, regardless of `totv_test_basis`.

**Reproduction:**

```text
asset_class=swap
direct_venues=none
totv_match_venues=uk
totv_test_basis=esma_2017
underlying_kind=single_chain
immediate_venues=eu
```

- **Current:** The MAR 14 projection is `required / limb_a_otc_totv_match` based on the legacy match. A separate warning is emitted, but the verdict remains fully counted.
- **Expected:** A historical ESMA assessment is not affirmative evidence of a completed MAR 14.5.4G assessment. `L` explicitly distinguishes these tests.
- **Fix:** Introduce date-specific TOTV assessments and a `mar14_totv_retest_pending` projection state. Until retested, either hold the affected projection or calculate clearly labelled match/no-match scenarios. Preserve independent qualifying limbs.

The reverse issue also exists when a MAR 14-only assessment is projected onto pre-2028 executions.

---

**P2-4 — Panel 2 incorrectly attributes supervisory relief using venue heuristics instead of the kernel's FX-gate result**

**Files:** `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`; compare `K::pick_flex_in_scope`.

Current classification:

```js
if (row.is_fx_derivative &&
    a2Strict.status === 'required' &&
    hasAnyVenue(row.direct_venues) &&
    !row.direct_venues.eu_trading_venue) {
  panel2.relieved_fx += 1;
} else if (row.is_fx_derivative && row.direct_venues.uk_trading_venue) {
  panel2.relieved_fx += 1;
} else {
  panel2.relieved_eu_only += 1;
}
```

**Reproduction:**

```text
direct_venues=none
totv_match_venues=uk
totv_test_basis=esma_2017
is_fx_derivative=true
is_crypto_derivative=false
firm_type=uk_mifid_emir
uk_emir_reported_same_txn=true
```

- **Current:** The kernel grants FX relief with `uk_emir_fx_gate_triggered=true`, but Panel 2 increments `relieved_eu_only`.
- **Expected:** `relieved_fx=1`, `relieved_eu_only=0`.
- **Fix:** Within the relief-status branch, use the existing kernel output:

```js
if (a2.uk_emir_fx_gate_triggered) {
  panel2.relieved_fx++;
} else {
  panel2.relieved_eu_only++;
}
```

This also correctly handles EU-only relief pre-empting an FX gate. The non-FX-gate bucket should be renamed if Reading 3 extends it to Gibraltar.

---

**P2-5 — Panel 3 jurisdictional dropout categories are fabricated from absence of direct venues**

**Files:** `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`.

The dropout classifier contains:

```js
} else if (!hasAnyVenue(row.direct_venues)) {
  panel3.dropping_out_otc_on_eu += 1;
} else {
  panel3.dropping_out_eu_only += 1;
}
```

**Reproduction:**

| Direct | Actual qualifying evidence | Current dropout category |
|---|---|---|
| `none` | Immediate underlying `gibraltar` | OTC on EU |
| `none` | Admission request `eu` | OTC on EU |
| `none` | TOTV match `gibraltar` | OTC on EU |
| `eu;gibraltar` | Direct mixed jurisdiction | Direct EU-only |

- **Current:** Correct aggregate dropout counts can conceal materially wrong explanatory subcounts.
- **Expected:** Classification by actual qualifying limb and territorial evidence, with mixed/other categories where necessary.
- **Fix:** Derive the evidence set from the qualifying basis and normalized facts. Record direct, request, TOTV, immediate, index, basket and fractional-reference routes independently. Do not equate an absent direct venue with an OTC EU underlying.

---

**P2-6 — Panel 3's EU-option/UK-share metrics do not establish an EU option or a UK share**

**Files:** `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`.

The shift predicate is merely:

```js
a2.status === 'required' &&
a2.basis === 'limb_a_direct_venue' &&
a3.status === 'required' &&
a3.basis === 'limb_b_immediate_underlying'
```

**Reproduction:**

```text
asset_class=convertible
direct_venues=gibraltar
underlying_kind=single_chain
immediate_venues=uk
```

- **Current:** Increments `eu_opt_uk_share_basis_shift`.
- **Expected:** A general direct-to-immediate-underlying basis shift, not a confirmed EU-listed equity option on a UK share.
- **Fix:** Rename the general metric and add a separately evidenced product-specific subset. Current CSV data does not contain an immediate-underlying asset-class field, so it cannot establish that the underlying is a share.

The related relief-to-required metric has an even broader predicate and does not establish the original direct basis or Reading 13 as the cause.

---

**P2-7 — HTML report presents indeterminate obligations as relieved or optional**

**File:** `W::runBrowserBlotterAudit::bucketStatus`, `W::formatSummaryHtml`.

```js
status.startsWith('optional') ||
status.startsWith('indeterminate')
```

Both enter `relieved_or_optional`, rendered as a green reporting-outcome segment.

**Reproduction:**

```text
asset_class=fractional
is_article_89_fractional_right=true
direct_venues=none
fractional_ref_venues=uk
```

- **Current:** The pre-2028 kernel verdict is `indeterminate_pre2028_fractional`, but the executive chart places it in “Relieved / optional”.
- **Expected:** Unresolved legal treatment requires review; it is not permission to stop reporting.
- **Fix:** Separate `relieved`, `optional`, `indeterminate`, `not_required`, `required`, and excluded/held populations. Update report captions and reconciliation tests.

The same misrepresentation affects `indeterminate_must_confirm`.

---

**P2-8 — Reading 7 describes the opposite operator/establishment relationship**

**Files:** `W::PANEL_4_READINGS`, `W::SYNTHETIC_COHORT_RATES`, `B::PANEL_4_READINGS`; compare `L::Reading 7`.

Browser question:

> Before April 2028, do overseas MTFs/OTFs run by UK firms count as UK venues?

The supplied Glossary baseline specifies:

> an MTF or OTF operated by an overseas firm from an establishment in the UK.

**Reproduction:** Load `uk-overseas-mtf-2027` and inspect Reading 7.

- **Current:** Users are asked about a UK firm operating overseas.
- **Expected:** An overseas firm operating from a UK establishment.
- **Fix:** Replace the question, labels, venue checkbox descriptions and synthetic cohort documentation across both repositories. Prefer the machine name `overseas_operator_uk_establishment_mtf_otf` in a future versioned schema.

This is a material legal-meaning inversion, not merely awkward terminology.

---

**P2-9 — Pipeline displays successful FX relief as blocked**

**Files:** `J::renderKernelColumn`, `P::evaluateTrace`; compare `K::pick_flex_in_scope`.

```js
verdict.uk_emir_fx_gate_triggered
  ? 'Yes — relief blocked'
  : 'No'
```

**Reproduction:**

```js
evaluateTrace('fx_emir_gate', {
  fixtureId: 'uk_mifid_emir',
  readings: { fx_relief_requires_same_txn_emir: false },
});
```

- **Current:** Kernel status is `relief_under_supervisory_flexibility`, gate flag is `true`, but Stage 3 displays “Yes — relief blocked”.
- **Expected:** “Triggered — passed”.
- **Fix:**

```js
const gate = !verdict.uk_emir_fx_gate_triggered
  ? 'Not reached'
  : verdict.status === 'relief_under_supervisory_flexibility'
    ? 'Triggered — passed'
    : 'Triggered — blocked';
```

The gate flag indicates evaluation, not failure.

---

**P2-10 — Pipeline turns every explicitly excluded event into an SFT exclusion**

**Files:** `P::evaluateTrace`, `P::reconcileStage4`, `J::renderStage3`.

```js
const preKernelDecision = eventExcluded
  ? (s2.preKernelDecision || 'excluded_sft_pre_kernel')
  : null;
```

**Reproduction:**

```js
evaluateTrace('mw65_chain', {
  triStateOverrides: {
    'event_classification.event_in_scope': false,
  },
});
```

- **Current:** An OTC CFD is described as excluded under the SFT provisions of RTS 22 Art. 2(5)(a), although no SFT classification exists for that trace.
- **Expected:** Generic event exclusion unless a specific, evidenced exclusion reason is supplied.
- **Fix:** Introduce `excluded_event_pre_kernel` with a structured exclusion reason, citation and applicability date. Reserve `excluded_sft_pre_kernel` for a positively established SFT exclusion.

The existing pipeline test explicitly asserts the incorrect fallback, making this a regression-test defect as well.

---

**P2-11 — Whole-book audit overstates reconciliation results as established regulatory failures**

**Files:** `H` hero and Panels 1–3; `U::renderBlotterReport`; `B::formatSummaryMd`; compare `P::STAGE_4_STATUS_MAP` and `L::What is left out`.

**Reproduction:**

```text
event_in_scope=true
direct_venues=uk
reporting_outcome=not_submitted
```

Assume a separate transmission arrangement or firm exemption has not been resolved upstream.

- **Current:** The website reports a trade that “should have been reported but was missed”.
- **Expected:** A **candidate missed report**, conditional on executing-entity scope, event classification, transmission, delegation, venue reporting arrangements and report matching.
- **Fix:** Adopt the pipeline's own candidate language throughout the blotter, Markdown and HTML reports. Require explicit confirmation of upstream checks before promoting candidates to confirmed exceptions.

`event_in_scope` alone does not establish the reporting firm's responsibility.

---

**P2-12 — Trade-date reconciliation flags omissions despite established same-date supervisory flexibility eligibility**

**Files:** `B::buildEvaluationRequests`, `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`, `U::renderBlotterReport`.

**Reproduction:**

```text
trade_timestamp_utc=2026-09-15T10:00:00Z
direct_venues=eu
upcoming_rca=DE
reporting_outcome=not_submitted
```

With default Panel 1 settings:

```text
a1.status     = required
a1Flex.status = relief_under_supervisory_flexibility
```

- **Current:** The row increments both `under_reporting_blind_spots` and `flex_window_ps26_15_eligible`. Its exception has no trade-date flexibility qualification.
- **Expected:** Preserve the statutory strict comparison, but distinguish a strict-scope discrepancy from an unrelieved candidate omission.
- **Fix:** Publish independent counters for strict discrepancies, contemporaneous relief eligibility, policy-adjusted discrepancies and unresolved relief evidence. Export the trade-date flexible verdict alongside the strict verdict.

The same distinction is necessary for accepted confirmed-zero index reports during applicable over-reporting flexibility.

---

**P2-13 — Counterfactual projections carry historical product and reference-data facts beyond their validity periods**

**Files:** `P::TRACE_DEFINITIONS`, `P::evaluateTrace`, `B::buildEvaluationRequests`, `W::runBrowserBlotterAudit`.

The projection is implemented by changing the date:

```js
runModel({
  ...s2.normalizedFacts,
  trade_date: MAR14_COMMENCEMENT_DATE,
  flexibility: { ...DEFAULT_FLEXIBILITY },
});
```

**Reproduction:**

- Trace 1 immediate option termination: `2027-12-17`.
- Trace 2 FX option termination: `2026-12-18`.
- Both are projected onto `2028-04-03`.

- **Current:** The page describes the same trade as executed in 2028 without identifying expired fixture evidence. The blotter similarly reuses historical venue flags, FIRDS absence, EMIR evidence and event status.
- **Expected:** Separate a **constant-facts legal-rule replay** from an actual dated-data projection.
- **Fix:** Label the existing calculation explicitly as a constant-facts scenario. For dated projections, resolve product validity, admission, venue, constituent, event and FIRDS facts as of the projected date. Mark unavailable evidence as unresolved.

### MEDIUM

**P2-14 — RCA discrepancy detection misses qualifying nexus routes and accepts irrelevant immediate venues**

**Files:** `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`.

```js
if (row.upcoming_rca && hasAnyVenue(row.direct_venues)) {
  const hasUkNexus =
    row.direct_venues.uk_trading_venue ||
    row.direct_venues.uk_overseas_mtf_otf ||
    row.immediate_venues.uk_trading_venue ||
    row.immediate_venues.uk_overseas_mtf_otf;
```

**Reproduction:**

| Facts | Current result |
|---|---|
| `direct=none`, `totv=uk`, `RCA=DE` | No discrepancy |
| `direct=eu`, qualifying UK basket constituent, `RCA=DE` | No discrepancy |
| `direct=eu`, `underlying_kind=none`, stale `immediate=uk`, `RCA=DE` | False discrepancy |

- **Expected:** Apply the chosen informational nexus test consistently to applicable evidence only.
- **Fix:** Introduce an explicit `collectFactualUkNexus(row)` with separate direct, request, TOTV, relevant underlying, constituent and fractional-reference evidence. Maintain a distinction between factual nexus and legally qualifying nexus.

---

**P2-15 — Market Watch 65 classifications can misidentify the cause of a discrepancy**

**Files:** `B::isPre2028StrictQualifying`, `W::isPre2028StrictQualifying`, both Panel 1 reconciliation loops.

**Reproduction:**

```text
trade_timestamp_utc=2028-04-05T10:00:00Z
asset_class=fx_deriv
is_fx_derivative=true
direct_venues=uk
underlying_kind=single_chain
immediate_venues=none
ultimate_venues=uk
reporting_outcome=accepted
```

- **Current:** Kernel exclusion is `excluded_fx_derivative`, yet the row increments `mw65_inverse_traps`.
- **Expected:** The FX exclusion is not evidence of a deeper-underlying classification error.
- **Fix:** Require `a1.basis === 'out_of_scope'` and `a1.immediate_underlying_only_applied` for inverse classification. Respect active Reading 7 in ultimate-venue qualification.

Also distinguish positively established deeper chains from `ultimate_venues=none`, which currently cannot establish that a deeper instrument exists at all.

---

**P2-16 — Panel 4 counts changes in legal basis as changes in reporting obligation and omits execution-date sensitivity**

**Files:** `B::analyzeEvaluatedRows`, `W::runBrowserBlotterAudit`, `W::formatSummaryHtml`, `D::4-panel whole-book blotter audit`.

```js
const chAsOf = altAsOf.status !== a2.status ||
               altAsOf.basis !== a2.basis;
```

**Reproduction:**

```text
direct_venues=uk_overseas_mtf_otf
underlying_kind=single_chain
immediate_venues=uk
```

Toggle Reading 7.

- **Current:** `required / limb_b_immediate_underlying` becomes `required / limb_a_direct_venue`. The report counts this as a reporting-obligation change.
- **Expected:** One basis-only change, zero obligation changes.
- **Fix:** Separate `status_changed`, `basis_only_changed`, `gate_only_changed` and `required_boundary_changed`. Calculate these for execution date, Panel 2 and MAR 14 independently.

The current matrix evaluates only the latter two dates, despite documentation implying sensitivity counts across Panels 1–3.

---

**P2-17 — Offline CLI cannot reproduce selected browser readings**

**Files:** `C::parseArgs`, `C::runBlotterScan`, `B::buildEvaluationRequests`; compare `W::runBrowserBlotterAudit`.

Browser:

```js
const altVal = !effectiveReadings[r.key];
```

Offline:

```js
readings: { [r.key]: r.alt }
```

**Reproduction:** Select Readings 11, 12 and 13 simultaneously in the browser, then attempt to reproduce the run using the documented CLI.

- **Current:** No CLI option accepts the active readings. Its sensitivity baseline is always the default.
- **Expected:** Identical input, settings and model version must produce identical panel and exception results.
- **Fix:** Add `--readings-json`, separate Panel 1/2 flexibility configuration, full effective-settings propagation and symmetric one-switch sensitivity. Include these values and hashes in the offline manifest.

The existing `--flex-*` switches apply to Panel 1, not Panel 2; their names and documentation should make that explicit.

---

**P2-18 — Browser and CLI CSV contracts are incompatible beyond missing-data handling**

**Files:** `B::parseBlotterCsv`, `B::serializeBlotterCsv`, `B::validateAndNormalizeRow`, `W::parseBlotterCsv`, `W::validateAndNormalizeRow`.

| Input | Browser | Offline |
|---|---|---|
| Duplicate recognized header | Reject | Last value wins |
| Unrecognized header | Reject | Ignore |
| Invalid ISIN format | Reject | Accept |
| `reporting_outcome=pending` | Normalize | Reject |
| `reporting_outcome=no_report_found` | Normalize | Reject |
| Empty `constituent_venues` | Reject | Accept |
| `ultimate_venues=unknown` | Halt | Evaluate, omit deeper evidence |

**Reproduction:**

```js
serializeBlotterCsv(generateSyntheticBlotter(10, 2026))
```

The offline serializer emits `''` for an empty constituent list:

```js
if (!list || list.length === 0) return '';
```

The browser prohibits that blank field.

- **Expected:** A CSV exported by either implementation must be accepted by the other under the same schema version.
- **Fix:** Consolidate parsing, normalization, validation and serialization into one shared browser-compatible library. Emit canonical `none` for empty venue lists.

Both parsers also accept malformed quote placement rather than enforcing a strict CSV grammar.

---

**P2-19 — Single-trade checker cannot represent the complete kernel input domain**

**Files:** `U::applyFactsToForm`, `U::readFactsFromForm`, `H::mf-frac-section`; compare `K::limb_d_strict`.

```js
fractional_ref_admission_requested: emptyVenues()
```

and:

```js
underlying = {
  kind: 'single_chain',
  immediate: readVenueBoxes('imm'),
  deeper: []
};
```

**Reproduction:** MAR 14 Article 89 fractional right referencing an instrument with a UK admission request, but no traded/admitted venue.

- **Current:** The user cannot input the reference admission request. The checker can consequently show `not_required` where a direct kernel call produces `required / limb_d_fractional_right`.
- **Expected:** All substantive kernel inputs are available and round-trip through presets and form state.
- **Fix:** Add a `fref_req` venue group. Preserve or explicitly disclose omitted deeper-chain facts, particularly when reproducing presets and creating challenge-case records.

---

**P2-20 — Partial reading objects produce incorrect single-trade sensitivities**

**File:** `U::computeTradeSensitivity`.

```js
const toggledVal = !activeReadings[r.key];
```

**Reproduction:**

```js
computeTradeSensitivity(
  PRESETS.find(p => p.id === 'eu-opt-uk-share').facts,
  {},
);
```

- **Current:** The baseline wrapper supplies Reading 13's default `true`. The sensitivity calculation evaluates `!undefined`, also `true`, missing the meaningful alternative.
- **Expected:** The same flip as when passing the full `DEFAULT_READINGS`.
- **Fix:** Merge defaults, base-fact readings and explicit overrides once, then invert the resulting effective boolean.

---

**P2-21 — Pipeline tri-state validation is traversal-based, not schema-complete**

**Files:** `P::collectUnknownTriStates`, `P::applyTriStateOverrides`, `P::finalizeStage2`.

```js
if (typeof node !== 'object') return;
```

**Reproduction:**

```js
collectUnknownTriStates({
  underlying_presence: 'unknown'
});
```

This returns no unknowns.

A second case:

```js
evaluateTrace('mw65_chain', {
  triStateOverrides: {
    'direct.traded_or_admitted': false,
  },
});
```

can replace a required venue container with a Boolean tri-state leaf, leaving `unwrapVenues()` without its expected children.

- **Current:** Malformed structure can escape the completeness collector and lead to downstream transformation errors.
- **Expected:** Missing, malformed and non-Boolean required nodes should produce a controlled enrichment hold.
- **Fix:** Validate against a trace-specific required-path schema, including expected container shape, before constructing Boolean facts. Reject unsupported override paths instead of silently ignoring them.

---

**P2-22 — Kernel and documented readings diverge on combined fractional/OTC EU relief**

**Files:** `K::pick_flex_branch`, `K::is_direct_or_totv_basis`; compare `L::Readings 9 and 12`.

The extension predicate is:

```text
eu_otc AND NOT(index_basis AND index_unconfirmed)
```

It does not positively restrict the extended relief route to limbs B and C.

**Reproduction:**

```text
trade_date=2027-01-15
flexibility.eu_only=true
pre_2028_fractional_in_scope=true
eu_relief_covers_otc_underlyings=true
is_article_89_fractional_right=true
fractional_ref_venues=eu
no direct or underlying venue
```

- **Current:** Limb D can receive EU-only flexibility through the OTC extension.
- **Expected:** Reading 12 describes an extension to limbs B/C, not explicitly D. Reading 9 leaves EU-only eligibility conditional.
- **Fix:** Obtain a specific legal determination on Article 89 reference-only instruments. Either restrict the extension predicate to B/C or document and prove the intended additional D treatment.

This is a legal-model interaction requiring review, not a definitive conclusion that the applicable law forbids the result.

---

**P2-23 — Report verification language exceeds what the checksum operation establishes**

**Files:** `H::FAQ`, `H::panel-milestones`, `U::verifyModuleBytesSha256`, `W::buildDiagnosticManifest`, `W::formatSummaryHtml`.

The FAQ claims checksum verification establishes that the compiled JavaScript:

> matches `MODEL.bend` and its imported `base/` lemmas byte for byte.

The code actually compares the downloaded JS digest against the expected digest recorded in a checksum file.

**Reproduction:** Follow the documented `shasum -a 256 -c ...` instructions.

- **Current:** The resulting checksum confirms artifact equality against the digest list. It does not establish correspondence between source semantics, compilation, formal proof and executing browser code.
- **Expected:** Separate artifact-integrity verification, reproducible compilation, formal proof checking and independent provenance.
- **Fix:** Correct the FAQ and report terminology. Record source revision, compiler versions, source digests, proof-check results and compiled artifact digest as distinct manifest entries.

The HTML report also omits the prominent verification-warning banner when no manifest is supplied, unlike Markdown.

### LOW

**P2-24 — Incorrect legal labels and contradictory worked-example descriptions**

**Files:** `U::PRESETS`, `J::BASIS_LABEL`, `J::renderKernelColumn`, `T::trace-summary`.

Concrete discrepancies:

1. `unconfirmed-index-eu` is labelled “MAR 14 — stays required” but uses `2027-01-15`. Replaying its facts on `2028-04-03` produces an indeterminate index outcome.
2. `J::BASIS_LABEL` attributes post-cutover limb B to UK MiFIR Article 26(2)(b), rather than the modeled replacement Glossary provision.
3. `J::BASIS_LABEL` contains nonexistent kernel bases such as `excluded_crypto_derivative`, inconsistent with crypto precedence.
4. `T` describes the synthetic UK MiFID EMIR fixture as “unconfirmed”, although the fixture specifies `confirmed_unreported`.
5. Trace 2 refers to a “non-UK branch”, whereas the fixture is a third-country firm's UK branch.
6. Trace 1's alternative is described as direct EU-venue trades only, omitting qualifying admission-request and TOTV routes.

**Fix:** Generate regime-aware labels from the actual kernel output enum and validate all fixture narratives against their normalized facts and calculated outcomes.

## Security, Performance & UX/A11y Findings

The following findings concern resource usage, data fidelity, accessibility and defensive engineering. The supplied security-related assertions are treated as existing controls, not as evidence of comprehensive security validation.

**P2-S1 — HIGH — Each row generates 22–23 full serialized fact-vector keys**

**Files:** `B::buildEvaluationRequests`, `W::runBrowserBlotterAudit`.

For an eligible row:

```text
P1                       1
P1 flexible comparison   0–1
P2                       1
P2 strict                1
P3                       1
Nine readings × 2       18
Total                   22–23
```

Each is constructed and passed through `JSON.stringify()`.

At 100,000 eligible rows, this means approximately **2.2–2.3 million serialization operations**, before counting batch serialization. The row specifications also retain long serialized keys.

**Fix:** Intern compact integer fact IDs, store scenario IDs rather than full serialized strings, and calculate only regime-relevant reading alternatives.

---

**P2-S2 — HIGH — Offline runner is not a bounded-memory whole-estate processor**

**Files:** `C::runBlotterScan`, `B::parseCsvRowsRaw`, `B::buildEvaluationRequests`.

The runner simultaneously manages:

- Complete input CSV text.
- Parsed cell arrays and normalized rows.
- Unique fact maps and per-row scenario references.
- A complete joined JSONL payload.
- Complete output JSONL text and split lines.
- Answer map, exception objects and rendered exports.

```js
const payload = keys.map(...).join('\n');
```

```js
readFileSync(outJsonl, 'utf8').split('\n')
```

**Reproduction:** Profile memory on 100,000 high-cardinality normalized rows rather than the low-cardinality synthetic cohorts.

**Fix:** Stream CSV records into bounded chunks, batch requests incrementally, use a bounded cache, update aggregate counters online and stream exception output. Benchmark peak RSS separately from kernel throughput.

---

**P2-S3 — MEDIUM — Browser audit blocks the main thread on every reading toggle**

**Files:** `U::renderBlotterReport`, `W::runBrowserBlotterAudit`.

Every switch reprocesses the entire book synchronously, rebuilds the sensitivity matrix and reconstructs all rendered rows.

**Reproduction:** Load the largest permitted CSV and repeatedly change Readings 11–13.

**Fix:** Move computation into a Web Worker, retain a versioned result cache, use cancellation/generation IDs, and announce progress. Avoid rebuilding unchanged DOM nodes.

---

**P2-S4 — MEDIUM — Reading switch loses keyboard focus after activation**

**File:** `U::renderBlotterReport`.

```js
container.replaceChildren();
```

A switch's click handler triggers this rebuild, removing the currently focused button.

**Reproduction:** Tab to a Reading 13 switch and activate it with Space.

**Current:** Focus restoration is not implemented.

**Fix:** Preserve the existing switch elements or restore focus using their `data-reading-key`. Associate the alternative-state explanation and changed counts with `aria-describedby`.

---

**P2-S5 — MEDIUM — Switch semantics differ between the two workspaces**

**Files:** `U::renderBlotterReport`, `J::buildControls`, `J::updateControls`.

Scope workspace:

```js
toggleBtn.setAttribute('aria-checked', String(isAlt));
```

Pipeline:

```js
checked: isChecked
```

**Reproduction:** Inspect Reading 11 or 13 at default settings. The scope workspace switch is off while the pipeline switch is on for the same Boolean interpretation.

**Fix:** Standardize both controls as either “use alternative interpretation” or the underlying positive Boolean proposition. Ensure state labels, accessible names and visual indicators express the same meaning.

---

**P2-S6 — MEDIUM — Heat-map cell contrast depends on a dark background; exported maximum-intensity cells have weak contrast**

**Files:** `the-rules-site/src/calculators/uk-transaction-reporting-scope/uk-transaction-reporting-scope.css`, `W::formatSummaryHtml`.

The browser heat map combines nearly white foregrounds with translucent backgrounds without a dedicated light-background variant.

The report includes:

```css
.hm-good-4 { background: #22c55e; color: #ffffff; }
.hm-warn-4 { background: #f59e0b; color: #ffffff; }
```

These produce approximately 2.3:1 and 2.1:1 contrast respectively, below the 4.5:1 normal-text criterion.

**Fix:** Use darker foregrounds on high-intensity green and amber cells. Supply explicit light/dark palettes and test printed and browser-rendered contrast.

---

**P2-S7 — LOW — Pipeline mobile instrument-chain nodes retain an excessive vertical flex basis**

**File:** `the-rules-site/src/calculators/uk-transaction-reporting-pipeline/pipeline.css`.

```css
.pl-chain-node { flex: 1 1 11rem; }

@media (max-width: 42rem) {
  .pl-chain { flex-direction: column; }
}
```

**Reproduction:** Open Trace 1 at a 375px viewport.

The `11rem` flex basis applies to the vertical main axis once the container becomes a column, potentially creating unnecessarily tall cards.

**Fix:**

```css
@media (max-width: 42rem) {
  .pl-chain-node { flex: 0 0 auto; }
}
```

Also validate the long status identifiers in `.pl-state-table`, which currently prohibit wrapping.

---

**P2-S8 — LOW — Date input accessibility and stale form verdicts**

**Files:** `H::mf-as-of`, `H::mf-form`, `U::evaluatePlayground`.

The date controls request numeric keyboards but require hyphenated text. In the playground validation catch, the prior verdict remains visible:

```js
catch (err) {
  errBox.hidden = false;
  ...
}
```

**Reproduction:** Load a required preset and replace its date with `2027-02-29`.

**Current:** An error appears alongside the previous valid verdict.

**Fix:** Use an accessible date-entry control or automatic separator insertion. On validation failure, clear or visibly invalidate the previous verdict, sensitivity list and challenge action. Set `aria-invalid` on the affected input.

## Optimisations & Improvements

**P2-O1 — P0 — Establish one shared, versioned blotter engine.**

Extract the following into a repository-owned browser-compatible module:

```text
CSV schema and parsing
Normalization and tri-state enrichment
rowToFacts
Scenario construction
Counter aggregation
Reading definitions
Exception codes
Canonical serialization
```

Keep Node workers, browser workers, file operations and presentation as separate adapters. Publish the same engine artifact in the offline packet and website.

---

**P2-O2 — P0 — Introduce explicit per-row decision records.**

Currently exception records omit the Panel 2 basis, strict comparison, gate disposition and underlying evidence.

Recommended minimum record:

```js
{
  trade_id,
  source_row,
  enrichment_status,
  unknown_fields,
  event_decision,
  execution_strict,
  execution_flexible,
  projection_as_of,
  projection_mar14,
  projection_evidence_status,
  relief_route,
  reconciliation_status,
  exception_codes,
  active_readings
}
```

Generate summary metrics from these records rather than reverse-engineering the legal route from asset or venue heuristics.

---

**P2-O3 — P0 — Add explicit projection-evidence quality.**

Introduce separate states for:

- Constant-facts rule replay.
- Dated reference-data replay.
- Legacy TOTV retest required.
- Instrument expired.
- Projected venue unknown.
- FIRDS T+7 pending.
- Event treatment unresolved.

Never silently combine these into a single production-ready “2028 reportable” total.

---

**P2-O4 — P1 — Eliminate redundant sensitivity evaluations.**

`K::resolve_in_scope` establishes regime-specific switch relevance.

| Regime | Potentially applicable switchable readings |
|---|---|
| Strict pre-2028 | 7, 9 |
| Supervisory flexibility | 3, 7, 9, 11, 12, 13 |
| MAR 14 | 5, 6, 10 |

For a standard in-window Panel 2 and MAR 14 Panel 3 comparison, only nine of the current eighteen alternative evaluations are generally regime-relevant.

Skip inapplicable runs and assign their result to the baseline. Add equivalence tests before deploying this optimization.

---

**P2-O5 — P1 — Make all aggregate populations reconcile explicitly.**

Require invariants such as:

```text
total_rows
  = excluded_events
  + enrichment_incomplete
  + evaluated_rows

relieved_total
  = relieved_eu_route
  + relieved_fx_route

dropping_out_total
  = all mutually exclusive dropout categories

evaluated_rows
  = required + relieved + optional
  + indeterminate + not_required
```

Present percentages against stated denominators. Currently browser UI sensitivity percentages use `in_scope_events`, while HTML sensitivity percentages use `total_rows`.

---

**P2-O6 — P1 — Create evidence-backed exception and reading-difference exports.**

The current exception register does not include trade-level Reading 11–13 changes, crypto red flags by themselves, or every indeterminate outcome.

Produce separate files:

```text
exceptions.csv
reading-differences.csv
enrichment-holds.csv
projection-retests.csv
manifest.json
```

Each should carry the immutable run identifier and sufficient provenance to reproduce its classification.

---

**P2-O7 — P1 — Make CLI argument validation deterministic.**

**File:** `C::parseArgs`.

Current logic accepts both `--synthetic` and `--csv`, silently prioritizing the synthetic path. `Number.parseInt()` also accepts trailing nonnumeric characters.

Require:

- Exactly one input source.
- Strict integer syntax.
- Calendar-valid projection dates, even on all-excluded books.
- Explicit run configuration in the output manifest.
- Batch-result IDs checked for uniqueness, range and completeness.

---

**P2-O8 — P2 — Align regulatory disclosures across all outputs.**

Generate shared disclosure text covering:

- Instrument scope versus firm reporting responsibility.
- Model assumptions versus established law.
- HM Treasury commencement dependency.
- TRUP review milestone.
- Historical non-correction treatment.
- Legacy TOTV evidence.
- Synthetic versus external reference-data observations.
- Candidate versus confirmed reconciliation exceptions.

The browser HTML, Markdown, offline summary and pipeline currently provide materially different levels of qualification.

## Test Coverage Gaps

### 1. `proved-rules/tests/mifir_blotter.test.mjs`

The existing tests cover representative synthetic cases, but not the principal cross-repository failure modes.

| Missing test | Required assertion |
|---|---|
| Missing immediate venue header | Reject or hold; never silently evaluate as negative |
| Explicit unknown direct/EMIR evidence | Held without calling kernel |
| Unknown ultimate venue | Agreed parity policy |
| CLI/browser serialization round-trip | Identical normalized facts and enrichment status |
| Duplicate/unrecognized headers | Consistent refusal |
| FX relief through TOTV | `relieved_fx=1`, EU count zero |
| Gibraltar OTC underlying | No EU-underlying misclassification |
| Legacy ESMA match after cutover | Retest state, not unqualified matching evidence |
| All-excluded book with invalid as-of date | Reject date independently of kernel calls |
| Multiple simultaneous reading overrides | Reproduce browser results |
| `--csv` combined with `--synthetic` | Reject conflicting input modes |
| High-cardinality workload | Bounded memory and complete result accounting |

The existing test fixture defaults `constituent_venues` to blank and `ultimate_venues` to `unknown`, concealing incompatibility with browser processing.

### 2. `the-rules-site/tests/uk-transaction-reporting-scope.test.mjs`

**Major portability defect:**

```js
readFileSync(
  '/Users/james/Documents/uk-law-proofs/rules/uk_transaction_reporting_scope/uk_transaction_reporting_scope.mjs'
);
```

Replace the developer-specific path with a configured repository root or a reproducibly pinned distribution artifact.

Additional required tests:

- Invalid as-of date followed by successful upload and attempted export.
- Reading changes during asynchronous manifest generation.
- Immutable input hash/report association.
- Actual workspace DOM interaction and keyboard focus preservation.
- Partial-reading sensitivity objects.
- Fractional-reference admission requests.
- Basis-only versus obligation changes.
- Gate-only sensitivity changes.
- Mixed-jurisdiction dropout classifications.
- Invoking Reading 7 with overseas immediate or constituent venues.
- Incomplete and indeterminate populations rendered separately from relief.
- Identical percentage denominators across UI, Markdown and HTML.
- No-manifest and failed-verification presentation.
- Offline ZIP and browser processing the **same nontrivial fixture book**, comparing every common metric and exception code.

The current ZIP test establishes extraction and execution of the six-row template, not semantic parity between the packet and browser.

The source-level page tests also do not establish that the initial hero figures are regenerated from the complete 10,000-row calculation. Add an explicit seeded golden-result comparison.

### 3. `the-rules-site/tests/uk-transaction-reporting-pipeline.test.mjs`

Add the following regressions:

| Test | Required result |
|---|---|
| Trace 2, UK MiFID fixture, Reading 11 false | DOM says gate passed, not blocked |
| Trace 1, generic event exclusion override | No fabricated SFT citation |
| Wrong-shaped venue container | Controlled enrichment hold |
| Missing required tri-state child | Controlled enrichment hold |
| `underlying_presence=false` with active underlying | Inconsistent facts refused |
| Expired fixture at projected date | Explicit validity warning |
| MAR 14 limb B | Replacement Glossary citation, not historic Article 26 |
| Unconfirmed index inside flexibility window | Regime-appropriate voluntary-reporting explanation |
| Trace change and browser history navigation | State and deep-link selection remain consistent |
| Real browser drawer toggle events | Missing-data simulation restores original drawer state |

The existing mock DOM does not reproduce all native `<details>` toggle behavior, focus behavior, responsive layout or accessibility-tree semantics. Supplement it with actual browser interaction tests.

### 4. Required cross-repository differential test

The most valuable new test is a shared input corpus evaluated against:

1. Direct `run_model.mjs`.
2. Browser blotter evaluation.
3. Offline single-core evaluation.
4. Offline multi-core evaluation.
5. The extracted release ZIP.

Use hand-authored edge cases in addition to seed 2026, covering every venue mask, all eight kernel statuses, every reading, selected multi-reading combinations and both date boundaries.

Compare normalized facts before comparing outputs. This distinguishes ingestion differences from actual model differences.

Run the comparison over these boundary dates:

```text
2026-08-02
2026-08-03
2028-04-02
2028-04-03
```

A green synthetic headline comparison alone is insufficient.

## Verified Strengths

The following are supported by direct inspection of the supplied source, rather than independent execution:

1. **Kernel regime precedence is explicit.** `K::pick_regime` selects MAR 14 before considering supervisory flexibility, and the modeled start dates match `L`.

2. **Immediate-underlying selection is implemented consistently inside the kernel.** `K::limb_b_strict` ignores deeper chain entries, matching the stated Market Watch 65 reading.

3. **MAR 14 multi-limb resolution is stronger than first-match evaluation.** `K::resolve_mar14_in_scope` checks all qualifying required bases before choosing voluntary or FIRDS-safe-harbour treatment.

4. **FX/crypto precedence is explicit.** `K::assess_in_regime` computes `fx AND NOT crypto`, avoiding automatic exclusion of cryptoasset derivatives.

5. **The kernel provides the information necessary for accurate FX relief attribution.** `K::pick_flex_in_scope` distinguishes EU-pre-empted relief, granted FX relief and blocked FX relief. The principal defect is downstream consumption.

6. **Browser enrichment holds are implemented before kernel invocation.** `W::runBrowserBlotterAudit` skips explicitly incomplete rows, and the pipeline tests use an injected evaluator to verify zero kernel calls for simulated missing evidence.

7. **Existing diagnostic-report defensive controls are deliberate.** `W` provides context-specific HTML, Markdown and CSV formatting helpers, and the supplied tests exercise their intended behavior. The report templates use text escaping for the displayed exception samples.

8. **The browser's synthetic generator preserves the offline generator's cohort thresholds and random-draw ordering by inspection.** The fourteen published target cohort proportions sum to 100%. This supports deterministic comparison, although the claimed realized counts still require execution.

9. **The pipeline separates commercial SFT exclusion from instrument-only counterfactual scope.** `P::evaluateTrace` and `J::renderStage3` also distinguish the unresolved projected Bank of England event treatment from the modeled instrument outcome.

10. **The FIRDS candidate-record caveat is correctly articulated.** The supplied regional counts reconcile arithmetically to 64,584, and the documentation explicitly distinguishes a GB-prefixed underlying ISIN from evidence of an active qualifying UK venue relationship. The underlying dataset itself remains independently unverified.

**Release recommendation:** Resolve P2-1 and P2-2 before encouraging use with real blotters. Resolve P2-3 through P2-13 before representing the charts or exported reports as dependable regulatory reconciliation working papers. Re-run differential tests against the actual release ZIP, not merely the repository sources, before making a cross-platform parity claim.
