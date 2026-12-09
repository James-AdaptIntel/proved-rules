### Findings

#### 1. `excess_above_the_maximum_excess` fires on linked claims even though no excess is allowed
- **Severity:** Error
- **Where:** `run_model.mjs` line 183; `README.md` ("What is proved — The firm's own figures"); `rule.json` (`output.properties.excess_above_the_maximum_excess`)
- **Finding:** On a linked claim where the victim is not vulnerable (`barred` is `false`) and the firm enters an excess greater than `maximum_excess_pence`, `run_model.mjs` sets `excess_above_the_maximum_excess` to `true` even though `excess_allowed_pence` is `0` and no excess may be taken on a linked claim.
- **Evidence:** `run_model.mjs` lines 181–185:
  ```js
  excess_allowed_pence: linked ? model['linked_excess_allowed'](chosen) : model['excess_allowed'](barred, maximumExcess, chosen),
  excess_not_allowed_pence: linked ? model['linked_excess_refused'](chosen) : model['excess_refused'](barred, maximumExcess, chosen),
  excess_above_the_maximum_excess: model['excess_over_the_limit'](barred, maximumExcess, chosen),
  excess_entered_where_none_is_allowed: model['excess_where_barred'](barred, chosen),
  excess_entered_on_a_linked_claim: model['excess_on_a_linked_claim'](linked, chosen),
  ```
  For a linked claim with `maximum_excess_pence: 10000`, `excess_chosen_pence: 15000`, and `barred: false`, `excess_allowed_pence` is `0`, `excess_not_allowed_pence` is `15000`, `excess_entered_on_a_linked_claim` is `true`, and `excess_above_the_maximum_excess` is `true`. This contradicts:
  - `rule.json`: `"A warning: an excess may be taken on this claim, and the excess entered is more than the maximum excess (rule 4.15(i))."`
  - `README.md` ("What is proved — The firm's own figures"): `"Where the answer warns that the excess is above the maximum excess, the excess allowed is the maximum excess."` (That law, `an_excess_above_the_maximum_excess_is_cut_down_to_it`, is proved only for `M.excess_allowed`, not for `M.linked_excess_allowed`.)
  - `examples.json` case 50 ("An excess of £150 entered where none is allowed"), which explicitly notes: `"It does not also say the excess is above the maximum excess, because here no excess at all is open to the firm."`
- **Suggested change:** In `run_model.mjs` line 183, pass `linked || barred` (or `linked ? false : model['excess_over_the_limit'](barred, maximumExcess, chosen)`), or add a `linked_excess_over_the_limit` helper in `MODEL.bend` if you want the check to live in the model, and add a worked example in `examples.json` for a linked claim with `excess_chosen_pence: 15000`.
- **Confidence:** High.

---

#### 2. Hand-worked arithmetic in `examples.json` case 49 disagrees with its own `expect` value
- **Severity:** Error
- **Where:** `examples.json`, case 49 (`"A very large claim over three firms, to the penny"`)
- **Finding:** The `working` text states that Firm B's contribution is `1,414,999.99...` pence (`£14,149.99`), whereas `expect` has `1415000` (`£14,150.00`).
- **Evidence:** In case 49, the payments are `333333333333`, `166666666667`, and `1` pence (total `500000000001`), with `shared = 8490000` and `2 * value = 1000000000002`. For Firm B:
  `8490000 × 166666666667 = 1415000000002830000 = 1415000 × 1000000000002` (exact).
  So `expect.receiving_firms[1].owes_pence` (`1415000`, i.e. `£14,150.00`) is right, and the `working` text (`"Second: 1,414,999.99..., so £14,149.99."`) is wrong by 1p.
- **Suggested change:** Correct the `working` text of case 49 to `"Second: 1,415,000 exactly, so £14,150.00."`
- **Confidence:** High.

---

#### 3. Case title in `examples.json` case 45 misdescribes the direction of the second discrepancy
- **Severity:** Error (minor documentation error)
- **Where:** `examples.json`, case 45 (`"The firm's own figures beside the rules': both short"`)
- **Finding:** The case name says `"both short"`, but the firm's claim from the receiving firm is £25 *more* than the rules give, not short.
- **Evidence:** In case 45, `working` says `"The firm paid £900, which is £50 less. It claimed £475 from the receiving firm, which is £25 more than the rules give."` and `expect` has `paid_to_victim: { agrees: false, more_pence: 0, less_pence: 5000 }` and `claimed_from_receiving_firms: [{ receiving_firm: "Firm A", agrees: false, more_pence: 2500, less_pence: 0 }]`.
- **Suggested change:** Rename case 45 to `"The firm's own figures beside the rules': payment short, claim over"` (or similar).
- **Confidence:** High.

---

#### 4. Multi-firm refusal for post-reimbursement recovery counts firms with no reimbursable payments
- **Severity:** Improvement
- **Where:** `run_model.mjs` line 209; `README.md` ("What to enter — Money recovered")
- **Finding:** When `recovered_funds.when` is `after_the_victim_and_the_contribution_were_paid`, `run_model.mjs` refuses whenever `firms.length !== 1`, counting every receiving firm named in `payments` even if only one receiving firm received reimbursable payments (e.g., a second firm received only a payment refused as a private civil dispute).
- **Evidence:** `run_model.mjs` line 209:
  ```js
  if (when === AFTER && firms.length !== 1) {
    refuse('money recovered after the victim was paid is worked out only for a claim with one receiving firm');
  }
  ```
  Because `firms` is built from all payments regardless of reimbursability, a claim with £1,000 reimbursable to Firm A and £70 non-reimbursable to Firm B is refused if money is recovered from the reimbursable payment after reimbursement, even though Firm B owes nothing and has no contribution.
- **Suggested change:** Either check the number of receiving firms with `reimbursable_sent_pence > 0` (and pass that firm's contribution, which already equals `owedInAll`), or note in `README.md` that the check counts all receiving firms listed in `payments`.
- **Confidence:** High.

---

### Things I could not check
- **Proof checking and Lean kernel verification:** I cannot run `bend PROOF.bend` or `bend PROOF.bend --verdict`, nor execute `run_model.mjs`, `test_model.py`, or `mutation_check.py`.
- **External sources not in the packet:** Specific Direction 20, the PSR's Consumer Standard of Caution guidance, the full text of PS23/3, PS23/4, and PS25/5 outside the provided excerpts, and Pay.UK's *APP Fraud Reimbursement Best Practice Guide* (which the README notes was not read).

---

### What is sound
- **Payment-by-payment refusal grounds (`MODEL.bend` lines 158–180):** All seven grounds (`consumer_standard_of_caution`, `party_to_the_fraud`, `claiming_dishonestly`, `private_civil_dispute`, `unlawful_purpose`, `reported_late`, `before_7_october_2024`) match rules 3.2, 3.6, 3.8, and 3.11.
- **Three vulnerability facts (`MODEL.bend` lines 81–82, 107–137, 171):** `vulnerable_when_made` (rule 3.11(1)), `vulnerability_material_impact` (rule 3.6), and `vulnerability_affected_ability` (rule 4.15(iii)) accurately separate the three distinct wordings in Schedule 4, and `run_model.mjs` properly refuses inconsistent inputs where the latter two are `true` while `vulnerable_when_made` is `false`.
- **Calendar, 13-month limit, and 7 October 2024 (`MODEL.bend` lines 22–68, 140–155):** Month counting across year boundaries, month-end clamping (e.g., 30 Jan 2025 → 28 Feb 2026; leap year 31 Jan 2027 → 29 Feb 2028), taking the latest payment as the final payment, and the 7 October 2024 cut-off all match the rules and the disclosed readings.
- **Order of maximum and excess, and rules 5.5/5.6 (`MODEL.bend` lines 231–324):** Capping at the maximum before deducting the excess, computing `shared` as if the maximum excess were taken unless the excess is barred, proportional sharing across multiple receiving firms, and dropping fractions of a penny all match the rules and disclosed readings.
- **Linked claims (`MODEL.bend` lines 440–490):** Carrying forward `paid_before + excess_before` against the one maximum, barring any new excess, making no excess deduction from receiving firms' contributions, and flagging impossible earlier figures are all consistent with rules 4.4 and 4.15(ii) and the disclosed readings.
- **Money recovered (`MODEL.bend` lines 500–518):** Rule 6.2 (all to victim before payment) and the policy-backed reading of rule 6.3 / SR1 paragraph 5.17 / PS23/3 paragraph 5.43 (firms first up to what each bore, remainder to victim) are accurately implemented and clearly presented as a reading resting on policy where Pay.UK's Best Practice Guide is unavailable.
- **Worked examples:** Every row of both README tables (including the three rows of PS23/4 Table 5) and all 69 `expect` objects in `examples.json` that I recomputed (covering Table 5, boundaries, grounds for refusal, calendar/leap years, vulnerability, linked claims, large claims, and recoveries) match the rules and readings.
- **Quotations and tone:** Spot-checked quotations in `README.md` and `examples.json` match the packet texts word for word; disclaimers and scope limits in `README.md` and `rule.json` are clear and appropriately restrained.
