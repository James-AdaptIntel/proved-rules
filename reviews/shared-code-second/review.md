Reading `check.py`, `mcp/server.mjs`, `index.mjs`, and `package.json` shows you already have a remarkably disciplined engineering pipeline (`@unsafe` bans, Lean `--verdict` rechecking, `.sha256` build verification, quotation checks, and dual-era MCP support).

To take this from "very strong prototype" to **production-grade public infrastructure**, the remaining gaps aren't mostly in the Bend proofs—they're in the **trust boundaries, statutory maintenance, and adoption ergonomics** around them.

---

### 1. Harden the Trust Boundaries (Around the Proved Kernel)

- **Verify `.sha256` at runtime in `index.mjs`:**
  Right now, `index.mjs` reads the digest from `*.mjs.sha256` and attaches `module_sha256` to the response, but doesn't hash the `.mjs` file on disk to verify it actually matches. Computing SHA-256 once per rule on first import (and caching it) takes <1 ms and guarantees the JS running in production is the exact artifact produced by `MODEL.bend`.
- **Fuzz-test the unproved JS wrappers (`run_model.mjs` & `lib/schema.mjs`):**
  The Bend kernel is proved, and `examples.json` checks hand-worked cases, but `run_model.mjs` (input validation, sorting, `refuseUnmodelledOverlap`, `limitIn`, `Math.floor` conversions) is ordinary JS. Adding property-based fuzzing (e.g., `fast-check` in Node or `hypothesis` in Python) to throw thousands of random valid/edge inputs at `run(name, facts)` will catch wrapper crashes, `RangeError` leaks, or schema mismatches between `rule.json` and `run_model.mjs`.
- **Differential testing against independent reference implementations:**
  You already do this for exact fractions in `carers_allowance_earnings/test_model.py`. Extending that to a simple, unoptimised Python oracle for each rule—and comparing 10,000 random cases against the compiled `.mjs`—catches subtle encoding/decoding bugs between JS objects and Bend's `{ $: 'Con', head, tail }` structures.
- **Guard against proof shortcuts in `check.py`:**
  You already ban `@unsafe` across `*.bend`. It's worth explicitly checking that every `law` declared in `LAWS.bend` has a corresponding proof checked in `PROOF.bend` (no skipped or orphaned laws) and that no axioms/holes can slip into `NAT.bend` or `PROOF.bend`.

---

### 2. Solve Statutory Drift & Historical Versioning

- **Automated statutory & bank-holiday drift watcher (GitHub Actions):**
  Right now `review_by` is a manual date. Because `legislation.gov.uk` serves structured XML (e.g., `/uksi/1976/409/regulation/8/data.xml`) and GOV.UK serves live bank holidays JSON (`https://www.gov.uk/bank-holidays.json`), a weekly GitHub Action can fetch those sources, diff them against your pinned snapshots, and automatically open an issue whenever Parliament amends a section or announces an extra bank holiday.
- **Design rule versioning *before* the first law changes:**
  In December 2026 the PSR is consulting on APP scam rules, and Carer's Allowance limits change every April. When a rule changes substantively (not just a rate parameter), users auditing historical cases *still need the old version*. Deciding now whether a breaking statutory change creates a versioned folder/ID (e.g. `app_scam_reimbursement_v4` vs. an `effective_from`/`effective_to` registry in `index.mjs`) will prevent breaking downstream callers later.

---

### 3. Make AI-Agent & Developer Integration Bulletproof

- **Standardise a `citations` / `trace` field across all rules:**
  Right now, the model decides the *answer*, so an LLM can't hallucinate the number—but when explaining *why*, the LLM can still hallucinate the regulation number or subsection. Returning a structured `citations` or `steps` array from every rule (the way `cdpa_duration`'s web UI shows "How the Act gets there", and `app_scam_reimbursement` returns `payment_grounds`) pins both the answer *and* the legal reasoning.
- **Expose readings & exclusions as MCP Resources:**
  Your `mcp/server.mjs` is very clean, and packing `not_covered` into `tools/list` is smart. Adding `resources/list` and `resources/read` to expose each rule's `README.md` (specifically the *Readings taken* and *What is left out* sections) lets an AI assistant pull the full statutory nuance on demand when a user hits an edge case, without bloating the tool prompt on every turn.
- **Publish to npm with provenance + generated `.d.ts` types:**
  Currently `package.json` has `"private": true` and installs via `github:James-AdaptIntel/uk-proved-rules`. Many corporate, charity, and government networks block `git`/`github:` installs in `npx` or CI, while allowing npm registries. Publishing to npm (with GitHub Actions OIDC provenance attestations) and generating TypeScript `.d.ts` files directly from `rule.json` makes it drop-in for production teams.
- **Add a browser-safe entry point (`browser.mjs`):**
  `index.mjs` uses `node:fs`, so browser apps (like your own prototype page) have to import `run_model.mjs` directly—bypassing `rule.json` schema validation, `status`, `caution`, and `past_review_date`. A small generated `browser.mjs` (inlining the `rule.json` metadata and hashes at build time) gives browser consumers the exact same safety envelope as Node.

---

### 4. Close the Credibility Loop (The Non-Code Bottleneck)

- **Turn specialist review into a 10-minute artefact:**
  GitHub PRs and repos intimidate busy lawyers and welfare advisers. Generate a clean, standalone 2-page "Specialist Review Sheet" (HTML/PDF) for each rule containing *only*:
  1. The quoted statutory wording,
  2. The 5–10 plain-English interpretative choices taken,
  3. Concrete edge cases (like the `app_scam_deadlines` Day 0 → Day 1 pause or the `carers_allowance_earnings` 4-4-5 cycle), and
  4. A simple Agree / Disagree / Caveat checklist.
  Getting even **one** rule flipped from `status: "proved"` to `status: "reviewed"` by a named domain specialist is the single biggest credibility multiplier available right now.
- **Publish a differential audit against existing calculators / guidance:**
  Run your rules against every worked example in the DWP Decision Makers' Guide (Chapter 15), the Pay.UK reimbursement guidance, and major UK benefit calculators (e.g., Turn2us / Entitledto) and publish a short table of *where you match and where you differ*. Nothing gets the attention of policy teams, charities, and journalists faster than concrete, reproducible discrepancies backed by machine-checked proofs.

If you'd like, I can draft the `legislation.gov.uk` + GOV.UK bank-holiday drift-checker GitHub Action or sketch the runtime `.sha256` verification + `browser.mjs` build step.

---

(Note added when this was saved, not part of the review: the reviewer then sent code sketches for a `sources.lock.json` drift checker with a weekly workflow, a runtime hash check for `index.mjs`, and a `lib/envelope.mjs` plus generated `browser.mjs`. Those sketches are not reproduced here.)
