### Findings

#### 1. Completeness of `cap_settled` is not independently tested
- **Severity**: gap
- **Where**: `rules/app_scam_reimbursement/test_model.py`, lines 167–186 and 830–890
- **Finding**: `_short_line` in `_by_hand` repeats the model's own `least`/`most` arithmetic, and `test_a_claim_on_a_firm_never_agrees_while_the_victim_is_paid_short` only checks soundness of `cap_settled` (that every settled cap matches 20 random valid sharings), not completeness (that every `not_settled` line actually admits two valid sharings with different caps).
- **Evidence**: Lines 877–889 only assert `if "cap_pence" in line: assert line["cap_pence"] == min(share // 2, firm["owes_pence"])`. In the `not_settled` branch (lines 864–866), no pair of witness sharings is constructed to verify that the cap genuinely varies.
- **Suggested change**: In the `not_settled` branch of `test_a_claim_on_a_firm_never_agrees_while_the_victim_is_paid_short`, construct two explicit valid sharings (one giving the firm its minimum possible share `max(paid - (value - sent), 0)` and one giving it `min(paid, sent)`) and assert that they yield different values of `min(share // 2, owes)`.
- **Confidence**: high

#### 2. Plausible mistake uncaught by any claim, example, or test
- **Severity**: gap
- **Where**: `rules/app_scam_reimbursement/MODEL.bend`, line 545 (`cap_settled`), and `rules/app_scam_reimbursement/LAWS.bend`, lines 1057–1111
- **Finding**: No claim, example, or test covers `cap_settled(M.Omitted{}, ...)` or `cap_when_short(M.Omitted{}, ...)`; a mistake in `cap_settled` that pattern-matched on `paid` and returned `False{}` for `Omitted{}` (or swapped `used(paid, required)` for `0n` on `Omitted{}`) would pass all laws, examples, and tests.
- **Evidence**: Every law in `LAWS.bend` for `cap_when_short` and `cap_settled` (lines 1024–1111) instantiates `paid` as `M.Given{paid}` or `M.Given{0n}`, and `run_model.mjs` (line 355) only calls `short(...)` when `paidShort` is true, which cannot occur when `paid` is `Omitted{}`.
- **Suggested change**: Either document that `cap_when_short` and `cap_settled` are only defined for `Given{paid}` (or take `paid: Nat` directly instead of `paid: Figure`, since `run_model.mjs` already unwraps `paid_to_victim_pence` and only invokes `short` when `paidShort` is true), which removes the dead `Omitted{}` branch from both functions.
- **Confidence**: high

#### 3. Worked examples omit three-firm short-paid claims and CHAPS edge cases
- **Severity**: improvement
- **Where**: `rules/app_scam_reimbursement/examples.json` and `rules/chaps_scam_reimbursement/examples.json`
- **Finding**: None of the new Faster Payments worked examples has three or more receiving firms, and the two new CHAPS worked examples do not cover a linked claim paid short, `paid_to_victim_pence: 0`, or a firm sent only non-reimbursable payments.
- **Evidence**: All multi-firm cases in `rules/app_scam_reimbursement/NEW_EXAMPLES` have two receiving firms (`Firm A` and `Firm B`); `rules/chaps_scam_reimbursement/NEW_EXAMPLES` has two cases, both non-linked with positive `paid_to_victim_pence` and all payments reimbursable.
- **Suggested change**: Add one Faster Payments worked example with three receiving firms (e.g. one settled and two not settled) and one CHAPS linked-claim short-paid example.
- **Confidence**: high

---

### Found sound
- **A (`run_model.mjs` of both rules)**: Traced linked claims, the maximum, multiple payments to one firm, a firm sent only non-reimbursable payments, and unnamed/repeated firms in `claimed_from_receiving_firms_pence`; all produce consistent answers or the expected refusals.
- **B (`settled_from`, `cap_on`, `cap_settled`)**: Sound for every input the wrapper can send, including when the maximum caps `required` below `value` and with three or more firms. Although `settled_from` compares `cap_on(least, owes)` with `cap_on(paid, owes)` rather than `cap_on(min(paid, sent), owes)`, every wrapper input satisfies `owes <= floor(sent / 2)` (since `shared <= value`), so `cap_on(min(paid, sent), owes) == cap_on(paid, owes)` holds in all cases.
- **C (New laws)**: All 13 new general laws in `app_scam_reimbursement/LAWS.bend`, all 3 new general laws in `chaps_scam_reimbursement/LAWS.bend`, and the 3 new worked-case laws are non-vacuous, have satisfiable hypotheses, and match their prose comments.
- **D (New planted mistakes in `mistakes.py`)**: All 8 new mutants in `app_scam_reimbursement/mistakes.py` and both new mutants in `chaps_scam_reimbursement/mistakes.py` falsify the exact law each names.
- **E (Tests)**: `test_a_claim_on_a_firm_never_agrees_while_the_victim_is_paid_short` exercises `not_yet_payable`, `not_settled`, and settled-among-several cases across 2,000 random claims, and `test_beside_the_faster_payments_rule` verifies the CHAPS vs Faster Payments divergence on short-paid claims.
- **F (Worked examples)**: Recomputed all 12 new/changed examples in `app_scam_reimbursement/NEW_EXAMPLES` and both new examples in `chaps_scam_reimbursement/NEW_EXAMPLES`; every expected figure, status, and reason matches.

### Things I could not check
- I did not execute `bend`, `node`, `pytest`, or `mutation_check.py`, so I could not verify runtime execution, the SHA-256 hashes of the compiled `.mjs` modules, or `PROOF.bend` (which was not in the packet).