# Mode 2 — Pass 1: Legal & Primary Sources Audit (`uk_transaction_reporting_scope`)

You are conducting Pass 1 (Legal & Primary Sources) of an independent post-build Mode 2 audit of `rules/uk_transaction_reporting_scope` against the attached primary texts (`sources.json`: UK MiFIR Art. 2 & Art. 26, RAO Art. 89, FCA Market Watch 65, Market Watch 70, PS26/15, and CP26/34).

## Auditor Contract
- Work strictly from the attached primary texts and rule files. If a needed provision or definition is missing, **name it, mark dependent findings blocked, and continue auditing the rest** (never abort the audit).
- Include a required **`Leads (unverified, from memory)`** section for any suspected amendments, repeals, commencement issues, or binding case law not in the bundle.
- Split concrete rule/code findings into **Valid-input findings** (schema-conforming facts JSON) and **Refusal findings** (exact malformed JSON), each quoting the exact provision text and number.
- Omit style advice and feature requests. Order findings highest-impact first, and **always list the 5 hardest edge cases checked** (even when faults are found).

## Pass 1 Checklist
1. **Primary-source fidelity (`README.md`, `rule.json`, `MODEL.bend`):** Verify every quoted statutory/FCA passage, threshold, date boundary (`2021-01-01`, `2026-08-03`, `2028-04-03`), venue definition (`uk_trading_venue`, `uk_overseas_mtf_otf`, `gibraltar_trading_venue`, `eu_trading_venue`), limb precedence, and carve-out (FX, crypto, Art. 89 fractional rights, FIRDS T+7, unconfirmed/confirmed-zero indices).
2. **Readings & switches (`Readings 1–13`):** Verify that every genuine ambiguity is surfaced as an explicit switch or documented in `README.md` with its exact alternative, and check whether any silent assumption or unstated reading remains hardcoded in `MODEL.bend`.
3. **Omitted provisions & scope boundaries:** Check `What is left out` against the attached primary texts for any omitted exclusion, transitional provision, or cross-reference that affects instrument scope.
4. **Blind boundary test vectors:** Derive 5–10 concrete boundary test cases directly from the primary text (including exact inputs and expected regime/status/basis) to cross-check against `examples.json` and `run_model.mjs`.
