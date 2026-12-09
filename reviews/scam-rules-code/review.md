Not stuck — I was checking the latest commit (`ae4c6c14`) rather than the cached `main` files, and cross-checking `challenges.json` so I wouldn't repeat any of the 90 challenges you have already logged or held.

One quick note on scope: fetching `https://www.adaptiveintelligence.tech/the-rules` truncated the HTML right before the `#scams` interactive calculator at the bottom of the page, so this review covers the repository code behind `#scams` (`rules/app_scam_reimbursement`, `rules/chaps_scam_reimbursement`, `rules/app_scam_deadlines`, `lib/envelope.mjs`, `lib/schema.mjs`, and `lib/build_browser.mjs`). If you also want the client-side form/UI script from `/the-rules#scams` reviewed, paste or link it and I will go through that too.

Overall the code is unusually tight and disciplined — especially the Lean-verified proof pipeline, the 48-bit step-by-step division (`times_over`), and the `year_shift` fix in `app_scam_deadlines`. Below are the concrete errors, edge cases, and improvements I found that are **not** already covered in `challenges.json`.

---

### 1. Bugs & Inaccuracies

#### 1.1 Misleading overflow refusal message & guarantee (`app_scam_reimbursement` & `chaps_scam_reimbursement`)
In both `run_model.mjs` wrappers, `assess()` catches Bend's `Nat` overflow string and throws:

> *"this claim is too large for this rule to work out to the penny, so it gives no answer. Every claim whose reimbursable payments come to £562,949,953,421.31 or less is answered."*

The same guarantee is repeated in both `README.md` files and both `rule.json` files. It is **false** in two cases:
- **Large non-reimbursable payments**: A claim with £1,000 reimbursable plus two non-reimbursable payments of £2,000,000,000,000 each has reimbursable payments of only £1,000, yet `claimed(payments)` and `not_reimbursable(reported, payments)` overflow $2^{48} - 1$ (`281474976710655` pence) and throw.
- **Large `earlier_linked_claims` figures**: A linked claim with £100 reimbursable, `required_reimbursement_pence: 281474976710655`, and `excess_taken_pence: 10000` overflows `Nat.add(paid_before, excess_before)` in `maximum_left` / `earlier_claims_over_the_maximum`.

**Fix:** Either restate the guarantee in the error message, `README.md`, and `rule.json` to cover **total claimed payments** (and `earlier_linked_claims` sums) rather than only reimbursable payments, or guard those sums explicitly in `run_model.mjs` with a dedicated message.

---

#### 1.2 `excess_entered_where_none_is_allowed` is a naming footgun on linked claims
In both `app_scam_reimbursement/run_model.mjs` and `chaps_scam_reimbursement/run_model.mjs`:
```js
excess_above_the_maximum_excess: model['excess_over_the_limit_on'](linked, barred, maximumExcess, chosen),
excess_entered_where_none_is_allowed: model['excess_where_barred'](barred, chosen),
excess_entered_on_a_linked_claim: model['excess_on_a_linked_claim'](linked, chosen),
```
On a **linked claim** where the victim is *not* vulnerable (`barred === false`) and `excess_chosen_pence = 5000`:
- `excess_allowed_pence` is `0` and `excess_not_allowed_pence` is `5000`
- `excess_entered_on_a_linked_claim` is `true`
- `excess_entered_where_none_is_allowed` is **`false`**

Even though `rule.json` mentions `(rule 4.15(iii))` in the description, any UI or AI assistant reading the boolean name `excess_entered_where_none_is_allowed` will assume it is `true` whenever no excess is allowed. Meanwhile, when `linked && barred && chosen > 0`, both `excess_entered_where_none_is_allowed` and `excess_entered_on_a_linked_claim` are `true` (whereas `excess_above_the_maximum_excess` was explicitly suppressed on linked claims in Challenge 33).

**Fix:** At minimum, tighten the `rule.json` description of `excess_entered_where_none_is_allowed` to say explicitly that it is the *vulnerability* bar (rule 4.15(iii)) and does not fire for a linked claim on its own — and that callers checking whether an impermissible excess was entered should check `excess_not_allowed_pence > 0`.

---

#### 1.3 Stale counts on the live `/the-rules` page
While checking the live page (`https://www.adaptiveintelligence.tech/the-rules`), the top summary card for Carer's Allowance says **`58 claims proved`** and **`78 worked examples`**, but further down:
- *"What has been proved about the earnings rule"* still says **`54 claims about the rule are proved`**.
- *"How it was checked"* still says **`71 cases were worked out by hand`**.

---

### 2. Domain & Specification Gaps Worth Noting

#### 2.1 `recovered_funds` on a linked claim (`app_scam_reimbursement` & `chaps_scam_reimbursement`)
If both `earlier_linked_claims` and `recovered_funds` are supplied on the same call, `run_model.mjs` evaluates recovery solely against *this* linked claim's `required` and `owedInAll` (and checks `recovered <= value` for this claim only). It does not account for recoveries that span across the chain of linked claims (for example, where the excess was taken on claim 1 and funds are recovered on claim 2, or vice versa).
- **Improvement:** Add a sentence in `README.md` / `rule.json` (`not_covered` and `recovered_funds.description`) stating that on a linked claim, `recovered_funds` covers only money recovered from *that* linked claim's payments, not cross-claim recoveries.

#### 2.2 Unnecessary narrowing of the recovery cap claim in `app_scam_reimbursement/README.md`
Under *"What is proved → Money recovered"*, the README says:
> *"On a claim that is not linked, with what comes back the victim never has more than the reimbursable payments, so long as no more than those was recovered."*

That property also holds for a linked claim (since `linked_to_victim <= value`, so `required + (recovered - required) = recovered <= value` whenever `recovered <= value`). Proving it once for any `required <= value` (or adding the linked-claim corollary) removes an artificial caveat.

---

### 3. Code Quality & Performance Improvements

#### 3.1 Deduplicate `run_model.mjs` between Faster Payments and CHAPS
`rules/app_scam_reimbursement/run_model.mjs` and `rules/chaps_scam_reimbursement/run_model.mjs` are ~95% identical (~250 lines duplicated), differing only in the `Proxy` wrapper and ~10 lines in `recovered_funds`. Because `chaps_scam_reimbursement/MODEL.bend` already imports `../app_scam_reimbursement/MODEL.bend`, extracting the shared runner logic into a small helper module (parameterized by `model` and the `recovered_funds` hook) would prevent validation/formatting drift while remaining browser-safe.

#### 3.2 `times_over` in `app_scam_reimbursement/MODEL.bend` is $O(b^2)$ in bit width
```bend
def times_over(+steps: Nat, +base: Nat, +sent: Nat, +divisor: Nat) -> Nat:
  ...
  case 1n+fewer:
    Nat.add(Nat.mul(times_over(fewer, Nat.div(base, 2n), sent, divisor), 2n),
      Nat.div(Nat.add(Nat.mul(left_over(fewer, Nat.div(base, 2n), sent, divisor), 2n), ...), divisor))
```
At every step, `times_over` recurses into both `times_over(fewer, ...)` and `left_over(fewer, ...)`, so `steps = 48n` executes $48 \times 49 / 2 \approx 1{,}176$ recursive calls per receiving firm instead of 48. Returning a pair `(quot, rem)` in a single pass would make it linear in `steps` (~20× less work per multi-firm contribution) if you ever add `app_scam_reimbursement` to `benchmark.mjs`.

#### 3.3 Eager imports in `browser.mjs` as the library grows
`lib/build_browser.mjs` currently generates top-level static `import` statements for every rule's `run_model.mjs` (which in turn imports every compiled Bend `.mjs` file). With 5 rules (~150 KB total) that is completely fine, but once you grow toward the 30+ rules in `WISHLIST.md`, switching `ENTRIES` in `browser.mjs` to dynamic `import()` inside `run()` (keeping `RULES` static so `list()` and `describe()` stay synchronous) will avoid forcing pages like `#scams` to download unrelated rule modules.

---
