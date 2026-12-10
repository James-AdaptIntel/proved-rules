### Findings

1. **Severity:** improvement  
   **Where:** `rules/app_scam_reimbursement/rule.json` line 272; `rules/chaps_scam_reimbursement/rule.json` line 248  
   **Finding:** The schema description for `recovered_funds.when` defines `before_the_victim_was_paid` as "the sending firm had not yet paid the victim", without saying "in full" or "the reimbursable amount". A caller who has paid the victim in part (e.g. £900 of £1,000) and reads `when`'s description alone may not realise that `before_the_victim_was_paid` is the value to use for a part-paid claim, even though `README.md` (Faster Payments, line 155) and the parent `recovered_funds` description explain this.  
   **Evidence:** `rule.json` (both rules): `"before_the_victim_was_paid: the sending firm had not yet paid the victim (rule 6.2). after_the_victim_and_the_contribution_were_paid: the sending firm had paid the victim and the receiving firm had paid its contribution (rule 6.3)."` Compare with a claim where `paid_to_victim_pence: 90000`, `required_reimbursement_pence: 100000`, `recovered_funds: { amount_pence: 10000, when: "before_the_victim_was_paid" }`, which is accepted and answered.  
   **Suggested change:** Change the `when` description in both `rule.json` files to: `"before_the_victim_was_paid: the sending firm had not yet paid the victim the required reimbursement amount (rule 6.2), including where the victim has been paid in part. after_the_victim_and_the_contribution_were_paid: the sending firm had paid the victim at least the required reimbursement amount and the receiving firm had paid its contribution (rule 6.3)."`  
   **Confidence:** high

2. **Severity:** improvement  
   **Where:** `rules/app_scam_reimbursement/run_model.mjs` lines 320–323  
   **Finding:** When a caller enters `when: "after_the_victim_and_the_contribution_were_paid"` while `paid_to_victim_pence` is less than required, the refusal message explains why rule 6.3 does not apply, but does not tell the caller that they can enter the recovery as `before_the_victim_was_paid` if the recovery and what was paid are no more than the reimbursable payments.  
   **Evidence:** `run_model.mjs` lines 321–322: `'money recovered after the victim was paid is not worked out while paid_to_victim_pence is less than the rules require: rule 6.3 shares it only once the sending firm has paid the reimbursable amount'`. On a £1,000 claim (excess barred) with `paid_to_victim_pence: 90000` and `recovered_funds: { amount_pence: 10000, when: "after_the_victim_and_the_contribution_were_paid" }`, the caller receives a refusal without being pointed to the `before_the_victim_was_paid` path that answers the £100 recovery.  
   **Suggested change:** Append a brief pointer to the refusal message, e.g. `'; enter it as before_the_victim_was_paid under rule 6.2 if it and what was paid are no more than the reimbursable payments'`.  
   **Confidence:** high

---

### Found sound

- **A (Answers and refusals against source texts):** Refusing `after_the_victim_and_the_contribution_were_paid` when `paid_to_victim_pence < required`, and answering `before_the_victim_was_paid` up to `paid + recovered <= value` while refusing past `value`, matches rules 6.2 and 6.3 of both sets of rules and PS23/3 paragraph 5.43.
- **B (New readings: Faster Payments 30 and CHAPS 8):** Both readings are stated fairly, present the two strongest alternative readings (apportioning from what was paid under rule 6.3's cap vs. literal rule 6.2), and all figures (£100 to victim, £500/£400 or £450/£450 to firms; £900 overpayment under literal rule 6.2) are arithmetically right and appropriately distinguish CHAPS (no SR1 5.12 cap) from Faster Payments.
- **C (Whether any source text settles part-paid recovery):** Checked FPS rules 5.1 and 6.1–6.5, CHAPS Annex A rules 5.1 and 6.1–6.5, SR1 paragraphs 5.12–5.17, SD21, and PS23/3 paragraphs 5.41–5.44; none settles how recovered funds are allocated when the victim has been paid in part and the recovery would take the victim past 100% of their claim.
- **D (README proof tables, claim counts and `rule.json`):** Every new row/bullet in both READMEs matches the corresponding `law` statements in `LAWS.bend`; the updated claim counts (205 = 153 + 52 for FPS; 79 = 62 + 17 for CHAPS) are exact; and the `not_covered` and `input` descriptions in both `rule.json` files accurately reflect the wrapper and model.
- **E (Worked examples in `NEW_EXAMPLES`):** Recomputed all 4 new Faster Payments examples and both new CHAPS examples by hand; every expected field matches the model and wrapper.
- **F (Caller guidance on `before_the_victim_was_paid`):** Both `rule.json` output descriptions already warn that for money recovered before the victim was paid, the other figures in the answer stand without the recovery and what the sending firm must still pay is not worked out.

---

### Things I could not check

- Pay.UK's *APP Fraud Reimbursement Best Practice Guide* (cited in the footnotes to rule 6.3 of both sets of rules for partial repatriation), which is not in the packet and is noted as unread by the authors.
- `test_model.py`, `mistakes.py`, and the built `.mjs` modules (`app_scam_reimbursement.mjs`, `chaps_scam_reimbursement.mjs`), which were not included in the packet, so I could not verify the new test cases, the 5+2 new mutations, or run the code.
