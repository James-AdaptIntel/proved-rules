### Findings

#### 1. Sparse arrays in `sent_to_receiving_firms_pence` silently drop entries and can bypass `minItems: 1`
- **Severity:** error
- **Where:** `run_model.mjs:62`
- **Finding:** `Array.prototype.map` and `Array.prototype.reduceRight` both skip empty slots (holes) in sparse arrays. A sparse array therefore bypasses `whole(...)` validation on the missing slots and silently produces a shorter list — or an empty list if all slots are holes.
- **Evidence:**
  ```js
  const sent = list(input.sent_to_receiving_firms_pence.map(p => whole(p, 'sent_to_receiving_firms_pence')));
  ```
  - Input: `{ ...validDefaults, sent_to_receiving_firms_pence: [100000, , 200000] }` (length 3, index 1 is a hole).
    - **Returns:** `{ reimbursable: true, ..., loss_pence: 300000, receiving_firms_owe_pence: [48333, 96666], ... }` (2 firms instead of 3).
    - **Should return:** throw `RangeError`.
  - Input: `{ ...validDefaults, sent_to_receiving_firms_pence: new Array(2) }` (length 2, all holes).
    - **Returns:** `{ reimbursable: true, ..., loss_pence: 0, receiving_firms_owe_pence: [], ... }`.
    - **Should return:** throw `RangeError`.
- **Suggested change:** Iterate with a standard `for (let i = 0; i < arr.length; i++)` loop (or check `!(i in arr)`) so holes are read as `undefined` and rejected by `whole`.
- **Confidence:** high

#### 2. `run(null)` or `run(undefined)` throws `TypeError` instead of `RangeError`, and extra keys are accepted despite `additionalProperties: false`
- **Severity:** error
- **Where:** `run_model.mjs:56-72`, `rule.json:93`
- **Finding:** `worked(input)` accesses properties on `input` without checking that `input` is a non-null plain object, so `run(null)` or `run(undefined)` throws `TypeError` rather than `RangeError` (contrary to the README's contract). It also ignores unknown properties, contradicting `rule.json`'s `"additionalProperties": false`.
- **Evidence:**
  ```js
  function worked(input) {
    const maximum = whole(input.maximum_reimbursement_pence, 'maximum_reimbursement_pence');
  ```
  - Input: `run(null)` -> throws `TypeError: Cannot read properties of null (reading 'maximum_reimbursement_pence')`; should throw `RangeError`.
  - Input: `run({ ...validDefaults, sent_to_receiving_firms_pence: [100000], extra_field: 1 })` -> returns an answer; `rule.json` forbids additional properties (`lib_schema.mjs` rejects it with `extra_field: is not an expected property`).
- **Suggested change:** At the start of `worked(input)`, check `if (typeof input !== 'object' || input === null || Array.isArray(input)) throw new RangeError(...)`, and reject any key not in the 10 expected input keys.
- **Confidence:** high

#### 3. Multi-firm claims can also hit the `2^48 - 1` limit via `2 * total(sent)` even when `shared * sent` fits (including refused claims)
- **Severity:** gap
- **Where:** `app_scam_reimbursement.mjs:218`, `README.md:277-285`, `rule.json:70`
- **Finding:** `README.md` and `rule.json` state that a multi-firm claim is refused when `shared * sent_i > 2^48 - 1`. In `app_scam_reimbursement.mjs`, `$proportion` also checks `nat_chk(2 * _value_0)`, so any multi-firm claim with `total(sent) >= 2^47` (`140,737,488,355,328` pence) throws `RangeError` even if `shared` is `0` (e.g. a refused claim or `maximum_reimbursement_pence: 0`).
- **Evidence:**
  ```js
  function $proportion(_whole_0, _base_0, _value_0, _sent_0) {
    if (_whole_0) {
      return $Nat_div(_base_0, 2);
    } else {
      return $Nat_div(nat_chk(_base_0 * _sent_0), nat_chk(2 * _value_0));
    }
  }
  ```
  - Input: `{ ...validDefaults, maximum_reimbursement_pence: 0, sent_to_receiving_firms_pence: [140737488355328, 1] }` (or any refused claim with `sent_to_receiving_firms_pence: [140737488355328, 1]`).
  - **Returns:** throws `RangeError: too large to work out exactly (bend: a Nat past the largest immediate 2^48-1)`.
  - Note: the two stated thresholds for the figures on file (`£331,147.03` and `£331,537.07`) are arithmetically exact (`8,500,000 * 33,114,703 <= 2^48 - 1 < 8,500,000 * 33,114,704` and `8,490,000 * 33,153,707 <= 2^48 - 1 < 8,490,000 * 33,153,708`), so this only affects claims where `shared` is small or zero and `total(sent) >= 2^47`.
- **Suggested change:** Document the `total(sent) >= 2^47` multi-firm limit in `README.md` and `rule.json` (and add a test for it in `test_model.py`), or short-circuit `base == 0n` in `MODEL.bend`'s `contribution`.
- **Confidence:** high

#### 4. `_random_claim` in `test_model.py` almost never generates an ordinary loss between `maximum_excess` and `maximum - 1`
- **Severity:** gap
- **Where:** `test_model.py:173-185`
- **Finding:** In `_random_claim`, `loss` is chosen from `0`, `< max(maximum_excess, chosen, 1)`, `maximum - 1`, `maximum`, `maximum + 1`, or `> maximum`. Whenever `chosen <= maximum_excess`, no branch ever produces a loss strictly between `maximum_excess` and `maximum - 1`, leaving the most common everyday claim range untested by the 3,000 random claims.
- **Evidence:**
  ```python
    kind = rng.randrange(7)
    if kind == 0:
        loss = 0
    elif kind == 1:
        loss = rng.randrange(0, max(maximum_excess, chosen, 1))
    elif kind == 2:
        loss = max(maximum - 1, 0)
    elif kind == 3:
        loss = maximum
    elif kind == 4:
        loss = maximum + 1
    else:
        loss = maximum + 1 + rng.randrange(0, 90_000_000)
  ```
- **Suggested change:** Add a branch generating `rng.randrange(maximum_excess + 1, maximum)` (when `maximum_excess + 1 < maximum`).
- **Confidence:** high

#### 5. `Found.vulnerable` in `MODEL.bend` is dead code and is not covered by any law or example
- **Severity:** gap
- **Where:** `MODEL.bend:40-43`
- **Finding:** `Found.vulnerable` is exported in `app_scam_reimbursement.mjs` but never called in `MODEL.bend`, `LAWS.bend`, `PROOF.bend`, or `run_model.mjs`. Mutating it (e.g. to `Bool.not(vulnerable)` or `False{}`) passes `bend PROOF.bend` and all 30 worked examples.
- **Evidence:**
  ```bend
  def Found.vulnerable(found: Found) -> Bool:
    match found:
      case Found{vulnerable, negligent, fraud, dispute, unlawful, late}:
        vulnerable
  ```
  - If changed to return `False{}`, `model['Found.vulnerable']({ $: 'Found', vulnerable: true, negligent: false, fraud: false, dispute: false, unlawful: false, late: false })` returns `false` instead of `true`, with no law or test failing.
- **Suggested change:** Remove `Found.vulnerable` from `MODEL.bend` if unused.
- **Confidence:** high

#### 6. Hash check in `test_model.py` does not prove `app_scam_reimbursement.mjs` was compiled from `MODEL.bend`, and `build.sh` skips `--verdict`
- **Severity:** gap
- **Where:** `test_model.py:67-79`, `build.sh:6-10`
- **Finding:** `test_module_matches_the_committed_bend_source` only verifies that `MODEL.bend` and `app_scam_reimbursement.mjs` match `app_scam_reimbursement.mjs.sha256`; a manual edit to `app_scam_reimbursement.mjs` accompanied by an updated `.sha256` file passes pytest without running `bend`. Additionally, `build.sh` runs `bend PROOF.bend` rather than `bend PROOF.bend --verdict`.
- **Evidence:** `build.sh:7` runs `bend PROOF.bend`; `test_model.py:73-79` compares SHA-256 digests against the committed `.sha256` file without invoking `bend`.
- **Suggested change:** Document that CI/release should run `build.sh` (or compare `bend MODEL.bend -o` output) when `bend` is available, and consider running `bend PROOF.bend --verdict` in `build.sh` when Lean is available.
- **Confidence:** high

#### 7. Unfilled placeholder text in `README.md` and future-dated `checked_on`
- **Severity:** improvement
- **Where:** `README.md:360`, `README.md:17`, `rule.json:58`
- **Finding:** `README.md` contains an unfilled editorial placeholder `(the tally is filled in when this review is recorded)`. Also, `rule.json` (`"checked_on": "2026-12-08"`) and `README.md` (`"Sources, read 8 December 2026"`) carry a date in December 2026; verify whether this is intentional.
- **Evidence:** `README.md:360`: ``[`challenges.json`](challenges.json) records every attempt to find fault with this rule and what came of it: (the tally is filled in when this review is recorded).``
- **Suggested change:** Fill in or remove the placeholder before publication, and verify the `checked_on` date.
- **Confidence:** high

#### 8. `test_the_runner_refuses_what_it_cannot_answer` omits several invalid input shapes, and `mutation_check.py` omits `unlawful_purpose`
- **Severity:** improvement
- **Where:** `test_model.py:293-325`, `mutation_check.py:39-160`
- **Finding:** `test_the_runner_refuses_what_it_cannot_answer` does not test `null`, `NaN`, `Infinity`, non-array `sent_to_receiving_firms_pence`, sparse arrays, or extra keys. In `mutation_check.py`, 4 of the 5 refusal grounds (`negligent`, `late`, `dispute`, `fraud`) have planted mutants, while `unlawful` does not.
- **Evidence:** `test_model.py:304-319` only tests missing keys, `-1`, `1.5`, `"100"`, `[]`, `"true"`, and `0`.
- **Suggested change:** Add the missing invalid-input cases to `test_the_runner_refuses_what_it_cannot_answer` and an `unlawful_purpose` mutant to `mutation_check.py`.
- **Confidence:** high

---

### Things I could not check
- `NAT.bend` was not included in the packet, so its lemmas were not inspected for `unsafe` or assumed axioms (relying on the packet's statement that `bend PROOF.bend --verdict` checks everything with the Lean-verified kernel).
- None of the code, proofs, or tests could be executed in this environment.
- Whether `app_scam_reimbursement.mjs.sha256` currently matches `MODEL.bend` and `app_scam_reimbursement.mjs` (the `.sha256` file was not included).

### What is sound
- **Arithmetic exactness in `app_scam_reimbursement.mjs`:** Every addition (`$total`, `$of_a_claim`) and multiplication (`$proportion`) passes through `nat_chk` (`<= 2^48 - 1`). Because `total(sent) <= 2^48 - 1`, `base <= 2^48 - 1` in `$proportion`, and for `0 <= a <= 2^48 - 1` and `b >= 1`, `Math.trunc(a / b)` in IEEE 754 float64 cannot round up to an integer (which would require `a + 1 >= 2^53`). `nat_divmod(a, 0)` returns `0`, matching Bend's `Nat.div`. `Nat.is_eq(sent, 1n+v)` in `$of_a_claim` uses exact safe-integer comparison.
- **`receiving_firms_owe_total_pence` and `grounds_for_refusal`:** `run_model.mjs` computes `owedTotal` via `model['total'](owed)` (matching `MODEL.bend`'s `borne`), and `GROUNDS` matches `MODEL.bend`'s `reimbursable` and `rule.json`'s `enum` in the exact same order.
- **`PROOF.bend` and `LAWS.bend`:** No law has vacuous hypotheses, no helper law assumes its conclusion, and nothing is marked unsafe or assumed.
- **Planted mutants (`mutation_check.py`):** All 21 mutants genuinely falsify the specific law they name in `LAWS.bend` (not merely breaking proof wording).
- **Worked examples (`examples.json`):** Recomputed 18 cases (cases 1–11, 13–15, 17–18, 29–30) from `MODEL.bend`; all expected values and `working` descriptions match.
- **No private data:** No personal names, email addresses, local file paths, or secrets appear anywhere in the packet.
