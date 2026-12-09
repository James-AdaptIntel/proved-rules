### Findings

#### 1. Four linked-claim functions in `MODEL.bend` have no laws in `LAWS.bend` and no mutants in `mutation_check.py`
- **Severity:** gap
- **Where:** `MODEL.bend` lines 118–128, `LAWS.bend`, `mutation_check.py` lines 100–111
- **Finding:** `linked_over_maximum`, `linked_firms_owe`, `linked_firms_owe_in_all`, and `linked_sending_firm_bears` are exported by `MODEL.bend` and called by `run_model.mjs`, but none of them appear in any law in `LAWS.bend`, and none of them are mutated in `mutation_check.py`. A mistake in any of those four functions (for example passing `maximum` instead of `F.maximum_left(...)` in `linked_firms_owe`, or returning `0n` from `linked_over_maximum`) would still pass `bend PROOF.bend` and `bend PROOF.bend --verdict`.
- **Evidence:** In `MODEL.bend`:
  ```bend
  def linked_over_maximum(reported: F.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> Nat:
    F.above_maximum(F.maximum_left(maximum, paid_before, excess_before), value(reported, payments))

  def linked_firms_owe(reported: F.Date, payments: +List<F.Payment>, maximum: Nat, paid_before: Nat, excess_before: Nat) -> +List<Nat>:
    F.owed(True{}, F.maximum_left(maximum, paid_before, excess_before), 0n, sent(reported, payments))
  ```
  Neither `M.linked_over_maximum`, `M.linked_firms_owe`, `M.linked_firms_owe_in_all`, nor `M.linked_sending_firm_bears` appears anywhere in `LAWS.bend`. Replacing `F.maximum_left(maximum, paid_before, excess_before)` with `maximum` on line 122 of `MODEL.bend` leaves `bend PROOF.bend` passing.
- **Suggested change:** Add laws in `LAWS.bend` (and proofs in `PROOF.bend`) for the linked-claim split (`linked_to_victim + linked_over_maximum == value`, `2 * linked_firms_owe_in_all <= linked_to_victim`, and `linked_sending_firm_bears + linked_firms_owe_in_all == linked_to_victim`), and add corresponding mutants to `mutation_check.py`.
- **Confidence:** high

---

#### 2. `excess_above_the_maximum_excess` can be `true` on a linked claim, contradicting its `rule.json` description
- **Severity:** gap
- **Where:** `run_model.mjs` line 175, `rule.json` (`output.properties.excess_above_the_maximum_excess`)
- **Finding:** `rule.json` describes `excess_above_the_maximum_excess` as `"A warning: an excess may be taken on this claim, and the excess entered is more than the maximum excess (rule 4.15(i))."`, but on a linked claim (where no excess may be taken) `run_model.mjs` still calls `model['excess_over_the_limit'](barred, maximumExcess, chosen)` and returns `true` whenever `barred` is `false` and `chosen > maximumExcess`.
- **Evidence:** Input: a linked claim with `earlier_linked_claims: { required_reimbursement_pence: 0, excess_taken_pence: 0 }`, `maximum_excess_pence: 10000`, `excess_chosen_pence: 15000`, and no vulnerability findings (`excess_barred: false`).
  `run_model.mjs` line 175:
  ```js
  excess_above_the_maximum_excess: model['excess_over_the_limit'](barred, maximumExcess, chosen),
  ```
  returns `excess_above_the_maximum_excess: true` alongside `excess_entered_on_a_linked_claim: true`, even though no excess may be taken on a linked claim.
- **Suggested change:** Either update the description in `rule.json` to match the behaviour (e.g. `"the excess is not barred under rule 4.15(iii) and the excess entered is more than the maximum excess"`), or pass `barred || linked` to `excess_over_the_limit` (and update `_by_hand` in `test_model.py` accordingly).
- **Confidence:** high

---

#### 3. `rule.json` has Faster Payments clause numbers and incomplete descriptions for two fields
- **Severity:** improvement
- **Where:** `rule.json` (`input.properties.reported_on`, `input.properties.payments.items.properties.made_on`, `input.properties.payments.items.properties.receiving_firm`, `output.properties.recovered_funds.properties.to_sending_firm_pence` and `to_receiving_firm_pence`)
- **Finding:** Four descriptions in `rule.json` are slightly out of sync with the CHAPS rules or with `run_model.mjs`:
  1. `reported_on` cites `"rules 3.8 and 3.11(6)"` and `made_on` cites `"rules 3.2 and 3.8"`; in the CHAPS rules (as `README.md`, `MODEL.bend` line 59, and `examples.json` note) these are rules `3.8.1` and `3.8.2`.
  2. `receiving_firm` does not state that empty or whitespace-only strings are refused, whereas `run_model.mjs` line 127 refuses `p.receiving_firm.trim() === ''`.
  3. `recovered_funds.to_sending_firm_pence` and `recovered_funds.to_receiving_firm_pence` describe only the post-payment case (`rule 6.3`) and omit that both are `0` when `when` is `before_the_victim_was_paid` (`rule 6.2`), unlike `to_victim_pence` which states both cases.
- **Evidence:** In `run_model.mjs` line 127:
  ```js
  if (typeof p.receiving_firm !== 'string' || p.receiving_firm.trim() === '') {
    refuse(`${at}.receiving_firm must be a label for the receiving firm`);
  }
  ```
  Input with `receiving_firm: "   "` is refused with `RangeError`, which `rule.json` (`"type": "string"`) does not document.
  For `recovered_funds: { amount_pence: 300000, when: "before_the_victim_was_paid" }`, `run_model.mjs` returns `to_sending_firm_pence: 0, to_receiving_firm_pence: 0`, whereas `rule.json` says `"To the receiving firm: its contribution."` without qualifying it for `after_the_victim_and_the_contribution_were_paid`.
- **Suggested change:** Update the clause references to `3.8.1` and `3.8.2`, note that `receiving_firm` must be non-blank (e.g. `"minLength": 1` plus prose), and qualify `to_sending_firm_pence` and `to_receiving_firm_pence` with `"0 before the victim is paid; afterwards, ..."`.
- **Confidence:** high

---

#### 4. `test_linked_claims_stay_within_one_maximum_and_one_excess` overwrites `maximum_reimbursement_pence` on almost every scam rather than about half
- **Severity:** improvement
- **Where:** `test_model.py` lines 536–556
- **Finding:** The docstring and inline comment state that in "about half" of the 300 scams the maximum is lowered so it is reached part-way through, but there is no coin flip: every scam with `within > 0` has its maximum overwritten, leaving almost no multi-claim chains that stay below the maximum.
- **Evidence:** `test_model.py` lines 550–555:
  ```python
  # In about half the scams the maximum is placed within what the claims before
  # the last of them can pay, so it is reached part-way through.
  within = sum(int(_by_hand(claim)["reimbursable_pence"]) for claim in scam[:-1])
  if within:
      small = rng.randrange(0, within + 1)
      for claim in scam:
          claim["maximum_reimbursement_pence"] = small
  ```
- **Suggested change:** Guard the block with `if within and rng.random() < 0.5:`.
- **Confidence:** high

---

#### 5. Minor untested wrapper paths and one stale docstring in `test_model.py`
- **Severity:** improvement
- **Where:** `test_model.py` line 259, lines 686–849; `run_model.mjs` lines 105–109, 250–260
- **Finding:** `test_worked_examples_give_the_hand_worked_answers` says `"only the seven claim keys kept"` when `_CLAIM_KEYS` has nine keys. In addition, `test_model.py` does not test non-object top-level inputs to `assess` (`null`, `[]`, `7`), `LARGEST + 1` on non-payment numeric fields (`maximum_reimbursement_pence`, `excess_chosen_pence`, etc.), or the `expand()` export / `node run_model.mjs examples.json` CLI path.
- **Evidence:** `test_model.py` line 259 (`"only the seven claim keys kept"`) vs `_CLAIM_KEYS` (lines 243–253, 9 keys); `_spoilt_claims()` only mutates valid claim objects and never passes a non-object as the claim itself.
- **Suggested change:** Fix the docstring count to nine, add a non-object case to `_spoilt_claims()`, and add a `LARGEST + 1` check on at least one claim-level numeric field.
- **Confidence:** high

---

#### 6. `build.sh` does not run the Lean-verified kernel check (`--verdict`)
- **Severity:** improvement
- **Where:** `build.sh` line 9
- **Finding:** `build.sh` runs `bend PROOF.bend` before emitting `chaps_scam_reimbursement.mjs`, but does not run `bend PROOF.bend --verdict`. While `README.md` documents `--verdict` as a manual step, rebuilding via `build.sh` alone does not re-verify proofs through the Lean-proven kernel.
- **Evidence:** `build.sh` lines 8–10:
  ```bash
  bend MODEL.bend --check-only
  bend PROOF.bend
  bend MODEL.bend -o chaps_scam_reimbursement.mjs
  ```
- **Suggested change:** Leave as-is if Lean 4 is optional for contributors, or add a note in `build.sh` reminding the builder to run `bend PROOF.bend --verdict` before publishing.
- **Confidence:** high

---

### Things I could not check
- `chaps_scam_reimbursement.mjs` (the generated ES module) was not included in the packet, so I could not inspect the emitted JavaScript, verify the exact key names `model` proxies to, or confirm how Bend 2.0.40's JS backend throws on integers above `2^48 - 1` when passed to non-payment fields.
- `check.py`, `sources.json`, `challenges.json`, and `../app_scam_reimbursement/{LAWS,PROOF,NAT}.bend` were not included, so I could not verify the repository-level byte-for-byte rebuild check or the cited Faster Payments proofs.
- No code was executed.

### What is sound
- **The CHAPS layer (`MODEL.bend`) against `FPS_MODEL.bend`:** Traced `plain`, `all_plain`, `lifted`, `barred`, `in_time`, `sent`, `payment_grounds`, `payments_reimbursable`, `claimed`, `not_reimbursable`, `value`, `to_victim`, `excess_taken`, `over_maximum`, `firms_owe`, `firms_owe_in_all`, `sending_firm_bears`, all seven linked-claim functions, and all four recovery functions. Every function that needs the original vulnerability findings (`lifted`, `barred`, `in_time`) reads `payments`; every function that applies rule 3.11(1) (`sent`, `payment_grounds`, `payments_reimbursable`, `not_reimbursable`) reads `all_plain(payments)` with `F.lifted(payments)` and `F.in_time(reported, payments)`.
- **The `model` proxy in `run_model.mjs`:** Every property accessed on `model` is a hardcoded string literal, so caller input cannot reach the proxy. Every CHAPS-overridden function resolves to `MODEL.bend`'s export first, and every unchanged helper resolves to `../app_scam_reimbursement/MODEL:<name>`.
- **Post-payment recovery in `run_model.mjs`:** Refuses `recovered > value`, refuses `when === AFTER` when `firms.length !== 1`, refuses `when === AFTER` when `!all_paid_is_recovered(recovered, required)`, and delegates the three figures (`back_to_victim`, `back_to_sending`, `back_to_receiving`) directly to `MODEL.bend`.
- **All 15 mutants in `mutation_check.py`:** Each planted mistake genuinely falsifies the specific law in `LAWS.bend` that it names, and each mutant runs in an isolated temporary directory with a clean copy of `../app_scam_reimbursement/*.bend`.
- **Supply-chain hash pinning:** `build.sh` and `test_module_matches_the_committed_bend_source` pin all three files (`MODEL.bend`, `chaps_scam_reimbursement.mjs`, and `../app_scam_reimbursement/MODEL.bend`), so changing the Faster Payments model without rebuilding the CHAPS folder causes `test_model.py` to fail.
- **All 22 worked examples in `examples.json`:** Recomputed all 22 cases by hand; every expected figure and `working` description matches the arithmetic.
- **Privacy and hygiene:** No personal names, email addresses, local file paths, secrets, or mentions of how the files were produced appear anywhere in the packet.
