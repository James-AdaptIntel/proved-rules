# Assurance Boundary

This document defines what Proved Rules proves by machine, what it checks by testing and cryptographic hashing, and what sits outside the formal proof boundary.

> **Summary:** We prove stated mathematical properties of each formal model under documented legal readings. The JavaScript implementation is generated directly from that model, identified by recorded SHA-256 digests, and tested against worked examples and reference checks. Legal interpretation, handwritten wrappers, external data, and production integration have separate assurance boundaries.

---

## 1. End-to-End Pipeline and Trust Boundaries

```text
Authoritative written sources (legislation, FCA Handbook, scheme rules)
   │
   ├─► [Procedural & Source Controls]   sources.json + check_quotations.py (weekly cron)
   ├─► [Human & Adversarial Review]     README.md numbered readings + reviews/ + challenges.json
   │
   ▼
MODEL.bend + LAWS.bend + base/          (formal model & claims under stated readings)
   │
   ├──► PROOF.bend ──► Bend 2 checker ──► BendTT Lean-proved kernel (--verdict)
   │                                      [FORMAL PROOF BOUNDARY]
   ▼
bend MODEL.bend -o <rule>.mjs           (generated ES module; SHA-256 pinned in <rule>.mjs.sha256)
   │
   ├──► run_model.mjs + rule.json       (handwritten JS wrapper & JSON Schema)
   ├──► examples.json + mistakes.py     (hand-worked edge cases + mutation protocol)
   ├──► test_model.py / differential    (Python reference checks, where present)
   │
   ▼
index.mjs / browser.mjs / batch.mjs / mcp/server.mjs
   │
   ▼
Customer data enrichment & production integration  [CUSTOMER / INTEGRATION BOUNDARY]
```

---

## 2. What Is Formally Proved

For every rule under `rules/` and the shared definitions in `base/`:

1. **Model well-formedness:** `MODEL.bend` (and `base/DATE.bend`) type-checks and terminates under Bend 2 (`bend <model> --check-only`), with `@unsafe` definitions prohibited across all `.bend` files (`check.py` `no_unsafe`).
2. **Claim satisfaction in the formal model:** Every claim in `LAWS.bend` (both universally quantified `for ...` properties and single-case assertions) has a proof in `PROOF.bend` checked by Bend 2 (`bend PROOF.bend`).
3. **Independent kernel recheck (`--verdict`):** In CI on every pull request, push to `main`, and release tag, all proofs in `PROOF.bend`, `base/BOOL.bend`, `base/NAT.bend`, and `base/PROOF.bend` are rechecked by **BendTT**, a small standalone checker whose consistency, termination, and equality soundness are proved in **Lean 4.34.0**.

**Exact scope of the formal proof:** Formal verification establishes that *the BendTT terms emitted for the stated model satisfy the stated mathematical claims*. It does **not** establish that the stated claims are complete, that the reading of the legal text is correct, or that downstream JavaScript codegen preserves every invariant.

---

## 3. What Is Tested (Non-Formal Empirical Assurance)

| Check layer | What it tests | When it runs |
|---|---|---|
| **Planted mutation protocol (`mutation_check.py`)** | Every deliberate mistake in `mistakes.py` must leave the model well-formed, break `PROOF.bend`, break the *specific* named claim in `LAWS.bend` in isolation (or a proof dependency), and change at least one worked example answer. | Every PR, push to `main`, and release (`check.py`). |
| **Hand-worked examples (`examples.json` + `test_model.py`)** | Edge-case answers from the compiled `<rule>.mjs` + `run_model.mjs` match expected outputs derived from the source wording. | Every PR, push to `main`, and release (`check.py`). |
| **Rule-level Python reference & property tests (`test_model.py`)** | Nine of the ten rules run additional automated checks in `test_model.py` (random or exhaustive sweeps against inline Python reference arithmetic/logic, or `oracle.py` on examples/refusals for `uk_transaction_reporting_scope`). `cdpa_duration` checks worked examples only. | Every PR, push to `main`, and release (`check.py`). |
| **Standalone differential harness (`differential.py`)** | For `uk_transaction_reporting_scope`, `differential.py` compares `lib/batch.mjs` against `oracle.py` over 6,000 random valid cases, 41 targeted/example cases, 2,000 malformed cases, and 27 mutants. | **Manual only** (not run automatically in `check.py` or CI). |
| **Interface & cross-runtime tests (`tests/*.test.mjs`)** | Schema validation (`lib/schema.mjs`), wrapper direct-call contract, `browser.mjs` vs `index.mjs` parity across all worked examples, 4,000+ schema-driven random/malformed/edge cases per rule (`tests/random.test.mjs`), MCP protocol framing, and npm pack/install smoke tests (`tests/package.test.mjs`). | Every PR, push to `main`, and release (`check.py --library-only`). |
| **Source quotation watch (`check_quotations.py`)** | Verifies quoted passages in `README.md`, `rule.json`, `examples.json`, and `.bend` comments appear word-for-word in `sources.json` targets and detects source content changes. | Weekly cron (`watch-sources.yml`) and manual runs. Sources that block GitHub Actions IPs are flagged as unread and require local verification. |

---

## 4. What Is Cryptographically Pinned and Hashed

### Build-Time Reproducibility (`check.py`)
For each rule, `<rule>.mjs.sha256` records SHA-256 digests of:
- `MODEL.bend`,
- the compiled `<rule>.mjs`, and
- any imported `.bend` dependencies (`../../base/DATE.bend`, `../app_scam_reimbursement/MODEL.bend`, or `../../base/NAT.bend` + `../../base/BOOL.bend` for `eu_record_disposition`).

CI pins Bend `v2.0.41`, Bun `v1.4.5`, Lean `v4.34.0`, and `pytest` by SHA-256, verifies `<rule>.mjs.sha256` against disk, rebuilds `<rule>.mjs` from `MODEL.bend`, and requires byte-for-byte equality. CI also verifies `browser.mjs` matches `node lib/build_browser.mjs` byte-for-byte.

### Runtime Digests (`index.mjs`, `browser.mjs`, `lib/envelope.mjs`)
- **`module_sha256`:** SHA-256 of the compiled `<rule>.mjs` kernel **only**. In Node (`index.mjs` and `lib/batch.mjs`), `<rule>.mjs` is hashed on disk before execution and refused if it does not match `<rule>.mjs.sha256`.
- **`wrapper_sha256` and `rule_json_sha256`:** SHA-256 digests of `run_model.mjs` and `rule.json` respectively (computed live from disk in Node `index.mjs`, and embedded at build time in `browser.mjs`), returned in `describe()` and answer envelopes for audit traceability.
- **Browser mode (`browser.mjs`):** A browser cannot read local files on disk before import; `browser.mjs` carries build-time digests and relies on serving unmodified files from a verified release or passing commit.
- **Outside per-rule digests:** Shared runtime files (`index.mjs`, `lib/envelope.mjs`, `lib/schema.mjs`, `lib/batch.mjs`, `mcp/server.mjs`) and non-runtime artifacts (`LAWS.bend`, `PROOF.bend`, `examples.json`, `mistakes.py`, `reviews/`) are governed at the git commit / npm release level, not by per-rule runtime hashes.

### What the runtime check is for
The check in `index.mjs` compares `<rule>.mjs` with the hash recorded in the file beside it. That catches a module that was edited, only partly updated, or damaged since it was checked. It is an integrity check, not a security control:

- Anyone able to replace the package can replace `<rule>.mjs` and `<rule>.mjs.sha256` together, and the check will pass.
- `wrapper_sha256` and `rule_json_sha256` are computed from the files as they are on disk and reported. They are not compared with a recorded value before `run_model.mjs` is imported.

To detect a replaced or altered package, compare the three digests an answer reports with the ones in `rules/<rule>/assurance.json` in this repository at the release commit, or pin those values in your own system and refuse an answer that carries different ones.

From version 0.3.2 the npm package is published by this repository's release workflow, and npm holds a signed provenance statement naming the commit and the workflow run that built it. After installing, `npm audit signatures` checks the registry's signature and that statement. It shows that the package is the one this repository built from that commit. It says nothing about whether the rules in it are right. Versions 0.3.0 and 0.3.1 have no provenance statement.

---

## 5. Generated Assurance Registers

`python3 tools/build_assurance_register.py` reads each rule's files and writes `rules/<rule>/assurance.json`, with the library-wide summary in [`docs/assurance-register.json`](assurance-register.json). Nothing in them is typed by hand, and `check.py` (library step) fails if either differs from what the files give (`--check`).

Each register keeps apart what this document keeps apart:

- **Proofs:** universal (`for`-every-case) claims and single-case assertions counted separately from `LAWS.bend`, both proved and rechecked by the BendTT kernel.
- **Tests:** worked examples (`examples.json`), the finite planted-mutation set (`mistakes.py`), and whether `test_model.py` runs reference checks beyond the worked examples. None of these is reported as proof.
- **Identity:** `module_sha256`, `wrapper_sha256`, `rule_json_sha256`, the model's digest and its dependencies, and the sources recorded in `sources.json`. A digest identifies a file; it is not evidence that compilation preserves the model.
- **Challenges:** totals by outcome and by the boundary each is filed against: `interpretation`, `factual`, `authority` (into the rule), `computational`, `proof` (about it), `implementation`, `execution` (out of it).
- **Register:** for each property, what is **stated**, **enforced** and **proved**, over what domain, with what evidence, and where it stops. Only properties of the formal model are marked proved.

---

## 6. What Sits Outside the Formal Proof Boundary

1. **Legal interpretation & regulatory currency:**
   - Machine proofs verify consistency with stated claims, **not** that the model's reading matches how a court, tribunal, or regulator would read the text.
   - As of this specification, all rules carry `status: "proved"` and `reviewed_by: null` (none has yet completed independent specialist review).
   - Open interpretive choices are documented in each rule's `README.md` (and exposed as typed switches where supported); unresolved challenges are tracked publicly in `challenges.json`.
   - Temporal applicability (`checked_on`, `review_by`, `in_force_from`, `in_force_to`, `superseded_by`) is carried in answer metadata; callers remain responsible for selecting the applicable rule version.

2. **Bend-to-BendTT elaboration and Bend-to-JavaScript compilation:**
   - The proofs are Bend proofs about the Bend model. Lean is not used to formalise any rule: it is the language in which the BendTT kernel is written and proved sound, and that kernel rechecks the Bend proofs.
   - Bend 2 and BendTT are third-party software, new and maintained outside this repository. CI pins the release by SHA-256. A soundness fault in either would undermine the proofs here, which is one reason the worked examples, planted mistakes and reference tests are run as well and never counted as proof.
   - There is no machine-checked semantic equivalence proof between surface `.bend` source, BendTT terms, and the JavaScript emitted by `bend -o <rule>.mjs`. Confidence in compiled JavaScript rests on direct compilation from `MODEL.bend` (no manual re-implementation), deterministic build checks, worked examples, and rule-specific reference tests.

3. **Handwritten JavaScript wrappers (`run_model.mjs`) and JSON schemas (`rule.json`):**
   - `run_model.mjs` validates inputs, enforces calendar/numeric/cross-field bounds, supplies documented defaults, encodes values into Bend's representation, and decodes answers. It is **not** formally proved equivalent to `MODEL.bend`.
   - `lib/schema.mjs` enforces the JSON Schema keywords declared in each `rule.json` (including `uk_transaction_reporting_scope/rule.json`, which validates `trade_date` date format/pattern and conditional `underlying` structure at schema validation time). Across the remaining rules, calendar validity, numeric ranges beyond schema bounds, and cross-field constraints are enforced in `run_model.mjs` (throwing `RangeError`, surfaced as `RuleInputError` through `index.mjs`/`browser.mjs`) rather than in `rule.json`.
   - Calling `run_model.mjs` directly bypasses `lib/schema.mjs` validation, `index.mjs` hash checks, and `lib/envelope.mjs` caution/source metadata.

4. **External data, factual classification, and AI callers:**
   - Rules compute deterministically from caller-supplied facts. They do **not** fetch live registers (e.g., FCA FIRDS, Companies House, live payment logs), classify ambiguous real-world facts (e.g., "gross negligence", "personal data", "reasonable inquiry"), or verify internal consistency of caller-supplied historical timelines unless explicitly stated.
   - Over MCP (`mcp/server.mjs`), the LLM handles fact extraction and presentation; an assistant is not forced by the protocol to call a tool or preserve its answer verbatim unless the host application enforces it.

5. **Production systems and downstream integration:**
   - Callers remain responsible for data extraction, ETL/enrichment pipelines, missing-data policies, governance sign-off, pinning package versions/digests in production, and ensuring answer `status`, `caution`, `past_review_date`, and `not_covered` fields are preserved for downstream users and audit logs.
