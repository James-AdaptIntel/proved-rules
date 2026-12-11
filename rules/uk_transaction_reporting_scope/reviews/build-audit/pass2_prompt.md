# Mode 2 — Pass 2: Formal Verification, Oracle & Wrapper Audit (`uk_transaction_reporting_scope`)

You are conducting Pass 2 (Formal Verification, Oracle, Differential & Wrapper Audit) of an independent post-build Mode 2 audit of `rules/uk_transaction_reporting_scope` on the same cached bundle.

## Auditor Contract
- Work strictly from the attached primary texts and code (`MODEL.bend`, `LAWS.bend`, `PROOF.bend`, `mistakes.py`, `oracle.py`, `differential.py`, `run_model.mjs`, `rule.json`, `examples.json`, `README.md`). If a needed provision or file is missing, **name it, mark dependent findings blocked, and continue auditing the rest**.
- Include a required **`Leads (unverified, from memory)`** section for suspected statutory/regulatory issues not in the bundle.
- Split concrete code findings into **Valid-input findings** (provide exact schema-conforming facts JSON, model output vs primary-source answer, and exact provision quote) and **Refusal findings** (provide exact malformed JSON that slips past `run_model.mjs` / `rule.json` / `oracle.py`).
- Omit style advice and feature requests. Order findings highest-impact first, and **always list the 5 hardest edge cases checked** (even when faults are found).

## Pass 2 Checklist
1. **Model vs Oracle & Spec (`MODEL.bend`, `oracle.py`, `examples.json`):** Look for concrete wrong answers on valid inputs, edge-case divergences across date boundaries, constituent-deduplication (`<= 16` masks in `run_model.mjs`), multi-limb MAR 14 status ranking, FIRDS T+7 safe harbour interaction, EU-only continuing nexus, UK EMIR FX gate, and index/basket handling.
2. **Formal claims & mutation coverage (`LAWS.bend`, `PROOF.bend`, `mistakes.py`, `README.md`):**
   - Check whether any claim in `LAWS.bend` is vacuous, tautological, or over-restricted (e.g., pinning an arbitrary parameter when generality is claimed in `README.md`).
   - Check that every plain-English claim in `README.md` (`## Claims proved about the rule`) matches what `LAWS.bend` actually proves.
   - Check `mistakes.py` for realistic subtle bugs in `MODEL.bend` not covered by mutants.
3. **Differential & validation boundary audit (`differential.py`, `run_model.mjs`, `rule.json`):**
   - Check for missing `RangeError` / `RuleInputError` / `ValueError` refusals, integer/numeric overflow (`>= 2^48` / `2^53`), non-browser-safe constructs in `run_model.mjs`, or gaps in `differential.py` generators.
