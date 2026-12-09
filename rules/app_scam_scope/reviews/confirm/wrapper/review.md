| Earlier finding | Done as the record says? | Evidence |
|---|---|---|
| 2 (CLI import crash & symlink) | **yes** | `rule/run_model.mjs:282-292` resolves both `import.meta.url` and `process.argv[1]` with `realpathSync` inside a `try/catch` returning `false`. |
| 4 (Start-date test `reported_on` & duplicates) | **yes** | `rule/test_model.py:732-783` sweeps all 609 distinct days from `2023-12-01` to `2025-07-31` plus 3 far dates, each reported 10 days after `made_on`. |
| 5 (Names test pattern-binding order) | **yes** | `rule/test_model.py:1021-1026` checks `bound.replace(" ", "").split(",") == [f"t{n}" for n in range(1, 14)]` and `read == f"t{place}"`. |
| 7 (Inherited optional facts & year `0000`) | **yes** | `rule/run_model.mjs:55, 144, 156, 238` refuses `year === 0` and guards `enterprise`, `charity`, and `grounds_for_refusal` with `Object.hasOwn`. |
| 8 (Random coverage counts & missing refusal tests) | **in part** | `rule/test_model.py:449-497, 828-834, 863-875, 951, 955` adds `_hits` and most refusal cases, but omits `Object.prototype` keys (`"toString"`, `"__proto__"`, `"constructor"`) and counts only `service_user` true/false for "kind of payer". |
| 9 (Smaller points in scope: reading citation, `rule.json`, `examples.json`, check order) | **yes** | `rule/test_model.py:1034` cites reading 9; `rule/rule.json:257, 321` adds `maxItems: 6` and updates `reimbursable`; `rule/run_model.mjs:174, 240-242` checks `Array.isArray` first and allows 7 grounds into the element loop; `examples.json` typo removed. (Testing gaps and a 7-vs-6 message mismatch remain; see Findings 3 and 4.) |
| 10 (Grounds read twice) | **yes** | `rule/run_model.mjs:238-256` reads each payment's `grounds_for_refusal` once into `givenGrounds`; verified by `rule/test_model.py:956, 999`. |

---

### Findings

#### 1. `rule.json` (and `examples.json` case 1) misstate the effect of `payer.service_user` on Consumer status and on code `vii`

- **Severity**: error
- **Where**: `rule/rule.json:90, 128, 340, 372`; `rule/examples.json:33` (and `rule/MODEL.bend:203-204`)
- **Finding**: Three descriptions left over from before `payer.service_user` was introduced contradict what the model actually returns: `rule.json` states that a sending account not provided to a service user gives code `vii` (it gives code `vi` only), and that an individual or an under-limit charity is a Consumer without qualifying on `service_user`.
- **Evidence**:
  - `rule/rule.json:340, 372` (both payment and claim `cdrs_reason_codes`):
    > `vii not an APP scam: not authorised, not an APP scam, from an account the payer does not hold, into an account the payer controls, or from or into an account that is not a relevant account because of the firm that provided it or because it is not provided to a service user;`
    By `rule/rule.json:86`, whether the sending account ("from ... an account") is provided to a service user is carried by `payer.service_user`. On `{ payer: { service_user: false, individual: true }, payments: [<valid payment>] }`, `MODEL.bend:75, 145, 208` sets `payer_not_a_consumer = true` and all other 12 tests `false`, returning `cdrs_reason_codes: ["vi"]` — not `["vii"]`. Only `receiving_account.provided_to_a_service_user: false` gives code `vii`. (`MODEL.bend:203-204` has the same loose phrasing: `"from or to an account that is not a relevant account because of who provided it or to whom."`)
  - `rule/rule.json:90` (`payer.individual`): `"The payer is an individual. An individual is a Consumer whatever their business."`
  - `rule/rule.json:128` (`payer.charity`): `"It is a Consumer if its annual income is less than 1 million pounds."`
  - `rule/examples.json:33` (case 1 `working`): `"An individual is a Consumer whatever else is true of them."`
    Concrete cases: `{ service_user: false, individual: true }` and `{ service_user: false, individual: false, charity: { annual_income_pence: 0 } }` both return `payer_is_a_consumer: false`.
- **Suggested change**:
  - In `rule/rule.json:340, 372`, distinguish the two accounts: `"from or into an account provided by an excluded firm, or into an account not provided to a service user"` (and tighten `MODEL.bend:203-204` similarly).
  - In `rule/rule.json:90`, `rule/rule.json:128`, and `rule/examples.json:33`, qualify with `service_user` (e.g., `"An individual who is a service user is a Consumer whatever their business."` / `"It is a Consumer if it is a service user and its annual income is less than 1 million pounds."`).
- **Confidence**: high

---

#### 2. Input properties other than `grounds_for_refusal` are read 2–6 times in `run_model.mjs`, so stateful getters can throw `TypeError` or bypass `only()`

- **Severity**: error
- **Where**: `rule/run_model.mjs:75, 141-164, 195-218, 229-232`
- **Finding**: While point 10 fixed reading `grounds_for_refusal` once, every other property of the claim, payer, enterprise, charity, payment, and accounts is still read multiple times (`given()` reads each required key once before validation reads it again; `input.enterprise` is read 6 times; `input.charity`, `p.sending_account`, and `p.receiving_account` are each read 4 times). A getter whose return value changes between reads can bypass `only()` or throw an uncaught `TypeError` rather than a `RangeError`.
- **Evidence**:
  In `rule/run_model.mjs:144-154`:
  ```js
  if (!Object.hasOwn(input, 'enterprise') || input.enterprise === undefined) {
    ...
  } else {
    only(input.enterprise, ENTERPRISE, 'an enterprise');
    given(input.enterprise, ENTERPRISE, 'an enterprise');
    Object.assign(payer, {
      enterprise: true,
      persons: whole(input.enterprise.persons_employed, ...),
      turnover: millions(whole(input.enterprise.annual_turnover_euro_cents, ...)),
      balance_sheet: millions(whole(input.enterprise.annual_balance_sheet_euro_cents, ...)),
    });
  }
  ```
  Concrete JS case:
  ```js
  let reads = 0;
  const payer = {
    service_user: true,
    individual: false,
    get enterprise() {
      return ++reads <= 3
        ? { persons_employed: 1, annual_turnover_euro_cents: 1, annual_balance_sheet_euro_cents: 1 }
        : null;
    },
  };
  assess({ payer, payments: [validPayment] });
  ```
  Reads 1–3 satisfy line 144, `only()`, and `given()`; read 4 at line 151 evaluates `null.persons_employed` and throws `TypeError`, violating the wrapper's `RangeError` contract. The same occurs on `input.charity` (lines 156, 159, 160, 163), `p.sending_account` (lines 194, 200–202), and `p.receiving_account` (lines 194, 209–211). Similarly, returning an object with an unknown key on reads 3+ bypasses `only()`.
- **Suggested change**: Read each own property once into a local variable or plain snapshot (for example, have `given(object, names, what)` return `{ [key]: value }` from a single lookup per key, and bind `const enterprise = own(input, 'enterprise')` and `const charity = own(input, 'charity')` once). Add a getter test for `enterprise` / `sending_account` alongside the `grounds_for_refusal` getter test in `_GAP`.
- **Confidence**: high

---

#### 3. Gaps in `test_model.py` for Findings 8 and 9: seven grounds, `null` grounds with an unassessed sibling, `Object.prototype` keys, and payer-kind coverage

- **Severity**: gap
- **Where**: `rule/test_model.py:458, 494-497, 835-837, 880-887, 935-1000`
- **Finding**: Four specific cases from Findings 8 and 9 are either missing from `test_model.py` or constructed so they do not exercise the bug they are meant to guard against.
- **Evidence**:
  1. **Seven grounds (Finding 9)**: `run_model.mjs:174` raised the cap from 6 to 7 so that all 7 grounds from `app_scam_reimbursement` (including `before_7_october_2024`) produce the dedicated `before_7_october_2024` refusal rather than a length error. Neither `_spoilt()` nor `_GAP` passes a 7-element `grounds_for_refusal` list (`huge_grounds` at line 947 has length 50,000,001).
  2. **`grounds_for_refusal: null` on one of two in-scope payments (Finding 9)**: `test_model.py:885` tests `_with(assessed, ["payments", 0, "grounds_for_refusal"], None)`, where `assessed` already gives payment 1 `grounds_for_refusal: []`. Because both payments have grounds, even the old check order passed the partial-grounds check and returned `"must be a list"`. The regression case from Finding 9 — `_with(good, ["payments", 0, "grounds_for_refusal"], None)` (payment 1 has no `grounds_for_refusal`) — is never tested (nor are lines 882–884 tested against `good`).
  3. **`Object.prototype` keys (Finding 8)**: Finding 8 explicitly named `"toString"`, `"__proto__"`, and `"constructor"` in `provided_by` and `grounds_for_refusal`. `test_model.py:835` only tests `("bank", "", None, 3, "Credit_Union")`, and lines 880–887 only test `"bad_luck"` and `"before_7_october_2024"`.
  4. **"Kind of payer" coverage count (Finding 8)**: `test_model.py:450, 494` (and `reviews/README.md`) state that `_hits` counts every "kind of payer", but line 458 only tracks `{"service user": 0, "not a service user": 0}` — it does not track individuals, microenterprises, non-micro enterprises, qualifying/non-qualifying charities, payers with both `enterprise` and `charity`, or payers with none of the three.
- **Suggested change**:
  - In `_spoilt()`, add a 7-ground case containing all 6 valid grounds plus `"before_7_october_2024"` asserting `"cannot have found"` (and an 8-ground case); test non-list/`null` `grounds_for_refusal` on `good` (where the sibling in-scope payment has no grounds); and add `"toString"`, `"__proto__"`, and `"constructor"` to the `provided_by` and `grounds_for_refusal` refusal cases.
  - In `_hits()`, add counters for the payer categories (`individual`, `microenterprise`, `non-micro enterprise`, `small charity`, `large charity`, `enterprise and charity`, `none of the three`).
- **Confidence**: high

---

#### 4. `run_model.mjs` says `"must list no more than 7 grounds"` for oversized lists, contradicting `rule.json`'s `"maxItems": 6`

- **Severity**: improvement
- **Where**: `rule/run_model.mjs:174`; `rule/rule.json:257`; `rule/test_model.py:984`
- **Finding**: Passing `Object.keys(GROUNDS).length + 1` (7) to `each()` lets a 7-ground list reach the `before_7_october_2024` check, but makes lists of 8 or more grounds fail with `"must list no more than 7 grounds"`. That contradicts `rule.json`'s `"maxItems": 6` and implies a 7-element list can be valid, when no 7-element list is ever accepted (there are only 6 valid grounds and duplicates are refused).
- **Evidence**:
  `rule/run_model.mjs:174`: `const names = each(value, name, Object.keys(GROUNDS).length + 1, 'grounds');`
  `rule/rule.json:257`: `"maxItems": 6`
  Concrete case: `grounds_for_refusal: Array(8).fill('reported_late')` (or `huge_grounds` in `test_model.py:947, 984`) refuses with `"payments[0].grounds_for_refusal must list no more than 7 grounds"`.
- **Suggested change**: Keep letting length 7 enter the element loop so `before_7_october_2024`, unknown-ground, and duplicate messages fire for 7 items, but when `value.length > 7`, refuse with `"must list no more than 6 grounds"` (matching `rule.json` and the actual accepted maximum), and update `test_model.py:984`.
- **Confidence**: high

---

#### 5. `each()` uses `Array.from()`, allowing a custom `[Symbol.iterator]` or `Array` subclass to bypass length and gap checks

- **Severity**: improvement
- **Where**: `rule/run_model.mjs:82-86`
- **Finding**: `each()` validates `value.length <= most` and then calls `Array.from(value)`, which invokes `value[Symbol.iterator]` rather than reading own indexed slots `0..value.length - 1`.
- **Evidence**:
  ```js
  const each = (value, name, most, things) => {
    if (!Array.isArray(value)) refuse(`${name} must be a list`);
    if (value.length > most) refuse(`${name} must list no more than ${most} ${things}`);
    return Array.from(value);
  };
  ```
  - Concrete case 1 (length bypass): `const p = [validPayment]; p[Symbol.iterator] = function* () { for (let i = 0; i < 1001; i++) yield validPayment; };` has `Array.isArray(p) === true` and `p.length === 1 <= 1000`, yet `Array.from(p)` returns 1,001 entries, bypassing `MOST_PAYMENTS = 1000` (and setting `p[Symbol.iterator] = null` throws `TypeError`).
  - Concrete case 2 (inherited gap): `class Sub extends Array {} Sub.prototype[1] = validPayment; const g = new Sub(3); g[0] = g[2] = validPayment;` passes `Array.from(g)` without refusing the missing own slot `1`.
- **Suggested change**: Copy slots directly with a `for (let i = 0; i < value.length; i++)` loop reading `Object.hasOwn(value, i) ? value[i] : undefined`.
- **Confidence**: high

---

#### 6. Minor hygiene and regression-test gaps in `test_model.py`

- **Severity**: improvement
- **Where**: `rule/test_model.py:432, 747` (and `rule/run_model.mjs:282-292`)
- **Finding**: Three small issues in `test_model.py`: `_random_claim` computes `_random_day(rng)` twice per payment and discards the first result; `_START_CHECK` contains a stale comment saying refused pairs are left out of the comparison; and Finding 2's CLI fixes (non-file `process.argv[1]` and symlink execution) have no automated tests.
- **Evidence**:
  - `rule/test_model.py:432`: `{**_payment(_random_day(rng)), **{"made_on": _random_day(rng)}}` immediately overwrites `made_on`.
  - `rule/test_model.py:747`: `// A pair the other rule refuses is answered with null, and left out of the comparison.` — in fact line 777 asserts `assert None not in theirs`, failing the test if any pair is refused.
  - `test_model.py` never imports `run_model.mjs` with a non-existent `process.argv[1]` (e.g. `node -e "import(...)" nonexistent`) nor invokes `run_model.mjs` via a symlink.
- **Suggested change**: Simplify line 432 to `_payment(_random_day(rng))`, update line 747's comment to match line 777, and add a small test covering Finding 2's two CLI cases.
- **Confidence**: high

---

### Things I could not check

- **Executing `node` and `pytest`**: I have no shell/runtime environment, so all code, regexes, coverage counts, and examples were verified by static analysis and hand calculation.
- **`app_scam_scope.mjs` and `app_scam_scope.mjs.sha256`**: Not in the packet, so I could not verify the compiled JS output matches `MODEL.bend` or its recorded SHA-256 hash.
- **`../app_scam_reimbursement/`**: Not in the packet, so I could not verify that `app_scam_reimbursement` accepts `0001-01-01` and `2200-01-10` in `test_the_start_date_agrees_with_app_scam_reimbursement` or compare its `rule.json` enum directly.
- **`LAWS.bend`, `PROOF.bend`, `README.md`, and `mistakes.py`**: Out of scope / not in the packet, so I could not verify the bodies of `LAWS.bend`'s `the_test_*_is_its_fact` laws or Finding 9's three particular claims.

---

### What is sound

- **Calendar validation (`rule/run_model.mjs:51-62`)**: Refuses year `0000`, avoids JS's `Date.UTC(0..99)` 1900-offset quirk by starting from `2000` and calling `setUTCFullYear(year)`, and correctly validates proleptic Gregorian leap years (`0004`, `2000`, `2024` accepted; `0100`, `2023`, `2100` Feb 29 rejected) and month/day bounds (`00`, `13`, `30` Feb rejected).
- **Money splitting and integer limits (`rule/run_model.mjs:31, 36, 38-42, 91`)**: `LARGEST = 2^48 - 1` matches `rule.json`, `Number.isSafeInteger` rejects floats, `NaN`, `Infinity`, `BigInt`, strings, and booleans, and `millions()` splits `99,999,999`, `100,000,000`, `199,999,999`, `200,000,000`, `200,000,001`, and `LARGEST` accurately for `MODEL.bend:42-52`.
- **`payer.service_user` wiring (`rule/run_model.mjs:95, 102, 138-143`; `rule/rule.json:79, 84-87, 181-185`)**: `service_user` is required on `payer`, passed to `Payer.service_user` in `MODEL.bend:62, 75`, removed from `SENDING`, and rejected as an unknown key if passed on `sending_account`.
- **Own-property guards and single-read of `grounds_for_refusal` (`rule/run_model.mjs:130, 144, 156, 182, 238-256`)**: Prototype properties on `PROVIDERS`, `GROUNDS`, `enterprise`, `charity`, and `grounds_for_refusal` are ignored/refused, and `grounds_for_refusal` is read once before validation.
- **CLI entry guard (`rule/run_model.mjs:282-292`)**: Both paths are resolved with `realpathSync` inside `try/catch`, fixing both symlink execution and non-file `process.argv[1]` imports.
- **Start-date sweep and names test (`rule/test_model.py:732-783, 1012-1029`)**: The sweep covers 609 consecutive days (`2023-12-01` to `2025-07-31`) plus 3 boundary/far dates with `reported_on = made_on + 10 days` (crossing `2024-10-07` on 10 payments), and the names test verifies all 13 `Tests` field names in `MODEL.bend:134` against the exact binding order `t1..t13` and return slot `t{place}` in `LAWS.bend`.
- **Independence of `_by_hand` (`rule/test_model.py:127-254`)**: Uses Python `date.fromisoformat`, exact unsplit integer thresholds, and Python `any`/set comprehension rather than `MODEL.bend`'s `Date`/`Millions`/`Cons`-list recursion, so arithmetic, date-comparison, and list-folding bugs cannot be shared.
- **Worked examples in `rule/examples.json`**: Hand-worked all 9 code-`vii` examples (cases 13, 16, 17, 20, 21, 22, 23, 25, 29) and all 6 new examples (cases 8, 9, 12, 19, 32, 33); every `expect` block matches hand calculation against `MODEL.bend`. (Only case 1's `working` text has the stale sentence noted in Finding 1.)
