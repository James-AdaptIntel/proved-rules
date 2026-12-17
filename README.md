<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
  <img alt="The Rules — Written UK, EU and financial regulatory rules, machine-proved for software and AI" src="assets/hero-dark.svg" width="100%">
</picture>

[![Check the proofs](https://github.com/James-AdaptIntel/proved-rules/actions/workflows/check.yml/badge.svg)](https://github.com/James-AdaptIntel/proved-rules/actions/workflows/check.yml)
[![npm version](https://img.shields.io/npm/v/proved-rules)](https://www.npmjs.com/package/proved-rules)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Try live](https://img.shields.io/badge/try_live-provedrules.com-2563eb)](https://provedrules.com/)

[Library](#the-library) · [Quickstart](#quickstart) · [How it works](#how-it-works) · [Studies](#studies--benchmarks) · [Contribute](#contribute) · [Why this exists](docs/why.md) · [The idea in three minutes](https://provedrules.com/the-idea) · [The essays](https://provedrules.com/writing/the-accumulation-of-intelligence)

Every rule in this library is written from primary legislation, FCA Handbook instruments, or payment-scheme rules as a small program with switchable legal readings where the wording admits more than one interpretation. Claims about each rule are proved in [Bend 2](https://bend-lang.com), rechecked by a kernel proved correct in [Lean](https://lean-lang.org), and built into plain, hash-pinned JavaScript modules that run locally in Node, browsers, batch pipelines, or behind any AI assistant over MCP.

**Name the judgements. Calculate the rest.** The AI handles the conversation; the proved rule decides.

> [!IMPORTANT]
> Nothing in this repository is legal advice, and nothing here decides anyone's case. Formal proofs verify that each rule keeps its claims under the stated readings, not that a court or tribunal would read the source that way. Every open reading is listed on each rule's page and open to challenge. Try the rules in your browser with zero data leaving your machine at [provedrules.com](https://provedrules.com/).

## The library

All 10 rules are **Proved** (proofs in Bend 2, rechecked by a kernel proved sound in Lean 4) and open for specialist review ([reviewers wanted](https://github.com/James-AdaptIntel/proved-rules/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22+Wanted)).

| Rule | Area | Source | Claims | Examples | Mutants | Challenges |
|---|---|---|---:|---:|---:|---:|
| [Copyright duration](rules/cdpa_duration/) · [Try ↗](https://provedrules.com/copyright) | Copyright | CDPA 1988, s. 12 | 34 | 39 | 15 | [15](rules/cdpa_duration/challenges.json) |
| [Carer's Allowance earnings](rules/carers_allowance_earnings/) · [Try ↗](https://provedrules.com/carers-allowance) | Benefits | 1976 Reg. 8 & 1996 Regs. 5–8 | 58 | 92 | 34 | [27](rules/carers_allowance_earnings/challenges.json) |
| [Faster Payments APP scams](rules/app_scam_reimbursement/) · [Try ↗](https://provedrules.com/app-scams) | Money and consumer rights | Pay.UK Sch. 4 & PSR SR1 | 205 | 112 | 89 | [76](rules/app_scam_reimbursement/challenges.json) *(1 open)* |
| [CHAPS APP scams](rules/chaps_scam_reimbursement/) · [Try ↗](https://provedrules.com/app-scams) | Money and consumer rights | BoE CHAPS Annex A | 79 | 36 | 31 | [34](rules/chaps_scam_reimbursement/challenges.json) |
| [APP scam deadlines](rules/app_scam_deadlines/) · [Try ↗](https://provedrules.com/app-scams) | Money and consumer rights | Pay.UK Sch. 4 r. 3.3, 4.5–4.9, 5.7 | 68 | 36 | 45 | [31](rules/app_scam_deadlines/challenges.json) *(1 open)* |
| [APP scam scope](rules/app_scam_scope/) · [Try ↗](https://provedrules.com/app-scams) | Money and consumer rights | Pay.UK Sch. 4 & PSR SD20 | 106 | 39 | 46 | [52](rules/app_scam_scope/challenges.json) |
| [Section 75 lender liability](rules/section_75_cca/) | Money and consumer rights | CCA 1974, ss. 75 & 75A | 124 | 60 | 50 | [48](rules/section_75_cca/challenges.json) *(3 open)* |
| [Motor finance redress](rules/motor_finance_redress/) · [Try ↗](https://provedrules.com/motor-finance) | Money and consumer rights | FCA CONRED 5 & 6 | 312 | 157 | 152 | [110](rules/motor_finance_redress/challenges.json) *(2 open)* |
| [EU / EIB record disposition](rules/eu_record_disposition/) · [Try ↗](https://provedrules.com/eu-record-disposition) | EU institutions and records | Reg. (EU) 2018/1725 & 354/83 | 34 | 30 | 23 | [11](rules/eu_record_disposition/challenges.json) *(3 open)* |
| [UK MiFIR / FCA MAR 14 scope](rules/uk_transaction_reporting_scope/) · [Try ↗](https://provedrules.com/uk-transaction-reporting-scope) | Money and consumer rights | UK MiFIR Art. 26(2), PS26/15, MAR 14 | 70 | 49 | 36 | [13](rules/uk_transaction_reporting_scope/challenges.json) |
| **Total (10 rules)** | | | **1,090** | **650** | **521** | **417** |

- **Claims / Examples / Mutants:** `LAWS.bend` claims proved for every case or single cases, hand-worked `examples.json` edge cases, and deliberate `mistakes.py` errors (all 521 refused by both the proofs and examples).
- **Challenges & Review:** Every attempt to break a rule is logged in its `challenges.json`, whether the rule changed or held; totals by outcome and by boundary are in [`docs/assurance-register.json`](docs/assurance-register.json). **Proved** means all automated checks pass; **Reviewed** is earned once an independent specialist checks the listed readings (none yet: see open issues).

## Quickstart

### Call from JavaScript / Node

```bash
npm install proved-rules
```

```js
import { run } from 'proved-rules';

const facts = {
  work: { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null },
  authors: [{ known_from: 1990, died: 2000, uk_national: true }],
};
const result = await run('cdpa_duration', facts);
console.log(result.answer, result.status, result.caution);
// { expires_end_of: 2070 } 'proved' '...'
```

Every `run(name, facts)` call verifies `<rule>.mjs` against its recorded `<rule>.mjs.sha256` before executing and returns `answer`, `status`, `caution`, `sources`, review dates, exclusions, and SHA-256 digests (`module_sha256` for `<rule>.mjs`, `wrapper_sha256` for `run_model.mjs`, and `rule_json_sha256` for `rule.json`; `RuleInputError` on invalid facts). `list()` returns available rule names and `describe(name)` returns a rule's `rule.json` plus those three digests. The hash check catches a module that has changed since it was checked. It is not protection against a replaced package, because whoever replaces the module can replace the recorded hash beside it: see [what the runtime check is for](docs/assurance-boundary.md#what-the-runtime-check-is-for). To check that an installed package is the one built from this repository, run `npm audit signatures` (version 0.3.2 onwards).

### Give the rules to an AI assistant (MCP)

Start the zero-dependency local MCP server (`npx -y proved-rules`, or `node mcp/server.mjs` from a clone):

```json
{
  "mcpServers": {
    "proved-rules": {
      "command": "npx",
      "args": ["-y", "proved-rules"]
    }
  }
}
```

It runs over stdio with zero data egress, speaks MCP revisions `2024-11-05` through `2026-07-28`, and exposes each rule as a tool plus its readings and exclusions as resources. See [mcp/README.md](mcp/README.md) for assistant integration guidance.

<details>
<summary>Browser usage &amp; JSONL batch streaming</summary>

In a browser, import `list`, `describe`, and `run` from `browser.mjs` (the package's `browser` export condition). It lazy-loads a rule's `run_model.mjs` and `<rule>.mjs` only after validating facts, and carries the build-time `module_sha256`, `wrapper_sha256`, and `rule_json_sha256` digests pinned by `check.py` (serve files unchanged from a passing commit; bundlers should ignore `node:fs` and `node:url`, which are only imported in CLI mode).

```js
import { run } from './proved-rules/browser.mjs';
```

To stream JSONL records locally across a single rule:

```bash
node lib/batch.mjs uk_transaction_reporting_scope < records.jsonl
```

</details>

## How it works

```mermaid
flowchart LR
  S["Written source\n(legislation, FCA, scheme)"] --> M["MODEL.bend + LAWS.bend\n(rule + stated readings)"]
  M --> P["Bend 2 + Lean 4 kernel\n(PROOF.bend + base/)"]
  P --> JS["Hash-pinned .mjs\n(Node, browser, batch, MCP)"]
```

### How it is checked

| Verification layer | What it checks | Where it lives |
|---|---|---|
| **Machine proofs** | Every claim in `LAWS.bend` holds across all inputs or specified cases, rechecked by BendTT, a small kernel proved sound in Lean 4. The proofs are about the Bend model; the rule itself is not written in Lean | `MODEL.bend`, `LAWS.bend`, `PROOF.bend`, `base/` |
| **Traced figures** | Every number and comparison in `MODEL.bend` is set against the words it comes from (the figure as written, the unit the code counts in, and the comparison the words give, so that "exceeded" is strictly greater), or allowed with a stated reason; each line the source draws has worked examples at it and either side, or a reason why not | `figures.json`, `check_figures.py` |
| **Worked examples & mutants** | Edge-case answers match the text; deliberate mistakes break the named proof and fail an example (all 521 refused) | `examples.json`, `mistakes.py` |
| **Listed readings & review** | Plain-English choices where wording is ambiguous, challenged by models from other makers, with each finding checked before it counts | Each rule's `README.md`, `reviews/`, `challenges.json` |
| **Weekly quotation watch** | Scheduled check verifies every quoted passage word-for-word against its live source | `check_quotations.py`, `sources.json` |
| **Assurance register** | Generated from each rule's files: universal claims, single-case claims, worked examples and planted mistakes counted apart; challenges by boundary; SHA-256 identity; what is stated, enforced and proved at each of the seven boundaries | `rules/<rule>/assurance.json`, [`docs/assurance-register.json`](docs/assurance-register.json) |

**How a rule is attacked.** No single model's answer is trusted, including the answer of the model that helped write the rule. The checks are arranged so that models disagree, and so that every disagreement is settled by something that is not a model: the words of the source, a case that runs, or the proof kernel.

- **A different maker reviews.** The rule, its claims, its worked examples and its sources go to a model from a different maker with a fixed brief, [CHALLENGE_PROMPT.md](CHALLENGE_PROMPT.md): find a concrete case where the rule gives one answer and the source another, a reading the page does not own up to, or a mistake the claims would not catch. Anyone can run the same brief.
- **Nothing a reviewer says counts until it is checked.** Each finding is run as a case or read against the verbatim text before anything changes. Where the rule was right, the challenge is logged as `held`, with the provision or the line that refutes it.
- **Generated cases, in volume.** Every rule is run against more than 4,000 random, malformed and edge cases on every push (`tests/random.test.mjs`).
- **How new rules are built.** Worked examples are written from the wording before the program exists. A second implementation is written from the sources alone, without sight of the program, and the two are compared over thousands of random cases. `uk_transaction_reporting_scope` has this second implementation (`oracle.py`, `differential.py`); the nine earlier rules predate it.
- **It stops, and says where.** After a fix the reviewer gets a confirming pass. What is still unsettled is logged as `open`, for a specialist. No model can mark a rule as reviewed: `reviewed_by` stays `null` until a qualified person has checked the readings.

A rule's name stays tied to one version of its source. Figure updates (such as annual limits) are supplied as inputs or period entries; legislative text changes become a new rule while keeping the old rule callable with a pointer in its `caution`. For the full argument on why proofs verify readings rather than legal truth, see [Why Proved Rules exists](docs/why.md) and the [Assurance boundary](docs/assurance-boundary.md).

<details>
<summary>Verify locally with Bend 2 and Lean 4</summary>

Requires [Bend](https://bend-lang.com) **2.0.41**, Node 18+, Python with `pytest`, and Lean **4.34.0** (for the second checker). On macOS:

```bash
brew install bend node elan-init
elan toolchain install leanprover/lean4:v4.34.0
python3 -m pip install pytest
```

If `bend version` is newer than `2.0.41`, see [Getting the right Bend](CONTRIBUTING.md#getting-the-right-bend). From the repository root:

```bash
python3 check.py                              # check all rules (first Lean kernel build ~1 min)
python3 check.py rules/cdpa_duration --no-verdict  # check one rule without Lean
node rules/cdpa_duration/run_model.mjs rules/cdpa_duration/examples.json
```

</details>

## Studies & benchmarks

Whole-book synthetic audits and throughput benchmarks live under [`studies/`](studies/README.md).

| Study | Scope | Headline result | Link |
|---|---|---|---|
| **UK MiFIR & FCA MAR 14 blotter** | 10,000-trade synthetic blotter (`seed 2026`), 4-stage pipeline, 9 reading switches | `995` MW65 missed reports, `1,510` unnecessary reports, `816` EU-listed UK-share options shifting Limb A → Limb B on 3 Apr 2028 | [studies/mifir_blotter](studies/mifir_blotter/README.md) · [Walkthrough ↗](https://provedrules.com/uk-transaction-reporting-pipeline) |
| **FCA FIRDS UK underlyings (`2026-12-12`)** | `5,136,685` FCA FIRDS records + `2,893` ISO MICs | `64,584` `GB%` decomposed (`19,890` single + `44,198` index + `496` basket); `478,111` active `XEUR` options across `631` UK-venue underlyings (`95.9%` non-`GB`) | [studies/firds_uk_underlying_001](studies/firds_uk_underlying_001/README.md) · [Research Note 001 ↗](https://provedrules.com/research/firds-uk-underlyings) · [Zenodo DOI ↗](https://doi.org/10.5281/zenodo.25153156) · [SSRN ↗](https://ssrn.com/abstract=7821958) |
| **Motor finance redress book** | 10,000 synthetic CONRED 5 & 6 agreements across Upper Tribunal switches | Individual switches move total redress from £9.57m down to £5.24m (−45.2%) or up to £14.94m (+56.2%) | [studies/motor_finance_book](studies/motor_finance_book/SENSITIVITY.md) |
| **32-core batch speed** | `lib/batch.mjs` on synthetic normalised JSONL inputs across 8 benchmarked rules | 3s–4.7m per 1M rows on 32 vCPUs (`50,300/s` MiFIR, `131,715/s` EU disposition, `259/s` motor finance on 1 vCPU) | [studies/speed/speed.json](studies/speed/speed.json) |

## Contribute

One shared, checked library is more useful than separate copies:

- **Try to break a rule:** Give [CHALLENGE_PROMPT.md](CHALLENGE_PROMPT.md), a rule's page, and its source to any model, then [submit a concrete counterexample](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md). Every challenge is logged in `challenges.json`, whether the rule changes or holds.
- **Add a rule:** Pick a track from [WISHLIST.md](WISHLIST.md), open an issue to claim it, and follow [CONTRIBUTING.md](CONTRIBUTING.md) for the required files, readings, proofs, and checks. `python3 check.py` runs all checks locally and on every PR.
- **Review legal readings:** No code required. Read the numbered readings in any rule's `README.md` and [flag an error](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md) or [suggest a rule](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=suggest-a-rule.md).
- **Use the modules:** Run them in your product, advice workflow, or test suite under the MIT licence.

## About, licence & sources

Built by [Adaptive Intelligence](https://www.adaptiveintelligence.tech) (Oxford), prompted by [Lexifina's work](https://lexifina.com/blog/logical-errors-in-us-law) on US federal law, and used in production at TrackForge. To have private commercial, insurance, or regulatory rules proved and run against your own records, [get in touch](https://provedrules.com/contact).

Code and commentary are licensed under the [MIT licence](LICENSE). Quoted primary materials remain under their respective terms:

- UK legislation from `legislation.gov.uk`: Crown copyright ([Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)).
- FCA Handbook instruments and publications (`PS26/15`, `CP26/34`, Market Watch 65 & 70, `FCA 2026/52`, `CONRED 5`, `CONRED 6`, `PS26/3`): FCA copyright (see [NOTICE](NOTICE)).
- EU legislation (`EUR-Lex`), Pay.UK, Bank of England, and EIB materials: cited in each rule folder.
