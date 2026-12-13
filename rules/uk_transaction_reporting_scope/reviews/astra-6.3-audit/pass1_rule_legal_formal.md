## Executive Summary

**Verdict: do not treat the present rule as a legally validated instrument-scope decision engine.** The central problem is not the mechanical correctness of the Bend implementation. It is that several decisions depend on facts the input cannot represent, or interpretations that the formal claims effectively freeze without establishing their legal basis.

| Severity | Findings |
|---|---:|
| CRITICAL | 0 |
| HIGH | 4 |
| MEDIUM | 6 |
| LOW | 3 |
| Schema, refusal and verification gaps | 10 |
| Prioritised improvements | 7 |

The most consequential findings are:

- EU-only supervisory relief can be granted for an instrument that is **not yet tradeable anywhere**.
- An unresolved index can disappear behind an optional MAR 14 direct limb, potentially concealing a mandatory underlying-based obligation.
- The FIRDS representation cannot independently resolve all co-occurring underlying and referenced-instrument limbs.
- The admission-requested voluntary-reporting path does not establish that the instrument is actually pre-admission.
- Several purportedly comprehensive properties prove substantially narrower propositions than their names and README descriptions suggest.
- All six documented refusal cases are contaminated by an unexpected metadata property in the Python test suite.
- The 2,000 malformed differential cases comprise at most **92 distinct inputs**.

I found **no intrinsic disagreement between the Bend decision logic and the Python oracle on ordinary, normalised JSON inputs** by static inspection. That agreement does not establish legal correctness: both implementations reproduce the same disputed assumptions.

The supplied `LAWS.bend` contains **59 law declarations, comprising 37 quantified claims and 22 closed witnesses**. The published count is correct. The supplied mutation catalogue contains 27 entries.

This is a static audit of the supplied material. I have not executed Bend, Lean, Node, Python or the quotation checker, and do not claim fresh mechanical verification.

**Reproduction convention:** All rule-local paths below are relative to `proved-rules/rules/uk_transaction_reporting_scope/`. Unless otherwise stated, each facts JSON is a recursive overlay on `examples.json#/defaults`, replacing arrays wholesale. Thus omitted venue flags remain false, omitted instrument flags remain false, both EMIR inputs remain true, and omitted readings take the model defaults. This is a compact specification of complete, reproducible inputs, not a suggestion that the public API accepts partial facts.

## Defects & Legal/Logic Findings

### P1-1 — HIGH — An admission request alone incorrectly establishes eligibility for EU-only supervisory relief

**Files/symbols:** `MODEL.bend::is_direct_or_totv_basis`, `pick_flex_branch`; `oracle.py::_eu_only_relief_applies`; `README.md` Readings 6 and 12.

```json
{
  "trade_date": "2027-01-15",
  "flexibility": {"eu_only": true},
  "direct": {
    "admission_requested": {"eu_trading_venue": true}
  },
  "firds": {"instrument_absent_t7": true}
}
```

Assume a new issue for which admission has been requested on an EU venue, but which is not yet admitted or tradeable anywhere.

**Current:**

```json
{
  "regime": "uk_mifir_with_flexibility",
  "status": "relief_under_supervisory_flexibility",
  "basis": "limb_a_admission_requested",
  "immediate_underlying_only_applied": false,
  "uk_emir_fx_gate_triggered": false
}
```

**Required under the literal Table 1 reading:** `required`, same basis and flags, unless additional evidence establishes eligibility for supervisory relief.

UK MiFIR Article 26(2)(a) expressly distinguishes instruments:

> “admitted to trading or traded on a”

from instruments:

> “for which a request for admission to trading has been made;”

PS26/15 Chapter 6 Table 1, p. 49, limits the relevant assurance to:

> “financial instruments which are only tradeable on EU trading venues during the implementation period.”

A request is sufficient for the statutory limb but does not establish tradeability. The offered FIRDS identification method may also be unavailable for this instrument.

The implementation silently treats these distinct tests as equivalent:

```bend
case LimbAAdmissionRequested{}:
  True{}
```

**Fix:** Separate statutory limb eligibility from transition-relief eligibility. Exclude request-only instruments from the default EU relief path, or require a separately established EU-only eligibility fact. Add a switch if the broader reading is retained.

---

### P1-2 — HIGH — An unresolved index can be hidden behind an optional MAR 14 limb

**Files/symbols:** `MODEL.bend::assess_after_basis`, `resolve_mar14_in_scope`, `mar14_non_fx_pick`; `oracle.py::_evaluate_mar14`; `LAWS.bend::unconfirmed_index_invariants`.

```json
{
  "trade_date": "2028-05-02",
  "direct": {
    "admission_requested": {"uk_trading_venue": true}
  },
  "underlying": {
    "kind": "instrument_index",
    "constituents": [],
    "constituents_confirmed": false
  },
  "firds": {
    "instrument_absent_t7": true,
    "underlying_or_ref_absent_t7": false
  }
}
```

Consider a pre-admission index-linked warrant for which the underlying index composition has not been assessed.

**Current:**

```json
{
  "regime": "mar_14",
  "status": "optional_voluntary_reporting",
  "basis": "limb_a_admission_requested",
  "immediate_underlying_only_applied": false,
  "uk_emir_fx_gate_triggered": false
}
```

**Required for the model's own strongest-obligation semantics:** `indeterminate_confirm_or_voluntary_report`, or a separate unresolved-limb indicator preventing an unconditional optional conclusion.

Now replace `constituents` with:

```json
[
  {
    "uk_trading_venue": true,
    "uk_overseas_mtf_otf": false,
    "gibraltar_trading_venue": false,
    "eu_trading_venue": false
  }
]
```

The model returns `required / limb_c_index`, even with `constituents_confirmed=false`.

That demonstrates precisely why the original case is unresolved.

FCA 2026/52 Glossary limb (c):

> “at least one financial instrument traded on a qualifying trading venue.”

MAR 14.5.5G(3):

> “the transaction reporting firm has not confirmed that at least one of those instruments is traded on a qualifying trading venue.”

CP26/34 Appendix 2, Example 11:

> “Investment Firm X has not made an assessment to determine whether the underlying index contains at least one reportable financial instrument.”

**Code trace:** `out_of_scope_status` is the only MAR 14 path that processes an unconfirmed index without a known qualifying constituent. Any other matching limb bypasses it, regardless of whether that limb is mandatory or merely optional.

The defect also occurs with a direct UK venue match suppressed by FIRDS absence. Replace the request with `direct.traded_or_admitted.uk_trading_venue=true`; the current result becomes `optional_under_firds_safe_harbour`.

**Fix:** Resolve unknown potential obligations alongside known limbs. A known mandatory limb can dominate uncertainty; an optional limb cannot establish that no mandatory limb exists.

---

### P1-3 — HIGH — One shared FIRDS absence boolean cannot implement the advertised independent multi-limb resolution

**Files/symbols:** `MODEL.bend::FirdsAbsence`, `resolve_mar14_in_scope`; `oracle.py::_evaluate_mar14`; `rule.json#/input/properties/firds`; `README.md` Input table and Reading 5.

```json
{
  "trade_date": "2028-05-02",
  "underlying": {
    "kind": "single_chain",
    "immediate": {
      "uk_trading_venue": true,
      "uk_overseas_mtf_otf": false,
      "gibraltar_trading_venue": false,
      "eu_trading_venue": false
    }
  },
  "instrument_flags": {
    "is_article_89_fractional_right": true,
    "fractional_ref_venues": {"uk_trading_venue": true}
  },
  "firds": {
    "instrument_absent_t7": true,
    "underlying_or_ref_absent_t7": true
  }
}
```

Suppose the immediate underlying and Article 89 reference are distinct instruments. The immediate underlying is absent from FIRDS, but the referenced limb-(a) instrument is present.

**Current:** `optional_under_firds_safe_harbour / limb_b_immediate_underlying`.

Changing the shared flag to false gives `required / limb_b_immediate_underlying`.

**Required under Reading 5:** `required / limb_d_fractional_right`. Neither representable value produces that assessment.

MAR 14.5.3G:

> “Where an instrument or any underlying instrument is not present in the financial instrument reference data within 7 working days of the execution of a transaction, a transaction reporting firm may conclude that the instrument is not a reportable financial instrument.”

Glossary limb (d) separately refers to:

> “a financial instrument included in paragraph (a)”

The implementation applies the same `ref_abs` value to four separate predicates:

```bend
Bool.and(m_b, Bool.not(Bool.and(firds_safe, ref_abs))),
Bool.and(m_c_idx, Bool.not(Bool.and(firds_safe, ref_abs))),
Bool.and(m_c_bsk, Bool.not(Bool.and(firds_safe, ref_abs))),
Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))
```

This is an **input expressiveness and specification defect** even if such overlapping structures are unusual. The public schema allows them, and the rule advertises strongest-status resolution across all matching limbs.

**Fix:** Introduce independent absence facts for the immediate/index/basket reference and the Article 89 reference. Alternatively, expressly exclude combinations involving distinct references and refuse them rather than silently conflating them.

---

### P1-4 — HIGH — MAR 14 voluntary admission treatment lacks the pre-admission condition

**Files/symbols:** `MODEL.bend::resolve_mar14_in_scope`, `mar14_non_fx_pick`; `oracle.py::_evaluate_mar14`; `README.md` Reading 6.

```json
{
  "trade_date": "2028-05-02",
  "direct": {
    "traded_or_admitted": {"uk_trading_venue": true},
    "admission_requested": {"uk_trading_venue": true}
  },
  "firds": {"instrument_absent_t7": true}
}
```

The instrument has already been admitted. The admission request is also a true historical fact.

**Current:** `optional_voluntary_reporting / limb_a_admission_requested`.

**Required under the narrower pre-admission interpretation:** `optional_under_firds_safe_harbour / limb_a_direct_venue`.

MAR 14.5.5G(1) refers to:

> “Transactions in reportable financial instruments that have not yet been admitted to trading and included in the list of financial information reference data published by the FCA but for which a request for admission has been made.”

PS26/15 response after para. 5.29:

> “Allow firms to submit transaction reports for transactions executed in financial instruments before they are admitted to trading without first determining the reportability of the instrument.”

The voluntary predicate is presently only:

```bend
Bool.and(m_a_req, Bool.and(adm_opt, inst_abs))
```

It never tests whether admission has subsequently occurred.

There is a further discrepancy with `mar14_admission_requested_optional=false`: merely preserving a historical request can turn an otherwise FIRDS-relieved, admitted instrument into `required`.

The statutory wording admits some ambiguity about the conjunction of admission and inclusion. The defect is that the implementation cannot distinguish the relevant facts and does not disclose this additional reading.

**Fix:** Supply an outstanding-request or pre-admission predicate distinct from a historical request. Clarify how admission and FIRDS inclusion interact and test all combinations.

---

### P1-5 — MEDIUM — EU-only status is inferred from absence of four represented venue categories, not positively established

**Files/symbols:** `MODEL.bend::Venues`, `cont_qualifies`, `pick_flex_branch`; `oracle.py::_has_unrelieved_nexus_pre2028`; `README.md` Readings 3, 12 and 13.

```json
{
  "trade_date": "2027-01-15",
  "flexibility": {"eu_only": true},
  "direct": {
    "traded_or_admitted": {"eu_trading_venue": true}
  }
}
```

This same facts object represents both:

1. An instrument tradeable exclusively on an EU venue.
2. An instrument simultaneously tradeable on an EU venue and a US exchange, with no UK listing.

**Current:** `relief_under_supervisory_flexibility` for both.

**Required:** Either distinguish the cases under literal exclusivity or expressly document that EU-only means EU-only *among relevant reporting venues*, not worldwide exclusivity.

PS26/15 Table 1:

> “These instruments can be identified by their ‘Upcoming RCA’ value in FCA FIRDS. EU-only financial instruments have a non-GB value in this field.”

The non-GB operational identification route supports the model's interpretation, but the model neither receives the RCA fact nor distinguishes third-country listings.

This is not a demonstrated statutory violation. It is an undisclosed interpretive choice capable of changing relief eligibility.

**Fix:** Add an independently supplied `eu_only_relief_eligible` or RCA classification, or add an explicit geographical-exclusivity reading.

---

### P1-6 — MEDIUM — The per-limb FIRDS interpretation is more restrictive than the facial wording and lacks a corresponding alternative

**Files/symbols:** `MODEL.bend::resolve_mar14_in_scope`; `oracle.py::_evaluate_mar14`; `LAWS.bend::firds_t7_limb_b_unaffected_by_instrument_absent`; `README.md` Reading 5.

```json
{
  "trade_date": "2028-05-02",
  "underlying": {
    "kind": "single_chain",
    "immediate": {
      "uk_trading_venue": true,
      "uk_overseas_mtf_otf": false,
      "gibraltar_trading_venue": false,
      "eu_trading_venue": false
    }
  },
  "firds": {
    "instrument_absent_t7": true,
    "underlying_or_ref_absent_t7": false
  }
}
```

**Current:** `required / limb_b_immediate_underlying`.

**Alternative facial reading:** `optional_under_firds_safe_harbour / limb_b_immediate_underlying`.

MAR 14.5.3G says:

> “Where an instrument or any underlying instrument is not present”

PS26/15 response after para. 5.14, p. 39:

> “If the instrument (or its underlying) is not in FCA FIRDS by T+7, there would be no obligation to report.”

Neither passage expressly limits instrument absence to limb (a), as the code does.

There is a sound operational argument for the current reading: otherwise ordinary OTC instruments without their own FIRDS entries might be relieved despite qualifying underlyings. But that is a purposive interpretation, not the express text.

**Required correction:** Retain the current default if desired, but identify the competing instrument-wide reading and expose it separately. The existing safe-harbour switch only disables the entire mechanism; it cannot select between these interpretations.

The same issue arises with the README's interpretation of **all** qualifying constituents being absent versus the source's “any underlying instrument”.

---

### P1-7 — MEDIUM — EU-only relief pre-emption of the FX EMIR restriction is a hardcoded disputed reading

**Files/symbols:** `MODEL.bend::pick_flex_in_scope`; `oracle.py::_evaluate_pre2028`; `LAWS.bend::eu_relief_preempts_uk_branch_fx_gate`; `examples.json` EU-only FX branch example.

```json
{
  "trade_date": "2027-02-10",
  "flexibility": {"eu_only": true, "fx": true},
  "subject_to_uk_emir": false,
  "uk_emir_reported_same_txn": false,
  "direct": {
    "traded_or_admitted": {"eu_trading_venue": true}
  },
  "instrument_flags": {"is_fx_derivative": true}
}
```

**Current:** `relief_under_supervisory_flexibility`, FX gate false.

**Competing FX-specific reading:** `required`, FX gate true.

PS26/15 response after para. 3.13:

> “Firms which do not submit UK EMIR data, such as UK branches of third country firms, must continue to meet applicable requirements during the implementation period.”

Table 1 simultaneously grants assurances to EU-only financial instruments generally.

Neither provision explicitly specifies precedence in their intersection. The current choice is plausible, but the law and worked example hardcode an answer to an unresolved interpretive conflict, without a dedicated Reading.

**Fix:** Add an explicit precedence reading or switch. Do not describe the pre-emption rule as an unqualified FCA requirement.

---

### P1-8 — MEDIUM — Article 89 treatment does not represent all facts needed for its own referenced-instrument test

**Files/symbols:** `MODEL.bend::InstrumentFlags`, `limb_d_strict`, `limb_d_cont`; `oracle.py::_evaluate_mar14`; `README.md` Reading 9.

```json
{
  "trade_date": "2028-05-02",
  "instrument_flags": {
    "is_article_89_fractional_right": true
  }
}
```

Assume an Article 89 right referencing an OTC derivative that qualifies solely by a UK FIRDS TOTV match, with no literal venue trading or admission.

**Current:** `not_required / out_of_scope`.

**Required for internal consistency with the model's characterization of TOTV as limb (a):** `required / limb_d_fractional_right`, assuming the qualifying referenced instrument is non-excluded and present in FIRDS. Otherwise, this combination should be expressly unsupported.

FCA 2026/52 Glossary limb (d):

> “an instrument which constitutes a right or interest under article 89 of the Regulated Activities Order in a financial instrument included in paragraph (a)”

MAR 14.5.4G(2):

> “it should be considered to be a reportable financial instrument.”

The model recognizes TOTV as a limb-(a) route for the traded instrument but offers no `fractional_ref_totv_match` field. Nor can it separately establish whether the referenced instrument falls within the currency exclusion, despite Reading 9's reference to evaluation after FX exclusion.

Additionally, Article 89(1) uses:

> “any right to or interest in anything which is specified by any other provision of this Part”

It is not confined by that text to fractional equity rights.

**Fix:** Define the accepted Article 89 universe explicitly. Either supply a complete referenced-instrument eligibility fact, including any applicable exclusion, or document and refuse unsupported reference structures. Preserve Article 89(4)'s exclusion when defining the caller-supplied classification.

---

### P1-9 — MEDIUM — MAR 14 index election does not establish that the index comprises multiple instruments

**Files/symbols:** `MODEL.bend::Underlying`, `out_of_scope_status`; `oracle.py::_evaluate_mar14`; `run_model.mjs::toVenueList`; `rule.json#/input/properties/underlying`.

```json
{
  "trade_date": "2028-05-02",
  "readings": {"mar14_confirmed_zero_index_optional": true},
  "underlying": {
    "kind": "instrument_index",
    "constituents_confirmed": true,
    "constituents": [
      {
        "uk_trading_venue": false,
        "uk_overseas_mtf_otf": false,
        "gibraltar_trading_venue": false,
        "eu_trading_venue": true
      }
    ]
  }
}
```

Assume this is an actual single-component index, not a compressed list of venues.

**Current:** `optional_voluntary_reporting / out_of_scope`.

**Required under the made guidance's multiple-instrument condition:** `not_required / out_of_scope`, or refusal if single-component indices are outside the rule's intended domain.

MAR 14.5.5G(3) expressly says:

> “an index composed of multiple instruments”

CP26/34 para. 2.31 supports a broader confirmed-zero election, but does not expressly remove that condition.

The wrapper deduplicates venue masks. Consequently, after conversion, even an actual 100-component index could have the same representation as a single-component index.

**Fix:** Preserve cardinality or supply `index_composed_of_multiple_instruments`. Do not infer actual cardinality from an incomplete or deduplicated constituent list.

---

### P1-10 — MEDIUM — Reading 12 silently extends OTC EU relief to fractional rights

**Files/symbols:** `MODEL.bend::pick_flex_branch`; `oracle.py::_eu_only_relief_applies`; `differential.py::main`; `README.md` Reading 12.

```json
{
  "trade_date": "2027-01-15",
  "flexibility": {"eu_only": true},
  "readings": {
    "pre_2028_fractional_in_scope": true,
    "eu_relief_covers_otc_underlyings": true
  },
  "instrument_flags": {
    "is_article_89_fractional_right": true,
    "fractional_ref_venues": {"eu_trading_venue": true}
  }
}
```

**Current:** `relief_under_supervisory_flexibility / limb_d_fractional_right`.

**Required by the published description of Reading 12:** `required / limb_d_fractional_right`, unless the reading is expressly expanded.

The README describes the switch as extending relief to:

> `limb (b)/(c) instruments with EU/EEA-only qualifying venues`

The oracle explicitly includes:

```python
"limb_d_fractional_right",
```

The Bend predicate accepts any non-direct basis except the guarded unconfirmed index. The differential harness even targets fractional EU relief, demonstrating that this is deliberate behavior rather than an accidental dead branch.

PS26/15 Table 1 speaks of instruments:

> “only tradeable on EU trading venues”

It does not expressly extend that assurance to a distinct fractional right in such an instrument.

**Fix:** Either restrict the switch to its documented scope or disclose the extension, preferably with a distinct fractional-right switch and worked examples.

---

### P1-11 — LOW — The MAR 14 commencement caveat conflates commencement with statutory replacement

**Files/symbols:** `README.md` opening caveat, Sources 6 and Reading 4; `rule.json#/caution`.

```json
{
  "trade_date": "2028-04-03",
  "direct": {
    "traded_or_admitted": {"eu_trading_venue": true}
  }
}
```

**Current:** `mar_14 / not_required / out_of_scope`.

**Required:** The calculated result may remain unchanged under the stated replacement assumption, but the documentation should distinguish the made instrument's commencement from the assumed repeal of overlapping legislation.

FCA 2026/52, Commencement C, is unconditional on its face:

> “This instrument comes into force on 3 April 2028.”

PS26/15 response after para. 3.7 says the Treasury:

> “has confirmed they will repeal ahead of our new rules coming into effect on 3 April 2028.”

The latter is an expectation about another legislative measure, not an express condition in Commencement C.

**Fix:** Say that the model assumes timely statutory repeal so MAR 14 is the replacement scope regime on that date. If repeal does not occur as expected, the model is no longer reliable for determining the combined applicable obligations.

---

### P1-12 — LOW — FIRDS timing is described as a snapshot rather than a bounded historical search

**Files/symbols:** `rule.json#/input/properties/firds`; `README.md` Inputs and Readings 5–6; `run_model.mjs::decide`.

```json
{
  "trade_date": "2028-05-02",
  "direct": {
    "traded_or_admitted": {"uk_trading_venue": true}
  },
  "firds": {"instrument_absent_t7": true}
}
```

Suppose a record was available on T+2 but is missing from the dataset queried on T+7.

**Current if the caller follows a literal T+7 snapshot interpretation:** `optional_under_firds_safe_harbour`.

**Required for a historical-within-window interpretation:** Supply `instrument_absent_t7=false`, yielding `required`.

MAR 14.5.3G uses:

> “not present in the financial instrument reference data within 7 working days of the execution of a transaction”

PS26/15 response after para. 5.14 uses:

> “not in FCA FIRDS by T+7”

Neither formulation clearly supports treating a single end-of-window snapshot as a complete historical test.

**Fix:** Specify exactly what evidence establishes each absence flag, including late appearance, termination, corrections and an incomplete search window. Make clear that T+7 is not a general replacement for the MAR 14.5.1R following-working-day reporting deadline.

---

### P1-13 — LOW — Source provenance and outstanding-amendment descriptions are inconsistent

**Files/symbols:** `sources.json#/sources`; `README.md` Sources 1–3 and 5; `rule.json#/checked_on`.

**Reproduction:** No transaction facts required. Compare the dates in the supplied source headers and metadata.

| Source | Supplied extraction header | `sources.json` |
|---|---|---|
| `mifir-art26.html` | 2026-12-11 | 2026-12-12 |
| `mifir-art2.html` | 2026-12-11 | 2026-12-12 |
| `rao-art89.html` | 2026-12-11 | 2026-12-12 |
| `market-watch-70.html` | 2026-12-11 | 2026-12-12 |

**Current documentation:** “Read on 11 December 2026.”

**Required:** Reconcile the retrieval dates and specify whether the hashed HTML text is the 11 or 12 December version.

Separately, the supplied Article 26 outstanding-changes list identifies:

> “Art. 26(3) words omitted by 2023 c. 29 Sch. 2 para. 23”

The supplied F1 annotation records partial commencement of revocation. It does not reproduce the specific prospective whole-regulation outstanding-changes notice described in Sources 1 and 2.

**Fix:** Attribute the anticipated transaction-reporting repeal to PS26/15 Appendix 1 and the response after para. 3.7. Distinguish that from what the supplied legislation pages actually list.

The seven supplied primary texts otherwise support the substantive quotations I checked, subject to punctuation normalisation and the acknowledged extraction of redlined text. The Glossary redline fragments should not be presented as a clean consolidated legal text.

## Schema, Refusal & Verification Gaps

### P1-R1 — HIGH — All six JSON refusal fixtures are tested for the wrong reason

**Files/symbols:** `test_model.py::_merge_facts`, `test_refusals_and_boundaries_rejected_by_js_and_oracle`; `examples.json#/refusals`; `run_model.mjs::DOC_KEYS`.

The Python merge helper excludes:

```python
{"name", "source", "working", "expect", "note", "why"}
```

It does **not** exclude `reason`.

Every documented refusal contains a `reason` field. For example, the invalid-date case is effectively passed as defaults plus:

```json
{
  "trade_date": "2026-02-29",
  "reason": "2026 is not a leap year, so 2026-02-29 is not a real day of the calendar."
}
```

**Current JS refusal:** `RangeError: facts: unexpected property 'reason'`.

**Current oracle refusal:** `ValueError: facts has unexpected keys: ['reason']`.

**Required:** Refusal for the impossible calendar date.

The same problem masks the intended failure reason for missing `immediate`, missing `constituents_confirmed`, unknown venue keys and malformed flexibility.

**Fix:** Remove all documentary metadata consistently. Assert the intended offending path or error category. For each refusal, add a positive control obtained by repairing only the intended defect.

The standalone JS example runner strips `reason` correctly; the Python test suite does not.

---

### P1-R2 — MEDIUM — Example merging differs between Python and JavaScript

**Files/symbols:** `run_model.mjs::stripDocKeys`; `test_model.py::_merge_facts`; `differential.py::merge_facts`.

Append this example override:

```json
{
  "name": "Partial direct object",
  "direct": {
    "traded_or_admitted": {
      "uk_trading_venue": true,
      "uk_overseas_mtf_otf": false,
      "gibraltar_trading_venue": false,
      "eu_trading_venue": false
    }
  }
}
```

**Current Python merge:** Inherits the remaining two direct venue objects. The facts evaluate to `required / limb_a_direct_venue`.

**Current JS CLI merge:** Replaces the entire direct object and refuses `direct.admission_requested` as missing.

This divergence can also cause a malformed fixture missing a required nested field to become valid in Python.

**Required:** One declared fixture-merging contract, with identical treatment of nested objects, arrays, discriminated unions and documentary keys.

---

### P1-R3 — MEDIUM — The malformed corpus is inflated by exact duplicates

**File/symbol:** `differential.py::generate_malformed_cases`.

```python
while len(cases) < count:
    template = copy.deepcopy(rng.choice(cases[:80]))
    cases.append(template)
```

The targeted constructor generates 92 cases. The remaining **1,908** entries are copies sampled from only the first 80.

**Current:** Up to 92 distinct malformed inputs presented as 2,000 checks.

**Required:** Report both total and unique cases. Generate genuinely different malformed inputs by mutating valid inputs at randomly selected schema paths.

Missing targeted examples include:

```json
{"underlying":{"kind":"none","constituents":[]}}
```

```json
{
  "underlying": {
    "kind": "basket",
    "constituents": [],
    "constituents_confirmed": false
  }
}
```

```json
{
  "underlying": {
    "kind": "instrument_index",
    "constituents": [],
    "constituents_confirmed": true,
    "deeper": []
  }
}
```

Each must be rejected because a known property is prohibited for that discriminator, rather than because the property name is unknown.

---

### P1-R4 — MEDIUM — Differential rejection checks accept internal implementation errors as validation success

**File/symbol:** `differential.py::main`.

```python
except (ValueError, KeyError, TypeError):
    pass
```

and:

```python
if ("refused" not in rec and "error" not in rec) or "answer" in rec:
```

Reproduce with a missing required `direct.totv_match` field.

**Current:** An accidental oracle `KeyError` caused by removed validation would still count as successful rejection. A batch internal-error response containing `error` could also count as a correct refusal.

**Required:** An intentional oracle `ValueError` and a documented batch validation refusal, not arbitrary internal failures.

**Fix:** Narrow the exception type, inspect the batch response classification, and verify the offending path for targeted fixtures. Keep infrastructure failures separate from semantic refusals.

---

### P1-R5 — MEDIUM — The mutation catalogue's strongest-status mutant does not test its advertised defect

**Files/symbols:** `mistakes.py::MUTANTS[11]`; `MODEL.bend::mar14_non_fx_pick`; `LAWS.bend::mar14_multi_limb_strongest_status`.

The mutant claims to:

> `drop strongest-status ranking when adm_opt triggers voluntary admission reporting alongside active limb (b)`

It actually changes every successful mandatory MAR 14 resolution from:

```bend
Assessment{regime, Required{}, req_basis, imm_only, False{}}
```

to:

```bend
Assessment{regime, OptionalUnderFirdsSafeHarbour{}, req_basis, imm_only, False{}}
```

An ordinary UK equity with clean FIRDS data kills that mutant:

```json
{
  "trade_date": "2028-05-02",
  "direct": {
    "traded_or_admitted": {"uk_trading_venue": true}
  }
}
```

No multi-limb behavior is necessary.

**Required mutant:** Return voluntary reporting when `vol_a_req=true` despite another required limb, preserving mandatory outcomes in all other cases.

A second necessary mutant is:

```diff
- Assessment{regime, Required{}, req_basis, imm_only, False{}}
+ Assessment{regime, Required{}, primary_basis, imm_only, False{}}
```

The existing multi-limb law checks only status, so it does not detect the latter error. The worked warrant example should detect it in the differential suite.

---

### P1-R6 — MEDIUM — FIRDS positive suppression tests are missing for limbs (b), (c) and (d)

**Files/symbols:** `LAWS.bend` Laws 23, 28, 29; `mistakes.py`; `MODEL.bend::resolve_mar14_in_scope`.

A realistic mutant is:

```diff
- Bool.and(m_d, Bool.not(Bool.and(firds_safe, ref_abs)))
+ m_d
```

The supplied limb-(d) law fixes reference absence to false. It therefore establishes only the unsuppressed result.

```json
{
  "trade_date": "2028-05-02",
  "instrument_flags": {
    "is_article_89_fractional_right": true,
    "fractional_ref_venues": {"uk_trading_venue": true}
  },
  "firds": {
    "instrument_absent_t7": false,
    "underlying_or_ref_absent_t7": true
  }
}
```

**Correct current model:** `optional_under_firds_safe_harbour / limb_d_fractional_right`.

**Mutant:** `required / limb_d_fractional_right`.

Equivalent mutants exist for `m_b`, `m_c_idx` and `m_c_bsk`. None is directly challenged by the existing positive safe-harbour law, which is restricted to direct venue instruments.

**Required:** Quantified isolated-limb properties asserting the complete two-switch FIRDS truth table for each suppressible limb.

---

### P1-R7 — MEDIUM — Several formal claim names overstate what is quantified

**Files/symbols:** `LAWS.bend`; `README.md` Claims proved about the rule.

| Claim | Actual restriction | Missing check |
|---|---|---|
| `mar14_fx_excluded_when_in_scope_only` | UK direct venue versus empty index | FX qualifying exclusively under admission, TOTV, (b), (c) or (d) |
| `basket_order_invariance` | Reversal only | Arbitrary permutations |
| `mar14_multi_limb_strongest_status` | Three specific combinations, status only | Winning basis, ranking of optional statuses, other combinations |
| `mar14_eu_and_gibraltar_out_of_scope` | Checks only `status_is_required == False` | Actual `OutOfScope` basis |
| `date_flex_window_is_flex_iff` | Tests `is_flex` only | With no switches, specifically `UkMiFirStrict`, not merely any non-flex regime |
| `unconfirmed_index_invariants` | Empty direct, nonfractional, no qualifying constituents | Overlap with optional direct or fractional limbs |
| `firds_t7_limb_d_uses_ref_flag` | Reference absence always false | Result when the reference is actually absent |

Illustrative uncovered FX mutant: apply the MAR 14 FX exclusion only when `m_a_dir=true`.

```json
{
  "trade_date": "2028-05-02",
  "instrument_flags": {"is_fx_derivative": true},
  "direct": {"totv_match": {"uk_trading_venue": true}}
}
```

**Correct:** `not_required / excluded_fx_derivative`.

**Mutant:** `required / limb_a_otc_totv_match`.

The named FX law cannot distinguish these results.

These are specification-coverage gaps, not claims that the existing proofs are mechanically invalid.

---

### P1-R8 — MEDIUM — Index traversal and deduplication lack appropriate independent properties

**Files/symbols:** `MODEL.bend::limb_c_idx_strict`, `any_venue_matches`; `LAWS.bend::limb_c_index_positive`; `run_model.mjs::toVenueList`; `differential.py::random_underlying`.

A head-only index traversal mutant is not distinguished by the positive index law because the UK constituent is always prepended.

```json
{
  "trade_date": "2028-05-02",
  "underlying": {
    "kind": "instrument_index",
    "constituents_confirmed": true,
    "constituents": [
      {
        "uk_trading_venue": false,
        "uk_overseas_mtf_otf": false,
        "gibraltar_trading_venue": false,
        "eu_trading_venue": true
      },
      {
        "uk_trading_venue": true,
        "uk_overseas_mtf_otf": false,
        "gibraltar_trading_venue": false,
        "eu_trading_venue": false
      }
    ]
  }
}
```

**Correct:** `required / limb_c_index`.

**Mutant:** `not_required / out_of_scope`.

The differential comment also claims:

```python
# Also sample 17+ distinct combinations / empty lists cleanly.
```

Seventeen distinct four-boolean masks are impossible: \(2^4=16\).

The present deduplication is semantically sound for the model's **existential venue matching**. Both strict and continuing-nexus predicates ask whether any constituent matches. Duplicate masks cannot change either answer.

However, this does not establish preservation of multiplicity-sensitive legal properties, including P1-9.

**Required:** Add index permutation, duplicate insertion, neutral-mask insertion and arbitrary-position positive laws. Explicitly test all 16 masks, repeated masks, and 2,000-entry indices as well as baskets.

---

### P1-R9 — LOW — The audit history incorrectly describes the current schema engine

**Files/symbols:** `challenges.json` challenge 9; `proved-rules/lib/schema.mjs::SUPPORTED`, `check`, `checkSchema`; `rule.json`.

Challenge 9 states:

> `lib/schema.mjs intentionally excludes oneOf/pattern`

The supplied implementation expressly supports:

```javascript
'pattern', 'format',
'allOf', 'anyOf', 'oneOf', 'not', 'if', 'then', 'else'
```

The current `rule.json` already uses `pattern`, `format`, conditional schemas and `not`.

The present year expression:

```regex
^(?:20(?:2[1-9]|[3-9]\d)|21\d{2})-\d{2}-\d{2}$
```

correctly covers 2021–2199. The separate calendar check rejects impossible dates, including `2100-02-29`.

I found no ordinary-JSON disagreement between the conditional underlying schema and `toUnderlying`/`_validate_underlying`.

**Required:** Update the audit history to distinguish historical behavior from current behavior. Add direct `validate(rule.input, facts)` parity tests rather than relying exclusively on the batch entry point.

---

### P1-R10 — LOW — Direct JavaScript callers can bypass the optional-object contract

**Files/symbols:** `run_model.mjs::toOptionalBoolMap`, `decide`; `proved-rules/lib/schema.mjs::validate`.

For direct JS callers:

```javascript
const facts = structuredClone(defaults);
facts.readings = undefined;
```

**Current wrapper:** Treats the property as omitted and supplies defaults.

**Current schema:** Rejects the present property because its value is not an object.

Likewise, schema array traversal uses `forEach`, which skips sparse elements, whereas `toVenueList` visits each numeric index.

```javascript
facts.underlying = {
  kind: 'basket',
  constituents: new Array(1)
};
```

The schema's array-item loop skips the missing element; the wrapper refuses it.

These are **JavaScript API edge cases**, not malformed JSON divergences: neither `undefined` nor array holes can be represented directly in JSON.

**Fix:** Either enforce the same semantics at the public JS boundary using `Object.hasOwn` and dense-array checks, or explicitly require JSON-decoded values.

## Optimisations & Improvements

### P1-O1 — Priority 1 — Separate scope, evidence, uncertainty and relief

**File:** `MODEL.bend`.

Replace the effective single-output decision pipeline with an intermediate representation containing:

- Strictly matching limbs.
- Potentially unresolved limbs.
- Independently established FIRDS evidence for each applicable reference.
- Applicable supervisory assurances.
- Final selected status and basis.

This permits an explicit resolution order:

1. Applicable instrument-wide exclusions.
2. Known mandatory obligations.
3. Unresolved potential obligations.
4. Established voluntary-reporting routes.
5. Established safe-harbour routes.
6. No applicable obligation.

Preserve the external five-field response initially, but retain the intermediate assessment for explanation and testing.

This directly addresses P1-2 through P1-4.

### P1-O2 — Priority 1 — Encode the missing legal facts rather than infer them

**Files:** `MODEL.bend`, `rule.json`, `oracle.py`, `run_model.mjs`.

Prioritise:

```json
{
  "outstanding_admission_request": true,
  "eu_only_relief_eligible": false,
  "index_composed_of_multiple_instruments": true,
  "immediate_or_constituents_absent_t7": false,
  "fractional_reference_absent_t7": true
}
```

These are proposed fields, not valid current inputs. Where facts are unavailable, support a genuine unknown state instead of overloading false.

### P1-O3 — Priority 1 — Replace narrow multi-limb examples with a general ranking specification

**File:** `LAWS.bend`.

Construct an independent specification over candidate obligations, including a basis priority for ties.

Verify that:

- Any unsuppressed matching limb makes the final assessment mandatory, subject to applicable exclusions.
- The winning basis corresponds to a limb with the winning obligation.
- Voluntary admission dominates an otherwise safe-harbour-only combination when its eligibility conditions are met.
- No inactive limb can become the winning basis.

The independent specification should not call `first_true_basis` or `mar14_non_fx_pick`.

### P1-O4 — Priority 2 — Exhaust the finite venue and switch dimensions

**Files:** `differential.py`, `test_model.py`.

Each isolated `Venues` object has only 16 possible values. Exhaustively test those values across:

- The seven basis routes.
- Strict, flexibility and MAR 14 regimes.
- Overseas-venue and Gibraltar readings.
- FIRDS absence combinations.
- FX and crypto combinations.

Use pairwise or constrained combinatorial coverage for multi-limb scenarios rather than relying primarily on random dense inputs.

Explicitly cover `2024-02-29`, `2096-02-29`, rejected `2100-02-29`, accepted `2104-02-29`, and both exact date-range endpoints.

### P1-O5 — Priority 2 — Reduce oracle and mutation-test coupling

**Files:** `differential.py::READING_KEYS`, `FLEX_KEYS`, `main`, `eval_mutant`; `oracle.py`; `mistakes.py`.

The random generator derives keys and defaults from the oracle itself. A jointly omitted switch risks being absent from the generator and oracle simultaneously.

Instead:

- Read the public property names and declared defaults from `rule.json` for input generation.
- Independently assert parity with JS and Python defaults.
- Add explicit laws for `M.default_readings()`.
- Give each mutant a deterministic discriminating fixture.
- Report whether each mutant is detected by a formal claim, an example, or generated differential cases.

The current 160-case mutation probe includes 38 examples, three targeted cases and only 119 random cases. Mutant survival can consequently depend on corpus ordering.

### P1-O6 — Priority 2 — Centralise fixture handling and harden refusal tests

**Files:** `test_model.py`, `differential.py`, `run_model.mjs`.

Share or formally specify one fixture-expansion algorithm. Test it against fixtures covering:

- Partial nested overrides.
- Complete replacement of discriminated unions.
- Documentary metadata.
- Missing required nested properties.
- Explicit null values.

Replace the fixed assertion `len(cases) == 38` with uniqueness and coverage assertions unless 38 is intentionally a versioned acceptance criterion.

### P1-O7 — Priority 3 — Make browser portability and input boundaries explicit

**Files:** `run_model.mjs`, `README.md`, `test_model.py`.

Move the Node CLI into a separate module. The current conditional dynamic imports avoid ordinary browser execution, but the browser smoke test itself executes under Node and does not establish that browser bundlers handle the `node:` imports.

Document that:

- The wrapper, not `MODEL.bend::assess`, enforces valid Gregorian dates and the 2021–2199 range.
- Constituent limits are API restrictions, not Bend-level properties.
- The 16-mask compression preserves current existential tests only.
- A raw Bend `D.Date` can represent impossible dates; `determine_regime` performs ordering, not calendar validation.

The shared `DATE.bend::earlier` and `no_later` functions are appropriate for the model's full-year ordering. The offset-year requirement of `weekday` is irrelevant here because the rule does not call it.

## Five Hardest Edge Cases Checked

### 1. Immediate versus ultimate underlying across commencement

```json
{
  "trade_date": "2028-04-03",
  "underlying": {
    "kind": "single_chain",
    "immediate": {
      "uk_trading_venue": false,
      "uk_overseas_mtf_otf": false,
      "gibraltar_trading_venue": false,
      "eu_trading_venue": true
    },
    "deeper": [
      {
        "uk_trading_venue": true,
        "uk_overseas_mtf_otf": false,
        "gibraltar_trading_venue": false,
        "eu_trading_venue": false
      }
    ]
  }
}
```

**Result:** `mar_14 / not_required / out_of_scope`, immediate-only true.

Changing the date to `2028-04-02`, with flexibility disabled, produces `uk_mifir_strict / required / limb_b_immediate_underlying`.

The deeper UK share remains irrelevant. Market Watch 65, p. 5:

> “the underlying equity should not be used to make this determination.”

**Assessment:** Consistent with the current stated interpretation. Its extension to MAR 14 remains contingent on future guidance, as disclosed.

### 2. EU-listed option, UK underlying and competing FX relief

```json
{
  "trade_date": "2027-01-15",
  "flexibility": {"eu_only": true, "fx": true},
  "direct": {
    "traded_or_admitted": {"eu_trading_venue": true}
  },
  "underlying": {
    "kind": "single_chain",
    "immediate": {
      "uk_trading_venue": true,
      "uk_overseas_mtf_otf": false,
      "gibraltar_trading_venue": false,
      "eu_trading_venue": false
    }
  },
  "instrument_flags": {"is_fx_derivative": true},
  "uk_emir_reported_same_txn": false
}
```

**Default:** `required / limb_a_direct_venue`, FX gate true.

**With `eu_relief_blocked_by_other_uk_limb=false`:** `relief_under_supervisory_flexibility`, FX gate false.

**With default nexus reading but `fx_relief_requires_same_txn_emir=false`:** `relief_under_supervisory_flexibility`, FX gate true.

**Assessment:** The model and oracle implement the stated switches consistently. The unswitched precedence issue remains P1-7.

### 3. MAR 14 suppressed direct venue, voluntary admission and mandatory TOTV

```json
{
  "trade_date": "2028-04-03",
  "direct": {
    "traded_or_admitted": {"uk_trading_venue": true},
    "admission_requested": {"uk_trading_venue": true},
    "totv_match": {"uk_trading_venue": true}
  },
  "firds": {
    "instrument_absent_t7": true,
    "underlying_or_ref_absent_t7": true
  }
}
```

**Result:** `required / limb_a_otc_totv_match`, both output flags false.

The direct safe-harbour candidate and admission voluntary candidate lose to the mandatory TOTV candidate.

MAR 14.5.4G(2):

> “it should be considered to be a reportable financial instrument.”

**Assessment:** Correct under Reading 5's treatment of a qualifying TOTV match as independently sufficient. The output basis is important; a status-only test would miss an incorrect result.

### 4. Crypto override, FX designation and unconfirmed index

```json
{
  "trade_date": "2028-04-03",
  "instrument_flags": {
    "is_fx_derivative": true,
    "is_crypto_derivative": true
  },
  "underlying": {
    "kind": "instrument_index",
    "constituents": [],
    "constituents_confirmed": false
  }
}
```

**Result:** `indeterminate_confirm_or_voluntary_report / out_of_scope`.

Changing only `is_crypto_derivative` to false produces `not_required / out_of_scope`, not `excluded_fx_derivative`.

PS26/15 response after para. 3.13:

> “It does not apply to derivative contracts relating to cryptoassets.”

**Assessment:** Consistent with the documented crypto precedence and no-matching-limb basis convention.

### 5. Overnight transition: execution date versus report submission date

```json
{
  "trade_date": "2028-03-31",
  "direct": {
    "traded_or_admitted": {"eu_trading_venue": true}
  }
}
```

**Result:** `uk_mifir_strict / required / limb_a_direct_venue`.

The result does not change merely because the report is submitted on 3 April 2028.

Draft MAR TP 5.2.1G distinguishes execution before implementation from submission using the new format. Draft TP 5.2.3G expressly refers to:

> “the transaction reporting obligations under MiFIR which applied at the time of execution of the transaction.”

Changing execution to `2028-04-03` produces `mar_14 / not_required / out_of_scope`.

**Assessment:** Correct separation of instrument scope from submission format under the supplied transitional proposal. The exact UTC transitional provision remains draft, while the made instrument fixes the commencement date.

## Leads (unverified, from memory)

These are external verification targets only. No finding above depends on an assumed answer from them.

1. **ESMA 22 May 2017 TOTV opinion and applicable FCA Brexit guidance:** Verify the precise pre-2028 matching universe, particularly venue-origin versus SI-origin reference data and historical matching records.
2. **Final FCA Transaction Reporting User Pack:** Recheck immediate-underlying treatment, index composition, fractional rights, FIRDS timing, grey-market trading and the interaction of voluntary reporting with mandatory limbs.
3. **Treasury commencement, revocation and transitional instruments:** Establish the actual statutory replacement date and whether any earlier geographical narrowing occurs.
4. **Final MAR TP 5 and consequential Glossary amendments:** Verify UTC implementation timing and the final UK trading venue definition.
5. **FCA FIRDS technical documentation and MDP validation specifications:** Verify `Upcoming RCA`, held-versus-rejected reports, historical record availability, T+7 search semantics and the operational treatment of mixed-venue instruments.
6. **Complete applicable RAO and financial-instrument classification materials:** Resolve nonfractional Article 89 interests, referenced derivatives, and overlapping underlying/reference structures before treating the present fractional-right flag as exhaustive.
