### Findings

#### 1. Top-level receiving-firm calculation (`M.owed`) has no general lower bound and is uncoupled from the helper laws
- **Severity:** gap (critical)
- **Where:** `LAWS.bend` laws 19–24; `README.md` ("What is proved" → "What each receiving firm owes")
- **Finding:** Four of the six rows in the README's receiving-firm proof table prove properties only of the internal helper functions `M.shared` and `M.contribution`, not of the top-level entry point `M.owed`. As a result, severe bugs in `M.owed`—including deducting the £100 excess from vulnerable victims or returning £0 for every multi-firm claim—pass every single theorem in `LAWS.bend`.
- **Evidence:**
  - `LAWS.bend` only calls `M.owed` in four places: law 8c (`total(owed) == 0n` on refusal), law 23 (`2 * total(owed) <= required`, an upper bound only), law 24 (swapping the first two entries), and law 25d (one fixed single-firm, non-vulnerable £1,000 claim).
  - If `MODEL.bend` line 130 is mutated from `shared(vulnerable, maximum, maximum_excess, total(sent))` to `shared(False{}, maximum, maximum_excess, total(sent))` (so vulnerable victims' receiving firms wrongly deduct £50 on a £1,000 scam, paying £450 instead of £500—the exact error addressed in `CLARIFICATIONS.txt`), all 27 laws still hold: laws 19–22 test `M.shared`/`M.contribution` directly, law 23 still holds because `owed` becomes smaller, and law 25d uses `clean(False{})`.
  - Similarly, mutating `M.owed` to return all `0n` whenever `sent` has two or more firms (or whenever `total(sent) != 20n`) also passes all 27 laws.
- **Suggested change:** Add laws directly on `M.owed` that: (a) preserve list length (`length(owed) == length(sent)`); (b) assert the tight per-firm bounds $2T \cdot o_i \le B \cdot s_i < 2T(o_i + 1)$ for every entry $o_i$ of `M.owed` on a reimbursable claim with $T = \text{total}(sent) \ge 1$, where $B = \min(T, M)$ if vulnerable and $\max(0, \min(T, M) - E)$ otherwise; (c) assert the single-firm lower bound $B \le 1 + 2 \cdot \text{total}(\text{owed})$ directly on `M.owed`; and (d) add a worked-case law for `M.owed` on a vulnerable victim and a multi-firm claim.
- **Confidence:** high.

---

#### 2. Refused claims above the maximum report a non-zero `above_maximum_pence`
- **Severity:** error
- **Where:** `run_model.mjs` line 86; `MODEL.bend` lines 61–62; `README.md` ("Use it"); `rule.json` (`output.properties.above_maximum_pence`); `LAWS.bend` law 8 & law 14
- **Finding:** On a refused claim whose loss exceeds the maximum reimbursement level, the tool outputs a non-zero `above_maximum_pence` while setting `required_reimbursement_pence`, `excess_taken_pence`, and `receiving_firms_owe_pence` to 0. This contradicts the plain-English description of `above_maximum_pence` and creates a misleading output for callers.
- **Evidence:**
  - `run_model.mjs` line 86: `above_maximum_pence: model['above_maximum'](maximum, loss)` does not gate on `reimbursable`.
  - Concrete example: a £100,000 claim refused for gross negligence (`gross_negligence_shown: true, vulnerable: false`) returns `reimbursable: false`, `required_reimbursement_pence: 0`, `excess_taken_pence: 0`, `receiving_firms_owe_pence: [0]`, but `above_maximum_pence: 1500000` (£15,000).
  - `README.md` ("Use it") defines `above_maximum_pence` as `"the part of the loss the rules do not require anyone to reimburse"`—on a refused £100,000 claim, the rules do not require anyone to reimburse *any* of the £100,000, not just £15,000. Neither `LAWS.bend` (law 14 only checks `Nat.min(value, max) + above_maximum(max, value) == value` on an abstract `Nat`) nor `examples.json` (all refused cases are £1,000) catches this.
- **Suggested change:** Either gate `above_maximum` on `reimbursable` in `MODEL.bend` (returning `0n` when refused, with a matching law under law 8 and a conservation law `required + excess_taken + above_maximum == total(sent)` on reimbursable claims), or explicitly redefine and document `above_maximum_pence` as `max(0, loss - maximum)` regardless of whether the claim is reimbursable, and add a refused >£85,000 case to `examples.json`.
- **Confidence:** high.

---

#### 3. Four rows in the README's "What is proved" tables overstate the corresponding formal laws
- **Severity:** error
- **Where:** `README.md` ("What is proved" → Tables 2 and 3); `LAWS.bend` laws 12b, 13, 15, 16, 17, 24
- **Finding:** Several plain-English claims in the README drop mandatory hypotheses from `LAWS.bend` or state a far stronger property than the theorem actually proved.
- **Evidence:**
  1. Table 2, row 3: `"A vulnerable victim pays no excess, and is paid the loss up to the maximum."` Law 12b (`a_vulnerable_victim_is_paid_the_loss_up_to_the_maximum`) sets `fraud`, `dispute`, `unlawful`, and `late` to `False{}`. A vulnerable victim who reported after 13 months or was party to fraud is paid £0, not the loss up to the maximum. (Rows 6 and 7—laws 15 and 16—similarly omit "on a reimbursable claim".)
  2. Table 2, row 4: `"What is paid and the excess taken add up to the loss, or to the maximum if the loss is more."` Law 13 requires `for h: {M.reimbursable(found) == True{}}`. On a refused £1,000 claim, `required + excess_taken` is £0, not £1,000.
  3. Table 3, row 6: `"Listing the receiving firms in a different order gives each the same figure."` Law 24 (`the_order_of_the_firms_makes_no_difference`) proves only swapping the **first two** elements (`b <> a <> rest` vs `swapped(a <> b <> rest)`). Swapping positions 1 and 2 alone does not generate all permutations of a list of 3+ firms; a bug affecting positions 3 and 4 passes law 24.
  4. Table 2, row 8: `"A bigger loss never means a smaller payment."` Law 17 (`a_bigger_loss_never_gives_less`) proves only adding `extra` to the **first** element of a non-empty list (`s <> rest` → `(s + extra) <> rest`), not comparing arbitrary lists with `total(sent1) <= total(sent2)` (nor is `M.required` proved permutation-invariant).
- **Suggested change:** Qualify rows 3, 4, 6, and 7 of Table 2 with "on a reimbursable claim" (and "for a victim who is not vulnerable" on row 6). Strengthen law 17 to `Nat.is_le(total(sent1), total(sent2)) == True{} => required(..., sent1) <= required(..., sent2)`. Strengthen law 24 to arbitrary permutations (or prove `M.owed` maps a total-only function over `sent` so any permutation commutes with `M.owed`).
- **Confidence:** high.

---

#### 4. The 48-bit arithmetic overflow crashes on realistic high-value UK APP scams (>£331,147) and refuses even to return the victim's reimbursement
- **Severity:** gap (high)
- **Where:** `MODEL.bend` lines 89–90; `run_model.mjs` lines 51–58, 78–80; `README.md` ("What is left out"); `rule.json` (`not_covered`)
- **Finding:** Because `contribution` multiplies `base * sent` in Bend's 48-bit JS integer runtime ($2^{48}-1 = 281{,}474{,}976{,}710{,}655$), the tool throws a `RangeError` and returns nothing at all whenever one receiving firm received more than £331,147.03 (vulnerable) or £331,537.07 (non-vulnerable)—even for a single-firm claim where the product cancels out completely.
- **Evidence:**
  - `MODEL.bend` line 90: `Nat.div(Nat.mul(base, sent), Nat.mul(2n, value))`.
  - Concrete example: a £400,000 conveyancing or investment scam sent to one receiving firm (vulnerable victim). `base = 8,500,000` pence, `sent = 40,000,000` pence. `base * sent = 340,000,000,000,000 > 281,474,976,710,655`, causing `assess()` to throw `RangeError`—even though the single-firm share is trivially `8,500,000 / 2 = £42,500.00` and `required_reimbursement_pence` is trivially `£85,000.00`.
  - Additionally, `run_model.mjs` accepts JS safe integers up to $2^{53}-1$, which is 32× larger than Bend's $2^{48}-1$ ceiling, so even when `shared == 0`, inputs or `2 * total(sent)` above $2^{48}-1$ can still trigger an undocumented overflow (dependent on Bend 2's JS codegen, which is not in the packet).
- **Suggested change:** At minimum, special-case single-firm claims in `MODEL.bend` (`contributions(base, value, s <> Nil{})` → `Nat.div(base, 2n) <> Nil{}` when `s > 0`, or divide by `gcd(sent, value)` / use `BigInt` in the JS target if Bend supports it). If the 48-bit limit cannot be removed in Bend's JS backend, state the exact vulnerable (£331,147.03) and non-vulnerable (£331,537.07) thresholds and warn that *no* answer (not even `required_reimbursement_pence`) is returned above them.
- **Confidence:** high for the math and model; medium on exact Bend 2 JS overflow mechanics because `app_scam_reimbursement.mjs` is not in the packet.

---

#### 5. Schedule 4 version 4.0 "victim beneficiary" exclusion is incomplete in `README.md` and entirely missing from `rule.json`
- **Severity:** gap (high)
- **Where:** `README.md` ("What is left out"); `rule.json` (`not_covered`); `SCHEDULE_4.txt` section 1.1, rule

[The first reply stopped here, at its length limit. The second reply, to the follow-up in
`prompt.md`, begins below. Both are as received.]

#### 5. Schedule 4 version 4.0 "victim beneficiary" exclusion is incomplete in `README.md` and missing from `rule.json`
- **Severity:** gap (high)
- **Where:** `README.md` ("What is left out"); `rule.json` (`not_covered`); `SCHEDULE_4.txt` section 1.1, rule 4.11.1 footnote 9, rule 5.5 footnote 12
- **Finding:** Version 4.0 of Schedule 4 added footnotes to *both* rule 4.11.1 (restricting the Reimbursable Amount paid to the victim) and rule 5.5 (restricting the Reimbursable Contribution Amount) for "victim beneficiary" cases under POCA 2002 / MLR 2017. `README.md` mentions only rule 5.5's restriction on the contribution, and `rule.json` omits victim-beneficiary cases from `not_covered` altogether.
- **Evidence:**
  - `SCHEDULE_4.txt` rule 4.11.1 fn. 9: `"In cases that involve Victim beneficiaries, the reimbursement requirement and rules do not supersede PSPs obligations under the Proceeds of Crime Act 2002 or Anti-Money Laundering Regulations 2017, and these pieces of legislation may restrict the value of the Reimbursable Amount."`
  - `README.md` ("What is left out"): `"Cases with a 'victim beneficiary', where rule 5.5's footnote says other law may restrict the contribution."` (Omits rule 4.11.1 fn. 9, which affects the victim's own payout.)
  - `rule.json` `not_covered`: does not mention victim beneficiaries at all.
- **Suggested change:** Update `README.md` to cite both rule 4.11.1 fn. 9 and rule 5.5 fn. 12 (noting that both the victim's reimbursement and the receiving firm's contribution may be restricted), and add victim-beneficiary cases to `rule.json`'s `not_covered`.
- **Confidence:** high.

---

#### 6. Three different vulnerability tests in the rules are collapsed into one boolean without disclosing the rule 4.15(iii) difference
- **Severity:** gap (medium)
- **Where:** `README.md` ("What writing it down brought out" point 8, "Readings taken"); `MODEL.bend` lines 20–22; `SCHEDULE_4.txt` rules 3.6, 3.11(1), 4.15(iii); `SR1.txt` paragraphs 4.2, 5.21
- **Finding:** `README.md` notes the wording difference between rule 3.6 and rule 3.11(1), but misses that rule 4.15(iii) (the excess exemption) drops the word *"material"* (`"vulnerability affected their ability"` vs `"had a material impact"` in rule 3.6 and SR1 5.21), and that SR1 4.2 / 5.21 use singular `"a FPS APP scam payment"` / `"a reimbursable FPS APP scam payment"` rather than `"at least one"`. Collapsing all three into one `vulnerable` boolean is a reasonable modelling choice, but the third reading (where a victim's vulnerability *affected* their ability to protect themselves without having a *material impact*, exempting them from the excess under rule 4.15(iii) but not from the caution exception under rule 3.6) is not disclosed.
- **Evidence:**
  - `SCHEDULE_4.txt` rule 3.6: `"had a material impact on their ability to protect themselves from the scam."`
  - `SCHEDULE_4.txt` rule 4.15(iii): `"and vulnerability affected their ability to protect themselves from the scam."`
  - `SCHEDULE_4.txt` rule 3.11(1): `"the Victim was a Vulnerable Consumer at the time when the APP scam payment was authorised"` (no causation limb at all).
- **Suggested change:** Note the rule 4.15(iii) wording alongside rules 3.6 and 3.11(1) in point 8 and "Readings taken", and state that the model applies the stricter `"material impact"` test (matching SR1 4.2 and 5.21) uniformly across both the caution exception and the excess.
- **Confidence:** high.

---

#### 7. `MODEL.bend` silently relies on `Nat.div(_, 0) == 0` for £0 claims, and `run_model.mjs` omits schema validation and computes two outputs outside the proved model
- **Severity:** gap (medium)
- **Where:** `MODEL.bend` line 90; `run_model.mjs` lines 42–48, 63–89; `rule.json` (`input.additionalProperties`)
- **Finding:** Several wrapper and runtime behaviours that affect answers are unproved and undisclosed in `README.md`: (a) a £0 claim (`sent_to_receiving_firms_pence: [0]`, example 27) triggers division by zero (`Nat.div(0, 0)`) in `MODEL.bend` line 90, silently relying on Bend's convention that `div _ 0 = 0`; (b) `sending_firm_bears_pence` and `grounds_for_refusal` are computed in unproved JavaScript in `run_model.mjs`; and (c) `run_model.mjs` does not reject unknown input keys despite `rule.json` declaring `"additionalProperties": false`.
- **Evidence:**
  - `MODEL.bend` line 90: `Nat.div(Nat.mul(base, sent), Nat.mul(2n, value))`. When `sent = [0n]`, `value = 0n`, so the denominator is `0n`. (In `LAWS.bend`, law 21b and law 22 avoid this by using `1n+value`, leaving `value = 0n` unproved except via law 23.)
  - `run_model.mjs` line 88: `sending_firm_bears_pence: required - owedTotal` (computed in JS, not in `MODEL.bend`).
  - `run_model.mjs` lines 63–76: reads named properties of `input` without checking for extra keys, contradicting `rule.json` `"additionalProperties": false`.
- **Suggested change:** Guard `value == 0n` explicitly in `MODEL.bend`'s `contribution` (returning `0n`), move `sending_firm_bears` into `MODEL.bend` (or note in `README.md` that `grounds_for_refusal` and `sending_firm_bears_pence` are wrapper computations), and enforce `additionalProperties: false` in `run_model.mjs` (or remove it from `rule.json`).
- **Confidence:** high for `run_model.mjs` and `MODEL.bend`; medium on whether Bend 2's JS codegen guards `div(_, 0)` cleanly because `app_scam_reimbursement.mjs` is not in the packet.

---

#### 8. Factual and cross-reference discrepancies between `README.md`, `rule.json`, `examples.json`, and the packet
- **Severity:** error (low–medium)
- **Where:** `README.md` ("The rule in four steps", "What may change"); `rule.json` (`sources`, `output.properties.excess_taken_pence`); `examples.json` cases 13, 14, 17
- **Finding:** There are five small but concrete inaccuracies across the documentation and metadata files.
- **Evidence:**
  1. `README.md` ("What may change") states: `"A bill before Parliament on 8 December 2026 would move the regulator's work to the Financial Conduct Authority. It was not yet law on that date..."` — nothing in the packet supports this statement.
  2. `README.md` ("The rule in four steps", step 1) says `"one of five grounds"`, whereas rule 3.11 lists **six** numbered grounds (3.11(1)–(6)); the model merges 3.11(2) and 3.11(3) into `victim_party_to_fraud_or_dishonest`.
  3. `rule.json` `sources` omits `PS25/5` (which `README.md` lists as a source and quotes) and `The Consumer Standard of Caution Exception` (which is in the packet and legally defines the caution exception under SR1 4.3).
  4. `rule.json` `output.properties.excess_taken_pence` describes it as `"cut down to the maximum excess and to the loss, and 0 for a vulnerable victim"`, omitting that it is also capped at `maximum_reimbursement_pence` (`MODEL.bend` line 122) and is `0` on a refused claim.
  5. `examples.json` cases 13, 14, and 17 cite `"reading 3 in README.md"` for dropping fractions of a penny, but in `README.md` ("Readings taken") that bullet is the **2nd** item (and the bullets are unnumbered).
- **Suggested change:** Remove or source the parliamentary bill claim; clarify "six grounds in rule 3.11 (grouped here into five)"; add `PS25/5` and `The Consumer Standard of Caution Exception` to `rule.json`'s `sources`; fix `excess_taken_pence`'s description in `rule.json`; and fix the reading reference in `examples.json`.
- **Confidence:** high.

---

#### 9. The reading on SR1 paragraph 5.15 is accurate and fairly stated, with one minor legal-hierarchy nuance
- **Severity:** improvement
- **Where:** `README.md` ("What writing it down brought out" point 2, "Readings taken" bullet 3); `SR1.txt` paragraphs 5.12, 5.15; `SCHEDULE_4.txt` rule 5.6; `PS23_4_EXCERPT.txt` Table 5; `PS25_5_EXCERPT.txt` paragraph 3.34
- **Finding:** The README's analysis of SR1 5.12 + 5.15 vs rule 5.6 is mathematically and textually sound: on a £1,000 claim with a £50 excess, SR1 5.12 gives a "specified amount" of 50% of £950 = £475, and SR1 5.15(a) literally allows the receiving PSP to deduct 50% of the *maximum* claim excess (£50) whenever the sending PSP "chooses not to apply the maximum claim excess value", yielding £425—whereas rule 5.6, Table 5, and PS25/5 3.34 all give £450. Getting £450 from SR1 5.15 requires a purposive reading (treating "50% of the maximum claim excess" as "50% of the *unapplied* excess", or reading 5.15 as applying only when *no* excess is levied). The tone is fair and avoids accusing the PSR or Pay.UK of error. One nuance: `README.md` says `"SR1 is the legal instrument; rule 5.6 is how the scheme operator has written it into its rules"`, which slightly blurs who is bound by what—SR1 binds Pay.UK, while firms are legally directed by Specific Direction 20 to comply with Pay.UK's FPS reimbursement rules (Schedule 4, i.e., rule 5.6).
- **Evidence:** `SR1.txt` 5.12, 5.15(a), 8.1; `SCHEDULE_4.txt` 2.1, 3.1, 5.6; `CLARIFICATIONS.txt` (SD20 para 4.1).
- **Suggested change:** Add a clause in "Readings taken" bullet 3 noting that SR1 binds Pay.UK while Specific Direction 20 directs firms to comply with Pay.UK's rules (rule 5.6), which strengthens the justification for following rule 5.6.
- **Confidence:** high.

---

#### 10. Silent clamping of an illegal excess hides compliance breaches from advisers and firms
- **Severity:** improvement
- **Where:** `MODEL.bend` lines 66–71; `README.md` ("Readings taken" bullet 7)
- **Finding:** When a caller enters `excess_chosen_pence` above `maximum_excess_pence` (e.g., £150) or above `0` for a vulnerable victim, the model silently clamps it to £100 or £0 without flagging that the entered excess violates rule 4.15(i) or 4.15(iii). This reading is disclosed, so it is not an error, but an adviser or victim checking a bank's decision could miss that the bank's chosen excess was unlawful.
- **Evidence:** `MODEL.bend` lines 66–71 (`excess_allowed`); `examples.json` cases 4 and 26.
- **Suggested change:** Consider adding an optional warning or boolean output (e.g., `excess_exceeded_permitted`) or explicitly noting in `README.md` that callers checking a firm's actual deduction must compare `excess_chosen_pence` against `excess_taken_pence` themselves.
- **Confidence:** high.

---

#### 11. Methodology assessment: what each specialist would attack first
- **Severity:** improvement (summary of audit part J)
- **Where:** Whole packet
- **Finding:** The core arithmetic model is clean and well-scoped (leaving out linked claims, repatriation, time limits, and CHAPS is honest and does not invalidate single-claim arithmetic), but each specialist would have a clear primary target:
  - **Payments lawyer:** Would attack the unreviewed legal reading (`reviewed_by: null`), the conflation of the three vulnerability tests (Finding 6), and the incomplete treatment of v4.0's victim-beneficiary POCA/AML carve-out (Finding 5).
  - **Bank reimbursement operations lead:** Would attack the £331k overflow crash (Finding 4—high-value scams are where ops teams need exactness most) and the lack of mixed-eligibility multi-payment support (where some payments in a single claim fail rule 3.10/3.11 and must be manually stripped out before calling the tool).
  - **Formal-methods specialist:** Would attack the gap between helper-function laws and the top-level `M.owed` entry point (Finding 1), the weak swap/monotonicity laws (Finding 3), the unproved JS wrapper calculations (`above_maximum_pence`, `sending_firm_bears_pence`, `grounds_for_refusal`), and the reliance on unverified JS compilation (`app_scam_reimbursement.mjs` is tested by `test_model.py`, not proved equivalent to `MODEL.bend`).
- **Evidence:** Findings 1–10 above.
- **Suggested change:** Address Findings 1–5 before publication; they close the most likely ways the work could mislead a user or hide a bug.
- **Confidence:** high.

---

### Things I could not check
- `PROOF.bend`, `NAT.bend`, `app_scam_reimbursement.mjs`, `test_model.py`, `mutation_check.py`, `build.sh`, and `challenges.json` were not included in the packet.
- Whether Bend 2's JS backend (`app_scam_reimbursement.mjs`) faithfully compiles `MODEL.bend`, handles `Nat.div(_, 0)` without throwing, or overflows at $2^{48}-1$ on intermediate values outside `base * sent`.
- Specific Direction 20 (July 2024), the PSR's Consumer Standard of Caution Guidance (December 2023), and Pay.UK's APP Fraud Reimbursement Best Practice Guide were not in the packet.
- The parliamentary bill moving PSR functions to the FCA (mentioned in `README.md` under "What may change") and whether the December 2026 consultation had been published by 8 December 2026.

### What is sound
- **Core arithmetic in `MODEL.bend`:** `reimbursable`, `capped`, `excess_allowed`, `amount`, `shared`, `required`, and `excess_taken` accurately implement rules 3.6, 3.7, 3.8, 3.11, 4.15, 5.5, and 5.6 under the stated readings.
- **Worked examples:** All 9 rows of the `README.md` worked-example table and 18+ checked cases in `examples.json` (covering Table 5, boundaries at £85,000 / £85,000.01 / £85,050 / £90,000 / £200,000, small losses at £60, odd pennies at £100.01 / £150.01, multi-firm splits including 3 firms with fractional pence, all refusal grounds, excess above maximum, and £0) match the wording under the stated readings. The first three cases match PS23/4 Table 5 exactly.
- **SR1 5.15 analysis:** The £425 vs £450 calculation, all quotations from rule 5.6, SR1 5.12/5.15, and PS25/5 3.34, and the neutral tone are accurate.
- **Disclaimers and scope:** The "not advice" warning, the separation of fact-finding from arithmetic, and the exclusion of CHAPS, time limits, linked claims, repatriation, and pre-7 October 2024 payments are clearly stated and honestly scoped.
- **Quotations and figures:** All checked figures (£85,000, £100, 7 October 2024, 13 months, 5 and 35 business days, version 4.0 dated 1 May 2026) and direct quotations from Schedule 4, SR1, `CLARIFICATIONS.txt`, `PS23_4_EXCERPT.txt`, `PS25_5_EXCERPT.txt`, and `ROADMAP.txt` match the packet.
