### Findings

#### 1. Nonexistent FPS clause `3.11(7)` cited in the comparison table
- **Severity**: Error
- **Where**: `README.md`, section "The two texts side by side", row 1 ("Payments before 7 October 2024 are not reimbursable"), column "FPS rule".
- **Finding**: The table cites FPS rule `3.11(7)` for the 7 October 2024 start date, but Schedule 4 version 4.0 has no clause `3.11(7)`.
- **Evidence**: In `SCHEDULE_4.txt` (p. 8), rule 3.11 has only six numbered sub-clauses. Both the 13-month limit and the 7 October 2024 cut-off are in `3.11(6)`: *"the FPS APP scam claim was reported no more than 13 months after the date of the final FPS APP scam payment of the claim and not before 7 October 2024."* (By contrast, `CHAPS_RULES.txt` splits them into `3.11(6)` and `3.11(7)`.)
- **Suggested change**: Change the FPS column in row 1 from `3.2, 3.8, 3.11(7)` to `3.2, 3.8, 3.11(6)`.
- **Confidence**: High.

#### 2. `not_reimbursable` equality is claimed in `README.md` for lifted claims but is not proved in `LAWS.bend`
- **Severity**: Gap
- **Where**: `README.md`, section "What is proved" → "The two rules on a whole claim", bullets 1 and 2; `LAWS.bend`, lines 142–168.
- **Finding**: `README.md` states that when the caution exception is lifted from the claim, the same four figures match the Faster Payments model as when no payment was made while vulnerable—including "what is not reimbursable"—but `LAWS.bend` proves `M.not_reimbursable == F.not_reimbursable` only for `none_vulnerable`, not for `F.lifted`.
- **Evidence**: `README.md` says: *"Where the victim was vulnerable at none of the payments, every figure is the Faster Payments figure: what each firm was sent in reimbursable payments, what the victim must be paid, what each receiving firm owes, and what is not reimbursable. / The same holds where the exception is lifted from the claim."* In `LAWS.bend`, the `none_vulnerable` block has four laws (`sent`, `to_victim`, `firms_owe`, `not_reimbursable`), whereas the `F.lifted` block has only three (`where_the_exception_is_lifted_each_firm_was_sent_what_the_faster_payments_rule_counts`, `where_the_exception_is_lifted_the_victim_is_paid_what_the_faster_payments_rule_gives`, and `where_the_exception_is_lifted_each_firm_owes_what_the_faster_payments_rule_gives`).
- **Suggested change**: Add `where_the_exception_is_lifted_the_same_is_not_reimbursable` to `LAWS.bend` (and its proof to `PROOF.bend`), or narrow the second bullet in `README.md`.
- **Confidence**: High.

#### 3. Minor clause-reference inconsistency in `rule.json` input descriptions
- **Severity**: Improvement
- **Where**: `rule.json`, `input.properties.reported_on.description` and `input.properties.payments.items.properties.made_on.description`.
- **Finding**: `rule.json` cites `(rules 3.8 and 3.11(6))` for `reported_on` and `(rules 3.2 and 3.8)` for `made_on`, which are the Faster Payments clause numbers rather than the more specific CHAPS sub-clauses (`3.8.1`, `3.8.2`, `3.11(7)`).
- **Evidence**: `CHAPS_RULES.txt` (pp. 9–10) puts the 13-month limit in `3.8.1` and `3.11(6)`, and the 7 October 2024 Effective Date in `3.2`, `3.8.2` and `3.11(7)`. `README.md` and `examples.json` already use `3.8.1`, `3.8.2` and `3.11(7)`.
- **Suggested change**: Update `reported_on.description` to `(rules 3.8.1 and 3.11(6))` and `made_on.description` to `(rules 3.2, 3.8.2 and 3.11(7))`.
- **Confidence**: High.

---

### Things I could not check
- `PROOF.bend`, `chaps_scam_reimbursement.mjs`, `sources.json`, `test_model.py`, `mutation_check.py`, `challenges.json`, and `check_quotations.py` were not in the packet and could not be inspected or executed.
- Pay.UK's *APP Fraud Reimbursement Best Practice Guide* (cited in footnote 5 of CHAPS rule 6.3 for partial repatriation) and the PSR's *APP scams policy roadmap* page (cited in `README.md` and `rule.json`) were not in the packet.
- Whether any amendment to Annex A of the CHAPS Reference Manual occurred after the text in `CHAPS_RULES.txt` was extracted.

---

### What is sound
- **Clause-by-clause comparison for CHAPS-only claims**: Aside from the FPS `3.11(7)` citation error in Finding 1, the side-by-side table in `README.md` accurately reflects `CHAPS_RULES.txt` against `SCHEDULE_4.txt`. No other wording difference in sections 3, 4, 5 or 6 changes the arithmetic for a claim made wholly of CHAPS payments.
- **The one difference (rule 3.11(1))**: The README's account of CHAPS rule 3.11(1) against FPS rule 3.11(1) is accurate. `MODEL.bend` (`plain`, `all_plain`, computing `F.lifted` and `F.barred` from the original `payments` before passing `all_plain(payments)` to `F.tally`, `F.each_grounds`, `F.each_reimbursable`, and `F.refused`) implements the CHAPS wording cleanly. Under Reading 2 (that "material impact on their ability to protect themselves from the scam" is the same finding in rules 3.6 and 3.11(1)), the second half of rule 3.11(1) has nothing further to do once rule 3.6 is applied, and the alternative reading is fairly stated.
- **The figures**: £85,000 and £100 match the Glossary definitions in `CHAPS_RULES.txt` (p. 6) and are properly parameterised in `MODEL.bend` and recorded in `rule.json`.
- **Hybrid claims exclusion**: The exclusion of hybrid claims (including linked claims whose earlier claims held Faster Payments payments) is well founded in `CHAPS_RULES.txt`, `CHAPS_NOTES.txt` and `PS24_5_EXCERPT.txt` (para 3.77), and the scope warning is prominent and clear.
- **Money recovered (rule 6.3)**: Refusing partial recoveries (`recovered < required`) is the right place to stop on the CHAPS wording. For `recovered >= required` on a single-firm CHAPS-only claim, the apportionment (`contribution` to receiving firm, `required - contribution` to sending firm, `recovered - required` to victim) is right, "subject to any amounts due ... under the FPS reimbursement rules" is zero, and requiring that the contribution has been paid is a fair reading.
- **Receiving firm owing more under CHAPS**: The counterexample in `README.md` (£150,000 to Firm A refused under 3.11(1), £50,000 to Firm B, £100 excess → Firm B owes £24,950 under CHAPS vs £10,612.50 under FPS) is arithmetically correct.
- **Drafting points**: Both drafting points in `README.md` (rule 4.15's "the full value of the CHAPS APP scam payments" and rule 4.15(i)'s reference to nonexistent "clause 4.4.ii") are verified against `CHAPS_RULES.txt` (pp. 12, 14) and described accurately in a measured tone.
- **Worked examples**: Every row of both tables in `README.md` and 16 cases checked in `examples.json` (cases 1–6, 8, 10–17, 19) match the CHAPS rules' arithmetic.
- **Quotations**: Every double-quoted passage in `README.md` was checked against `CHAPS_RULES.txt`, `CHAPS_NOTES.txt`, `PS24_5_EXCERPT.txt` and `SCHEDULE_4.txt` and matches word for word.
