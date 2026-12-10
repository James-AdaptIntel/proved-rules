### Findings

1. **Severity:** error
   **Where:** `rules/app_scam_reimbursement/MODEL.bend:559-560` and `rules/app_scam_reimbursement/run_model.mjs:324`
   **Finding:** Because JavaScript evaluates both arguments to `Bool.or` eagerly, `within_the_loss` computes `Nat.add(used(paid, required), recovered)` even when the victim was paid in full or more. If `paid_to_victim_pence + recovered_funds.amount_pence` exceeds `2^48 - 1`, the emitted module overflows and `run_model.mjs` refuses a valid claim that was answered before this change.
   **Evidence:**
   ```bend
   def within_the_loss(+paid: Figure, +required: Nat, recovered: Nat, value: Nat) -> Bool:
     Bool.or(Bool.not(paid_short(paid, required)), Nat.is_le(Nat.add(used(paid, required), recovered), value))
   ```
   Concrete input: a £10 claim (`value = 1000`, `required = 1000`) with `paid_to_victim_pence = 281474976710655` (`LARGEST`) and `recovered_funds = { amount_pence: 1, when: "before_the_victim_was_paid" }`. `paid_short` is `False`, so nothing should change, yet `Nat.add(281474976710655, 1)` overflows the 48-bit `Nat` and `claimRunner` turns the thrown string into a `RangeError` ("this claim is too large...").
   **Suggested change:** Match on `paid_short(paid, required)` in `within_the_loss` so `Nat.add` is only evaluated in the `True{}` branch:
   ```bend
   def within_the_loss(+paid: Figure, +required: Nat, recovered: Nat, value: Nat) -> Bool:
     match paid_short(paid, required):
       case False{}:
         True{}
       case True{}:
         Nat.is_le(Nat.add(used(paid, required), recovered), value)
   ```
   **Confidence:** high

2. **Severity:** gap
   **Where:** `rules/app_scam_reimbursement/run_model.mjs:316-328` and `rules/app_scam_reimbursement/test_model.py` / `rules/chaps_scam_reimbursement/test_model.py`
   **Finding:** No claim, example, or test would catch moving the `recovered > value` check below the new `rule_6_3_applies` and `within_the_loss` checks, nor would any test directly verify that `assess()` throws `RangeError` for the two new refusals.
   **Evidence:** In `run_model.mjs:316`, `if (recovered > value) refuse(...)` precedes lines 320–328. Neither `test_money_recovered_while_the_victim_is_paid_short` (which only generates `amount_pence <= value`) nor `_spoilt_claims()` tests a claim with both `recovered > value` and `paid_to_victim_pence < required`. Swapping the order of those checks would return the wrong refusal message for such a claim without failing any test. Additionally, `_REFUSES` in both `test_model.py` files checks `RangeError` for three older spoilt claims, `gapped`, and `odd`, but not for the two new refusals.
   **Suggested change:** Add a case to `_spoilt_claims()` with `paid_to_victim_pence < required` and `recovered_funds.amount_pence > value` (checking the `recovered_funds.amount_pence is more than...` message), and include one of the new refusals in the `_REFUSES` `RangeError` check.
   **Confidence:** high

---

### Found sound
- **A (`run_model.mjs` of both rules):** Checked linked claims, maximums, excesses, multiple receiving firms, non-reimbursable payments, omitted `paid_to_victim_pence`, and zero figures (`required == 0`, `paid == 0`, `recovered == 0`); aside from finding 1, all cases are handled consistently across both Faster Payments and CHAPS.
- **B (`rule_6_3_applies` and `within_the_loss`):** Extensional logic is exact for every input the wrapper can send, including when the maximum or excess makes `required < value` (so `paid + recovered` is compared against `value`, not `required`).
- **C (New laws in `LAWS.bend`):** All 9 new laws in `app_scam_reimbursement/LAWS.bend` and 8 in `chaps_scam_reimbursement/LAWS.bend` are non-vacuous, have satisfiable hypotheses, match their prose descriptions, and uniquely determine `rule_6_3_applies` and `within_the_loss` up to extensional equality.
- **D (New planted mistakes in `mistakes.py`):** All 5 new mutants in `app_scam_reimbursement/mistakes.py` and 2 in `chaps_scam_reimbursement/mistakes.py` make their named claims false.
- **E (Tests):** `test_money_recovered_while_the_victim_is_paid_short` and the updated `test_money_recovered_after_payment_matches_exact_arithmetic` independently recompute answers via `_by_hand` and assert the expected refusal prefixes and recovery splits across 2,000 random claims each.
- **F (Worked examples):** Recomputed all 4 new Faster Payments examples, both new CHAPS examples, and all 4 new worked cases in `LAWS.bend`; every figure and boolean matches.

### Things I could not check
- I did not execute `node`, `pytest`, `bend`, or `mutation_check.py`, nor inspect the compiled `app_scam_reimbursement.mjs` / `chaps_scam_reimbursement.mjs` files, so finding 1's eager-evaluation overflow is inferred from Bend 2's JS compilation semantics and the `LARGEST` / string-throw handling in `run_model.mjs`.
- I did not see `README.md` or `rule.json` to cross-check reading numbers (reading 30 / reading 8) or contract wording.
