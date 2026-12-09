Not stuck — apologies for the pause! I pulled the exact latest commit (`6386b97`) rather than relying on cached `main` files, cross-checked all **100 logged challenges** across `app_scam_reimbursement/challenges.json` (54), `app_scam_deadlines/challenges.json` (25), and `chaps_scam_reimbursement/challenges.json` (21) so I wouldn't repeat anything you have already caught, and verified the code line-by-line against the primary texts (Pay.UK *Schedule 4 v4.0*, PSR *Specific Requirement 1*, *PS25/5*, *CDRS*, *Policy Clarifications*, and the Bank of England *CHAPS Reimbursement Rules Annex A*).

First, overall: **this is genuinely exceptional engineering.** The separation between `MODEL.bend`, `LAWS.bend`, the Lean-verified `PROOF.bend --verdict` kernel, the isolated single-claim mutation runner (`mutation_check.py`), `check_quotations.py`, and the explicit "Readings taken" ledger is as strong an architecture for executable financial regulation as exists anywhere right now. The overflow guarantee fix in `6386b97` ($5 \times 56{,}294{,}995{,}342{,}131 - 2 \le 2^{48} - 1$) also checks out cleanly across every `Nat` operation in `MODEL.bend`.

Below are the **new errors, edge cases, proof gaps, and commercial-grade improvements** not yet covered in `challenges.json`.

---

## 1. Concrete Errors, Edge Cases & Overstatements

### 1.1 Overstatement in `app_scam_reimbursement/README.md`: Linked claims do *not* always equal a single combined claim
In `rules/app_scam_reimbursement/README.md`, two prominent passages state a stronger theorem than `LAWS.bend` actually proves:
- **Under *What is proved → Linked claims***:
  > *"So linked claims are paid as one claim holding all their payments would be."*
- **Under *What writing it down brought out*, item 10**:
  > *"10. Linked claims come to what one claim would have. Because a claim's payment and its excess together are its reimbursable payments up to the maximum, carrying those two figures forward is enough: any number of linked claims are paid, across them, what a single claim holding all their payments would be paid. That is proved for any number of claims."*
- And `rules/app_scam_reimbursement/test_model.py` (docstring line 497) says the same.

In `LAWS.bend`, `linked_claims_are_paid_as_their_payments_together_up_to_one_maximum` only proves:
$$(\text{paid\_before} + \text{excess\_before}) + \text{linked\_to\_victim} = \min(\text{paid\_before} + \text{excess\_before} + \text{value}_2,\, \text{maximum})$$
holding `excess_before` and each claim's separately evaluated `value` fixed. Even under the model's own rules, **splitting payments across linked claims gives a different payout (and different receiving-firm contributions) from a single combined claim in four concrete cases**:

| Case | As **one single claim** holding both payments | Across **two linked claims** in `MODEL.bend` | Why they diverge |
|---|---|---|---|
| **1. Small first claim ($<$ chosen excess)**<br>Payment 1: £40; Payment 2: £1,000; `excess_chosen_pence = 10000` (£100), not vulnerable | Victim paid **£940**<br>Receiving firm owes **£470** | Claim 1: £0 paid, £40 excess taken.<br>Claim 2: £1,000 paid, £0 excess.<br>Total paid: **£1,000**; firm owes **£500** | `MODEL.bend` takes Rule 4.4 literally (*"no new excess"*), so £60 of the £100 excess is lost. (Your own *Particular claims* table even shows £50 + £1,000 paying £1,000 rather than £950!) |
| **2. Receiving-firm deduction on small first claim with £0 chosen excess**<br>Payment 1: £60; Payment 2: £1,000; `excess_chosen_pence = 0` | Victim paid **£1,060**<br>Receiving firm owes **£480** ($\frac{£1{,}060 - £100}{2}$) | Claim 1: £60 paid, firm owes **£0**.<br>Claim 2: £1,000 paid, firm owes **£500**.<br>Total firm owes: **£500** | Claim 1 only absorbed £60 of Rule 5.6's £100 excess deduction, and `linked_firms_owe` deducts £0 on Claim 2. |
| **3. Vulnerability differs across claims**<br>Payment 1: £1,000 (grossly negligent, not vulnerable) or £1,000 (£100 excess taken); Payment 2: £1,000 (`vulnerable_when_made: true`, `impact: true`, `affected: true`) | Caution exception lifted & excess barred across whole claim: victim paid **£2,000** | Claim 1 paid **£0** (if negligent) or **£900** (if £100 excess taken); Claim 2 paid **£1,000** → **£1,000** or **£1,900** total | Each linked claim evaluates `lifted` and `barred` in isolation; Claim 1's £100 excess is never unwound. |
| **4. 13-month reporting boundary**<br>Payment 1: £1,000 (`2025-01-10`); Claim 1 reported `2026-03-01` (late). Payment 2: £500 (`2025-12-20`) found & linked `2026-03-05` | Final payment is `2025-12-20`, so both in time: **£1,500** reimbursable | Claim 1 paid **£0** (late); Claim 2 pays **£500** → **£500** total | Each linked claim evaluates `in_time` on its own payment list. |

**Fix:** Narrow both passages in `app_scam_reimbursement/README.md` (just as Challenge 3 narrowed earlier rows of *What is proved*) to say that linked claims come to what one claim would pay **once the excess actually taken on the first claim and each claim's own reimbursable total are fixed** (or when Claim 1 already absorbed the full chosen excess and all payments are reimbursable on the same vulnerability findings).

---

### 1.2 Linked-claim edge cases when Claim 1 had £0 reimbursable — or when Claim 2 has excess-barring vulnerability
Two substantive domain interactions in `app_scam_reimbursement` and `chaps_scam_reimbursement` are not yet surfaced in *Readings taken* for specialist review:

1. **First claim rejected in full (`reimbursable_pence == 0`), followed by a valid linked claim**:
   - Suppose Claim 1 had one £500 payment that was refused (e.g., `before_7_october_2024: true` or `private_civil_dispute: true`), yielding `required_reimbursement_pence: 0, excess_taken_pence: 0`.
   - Later, a £1,000 payment from the same scam is raised as a linked claim with `earlier_linked_claims: { required_reimbursement_pence: 0, excess_taken_pence: 0 }` and `excess_chosen_pence: 10000`.
   - **What the model gives**: `required_reimbursement_pence: 100000` (£1,000), `excess_allowed_pence: 0`, `receiving_firms[0].owes_pence: 50000` (£500).
   - **Why a bank / payments lawyer will challenge this**: Rule 4.4 says a linked claim *"must not involve any **additional or new** excess being applied to the Victim"*. Where Claim 1 had nothing reimbursable, **no excess was ever applied to the Victim on Claim 1**, yet linking Claim 2 to Claim 1 strips both the sending firm of its £100 excess and the receiving firm of its £50 Rule 5.6 deduction.
2. **Claim 1 took £100 excess (non-vulnerable), then Linked Claim 2 has `vulnerability_affected_ability: true` near the £85,000 cap**:
   - Suppose Claim 1 (£50,000, non-vulnerable) paid £49,900 and took £100 excess (`earlier_linked_claims: { required_reimbursement_pence: 4990000, excess_taken_pence: 10000 }`). Claim 2 (£40,000) has `vulnerable_when_made: true, vulnerability_affected_ability: true`.
   - **What the model gives**: `excess_barred: true` on Claim 2, yet `maximum_left_pence: 3500000` (£35,000) and `reimbursed_across_linked_claims_pence: 8490000` (£84,900) — leaving the vulnerable victim £100 below the £85,000 cap because Claim 1's £100 excess still consumes `maximum_left`.
   - **Fix**: Document both cases explicitly under *Readings taken* (alongside the existing reading on time limits and caution exceptions across linked claims) so a payments specialist can sign off on whether `excess_taken_pence == 0` on a rejected first claim or `excess_barred == true` on a later linked claim changes the calculation.

---

### 1.3 `app_scam_deadlines`: `contribution.notified_on` before `paid_on` is accepted and marks the receiving firm "late" on a forbidden request
In `rules/app_scam_deadlines/run_model.mjs` (lines 97–109):
```js
if (input.contribution !== undefined) {
  only(input.contribution, ['notified_on', 'paid_on'], 'contribution');
  const notified = date(input.contribution.notified_on, 'contribution.notified_on');
  if (input.contribution.notified_on < input.reported_on) refuse('contribution.notified_on is before reported_on');
```
`run_model.mjs` checks `notified_on >= reported_on`, **but never checks `contribution.notified_on >= paid_on` when `paid_on` is also given** (nor whether the 3-business-day *opportunity to respond* in Rule 4.2 has elapsed).

Compare the scheme rules:
- **SR1 paragraph 5.13**: *"The sending PSP may only claim the amount specified in paragraph 5.12 (the 'specified amount') from the receiving PSP **after the sending PSP has reimbursed the victim**."*
- **FPS Rule 5.1(a)**: *"If a Sending PSP has: a. paid the Reimbursable Amount... then the Reimbursable Contribution Amount shall become payable by the Receiving PSP."*
- **FPS Rule 5.9(1)**: *"The Sending PSP **must not** submit a request for payment of the Reimbursable Contribution Amount either where: 1. the date and time of the request for payment of the Reimbursable Contribution Amount precedes the date and time that the Sending PSP submits the outcome of their assessment and confirmation that the Victim has been reimbursed"*.

**Concrete case:**
```json
{
  "reported_on": "2025-04-03",
  "bank_holidays": [],
  "paid_on": "2025-04-10",
  "contribution": { "notified_on": "2025-04-04", "paid_on": "2025-04-14" }
}
```
Here `app_scam_deadlines` returns `contribution: { due_by: '2025-04-11', paid_in_time: false }`, declaring the receiving firm in breach of Rule 5.7 on a contribution notice sent **six days before the victim was paid** (and one business day after reporting, before Rule 4.2's 3-business-day opportunity to respond had even ended unless the receiving PSP had already responded).

- **Fix:** Either refuse `contribution.notified_on < paid_on` in `run_model.mjs` when both dates are supplied (citing Rules 5.1(a), 5.9(1), and SR1 para 5.13), or expose a boolean compliance flag in `MODEL.bend` (`notified_before_victim_paid`) proved alongside the other flags.
- **Minor realism note in `examples.json`:** In case 22 (*"The receiving firm's five business days"*), `paid_on` is `2025-04-10` and `contribution.notified_on` is `2025-04-22` — 8 business days later (with Easter in between), whereas Rule 4.11(2) requires notifying the receiving PSP *"within one Business day of completing the assessment"*. Worth noting in that example's `working` string (or using `2025-04-11` / adjusting `paid_on`) so bank compliance reviewers don't trip on it.

---

### 1.4 Public Website & Repository Track-Table Sync Issues
1. **`https://www.adaptiveintelligence.tech/the-rules#scams` is not live on the served HTML page yet**: Fetching `https://www.adaptiveintelligence.tech/the-rules` today (`2026-12-09`) still serves the **8 December 2026** deployment (*"2 proved and 29 wanted, in 11 tracks, as of 8 December 2026"*, *"The two calculators on these pages..."*, Carer's Allowance still showing `54 claims` / `71 worked examples`, and no `#scams` section in the HTML), whereas GitHub's `README.md` already links visitors to `https://www.adaptiveintelligence.tech/the-rules#scams`. Worth triggering a production redeploy / CDN cache purge on the website repo.
2. **Track table count mismatch in `README.md` and `WISHLIST.md`**:
   - In `README.md` (line 145) and `WISHLIST.md` (line 45), the track table says:
     `| Money and consumer rights | 1 | 4 |`
   - Directly above it in `README.md`, *The library* table lists **3** proved rules under `Money and consumer rights` (`app_scam_reimbursement`, `chaps_scam_reimbursement`, `app_scam_deadlines`). Even if the wishlist thought of APP scams as one "topic", `WISHLIST.md` line 4 says *"each piece becomes one folder under `rules/`"*, so `Proved` should be `3` (making the total `5 proved`, matching line 13 of `README.md`), and `check.py`'s `front page counts` step can assert that the sum of the `Proved` column equals the number of rules in `rules/`.

---

## 2. Formal Proof & Source-Text Improvements

<details>
<summary><strong>Expand: Proving the two unproved monotonicity properties in <code>app_scam_deadlines</code> & tightening source notes</strong></summary>

### 2.1 Prove the two monotonicity laws in `app_scam_deadlines/LAWS.bend`
`app_scam_deadlines/README.md` candidly notes:
> *"Two things one would expect are not among the claims: that stopping the clock never brings the time limit forward, and that adding a bank holiday never does. `test_model.py` checks each on thousands of made-up claims and finds no exception; that is a test, not a proof."*

In `app_scam_deadlines/MODEL.bend`, both properties actually have a clean, compact inductive proof! Because `flags` has the same length $N$ when adding a pause or adding a bank holiday, and at every day:
$$\text{counts}(w, d, H, p \mathbin{\Vert} P) = \text{True} \implies \text{counts}(w, d, H, P) = \text{True}$$
$$\text{counts}(w, d, h \mathbin{\Vert} H, P) = \text{True} \implies \text{counts}(w, d, H, P) = \text{True}$$
you only need one general list lemma over two boolean lists `xs`, `ys` of equal length where `xs` pointwise implies `ys`:
- Whenever `M.nth(xs, wanted) == 1n + p_x` (i.e., `xs` finds the `wanted`-th day), `ys` has at least `wanted` `True`s in its first `1n + p_x` entries, so `M.nth(ys, wanted)` is found (`> 0n`) and satisfies `M.nth(ys, wanted) <= M.nth(xs, wanted)`.
- From that single lemma, **both** *"adding an information request never moves `limit_days` earlier"* and *"adding a bank holiday never moves `close_days` or `contribution_days` earlier"* follow! Turning that "tested, not proved" caveat into two proved laws in `LAWS.bend` removes the single biggest formal-verification caveat on the deadlines page.

### 2.2 Explicit month-range preconditions in `app_scam_reimbursement/LAWS.bend`
In `app_scam_deadlines/LAWS.bend`, date claims carry `for +h: {valid(date) == True{} : Bool}`. In `app_scam_reimbursement/LAWS.bend`, `M.months(year, month)` computes $12 \cdot \text{year} + \text{month}$, which can alias across years if `month > 12` (e.g. `Date{2024n, 13n, 1n}` equals `Date{2025n, 1n, 1n}`). `run_model.mjs` prevents invalid calendar dates at runtime, and `every_month_of_an_earlier_year_is_counted_first` includes `Nat.is_le(month, 12n)`, but `thirteen_months_after_a_month_before_december` omits `month < 12n` (since $12(y+1) + (m+1) = 13 + 12y + m$ holds algebraically even for $m = 50$, where `Date{1n+year, 51n, ...}` isn't a real month!). Adding `Nat.is_lt(month, 12n)` (or a `valid_month` predicate) makes the theorem's formal statement match its English comment (*"a month before December"*).

### 2.3 Useful drafting catch between FPS Rule 6.3 and CHAPS Rule 6.3
In `app_scam_reimbursement/README.md`, you note several places where two texts must be read together. There is one more in **FPS Schedule 4 Rule 6.3(1)–(2)**:
- FPS Rule 6.3 says: *"1. to the Sending PSP, the Reimbursable Amount calculated under clause 4.15, minus the Reimbursable Contribution Amount **calculated under clause 5.5**; 2. to the Receiving PSP, the Reimbursable Contribution Amount **calculated under clause 5.5**"*, omitting *"or clause 5.6, as applicable"*.
- When the Bank of England drafted **CHAPS Annex A Clause 6.3(1)–(2)**, it spotted that slip and explicitly wrote: *"calculated under clause 5.5 **(or clause 5.6, as applicable)**"*.
- Your model rightly uses the actual contribution after Rule 5.6 (matching SR1 para 5.17's *"not including any amount deducted under paragraph 5.15"* and CHAPS Clause 6.3); citing that drafting omission in `app_scam_reimbursement/README.md` alongside SR1 para 5.17 makes your reading airtight.

</details>

---

## 3. Making These Rules Rock-Solid for Financial Businesses

If your goal is to pitch and deploy this stack into **UK banks, payment service providers (PSPs), EMIs, claims-management platforms, and audit/compliance teams**, here are the highest-leverage improvements that turn these three modules from "reference calculators" into **production financial compliance infrastructure**:

### 3.1 Expand `app_scam_deadlines` into the full end-to-end FPS/CHAPS SLA clock
Right now `app_scam_deadlines` computes two deadlines (Victim reimbursement: 5 / 35 business days; Receiving PSP RCA payment: 5 business days). In a bank's fraud-operations queue, **five other mandatory scheme deadlines** run off the exact same business-day calendar and cause compliance breaches under Pay.UK's Compliance Monitoring Regime:
1. **Rule 4.2(a) & 4.11 — Earliest Assessment Completion Gate (End of 3rd Business Day)**: A Sending PSP is *prohibited* from closing its assessment or demanding a contribution until the end of the 3rd business day after reporting unless all Receiving PSPs have responded. Returning `opportunity_to_respond_ends_on` (the 3rd business day) prevents premature claim closure breaches.
2. **Rule 4.7 — 25th Business Day Stop-the-Clock Response Deadline**: Rule 4.7 explicitly mandates: *"The Sending PSP **must inform the Receiving PSP of the final Business day to respond** to the request"* (recommended no later than the 25th business day after reporting). Returning `twenty_fifth_business_day` directly populates a Sending PSP's outbound RCMS request!
3. **Rule 4.11(2) & 4.12(2) — 1 Business Day Outcome Notification**: Deadline for the Sending PSP to notify Receiving PSP(s) after completing assessment / informing the consumer.
4. **Rule 6.4(1) & 6.5 — Repatriation Deadlines**: 3 business days to execute FPS repatriation after internal sign-off, and the 13-month dormancy expiry after RCA payment.
5. **CHAPS Business Day parity**: CHAPS defines `Business day` to exclude *"a bank **or public** holiday in any part of the United Kingdom"* (whereas FPS says *"bank holiday"*). Since your caller already passes the holiday list, verifying `app_scam_deadlines` clause-by-clause against CHAPS Section 4 & 5 gives you CHAPS deadline coverage almost for free.

### 3.2 Align outputs with PSR's mandatory **Compliance Data Reporting Standard (CDRS)** codes
Under Specific Direction 20, every UK Sending PSP *must* collate and report monthly compliance metrics to Pay.UK under **CDRS** (`psr-compliance-data-reporting-standards.pdf`). Right now there is a small vocabulary gap between your schema and CDRS:
- **CDRS Metric 2.3** requires rejected claims/payments to be bucketed into **10 specific statutory rejection codes**:
  `(i)` pre-7 Oct 2024, `(ii)` unlawful purpose, `(iii)` non-FPS payment system, `(iv)` international payment, `(v)` civil dispute, `(vi)` claimant not a Consumer, `(vii)` not an APP scam, `(viii)` consumer standard of caution, `(ix)` >13 months, `(x)` first-party fraud.
- **CDRS Metric 3.3** tracks stop-the-clock usage across the **5 SR1 para 5.4 reason codes**, and **CDRS Metric 5.2** tracks Consumer Standard of Caution rejections across the **4 sub-standards** (interventions, prompt reporting, info requests, police reporting).
- **Why this matters commercially:** Adding a proved `app_scam_scope` gate (checking `Consumer` thresholds — microenterprise $< 10$ staff and $\le €2\text{m}$ turnover/balance sheet, charity $< £1\text{m}$ annual income — plus UK `Relevant account` exclusions for credit unions, municipal banks, NS&I, and FMIs, and account-control rules under Rule 3.10) and emitting exact CDRS metric codes lets a bank run `uk-proved-rules` across 100,000 claim records to **audit its monthly Pay.UK RCMS / CDRS regulatory return before submission**.

### 3.3 Obtain Pay.UK's *APP Fraud Reimbursement Best Practice Guide* to unlock Partial & Multi-PSP Repatriation and Hybrid Claims
Currently:
- `chaps_scam_reimbursement` throws a `RangeError` whenever partial funds (`amount_pence < required_reimbursement_pence`) are recovered after reimbursement.
- Both reimbursement rules throw a `RangeError` whenever funds are recovered after reimbursement on a claim naming 2+ receiving firms (even if one firm received £0 reimbursable!).
- Hybrid FPS + CHAPS claims (governed by CHAPS Clauses 4.15(i) and 5.6(a)(ii)) are excluded.

In real banking operations, **partial recovery from a frozen mule account is far more common than 100% recovery**. When you bring in a payments specialist/compliance officer to move these rules from `proved` to `reviewed`, ask them to check the readings against Pay.UK's participant-distributed *APP Fraud Reimbursement Best Practice Guide* so you can support:
1. Partial repatriation on CHAPS (aligned with FPS / PS25/5 para 1.4),
2. Per-firm attributed repatriation on multi-PSP claims (`recovered_by_firm`), and
3. A proved `hybrid_scam_reimbursement` rule implementing CHAPS Clause 5.6(a)(ii)'s `Maximum Hybrid Claim Excess`.

### 3.4 Compute SR1 Paragraph 5.12's actual contribution cap when a Sending PSP underpaid
Right now, if a bank passes `paid_to_victim_pence` and it is *less* than `required_reimbursement_pence` (e.g. the bank mistakenly deducted an excess on a vulnerable customer and paid £900 instead of £1,000), `app_scam_reimbursement` flags `paid_to_victim.less_pence: 10000`, **but `claimed_from_receiving_firms` still compares the bank's claim against `owes_pence` calculated on `required_reimbursement_pence`**, even though SR1 para 5.12 caps the receiving PSP's liability at **50% of the lower of (a) what was actually paid and (b) what was required**!
- **Improvement:** Add an optional output field (when `paid_to_victim_pence` is supplied) showing `payable_by_receiving_firms_given_actual_payment` under SR1 para 5.12. For an internal bank audit or bulk historical remediation exercise (like the Carer's Allowance use case), that tells the bank *both* how much it underpaid the victim *and* whether it over-claimed from the receiving PSP before remediating the victim.

<details>
<summary><strong>Expand: Three smaller engineering & DX wins for enterprise/fintech integrators</strong></summary>

1. **TypeScript `.d.ts` generation from `rule.json` (`check.py`-enforced)**: You already have a clean, deterministic JSON Schema subset in `lib/schema.mjs`. Generating `index.d.ts` (and per-rule input/output types) from `rule.json` — and asserting it stays in sync in `check.py` just like `browser.mjs` — will make enterprise TypeScript teams adopt `npm install uk-proved-rules` with zero friction.
2. **Audit Trace / Clause Citations per figure in Output**: Financial compliance officers love seeing *which* clause produced each number (e.g., `contribution_rule: '5.5'` vs `'5.6(i)(a)'` vs `'5.6(i)(b)'`). Because `MODEL.bend` is small, returning an enum tag for the active branch of the formula gives instant auditability for FOS/regulator dispute packs.
3. **WebCrypto SHA-256 or Subresource Integrity guidance for `browser.mjs`**: `index.mjs` verifies the SHA-256 of the `.mjs` file on disk before running, whereas `browser.mjs` notes it cannot hash its own loaded ES module. Documenting Subresource Integrity (`<script type="module" integrity="sha384-...">`) for browser deployments closes that trust-chain gap for regulated financial frontends.

</details>

---

### Summary Priority Checklist
1. **Immediate fixes (repo & site)**:
   - Redeploy `https://www.adaptiveintelligence.tech/the-rules` so `#scams` is live and Carer's Allowance counts match.
   - Fix `README.md` / `WISHLIST.md` track count (`Money and consumer rights: 3 proved`, not `1`) and enforce it in `check.py`.
   - Tighten the two overbroad sentences in `app_scam_reimbursement/README.md` claiming linked claims always match a single combined claim.
   - Guard or flag `contribution.notified_on < paid_on` in `app_scam_deadlines` (Rules 5.1(a), 5.9(1), SR1 para 5.13).
   - Add the two unstated linked-claim edge cases (rejected £0 Claim 1; vulnerable Claim 2 after excess-bearing Claim 1) to *Readings taken* for specialist sign-off.
2. **Next-step upgrades for finance-grade completeness**:
   - Prove `nth` monotonicity in `app_scam_deadlines/LAWS.bend` so stop-the-clock and bank-holiday monotonicity move from "tested" to **proved**.
   - Add the 3rd-day (Rule 4.2) and 25th-day (Rule 4.7) dates to `app_scam_deadlines`, SR1 para 5.12 underpayment reconciliation to `app_scam_reimbursement`, and a CDRS-aligned `app_scam_scope` rule.
