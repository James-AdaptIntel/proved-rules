| Earlier finding | Done as the record says? | Evidence |
|---|---|---|
| Code audit 1 | yes (claims and mistake; `examples.json` not in packet) | `rule/LAWS.bend:1183–1231` (ten `M.both` laws), `rule/mistakes.py:200–205` (shared-code cancellation mutant) |
| Code audit 3 | yes (claims and mistake; `examples.json` not in packet) | `rule/LAWS.bend:267–283` (two enterprise-and-charity laws), `rule/mistakes.py:53–58` |
| Code audit 6 | yes (mistakes; `examples.json` not in packet) | `rule/mistakes.py:35–52` (three recast threshold mutants), `rule/mistakes.py:60–71, 139–144, 188–199, 219–236, 249–254` (40 mutants total) |
| Code audit 11 (second run 9) | cannot check (`PROOF.bend` not in packet) | `reviews/README.md` ("The code audit", item 11) records partial adoption; `PROOF.bend` was not included in the packet |

---

### 1. The plain-words sentence for the enterprise-and-charity payer omits "not an individual" and is stronger than its two claims

- **Severity:** error
- **Where:** `rule/README.md:209–211`, `rule/LAWS.bend:267–283`, `rule/MODEL.bend:72–75`
- **Finding:** Under "What is proved", the new sentence for a payer that is both an enterprise and a charity failing both tests states unconditionally that such a payer is not a Consumer. Both underlying claims in `LAWS.bend` fix `individual = False{}`, and in `MODEL.bend` a payer who is also an individual is still a Consumer.
- **Evidence:** `rule/README.md:209–211` reads:
  > A payer who is none of the three is not a Consumer. Nor is a payer that is both an enterprise and a charity and fails both tests: ten or more persons, or over two million euros on both figures, with an income of one million pounds or more.

  By contrast, the earlier negative bullets qualify their claims with "as an enterprise" (`rule/README.md:202`) and "as a charity" (`rule/README.md:207`). Both new laws in `rule/LAWS.bend:273` and `rule/LAWS.bend:283` fix `individual` (second field of `M.Payer`) to `False{}`:
  ```bend
  {M.consumer(M.Payer{True{}, False{}, True{}, Nat.add(10n, more), turnover, balance_sheet, True{}, M.Millions{1n+more_income, left_over}}) == False{} : Bool}
  ```
  Concrete case in `MODEL.bend:75`:
  ```bend
  M.Payer{True{}, True{}, True{}, 10n, M.Millions{3n, 0n}, M.Millions{3n, 0n}, True{}, M.Millions{1n, 0n}}
  ```
  This payer is a service user, an enterprise of 10 persons over €2 million on both figures, and a charity with £1 million income, yet `M.consumer` returns `True{}` because `individual` is `True{}` (as proved by `an_individual_is_a_consumer`, `rule/LAWS.bend:188–195`, which quantifies over `+enterprise` and `+charity`).
- **Suggested change:** Qualify `rule/README.md:209–211` to match the laws, e.g.: "Nor is a payer who is not an individual and is both an enterprise and a charity failing both tests: ten or more persons, or over two million euros on both figures, with an income of one million pounds or more."
- **Confidence:** high

---

### 2. Three plausible tired-person mistakes remain unplanted in `mistakes.py` (all refused by existing claims)

- **Severity:** gap
- **Where:** `rule/mistakes.py:9–255`, `rule/MODEL.bend:30, 75, 145`
- **Finding:** Although the 40 mutants cover most branches of `MODEL.bend`, three realistic coding mistakes—each targeting a distinct part of `MODEL.bend` and laws that no existing mutant targets—are still unplanted. None is a specification gap: `LAWS.bend` already refuses all three.
- **Evidence:**
  1. **Dropping the `enterprise` (or `charity`) guard in `consumer` (`rule/MODEL.bend:75`)**: replacing `Bool.and(enterprise, microenterprise(persons, turnover, balance_sheet))` with `microenterprise(persons, turnover, balance_sheet)` (or replacing `Bool.and(charity, under_1_million(income))` with `under_1_million(income)`). Because non-enterprises receive default zero figures, this lets a large charity or non-enterprise body qualify as a microenterprise.
     - *Concrete case:* `M.Payer{True{}, False{}, False{}, 0n, M.Millions{0n, 0n}, M.Millions{0n, 0n}, True{}, M.Millions{1n, 0n}}` returns `True{}` instead of `False{}`.
     - *Refused by:* `the_figures_of_an_enterprise_the_payer_is_not_count_for_nothing` (`rule/LAWS.bend:293`), `a_payer_who_is_none_of_the_three_is_not_a_consumer` (`rule/LAWS.bend:285`), and `a_charity_of_1_million_or_more_is_not_a_consumer` (`rule/LAWS.bend:256`). No existing mutant targets the `enterprise`/`charity` guards or either "counts for nothing" law.
  2. **Negating `controlled` in `tests` (`rule/MODEL.bend:145`)**: replacing `controlled` with `Bool.not(controlled)` by copy-paste momentum, since every other Boolean fact in `Tests{...}` (`consumer`, `fps`, `in_uk`, `authorised`, `scam`, `holder`, `s_uk`, `r_uk`, `r_user`) is wrapped in `Bool.not(...)`.
     - *Concrete case:* an otherwise valid payment to a fraudster's account (`controlled = False{}`) fails `receiving_account_controlled_by_the_payer` and becomes out of scope, while a payment to the payer's own account (`controlled = True{}`) is let in.
     - *Refused by:* `a_payment_with_every_feature_is_in_scope` (`rule/LAWS.bend:381`), `a_payment_into_an_account_the_payer_controls_is_not_in_scope` (`rule/LAWS.bend:501`), and `the_test_receiving_account_controlled_by_the_payer_is_its_fact` (`rule/LAWS.bend:979`).
  3. **Dropping `Nat.is_eq(year, 2024n)` in `before_the_start` (`rule/MODEL.bend:30`)**: replacing `Bool.and(Nat.is_eq(year, 2024n), Bool.or(Nat.is_lt(month, 10n), ...))` with `Bool.or(Nat.is_lt(month, 10n), ...)` so January–September and 1–6 October of 2025 or later are treated as before 7 October 2024.
     - *Concrete case:* `M.Date{2025n, 3n, 4n}` (used in `rule/LAWS.bend:1315`) returns `True{}` instead of `False{}`.
     - *Refused by:* `a_day_in_a_later_year_is_not_before_the_start` (`rule/LAWS.bend:370`), which no existing mutant targets.
- **Suggested change:** Add these three mutants to `rule/mistakes.py` (verifying that each changes at least one worked example in `examples.json`, as all three do on the cases shown in `README.md:621–633`).
- **Confidence:** high (medium only on whether Bend 2's linearity checker requires adding/removing `+` on `year` or `enterprise` in the mutated `MODEL.bend` lines, since Bend could not be run here)

---

### 3. Two of the new planted mistakes are adversarial witnesses rather than mistakes a tired person would make

- **Severity:** improvement
- **Where:** `rule/mistakes.py:53–58, 200–205`
- **Finding:** While the three recast money-limit mutants and the other new mutants are realistic coding errors, the two mutants added for Findings 1 and 3 (`mistakes.py:53–58` and `200–205`) are synthetic expressions copied from the earlier audit's specification-gap witnesses rather than mistakes a tired person would accidentally write.
- **Evidence:**
  - `rule/mistakes.py:54–57` inserts `Bool.or(Bool.and(enterprise, charity), ...)` into `consumer`—letting any payer that is both an enterprise and a charity qualify regardless of size or income. A tired author is far more likely to implement the alternative reading in `rule/README.md:365–366` (testing a charity as a charity only: `Bool.and(Bool.not(charity), Bool.and(enterprise, microenterprise(...)))`), which is refused by `fewer_than_ten_with_turnover_within_2_million_is_a_consumer` (`rule/LAWS.bend:201`). (Note that this alternative reading tests the *positive* enterprise-and-charity case rather than the negative failing-both case; the negative failing-both case is difficult to violate naturally except by a misparenthesised Boolean expression such as dropping the `enterprise`/`charity` guards in Finding 2.)
  - `rule/mistakes.py:201–204` replaces `Bool.or(a1, b1)` on slot 1 of `both` with `Bool.and(Bool.or(a1, b1), Bool.not(Bool.and(a1, b1)))` (explicit XOR on a single slot). A realistic tired-person mistake in a 10-field combiner is dropping `b` on a `test_codes` slot—e.g., writing `a7` instead of `Bool.or(a7, b7)`—which still passes all ten single-payment code laws (because `ground_codes` is `False{}` on slot `vii`) and all single-payment examples, but fails `code_vii_of_two_together_is_code_vii_of_either` (`rule/LAWS.bend:1213`) and any multi-payment claim where the second payment carries code `vii` (such as `rule/README.md:632`).
- **Suggested change:** Keep the two adversarial mutants if their purpose is regression-testing the closed specification gaps (and say so in the comment), or pair/replace them with natural mistakes such as dropping `b7` in `both` and restricting charities to the charity test in `consumer`.
- **Confidence:** high

---

## Things I could not check

- **`rule/PROOF.bend` and `rule/BOOL.bend` (not in packet):** Could not verify point 11 (that three chained lemmas replaced the thirteen nested ladders and shortened `PROOF.bend` by ~330 lines, or how the proof generator produces the relisting proofs).
- **`rule/examples.json` (not in packet):** Could not directly inspect the new worked examples claimed in `reviews/README.md` for findings 1 (shared code `i`), 3 (two enterprise-and-charity examples), and 6 (earlier year, earlier month, `party_to_the_fraud` alone, `claiming_dishonestly` alone), nor confirm that each of the 40 mutants changes at least one worked example.
- **Execution of `bend` and `mutation_check.py`:** Could not run `bend PROOF.bend`, `bend PROOF.bend --verdict`, or `python3 mutation_check.py rules/app_scam_scope`; Bend 2's exact acceptance of unused non-`+` variables in mutated lines (such as `service_user` in `rule/mistakes.py:13–14`) is taken from the prompt's statement that the checks pass.
- **`rule/test_model.py` and `rule/run_model.mjs` (out of scope / not in packet):** Could not verify the test holding `M.Tests` field names to the thirteen places in `LAWS.bend`, or the wrapper's wiring of `M.consumer` into `M.outcome`.

---

## What is sound

- **`M.both` and `M.every_code` are completely pinned down (Finding 1 closed):** `code_i`..`code_x` (`rule/LAWS.bend:17–65`) project all ten slots of `M.Codes` in exact order. Laws `rule/LAWS.bend:1183–1231` equate `code_k(M.both(a, b))` to `Bool.or(code_k(a), code_k(b))` for all ten slots and all `a, b: M.Codes`, uniquely determining `M.both` extensionally. Together with `a_claim_with_no_payments_has_no_code` (`rule/LAWS.bend:1236`, base case `Nil{}`), `each_payment_adds_its_own_codes_wherever_it_is_listed` (`rule/LAWS.bend:1240`, specializing `before = Nil{}` gives the `cons` step), and the ten single-payment laws pinning down all ten slots of `M.codes` (`rule/LAWS.bend:568–741`), structural induction uniquely fixes `M.every_code` on every list of payments. No alternative combiner (such as XOR or intersection on any slot) can pass.
- **`M.consumer` is completely pinned down across all payer combinations (Finding 3 and `service_user`):** Checking all 16 Boolean combinations of `(service_user, individual, enterprise, charity)` together with the exhaustive threshold laws for `M.not_over_2_million` (`rule/LAWS.bend:139–158`) and `M.under_1_million` (`rule/LAWS.bend:161–169`), every case of `M.Payer` is uniquely fixed by `rule/LAWS.bend:176–290`: `service_user = False{}` by line 176; `individual = True{}` by line 188; qualifying enterprise or charity (regardless of the other flag) by lines 201, 213, 246; enterprise-only failing by lines 226, 235; charity-only failing by line 256; both enterprise and charity failing (with `individual = False{}`) by lines 267, 275; and none of the three by line 285.
- **The thirteen tests by place (`rule/LAWS.bend:751–1049`):** Every positional reader `payer_not_a_consumer` through `receiving_account_provided_by_an_excluded_firm` binds `t1`..`t13` in ascending order and returns the matching `t_k`, and every `the_test_*_is_its_fact` law matches the corresponding field and polarity of `Tests` in `rule/MODEL.bend:134, 145` and the plain-words description in `rule/README.md:232–235` (which candidly notes that field names lie outside the proofs).
- **The ten payment-code laws and full failure coverage (`rule/LAWS.bend:568–741`):** Every slot `i`..`x` matches `rule/MODEL.bend:205–216` and the table in `rule/README.md:161–172`; all 13 scope failures and all 6 refusal grounds map to at least one code.
- **All other changed plain-words sentences in `rule/README.md` "What is proved":** The claim counts (`106` total: `91` universal and `15` single cases—1 for €2M, 4 for `Provider`, 10 particular claims) match `rule/LAWS.bend` exactly; the `service_user` preamble (`rule/README.md:196–197`) matches all 13 payer laws; the restated "at any place" caveat (`rule/README.md:249–254`) accurately states what still rests on `in_scope_somewhere` and `reimbursable_somewhere`; the `both`/`every_code` paragraph (`rule/README.md:255–259`) and non-Consumer claim ("of at least one payment", `rule/README.md:260–261`) match `rule/LAWS.bend:1183–1260`; and all five particular-claim bullets (`rule/README.md:266–275`) are backed by both outcome and code laws (`rule/LAWS.bend:1306–1347`).
- **Search strings and named claims in `rule/mistakes.py`:** Every one of the 40 mutants matches a unique substring of `rule/MODEL.bend` and genuinely falsifies its named claim in `rule/LAWS.bend`; the three recast money-limit mutants (`rule/mistakes.py:35–52`) now model realistic `<` vs `<=` and ignored-cents boundary mistakes, and the other new mutants (`service_user`, earlier year, 0-indexed October, receiving-only excluded firm, uncoded failures under `vii`, `dishonest`/`party` alone, out-of-scope `reimbursable`, first-payment-only `any_reimbursable`/`every_code`, codes on `IncludesReimbursable`) are realistic mistakes.
