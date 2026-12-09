### 1. `M.both` is leaked unconstrained into `LAWS.bend`, so `xor` on 9 of the 10 codes satisfies all 93 laws and all 29 worked examples

- **Severity:** error
- **Where:** `rule/LAWS.bend:1219–1224`, `rule/MODEL.bend:185–190`, `rule/README.md:229–230`, `rule/examples.json:403, 1152, 1228, 1352`
- **Finding:** `each_payment_adds_its_own_codes_wherever_it_is_listed` borrows `M.both` directly from `MODEL.bend` instead of combining codes with `Bool.or`, and no law in `LAWS.bend` constrains `M.both` to be Boolean disjunction on any code except `vi`. As a result, replacing `Bool.or` with `Bool.xor` on codes `i, ii, iii, iv, v, vii, viii, ix, x` in `M.both` leaves all 93 laws true and all 29 worked examples unchanged, contradicting the README's statement that it is proved that "each payment adds its own codes, wherever it is listed, and no others."
- **Evidence:** In `rule/LAWS.bend:1219–1224`:
  ```bend
  law each_payment_adds_its_own_codes_wherever_it_is_listed:
    for +consumer: Bool
    for +before: +List<M.Payment>
    for +payment: M.Payment
    for +after: +List<M.Payment>
    {M.every_code(consumer, followed(before, payment <> after)) == M.both(M.codes(consumer, payment), M.every_code(consumer, followed(before, after))) : M.Codes}
  ```
  In `MODEL.bend:198–213`, `test_codes` populates only `{i, iii, iv, vi, vii}` and `ground_codes` populates only `{ii, v, viii, ix, x}`, so every slot of `M.codes = both(test_codes(...), ground_codes(...))` has at least one `False{}` argument. Because `xor(x, False{}) == x`, `xor(False{}, y) == y`, and `xor(a, xor(b, c)) == xor(b, xor(a, c))`, changing `Bool.or` to `Bool.xor` in `M.both` (`MODEL.bend:190`) on all slots except `vi` preserves:
  - all 11 single-payment code laws (`code_i`..`code_x`, `failures_the_cdrs_names_no_code_for_give_none`),
  - `each_payment_adds_its_own_codes_wherever_it_is_listed` and `however_the_payments_are_listed_the_codes_are_the_same`,
  - `its_codes_are_every_code_of_its_payments` and `a_rejected_claim_has_every_code_of_its_payments` (which only equate `M.claim_codes` to `M.every_code`),
  - `and_is_rejected_with_code_vi` (which only constrains slot `vi`), and
  - all 7 particular claims and all 29 worked examples in `examples.json` (none of the 4 multi-payment worked examples shares a code across two payments).

  Concrete input under this mutated model: an individual's claim with two payments both made on `"2024-10-06"` (otherwise valid). Both payments get `cdrs_reason_codes: ["i"]`, and the claim is `no_payment_in_scope`, but claim-level `cdrs_reason_codes` comes back `[]` instead of `["i"]`. (Note: `test_model.py`'s random tests would catch this at runtime via `_by_hand`, but the formal specification in `LAWS.bend` and the worked examples in `examples.json` do not.)
- **Suggested change:** Define a local `union_codes(a, b)` helper in `LAWS.bend` using `Bool.or` directly on all 10 fields of `M.Codes` (matching `none_given()`), and use `union_codes` instead of `M.both` in `each_payment_adds_its_own_codes_wherever_it_is_listed`. Add a multi-payment rejected worked example to `examples.json` where two payments fail the same code (e.g., two payments before 7 October 2024 or two late payments) and assert the code appears once at the claim level.
- **Confidence:** high

---

### 2. `LAWS.bend` and `examples.json` never cover a payer who is both an enterprise and a charity and fails both thresholds

- **Severity:** gap
- **Where:** `rule/LAWS.bend:213–281`, `rule/MODEL.bend:69–72`, `rule/README.md:188–189, 302–306`, `rule/examples.json`
- **Finding:** Every law in `LAWS.bend` concluding `M.consumer(...) == False{}` fixes at least one of `enterprise` or `charity` to `False{}`, leaving `M.consumer` completely unconstrained when `individual = False`, `enterprise = True` (failing the microenterprise test), and `charity = True` (failing the £1m charity test). Likewise, no worked example in `examples.json` gives both `enterprise` and `charity`.
- **Evidence:**
  - `LAWS.bend:218`: `M.consumer(M.Payer{False{}, True{}, Nat.add(10n, more), ..., False{}, income}) == False{}` (`charity = False{}`)
  - `LAWS.bend:229`: `M.consumer(M.Payer{False{}, True{}, persons, ..., False{}, income}) == False{}` (`charity = False{}`)
  - `LAWS.bend:249`: `M.consumer(M.Payer{False{}, False{}, ..., True{}, M.Millions{1n+more, left_over}}) == False{}` (`enterprise = False{}`)
  - `LAWS.bend:257`: `M.consumer(M.Payer{False{}, False{}, ..., False{}, income}) == False{}` (`enterprise = False{}, charity = False{}`)
  - `LAWS.bend:270, 281`: fix `enterprise = False{}` and `charity = False{}` respectively.

  If `MODEL.bend:72` is mutated by adding `Bool.and(enterprise, charity)` to the disjunction, every one of the 93 laws in `LAWS.bend` remains true and all 29 worked examples in `examples.json` remain unchanged. Concrete input:
  ```json
  {
    "payer": {
      "individual": false,
      "enterprise": { "persons_employed": 10, "annual_turnover_euro_cents": 500000000, "annual_balance_sheet_euro_cents": 500000000 },
      "charity": { "annual_income_pence": 100000000 }
    },
    "payments": [ "<valid payment>" ]
  }
  ```
  Under the mutated model this returns `payer_is_a_consumer: true`, `claim: "in_scope"` instead of `payer_is_a_consumer: false`, `claim: "no_payment_in_scope"`, `cdrs_reason_codes: ["vi"]`. Conversely, if `MODEL.bend:72` implemented the alternative reading in `README.md:305` (testing a charity as a charity only: `Bool.and(Bool.not(charity), Bool.and(enterprise, ...))`), `LAWS.bend:188` catches it, but no worked example in `examples.json` changes.
- **Suggested change:** Add laws in `LAWS.bend` covering `M.consumer(M.Payer{False{}, True{}, ..., True{}, M.Millions{1n+more, left_over}}) == False{}` when `persons >= 10` or when both turnover and balance sheet exceed €2m (or generalize laws 213 and 222 to quantify over `+charity: Bool` with `Bool.and(charity, M.under_1_million(income)) == False{}`). Add two worked examples to `examples.json` with both `enterprise` and `charity`: one failing both tests, and one failing the charity limit while passing as a microenterprise.
- **Confidence:** high

---

### 3. `run_model.mjs` silently reads inherited prototype properties for optional fields (`enterprise`, `charity`, `grounds_for_refusal`)

- **Severity:** gap
- **Where:** `rule/run_model.mjs:63, 71, 136, 148, 231, 243`
- **Finding:** While `only` and `given` restrict checks to own properties (`Object.keys` and `Object.hasOwn`), the wrapper checks the three optional fields `input.enterprise`, `input.charity`, and `p.grounds_for_refusal` by direct property lookup without `Object.hasOwn`. Direct JavaScript callers passing prototype-backed objects get inconsistent behaviour: inherited required keys are refused, while inherited optional keys are silently accepted and acted upon.
- **Evidence:** In `rule/run_model.mjs`:
  ```js
  // line 71 (required keys):
  if (!Object.hasOwn(object, key) || object[key] === undefined) refuse(...);
  // lines 136, 148, 231 (optional keys):
  if (input.enterprise === undefined) { ... }
  if (input.charity === undefined) { ... }
  const withGrounds = entries.map(p => p.grounds_for_refusal !== undefined);
  ```
  Concrete JS input:
  ```js
  const payer = Object.assign(
    Object.create({ enterprise: { persons_employed: 3, annual_turnover_euro_cents: 1, annual_balance_sheet_euro_cents: 1 } }),
    { individual: false },
  );
  assess({ payer, payments: [validPayment] });
  ```
  This returns `{ payer_is_a_consumer: true, ..., claim: 'in_scope' }` even though `payer` has no own `enterprise` property (whereas putting `individual: true` on the prototype is refused with `"individual must be given for the payer"`). Likewise, a payment inheriting `grounds_for_refusal: ['reported_late']` from its prototype causes `assess` to return `claim: 'rejected'`, `cdrs_reason_codes: ['ix']`. Also, `entries[i].grounds_for_refusal` is read twice (lines 231 and 243), which would misbehave on a stateful getter.
- **Suggested change:** Use `const own = (obj, key) => (Object.hasOwn(obj, key) ? obj[key] : undefined);` when reading `enterprise`, `charity`, and `grounds_for_refusal`, and store the read `grounds_for_refusal` values once in `assess` instead of reading `entries[i].grounds_for_refusal` a second time on line 243.
- **Confidence:** high

---

### 4. `examples.json` never tests `party_to_the_fraud` and `claiming_dishonestly` separately

- **Severity:** gap
- **Where:** `rule/examples.json:1305–1350`, `rule/MODEL.bend:209`
- **Finding:** `party_to_the_fraud` and `claiming_dishonestly` only appear together in a single worked example (`examples.json:1327–1330`), so `examples.json` does not detect dropping either ground from code `x` in `MODEL.bend`.
- **Evidence:** In `MODEL.bend:209`:
  ```bend
  Codes{False{}, unlawful, False{}, False{}, dispute, False{}, False{}, caution, late, Bool.or(party, dishonest)}
  ```
  In `examples.json:1327–1330`, the only occurrence of either ground is:
  ```json
  "grounds_for_refusal": ["party_to_the_fraud", "claiming_dishonestly"]
  ```
  If `Bool.or(party, dishonest)` is mutated to `party` (dropping `claiming_dishonestly`) or to `dishonest` (dropping `party_to_the_fraud`), all 29 worked examples in `examples.json` still produce identical answers (`cdrs_reason_codes: ["x"]`). (`LAWS.bend:707` and `test_model.py:678–679` do catch it, but `mutation_check.py` requires a worked example to change as well.)
- **Suggested change:** Add worked examples (or two separate payments in a claim) where one payment has only `["party_to_the_fraud"]` and another has only `["claiming_dishonestly"]`, while keeping the combined example to verify deduplication.
- **Confidence:** high

---

### 5. `test_the_start_date_agrees_with_app_scam_reimbursement` always sets `reported_on == made_on` and tests ~335 distinct days rather than 606

- **Severity:** gap
- **Where:** `rule/test_model.py:693–729`, `rule/README.md:538`
- **Finding:** The cross-rule start-date test passes the same date for both `reported_on` and `made_on`, so it cannot catch a bug where `app_scam_reimbursement` checks `reported_on < 2024-10-07` instead of `made_on < 2024-10-07`. In addition, because half of the 600 random samples are drawn with replacement from a 29-day window, nearly half of the "606 days" cited in the README are duplicates.
- **Evidence:** In `rule/test_model.py:697–700`:
  ```js
  const claim = day => ({
    reported_on: day,
    payments: [{
      made_on: day, amount_pence: 10000, ...
  ```
  For a payment made on `"2024-10-06"` and reported on `"2024-10-08"` (the realistic boundary case), `reported_on >= 2024-10-07` while `made_on < 2024-10-07`; `_START_CHECK` never constructs such a pair. And in `test_model.py:718–719`, `[_random_day(rng) for _ in range(600)]` calls `_random_day` (`test_model.py:383–384`), which samples from only 29 days 50% of the time (~300 draws into 29 buckets, yielding ~271 duplicates).
- **Suggested change:** Set `reported_on` to a date after `made_on` (for example, `made_on + 10 days`, which is always within 13 months and puts `reported_on` on or after 7 October 2024 for payments made in late September / early October 2024), and replace the duplicated random list with a deterministic sweep of consecutive days around 7 October 2024 (e.g., all 606+ days from `2023-12-01` through `2025-07-31`, plus `2000-01-01` and `2199-12-31`).
- **Confidence:** high

---

### 6. `mistakes.py` omits several plausible tired-person mistakes and uses artificial replacements for three threshold mutants

- **Severity:** gap
- **Where:** `rule/mistakes.py:29–46`, `rule/MODEL.bend:30, 72, 140, 166, 190, 209, 232, 240, 279`
- **Finding:** Several of the most realistic coding mistakes in `MODEL.bend` are not planted in `mistakes.py`, and three of the planted threshold mutants are unlikely shapes compared to real off-by-one/strict-vs-non-strict errors.
- **Evidence:**
  1. **Plausible unplanted mistakes and whether the suite catches them:**
     - *Forgetting `in_scope(consumer, payment)` in `reimbursable` (`MODEL.bend:166`)*: writing `Bool.and(assessed, Bool.not(any_ground(grounds_of(payment))))` makes every out-of-scope payment (which has `NO_GROUNDS`) appear reimbursable in an assessed claim. **Caught by** `a_payment_outside_scope_is_never_reimbursable`, `an_assessed_claim_with_nothing_reimbursable_is_rejected`, and `examples.json` ("Assessed: reported late, with a payment to the payer's own account").
     - *Returning `every` instead of `no_codes()` for `IncludesReimbursable{}` in `codes_if_rejected` (`MODEL.bend:279`)*: realistic because a partially refused claim has refused payments with codes (`mistakes.py:172` only plants this on `InScope{}`). **Caught by** `a_claim_with_a_reimbursable_payment_has_no_code` and `examples.json` ("Assessed: one payment refused, one reimbursable").
     - *0-indexed October (`month < 9n` / `month == 9n`, a common JS-induced error) or dropping `Nat.is_eq(year, 2024n)` in `before_the_start` (`MODEL.bend:30`)*: **caught by** `a_day_in_2024_before_october_is_before_the_start` / `a_day_in_a_later_year_is_not_before_the_start` and `examples.json`.
     - *Only excluding the sending provider (`excluded(r_provider)` -> `False{}` in `MODEL.bend:140`)*: `mistakes.py` only mutates `excluded()`, which affects both accounts, rather than dropping the counterintuitive receiving-account exclusion highlighted in `README.md:253–256`. **Caught by** `a_payment_into_an_account_of_an_excluded_firm_is_not_in_scope`, `the_test_receiving_account_provided_by_an_excluded_firm_is_its_fact`, and `examples.json`.
     - *Only checking the first payment in `any_reimbursable` (`MODEL.bend:232`) or `every_code` (`MODEL.bend:240`)*: `mistakes.py:160` only plants this in `any_in_scope`. **Caught by** `an_assessed_claim_with_a_reimbursable_payment_at_any_place_includes_one`, `each_payment_adds_its_own_codes_wherever_it_is_listed`, and `examples.json`.
     - *Non-idempotent code combining (`xor` in `both`, `MODEL.bend:190`)*: **gap — slips through all 93 laws and all 29 examples** (Finding 1).
     - *Wrong charity+enterprise interaction in `consumer` (`MODEL.bend:72`)*: adding `Bool.and(enterprise, charity)` **slips through all 93 laws and all 29 examples** (Finding 2); excluding charities from microenterprise **slips through all 29 examples** (Finding 2).
     - *Dropping `dishonest` from `ground_codes` (`MODEL.bend:209`)*: caught by `LAWS.bend:707`, but **slips through all 29 examples** (Finding 4).
  2. **Artificial threshold mutants in `mistakes.py`:**
     - `mistakes.py:30–33`: replaces `Nat.is_eq(whole, 2n)` with `Nat.is_eq(whole, 3n)` (accepting €3,000,000.00) instead of replacing the `== 2m` conjunct with `False{}` (confusing `<= €2m` with `< €2m`).
     - `mistakes.py:36–39`: replaces `Nat.is_eq(left_over, 0n)` with `Nat.is_lt(left_over, 2n)` (accepting only €2,000,000.01) instead of `True{}` (forgetting to check `left_over`).
     - `mistakes.py:42–45`: replaces `Nat.is_eq(whole, 0n)` with `Nat.is_lt(whole, 2n)` (accepting up to £1,999,999.99) instead of `Bool.or(Nat.is_eq(whole, 0n), Bool.and(Nat.is_eq(whole, 1n), Nat.is_eq(left_over, 0n)))` (confusing `< £1m` with `<= £1m`).
- **Suggested change:** Make mutants 4–6 use the realistic boundary confusions above, and add planted mutants for dropping `in_scope` in `reimbursable`, returning `every` for `IncludesReimbursable{}`, dropping `excluded(r_provider)`, 0-indexed October, dropping `dishonest` (after fixing Finding 4), and `xor`/non-union combining in `both` (after fixing Finding 1).
- **Confidence:** high

---

### 7. `rule.json` omits `uniqueItems` and `maxItems` on `grounds_for_refusal`, and random tests do not assert test/code/ground coverage

- **Severity:** gap
- **Where:** `rule/rule.json:243–257`, `rule/test_model.py:455–460`
- **Finding:** The JSON Schema in `rule.json` for `grounds_for_refusal` allows duplicate entries and more than 6 entries even though `run_model.mjs` refuses both. In `test_model.py`, `test_answers_match_the_rule_written_again_on_random_claims` asserts minimum hit counts only for the 4 claim outcomes, not for all 14 scope tests, 10 codes, or 6 grounds.
- **Evidence:** `rule/rule.json:243–255` declares `"type": "array"` and `"items": { "type": "string", "enum": [...] }` with no `"uniqueItems": true` or `"maxItems": 6`, so `["reported_late", "reported_late"]` validates against `rule.json` yet is refused by `run_model.mjs:166, 177`. In `test_model.py:455–460`, only `seen` (the 4 outcome strings) is checked with `assert all(count >= 100 for count in seen.values())`. (By probability analysis of `_random_claim`, all 14 tests, 4 providers, 6 grounds, and 10 codes are currently hit hundreds of times across the 4,000 claims, so the missing assertions are a regression-detection gap rather than a current blind spot.)
- **Suggested change:** Add `"uniqueItems": true` and `"maxItems": 6` to `grounds_for_refusal` in `rule.json`. In `test_answers_match_the_rule_written_again_on_random_claims`, also assert that every entry of `TESTS`, `CODES`, and `GROUNDS` is exercised.
- **Confidence:** high

---

### 8. Wrong reading cross-reference in `test_model.py` and duplicate citation text in `examples.json`

- **Severity:** error
- **Where:** `rule/test_model.py:940`, `rule/examples.json:596`
- **Finding:** `test_the_grounds_are_the_ones_app_scam_reimbursement_gives` cites `(reading 3)` for why `before_7_october_2024` cannot arise for a payment in scope, when that is reading 9 in `README.md`. `examples.json` also has a duplicated `"metric 2.3, metric 2.3"` string.
- **Evidence:** `test_model.py:939–940`: `"less before_7_october_2024, which cannot arise for a payment in scope (reading 3)."` In `README.md`, reading 3 (`line 307`) is about the payer holding the account; reading 9 (`lines 349–358`) is about `before_7_october_2024` being refused as a ground. In `examples.json:596`: `"PSR Compliance Data Reporting Standard (October 2024), metric 2.3, metric 2.3"`.
- **Suggested change:** Change `(reading 3)` to `(reading 9)` in `test_model.py:940`, and remove the duplicate `, metric 2.3` in `examples.json:596`.
- **Confidence:** high

---

### 9. `PROOF.bend` has ~690 lines of deeply nested `failed_at_2`..`failed_at_14` boilerplate and duplicated permutation proofs

- **Severity:** improvement
- **Where:** `rule/PROOF.bend:162–850, 1371–1469`
- **Finding:** `failed_at_2` through `failed_at_14` take 689 lines (44% of `PROOF.bend`) of nested `match` trees up to 14 levels deep to prove that a single `True{}` in a 14-way `Bool.or` makes `Bool.not(...) == False{}`, and `in_scope_however_listed` / `reimbursable_however_listed` duplicate the exact same proof structure.
- **Evidence:** `PROOF.bend:162–850` repeats the same `match t1 ... match t2 ... match t_k` ladder thirteen times. Two 4-line lemmas—`or_l_not(a, b, h: a == True) : Bool.not(Bool.or(a, b)) == False` and `or_r_not(a, b, h: Bool.not(b) == False) : Bool.not(Bool.or(a, b)) == False`—allow each `failed_at_k` (or each `Laws.a_payment_*_is_not_in_scope` proof) to be proved by chaining `or_r_not` without nested `match` trees at all. Similarly, `in_scope_with_one_taken_out` / `in_scope_however_listed` (`lines 1371–1418`) and `reimbursable_with_one_taken_out` / `reimbursable_however_listed` (`lines 1420–1469`) are identical proofs parameterized only by the `M.Payment -> Bool` predicate.
- **Suggested change:** Replace `failed_at_2`..`failed_at_14` with `or_l_not` and `or_r_not` (eliminating ~600 lines of `PROOF.bend`), and if Bend 2's proof checker accepts higher-order predicates over `M.Payment -> Bool`, factor out a single `any_however_listed` helper for both `any_in_scope` and `any_re
