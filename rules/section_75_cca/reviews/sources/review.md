### Findings

#### 1. Pre-2011 monthly charge card example and README claim are wrong: a 2009 charge card was an exempt (unregulated) agreement, not covered by section 75
- **Severity:** error
- **Where:** `examples.json` (case 12, "A monthly charge card agreement made in 2009"); `README.md` ("What writing it down brought out", bullet 4; "From when" table).
- **Finding:** `README.md` highlights as a finding of the formalisation that a charge card taken out before 1 February 2011 is not shut out by section 75(3)(c), and Example 12 models a 2009 monthly charge card as `regulated: true` and covered by section 75. In law, a monthly charge card agreement made in 2009 was an exempt (unregulated) agreement, so section 75 did not apply to it.
- **Evidence:** The Explanatory Note to S.I. 2010/1010 in the packet states directly: `"Regulation 24 amends section 75 of the Act to ensure that the application of this section does not change following changes made by regulation 66 to the Consumer Credit (Exempt Agreements) Order 1989."` Relying on memory of S.I. 1989/869, article 3(1)(a)(ii) exempted debtor-creditor-supplier running-account agreements requiring repayment in a single payment per specified period; regulation 66 narrowed that exemption only for agreements entered into on or after 1 February 2011 (under regulation 100(1)). Therefore, a 2009 monthly charge card was not regulated (`regulated: false`), and inserting `"regulated": true` in Example 12 produces a legally false result (`route: "section_75"`, `creditor_jointly_and_severally_liable: true`).
- **Suggested change:** Remove the fourth bullet from "What writing it down brought out" in `README.md` (or replace it with an accurate explanation that pre-2011 charge cards were already exempt under the 1989 Order, which is why regulation 24 was enacted only to preserve the status quo when regulation 66 narrowed that exemption). Replace Example 12 with an example where `regulated: false` (or a pre-2011 agreement that genuinely was regulated and is affected by the 2010 transitional dates, such as a pre-11 June 2010 linked loan excluded from section 75A).
- **Confidence:** high (the purpose of regulation 24 is in the packet's Explanatory Note; the specific article number of S.I. 1989/869 is from memory).

---

#### 2. Four-party card networks (Visa/Mastercard) are left ambiguous in `rule.json` and `README.md`, risking false negatives for ordinary credit card users
- **Severity:** gap
- **Where:** `rule.json` (`input.properties.agreement.properties.arrangements_with_the_supplier`); `README.md` ("What to enter").
- **Finding:** `rule.json` and `README.md` tell the caller only that a card used with a merchant that accepts that card network "may rest on such arrangements; that is for you to answer", without explaining that UK House of Lords authority settles that four-party card schemes (Visa, Mastercard) satisfy sections 12(b) and 187(1). An ordinary consumer buying from a shop with a Visa or Mastercard credit card is likely to answer `none` and be told incorrectly that section 75 does not apply.
- **Evidence:** Relying on memory, *Office of Fair Trading v Lloyds TSB Bank plc* [2007] UKHL 48 held that four-party credit card schemes constitute "arrangements" between the card issuer and the supplier for the purposes of sections 12(b) and 187(1), even though there is no direct contract between them. In `examples.json` (cases 1–6), the author sets `"arrangements_with_the_supplier": "made_before"` for ordinary credit card purchases without explanation, yet `rule.json` leaves callers in the dark. (Note also that where a merchant joined the card network *after* the card agreement was made, the arrangement is strictly `expected` under s. 187(2) and s. 11(4), which still yields s. 12(b).)
- **Suggested change:** State plainly in `rule.json` and `README.md` that under *OFT v Lloyds TSB Bank plc* [2007] UKHL 48, an ordinary direct purchase on a Visa, Mastercard or American Express credit card from a merchant that accepts that network rests on arrangements (`made_before` or `expected`), and that the difficult cases requiring legal judgment are payments routed through intermediaries (such as payment platforms, digital wallets, or agents—see *Steiner v National Westminster Bank plc* [2022] EWHC 2519 (KB), from memory).
- **Confidence:** high (case law from memory).

---

#### 3. Hire purchase (`buys_from_the_lender` / section 12(a)) returns `route: "neither"` without warning that the borrower already has a direct claim against the lender, and risks misclassifying dealer-arranged hire purchase
- **Severity:** gap
- **Where:** `rule.json` (`input.properties.agreement.properties.credit_use`, `output.properties.route`); `README.md` ("The rule in six steps", step 1); `examples.json` (case 10).
- **Finding:** A consumer who bought a car on hire purchase through a dealership will often think the dealership is the supplier (`pays_a_supplier`) rather than the finance company (`buys_from_the_lender`). Conversely, a consumer who correctly enters `buys_from_the_lender` receives `route: "neither"` and `creditor_jointly_and_severally_liable: false` with no warning that they already have a direct contractual claim against the lender as the supplier.
- **Evidence:** In `rule.json`, `buys_from_the_lender` is described only as `"the lender is the seller, as in hire purchase or a shop's own credit"`. In practice, under dealer-arranged hire purchase or conditional sale, the dealer sells the goods to the finance company and the finance company supplies them to the consumer under s. 11(1)(a) and s. 12(a) (and s. 189(1) defines `"supplier"` in relation to s. 11(1)(a) as `"the creditor"`). Only a comment in `LAWS.bend` (line 66) and Reading 2 for section 75A mention that the claim is already against the lender; `output` and step 1 of `README.md` do not.
- **Suggested change:** In `rule.json`, clarify under `buys_from_the_lender` that in hire purchase or conditional sale arranged at a car dealership or shop, the finance company is legally the supplier even though the consumer dealt with the dealer. In `README.md` (step 1) and `rule.json` (`output.properties.agreement_within_section_12`), state explicitly that where `agreement_within_section_12` is `"a"`, section 75 does not apply because the lender is itself the supplier and the borrower's claim is directly against the lender.
- **Confidence:** high.

---

#### 4. Section 10(3) (how running-account credit is measured against a statutory amount of credit) is omitted for section 75A(6)(b)'s £60,260 cap
- **Severity:** gap
- **Where:** `MODEL.bend` (line 333); `rule.json` (`input.properties.linked_credit.properties.amount_of_credit_pence`); `README.md` ("The rule in six steps", step 6).
- **Finding:** Section 10(3) of the Act prescribes special rules for determining whether running-account credit exceeds a specified amount of credit in any provision of the Act (except s. 17(1)(a)), including section 75A(6)(b)'s £60,260 cap. The model allows `running_account: true` with `finances_only_this_supply: true` (matching regulation 100(3)(a) of S.I. 2010/1010) but compares `amount_of_credit_pence` directly against £60,260 without applying or mentioning section 10(3).
- **Evidence:** Section 10(3) in the packet (amended by S.I. 2010/1010, reg. 44 specifically for the 2010 Directive provisions) provides that running-account credit `"shall be taken not to exceed the amount specified in that provision ('the specified amount')"` if the credit limit does not exceed £60,260 (s. 10(3)(a)) **or**, even if the credit limit exceeds £60,260 or there is no credit limit, if any of s. 10(3)(b)(i) (single drawdown cap <= £60,260), (ii) (rate/condition trigger <= £60,260), or (iii) (probable debit balance will never exceed £60,260) applies. For example, a running-account facility dedicated to a £45,000 service contract with a £70,000 credit limit where the debtor cannot draw more than £50,000 at any one time is deemed not to exceed £60,260 under s. 10(3)(b)(i), yet `MODEL.bend` would exclude it under `credit_over_60260`.
- **Suggested change:** Either model s. 10(3) for running-account linked credit agreements, or instruct callers in `rule.json` (`amount_of_credit_pence`) and `README.md` how to determine the statutory amount of credit under section 10(3) (and note s. 9(4) excluding items in the total charge for credit).
- **Confidence:** high.

---

#### 5. Three claims in `README.md` ("What is proved") are broader than the formal theorems in `LAWS.bend`
- **Severity:** error
- **Where:** `README.md` ("What is proved": "Which agreements" bullets 1 and 2, "Section 75A" bullet 3); `LAWS.bend` (lines 16–20, 36–41, 626–645).
- **Finding:** Two universal claims in `README.md` are backed in `LAWS.bend` only by single-date test cases, and the positive theorem for section 75A (`section_75a_applies_when_every_condition_is_met`) excludes residential renovation loans over £60,260, so the renovation carve-out is never positively proved to make section 75A available.
- **Evidence:**
  1. `README.md`: *"The rule answers agreements from 20 May 1985, and not the day before."* In `LAWS.bend` lines 16–20, `the_rule_answers_from_20_may_1985` and `the_rule_does_not_answer_19_may_1985` only check the two concrete dates `Date{1985n, 5n, 20n}` and `Date{1985n, 5n, 19n}`, not universally for all dates on or after 20 May 1985.
  2. `README.md`: *"The charge card exception reaches every agreement from 1 February 2011; an earlier one only if the 2010 changes were applied early, and never one from before 30 April 2010."* In `LAWS.bend` lines 40–41, `early_application_does_not_reach_29_april_2010` only checks the single date `Date{2010n, 4n, 29n}`, not universally for all dates before 30 April 2010.
  3. `README.md`: *"With all of it met, the claim may be pursued against the lender."* In `LAWS.bend` line 643, `section_75a_applies_when_every_condition_is_met` includes the hypothesis `for h5: {M.more(credit, M.Sum{60n, 260n, 0n}) == False{} : Bool}`. Consequently, no law in `LAWS.bend` proves that an unsecured residential renovation agreement made on or after 21 March 2016 with `credit > £60,260` yields `M.available_a(...) == True{}` (lines 563–564 only test `M.renovation_agreement` on a single date).
- **Suggested change:** Add universal laws in `LAWS.bend` for (1) all dates on/after 20 May 1985 (`answerable == True`) and before 20 May 1985 (`answerable == False`), (2) all dates before 30 April 2010 (`charge_card_words_apply == False` regardless of `early`), and (3) a positive law for `available_a == True` when `credit > £60,260` and `renovation_agreement == True` (or generalise `h5` to `Bool.and(M.more(credit, M.Sum{60n, 260n, 0n}), Bool.not(M.renovation_agreement(made, False{}, renovation))) == False{}`).
- **Confidence:** high.

---

#### 6. Statutory modifications to section 75 shown in the packet's own amendment notes are omitted from "What is left out" and `not_covered`
- **Severity:** gap
- **Where:** `README.md` ("What is left out"); `rule.json` (`not_covered`).
- **Finding:** `README.md` and `rule.json` list green deal plans (from section 75A's C-note) as left out, but omit two sets of statutory modifications to section 75 that appear in section 75's own C-notes in the packet.
- **Evidence:** The packet's text of section 75 includes four C-notes:
  - S.I. 2014/870 (The Consumer Protection (Amendment) Regulations 2014), regs. 5, 6 and 8, inserting s. 2(5) into the Misrepresentation Act 1967, s. 2(5) into the Misrepresentation Act (Northern Ireland) 1967, and s. 10(4) into the Law Reform (Miscellaneous Provisions) (Scotland) Act 1985, which apply section 75 with modifications (from memory: preserving section 75 liability for misrepresentation where a consumer has statutory redress for a misleading action under Part 4A of the Consumer Protection from Unfair Trading Regulations 2008).
  - S.I. 2018/1253 (The Financial Services and Markets Act 2000 (Claims Management Activity) Order 2018), art. 84(4)–(5), modifying section 75.
- **Suggested change:** Add both statutory modifications to "What is left out" in `README.md` and `not_covered` in `rule.json`.
- **Confidence:** high (the C-notes are in the packet; the substance of s. 2(5) of the Misrepresentation Act 1967 is from memory).

---

#### 7. Buy Now Pay Later ("regulated deferred payment credit agreements", in force from 15 July 2026) and the £25,000 business-borrowing exemption are unmentioned, leaving callers without guidance on `regulated`
- **Severity:** gap
- **Where:** `rule.json` (`input.properties.agreement.properties.regulated`); `README.md` ("What to enter", "What is left out").
- **Finding:** By 9 December 2026 (the date of the packet), third-party Buy Now Pay Later agreements entered into on or after 15 July 2026 became regulated under S.I. 2025/859, and business borrowing by an individual or small partnership is regulated only up to £25,000. Neither is mentioned in `rule.json` or `README.md`, even though both directly determine the `regulated` input for common consumer and sole-trader scenarios.
- **Evidence:** Section 189(1) in the packet contains the definition of `"regulated deferred payment credit agreement"` (inserted by S.I. 2025/859, in force 15 July 2026), bringing third-party deferred payment credit (BNPL) within regulation (and thus within section 75), whereas merchant-provided 0% interest <=12-month/<=12-repayment agreements and pre-15 July 2026 BNPL agreements remain exempt under article 60F(2) of the Regulated Activities Order. Similarly, relying on memory of RAO article 60C(3), credit entered into wholly or predominantly for business purposes is exempt if the credit exceeds £25,000, but regulated if £25,000 or less (as implicitly assumed in Example 17's £20,000 van loan).
- **Suggested change:** Expand the `regulated` description in `rule.json` (and add a note in `README.md`) to flag the main common exemptions and boundaries: BNPL / deferred payment credit (third-party BNPL regulated from 15 July 2026; merchant-provided 0% <=12-month credit and pre-15 July 2026 BNPL generally exempt) and business borrowing by an individual or small partnership (exempt if credit exceeds £25,000; regulated if £25,000 or less, in which case section 75 can apply even though section 75A(6)(c) does not).
- **Confidence:** high (s. 189(1) BNPL definition and 15.7.2026 commencement are in the packet; RAO art. 60C(3) and art. 60F(2) details are from memory).

---

#### 8. `agreement_within_section_12` reports `"a"`, `"b"`, or `"c"` even when `regulated` is `false`
- **Severity:** error
- **Where:** `MODEL.bend` (lines 164–167); `run_model.mjs` (line 246); `rule.json` (`output.properties.agreement_within_section_12`).
- **Finding:** When `regulated` is `false` (for example, a limited company's corporate credit card or an exempt agreement), `run_model.mjs` still outputs `agreement_within_section_12: "b"`. Under sections 11 and 12 of the Act, an unregulated agreement cannot fall within section 12 at all.
- **Evidence:** Section 12 opens: `"A debtor-creditor-supplier agreement is a regulated consumer credit agreement being— (a)... (b)... (c)..."`, and section 11(1)–(2) likewise define restricted-use and unrestricted-use credit agreements as `"a regulated consumer credit agreement"`. In `MODEL.bend`, `limb_of(chain)` ignores `agreement.regulated`. Although `rule.json` notes in the output description that `"Section 12 also requires the agreement to be regulated, which is reported as its own ground"`, a caller or AI assistant reading `agreement_within_section_12: "b"` is given a legally false classification.
- **Suggested change:** Either pass `agreement.regulated` into `limb_of` so that an unregulated agreement returns `OutsideTwelve{}` (`"none"`), or rename the output field to make clear it describes only the credit-use/arrangement structure (e.g., `arrangement_category_if_regulated`).
- **Confidence:** high.

---

#### 9. Example 7 ("A debit card used on an overdraft") misclassifies an overdraft as restricted-use credit (`pays_a_supplier`)
- **Severity:** error
- **Where:** `examples.json` (case 7, "A debit card used on an overdraft").
- **Finding:** Example 7 models a debit card used on an overdraft with `"credit_use": "pays_a_supplier"` and cites section 12(b). Under section 11(3), an overdraft on a current account leaves the debtor free to use the credit as they choose and is therefore unrestricted-use credit (`free_to_spend`).
- **Evidence:** Section 11(3) states: `"An agreement does not fall within subsection (1) if the credit is in fact provided in such a way as to leave the debtor free to use it as he chooses, even though certain uses would contravene that or any other agreement."` A bank current account overdraft can be drawn as cash, transferred, or spent by debit card, so it falls within s. 11(2)–(3) (`free_to_spend`), not s. 11(1)(b) (`pays_a_supplier`). Because section 187(3A) disregards the electronic transfer arrangements in both cases, the output (`route: "neither"`, `agreement_within_section_12: "none"`) happens to be unchanged, but the example models the wrong statutory limb.
- **Suggested change:** Change Example 7 to `"credit_use": "free_to_spend"` with `"lender_knew_what_the_credit_was_for": false` (or `true`, to demonstrate that s. 187(3A) still defeats s. 12(c) even with knowledge), and update its `source` citation from section 12(b) to sections 11(3), 12(c), 75(1) and 187(3A).
- **Confidence:** high.

---

#### 10. Refusal of pre-20 May 1985 agreements conflates the date the agreement was made with the date of the transaction
- **Severity:** gap
- **Where:** `MODEL.bend` (lines 55–59); `README.md` ("From when"); `rule.json` (`applies_in`, `input.properties.agreement.properties.made_on`); `run_model.mjs` (lines 190–192).
- **Finding:** The model refuses any agreement made before 20 May 1985 on the stated footing that both of today's price limits came into force on that day. In fact, S.I. 1983/1878 had no transitional restriction to post-1985 agreements, so a purchase made today on a credit card opened between 1 July 1977 and 19 May 1985 is governed by today's £100 and £30,000 limits.
- **Evidence:** Under Schedule 3, paragraph 15 to the Act, section 75 applies to regulated agreements made on or after **1 July 1977**. S.I. 1983/1878 (in the packet) substituted £100 on 1 January 1984 (art. 3) and £30,000 on 20 May 1985 (art. 4) without any saving restricting those limits to agreements entered into on or after those dates. While refusing pre-20 May 1985 agreements avoids giving a wrong answer for hypothetical pre-1985 purchases, it unnecessarily excludes valid modern purchases on 1977–1985 credit cards and misstates the legal effect of 20 May 1985.
- **Suggested change:** Either accept agreements from 1 July 1977 (assuming the purchase itself took place on or after 20 May 1985, which is true of every non-time-barred claim), or—if keeping the 20 May 1985 cutoff—explain accurately that it is a conservative cutoff to guarantee the purchase also occurred after 20 May 1985, and that section 75 itself applies to agreements made from 1 July 1977.
- **Confidence:** high.

---

#### 11. Material consumer-facing legal points are omitted or framed misleadingly in "What is left out"
- **Severity:** gap
- **Where:** `README.md` ("What is left out"); `rule.json` (`not_covered`).
- **Finding:** Several legal rules outside the model would materially affect what a consumer should do on the strength of its answer, and one existing bullet ("Where the purchase was made or where the supplier is. The rule does not ask.") implies a territorial caveat that does not exist.
- **Evidence:**
  1. **Overseas purchases:** Relying on memory, *Office of Fair Trading v Lloyds TSB Bank plc* [2007] UKHL 48 held that section 75 **does** apply to foreign transactions (purchases made abroad or from overseas suppliers under a UK-regulated credit agreement). Listing `"Where the purchase was made or where the supplier is. The rule does not ask."` under "What is left out" could mislead a consumer into thinking overseas purchases are outside scope or uncertain.
  2. **Limitation periods:** `README.md` mentions `"Time limits for claiming"` without giving the headline statutory periods (relying on memory: generally 6 years from breach/accrual in England, Wales and Northern Ireland under the Limitation Act 1980; 5 years in Scotland under the Prescription and Limitation (Scotland) Act 1973; and 6 months from a lender's final response to complain to the FOS).
  3. **Rescission of the credit agreement:** Relying on memory, *Durkin v DSG Retail Ltd* [2014] UKSC 21 held that a debtor who validly rescinds a supply contract for breach or misrepresentation is also entitled to rescind the associated credit agreement. Nothing in `README.md` or `rule.json` notes the interaction with rescission or cancellation (see also s. 189(1), `"consumer credit agreement"`, which preserves cancelled agreements under s. 69 so far as they remain in force).
  4. **No duty to pursue the supplier first under section 75:** Unlike section 75A (and contrary to the practical advice in the FOS press release), section 75(1) imposes no legal requirement to contact or pursue the supplier before claiming against the lender.
- **Suggested change:** Clarify in `README.md` that UK-regulated credit agreements cover overseas purchases under *OFT v Lloyds TSB*; add brief signposts on statutory limitation periods (6 years E&W/NI, 5 years Scotland), rescission (*Durkin*), and the fact that section 75 does not legally require pursuing the supplier first.
- **Confidence:** high (case law and limitation periods from memory).

---

#### 12. Minor drafting, modelling, and documentation discrepancies
- **Severity:** improvement
- **Where:** `README.md` ("Sources", "What is proved"); `rule.json` (`sources`, `input.properties.agreement.properties.arrangements_with_the_supplier`, `input.properties.agreement.properties.non_commercial`); `MODEL.bend` (lines 41–42, 221).
- **Finding:** Five minor issues that do not change the `route` output on valid inputs but should be tidied up:
  1. **Missing source entry for regulation 99:** `MODEL.bend` (line 9) and `examples.json` (cases 11 and 12) cite regulation 99 of S.I. 2010/1010, and it is in the packet, but `README.md` ("Sources") and `rule.json` (`sources`) list only regulations 100, 101 and 101A.
  2. **Section 75(3)(c) reported on non-DCS agreements:** `MODEL.bend` line 221 sets the `charge_card` ground whenever `charge_card_words_apply` and `charge_card` are true, even if the agreement is outside s. 12(b)–(c). Strictly, s. 75(3)(c) applies only `"under a debtor-creditor-supplier agreement for running-account credit"`.
  3. **Section 75A and going over a credit limit:** `README.md` ("What is proved") and `LAWS.bend` (lines 660–668) state that going over a credit limit makes no difference to section 75A, without noting that—unlike section 75(4)—section 75A contains no express saving for contravening a term of the agreement.
  4. **"Associate" unexplained for lay callers:** `rule.json` uses the statutory term `"associates"` (s. 187(4)–(5)) without explaining that section 184 defines it to include relatives, business partners, and companies under common control/group companies. Similarly, `non_commercial` could note s. 189(2) (occasional transactions do not constitute carrying on a business).
  5. **`Sum` has no normalisation invariant in `MODEL.bend`:** `Sum{thousands, pounds, pence}` does not constrain `pounds < 1000` or `pence < 100` in the Bend type (only `run_model.mjs` lines 66–71 normalises). While `more` is still a total order on `Sum`, unnormalised values like `Sum{0n, 100n, 100n}` (£101) would be treated as `<= Sum{0n, 100n, 1n}` (£100.01) if constructed directly in Bend.
- **Evidence:** Exact lines cited above.
- **Suggested change:** Add regulation 99 to the source lists; explain "associate" briefly in `rule.json`; note in `MODEL.bend` comments that `Sum` assumes canonical form (`pounds < 1000`, `pence < 100`); optionally gate the `charge_card` ground on `b_or_c(limb_of(chain))`.
- **Confidence:** high.

---

### Things I could not check
- **Three quotations from the Financial Ombudsman Service's business guidance** in `README.md` (`"The consumer doesn't have to pay the full cash price of the goods on credit to have a valid Section 75 claim."`, `"the cash price of the goods or services is more than £100 but no more than £30,000"`, and `"Such intermediaries don't always mean that a Section 75 claim isn't valid."`): the packet's extract of that page contains only the seven section headings, not the body text.
- **Section 181 of the Consumer Credit Act 1974** (cited in `README.md`, "What may change", for the Treasury's power to amend £100 and £30,000 by affirmative order): section 181 is not in the packet (S.I. 1983/1878 confirms the affirmative procedure in 1983 under the Secretary of State; the transfer of the power to the Treasury under S.I. 2013/1881 is from memory).
- **Schedule 1 to FSMA 2023 and S.I. 2023/779** (confirming that S.I. 2010/1010 was revoked on 29 August 2023): not in the packet, though consistent with the 2023-08-28 point-in-time URLs in `rule.json` and the 29.8.2023 commencement note on FSMA 2023 s. 1(1).
- **Machine-checked proofs (`PROOF.bend`) and compiled JS (`section_75_cca.mjs`)**: not in the packet and outside the scope of this audit.

---

### What is sound
- **Revocation of S.I. 2010/1010 and continued effect of transitional dates (Reading 1):** Reading 1 is well supported by the exact text of FSMA 2023 section 1(4) (`"as those amendments had effect immediately before the revocation"`), and `README.md` states the alternative reading fairly. The dates 30 April 2010 (reg. 101), 11 June 2010 (reg. 100(3)(a), (4)(a)), 1 February 2011 (reg. 100(1)), and 21 March 2016 (s. 189(1), `"residential renovation agreement"`) are all accurately sourced and implemented in `MODEL.bend`.
- **Section 75(3)(b) price limits and item-by-item rule:** The strict lower bound (`> £100.00`), inclusive upper bound (`<= £30,000.00`), item-by-item evaluation (`each_covered` / `any_covered`), and partial financing (`paid_with_this_credit` with s. 189(1) `"finance"`) match the Act exactly. The catch of the FOS press release's `"less than £30,000"` slip is accurate.
- **Section 75(3)(c) charge card mechanics (post-1 February 2011):** Requiring running-account credit, specified periods, single-payment repayment of the whole period's credit (as a contractual requirement, not voluntary behaviour — Reading 6), and applying the 3-month ceiling only where *not* secured on land (`Bool.or(secured, Nat.is_le(months, 3n))`) faithfully reflect s. 75(3)(c)(i)–(ii).
- **Section 75A core structure and readings:**
  - Limiting s. 75A to breach of contract (not misrepresentation), requiring financing of the complained-of transaction (Reading 3), and excluding the creditor's own sale and refinancing (Reading 2) are sound.
  - Measuring s. 75A(6)(a)'s £30,000 floor on the cash value of the supply as a whole (Reading 4) — allowing `Both{}` where multiple sub-£30,000 items exceed £30,000 in aggregate (Example 19) — accurately reflects the textual contrast between s. 75(3)(b) and s. 75A(6)(a).
  - Allowing `FreeToUse` to qualify if the caller confirms exclusivity (Reading 9) and reading `"residential renovation agreement"` without importing Article 2(2a)'s EUR 75,000 threshold (Reading 8) are both defensible primary readings with their alternatives stated fairly.
  - All four pursuit conditions in s. 75A(2) and the deemed-satisfaction rule in s. 75A(4) are modelled accurately; s. 75A(6)(b)'s inclusive £60,260 ceiling, s. 75A(6)(c) business exclusion (flagging s. 75A(7)), and s. 75A(8) secured-on-land exclusion are all accurate.
- **Section 12 and section 187 core structure:** The distinction between s. 12(a) (`CreditorSells`), s. 12(b) (`PaysSupplier` with `MadeBefore` or `Expected`), s. 12(c) (`FreeToUse` requiring `MadeBefore` and `knew`), and `Refinances` (`OutsideTwelve`), together with the s. 187(3) and s. 187(3A) disregards, matches the statutory text.
- **Quotations and claim counts:** Every statutory, directive, explanatory note, HMT policy statement, and FOS press release quotation checked against the packet matches word for word (allowing straight/curly quote normalisation). The count of 89 laws (66 universal, 23 single cases) in `LAWS.bend` is exact.
- **Worked examples:** 19 of the 21 cases in `examples.json` (cases 1–6, 8–11, 13–21) are legally sound on their stated facts and match the Act (with only case 12 being wrong on the law and case 7 misclassifying the credit-use limb).
