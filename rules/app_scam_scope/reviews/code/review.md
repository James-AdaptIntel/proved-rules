### 1. `LAWS.bend` does not prove that combining codes across payments is disjunction: `XOR` on 9 of the 10 codes satisfies all 93 laws and all 29 worked examples

- **Severity**: error
- **Where**: `LAWS.bend` lines 1143–1148, 1186–1191, 1219–1224; `README.md` lines 219, 223, 229; `examples.json` (all 29 cases)
- **Finding**: `LAWS.bend` never specifies what `M.both` does, instead using `M.both` and `M.every_code` directly in the claim-code laws. Consequently, the README's claims that a rejected claim has "every code of its payments" and that "each payment adds its own codes, wherever it is listed, and no others" are not proved for 9 of the 10 codes (`i, ii, iii, iv, v, vii, viii, ix, x`).
- **Evidence**:
  In `LAWS.bend`:
  ```bend
  law its_codes_are_every_code_of_its_payments: ...
    {M.claim_codes(consumer, assessed, payments) == M.every_code(consumer, payments) : M.Codes}
  law a_rejected_claim_has_every_code_of_its_payments: ...
    {M.claim_codes(consumer, True{}, payments) == M.every_code(consumer, payments) : M.Codes}
  law each_payment_adds_its_own_codes_wherever_it_is_listed: ...
    {M.every_code(consumer, followed(before, payment <> after)) == M.both(M.codes(consumer, payment), M.every_code(consumer, followed(before, after))) : M.Codes}
  ```
  Replace `Bool.or` with `xor` (`a != b`) in `MODEL.bend` line 190 (`M.both`) for all slots except `vi` (`a6, b6`):
  - Every `code_i`..`code_x` law (`LAWS.bend` lines 553–723) and `failures_the_cdrs_names_no_code_for_give_none` (line 727) only call `M.codes`, where `test_codes` and `ground_codes` are disjoint on every slot (one operand is always `False{}`), so `xor` equals `or`.
  - `each_payment_adds_its_own_codes_wherever_it_is_listed` (line 1219) and `however_the_payments_are_listed_the_codes_are_the_same` (line 1248) only need `M.both` to be associative and commutative, which `xor` is.
  - `and_is_rejected_with_code_vi` (line 1234) only checks slot `vi`.
  - None of the 7 particular claims (`LAWS.bend` lines 1285–1314) and none of the 29 cases in `examples.json` (only cases 9, 26, 27, 29 have multiple payments, and all have disjoint codes per payment) has two payments sharing a reason code.
  - Concrete input against that mutated model: an individual's claim with two payments both made on `2024-10-06`. All 93 laws remain provably true and all 29 worked examples pass, yet the model returns `claim: "no_payment_in_scope", cdrs_reason_codes: []` instead of `["i"]`.
- **Suggested change**: Define `both_codes(a, b)` independently in `LAWS.bend` using `Bool.or` on all ten slots (or add a law `{M.both(a, b) == both_codes(a, b) : M.Codes}` / per-code laws `code_k(M.both(a, b)) == Bool.or(code_k(a), code_k(b))`), and state `each_payment_adds_its_own_codes_wherever_it_is_listed` using `both_codes`. Add a worked example in `examples.json` where two payments share a reason code (e.g., two payments before 7 October 2024).
- **Confidence**: high

---

### 2. Importing `run_model.mjs` crashes with `ENOENT` when `process.argv[1]` is not an existing file, and running it via a symlink silently does nothing

- **Severity**: error
- **Where**: `run_model.mjs` lines 266–269
- **Finding**: Top-level CLI detection calls `realpathSync(process.argv[1])` without error handling and compares it against the unresolved `fileURLToPath(import.meta.url)`.
- **Evidence**:
  ```js
  if (globalThis.process?.argv?.[1]) {
    const { readFileSync, realpathSync } = await import('node:fs');
    const { fileURLToPath } = await import('node:url');
    if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
  ```
  - Concrete input 1: `node -e "import('./run_model.mjs').then(m => console.log(typeof m.run))" foo` sets `process.argv[1]` to `'foo'`; `realpathSync('foo')` throws an uncaught `ENOENT` during module load instead of importing `run_model.mjs`.
  - Concrete input 2: `ln -s run_model.mjs link.mjs && node link.mjs examples.json` yields `fileURLToPath(import.meta.url)` ending in `link.mjs` while `realpathSync(process.argv[1])` ends in `run_model.mjs`, so the equality is `false` and the command prints nothing and exits `0` instead of listing the 29 examples.
- **Suggested change**: Resolve both paths inside a `try/catch` that returns `false` if `realpathSync` fails:
  ```js
  let isMain = false;
  try {
    isMain = realpathSync(fileURLToPath(import.meta.url)) === realpathSync(process.argv[1]);
  } catch {}
  if (isMain) { ... }
  ```
- **Confidence**: high

---

### 3. `LAWS.bend` and `examples.json` leave a payer who is both a non-micro enterprise and an over-limit charity unconstrained

- **Severity**: gap
- **Where**: `LAWS.bend` lines 213–257; `examples.json` (all 29 cases)
- **Finding**: Every negative law for `M.consumer` sets the other optional category to `False{}`, so no law proves `M.consumer == False{}` when `enterprise` and `charity` are both `True{}` and both fail their thresholds. No worked example in `examples.json` includes both `enterprise` and `charity` at all.
- **Evidence**:
  In `LAWS.bend`:
  - Line 218 (`an_enterprise_of_ten_or_more_is_not_a_consumer`): `M.Payer{False{}, True{}, ..., False{}, income}`
  - Line 229 (`an_enterprise_over_2_million_on_both_figures_is_not_a_consumer`): `M.Payer{False{}, True{}, ..., False{}, income}`
  - Line 249 (`a_charity_of_1_million_or_more_is_not_a_consumer`): `M.Payer{False{}, False{}, ..., True{}, ...}`
  - Line 257 (`a_payer_who_is_none_of_the_three_is_not_a_consumer`): `M.Payer{False{}, False{}, ..., False{}, income}`
  If `MODEL.bend` line 72 is changed to append `Bool.or(..., Bool.and(enterprise, charity))`, all 93 laws remain provably true and all 29 worked examples pass. On input `{ payer: { individual: false, enterprise: { persons_employed: 50, annual_turnover_euro_cents: 500000000, annual_balance_sheet_euro_cents: 500000000 }, charity: { annual_income_pence: 200000000 } }, payments: [<valid payment>] }`, that model returns `payer_is_a_consumer: true` (`claim: "in_scope"`) instead of `false` (`"no_payment_in_scope"`).
- **Suggested change**: Generalise lines 213–249 (or add two laws with `individual = False{}, enterprise = True{}, charity = True{}, income = M.Millions{1n+more, left_over}` where either `persons = Nat.add(10n, more)` or both enterprise figures exceed €2m) to prove `M.consumer == False{}`. Add worked examples in `examples.json` for a payer with both `enterprise` and `charity` (one qualifying on one side, one failing both).
- **Confidence**: high

---

### 4. `test_the_start_date_agrees_with_app_scam_reimbursement` always sets `reported_on == made_on`, masking a `reported_on`-vs-`made_on` bug

- **Severity**: gap
- **Where**: `test_model.py` lines 693–729; `README.md` line 538
- **Finding**: The cross-rule start-date test sets `reported_on` equal to `made_on` on every case, so it cannot tell whether `app_scam_reimbursement` tests the payment date (`made_on`) or the report date (`reported_on`) against 7 October 2024.
- **Evidence**:
  `test_model.py` lines 697–700:
  ```js
  const claim = day => ({
    reported_on: day,
    payments: [{
      made_on: day, ...
  ```
  For a realistic boundary claim with `made_on: "2024-10-06"` and `reported_on: "2024-10-07"`, `made_on` is before the start while `reported_on` is on/after it; this combination is never sent to `app_scam_reimbursement`. Additionally, 300 of the 600 random days are drawn with replacement from a 29-day window (`[-14, +14]` around 7 October 2024), so roughly half of the "606 days" (`README.md` line 538) are duplicates.
- **Suggested change**: For days before `2024-10-07`, also run with `reported_on` on or after `2024-10-07` (e.g., `2024-10-07` for dates within 13 months before it, or `made_on + 30 days` for dates near the boundary). Deduplicate the sampled days if quoting a count of distinct days.
- **Confidence**: high (medium only on whether `app_scam_reimbursement` imposes any additional constraint on `reported_on` beyond `reported_on >= made_on`, as `../app_scam_reimbursement/` is not in the packet).

---

### 5. `test_the_names_the_answer_prints_are_at_the_places_the_proofs_speak_of` ignores the pattern-variable order in `LAWS.bend`

- **Severity**: gap
- **Where**: `test_model.py` lines 928–932
- **Finding**: The regex test that binds `MODEL.bend`'s `Tests` field names to the positional readers in `LAWS.bend` discards the matched `case M.Tests{...}` pattern variables, so swapped bindings in `LAWS.bend` would pass undetected.
- **Evidence**:
  ```python
  by_place = re.findall(r"^def ([a-z_0-9]+)\(t: M\.Tests\) -> Bool:\n  match t:\n    case M\.Tests\{([^}]*)\}:\n      (t\d+)$", laws, re.M)
  assert len(in_model) == 14 and len(by_place) == 14
  for place, (name, _, read) in enumerate(by_place, start=1):
      assert read == f"t{place}", name
  ```
  If a helper in `LAWS.bend` wrote `case M.Tests{t1, t2, t3, t4, t5, t7, t6, t8, t9, t10, t11, t12, t13, t14}: t6`, `read` would still equal `"t6"` at `place == 6` even though it reads slot 7.
- **Suggested change**: Replace `_` with `bindings` and assert `bindings == ", ".join(f"t{i}" for i in range(1, 15))`.
- **Confidence**: high

---

### 6. Gaps in `examples.json` and `mistakes.py`: several plausible mistakes pass all 29 worked examples or are unplanted

- **Severity**: gap
- **Where**: `examples.json` (all 29 cases); `mistakes.py` (lines 9–177)
- **Finding**: Several realistic mistakes in `MODEL.bend` leave all 29 worked examples unchanged (so `mutation_check.py` would fail its worked-example requirement if they were planted), and several other realistic mistakes that both proofs and examples would catch are missing from `mistakes.py`.
- **Evidence**:
  - **Uncaught by `examples.json` (caught by `LAWS.bend`)**:
    1. *Dropping the earlier-year or earlier-month checks in `before_the_start`* (`MODEL.bend` line 30: replacing `Nat.is_lt(year, 2024n)` or `Nat.is_lt(month, 10n)` with `False{}`). Every `made_on` in `examples.json` is `2024-10-06`, `2024-10-07`, `2024-11-10`, or in `2025`—none is in Jan–Sep 2024 or `<= 2023`. Caught by `a_day_in_an_earlier_year_is_before_the_start` / `a_day_in_2024_before_october_is_before_the_start`, not by `examples.json`.
    2. *Dropping `dishonest` (or `party`) from `ground_codes` (`MODEL.bend` line 209) or `any_ground` (`MODEL.bend` line 156)*. Case 28 (`examples.json` lines 1327–1330) sets both `party_to_the_fraud` and `claiming_dishonestly` together, and neither appears alone in any other example. Caught by `code_x_is_given_exactly_for_party_to_the_fraud_or_claiming_dishonestly` / `a_payment_refused_on_a_ground_is_not_reimbursable`, not by `examples.json`.
  - **Plausible unplanted mistakes (already caught by both `LAWS.bend` and `examples.json`)**:
    1. *Requiring every payment to be reimbursable instead of any* (`Bool.or` → `Bool.and` in `any_reimbursable`, `MODEL.bend` line 232) or *only checking the first payment* (`any_reimbursable` returning `reimbursable(consumer, assessed, p)`): caught by `an_assessed_claim_with_a_reimbursable_payment_at_any_place_includes_one` and `examples.json` case 29.
    2. *Only taking the first payment's codes in `every_code`* (`MODEL.bend` line 240: `codes(consumer, p)`): caught by `each_payment_adds_its_own_codes_wherever_it_is_listed` and `examples.json` cases 26–27.
    3. *Returning `every` on `IncludesReimbursable` in `codes_if_rejected`* (`MODEL.bend` line 280): caught by `a_claim_with_a_reimbursable_payment_has_no_code` and `examples.json` case 29.
  - Also, mutant 4 (`mistakes.py` lines 30–34) mutates `Nat.is_eq(whole, 2n)` to `Nat.is_eq(whole, 3n)` (letting €3,000,000.00 in) instead of simply dropping the exact-€2M disjunct (`Nat.is_lt(whole, 2n)`), and mutant 6 (`mistakes.py` lines 42–46) lets in up to £1,999,999.99 (`Nat.is_lt(whole, 2n)`) instead of the realistic off-by-one mistake of letting in exactly £1,000,000.00 (`Bool.or(Nat.is_eq(whole, 0n), Bool.and(Nat.is_eq(whole, 1n), Nat.is_eq(left_over, 0n)))`).
- **Suggested change**: Add worked examples in `examples.json` for a date in an earlier year/month (e.g., `2024-09-30` and `2023-12-31`), `party_to_the_fraud` alone, and `claiming_dishonestly` alone (plus Findings 1 and 3). Add mutants for `any_reimbursable`, `every_code`, `IncludesReimbursable` codes, `before_the_start` year/month, and `claiming_dishonestly` to `mistakes.py`, and make mutants 4 and 6 match the realistic boundary errors.
- **Confidence**: high

---

### 7. `run_model.mjs` inconsistently reads inherited prototype properties for optional fields and accepts Gregorian-invalid year `0000` dates

- **Severity**: gap
- **Where**: `run_model.mjs` lines 49–59, 136, 148, 231
- **Finding**: `run_model.mjs` uses `Object.hasOwn` / `Object.keys` for required and unknown keys, but reads `enterprise`, `charity`, and `grounds_for_refusal` via plain property lookup (following the prototype chain). Separately, `date()` accepts ISO year `0000` (e.g. `"0000-01-01"`, `"0000-02-29"`), which is not a Gregorian year and is rejected by Python's `date.fromisoformat`.
- **Evidence**:
  - Lines 136, 148, 231: `input.enterprise === undefined`, `input.charity === undefined`, `p.grounds_for_refusal !== undefined`.
    Concrete input (JS): `assess({ payer: Object.assign(Object.create({ charity: { annual_income_pence: 0 } }), { individual: false }), payments: [validPayment] })` returns `payer_is_a_consumer: true` (reading inherited `charity`), whereas `Object.create({ individual: true })` is refused at line 71 (`!Object.hasOwn(object, 'individual')`).
  - Lines 53–57: for `"0000-01-01"` and `"0000-02-29"`, `real.setUTCFullYear(0)` succeeds (`getUTCFullYear() === 0`, `getUTCMonth() === 1`, `getUTCDate() === 29`), so `assess` returns an answer (`in_scope: false`, `made_before_7_october_2024`), whereas `_by_hand` raises `ValueError: year 0 is out of range` and `README.md` line 467 / `rule.json` line 155 require "a real day of the calendar".
- **Suggested change**: Guard optional lookups with `Object.hasOwn(input, 'enterprise') && input.enterprise !== undefined` (and likewise for `charity` and `grounds_for_refusal`). Decide explicitly whether year `0000` should be refused (`if (year === 0) refuse(...)`) to match standard Gregorian calendar validation and Python's `datetime.date`.
- **Confidence**: high

---

### 8. Missing coverage assertions and wrapper-refusal cases in `test_model.py`

- **Severity**: gap
- **Where**: `test_model.py` lines 443–460, 753–829, 866–907
- **Finding**: `test_answers_match_the_rule_written_again_on_random_claims` only asserts that all 4 claim outcomes were reached—not the 14 tests, 10 codes, 6 grounds, or 4 providers—and `_spoilt()` / `_GAP` omit several wrapper refusal paths.
- **Evidence**:
  - `test_model.py` lines 455–460 only track `seen` for `claim`.
  - `_spoilt()` (lines 768–809) never tests: non-object top-level `claim` (`None`, `[]`, `"x"`, `3`); non-object `receiving_account` (`None`, `[]`, `"x"`, `3`); `enterprise: None` or `charity: None`; non-booleans on 6 of the 11 boolean fields (`executed_in_the_uk`, `authorised_by_the_payer`, `sending_account.held_in_the_uk`, `sending_account.provided_to_a_service_user`, `receiving_account.held_in_the_uk`, `receiving_account.provided_to_a_service_user`); `Object.prototype` keys (`"toString"`, `"__proto__"`, `"constructor"`) in `provided_by` and `grounds_for_refusal`; a short gapped `grounds_for_refusal` (`[ , 'reported_late']`); or JS `NaN`/`Infinity`/`-Infinity`/`1n` for numeric fields in `_GAP`.
- **Suggested change**: Track and assert non-trivial counts (e.g. `>= 50`) for every test in `TESTS`, code in `CODES`, ground in `GROUNDS`, and provider in `PROVIDERS` in `test_answers_match_the_rule_written_again_on_random_claims`. Add the omitted refusal cases to `_spoilt()` and `_GAP`.
- **Confidence**: high

---

### 9. Documentation, schema, and error-message inaccuracies

- **Severity**: error (minor)
- **Where**: `test_model.py` line 940; `rule.json` lines 243–257, 321; `examples.json` line 596; `README.md` lines 227–228, 237–244; `run_model.mjs` lines 166, 238
- **Finding**: Several descriptions and minor schema/error details do not match the actual code or surrounding docs.
- **Evidence**:
  - `test_model.py` line 940: docstring refers to `(reading 3)` for `before_7_october_2024`; reading 3 (`README.md` line 307) is about who the payer is, while the start-date reading is **reading 9** (`README.md` line 349).
  - `rule.json` line 321: per-payment `reimbursable` description says `"Only when grounds_for_refusal was given: the payment is in scope and no ground was found."` On a mixed claim (e.g. `examples.json` case 26, lines 1210–1218), an out-of-scope payment has no `grounds_for_refusal` of its own yet still receives `"reimbursable": false` because grounds were given for the claim's in-scope payments. Also `rule.json` lines 243–257 omit `"maxItems": 6` and `"uniqueItems": true` from `grounds_for_refusal`, even though `run_model.mjs` enforces both.
  - `examples.json` line 596: typo `"metric 2.3, metric 2.3"`.
  - `README.md` lines 227–228: says "That no payment is in scope is still said by asking the payments one by one, as the model does", omitting that "none reimbursable" (`reimbursable_somewhere`) and the `claim_codes` laws also rest on asking payments one by one. Also lines 237, 239, 244 say three particular claims prove "rejected with code ...", whereas `LAWS.bend` lines 1285, 1294, 1313 only assert `M.claim_codes(...) == ...` (not `M.outcome`).
  - `run_model.mjs` lines 166 and 238 (check ordering): passing all 7 grounds from `app_scam_reimbursement` (including `before_7_october_2024`) on an in-scope payment hits line 166 (`"must list no more than 6 grounds"`) instead of the dedicated `before_7_october_2024` message; and passing `grounds_for_refusal: null` on one of two in-scope payments hits line 238 (`"for some payments in scope but not all"`) instead of `"must be a list"`.
- **Suggested change**: Fix `(reading 3)` → `(reading 9)`, `"metric 2.3, metric 2.3"`, `rule.json` `reimbursable` wording ("Only when grounds_for_refusal was given for the claim's in-scope payments") and `grounds_for_refusal` schema (`maxItems:
