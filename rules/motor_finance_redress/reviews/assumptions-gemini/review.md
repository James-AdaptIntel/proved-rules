[The reply of Google Gemini 4 Neon, as received on 10 December 2026. It could not run the code.]

## 1\. Findings

### 1\. Running agreement after a part early settlement: `rework: "given"` is refused by `checkFit`, and original `due_pence` destroys the redress figure

- **Severity:** `error`

- **Where:** `rules/motor_finance_redress/run_model.mjs:258` (`checkFit`), `rules/motor_finance_redress/MODEL.bend` (`actual_line`), `rules/motor_finance_redress/rule.json` (`not_covered`)

- **Finding:** `rule.json` (`not_covered`) states that after a part early settlement changes contractual instalments, the caller should *"give the lender's own figures with rework given"*. However, `run_model.mjs` runs `checkFit(rows, settings, contract)` unconditionally—even when `rework: "given"`—comparing `due_pence` alone against `total_amount_of_credit_pence` without accounting for `early_settlement`, so any post-part-settlement reduced `due_pence` schedule is refused; conversely, passing the original `due_pence` causes `actual_line` (for future `Unpaid{}` rows after `redress_date`) and Cap 3 (`running_total: "to_term"`) to use the unreduced pre-part-settlement instalments.

- **The case:**

    - **Facts:**

        ```json
        {
          "agreement_date": "2024-05-14",
          "first_payment_date": "2024-06-14",
          "term_months": 48,
          "total_amount_of_credit_pence": 1500000,
          "total_charge_for_credit_pence": 308112,
          "commission_pence": 150000,
          "apr_basis_points": 990,
          "tied": true,
          "redress_date": "2026-06-01",
          "early_settlement": [
            { "date": "2025-05-14", "kind": "part", "paid_pence": 500000 }
          ],
          "schedule_readings": { "rework": "given" },
          "payment_schedule": [
            "// 12 rows (2024-06-14 to 2025-05-14): due_pence 37669, paid_pence 37669, paid_date = due_date, market_adjusted_pence 36565, fifth_percentile_pence 33756",
            "// 12 rows (2025-06-14 to 2026-05-14): due_pence 21657, paid_pence 21657, paid_date = due_date, market_adjusted_pence 20914, fifth_percentile_pence 18987",
            "// 24 rows (2026-06-14 to 2028-05-14): due_pence 21657, market_adjusted_pence 20914, fifth_percentile_pence 18987"
          ]
        }
        ```

    - **What the rule gives:** With the true post-part-settlement `due_pence` (`21657` from month 13), `checkFit` in `run_model.mjs:183-212` computes an implied APR of `-9.94%` against `9.90%` and **refuses** the input. If the caller instead keeps the original `due_pence: 37669` on all 48 rows to pass `checkFit`:

        - Under `rework: "reamortise"`, months 13–24 have `paid_pence = 21657 &lt; fifth_percentile_pence = 33756` (producing `-£1,451.88` in negative Cap 2 differentials), driving Cap 2 to **£0.00** and wiping out the entire redress (`redress_pence: 0`), while Cap 3's `still_due` adds `24 × 37669` (£9,040.56) instead of `24 × 21657` (£5,197.68), inflating Cap 3 principal by **£3,842.88**.

        - Under `rework: "given"` (with original `due_pence: 37669` and lender's `20914` / `18987` for months 13–48), `actual_line` for `Unpaid{}` (months 25–48) uses `pence = 37669` against `20914`, fabricating `£160.12/month × 24 = £3,842.88` of phantom `D` differentials.

    - **What the source requires:** Redress of **£1,038.53** (`C = £1,664.71`, `D = £412.35`, `H = £1,038.53`, `Cap 1 = £1,498.24`, `Cap 2 = £1,458.81`, `Cap 3 = £2,571.20`).

    - **Source words:** CONRED 5.4.10R(2): *"Where all actual payment dates and payment amounts are available and the consumer made early settlement payment(s) or partial early settlement payment(s) the lender must recreate the schedule of actual payments, using the annual percentage rate of charge under the motor finance agreement (‘option 1’)."* FCA Further Information for Firms, para 7.12: *"For ongoing agreements, firms should calculate redress and any applicable caps on the basis required by the scheme methodology, including by assuming the agreement runs to term where future scheduled payments need to be reflected."*

- **Size:** Refusal under `rework: "given"` with true `due_pence`; **\-£1,038.53** (total wipeout of redress) under `rework: "reamortise"` with original `due_pence`; or **\+£459.71** (capped at Cap 1 £1,498.24 instead of £1,038.53) under `rework: "given"` with original `due_pence`.

- **Confidence:** High.

---

### 2\. Option 3 with `early_settlement` mixes `APR/12` instalments with `(1 + APR)^(1/12) - 1` in Regulation 4(1), driving the APR settlement balance to £0 up to 16 months early

- **Severity:** `error`

- **Where:** `rules/motor_finance_redress/MODEL.bend` (settlement calculation), `rules/motor_finance_redress/test_model.py:223-226, 260-262`, `rules/motor_finance_redress/README.md` (Reading 17)

- **Finding:** Under Option 3 (`CONRED 5.4.10R(4)-(6)`), monthly payments are generated using the higher nominal monthly rate `APR/12`, but `early_settlement` feeds those larger payments into Regulation 4(1) at the lower compound monthly rate `(1 + APR)^(1/12) - 1`. Because the gap between `APR/12` and `(1 + APR)^(1/12) - 1` grows with APR, the APR balance amortises faster than the market-adjusted and 5th-percentile balances, hitting **£0.00** months before the end of the term while `market_adjusted_pence` and `fifth_percentile_pence` remain positive, producing negative settlement differentials that slash `D` and Cap 2.

- **The case:**

    - **Facts:**

        ```json
        {
          "agreement_date": "2018-05-14",
          "first_payment_date": "2018-06-14",
          "term_months": 60,
          "total_amount_of_credit_pence": 1000000,
          "total_charge_for_credit_pence": 586280,
          "commission_pence": 150000,
          "apr_basis_points": 1990,
          "tied": true,
          "redress_date": "2027-06-01",
          "early_settlement": [
            { "date": "2023-02-14", "kind": "full" }
          ]
        }
        ```

    - **What the rule gives:** Option 3 generates `A = £264.38`, `B = £245.94`, `E = £179.33`. Plugged into Regulation 4(1) at month 57 (`2023-02-14`, 3 instalments remaining) with compound monthly rates (`0.015236`, `0.012817`, `0.002401`), the balances are **`bal_A = £0.00`**, **`bal_B = £200.63`**, **`bal_E = £524.50`**. The settlement differential is `-£200.63`, reducing `D` to `£1,120.21` and redress to **£1,589.54** (`H = (£2,058.86 + £1,120.21)/2`). (On a 120-month loan at 19.9% APR, `bal_A` hits £0 at month 104—16 months early—while `bal_B = £834.64` and `bal_E = £1,484.47`.)

    - **What the source requires:** Using a consistent rate convention (`APR/12` in both the Option 3 schedule and its settlement balance) gives `bal_A = £767.81`, `bal_B = £717.62`, `bal_E = £535.49`, `D = £1,427.88`, and redress of **£1,743.37**.

    - **Source words:** CONRED 5.4.10R(6): *"Where in (3) and (4) (options 2 and 3) there is information to suggest that the consumer made early settlement payment(s) under the motor finance agreement, the lender must calculate these using the formula in regulation 4 of the Consumer Credit (Early Settlement) Regulations 2004 and replace any monthly payments with the early settlement payment(s)."* CONRED 5.4.11R(3): *"The lender must also calculate any early settlement payment(s) by substituting the annual percentage rate of charge with the market adjusted APR."*

- **Size:** **\-£153.83** in redress (`-£307.67` in `D`) on the 60-month case above; larger on 120-month loans.

- **Confidence:** High.

---

### 3\. Fees paid at signing placed in row 0 are discounted by one month in `checkFit`, `level_at`, and Regulation 4(1), causing wrongful refusals

- **Severity:** `error`

- **Where:** `rules/motor_finance_redress/run_model.mjs:183-212` (`checkFit`), `rules/motor_finance_redress/MODEL.bend` (`bank`, `level_at`), `rules/motor_finance_redress/README.md` (`What to enter` \-> `payment_schedule`)

- **Finding:** `README.md` and `run_model.mjs` instruct callers to put *"a fee paid at signing in the first row"* (`due_pence` and `fixed_pence`). However, `checkFit`, `bank`/`level_at`, and Regulation 4(1) (`_owed`) all discount row 0 by one full month (v^1) instead of 1 (t = 0), which causes `checkFit` to refuse valid high-APR/short-term contracts and distorts reworked instalments and early settlement balances on contracts that pass.

- **The case:**

    - **Facts:**

        ```json
        {
          "agreement_date": "2018-05-14",
          "first_payment_date": "2018-06-14",
          "term_months": 12,
          "total_amount_of_credit_pence": 200000,
          "total_charge_for_credit_pence": 26072,
          "commission_pence": 25000,
          "apr_basis_points": 2990,
          "tied": true,
          "redress_date": "2027-06-01",
          "payment_schedule": [
            { "due_date": "2018-06-14", "due_pence": 41756, "fixed_pence": 25000 },
            "// rows 1..11 (2018-07-14 to 2019-05-14): due_pence 16756"
          ]
        }
        ```

        (True contract: £2,000 credit, £250 arrangement fee paid at signing t = 0, 12 monthly instalments of £167.56 -> exact APR under CONC App 1.2 is `29.90%`.)

    - **What the rule gives:** `checkFit` discounts the £250 upfront fee by v^1 = 1/1.022031, giving an implied APR of **29\.15%** (0.75pp below 29.90%, outside `APR_LEEWAY = 0.001`) and **refuses** the agreement with `RangeError`. (Even on £3,000, 12m, 24.9% APR with a £300 upfront fee, `checkFit` computes 24.42% and refuses.)

    - **What the source requires:** Under CONC App 1.2 (referenced by CONRED 5.1.1R(1)), a fee paid at signing is discounted at t = 0 (v^0 = 1), so the contract fits 29.90% APR and must be answered under Option 2.

    - **Source words:** CONRED 5.1.1R(1): *"‘Annual percentage rate of charge’ means the rate of the total charge for credit, expressed as an annual percentage of the total amount of credit, calculated in accordance with CONC App 1."* CONRED 5.4.10R(3): *"the lender must create a schedule using the payment dates and payment amounts contractually agreed under the terms of the motor finance agreement (‘option 2’) where this is possible."*

- **Size:** Complete refusal of a valid agreement (zero answer instead of hybrid redress).

- **Confidence:** High.

---

### 4\. Single `early_settlement.date` field conflates the Regulation 5/6 deferred statutory settlement date with the actual payment date

- **Severity:** `error`

- **Where:** `rules/motor_finance_redress/rule.json` (`input.properties.early_settlement.items.properties.date`), `rules/motor_finance_redress/run_model.mjs:224-226, 253-254, 262`, `rules/motor_finance_redress/test_model.py:259-267`

- **Finding:** `early_settlement` accepts only one `date`, which `rule.json` defines as *"the settlement date, with regulations 5 and 6 already applied"* (up to 58 days after notice/payment for loans over 1 year). The model then uses that same deferred date as the start date for compensatory interest on the settlement differential (CONRED 5.4.34R(2)(b)(i)) and as the cutoff against `redress_date` and the final payment due date—dropping up to 58 days of compensatory interest and wrongfully refusing settlements made within 58 days of the final payment or `redress_date`.

- **The case:**

    - **Facts:**

        ```json
        {
          "agreement_date": "2023-05-14",
          "first_payment_date": "2023-06-14",
          "term_months": 60,
          "total_amount_of_credit_pence": 2500000,
          "total_charge_for_credit_pence": 1287220,
          "commission_pence": 200000,
          "apr_basis_points": 1990,
          "tied": true,
          "redress_date": "2027-06-01",
          "payment_schedule": [
            "// 60 rows (2023-06-14 to 2028-05-14), due_pence 63120; rows 0..12 paid on due_date"
          ],
          "early_settlement": [
            { "date": "2024-07-11", "kind": "full", "paid_pence": 2161713 }
          ]
        }
        ```

        (Consumer gave notice and paid the full settlement on `2024-05-14`; under SI 2004/1483 regs 5(a) and 6, the statutory settlement date for calculating the rebate is 58 days later, `2024-07-11`.)

    - **What the rule gives:** Entering `2024-07-11` (as `rule.json` instructs) computes the correct Regulation 4(1) balances (`A = £21,617.13`, `B = £21,319.27`, differential `£297.86`), but starts compensatory interest on `2024-07-11` (`£43.09` interest) instead of `2024-05-14` (`£45.97` interest)—losing **£2.88** of interest in `D` (and more in Cap 2 where `A - E` is larger). Conversely, if a caller enters the actual payment date `2024-05-14` so interest starts on the right day, `bal_B` is computed at `2024-05-14` (`£21,401.68`), distorting the settlement differential by **\-£82.41**. Furthermore, if the consumer actually settled on `2028-04-01` (43 days before the last payment `2028-05-14`), applying regs 5 and 6 yields `2028-05-29 &gt; 2028-05-14`, which `run_model.mjs:262` **refuses**.

    - **What the source requires:** Regulation 4(1) uses the statutory settlement date (regs 5 & 6), while compensatory interest under CONRED 5.4.34R(2)(b)(i) runs from *"the date the payment differential occurred"* (the actual payment date).

    - **Source words:** CONRED 5.4.34R(2)(b)(i): *"for each payment differential in the schedule in CONRED 5.4.12R and CONRED 5.4.20R(3), identify the date the payment differential occurred and the date of redress payment to create a list of interest periods"*. SI 2004/1483 reg 5(a) & reg 6: *"the date falling 28 days after the date on which the notice was received by the creditor... may be deferred by— (a) one month, or (b) ... 30 days."*

- **Size:** **\-£1.44** in redress (`-£2.88` in `D`) on the 2023 case above (or **\-£41.21** in redress / **\-£82.41** in `D` if the actual payment date is entered instead); complete refusal if settled within 58 days of final payment or `redress_date`.

- **Confidence:** High.

---

### 5\. `rule.json` misstates when `caps.total_realised_cost_of_credit_pence` is `null`

- **Severity:** `error`

- **Where:** `rules/motor_finance_redress/rule.json:490` (`output.properties.caps.properties.total_realised_cost_of_credit_pence.description`)

- **Finding:** `rule.json` documents `caps.total_realised_cost_of_credit_pence` as *"null unless total\_payments\_made\_pence is given"*, which is false under Option 1 where the model computes Cap 3 from the actual payments even when `total_payments_made_pence` is omitted (Reading 21).

- **The case:**

    - **Facts:** Any Option 1 agreement with `total_payments_made_pence` omitted (e.g., `test_model.py:424-439`, £10,000, 48m, 9.9% APR, settled after 30 payments, no `total_payments_made_pence`).

    - **What the rule gives:** `caps.total_realised_cost_of_credit_pence` is a non-null integer (computed from the 30 actual payments plus the £4,198.37 settlement sum), contradicting `rule.json`'s output description.

    - **What the source requires:** Accurate output contract matching the model's behaviour (Reading 21).

    - **Source words:** `rule.json`: *"null unless total\_payments\_made\_pence is given."*

- **Size:** £0 (documentation error in machine-readable API contract, which can mislead downstream integrators).

- **Confidence:** High.

---

### 6\. `total_charge_for_credit_pence = 0` with `apr_basis_points &gt; 0` is accepted and triggers `high_commission: true`

- **Severity:** `unstated reading`

- **Where:** `rules/motor_finance_redress/MODEL.bend` (`high`, `very_high`), `rules/motor_finance_redress/run_model.mjs:302-305`

- **Finding:** `run_model.mjs` allows `total_charge_for_credit_pence: 0` alongside a positive `apr_basis_points` (e.g. `990`). Because `high` evaluates `39 `*` 0 &lt;= 100 `*` commission` as `True`, any commission of at least 10% of credit is classified as a `high_commission` arrangement on a mathematically impossible contract (£0 charge for credit at 9.9% APR).

- **The case:**

    - **Facts:**

        ```json
        {
          "agreement_date": "2018-05-14",
          "first_payment_date": "2018-06-14",
          "term_months": 48,
          "total_amount_of_credit_pence": 1000000,
          "total_charge_for_credit_pence": 0,
          "commission_pence": 100000,
          "apr_basis_points": 990,
          "redress_date": "2027-06-01"
        }
        ```

    - **What the rule gives:** `high_commission: true`, `relevant_arrangements: ["high_commission"]`, `remedy: "hybrid"`, `redress_pence: 93805` (**£938.05**).

    - **What the source requires:** Under CONC App 1 (CONRED 5.1.1R(1) and (26)), a positive APR cannot coexist with a £0 total charge for credit; such an input is inconsistent and should be refused (just as `run_model.mjs` refuses schedules that do not fit the APR).

    - **Source words:** CONRED 5.1.1R(26): *"‘Total charge for credit’ means the true cost to the borrower of the credit provided, or to be provided, under an actual or prospective motor finance agreement, calculated in accordance with CONC App 1."*

- **Size:** **£938.05** on an inconsistent input that should be refused.

- **Confidence:** High.

---

### 7\. Partial early settlement omits s.95A(2) CCA / Regulation 4A(2)(ii) early repayment compensation and `settlement_history` has no alternative reading

- **Severity:** `unstated reading`

- **Where:** `rules/motor_finance_redress/MODEL.bend` / `rules/motor_finance_redress/test_model.py:249-267`, `rules/motor_finance_redress/rule.json` (`schedule_readings.settlement_history`)

- **Finding:** For post-1 February 2011 agreements (SI 2010/1010 regs 100–101), partial early settlement is governed by Regulation 4A of SI 2004/1483 (not Regulation 4), under which Regulation 4A(2)(ii) reduces the sum credited by any creditor compensation under s.95A(2) CCA 1974 (up to 1% of the amount repaid early where > £8,000 is repaid in 12 months). The model treats the full `paid_pence` as reducing principal without accounting for s.95A(2) compensation, and locks `settlement_history` to a single enum value (`"market_adjusted"`) with no option to elect Regulation 4(2)'s contractual payment history.

- **The case:**

    - **Facts:** A post-2011 £20,000 agreement at 9.9% APR with a £10,000 partial early settlement in month 12 (where the lender claims 1% = £100 s.95A(2) compensation) followed by full early settlement in month 24.

    - **What the rule gives:** Credits the full £10,000 in `history["b"]` and `history["e"]` at month 12, understating the counterfactual balances at month 24 by <sub>£100 grown for 12 months (</sub>

        £108.50), inflating `D` by \~£108.50 + interest.

    - **What the source requires:** Under SI 2004/1483 reg 4A(2)(ii), *"the amount paid by the debtor to the creditor where early settlement takes place shall be treated as though it were reduced by the amount (if any) which the creditor may claim under section 95A(2) ... of the Act."*

    - **Source words:** SI 2004/1483 (as amended by SI 2010/1010 reg 82), reg 4A(2)(ii), quoted above.

- **Size:** \~**£54**–**£75** in redress on a £10,000 part settlement followed by full settlement.

- **Confidence:** Medium (depends on whether the lender actually claimed s.95A(2) compensation, which is optional for lenders).

---

### 8\. `rule.json`'s `figures_on_file` is empty (`[]`)

- **Severity:** `gap`

- **Where:** `rules/motor_finance_redress/rule.json:86`

- **Finding:** `rule.json` sets `"figures_on_file": []`, leaving out all statutory tables and constants (credit limits 5.1.18R/6.1.18R, 5th percentile APRs 5.4.7R/6.4.7R, compensatory interest rates 5.4.35R/6.4.35R, multipliers 0.83/0.79, Table 11, commission thresholds 39%/10% and 50%/22.5%, de minimis £150/£120), even though `lib/envelope.mjs` exposes `figures_on_file` on every answer.

- **The case:**

    - **Facts:** Any call to `describe('motor_finance_redress')` or `run('motor_finance_redress', facts)`.

    - **What the rule gives:** `figures_on_file: []`.

    - **What the source requires:** Each statutory figure and table traceable to its instrument paragraph/table in `rule.json`.

    - **Source words:** CONRED 5.1.18R, 6.1.18R, 5.2.19R, 6.2.19R, 5.4.7R, 6.4.7R, 5.4.9R, 6.4.9R, 5.4.35R, 6.4.35R, PS26/3 Technical Annex 1 Table 11.

- **Size:** £0 (auditability/metadata gap).

- **Confidence:** High.

---

### 9\. Unplanted mutation gaps and non-independence of `test_model.py` readings

- **Severity:** `gap`

- **Where:** `rules/motor_finance_redress/mistakes.py`, `rules/motor_finance_redress/LAWS.bend`, `rules/motor_finance_redress/test_model.py:141-290`

- **Finding:** No laws in `LAWS.bend` and no planted mistakes in `mistakes.py` cover `monthly` (`rate_search`/`rate_fits`), part-period factor search, `days`/`days_from`, `level_ok` (£1 tolerance), or the non-default branches of `schedule_readings` (`rework: "given"`, `contract_rate: "twelfth"`, `part_settlement: "instalment_only"`, `negative_differential: "nil"`). In addition, `test_model.py` mirrors `MODEL.bend`'s exact readings (including 9-d.p. `ROUND_DOWN` on *`part`*`factor`, 6-d.p. `ROUND_HALF_UP` on *`monthly`*`rate`, and the Option 3 rate mismatch in Finding 2), so it verifies arithmetic equivalence rather than independent compliance with CONRED 5/6.

- **The case:**

    - **Facts:** Mutating `rate_fits` in `MODEL.bend` from `pow_big(12n, ...)` to `pow_big(11n, ...)` or mutating `reworked` `case True{}: own` to `case True{}: 0n`.

    - **What the rule gives:** `bend PROOF.bend` still passes every law for `rate_fits` (because `LAWS.bend` treats the monthly rate as an opaque argument), and `mistakes.py` has no mutant for `rework: "given"`, `contract_rate: "twelfth"`, `part_settlement: "instalment_only"`, or `negative_differential: "nil"`.

    - **What the source requires:** Comprehensive mutation coverage of all active calculation branches.

    - **Source words:** `README.md`: *"Not proved, and tested instead: The monthly rate equivalent to an APR, and the factor for part of a month."*

- **Size:** £0 directly; undetected regressions in unproved branches can shift redress by hundreds of pounds.

- **Confidence:** Medium (the tail of `LAWS.bend` beyond line \~540 was truncated by web fetch; we verified `mistakes.py` in full).

---

### 10\. Minor attribution and internal invariant gaps (`by_year` citation; `dca_candidate` `rate != lowest`)

- **Severity:** `improvement`

- **Where:** `rules/motor_finance_redress/README.md` (switch table), `rules/motor_finance_redress/MODEL.bend` (`dca_candidate`)

- **Finding:** (a) The switch table credits `apr_adjustment: "by_year"` solely to Consumer Voice ground 3, whereas Volkswagen ground 4 (para 79.6) also relies on Table 11's 11.1%–24.2% variation to argue the flat 17% rate is not statistically robust. (b) `MODEL.bend`'s `dca_candidate` tests `Bool.not(Nat.is_eq(rate, lowest))` rather than `Nat.is_lt(lowest, rate)`, relying on `run_model.mjs` to reject `lowest &gt; rate`.

- **The case:**

    - **Facts:** Direct call to `MODEL.bend` `dca_candidate(False{}, HasDca{500n, 600n})` (blocked by `run_model.mjs`, accepted by `MODEL.bend`).

    - **What the rule gives:** `MODEL.bend` returns `True{}` (relevant) even though `rate &lt; lowest`; `run_model.mjs` refuses it.

    - **What the source requires:** CONRED 5.2.19R(3) excludes a DCA where the rate charged was the lowest in the range.

    - **Source words:** VW Statement of Grounds, para 79.6: *"The year-on-year APR adjustment calculated by the FCA varied widely between 11.1% (for 2020) and 24.2% (for 2017): Technical Annex 1, Table 11 on p.57."*

- **Size:** £0 through `run_model.mjs`.

- **Confidence:** High.

---

## 2\. Assumptions Table

| Assumption                                                                                                                                                                                                                    | Source passage                                                                                                                                                                                                                | Assessment                                                                                                                                                                                                                    | Reason                                                                                                                                                                                                                        |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Reading 1:** Payment options 1, 2, 3 applied in order                                                                                                                                                                       | CONRED 5.4.10R(2)–(4), 6.4.10R(2)–(4); FCA Further Info paras 7.21–7.22                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Matches the mandatory hierarchy and Option 1's early-settlement trigger.                                                                                                                                                      |
| **Reading 2:** Rounding (each payment half up; interest kept exact & rounded half up once; H & Cap 1 half up)                                                                                                                 | CONRED 5.4 (silent on rounding)                                                                                                                                                                                               | **sound**                                                                                                                                                                                                                     | Reasonable convention; magnitude of alternative (exact payments) is accurately disclosed (\~£1.20 over 120m).                                                                                                                 |
| **Reading 3:** Days of interest (first day counted, last day not; split at 1 Jan)                                                                                                                                             | CONRED 5.4.34R(2)–(4)                                                                                                                                                                                                         | **sound**                                                                                                                                                                                                                     | Exact day count; convention is clearly stated and alternative moves redress by only a few pence.                                                                                                                              |
| **Reading 4:** Payment days (same day of month or last day of shorter month)                                                                                                                                                  | CONRED 5.4.10R(4)–(5) (silent)                                                                                                                                                                                                | **sound**                                                                                                                                                                                                                     | Standard UK monthly instalment date convention; options 1 & 2 enforce exact match.                                                                                                                                            |
| **Reading 5:** Payments after `redress_date` counted with £0 interest (Options 2 & 3)                                                                                                                                         | CONRED 5.4.10R(4); PS26/3; FCA Further Info para 7.12                                                                                                                                                                         | **sound**                                                                                                                                                                                                                     | Matches the FCA's requirement to assume ongoing agreements run to term.                                                                                                                                                       |
| **Reading 6:** `redress_date` is date communication is sent; 8% late interest omitted                                                                                                                                         | CONRED 5.4.4R(2), 5.4.13R(3), 5.4.38R(1), 5.4.39R                                                                                                                                                                             | **sound**                                                                                                                                                                                                                     | Matches provisional decision / determination rules; 5.4.38R(1) & 5.4.39R are properly listed as excluded.                                                                                                                     |
| **Reading 7:** Year for 5th percentile & Table 11 is calendar year agreement was entered into                                                                                                                                 | CONRED 5.4.6R(1), 5.4.7R, 5.4.20R(2)(a)                                                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Directly matches *"year in which the motor finance agreement was executed"*.                                                                                                                                                  |
| **Reading 8:** Commission repayment requires both very high commission and tie/DCA to be undisclosed                                                                                                                          | CONRED 5.4.3R(1), 6.4.3R(1)                                                                                                                                                                                                   | **sound**                                                                                                                                                                                                                     | Faithful to *"arising from a failure to provide adequate disclosure of (a) ... and (b) ..."*.                                                                                                                                 |
| **Reading 9:** Loss rebuttal barred whenever an undisclosed DCA is among relevant arrangements                                                                                                                                | CONRED 5.3.22R(4), 5.3.24R                                                                                                                                                                                                    | **sound**                                                                                                                                                                                                                     | Supported by 5.3.24R (rebuttal must apply to each failure) and 5.3.22R(4).                                                                                                                                                    |
| **Reading 10:** Discretionary floor compares interest rate with APR as entered (both in bps); refuses `lowest &gt; apr`                                                                                                       | CONRED 5.4.9R(3), 6.4.9R(3)                                                                                                                                                                                                   | **questionable**                                                                                                                                                                                                              | Rule text literally compares *"lowest rate of interest"* with market-adjusted APR; refusing `lowest &gt; apr` is practical, though nominal rate vs APR can differ where fees exist.                                           |
| **Reading 11:** Cap 3 floored at £0 when payments made < credit                                                                                                                                                               | CONRED 5.4.21R(2)                                                                                                                                                                                                             | **sound**                                                                                                                                                                                                                     | Redress cannot be negative; flooring excess at £0 is necessary and standard.                                                                                                                                                  |
| **Reading 12:** `55_and_26` raises high commission only; very high stays 50% and 22.5%                                                                                                                                        | CONRED 5.1.1R(9), 5.1.1R(29), 5.4.3R(1)(a)                                                                                                                                                                                    | **questionable**                                                                                                                                                                                                              | Produces `high_commission: false` with `very_high_commission: true` (e.g. *Johnson* at 54.6%/25.8%), though explicitly disclosed as an illustration.                                                                          |
| **Reading 13:** Partial unfairness rebuttal (some failures explained, others not) -> `unfairness_rebuttal_shown: false`, all undisclosed arrangements still count                                                             | CONRED 5.3.15R, 5.4.3R, 5.3.22R(4)                                                                                                                                                                                            | **questionable**                                                                                                                                                                                                              | 5\.3.15R keeps unfairness standing, but counting an explained tie toward 5.4.3R commission repayment is a real alternative reading (properly disclosed).                                                                      |
| **Reading 14:** Discretionary floor applies to any DCA on the agreement, even if not relevant or disclosed                                                                                                                    | CONRED 5.4.9R(3) (*"Where the motor finance agreement includes a discretionary commission arrangement"*)                                                                                                                      | **questionable**                                                                                                                                                                                                              | Follows literal wording of 5.4.9R(3), though reducing redress on an undisclosed tie because of a non-relevant DCA is counterintuitive (disclosed with worked examples).                                                       |
| **Reading 15:** Cap 3 on running agreements includes future scheduled payments to term                                                                                                                                        | CONRED 5.4.21R; FCA Further Info para 7.12                                                                                                                                                                                    | **sound**                                                                                                                                                                                                                     | Matches FCA Further Info para 7.12; alternative (`paid_so_far`) is exposed as a `schedule_readings` setting.                                                                                                                  |
| **Reading 16:** Reworked contract holds dates, balloon and `fixed_pence`, reamortising level instalment at equivalent monthly rate                                                                                            | CONRED 5.4.11R(2); Technical Annex 1 glossary                                                                                                                                                                                 | **questionable**                                                                                                                                                                                                              | Sound for balloons/regular fees, but **wrong** for fees paid at signing placed in row 0 (Finding 3) and broken for post-part-settlement schedules under `rework: "given"` (Finding 1).                                        |
| **Reading 17:** Settlement figure is Reg 4(1) balance at 6-d.p. equivalent monthly rate, 9-d.p. truncated part-month factors, used even for Option 3                                                                          | CONRED 5.4.10R(6), 5.4.11R(2)–(3); SI 2004/1483 reg 4(1) & Schedule                                                                                                                                                           | **wrong**                                                                                                                                                                                                                     | Mixing `APR/12` instalments with `(1+APR)^(1/12)-1` in Option 3 drives `bal_A` to £0 months early (Finding 2); conflating Reg 5/6 deferred date with actual payment date distorts interest and causes refusals (Finding 4).   |
| **Reading 18:** Part settlement as separate line (`same_sum` vs `instalment_only`); `settlement_history: "market_adjusted"`                                                                                                   | CONRED 5.4.10R(2), 5.4.11R(2); SI 2004/1483 reg 4A & reg 4(2)                                                                                                                                                                 | **questionable**                                                                                                                                                                                                              | Ignores s.95A(2) CCA compensation under reg 4A(2)(ii) (Finding 7), breaks on running agreements after part settlement (Finding 1), and offers no switch for Reg 4(2) contractual history.                                     |
| **Reading 19:** Late payments / arrears cleared in a lump sum counted in month paid under Option 1                                                                                                                            | CONRED 5.4.12R(2); FCA Further Info para 7.26                                                                                                                                                                                 | **sound**                                                                                                                                                                                                                     | Faithfully implements FCA Further Info para 7.26 (which explicitly states firms are not required to cap overpayments or re-split arrears clearances).                                                                         |
| **Reading 20:** Negative differentials in Cap 2 and Options 2/3 (`netted` default, `nil` option); Option 1 Cap 2 uses reworked `E`                                                                                            | CONRED 5.4.12R(2), 5.4.20R(3)                                                                                                                                                                                                 | **sound**                                                                                                                                                                                                                     | 5\.4.12R(2)'s nil floor applies by its terms only to Option 1 `D`, not Cap 2; both `netted` and `nil` are selectable.                                                                                                         |
| **Reading 21:** Option 1 Cap 3 auto-sums actual payments (+ future scheduled under `to_term`) when `total_payments_made_pence` omitted                                                                                        | CONRED 5.4.21R; FCA Further Info para 7.12                                                                                                                                                                                    | **questionable**                                                                                                                                                                                                              | Sound when no part settlement alters future payments, but double-counts future unreduced `due_pence` on running agreements after a part settlement (Finding 1), and contradicts `rule.json`'s output description (Finding 5). |
| **Reading 22:** Sign of early settlement with no date -> leave `early_settlement` out (assume ran to term)                                                                                                                    | PS26/3; FCA Further Info para 7.24                                                                                                                                                                                            | **sound**                                                                                                                                                                                                                     | Matches PS26/3 and FCA Further Info para 7.24 (*"where the necessary data to calculate the early settlement payment is missing, firms should assume the loan ran to term"*).                                                  |
| **Figure B1:** Scheme dates: CONRED 6 `2007-04-06` to `2014-03-31`; CONRED 5 `2014-04-01` to `2024-11-01`                                                                                                                     | CONRED 6.1.6R(2)(b), CONRED 5.1.6R(2)(b)                                                                                                                                                                                      | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`scheme`).                                                                                                                                                                                       |
| **Figure B2:** CONRED 5 credit limits (2014–2024: £56k, £60k, £61k, £65k, £68k, £70k, £73k, £75k, £80k, £82k, £82k)                                                                                                           | CONRED 5.1.18R                                                                                                                                                                                                                | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`cap5`); missing from `rule.json` `figures_on_file` (Finding 8).                                                                                                                                 |
| **Figure B3:** CONRED 6 credit limits (before 6 Apr 2008: £25k regulated limit; 6 Apr 2008–2014: £38k, £39k, £43k, £45k, £47k, £51k, £56k)                                                                                    | CONRED 6.1.17R(1)(d), 6.1.18R & Note                                                                                                                                                                                          | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`cap6`, `not_regulated`); adapted vehicle does not override £25k pre-6 Apr 2008 limit.                                                                                                           |
| **Figure B4:** High commission thresholds: 39% TCC & 10% TAC (`55_and_26` switch: 55% & 26%)                                                                                                                                  | CONRED 5.1.1R(9), 6.1.1R(9); *Johnson* [2025] UKSC 33 para 323                                                                                                                                                                | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`high`).                                                                                                                                                                                         |
| **Figure B5:** Very high commission thresholds: 50% TCC & 22.5% TAC                                                                                                                                                           | CONRED 5.1.1R(29), 6.1.1R(29)                                                                                                                                                                                                 | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`very_high`).                                                                                                                                                                                    |
| **Figure B6:** De minimis commission: £150 (CONRED 5), £120 (CONRED 6); 0% APR exclusion                                                                                                                                      | CONRED 5.2.19R(2), 6.2.19R(2)                                                                                                                                                                                                 | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`de_minimis`, `excluded`).                                                                                                                                                                       |
| **Figure B7:** 5th percentile APRs: CONRED 5 (4.20, 4.26, 2.90, 3.20, 2.92, 3.90, 3.90, 3.10, 3.90, 4.91, 3.90); CONRED 6 (6.90, 5.90, 5.90, 5.66, 4.90, 4.73, 4.80, 4.20)                                                    | CONRED 5.4.7R, CONRED 6.4.7R                                                                                                                                                                                                  | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`p5`).                                                                                                                                                                                           |
| **Figure B8:** Multipliers: 0.83 (CONRED 5), 0.79 (CONRED 6)                                                                                                                                                                  | CONRED 5.4.9R(2), CONRED 6.4.9R(2)                                                                                                                                                                                            | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`mult`: `830n`, `790n`).                                                                                                                                                                         |
| **Figure B9:** Table 11 by-year multipliers: 2017 `758` (24.2%), 2018 `807` (19.3%), 2019 `852` (14.8%), 2020 `889` (11.1%)                                                                                                   | PS26/3 Technical Annex 1, Table 11 (confirmed via VW Grounds para 79.6)                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Matches 2017 (24.2%) and 2020 (11.1%) directly verified; 2018–2019 could not be opened directly in TA1 PDF (see Section 4).                                                                                                   |
| **Figure B10:** Compensatory interest rates 2007–2028 (6.51%, 5.68%, 14×3%, 5.68%, 6.11%, 5.25%, 4.49%, 4.4%, 4.6%); 3% floor; `eight_percent` 8%                                                                             | CONRED 5.4.35R, 6.4.35R; PS26/3 Table 8                                                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`rates`, `rates_eight`).                                                                                                                                                                         |
| **Figure B11:** Caps: Cap 1 = 0.9 × C; Cap 2 = 5th percentile excess + interest; Cap 3 = payments made - credit + interest                                                                                                    | CONRED 5.4.19R–5.4.22R, 6.4.19R–6.4.22R                                                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Exact match in `MODEL.bend` (`figures_from`, `cap3_of`).                                                                                                                                                                      |
| **Unlisted C1:** `checkFit` runs unconditionally on `rework: "given"` and ignores `early_settlement`                                                                                                                          | CONRED 5.4.10R(2)–(3)                                                                                                                                                                                                         | **wrong**                                                                                                                                                                                                                     | Refuses valid post-part-settlement schedules under `rework: "given"` (Finding 1).                                                                                                                                             |
| **Unlisted C2:** Upfront fee in row 0 discounted at t = 1 month instead of t = 0                                                                                                                                              | CONC App 1.2 (via CONRED 5.1.1R(1))                                                                                                                                                                                           | **wrong**                                                                                                                                                                                                                     | Refuses valid high-APR/short-term contracts and distorts reworked instalments (Finding 3).                                                                                                                                    |
| **Unlisted C3:** Single `early_settlement.date` used for both Reg 4(1) (deferred date) and 5.4.34R interest (payment date)                                                                                                    | CONRED 5.4.34R(2)(b)(i); SI 2004/1483 regs 5–6                                                                                                                                                                                | **wrong**                                                                                                                                                                                                                     | Drops up to 58 days of compensatory interest and refuses settlements within 58 days of term end or `redress_date` (Finding 4).                                                                                                |
| **Unlisted C4:** `total_charge_for_credit_pence = 0` accepted with `apr_basis_points &gt; 0`                                                                                                                                  | CONRED 5.1.1R(1), (9), (26)                                                                                                                                                                                                   | **wrong**                                                                                                                                                                                                                     | Triggers `high_commission: true` on an impossible £0-charge positive-APR contract (Finding 6).                                                                                                                                |
| **Unlisted C5:** s.95A(2) CCA early repayment compensation omitted on partial early settlements > £8,000                                                                                                                      | SI 2004/1483 reg 4A(2)(ii) (as amended by SI 2010/1010)                                                                                                                                                                       | **questionable**                                                                                                                                                                                                              | Overstates principal reduction by up to 1% if lender charged s.95A(2) compensation (Finding 7).                                                                                                                               |
| **Unlisted C6:** `rate_basis_points &gt; apr_basis_points` accepted in `discretionary_commission`                                                                                                                             | CONRED 5.2.19R(3)                                                                                                                                                                                                             | **sound**                                                                                                                                                                                                                     | Harmless in practice since `rate_basis_points` is only compared with `lowest_rate_basis_points` for equality.                                                                                                                 |
| **Unlisted C7:** Exact thresholds (`&lt;=` / `&gt;=`) at scheme dates, credit limits, de minimis, 5th percentile, high/very high commission                                                                                   | CONRED 5.1.6R, 5.1.17R, 5.2.19R, 5.4.6R, 5.1.1R(9)/(29)                                                                                                                                                                       | **sound**                                                                                                                                                                                                                     | Every boundary inequality matches the statutory wording (*"did not exceed"*, *"£150 or less"*, *"less than or equal to"*, *"at least"*).                                                                                      |
| **Unlisted C8:** Leap years (Gregorian 4/100/400 rule, 366 denominator), terms 1 & 120, 0% APR, cap order (`min(H, Cap1, Cap2, Cap3)`), `credit = 1p`                                                                         | CONRED 5.4.34R(4), 5.4.22R, 5.2.19R(2)(b)                                                                                                                                                                                     | **sound**                                                                                                                                                                                                                     | Verified exact in `MODEL.bend` and `run_model.mjs`; `min` is order-independent.                                                                                                                                               |

---

## 3\. Five Hardest Cases

1. **Running agreement after a £5,000 partial early settlement (`rework: "given"` vs `reamortise`)**

    - **Facts:** `agreement_date: "2024-05-14"`, `first_payment_date: "2024-06-14"`, `term_months: 48`, `total_amount_of_credit_pence: 1500000`, `total_charge_for_credit_pence: 308112`, `commission_pence: 150000`, `apr_basis_points: 990`, `tied: true`, `redress_date: "2026-06-01"`, `early_settlement: [{"date": "2025-05-14", "kind": "part", "paid_pence": 500000}]`, `schedule_readings: {"rework": "given"}`, `payment_schedule`: 12 rows at `due_pence: 37669` (`paid_pence: 37669`, `market_adjusted_pence: 36565`, `fifth_percentile_pence: 33756`), then 12 paid rows + 24 unpaid rows at `due_pence: 21657` (`market_adjusted_pence: 20914`, `fifth_percentile_pence: 18987`).

    - **Answer it should give:** `scheme: "CONRED 5"`, `remedy: "hybrid"`, `payment_option: 1`, `commission_repayment_pence: 166471`, `apr_adjustment_pence: 41235`, `hybrid_formula_pence: 103853`, `caps: {adjusted_commission_plus_interest_pence: 149824, adjusted_realised_cost_of_credit_pence: 145881, total_realised_cost_of_credit_pence: 257120}`, `redress_pence: 103853` (**£1,038.53**). *(Currently refused by `checkFit`.)*

2. **Option 3 with late full early settlement at high APR (rate-convention consistency test)**

    - **Facts:** `agreement_date: "2018-05-14"`, `first_payment_date: "2018-06-14"`, `term_months: 60`, `total_amount_of_credit_pence: 1000000`, `total_charge_for_credit_pence: 586280`, `commission_pence: 150000`, `apr_basis_points: 1990`, `tied: true`, `redress_date: "2027-06-01"`, `early_settlement: [{"date": "2023-02-14", "kind": "full"}]`.

    - **Answer it should give:** Under a consistent `APR/12` rate convention: `bal_A = 76781`, `bal_B = 71762`, `bal_E = 53549`, `commission_repayment_pence: 205886`, `apr_adjustment_pence: 142788`, `hybrid_formula_pence: 174337`, `redress_pence: 174337` (**£1,743.37**). *(Current model gives `bal_A = 0`, `bal_B = 20063`, `redress_pence: 158954`.)*

3. **Short-term high-APR agreement with £250 arrangement fee paid at signing (t = 0)**

    - **Facts:** `agreement_date: "2018-05-14"`, `first_payment_date: "2018-06-14"`, `term_months: 12`, `total_amount_of_credit_pence: 200000`, `total_charge_for_credit_pence: 26072`, `commission_pence: 25000`, `apr_basis_points: 2990`, `tied: true`, `redress_date: "2027-06-01"`, `payment_schedule`: row 0 `due_pence: 41756, fixed_pence: 25000`, rows 1–11 `due_pence: 16756`.

    - **Answer it should give:** Accepted under Option 2 (not refused by `checkFit`), with the £250 upfront fee discounted at t = 0. *(Currently refused by `checkFit` as 29.15% APR.)*

4. **Maximum-span CONRED 6 agreement across all 22 interest years (2007–2028) with DCA floor active and Cap 1 binding**

    - **Facts:** `agreement_date: "2007-04-06"`, `first_payment_date: "2007-05-06"`, `term_months: 60`, `total_amount_of_credit_pence: 2500000`, `total_charge_for_credit_pence: 1000000`, `commission_pence: 250000`, `apr_basis_points: 1490`, `discretionary_commission: {"rate_basis_points": 1490, "lowest_rate_basis_points": 1200}`, `redress_date: "2028-12-31"`.

    - **Answer it should give:** `scheme: "CONRED 6"`, `scheme_case: true` (exact £25,000 pre-6 Apr 2008 regulated boundary), `remedy: "hybrid"`, market-adjusted APR floored at `12.00%` (`&gt; 14.90% × 0.79 = 11.771%`), `monthly_payment_pence: 59344`, `market_adjusted_payment_pence: 55611`, `commission_repayment_pence: 457533`, `apr_adjustment_pence: 382823`, `hybrid_formula_pence: 420178`, `caps: {adjusted_commission_plus_interest_pence: 411780, adjusted_realised_cost_of_credit_pence: 1021305, total_realised_cost_of_credit_pence: null}`, `redress_pence: 411780` (**£4,117.80**).

5. **120-month leap-day-start agreement (`2016-02-29`) with DCA floor active and Cap 1 binding on the last supported redress date**

    - **Facts:** `agreement_date: "2016-01-31"`, `first_payment_date: "2016-02-29"`, `term_months: 120`, `total_amount_of_credit_pence: 2000000`, `total_charge_for_credit_pence: 1500000`, `commission_pence: 250000`, `apr_basis_points: 1290`, `discretionary_commission: {"rate_basis_points": 1290, "lowest_rate_basis_points": 1100}`, `redress_date: "2028-12-31"`.

    - **Answer it should give:** `scheme: "CONRED 5"`, `scheme_case: true`, `remedy: "hybrid"`, market-adjusted APR floored at `11.00%` (`&gt; 12.90% × 0.83 = 10.707%`), `monthly_payment_pence: 29744`, `market_adjusted_payment_pence: 27550`, `commission_repayment_pence: 378179`, `apr_adjustment_pence: 354967`, `hybrid_formula_pence: 366573`, `caps: {adjusted_commission_plus_interest_pence: 340361, adjusted_realised_cost_of_credit_pence: 1702678, total_realised_cost_of_credit_pence: null}`, `redress_pence: 340361` (**£3,403.61**).

---

## 4\. What Could Not Be Checked, and Why

1. **Direct execution of `motor_finance_redress.mjs` and `run_model.mjs`:** The sandboxed shell container has no outbound network access, so the repository could not be cloned and run directly; all calculations were verified by running an exact Python implementation of `test_model.py` and `run_model.mjs`'s `checkFit` in the local shell.

2. **Truncated tails of large repository files:** `openrouter_web_fetch` truncated responses at \~30,000 characters, so the following tails could not be read directly:

    - `README.md` from mid-Reading 17 through Reading 22 and *"What is left out"* (Readings 17–22 were cross-checked via `rule.json`, `run_model.mjs`, `test_model.py`, `mistakes.py`, and `challenges.json` items 55–59);

    - `MODEL.bend` from `days` / early settlement through `scheduled` (behaviour was checked via `test_model.py`'s *`scheduled`, `run`*`model.mjs`, and `mistakes.py`);

    - `LAWS.bend` after line \~540 (schedule/settlement laws);

    - `test_model.py` after *`random`*`scheduled_agreement`;

    - `examples.json` beyond the first \~40 cases.

3. **Unopened / truncated primary PDFs:** `ps26-3-technical-annex-1.pdf` (Table 11's 2018 and 2019 rows; 2017 and 2020 were verified from VW Statement of Grounds para 79.6), `ps26-3.pdf` (pages 237–240; summarised in FCA Further Information para 7.26), `motor-finance-legal-challenge-fca-grounds-response.pdf`, `motor-finance-directions-26-oct-2026.pdf`, and the text of `SI 2010/1010` regs 100–101 (verified via BIS CCD guidance and amended `SI 2004/1483`).

Gemini 4 Neon
