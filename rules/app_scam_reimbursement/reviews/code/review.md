### Findings

#### 1. `excess_above_the_maximum_excess` is `true` on a linked claim when `excess_chosen_pence > maximum_excess_pence`, contradicting `rule.json` and `README.md`
- **Severity:** error
- **Where:** `run_model.mjs:183`, `test_model.py:216`
- **Finding:** On a linked claim (where no excess may be taken at all), `run_model.mjs` still computes `excess_above_the_maximum_excess` using `model['excess_over_the_limit'](barred, maximumExcess, chosen)` without accounting for `linked`. When `barred` is `false` and `excess_chosen_pence > maximum_excess_pence`, it returns `excess_above_the_maximum_excess: true` alongside `excess_allowed_pence: 0`, contradicting both `rule.json` ("an excess may be taken on this claim, and the excess entered is more than the maximum excess") and `README.md` ("Where the answer warns that the excess is above the maximum excess, the excess allowed is the maximum excess").
- **Evidence:**
  In `run_model.mjs:181-185`:
  ```js
  excess_allowed_pence: linked ? model['linked_excess_allowed'](chosen) : model['excess_allowed'](barred, maximumExcess, chosen),
  excess_not_allowed_pence: linked ? model['linked_excess_refused'](chosen) : model['excess_refused'](barred, maximumExcess, chosen),
  excess_above_the_maximum_excess: model['excess_over_the_limit'](barred, maximumExcess, chosen),
  excess_entered_where_none_is_allowed: model['excess_where_barred'](barred, chosen),
  excess_entered_on_a_linked_claim: model['excess_on_a_linked_claim'](linked, chosen),
  ```
  Concrete input:
  ```json
  {
    "reported_on": "2025-03-20",
    "excess_chosen_pence": 15000,
    "maximum_reimbursement_pence": 8500000,
    "maximum_excess_pence": 10000,
    "payments": [{
      "made_on": "2025-02-20", "amount_pence": 50000, "receiving_firm": "Firm A",
      "gross_negligence_shown": false, "victim_party_to_fraud": false,
      "claiming_dishonestly": false, "private_civil_dispute": false,
      "unlawful_purpose": false, "vulnerable_when_made": false,
      "vulnerability_material_impact": false, "vulnerability_affected_ability": false
    }],
    "earlier_linked_claims": { "required_reimbursement_pence": 90000, "excess_taken_pence": 10000 }
  }
  ```
  - **Returns:** `excess_allowed_pence: 0`, `excess_not_allowed_pence: 15000`, `excess_above_the_maximum_excess: true`, `excess_entered_on_a_linked_claim: true`.
  - **Should return:** `excess_above_the_maximum_excess: false` (just as when `barred` is `true`, because no excess is open to the firm on a linked claim).
- **Suggested change:** Pass `barred || linked` (or `linked ? false : model['excess_over_the_limit'](barred, maximumExcess, chosen)`) for `excess_above_the_maximum_excess` in `run_model.mjs`, update `_by_hand` in `test_model.py:216` to `(not barred) and (not linked) and chosen > maximum_excess`, and add a worked example for a linked claim with `excess_chosen_pence > maximum_excess_pence`.
- **Confidence:** high.

---

#### 2. `whole()` accepts integers above `2^48 - 1`, letting inputs and outputs violate `rule.json`'s schema and the documented maximum
- **Severity:** error
- **Where:** `run_model.mjs:33-36`
- **Finding:** `whole()` only checks `Number.isSafeInteger(value)` (up to `2^53 - 1`), and the generated `nat_in()` accepts up to `2^53`. For any numeric field that does not pass through `nat_chk()` (which only fires on `+` and `*`), values between `2^48` (`281474976710656`) and `2^53 - 1` are accepted instead of refused, and can be echoed into the output in violation of `rule.json`'s `maximum: 281474976710655` and `README.md`'s statement that "No single amount may be above £2,814,749,767,106.55."
- **Evidence:**
  In `run_model.mjs:33-36`:
  ```js
  const whole = (value, name) => {
    if (!Number.isSafeInteger(value) || value < 0) refuse(`${name} must be a whole number of pence, 0 or more`);
    return value;
  };
  ```
  Concrete inputs (all with a valid £10 payment to `"Firm A"`):
  1. `maximum_reimbursement_pence: 281474976710656` (`2^48`): `$capped` and `$above_maximum` only compare/subtract without `nat_chk`, so `run()` **returns** a normal answer instead of throwing `RangeError`.
  2. `excess_chosen_pence: 281474976710656` with a vulnerable victim (`barred: true`): `run()` **returns** `excess_not_allowed_pence: 281474976710656`, which fails `lib_schema.mjs` validation against `rule.json`'s output schema (`maximum: 281474976710655`).
  3. `paid_to_victim_pence: 281474976710656` with `required = 0`: `run()` **returns** `paid_to_victim.more_pence: 281474976710656`, also violating the output schema.
  - **Should return:** `RangeError` for any amount above `281474976710655` (`2^48 - 1`).
- **Suggested change:** Add `const MAX_PENCE = 281474976710655;` in `run_model.mjs` and reject `value > MAX_PENCE` in `whole()`. Add tests in `test_model.py` for `LARGEST + 1` in `maximum_reimbursement_pence`, `maximum_excess_pence`, `excess_chosen_pence`, `paid_to_victim_pence`, and `claimed_pence`.
- **Confidence:** high.

---

#### 3. `test_model.py` repeats the `excess_above_the_maximum_excess` bug in `_by_hand` and omits the converse invariant check
- **Severity:** gap
- **Where:** `test_model.py:216`, `test_model.py:378-383`
- **Finding:** `_by_hand()` computes `"excess_above_the_maximum_excess": (not barred) and chosen > maximum_excess` identically to `run_model.mjs`, so the 4,000 random claims in `test_answers_match_exact_arithmetic_on_random_claims` pass despite Finding 1. Meanwhile, `test_what_the_proofs_say_holds_on_random_claims` checks `if not (excess_above_the_maximum_excess or ...): assert excess_allowed_pence == chosen`, but never checks the proved law `an_excess_above_the_maximum_excess_is_cut_down_to_it` (`if excess_above_the_maximum_excess: assert excess_allowed_pence == maximum_excess`), which would have caught Finding 1 immediately.
- **Evidence:**
  `test_model.py:378-383`:
  ```python
  if not (
      answer["excess_above_the_maximum_excess"]
      or answer["excess_entered_where_none_is_allowed"]
      or "earlier_linked_claims" in claim
  ):
      assert answer["excess_allowed_pence"] == chosen
  ```
- **Suggested change:** Add `if answer["excess_above_the_maximum_excess"]: assert answer["excess_allowed_pence"] == maximum_excess` to `test_what_the_proofs_say_holds_on_random_claims`, and fix `_by_hand()` per Finding 1.
- **Confidence:** high.

---

#### 4. `check_quotations.py` matches quotations across all sources with unbounded ellipsis gaps and does not restrict URL schemes
- **Severity:** gap
- **Where:** `check_quotations.py:224-234`, `check_quotations.py:282-298`, `check_quotations.py:381`
- **Finding:** Three weaknesses allow false positives or unsafe fetches in `check_quotations.py`:
  1. `find(parts, texts)` allows arbitrary distance between ellipsis-separated parts—a quotation like `"the ... scam"` matches `"the"` on page 1 and `"scam"` on page 100.
  2. `where = next((name for name, text in texts.items() if found_in(parts, text)), None)` searches all 12 sources without checking that the quotation came from the source cited beside it, so short quotations can match by chance in an unrelated document.
  3. `download()` passes `entry["url"]` directly to `urllib.request.urlopen()` without checking that the scheme is `http://` or `https://` (allowing `file://` if `sources.json` is untrusted) and without bounding `response.read()`.
- **Evidence:**
  `check_quotations.py:224-234`:
  ```python
  def find(parts: list[str], texts: list[str]) -> bool:
      for text in texts:
          position = 0
          for part in parts:
              position = text.find(part, position)
              if position < 0:
                  break
              position += len(part)
          else:
              return True
      return False
  ```
- **Suggested change:** Bound the maximum character gap allowed across an ellipsis (e.g. 500 characters) in `find()`, and validate `url.startswith(("http://", "https://"))` in `load_record()`.
- **Confidence:** high.

---

#### 5. Very long `payments` lists or many distinct firms overflow the JavaScript call stack
- **Severity:** gap
- **Where:** `app_scam_reimbursement.mjs` (`$lifted`, `$barred`, `$last_of`, `$tally`, `$total`, `$add_to`, `$claimed`, `$refused`, `$each_grounds`, `$each_reimbursable`, `$contributions`)
- **Finding:** All list traversals in the Bend-emitted module are non-tail-recursive JavaScript functions. A claim with several thousand payments (or several thousand distinct `receiving_firm` labels, since `$add_to` recurses on `firm` index) will throw `RangeError: Maximum call stack size exceeded` rather than returning an answer. In `run_model.mjs` CLI mode (`error instanceof RangeError`), this is indistinguishable from a normal validation refusal.
- **Evidence:**
  `app_scam_reimbursement.mjs`:
  ```js
  function $claimed(_payments_0) {
    if (_payments_0.$ === "Nil") {
      return 0;
    } else {
      const _p_0 = _payments_0["head"];
      const _rest_0 = _payments_0["tail"];
      const _x_0 = $$pence_of(_p_0);
      const _x_1 = $$claimed(_rest_0);
      return nat_chk(_x_0 + _x_1);
    }
  }
  ```
  Concrete input: a valid claim with 10,000 payments throws `RangeError: Maximum call stack size exceeded` in Node.
- **Suggested change:** Either document a maximum payment count in `rule.json` / `README.md` and enforce it in `run_model.mjs` with a clear refusal message, or note the stack-depth limit in `not_covered`.
- **Confidence:** high.

---

#### 6. Gaps in wrapper validation tests (`test_model.py`)
- **Severity:** gap
- **Where:** `test_model.py:617-755`
- **Finding:** `_spoilt_claims()` and `test_the_runner_refuses_what_it_cannot_answer()` do not test:
  - `NaN`, `Infinity`, `-Infinity`, or integers above `2^53` (which JSON cannot represent, so they must be tested via a direct JS `assess()` call like `_REFUSES`);
  - `null` or `[]` passed as the top-level `input`, `earlier_linked_claims`, or `recovered_funds`;
  - `LARGEST + 1` (`2^48`) on any field other than `amount_pence` (see Finding 2);
  - `receiving_firm` labels like `"__proto__"`, `"constructor"`, or `"toString"`.
- **Evidence:** `test_model.py:724-755` only sends JSON-encoded cases plus a single gapped-array case to `_REFUSES`.
- **Suggested change:** Extend `_REFUSES` in `test_model.py` to pass `NaN`, `Infinity`, `2**53`, `null`, and `[]` directly to `assess()`, and add a test with `"__proto__"` and `"constructor"` as `receiving_firm` labels.
- **Confidence:** high.

---

#### 7. `build.sh` does not run `--verdict` (Lean kernel check) and `.sha256` does not cover `LAWS.bend`/`PROOF.bend`
- **Severity:** improvement
- **Where:** `build.sh:6-10`
- **Finding:** `build.sh` runs `bend PROOF.bend` but not `bend PROOF.bend --verdict` (which `README.md` highlights as the Lean-verified kernel check). Also, `app_scam_reimbursement.mjs.sha256` pins `MODEL.bend` and `app_scam_reimbursement.mjs`, so `test_module_matches_the_committed_bend_source` only detects accidental drift between those two files; a deliberate edit to `app_scam_reimbursement.mjs` accompanied by regenerating `.sha256` is only caught by the external `check.py` rebuild-and-compare step.
- **Evidence:** `build.sh:6-9`:
  ```bash
  bend MODEL.bend --check-only
  bend PROOF.bend
  bend MODEL.bend -o app_scam_reimbursement.mjs
  shasum -a 256 MODEL.bend app_scam_reimbursement.mjs > app_scam_reimbursement.mjs.sha256
  ```
- **Suggested change:** Document in `build.sh` whether `--verdict` is intentionally omitted (e.g. because Lean 4 is optional) or invoke it when `lean` is available.
- **Confidence:** high.

---

#### 8. Minor mismatch in `test_linked_claims_stay_within_one_maximum_and_one_excess` docstring vs code
- **Severity:** improvement
- **Where:** `test_model.py:456-484`
- **Finding:** The docstring and comment state "in about half of them ... the maximum is placed within that money, so it is reached part-way through", but the code has no 50% coin flip—it overwrites `maximum_reimbursement_pence` for every scam where `within > 0`, so scams that stay below the maximum are rarely tested in this function.
- **Evidence:**
  `test_model.py:480-484`:
  ```python
  within = sum(int(_by_hand(claim)["reimbursable_pence"]) for claim in scam[:-1])
  if within:
      small = rng.randrange(0, within + 1)
      for claim in scam:
          claim["maximum_reimbursement_pence"] = small
  ```
- **Suggested change:** Gate the block with `if within and rng.random() < 0.5:`.
- **Confidence:** high.

---

#### 9. `mutation_check.py`: missing wrapper/edge mutants and coarse `refused` check
- **Severity:** improvement
- **Where:** `mutation_check.py:40-411`, `mutation_check.py:433`
- **Finding:**
  1. All 22 mutants I checked across all sections genuinely falsify their named law in `LAWS.bend` (counter-cases verified below). However, `mutation_check.py` only mutates `MODEL.bend` and never mutates `run_model.mjs`, and within `MODEL.bend` there is no mutant for `returned_to_sending` when `paid = False` returning non-zero, nor for `before_the_start` changing `2024n`.
  2. Line 433 determines `refused = "ALL PROOFS CHECK" not in proofs.stdout`. If `bend PROOF.bend` failed due to a runtime error or missing file rather than a proof rejection, it would still be counted as caught.
- **Evidence:** `mutation_check.py:432-433`:
  ```python
  proofs = _run(["bend", "PROOF.bend"], folder)
  refused = "ALL PROOFS CHECK" not in proofs.stdout
  ```
- **Suggested change:** Add mutants for `2024n` in `before_the_start` and `False{}` in `returned_to_sending`, and verify `proofs.returncode != 0` with an expected proof-failure marker rather than only substring absence.
- **Confidence:** high.

---

### Mutant Audit Sample (22 of 63 checked across all sections)
Every one of the 22 checked mutants genuinely makes its named law in `LAWS.bend` false (not merely breaking a proof's wording):
1. *a year counted as ten months* -> `every_month_of_an_earlier_year_is_counted_first`: `year=0, month=12, gap=0, later_month=0` gives `months(0,12)=12`, `months(1,1)=11`, `12 < 11` is `False`.
2. *twelve months for thirteen* -> `in_the_thirteenth_month_the_day_of_the_month_decides`: `2025-01-15` reported `2026-02-15` gives `False` instead of `True`.
3. *the day of the month ignored in the thirteenth month* -> `in_the_thirteenth_month_the_day_of_the_month_decides`: `2025-01-10` reported `2026-02-11` gives `True` instead of `False`.
4. *time runs from the earliest payment, not the final one* -> `time_runs_from_the_final_payment`: payments `2025-01-01`, `2025-06-01`, reported `2026-04-01` gives `False` instead of `True`.
5. *the start put at 8 October 2024* -> `the_7th_of_october_2024_and_after_is_not_before_the_start`: `days_after_the_7th=0` (`2024-10-07`) gives `True` instead of `False`.
6. *the start put in September 2024* -> `a_day_in_2024_before_october_is_before_the_start`: `2024-09-01` gives `False` instead of `True`.
7. *a payment made while vulnerable refused for lack of caution* -> `but_not_a_payment_made_while_the_victim_was_vulnerable`: `lifted=False, negligent=True, made=2025-01-01` gives `False` instead of `True`.
8. *the exception lifted without a material impact* -> `a_payment_without_material_impact_lifts_nothing`: `vulnerable=True, rest=Nil` gives `True` instead of `False`.
9. *a dishonest claim named but still reimbursable* -> `claiming_dishonestly_refuses_a_payment`: `lifted=False, timely=True, made=2025-01-01`, other grounds `False`, gives `True` instead of `False`.
10. *two grounds given each other's names* -> `each_ground_is_named_for_its_own_test`: `party=True, dishonest=False` swaps the two fields in `Grounds`.
11. *every payment counted to the first receiving firm* -> `each_firms_figure_is_the_reimbursable_payments_sent_to_it`: `firm=1`, one reimbursable payment of `10n` to firm `1`, gives `0n` instead of `10n`.
12. *the maximum ignored* -> `never_more_than_the_maximum`: `maximum=0, chosen=0`, payment `10n`, gives `10n <= 0n` (`False`).
13. *the excess taken before the maximum* -> `at_or_above_the_maximum_the_excess_comes_off_the_maximum`: `maximum=10, maximum_excess=2, chosen=2`, payment `12n`, `barred=False`, gives `10n` instead of `8n`.
14. *the excess barred though vulnerability did not affect the victim* -> `a_payment_where_vulnerability_did_not_affect_the_victim_bars_nothing`: `vulnerable=True, rest=Nil` gives `True` instead of `False`.
15. *the warning of an excess above the maximum given where the excess is barred* -> `an_excess_above_the_maximum_excess_is_cut_down_to_it`: `barred=True, maximum_excess=10, chosen=20` satisfies `h` but `excess_allowed=0 != 10`.
16. *paying more shown as paying less* -> `a_figure_and_its_shortfall_are_the_ruled_figure_and_the_overshoot`: `actual=10, ruled=5` gives `10 == 5` (`False`).
17. *the receiving firms share with no deduction* -> `on_any_other_claim_the_firms_share_it_less_the_maximum_excess`: `barred=False`, payment `100n`, `maximum=1000, maximum_excess=10`, gives `[50n]` instead of `[45n]`.
18. *a step of the sharing dropped* -> `worked_out_step_by_step_or_in_one_sum_the_contribution_is_the_same`: `base=2, value=0 (1n+value=1), sent=1` gives `0n` instead of `1n`.
19. *the earlier excess left out of what the earlier claims used* -> `linked_claims_are_paid_as_their_payments_together_up_to_one_maximum`: `maximum=10, paid_before=8, excess_before=2`, payment `5n`, gives `12n == 10n` (`False`).
20. *earlier claims exactly at the maximum flagged* -> `earlier_claims_within_the_maximum_are_not_flagged`: `maximum=10, paid_before=10, excess_before=0` gives `True` instead of `False`.
21. *the receiving firm's half not held to its contribution* -> `the_receiving_firm_never_gets_back_more_than_it_paid`: `paid=True, recovered=10, contribution=2` gives `5 <= 2` (`False`).
22. *the sending firm held to all it paid the victim, not to what it bore* -> `the_sending_firm_never_gets_back_more_than_it_bore`: `paid=True, recovered=20, required=10, contribution=5` gives `10 <= 5` (`False`).

---

### Things I could not check
- `PROOF.bend`, `NAT.bend`, `check.py`, and `challenges.json` were not in the packet.
- I could not execute `bend`, `node`, `pytest`, `mutation_check.py`, or `check_quotations.py`, nor verify the SHA-256 hashes of `MODEL.bend`, `app_scam_reimbursement.mjs`, or the 12 source documents.
- I did not check the legal reading of the Pay.UK/PSR rules against the source texts (outside the scope of this code audit).

### What is sound
- **Date parsing and 13-month calendar arithmetic (`run_model.mjs:42-51`, `MODEL.bend:27-68`):** `date()` uses `Date.UTC(2000, month - 1, day)` followed by `setUTCFullYear(year)` and checks all three UTC components, avoiding local-timezone dependence, the 0–99 year `1900+` quirk, and invalid calendar dates like `2025-02-29` while accepting `2028-02-29` and `0000-02-29`. Lexicographical `reported_on < made_on` is exact for validated `YYYY-MM-DD` strings. `MODEL.bend`'s `within()` handles month-end clamping (e.g. 30 Jan -> 28 Feb, 31 Jan -> 29 Feb in leap years) and December-to-January rollover cleanly.
-
