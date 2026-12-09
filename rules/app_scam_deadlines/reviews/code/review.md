### Findings

#### 1. Mutant 19 does not make its named claim false
- **Severity:** error
- **Where:** `mutation_check.py`, lines 155–160; `LAWS.bend`, lines 211–216
- **Finding:** The 19th planted mistake (`"a day that counts passed over"`) does not falsify its named claim `the_day_found_is_the_one_wanted`; that claim remains true of the mutated model, and `bend PROOF.bend` refuses it only because the proof's structure no longer matches.
- **Evidence:** Mutant 19 replaces `after(nth(rest, 1n+others))` with `after(nth(rest, 2n+others))` in `MODEL.bend` line 287. Because `2n+others` is never decremented, `nth(flags, wanted)` returns `0n` for every `wanted >= 2n`, and still returns `1n+place` only when `wanted == 1n` (finding the first `True`, where `counted(1n+place, flags) == 1n`). Thus the implication in `the_day_found_is_the_one_wanted` (`M.nth(flags, wanted) == 1n+place` implies `counted(1n+place, flags) == wanted`) still holds for all `flags`, `wanted`, and `place`.
- **Suggested change:** Either name a claim that the mutant actually makes false (such as `five_business_days_from_a_thursday`, where `pay_days` becomes `0n` instead of `7n`), or add a completeness law for `nth` (that if `wanted >= 1n` and `counted(length(flags), flags) >= wanted`, then `found(nth(flags, wanted)) == True{}`) and name that law.
- **Confidence:** high

---

#### 2. Claims reported near the end of 2199 cannot supply bank holidays in 2200
- **Severity:** gap
- **Where:** `run_model.mjs`, lines 28–39 and 66–70; `rule.json`, `not_covered` and `input.description`
- **Finding:** `assess` accepts `reported_on` up to `2199-12-31` and computes a `thirty_fifth_business_day` in 2200, but `date()` refuses any `bank_holidays` entry after `2199-12-31`, so callers cannot supply 2200 bank holidays for claims reported in late 2199.
- **Evidence:** Calling `run({ reported_on: '2199-12-31', bank_holidays: ['2200-01-01'] })` throws `RangeError: bank_holidays[0] must be from 2000-01-01 to 2199-12-31`, whereas `run({ reported_on: '2199-12-31', bank_holidays: [] })` returns `{ thirty_fifth_business_day: '2200-02-18', fifth_counted_day: '2200-01-07', time_limit: '2200-01-07', time_limit_is_the_fifth_counted_day: true }` (treating 1 January 2200 as a business day).
- **Suggested change:** Either allow `bank_holidays` dates up to `2200-12-31` (since `MODEL.bend` and `written()` already handle years >= 2200 without error) or cap `reported_on` and `contribution.notified_on` earlier in 2199 and document that cap in `rule.json`.
- **Confidence:** high

---

#### 3. No completeness law for `nth` in `LAWS.bend`
- **Severity:** gap
- **Where:** `LAWS.bend`, lines 202–222
- **Finding:** `the_day_found_counts` and `the_day_found_is_the_one_wanted` are both conditioned on `M.nth(flags, wanted) == 1n+place`, and there is no general law stating that `nth` actually finds a day whenever at least `wanted` days count.
- **Evidence:** A broken `nth` that returns `0n` for all `wanted >= 2n` (as in Mutant 19) satisfies every general law in `LAWS.bend` (only the concrete worked-case laws catch it).
- **Suggested change:** Add a general law stating that for `wanted >= 1n`, if `Nat.is_le(wanted, counted(length(flags), flags)) == True{}`, then `M.found(M.nth(flags, wanted)) == True{}`.
- **Confidence:** high

---

#### 4. `README.md` overstates what `LAWS.bend` proves about multiple requests
- **Severity:** gap
- **Where:** `README.md`, line 119; `LAWS.bend`, lines 148–156
- **Finding:** `README.md` states that it is proved that "the clock is stopped on a day **exactly when** one of them stops it", but `LAWS.bend` only proves the "if" direction (`the_clock_is_stopped_while_any_request_stops_it`), not the "only if" direction.
- **Evidence:** `the_clock_is_stopped_while_any_request_stops_it` proves `stopped_by(date, pause) == True{}` implies `stopped(date, together(before, pause <> after)) == True{}`. There is no law in `LAWS.bend` proving that if `stopped_by(date, p) == False{}` for every `p` in `pauses`, then `stopped(date, pauses) == False{}` (for example, a mutated `stopped` that always returns `True{}` for non-empty lists would still satisfy this law).
- **Suggested change:** Either add the converse law to `LAWS.bend` and `PROOF.bend`, or soften the sentence in `README.md` to "the clock is stopped on a day whenever any one of them stops it".
- **Confidence:** high

---

#### 5. Docstring in `test_model.py` misstates the number of century years tested
- **Severity:** gap
- **Where:** `test_model.py`, lines 289–293
- **Finding:** The docstring of `test_the_ends_of_february_and_of_the_year_to_2199` claims the test crosses "the three century years (2100 is not a leap year)", but the range 2032–2199 contains only one century year (2100).
- **Evidence:** `range(2032, 2200)` includes `2100` and no other multiple of 100; the filter `if date(year, month, day) <= date(2199, 11, 1) or month == 2` also excludes December 2199, so the test does not cross into 2200.
- **Suggested change:** Change "the three century years (2100 is not a leap year)" to "the century year 2100 (which is not a leap year)".
- **Confidence:** high

---

#### 6. Wrapper validation branches untested in `test_model.py`
- **Severity:** gap
- **Where:** `test_model.py`, `_spoilt_claims()` (lines 422–495); `run_model.mjs`, lines 31–102
- **Finding:** Several refusal paths in `run_model.mjs` have no test in `test_model.py`, including the `contribution_days` not-found refusal, dates after `2199-12-31`, non-leap-year `29 February` (`2025-02-29`, `2100-02-29`), wrong types (`null`, arrays, non-objects), and unknown or missing keys inside `information_requests` and `contribution`.
- **Evidence:** `_spoilt_claims()` tests 14 cases, none of which trigger `run_model.mjs` line 96 (`no fifth business day comes within 366 days of contribution.notified_on`), `value > LAST` (line 38), `only(...)` on `information_requests[i]` (line 74) or `contribution` (line 92), or non-object/non-array/null inputs.
- **Suggested change:** Add cases to `_spoilt_claims()` for `2200-01-01`, `2025-02-29`, `2100-02-29`, `null` for optional fields (`paid_on: null`, `answered_on: null`), unknown/missing keys in `information_requests[0]` and `contribution`, and a `bank_holidays` wall around `contribution.notified_on`.
- **Confidence:** high

---

#### 7. `_by_hand` shares the request/answer boundary reading with `MODEL.bend`
- **Severity:** gap
- **Where:** `test_model.py`, lines 139–144
- **Finding:** `_by_hand` independently re-implements the calendar and day-counting arithmetic using Python's `datetime`, but its `stopped(day)` predicate (`asked <= day and (answered is None or day < answered)`) encodes the exact same reading of request/answer boundary days as `MODEL.bend`'s `stopped_by`, so it cannot catch a reading mistake there.
- **Evidence:** `test_model.py` lines 139–144 match `MODEL.bend` line 232 (`Bool.and(no_later(requested, date), Bool.or(waiting, earlier(date, answered)))`). This is expected for a specification choice rather than an arithmetic bug, and is documented in `README.md`, but is noted here for completeness.
- **Suggested change:** No code change required; optionally note in `test_model.py`'s module docstring that `_by_hand` checks the arithmetic under the chosen reading, not the reading itself.
- **Confidence:** high

---

#### 8. Gaps in `mutation_check.py` coverage
- **Severity:** improvement
- **Where:** `mutation_check.py`, lines 46–198
- **Finding:** Several parts of `MODEL.bend` have no planted mutant: `either` returning `Nat.max` or always returning `close`, `earlier` having a wrong field comparison, and the `366n` search window in `close_days` / `contribution_days`.
- **Evidence:** None of the 29 entries in `MUTANTS` mutate `Nat.min(1n+days, close)` (`MODEL.bend` line 314), `earlier` (line 191), or `366n` (lines 298, 323).
- **Suggested change:** Add mutants for `Nat.min` -> `Nat.max` in `either` (falsifies `a_fifth_counted_day_by_then_is_the_time_limit`) and a broken `earlier` comparison (falsifies `the_day_of_a_request_answered_later_is_stopped` or `paid_the_day_after`).
- **Confidence:** high

---

#### 9. `assess()` computes `close_days` four times and `pay_days` twice per call
- **Severity:** improvement
- **Where:** `run_model.mjs`, lines 81–86; `MODEL.bend`, lines 304–318
- **Finding:** `assess()` calls `close_days`, `pay_days`, and `limit_days` separately, and `limit_days` recomputes both `pay_days` (which recomputes `close_days`) and `close_days`, doing four full 366-day scans per claim instead of one.
- **Evidence:** `run_model.mjs` lines 81–86 call `model['close_days']`, `model['pay_days']`, and `model['limit_days']`; `MODEL.bend` line 317 defines `limit_days` as `either(pay_days(...), close_days(...))`, and line 305 defines `pay_days` using `close_days(...)`.
- **Suggested change:** In `run_model.mjs` line 86, compute `const limit = model['either'](pay, close);` (which is already exported by `app_scam_deadlines.mjs`), cutting `close_days` calls from 4 to 2 and `pay_days` from 2 to 1.
- **Confidence:** high

---

#### 10. `build.sh` does not run `--verdict`, and `rule.json` omits `maxItems`
- **Severity:** improvement
- **Where:** `build.sh`, line 7; `rule.json`, `input.properties.bank_holidays` and `information_requests`
- **Finding:** `build.sh` runs `bend PROOF.bend` without `--verdict`, and `rule.json` documents the 400-holiday and 100-request limits only in prose `description` fields rather than JSON Schema `maxItems`.
- **Evidence:** `build.sh` line 7 is `bend PROOF.bend`; `rule.json` has `"type": "array"` without `"maxItems": 400` / `"maxItems": 100`.
- **Suggested change:** Add `"maxItems": 400` and `"maxItems": 100` to `rule.json` so schema validators enforce the same limits as `run_model.mjs`.
- **Confidence:** high

---

### Things I could not check
- Running `bend MODEL.bend --check-only`, `bend PROOF.bend`, `bend PROOF.bend --verdict`, `pytest`, `mutation_check.py`, or `node run_model.mjs` (no execution environment).
- Verifying the SHA-256 digests in `app_scam_deadlines.mjs.sha256` against the packet bytes, or verifying that `app_scam_deadlines.mjs` is byte-for-byte identical to the output of Bend 2.0.40 on `MODEL.bend`.
- Checking `../app_scam_reimbursement/NAT.bend`, `sources.json`, `challenges.json`, or `check.py` (not in the packet).

### What is sound
- **Date parsing in `run_model.mjs`:** Uses `Date.UTC(2000, month - 1, day)` followed by `setUTCFullYear(year)` and round-trip checks on UTC year/month/day; this is immune to local time zones and correctly rejects impossible dates including `2025-02-29` and `2100-02-29` while accepting `2024-02-29`.
- **Calendar and counting logic in `MODEL.bend`:** `leap`, `month_length`, `eve`, `weekday`, `tomorrow`, `ahead`, `flags`, `after`, `nth`, `close_days`, `pay_days`, `either`, `limit_days`, `contribution_days`, and `in_time` match their comments with no off-by-one errors; `0n` (not found) is guarded by `model['found']` in `run_model.mjs` before `ahead` or `in_time` is called.
- **Recursion depth in `app_scam_deadlines.mjs`:** Maximum call stack depth under the wrapper's limits (`year <= 199`, `holidays <= 400`, `pauses <= 100`, `days <= 366`) is under ~800 frames (`flags` + `listed` <= 766; `eve` + `shift` <= 565; `ahead` is compiled to a `for (;;)` loop), well within Node's stack limit.
- **Worked examples in `examples.json`:** 15 cases (Cases 1–11, 14, 17, 18, and 23) were recounted by hand against the default UK bank holiday list; all expected dates, flags, and `working` texts are accurate.
- **Mutants 1–18 and 20–29 in `mutation_check.py`:** Each of these 28 mutants genuinely falsifies its named claim in `LAWS.bend`.
- **Privacy and hygiene:** No personal names, email addresses, local file paths, secrets, or references to how the files were produced appear anywhere in the packet.
