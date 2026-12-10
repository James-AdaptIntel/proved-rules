### Findings

1. **Severity:** gap
   **Where:** `rules/app_scam_reimbursement/MODEL.bend` lines 522–523; `rules/app_scam_reimbursement/run_model.mjs` lines 349–359; `rules/app_scam_reimbursement/NEW_EXAMPLES` (cases 8 and 12)
   **Finding:** When the victim is paid short, a £0 claim against a receiving firm that owes £0 even on full payment (for example, a firm sent only a non-reimbursable payment, or a claim wholly absorbed by the £100 excess) is marked `agrees: false` with `status: "not_yet_payable"`. A firm auditing its claims is flagged for a non-agreeing claim when it claimed nothing from a firm that has no liability.
   **Evidence:** `def claim_agrees(paid: Figure, required: Nat, claimed: Nat, owes: Nat) -> Bool: Bool.and(Bool.not(paid_short(paid, required)), agrees(claimed, owes))`. In `NEW_EXAMPLES` case 8 (£1,000 to Firm A, £500 private civil dispute to Firm B, £800 paid, £0 claimed from Firm B), Firm B has `owes_pence: 0`, `claimed_pence: 0`, and receives `agrees: false, status: "not_yet_payable", cap_pence: 0, more_pence: 0, less_pence: 0`.
   **Suggested change:** Either document explicitly in `rule.json` (under `claimed_from_receiving_firms`) that `agrees` is `false` even for a £0 claim on a firm with `owes_pence: 0` while the victim is paid short, or treat `claimed == 0` when `owes == 0` as agreeing (with a corresponding adjustment to `claim_agrees` and the law `no_claim_on_a_receiving_firm_agrees_while_the_victim_is_paid_short`).
   **Confidence:** high

2. **Severity:** gap
   **Where:** `rules/app_scam_reimbursement/run_model.mjs` lines 310–323 and 330–360
   **Finding:** The wrapper does not check for a contradiction between `paid_to_victim_pence < required_reimbursement_pence` and `recovered_funds.when === 'after_the_victim_and_the_contribution_were_paid'`. A caller supplying both gets a rule 6.3 post-reimbursement recovery split alongside a `claimed_from_receiving_firms` answer saying the victim has not been paid in full and no contribution is payable yet.
   **Evidence:** In `run_model.mjs`, `recovered_funds` is processed at lines 310–323 without inspecting `input.paid_to_victim_pence`. For a £1,000 claim (vulnerable, `required = 100000`) with `paid_to_victim_pence: 90000` and `recovered_funds: { amount_pence: 100000, when: "after_the_victim_and_the_contribution_were_paid" }`, `assess` returns both `recovered_funds: { to_victim_pence: 0, to_sending_firm_pence: 50000, to_receiving_firm_pence: 50000 }` and `paid_to_victim: { agrees: false, less_pence: 10000 }`.
   **Suggested change:** Refuse (or warn) when `paid_to_victim_pence` is given and below `required_reimbursement_pence` while `recovered_funds.when` is `after_the_victim_and_the_contribution_were_paid`, since rule 6.3 applies only once the Reimbursable Amount has been paid.
   **Confidence:** high

3. **Severity:** improvement
   **Where:** `rules/app_scam_reimbursement/rule.json` lines 503, 636; `rules/chaps_scam_reimbursement/rule.json` lines 479, 612
   **Finding:** The descriptions of `owes_pence` and `agrees` cite rule 5.1 as making the contribution payable once the victim has been paid, without noting that rule 5.1(b) and rule 5.9 also require the sending firm to have substantiated the claim with the clause 5.3 data and completed the opportunity-to-respond period (rule 4.2). A firm seeing `agrees: true` when `paid_to_victim_pence >= required_reimbursement_pence` should know that only the payment condition (rule 5.1(a)) is checked.
   **Evidence:** FPS rule 5.1 requires both `(a) paid the Reimbursable Amount` and `(b) updated the FPS APP scam claim record... to include the data listed in clause 5.3`; CHAPS rule 5.1(b) and rule 5.9 impose the same condition. `rule.json` line 636 states only: `"The claim is the contribution the rules give. Always false where paid_to_victim_pence shows the victim was paid less than the rules require, since the contribution is not yet payable (rule 5.1)."`
   **Suggested change:** Add a brief clause in `rule.json` (both rules) noting that `agrees: true` checks only the monetary condition in rule 5.1(a), not the procedural and data-substantiation requirements of rules 5.1(b), 5.3 and 5.9.
   **Confidence:** high

4. **Severity:** improvement
   **Where:** `rules/chaps_scam_reimbursement/README.md` lines 464–466
   **Finding:** The paragraph describing what `chaps_scam_reimbursement/run_model.mjs` supplies to the shared Faster Payments wrapper was not updated to mention `chapsShort`.
   **Evidence:** `README.md` lines 464–466 say: `"It uses the Faster Payments rule's wrapper, with this rule's model and its own sharing of money recovered after the victim was paid."` By contrast, `chaps_scam_reimbursement/run_model.mjs` lines 28–29 were updated to add `"and its answer on a claim made while the victim was paid short"`.
   **Suggested change:** Update `rules/chaps_scam_reimbursement/README.md` line 465 to match `run_model.mjs` lines 28–29.
   **Confidence:** high

### Found sound
- **A (Answers against source texts):** Rule 5.1 (FPS and CHAPS), SR1 paragraphs 5.12–5.15, and Specific Direction 21 are accurately reflected; `cap_settled` and `cap_when_short` give the right cap where attribution cannot change it and `not_settled` otherwise (using `Nat.min(paid, value)` as the upper bound in `cap_settled` is mathematically equivalent to `Nat.min(paid, sent)` whenever `owes <= sent / 2`).
- **B (Readings 14, 28, 29 and CHAPS 7):** Each reading is stated fairly, identifies the strongest alternative reading, and has accurate arithmetic for both readings (£450/£400 vs £400/£350 in reading 28; £270/£180 in reading 29; £450 in CHAPS reading 7).
- **C (Unsettled points against packet texts):** None of the source texts in the packet (FPS rules v4.0, SR1, PS25/5, CHAPS Annex A, SD21) settles how a shortfall in `paid` is attributed across multiple receiving firms, nor does Annex A or SD21 repeat SR1 paragraph 5.12.
- **D (Proved-table sentences and `rule.json`):** Every new row in both READMEs' "What is proved" tables matches the corresponding `law` statements in `LAWS.bend`, and both `rule.json` schemas match the wrapper outputs.
- **E (Worked examples):** All 12 new/changed cases in `rules/app_scam_reimbursement/NEW_EXAMPLES` and both cases in `rules/chaps_scam_reimbursement/NEW_EXAMPLES` recompute to the exact expected figures and statuses.

### Things I could not check
- `PROOF.bend`, `test_model.py`, `mistakes.py`, `challenges.json`, and the compiled `.mjs` modules were not included in the packet, so I could not inspect the test suite, mutation coverage, or challenge log.
- Pay.UK's *APP Fraud Reimbursement Best Practice Guide* is not in the packet (and is noted as unread in the READMEs), so I could not check whether it addresses shortfall attribution across multiple receiving firms.