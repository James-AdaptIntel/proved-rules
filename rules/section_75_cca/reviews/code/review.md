## Findings

### 1. A broken date comparator passes all 103 laws and all 31 worked examples
- **Severity:** error
- **Where:** `LAWS.bend` (lines 16–87, 611–633), `examples.json`, `mistakes.py`
- **Finding:** Neither `LAWS.bend` nor `examples.json` tests a same-year, earlier-month date against any cutoff, so replacing `M.before` with a version that drops the month comparison (`Nat.is_lt(month_a, month_b)`) satisfies all 103 laws and produces the expected answer on all 31 worked examples, while giving wrong results on real inputs.
- **Evidence:** In `MODEL.bend` line 33, replace:
  ```bend
  Bool.or(Nat.is_lt(year_a, year_b), Bool.and(Nat.is_eq(year_a, year_b), Bool.or(Nat.is_lt(month_a, month_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b)))))
  ```
  with:
  ```bend
  Bool.or(Nat.is_lt(year_a, year_b), Bool.and(Nat.is_eq(year_a, year_b), Bool.and(Nat.is_eq(month_a, month_b), Nat.is_lt(day_a, day_b))))
  ```
  - Every universally quantified date law in `LAWS.bend` takes `M.before(made, ...) == True{}` or `False{}` as a hypothesis (and `before_30_april_2010_...` takes both `h1` and `h2`), so they hold for any `before`.
  - Every concrete date in `LAWS.bend` (`1985-05-20`, `1985-05-19`, `2010-04-30`, `2010-04-29`, `2010-06-10`, `2016-03-21`, `2018-06-01`) and every date in `examples.json` (`1985-05-20`, `2009-03-02`, `2010-04-30`, `2010-06-11`, `2010-12-01`, `2015-03-02`, `2016-03-21`, `2018-06-01`) either has a different year, the same year and same month, or the same year and a *later* month than the cutoff it is compared against.
  - Yet under this broken `before`:
    - `run({ agreement: { made_on: '1985-01-01', ... }, ... })` answers instead of refusing (because `answerable(Date{1985n, 1n, 1n})` returns `True{}` instead of `False{}`).
    - A linked loan with `made_on: '2010-01-01'` (and `applied_early_under_regulation_101_or_101a: false`) gets `section_75a.claim_may_be_pursued_against_the_creditor: true` instead of `false`.
    - A £75,000 renovation loan with `made_on: '2016-01-01'` is treated as a residential renovation agreement instead of being shut out by `credit_over_60260_pounds`.
- **Suggested change:** Add laws in `LAWS.bend` testing `M.before` across same-year different-month pairs (e.g. `answerable(Date{1985n, 4n, 30n}) == False{}`, `section_75a_applies_to(Date{2010n, 5n, 31n}, False{}) == False{}`, `renovation_agreement(Date{2016n, 2n, 29n}, False{}, Works{True{}, False{}}) == False{}`), add a matching worked example to `examples.json` (e.g. a 2016-02-01 renovation loan or 2010-05-15 linked loan without early application), and plant a mistake in `mistakes.py` that drops `Nat.is_lt(month_a, month_b)`.
- **Confidence:** high

---

### 2. `applied_early` is unmentioned in `LAWS.bend`, so dropping its upper date bound passes all 103 laws and breaks `run(facts)`
- **Severity:** error
- **Where:** `MODEL.bend` (lines 64–65), `LAWS.bend`, `run_model.mjs` (line 206)
- **Finding:** `run_model.mjs` relies directly on `model['applied_early'](made, true)` to refuse `applied_early_under_regulation_101_or_101a: true` for agreements made on or after `2011-02-01`, but `LAWS.bend` never mentions `M.applied_early`, so dropping the upper bound from `applied_early` satisfies all 103 laws and all 31 worked examples while breaking `run(facts)`.
- **Evidence:** In `MODEL.bend` line 65, replace:
  ```bend
  Bool.and(early, Bool.and(on_or_after(made, Date{2010n, 4n, 30n}), before(made, Date{2011n, 2n, 1n})))
  ```
  with:
  ```bend
  Bool.and(early, on_or_after(made, Date{2010n, 4n, 30n}))
  ```
  - For `made >= 2011-02-01`, both `charge_card_words_apply` and `section_75a_applies_to` already evaluate to `True{}` from their left disjunct (`on_or_after`), so their behaviour is unchanged on every input. All 103 laws in `LAWS.bend` remain true, and all 31 worked examples in `examples.json` still pass.
  - Yet calling `run` with `made_on: '2011-02-01'` (or `'2018-06-01'`) and `applied_early_under_regulation_101_or_101a: true` now returns an answer instead of throwing `RangeError` at `run_model.mjs:206`:
    ```js
    if (agreement.early && !model['applied_early'](made, true)) {
      refuse('agreement.applied_early_under_regulation_101_or_101a can be true only for an agreement made from 2010-04-30 to 2011-01-31');
    }
    ```
- **Suggested change:** Add laws in `LAWS.bend` directly about `M.applied_early` (false when `early == False{}`, false before `2010-04-30`, true on `2010-04-30` and `2011-01-31`, false on and after `2011-02-01`), and add a planted mistake in `mistakes.py` that drops `before(made, Date{2011n, 2n, 1n})` (note: catching it in `examples.json` would require either a refusal example or noting it as a runner-level check).
- **Confidence:** high

---

### 3. `LAWS.bend` never checks individual fields of `Grounds` or `GroundsA`, so wrong reasons pass all 103 laws
- **Severity:** error
- **Where:** `LAWS.bend` (lines 218–322, 490–746), `MODEL.bend` (lines 216–221, 329–346), `run_model.mjs` (lines 96–116, 254, 266)
- **Finding:** Every law in `LAWS.bend` collapses `Grounds` through `M.none` and `GroundsA` through `M.available_a` (`M.none_a`), except for one equality law on `over_limit`. A model that swaps grounds or corrupts the `NotExclusively{}` branch of `grounds_a` satisfies all 103 laws while returning wrong reason lists in `run(facts)`.
- **Evidence:**
  1. In `MODEL.bend` line 221, swap `Bool.not(regulated)` and `non_commercial` in `Grounds{...}`. Because `none` is a symmetric OR of all six fields, `M.none(M.grounds(...))`, `M.covered`, `M.each_covered`, `M.any_covered`, and `M.route_of` are unchanged on every input, and `going_over_the_credit_limit_makes_no_difference` still holds. All 103 laws remain true, but `run` on an unregulated commercial credit card returns `section_75.not_reached_because: ['non_commercial_agreement']` instead of `['agreement_not_regulated']`.
  2. In `MODEL.bend` line 336 (`NotExclusively{}` branch of `grounds_a`), replace `Bool.not(regulated)` with `False{}` (or `business`'s `False{}` with `True{}`). Because the third field (`not_a_linked_agreement`) is always `True{}`, `M.available_a` is still `False{}` for every `NotExclusively{}` input. All 103 laws remain true, but `run` on an unregulated credit card omits `'agreement_not_regulated'` from `section_75a.not_because` (or falsely adds `'business_borrowing'`).
- **Suggested change:** Add laws in `LAWS.bend` that pin each field of `Grounds` and `GroundsA` (both for `NotExclusively{}` and `Exclusively{}`), and plant at least one mistake in `mistakes.py` that swaps two grounds or corrupts a `NotExclusively{}` ground.
- **Confidence:** high

---

### 4. `run_model.mjs` accepts non-plain objects for `supplier` and reads inherited prototype properties
- **Severity:** error
- **Where:** `run_model.mjs` (lines 32–37, 162–165, 198–231)
- **Finding:** `only()` treats any non-null, non-array `typeof x === 'object'` as a valid object and only checks `Object.keys(object)` (own enumerable keys), while the rest of `run_model.mjs` reads fields with normal property lookup. As a result, `run(facts)` accepts built-in objects like `new Date()` or `new Map()` as `linked_credit.supplier` and silently reads inherited prototype properties on any input object.
- **Evidence:**
  ```js
  const only = (object, names, what) => {
    if (typeof object !== 'object' || object === null || Array.isArray(object)) refuse(`${what} must be an object`);
    for (const key of Object.keys(object)) {
      if (!names.includes(key)) refuse(`${key} is not one of the facts of ${what}`);
    }
  };
  ```
  - **Input 1:** A valid linked-credit purchase with `linked_credit.supplier = new Date()` (or `/a/`, `new Map()`, `new Set()`, `new Number(1)`, `new Boolean(false)`, `new String('')`). `Object.keys(new Date())` is `[]`, so `only()` passes and `run(facts)` returns an answer treating `supplier` as `{}` instead of throwing `RangeError`.
  - **Input 2:** A credit-card purchase whose `agreement` is `Object.assign(Object.create({ non_commercial: true, extra: 1 }), { made_on: '2018-06-01', regulated: true, credit_use: 'pays_a_supplier', arrangements_with_the_supplier: 'made_before', running_account: true })`. `only()` ignores both inherited keys, yet `a.non_commercial` reads `true` from the prototype and `run(facts)` returns `route: 'neither'` with `non_commercial_agreement` instead of refusing or ignoring the prototype.
- **Suggested change:** Check for plain objects in `only()`:
  ```js
  const isPlain = v => {
    if (typeof v !== 'object' || v === null) return false;
    const proto = Object.getPrototypeOf(v);
    return proto === Object.prototype || proto === null;
  };
  ```
  and read properties via `Object.hasOwn(obj, key) ? obj[key] : undefined` (or reject non-plain objects so inherited non-`Object.prototype` properties cannot exist).
- **Confidence:** high

---

### 5. `run_model.mjs` throws `ENOENT` on import if `process.argv[1]` is not an existing path, and misses symlinked self-execution
- **Severity:** error
- **Where:** `run_model.mjs` (lines 275–278)
- **Finding:** The top-level CLI guard calls `realpathSync(process.argv[1])` without error handling and compares it against the un-resolved `fileURLToPath(import.meta.url)`.
- **Evidence:**
  ```js
  if (globalThis.process?.argv?.[1]) {
    const { readFileSync, realpathSync } = await import('node:fs');
    const { fileURLToPath } = await import('node:url');
    if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
  ```
  - Running `node -e "import('./run_model.mjs')" foo` sets `process.argv[1]` to `'foo'`, causing `realpathSync('foo')` to throw `Error: ENOENT` during module evaluation before `run` can be used.
  - Conversely, if `run_model.mjs` is located via a symlinked directory (e.g. `/tmp` -> `/private/tmp` on macOS) and invoked as `node /tmp/.../run_model.mjs`, `realpathSync(process.argv[1])` resolves to `/private/tmp/...` while `fileURLToPath(import.meta.url)` may stay `/tmp/...`, silently doing nothing.
- **Suggested change:** Wrap the `realpathSync` calls in `try { ... } catch { ... }` and resolve both paths:
  ```js
  let same = false;
  try {
    same = realpathSync(fileURLToPath(import.meta.url)) === realpathSync(process.argv[1]);
  } catch {}
  if (same) { ... }
  ```
- **Confidence:** high

---

### 6. `rule.json` omits the `2199-12-31` upper date limit and conditional `required` constraints
- **Severity:** gap
- **Where:** `rule.json` (`input.properties.agreement.properties.made_on`, `agreement`, `linked_credit`), `run_model.mjs` (lines 16, 28, 210, 158–176)
- **Finding:** `run_model.mjs` refuses any `agreement.made_on` after `2199-12-31`, which is not stated anywhere in `rule.json` or `README.md`. In addition, `rule.json` describes conditional requirements (`lender_knew_what_the_credit_was_for` when `credit_use` is `free_to_spend`, and the six fields of `linked_credit` when `finances_only_this_supply` is `true`) only in prose, not in JSON Schema `if`/`then` rules.
- **Evidence:**
  - `run_model.mjs` lines 16, 28: `const LAST = '2199-12-31';` ... `if (value < '1900-01-01' || value > LAST) refuse(...)`.
  - `rule.json` `made_on.description`: `"The day the credit agreement was made, not the day of the purchase: for a credit card, the day the card agreement was made. Agreements before 1985-05-20 are refused."` — no mention of `2199-12-31` (or the `YYYY-MM-DD` pattern in schema `pattern`).
  - Input `{ agreement: { made_on: '2200-01-01', ... }, ... }` is valid under `rule.json`'s schema and prose, yet `run(facts)` throws `RangeError: agreement.made_on must be from 1900-01-01 to 2199-12-31`.
- **Suggested change:** Document the `2199-12-31` upper bound in `rule.json` (and `README.md`), add `"pattern": "^\\d{4}-\\d{2}-\\d{2}$"` to `made_on`, and optionally express the two conditional requirements using JSON Schema `allOf` / `if` / `then` so schema-based callers and AI tools see them structurally.
- **Confidence:** high

---

### 7. Coverage and supply-chain gaps in `test_model.py` and `build.sh`
- **Severity:** gap
- **Where:** `test_model.py` (lines 285–295, 316–317, 380–395, 517–527, 606–684), `build.sh`
- **Finding:** Several material input classes are never tested in `test_model.py`, and the local hash check in `test_model.py` cannot detect a `section_75_cca.mjs` that was edited and re-hashed without recompiling `MODEL.bend`.
- **Evidence:**
  1. **Build/supply check (`test_model.py:285–295`, `build.sh`):** `test_module_matches_the_committed_bend_source` only compares `MODEL.bend` and `section_75_cca.mjs` against `section_75_cca.mjs.sha256`. Hand-editing `section_75_cca.mjs` and updating `.sha256` passes `pytest test_model.py` (only the external `check.py`, not in this folder, rebuilds and compares byte-for-byte). `build.sh` also does not hash `LAWS.bend`, `PROOF.bend`, `run_model.mjs`, or verify the `bend` version.
  2. **Well-formed `linked_credit` facts when `finances_only_this_supply: false`:** `_random_purchase` (lines 380–395) only populates extra `linked_credit` keys when `finances_only_this_supply` is `True`, and `test_a_badly_formed_fact_is_refused_even_where_it_is_not_needed` (lines 665–684) only tests *malformed* extra keys when it is `False`. Well-formed extra keys with `finances_only_this_supply: false` are never tested.
  3. **`other_security_given` missing from boundary test:** `test_renovation_exception_dates_and_security` (lines 517–527) tests `secured_on_land` at `2016-03-20` and `2016-03-21` but omits `other_security_given`.
  4. **Zero pence for `cash_value_pence` and `amount_of_credit_pence`:** `CASH_VALUES` (line 316) starts at `10_000` and `CREDITS` (line 317) starts at `500_000`; `0` is never generated for either.
  5. **Refusal gaps (`test_the_runner_refuses_what_it_cannot_answer`, lines 606–662):** Never tests arrays where objects are expected (`agreement: []`, `transaction: []`, `linked_credit: []`, `supplier: []`, `repayment_by_periods: []`), `repayment_by_periods: null` or unknown keys inside `repayment_by_periods` or wrong types on `must_clear_each_period_in_one_payment`, non-object elements in `items` (`items: [null]`, `items: [1]`), non-null wrong types on required booleans (`regulated: "true"`, `paid_with_this_credit: 1`), or prototype key strings (`credit_use: "toString"`, `"constructor"`, `"__proto__"`).
  6. **JSON-only test harness:** Because `_answers` passes cases through JSON over stdin, JS-only inputs (`undefined`, `NaN`, `Infinity`, `-0`, sparse arrays, non-plain objects) are never exercised.
- **Suggested change:** Expand `test_renovation_exception_dates_and_security` to cross `other_security_given`, add `0` to `CASH_VALUES`/`CREDITS`, add a test for valid extra `linked_credit` fields when `finances_only_this_supply` is `false`, add the missing refusal cases above, and add a small Node unit test for JS-only inputs (`NaN`, `Infinity`, sparse arrays, `new Date()`, prototype inheritance).
- **Confidence:** high

---

### 8. Four section 75A boundary laws in `LAWS.bend` do not call any section 75A function, and two early-application laws carry a redundant hypothesis
- **Severity:** gap
- **Where:** `LAWS.bend` (lines 55–60, 82–87, 750–760)
- **Finding:** Four laws named as section 75A boundary claims only evaluate `M.more` on literal sums and never call `M.available_a` or `M.grounds_a`, so they hold regardless of what section 75A does; and the two `before_30_april_2010_...` laws require a redundant second ordering hypothesis `h2`.
- **Evidence:**
  ```bend
  law a_cash_value_of_exactly_30000_pounds_is_outside_section_75a:
    {M.more(M.Sum{30n, 0n, 0n}, M.Sum{30n, 0n, 0n}) == False{} : Bool}
  law a_cash_value_of_30000_pounds_and_a_penny_is_over_the_floor:
    {M.more(M.Sum{30n, 0n, 1n}, M.Sum{30n, 0n, 0n}) == True{} : Bool}
  law credit_of_exactly_60260_pounds_does_not_exceed_it:
    {M.more(M.Sum{60n, 260n, 0n}, M.Sum{60n, 260n, 0n}) == False{} : Bool}
  law credit_of_60260_pounds_and_a_penny_exceeds_it:
    {M.more(M.Sum{60n, 260n, 1n}, M.Sum{60n, 260n, 0n}) == True{} : Bool}
  ```
  If `grounds_a` were changed to ignore `value` and `credit` completely, all four laws would still hold (they are true of any `M.more` that is irreflexive and orders `1p > 0p`). While the general laws at lines 574–607 and 704–723 do connect `M.available_a` to `M.more`, these four laws' names overstate what they prove individually.
  Similarly, `before_30_april_2010_no_early_application_brings_in_the_charge_card_words` (lines 55–60) and `before_30_april_2010_no_early_application_brings_in_section_75a` (lines 82–87) take both `h1: M.before(made, Date{2010n, 4n, 30n}) == True{}` and `h2: M.before(made, Date{2011n, 2n, 1n}) == True{}` (or `2010-06-11`), because transitivity of `M.before` is not proved.
- **Suggested change:** Either state the four boundary laws directly in terms of `M.available_a` (or rename them to reflect that they are facts about `M.more`), and prove a `before_carries` transitivity lemma (analogous to `not_more_carries` in `PROOF.bend`) so `h2` can be dropped from the two `before_30_april_2010_...` laws.
- **Confidence:** high

---

### 9. `run_model.mjs` accepts `-0` for pence amounts and returns `-0` in `cash_price_pence`
- **Severity:** improvement
- **Where:** `run_model.mjs` (lines 58–71, 256)
- **Finding:** `pence()` uses `Number.isSafeInteger(value)` and `value < 0`, both of which allow `-0`, so `-0` propagates unchanged into `section_75.items[i].cash_price_pence` and into `sum(-0)` (`thousands: -0, pounds: -0, pence: -0`).
- **Evidence:** Calling `run` in JavaScript with `items: [{ cash_price_pence: -0 }]` returns `Object.is(result.section_75.items[0].cash_price_pence, -0) === true` (it is masked when serialized to JSON, which outputs `0`).
- **Suggested change:** Normalize `value + 0` (or `value === 0 ? 0 : value`) in `pence()`, or reject `Object.is(value, -0)`.
- **Confidence:** high

---

### 10. `mutation_check.py`'s `traced()` leaves comment lines in `body`, and `plant()` ignores `returncode`
- **Severity:** improvement
- **Where:** `mutation_check.py` (lines 186, 282–284)
- **Finding:** `blocks()` attaches leading comments to the block below them, so `defined[name].split("\n", 1)[-1]` in `traced()` only drops the first comment line rather than everything up to the `def` line; any comment naming another proof in `PROOF.bend` would falsely pull that proof into `wanted` and `uses()`. Separately, `plant()` checks `"ALL PROOFS CHECK" in sound.stdout` without checking `sound.returncode == 0`.
- **Evidence:**
  ```python
  body = defined[name].split("\n", 1)[-1]
  waiting += [used for used in re.findall(r"(?<![\w.])([\w.]+)", body) if used in defined]
  ```
  If a proof block has two or more leading comment lines (or an inline comment) mentioning another proof's name, `traced()` includes that unrelated proof in `ALONE` and `uses()`, so a failure there would be falsely counted as the named claim failing on its own.
- **Suggested change:** Strip all `#` comment lines and the `def ...:` header line before scanning `body` in `traced()`, and check `sound.returncode == 0 and "ALL PROOFS CHECK" in sound.stdout` in `plant()`.
- **Confidence:** high

---

### 11. `MODEL.bend`'s `more` assumes normalized `Sum` values without enforcing it in the exported JS module
- **Severity:** improvement
- **Where:** `MODEL.bend` (lines 38–50), `section_75_cca.mjs` (lines 193–205)
- **Finding:** `more` compares `(thousands, pounds, pence)` lexicographically assuming `pounds < 1000` and `pence < 100`. `run_model.mjs` enforces this invariant via `sum()`, but `section_75_cca.mjs` exports `more`, `too_cheap`, `too_dear`, etc. directly, where unnormalized sums such as `Sum{0, 1000, 0}` and `Sum{1, 0, 0}` compare unequally.
- **Evidence:** `model.more({ $: 'Sum', thousands: 1, pounds: 0, pence: 0 }, { $: 'Sum', thousands: 0, pounds: 1000, pence: 0 })` returns `true` even though both represent £1,000.
- **Suggested change:** No code change needed if `section_75_cca.mjs` is strictly internal to `run_model.mjs`; optionally note in `MODEL.bend` that `Sum` comparison is only valid for normalized sums (`pounds < 1000`, `pence < 100`).
- **Confidence:** high

---

## Things I could not check

- **Executing Bend, Node, or pytest:** I have no runtime environment, so I could not run `bend PROOF.bend`, `bend PROOF.bend --verdict`, `node run_model.mjs`, `pytest test_model.py`, or `mutation_check.py`.
- **SHA-256 digests:** I could not compute the SHA-256 of `MODEL.bend` or `section_75_cca.mjs` to verify `section_75_cca.mjs.sha256`.
- **External files not in the packet:** `../app_scam_reimbursement/NAT.bend`, `lib/answers.mjs`, `check.py`, `check_quotations.py`, `sources.json`, and `challenges.json`.
- **Legal accuracy against statutory sources:** Excluded by scope (separate review).

---

## What is sound

- **`MODEL.bend` logic:** Traced `before`, `on_or_after`, `more`, `answerable`, `applied_early`, `charge_card_words_apply`, `section_75a_applies_to`, `regarded`, `if_knew`, `limb`, `limb_of`, `b_or_c`, `charge_card`, `grounds`, `none`, `too_cheap`, `too_dear`, `price_within`, `covered`, `each_covered`, `any_covered`, `condition_met`, `renovation_agreement`, `for_a_supplier`, `use_of`, `grounds_a`, `none_a`, `available_a`, `route`, and `route_of`. Every function matches its comments and the emitted JavaScript in `section_75_cca.mjs`.
- **Date validation and pence splitting in `run_model.mjs`:** Calendar validation in `date()` correctly handles leap years (including `2000-02-29` valid, `1900-02-29`, `2019-02-29`, `2100-02-29` refused) and zero/out-of-range months/days. `sum()` splits every safe integer from `0` to `100_000_000_000_000` cleanly with `thousands <= 10^9` (well below Bend's `2^48 - 1` Nat limit), `0 <= pounds <= 999`, `0 <= pence <= 99`, and exact boundaries at £100, £100.01, £30,000, £30,000.01, £60,260, and £60,260.01.
- **Sparse arrays and enum prototype keys in `run_model.mjs`:** `Array.from(input.items)` materializes holes as `undefined`, which `only()` refuses. `oneOf()` uses `Object.hasOwn(names, value)`, so `"toString"`, `"constructor"`, and `"__proto__"` are refused for `credit_use` and `arrangements_with_the_supplier`. All decision booleans and route/limb enums in `assess()` are delegated to `section_75_cca.mjs`.
- **Output shape vs `rule.json`:** Every key, enum value, ground string, and the `CHARGEBACK` sentence in `run_model.mjs` matches `rule.json`'s `output` schema character-for-character.
- **Planted mistakes in `mistakes.py`:** Traced all 46 entries; every `old` snippet matches `MODEL.bend` once, and every mistake genuinely falsifies its named claim in `LAWS.bend` (not merely breaking a proof's wording).
- **Worked examples in `examples.json`:** Hand-worked 20 cases (including all price/credit/date/renovation/charge-card/section-12/section-75A/both-routes cases); every expected result and `working` explanation matches its facts and the model.
- **Second working in `test_model.py`:** `_by_hand` is structurally independent of `MODEL.bend` (uses Python `datetime.date` and raw pence integers rather than lexicographical `Date` and split `Sum`).
- **Privacy and hygiene:** No personal names, email addresses, local filesystem paths, secrets, or tool-generation artefacts appear anywhere in the packet.
