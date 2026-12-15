# Contributing a rule

This library holds UK, EU and financial regulatory rules written as small programs, with statements about each one proved by machine. Published rules are listed on the [front page](README.md). Every submission must meet the acceptance requirements below and pass the automated verification suite.

**Not writing code?** Skip to [Help without writing code](#help-without-writing-code).

## Required rule files

Each rule lives in one folder under `rules/`, named in lower case with underscores, containing:

| File | Requirement |
|---|---|
| `README.md` | Exact source quotations with links and read date, numbered reading choices, assumed facts, exclusions (`not_covered`), plain-English summary of each claim, and non-advice disclaimer |
| `MODEL.bend` | Pure rule function from facts to an answer |
| `LAWS.bend` | Formal claims about the rule that must hold in every case or stated single cases |
| `PROOF.bend` | Machine-checked proofs of every claim in `LAWS.bend`, importing shared lemmas from `base/` |
| `examples.json` | At least 15 hand-worked cases derived from the source wording, each with expected answer and provision |
| `rule.json` | Machine-readable specification: question, `status`, `caution`, `sources`, `checked_on`, `review_by`, `not_covered`, and `input`/`output` schemas |
| `run_model.mjs` | Wrapper exporting `run(facts)` that validates facts, invokes the built module, and returns the formatted answer |
| `test_model.py` | `pytest` suite running all cases in `examples.json` against `run_model.mjs` |
| `mistakes.py` | `MUTANTS` list of deliberate errors, each naming the claim in `LAWS.bend` it falsifies |
| `build.sh` | Builds `<name>.mjs` from `MODEL.bend` and writes `<name>.mjs.sha256` |
| `<name>.mjs`, `<name>.mjs.sha256` | Compiled JavaScript module and SHA-256 manifest pinning source and shared dependencies |
| `reviews/` | At least one `.md` file recording the independent second-model challenge prompt, verbatim response, and resolution of each finding |
| `challenges.json` | Structured challenge log (`rule` name and sequential `challenges` entries) |
| `sources.json` | Source URLs, read date, SHA-256 hashes, and `not_quotations` exclusions (required for source-watch checks) |

See [`rules/cdpa_duration/`](rules/cdpa_duration/) as the canonical reference structure.

## Toolchain setup

Verification requires [Bend](https://bend-lang.com) **2.0.41**, Node 18+, Python with `pytest`, and Lean **4.34.0** (for the second-checker kernel). On macOS:

```bash
brew install bend node elan-init
elan toolchain install leanprover/lean4:v4.34.0
python3 -m pip install pytest
```

### Getting the right Bend

Homebrew installs the latest Bend and keeps no earlier version. Check `bend version`; if it does not report `2.0.41`, install and prepend tag `v2.0.41` (matching CI):

```bash
brew install bun
git clone --depth 1 --branch v2.0.41 https://github.com/bendlang/bend.git ~/bend-2.0.41
mkdir -p ~/bend-2.0.41/bin
printf '#!/bin/sh\nBEND_NO_TELEMETRY=1 exec "%s" "%s" "$@"\n' "$(brew --prefix bun)/bin/bun" "$HOME/bend-2.0.41/bend2/main.ts" > ~/bend-2.0.41/bin/bend
chmod +x ~/bend-2.0.41/bin/bend
export PATH="$HOME/bend-2.0.41/bin:$PATH"
```

Verify the baseline before making changes:

```bash
python3 check.py
```

## Acceptance specification

### 1. Scope and claim tracking

Pick a bounded provision, schedule, or scheme from [WISHLIST.md](WISHLIST.md) (or propose a new one) where the source is public, inputs are concrete (dates, amounts, counts, booleans), and calculation errors have material consequences. Open an issue to claim it so work is not duplicated. State omitted provisions and edge regimes explicitly rather than leaving silent gaps.

### 2. Readings, exclusions, and source quotations (`README.md` & `sources.json`)

The rule's `README.md` must document before code review:

- **Quoted source text**, with links and the date read. Quote only text you are licensed to reproduce (e.g. Crown copyright under the Open Government Licence, or short operative passages with links where not under an open licence).
- **Numbered reading choices** for every ambiguity in the wording, stating the reading adopted and what alternative readings would change. See [the copyright readings](rules/cdpa_duration/README.md#which-reading-this-takes), [the earnings readings](rules/carers_allowance_earnings/README.md#readings-taken-and-the-other-readings), and [the reimbursement readings](rules/app_scam_reimbursement/README.md#readings-taken-and-the-other-readings).
- **Facts assumed as inputs** (matters of judgement or external classification supplied by the caller).
- **Exclusions** (`not_covered`) and a plain statement that the rule is not legal advice and decides no one's case.

Put verbatim source quotations—and nothing else—in double quotation marks (`"..."`). For rules with `sources.json`, run:

```bash
python3 check_quotations.py rules/your_rule
```

This fetches each source (requiring `pdftotext` for PDFs; pass `--sources <dir>` if a publisher blocks automated fetches), verifies every double-quoted string in `README.md`, `rule.json`, `examples.json`, and `.bend` comments word for word, and checks hashes against `sources.json`. Run with `--record` to write source hashes and read date. Any non-quotation string in double quotes (such as an input name) must be listed under `not_quotations` in `sources.json`. See [When a source changes](#when-a-source-changes).

### 3. Model, claims, and proofs (`MODEL.bend`, `LAWS.bend`, `PROOF.bend`)

- **`MODEL.bend`:** Implement the rule as a pure function from facts to an answer, structured close to the source wording.
- **`LAWS.bend`:** State properties that must hold across all cases (or explicit edge cases): boundary limits, order invariance, monotonicity/direction, bounds, and one claim per operative statutory/scheme requirement. Write expected constants directly in `LAWS.bend`; do not import them from `MODEL.bend`.
- **`PROOF.bend`:** Prove every claim in `LAWS.bend`. Definitions marked `@unsafe` are rejected anywhere in a rule or `base/`. Both `bend PROOF.bend` and `bend PROOF.bend --verdict` (Lean kernel recheck) must pass.
- **Shared `base/` infrastructure:** Import shared lemmas and calendar logic from `base/` (`../../base/NAT.bend`, `../../base/BOOL.bend`, `../../base/DATE.bend`) rather than duplicating them. Add to `base/` only when a second rule needs the function or lemma (with corresponding claims, proofs, and planted mistakes checked via `python3 check.py base`); rule-specific helpers belong in that rule's `PROOF.bend`.
- **Dependency hashing and rebuilds:** Every `base/` or neighbouring rule file imported by `MODEL.bend` must be hashed in `build.sh`'s `shasum` line (see `rules/chaps_scam_reimbursement/build.sh`) so stale builds are detected. Any change to `base/DATE.bend` requires rebuilding and checking every dependent rule (`grep -l "base/DATE.bend" rules/*/MODEL.bend rules/*/build.sh`); any change to `NAT.bend` or `BOOL.bend` requires a full `python3 check.py` run.

### 4. Worked examples and wrapper (`examples.json`, `run_model.mjs`, `test_model.py`)

- Provide at least **15 cases** in `examples.json` worked from the source text (not from `MODEL.bend`), noting the governing provision and targeting boundary conditions (exact limits, day before/after, empty lists). Use invented or already public facts—never real personal data.
- `run_model.mjs` must export `run(facts)` returning the structured answer object; `test_model.py` must verify every case in `examples.json` against the built `.mjs` module.

### 5. Rule metadata and schema (`rule.json`)

`rule.json` must accurately describe the rule using only the schema keywords enforced by `lib/schema.mjs`:

- Required fields: `question`, `status` (`"proved"` until specialist review), `caution`, `sources` (with links), `checked_on`, `review_by`, `not_covered`, `input`, and `output` (plain-word property descriptions with units).
- **Figures on file:** Statutory/scheme figures (rates, caps, bank holidays) should be caller inputs unless held on file in `MODEL.bend` for a stated period with source and read date. If held on file with fallback, mark `"used_when_left_out": true` in `figures_on_file`, omit the input from `required`, refuse cases outside covered periods, let caller-supplied values override the stored figure, disclose in the output which figure was used and whether it was given or on file, and include claims and mutants covering both default-on-file equivalence and out-of-period refusal. Figures listed in `figures_on_file` without `"used_when_left_out": true` remain required caller inputs.
- **Supersession fields:** When replacing a rule whose wording changed, use `in_force_to`, `superseded_by`, and `in_force_from` as specified in [When a source changes](#when-a-source-changes).
- `check.py` enforces that `examples.json` inputs and outputs conform to `rule.json`; passing rules are automatically exposed via `index.mjs` and `mcp/server.mjs`.

### 6. Planted mistakes (`mistakes.py`)

`mistakes.py` must define `MUTANTS` containing deliberate single-site faults (at least 10 recommended): `(name, old_text, new_text, claim_name)`. If the built output differs in shape from `examples.json`, define `as_worked(answer)`. Run:

```bash
python3 mutation_check.py rules/your_rule
```

Every mutant must satisfy all three criteria:
1. `bend PROOF.bend` refuses the mutated model.
2. The named claim in `LAWS.bend` fails on its own (checked by isolating that claim's proof and its dependencies while leaving other claims open).
3. At least one worked example in `examples.json` changes its output.

Use `python3 mutation_check.py rules/your_rule --suggest` to inspect which claims a mutant breaks on its own; note that breaking a proof is not equivalent to falsifying a claim if a numeric change only invalidates the proof script, so document the reading if relevant.

Keep planted numeric literals small: `bend` expands natural numbers in unary, and `tests/test_check.py` rejects any mutant containing a `...n` literal of `3000` or greater (and any `.bend` literal above `5000`). Any proof run that crashes or overflows without a clean refusal or pass fails the check.

### 7. Independent review record (`reviews/` and `challenges.json`)

Every rule must include an independent critique produced by a different model family than the one used to author the rule, testing whether the code departs from the source wording, what assumptions are undisclosed, and what edge cases are missing:

- Save the exact prompt and verbatim response in `reviews/`, plus `reviews/README.md` documenting what was done for every finding (including rejected findings and why they were rejected).
- Seed `challenges.json` with one entry per finding recording whether the rule `changed` or `held`, and the `boundary` the finding is filed against (see [How a challenge is handled](#how-a-challenge-is-handled)).

### 8. Local build and full verification

Run the build script and full checker from the repository root:

```bash
./rules/your_rule/build.sh
python3 check.py rules/your_rule
```

`check.py` verifies required files, `rule.json` schema and example conformance, absence of `@unsafe`, Bend proofs, Lean `--verdict` kernel recheck, reproducible `.mjs` build and `.sha256` digests, `test_model.py`, `mutation_check.py`, `challenges.json`, front-page counts, `browser.mjs` currency, and Node/Python test suites. (`--no-verdict` may be used locally if Lean is absent; CI always runs the Lean kernel check.)

### 9. Pull request requirements

Add a row to the library table in [README.md](README.md) (with `Area` matching a track in [WISHLIST.md](WISHLIST.md), `Source`, `Claims`, `Examples`, `Mutants`, and `Challenges` link) and update the `Total` row before opening a PR.

- All CI checks (`check.py`, including Lean kernel recheck) must pass before merge.
- Maintainers review the source readings, plain-English claim summaries, and `reviews/` record.
- Merged rules enter as **Proved**, and advance to **Reviewed** once an independent specialist checks the listed readings (target: two independent specialist reviews).
- Commit messages and PR descriptions must not contain Claude co-author or `"Generated with Claude Code"` trailers (`python3 tools/check_commit_messages.py --install` checks locally).
- Contributions are submitted under the [MIT licence](LICENSE).

## What gets merged

- Public, linked, accurately quoted source.
- Complete numbered list of reading choices and explicit statement of exclusions (`not_covered`).
- Green `python3 check.py rules/your_rule` including Lean kernel `--verdict`.
- Every mutant caught by `bend PROOF.bend`, by its named claim alone, and by `examples.json`.
- Complete `reviews/` record including rejected findings, and initial `challenges.json`.
- Clear disclaimer that the rule is not legal advice and decides no one's case.

## How a challenge is handled

Concrete cases submitted against a rule are executed against the built module, checked against the quoted source, and logged in `challenges.json` with `date`, `from`, `using`, `challenge`, `outcome`, `done`, and `boundary`:

- **Changed (`changed`):** The rule, claims, or documentation are corrected, the counterexample is added to `examples.json`, and any missing claim or mutant is added so the fault class is caught going forward.
- **Held (`held`):** The rule stands for the documented reading or stated exclusion. If the reading itself is genuinely in doubt for a specialist, the entry remains `open` until resolved.

`boundary` names where the fault alleged sits, one of seven: `interpretation` (what the wording means), `factual` (what has been established about the case), `authority` (who may adopt a finding), `computational` (what the model computes from facts and readings), `proof` (what the claims, proofs, mutants and examples establish), `implementation` (whether the built module, wrapper and schema keep the model), or `execution` (batch, browser, MCP, website and how answers reach users). Add `secondary_boundaries` (a list) only when a challenge genuinely alleges a fault at a second boundary. `check.py` rejects any other value, and `python3 tools/build_assurance_register.py` then regenerates the rule's `assurance.json`.

Reports that tested a rule without finding a defect are logged as `held` only if they list the concrete cases tested; general commentary without a test case is not logged.

`from` and `using` record who raised a challenge and with what, where that was noted at the time. For the earliest rules much of the review work was passed by hand from one model to another and was not attributed, so those two fields are incomplete. Count challenges and outcomes from the log; do not count reviewers from it.

## When a source changes

Every Monday, [`watch-sources.yml`](.github/workflows/watch-sources.yml) runs `python3 check_quotations.py --watch report.md` across all rules with `sources.json`, comparing `<main>` (plus Payment Systems Regulator title blocks) or `<div id="content">` on `legislation.gov.uk` (or the full document otherwise). Unreachable publishers are listed separately and not flagged as changes. The watch supplements—but does not replace—the periodic `review_by` date.

When a source changes, classify the change into one of three cases:

- **Editorial / non-operative change:** Re-record hashes with `python3 check_quotations.py rules/your_rule --record`, update `checked_on`, and explain in the PR why the rule is unaffected.
- **Figure-only change:** Keep the same rule name. If the figure is caller-supplied, no code change is needed. If held on file in `MODEL.bend`, add the new figure for its effective period (preserving historical periods), add claims and mutants for the new period, and update `figures_on_file`, `README.md`, current-figure examples, and `sources.json`.
- **Substantive wording change:** Do **not** edit the existing rule. Keep its folder intact so callers and historical cases remain reproducible, and add a new rule folder (e.g. `app_scam_reimbursement_2028`) meeting all requirements above.

Record rule replacement in `rule.json` using these three optional fields:

| Field | On which rule | Meaning |
|---|---|---|
| `in_force_to` | Old rule | Last day the old source version was in force (`YYYY-MM-DD`) |
| `superseded_by` | Old rule | Folder name of the replacement rule |
| `in_force_from` | New rule | First day the new source version was in force (`YYYY-MM-DD`) |

`check.py` / `lib/check_rule.mjs` validates that `superseded_by` names a different existing rule in `rules/`, requires `in_force_to` alongside `superseded_by`, and checks `YYYY-MM-DD` ordering (`in_force_from <= in_force_to`). Callers select the applicable version; superseded rules emit the pointer in `caution` and response metadata.

## Help without writing code

Non-coding contributions are welcome:

- **Try to break a rule.** Give [CHALLENGE_PROMPT.md](CHALLENGE_PROMPT.md) to a model of your choice with a rule's page and source, and [submit a concrete case](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md) (facts, rule output, source output, and quoted wording, with no real personal details).
- **Challenge a reading.** Open the same issue type if a listed reading is wrong or contradicted by a court or tribunal decision.
- **Suggest a rule.** [Open an issue](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=suggest-a-rule.md) naming the rule, source link, and impact; sample worked cases help contributors get started.
- **Review a rule.** Specialists willing to check a rule's numbered readings list can volunteer on an open review issue; specialist reviews move a rule from **Proved** to **Reviewed**.
