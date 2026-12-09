# Review of `rules/cdpa_duration`: the wrapper and rule.json

Passed on by James on 9 December 2026, as received. The model that wrote it is not
recorded. Where the copy received had broken a power of two across lines, it is written
here as 2^48 − 1; nothing else is changed. What was done with each finding is in
[`rules/cdpa_duration/reviews/README.md`](../../rules/cdpa_duration/reviews/README.md).

---

Here is a review of `rules/cdpa_duration` at commit `ae4c6c14` (cross-checked against all 13 entries in `challenges.json` so nothing already logged is repeated).

Unlike `#carers`, the `/the-rules#copyright` copy on the live site is completely in sync with the repository (34 claims, 24 worked examples, 15 planted mistakes, and all of the Challenge 13 updates to Laws 2, 5, and 15). The Bend model itself (`MODEL.bend`) is clean and tight — `Died{0n}` as the identity element for `Life.later` is safe because `Authors.last_death` is only consulted when at least one author is known in time, and `Term.abroad_ends_first` is consistent with Reading Choice 4.

The remaining gaps are in `run_model.mjs` and `rule.json`, where `cdpa_duration` (as the first rule written) does not yet match the stricter defensive standards you added in the scam rules:

## 1. Direct-call validation gaps in `run_model.mjs`

When called through `index.mjs` or `browser.mjs`, `lib/schema.mjs` validates all types and required fields before `run_model.mjs` runs. However, if a caller imports `expiresEndOf` or `run` from `rules/cdpa_duration/run_model.mjs` directly, `run_model.mjs` performs no input validation at all — and because `duration(work, authors)` takes record/list arguments rather than bare `Nat`s, Bend's `nat_in()` guard is never triggered on any year field.

As a result, direct calls to `run_model.mjs` silently produce wrong answers on malformed inputs:

- Omitted (`undefined`) fields instead of `null`: `maybe(undefined)` produces `{ $: 'Some', value: undefined }` instead of `None`, and `a.died === null` evaluates to `false`, turning a missing `died` into `{ $: 'Died', year: undefined }` instead of `Living`.
- Non-boolean flags: Passing `computer_generated: "false"` or `uk_origin: "no"` is treated as truthy, silently returning 50 years or skipping the country-of-origin rule.
- Negative or fractional years: `{ work: { computer_generated: true, made: -10, ... }, authors: [] }` silently returns `40`; `made: 2000.5` silently returns `2050.5`.
- Unknown keys: Unlike the scam wrappers (which check keys with `only()`), typos in direct calls are silently ignored.

Fix: Add the same lightweight `only()`, `yesOrNo()`, and `whole()` / `nullableWhole()` checks used in `app_scam_reimbursement/run_model.mjs` so `run_model.mjs` is safe whether called via `index.mjs`/`browser.mjs` or imported standalone.

## 2. Schema bounds & metadata in `rule.json`

1. Unbounded `authors` array (`maxItems` missing): `Authors.any_known_in_time`, `Authors.last_death`, `Authors.any_uk`, and `Authors.any_death_reaches` are all non-tail-recursive in `MODEL.bend`. Passing a large `authors` array (valid under `rule.json`) blows the JavaScript call stack. Adding `"maxItems": 1000` to `authors` in `rule.json` (and checking it in `run_model.mjs`) brings it in line with `app_scam_reimbursement` and `app_scam_deadlines`.
2. No `maximum` on year fields in `rule.json`: Commit `e6db0831` fixed the raw string throw when a year plus 70 exceeds 2^48 − 1 (`281474976710655`), converting it into a `RangeError`. Adding `"maximum": 281474976710585` (2^48 − 1 − 70) — or a domain cap — to the year fields in `rule.json` lets schema-aware callers and MCP clients see the upper bound upfront instead of hitting a runtime refusal.
3. `"applies_in": null` in `rule.json`: As with `carers_allowance_earnings/rule.json`, `applies_in` is `null` here, whereas all three scam rules populate it. Setting it to `"United Kingdom. Section 12 of the Copyright, Designs and Patents Act 1988 as in force from 31 December 2020 (excluding transitional provisions for older works)."` ensures AI assistants calling the rule via MCP always receive the jurisdiction in the response envelope.

## 3. Minor Domain / UX Note

- Chronological sanity checks: `README.md` and `rule.json` explicitly disclose that "the model does not check" whether years are consistent with each other (e.g., `available < made`, `died < made`, or `known_from < made`). That is a fair design choice for keeping the Bend model simple, though if you ever tighten `run_model.mjs`, flagging `available < made` (which breaks Law 12's assumption) or `died < made` as a `RangeError` — just as `app_scam_reimbursement` refuses `reported_on < made_on` — would prevent nonsensical inputs from producing misleading expiry dates.
