### Findings

No errors, gaps, or regressions found across sections A–E.

### Confirmed

**Against the sources**
1. **Clause of the Faster Payments rules that does not exist:** `README.md` now cites FPS rules `3.2, 3.8, 3.11(6)` for 7 October 2024 and `3.8, 3.11(6)` for the 13-month limit, matching `SCHEDULE_4.txt`.
2. **Page claimed one figure more than was proved:** `where_the_exception_is_lifted_the_same_is_not_reimbursable` is added in `LAWS.bend` (matching `README.md`, with satisfiable hypothesis `F.lifted(payments) == True{}`), proved in `PROOF.bend`, and paired with a valid planted mistake in `mutation_check.py` that makes it false.
3. **Faster Payments clause numbers in `rule.json`:** `reported_on` now cites CHAPS rules `3.8.1 and 3.11(6)` and `made_on` cites `3.2, 3.8.2 and 3.11(7)`, matching `CHAPS_RULES.txt`.

**Code audit**
1. **Four functions for linked claims untouched by claims or planted mistakes:** All four claims (`every_penny_of_a_linked_claim_is_paid_or_is_above_the_maximum`, `on_a_linked_claim_the_firms_share_what_is_paid`, `on_a_linked_claim_too_the_sending_firm_bears_at_least_half`, `on_a_linked_claim_what_the_firms_owe_and_what_the_sending_firm_bears_make_the_payment`) are added in `LAWS.bend`, match `README.md`, are proved in `PROOF.bend`, and each has a planted mistake in `mutation_check.py` that makes its named claim false.
2. **Warning given on a linked claim that belongs to other claims:** `FPS_MODEL.bend` defines `excess_over_the_limit_on`, `run_model.mjs` calls it for `excess_above_the_maximum_excess`, and `rule.json` and `test_model.py` (`_by_hand` and assertions) match its behaviour for both linked and unlinked CHAPS claims.
3. **Descriptions in `rule.json` out of step:** Clause numbers are updated, `receiving_firm` states it may not be blank, and `recovered_funds` output descriptions state that nothing goes to either firm before the victim is paid.
4. **Test did less than its description:** `test_linked_claims_stay_within_one_maximum_and_one_excess` in `test_model.py` now guards lowering the maximum with `if within and rng.random() < 0.5:`.
5. **Wrong count in a description, and refusals not tested:** `test_model.py` now tests `LARGEST + 1` in four amount fields (`excess_chosen_pence`, `maximum_reimbursement_pence`, `maximum_excess_pence`, `paid_to_victim_pence`) and tests 12 non-JSON/non-object/non-integer inputs through `assess` in `_REFUSES`.

**Other particular checks**
- **Counts in `README.md`:** 46 claims in `LAWS.bend` (35 general, 11 particular), 22 worked examples in `examples.json`, and 20 planted mistakes in `mutation_check.py` all match the files.
- **`LARGEST` and `MOST_PAYMENTS` in `run_model.mjs`:** All nine input amount fields are validated through `whole()` against `LARGEST`, and `payments.length` is checked against `MOST_PAYMENTS` (1,000), matching `rule.json`.

### Things I could not check

- **`build.sh` (code audit finding 6):** Not included in the packet, so the note about where the second checker runs could not be verified.
- **Rebuilt module (`chaps_scam_reimbursement.mjs` and `.sha256`):** Not included in the packet, so I could not verify that the emitted JavaScript module was rebuilt after the `FPS_MODEL.bend` change.
- **Challenge count in `README.md` (`17 challenges: 16 changed, 1 held`):** `challenges.json` is not in the packet.
- **Runtime execution:** Could not run `bend PROOF.bend`, `pytest`, or `mutation_check.py`.
