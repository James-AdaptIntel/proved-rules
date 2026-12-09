### A. `challenges.json` entries with outcome `"changed"`

1. **Severity:** improvement
   **Where:** `challenges.json` (id 3); `README.md`, `MODEL.bend` (lines 64–66), `rule.json`, `examples.json`
   **Finding:** Entry 3 states that both regulations 101 and 101A are "quoted and cited", but neither regulation is quoted anywhere in the files; both are only cited and paraphrased.
   **Evidence:** `challenges.json` id 3: `"done": "The fact is now applied_early_under_regulation_101_or_101a, and both regulations are quoted and cited."` No text from regulation 101 or 101A appears in double quotation marks in `README.md`, `MODEL.bend`, `rule.json`, or `examples.json`.
   **Suggested change:** Either quote the operative words of regulations 101(1) and 101A(1) in `README.md` or `MODEL.bend`, or amend `challenges.json` id 3 to say "cited" rather than "quoted and cited".
   **Confidence:** High.

2. **Severity:** improvement
   **Where:** `challenges.json` (id 23); `rule.json` (`agreement.arrangements_with_the_supplier`)
   **Finding:** Entry 23 records "associate unexplained" as fixed, but `rule.json` still does not explain what an associate is; it only points to section 184, which is not in `sources`.
   **Evidence:** `rule.json`: `"Where the lender is an associate of the supplier (section 184 says who is one), the Act treats the arrangements as made before unless the contrary is proved."` Section 184 is absent from `rule.json`'s `sources` array and from `README.md`.
   **Suggested change:** Add a brief plain-English summary of section 184 (e.g. relatives, business partners, and companies under common control) and add section 184 to `sources`, or mark that part of id 23 as only partly done.
   **Confidence:** High.

---

### B. What the changes have broken or made wrong

1. **Severity:** error
   **Where:** `rule.json` (`input.properties.agreement.properties.regulated.description`)
   **Finding:** The summary of the current charge card exemption omits both the three-month period limit and the "without interest" requirement, which can lead a caller with a regulated account (such as one with four-month periods) to answer `regulated: false` and wrongly get `neither`.
   **Evidence:** `rule.json` lists as an exception `"an account that had to be cleared in one payment each period, as a charge card does, before 2011-02-01, and still where it carries no or insignificant charges"`. Article 60F(3) of the Regulated Activities Order exempts such an agreement only where the specified periods are `"of 3 months or less"` (unless secured on land) and the credit is `"provided without interest or other significant charges"`.
   **Suggested change:** State that from 1 February 2011 the exemption applies only where the periods are three months or less (unless secured on land) and the credit is provided without interest or other significant charges.
   **Confidence:** High.

2. **Severity:** error
   **Where:** `rule.json` (`input.properties.agreement.properties.regulated.description`)
   **Finding:** The summary of the pre-15 July 2026 buy now, pay later exemption omits the 12-payment limit and the "no other charges" requirement, which can lead a caller whose pre-15 July 2026 plan carried fees or more than 12 instalments to answer `regulated: false` and wrongly get `neither`.
   **Evidence:** `rule.json` lists as an exception `"buy now, pay later without interest from a lender other than the seller, repaid within a year, if made before 2026-07-15"`. Article 60F(2) of the Regulated Activities Order requires both that `"the number of payments to be made by the borrower is not more than twelve"` (sub-paragraph (b)) and that the credit is `"provided without interest or other ... charges"` (sub-paragraph (d)(ii)).
   **Suggested change:** State `"without interest or other charges, repaid in no more than 12 payments within 12 months"`.
   **Confidence:** High.

3. **Severity:** error
   **Where:** `rule.json` (`input.properties.agreement.properties.regulated.description`)
   **Finding:** Saying `"before 2008, an agreement above the financial limit of its day"` is wrong for agreements made between 1 January 2008 and 5 April 2008 (and up to 30 October 2008 for certain agreements), when the £25,000 financial limit still applied; a caller with a large early-2008 loan could wrongly answer `regulated: true`.
   **Evidence:** The legislative footnote to Consumer Credit Act 1974, section 8(2) states: `"S. 8(2) ceases to have effect and repealed (6.4.2008 for certain purposes otherwise 31.10.2008) by Consumer Credit Act 2006 (c. 14), ss. 2(1)(b), 70, 71(2), Sch. 4"`.
   **Suggested change:** Replace `"before 2008"` with `"before 6 April 2008 (or 31 October 2008 for certain agreements)"`.
   **Confidence:** High.

4. **Severity:** error
   **Where:** `rule.json` (`input.properties.transaction.properties.misrepresentation.description`)
   **Finding:** Restricting the 2014 statutory-redress saving to `"England and Wales"` is wrong for a rule whose `applies_in` is `"United Kingdom"`, and could lead a caller in Scotland or Northern Ireland to answer `misrepresentation: false` and get `neither`.
   **Evidence:** `rule.json` states: `"Answer yes also where you would have such a claim but for the 2014 rule that replaced damages for a misrepresentation with a statutory right to redress (Misrepresentation Act 1967, section 2(4) and (5), in England and Wales)."`. The legislative notes to section 75 in the packet show equivalent modifications inserted by S.I. 2014/870 for Northern Ireland (`"1967 c. 14 (N.I.) s. 2(5)"`) and Scotland (`"1985 c. 73, s. 10(4)"`).
   **Suggested change:** Remove the `"in England and Wales"` limitation and cite the parallel provisions for Northern Ireland (Misrepresentation Act (Northern Ireland) 1967, s. 2(5)) and Scotland (Law Reform (Miscellaneous Provisions) (Scotland) Act 1985, s. 10(4)), adding them to `sources` if quoted.
   **Confidence:** High.

5. **Severity:** error
   **Where:** `rule.json` (`input.properties.linked_credit.properties.amount_of_credit_pence.description`)
   **Finding:** Paraphrasing section 10(3)(b)(ii) as `"or a term bites at or below that balance"` is overly broad and could lead a caller whose agreement has a neutral or borrower-favouring term triggered at or below £60,260 to enter `6026000` or less and wrongly obtain `section_75a`.
   **Evidence:** Consumer Credit Act 1974, section 10(3)(b)(ii) applies only where `"the agreement provides that, if the debit balance rises above a given amount (not exceeding the specified amount), the rate of the total charge for credit increases or any other condition favouring the creditor or his associate comes into operation"`.
   **Suggested change:** Replace `"or a term bites at or below that balance"` with `"or the agreement increases the rate of the total charge for credit, or brings in another condition favouring the lender or its associate, if the debit balance rises above a figure of £60,260 or less"`.
   **Confidence:** High.

6. **Severity:** improvement
   **Where:** `README.md` ("From when" table, row 3; "What to enter" — "Arrangements, for a credit card")
   **Finding:** The "From when" table omits the caveat that charge cards were mostly exempt from the `11 June 2010 to 31 January 2011` row even though the 1989 exemption remained in force until 31 January 2011, and the text asserts that `"The House of Lords upheld the part about purchases abroad in 2007"` without citing `[2007] UKHL 48` in `sources` (accurate from memory, but unsourced in the packet).
   **Evidence:** `README.md` table row 2 says `"No charge card exception (but see below: such accounts were mostly exempt)"`, while row 3 (`From 11 June 2010 to 31 January 2011`) says only `"No charge card exception"`. `sources.json` / `rule.json` lists only `[2006] EWCA Civ 268`, not `[2007] UKHL 48`.
   **Suggested change:** Add the same exemption caveat to row 3 of the table, and either add *Office of Fair Trading v Lloyds TSB Bank plc* [2007] UKHL 48 to `sources` or note that the 2007 House of Lords decision was not read directly.
   **Confidence:** High.

---

### C. The runner's new checks

1. **Severity:** gap
   **Where:** `run_model.mjs` (lines 155–165, `settlementOf`); `rule.json` (`agreement.repayment_by_periods`)
   **Finding:** The runner refuses any `running_account: true` input that omits `repayment_by_periods`, including a running-account facility with no specified repayment periods (such as an overdraft), while `rule.json` only tells callers with an ordinary credit card how to satisfy the requirement.
   **Evidence:** Passing `{ agreement: { ..., running_account: true }, ... }` without `repayment_by_periods` throws `RangeError: agreement.repayment_by_periods is needed where running_account is true: say whether each period must be cleared in one payment (section 75(3)(c))`. `MODEL.bend` models `periodic: Bool` and `LAWS.bend` proves `an_agreement_without_payments_by_periods_is_not_shut_out_by_3c`, yet the caller cannot express a non-periodic running account without supplying `{ must_clear_each_period_in_one_payment: false }`.
   **Suggested change:** Either allow `repayment_by_periods: false` (or an explicit `has_specified_periods: false`) for non-periodic running accounts, or clearly state in `rule.json` and the error message that for a running account without specified repayment periods (such as an overdraft) the caller should pass `{ must_clear_each_period_in_one_payment: false }`.
   **Confidence:** High.

2. **Severity:** gap
   **Where:** `run_model.mjs` (lines 34–38, `plain`)
   **Finding:** `plain()` accepts an object whose prototype is a null-prototype object, allowing inherited properties to be read as facts while bypassing `only()`'s unknown-key check.
   **Evidence:** For `const proto = Object.assign(Object.create(null), { non_commercial: true, extra: 1 }); const a = Object.assign(Object.create(proto), validAgreement);`, `Object.getPrototypeOf(Object.getPrototypeOf(a))` is `null`, so `plain(a)` returns `true`; `Object.keys(a)` ignores `extra`, while `a.non_commercial` evaluates to `true`.
   **Suggested change:** Check `parent === null || parent === Object.prototype` (or, to keep cross-realm plain objects working while rejecting custom null-prototype parents, read facts only via `Object.hasOwn(obj, key)`).
   **Confidence:** High.

3. **Severity:** improvement
   **Where:** `run_model.mjs` (lines 302–309)
   **Finding:** If both `real(fileURLToPath(import.meta.url))` and `real(process.argv[1])` return `null` (for example under a custom loader or virtual module URL when `process.argv[1]` is not a file), `null === null` is `true` and importing the module attempts to read JSON from stdin.
   **Evidence:** Line 309: `if (real(fileURLToPath(import.meta.url)) === real(process.argv[1]))`.
   **Suggested change:** Guard against `null`: `const self = real(fileURLToPath(import.meta.url)); if (self !== null && self === real(process.argv[1]))`.
   **Confidence:** High.

---

### D. Anything else seriously wrong

1. **Severity:** error
   **Where:** `run_model.mjs` (lines 191–195, `linkedOf`); `rule.json` (`linked_credit.other_security_given`)
   **Finding:** On a residential renovation loan over £60,260, `other_security_given` is optional and silently defaults to `false`, so a caller who leaves it out gets a favourable `section_75a` answer even if the loan was backed by a guarantee, indemnity, or pledge.
   **Evidence:** An input with `made_on: "2018-06-01"`, `finances_only_this_supply: true`, `amount_of_credit_pence: 7500000`, `for_renovating_residential_property: true`, and `other_security_given` omitted (as in `examples.json`, "An unsecured £75,000 renovation loan") returns `route: "section_75a"` because `run_model.mjs` line 194 uses `optional(input.other_security_given, ...)`. This is the same silent-favourable-default failure mode that was fixed for charge cards in challenge 35.
   **Suggested change:** Require `other_security_given` to be `true` or `false` whenever `for_renovating_residential_property` is `true`, update `rule.json` to state this, and add `other_security_given: false` to the unsecured renovation examples in `examples.json` and tests.
   **Confidence:** High.
