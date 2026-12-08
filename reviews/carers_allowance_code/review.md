## Findings

### 1. Disregarded weeks (1976 reg 8(2)(a)) still feed into reg 8(3) averaging, contradicting the README's proved claim
- **Severity**: error
- **Where**: `MODEL.bend` lines 405–415 (`judge`, `treated_as_employed`); `LAWS.bend` lines 112–119 (`a_disregarded_week_never_counts`); `README.md` ("What is proved" — "The following week", row 2)
- **Finding**: `README.md` states as a proved fact that "Pay in a disregarded week never counts, however large." In `MODEL.bend`, however, `disregarded` is applied only in `judge` *after* `averaged`, so earnings in a disregarded week still enter the reg 8(3) gateway and average and can push other, non-disregarded weeks over the limit.
- **Evidence**:
  - `MODEL.bend` line 415: `judge(limits, averaged(facts, steps, absent, earnings(pays, List.length(&2, Nat, limits))), disregarded)`.
  - `LAWS.bend` line 119 proves `a_disregarded_week_never_counts` only for the helper `M.judge`, not for `M.treated_as_employed`.
  - Concrete numbers (`limit_pence: 20400`, `weeks: 5`): weekly pay `[£400, £180, £190, £180, £180]`, `disregarded_weeks: [0]` (e.g. a 1976 reg 4(2) hospitalisation break in week 0), and 5-week averaging (`from_week: 0, weeks: 5, apply_from_week: 0, apply_weeks: 5`). `before = [40000, 18000, 19000, 18000, 18000]` has 3 changes (gateway passes), so `averaged` sets every week to `£226.00`. `judge` then returns `[False, True, True, True, True]` — **4 weeks lost** (weeks 2–5) solely because of week 0's disregarded £400. Without week 0's earnings, 0 weeks are lost.
  - Under 1976 reg 8(2)(a), earnings for a reg 4(2) week "shall be disregarded for the purposes of paragraph (1) above". Whether they should be zeroed/excluded before 1996 reg 8(3) averaging is at minimum a legal point that cannot be silently resolved the opposite way while claiming they "never count".
- **Suggested change**: Either zero/exclude `disregarded` weeks before `averaged` (and prove `a_disregarded_week_never_counts` on `M.treated_as_employed`), or disclose in `README.md` that `disregarded` applies only after averaging and narrow the README row to "Without averaging, pay in a disregarded week never counts."
- **Confidence**: high.

---

### 2. Averaging windows past the end of the horizon are silently truncated, allowing partial cycles and falsely reporting `averaging_used: true`
- **Severity**: error
- **Where**: `MODEL.bend` lines 314–321 (`permitted_step`), 337–344 (`window`), 368–374 (`use`); `run_model.mjs` lines 112–128; `README.md` ("What is proved" — "Averaging", row 2)
- **Finding**: `permitted_step` checks only `weeks == cycle` and never checks that `first + weeks <= length(amounts)`. Because `window` silently stops at `Nil`, a reg 8(3)(a) "cycle" step starting near the end of the history averages a **partial cycle** (contradicting the README's claim that "only one complete cycle may be used"), and an out-of-range, all-absent, or `apply_weeks: 0` step changes nothing while `run_model.mjs` still returns `averaging_used: true`.
- **Evidence**:
  - `MODEL.bend` line 319: `Bool.and(Nat.is_le(1n, cycle), Nat.is_eq(weeks, cycle))`.
  - Concrete example 1 (partial cycle): `weeks: 4`, `limit_pence: 20400`, `pays: [£250, £150, £250, £150]` (weeks 0–3), `facts: { cycle_weeks: 4 }`, `averaging: [{ rule: 'cycle', from_week: 3, weeks: 4, apply_from_week: 0, apply_weeks: 4 }]`. `permitted_step(4, ...)` returns `True`; `window` returns `[£150]` (1 week of a 4-week cycle); `averaged` sets all 4 weeks to £150 -> **0 weeks lost**, `averaging_used: true`.
  - Concrete example 2 (no-op reported as used): same history with `from_week: 4, weeks: 4` (or `absent_weeks: [0, 1, 2, 3]`, or `apply_weeks: 0`). `window` returns `Nil` (or `overwrite` changes nothing), so `after == before`, yet `run_model.mjs` line 127 (`steps.length > 0 && model['permitted'](...)`) returns `averaging_used: true`.
- **Suggested change**: Pass `length(amounts)` into `permitted_step` and require `first + weeks <= total_weeks` (and non-empty `window` / `apply_weeks >= 1`), and enforce the same bounds in `run_model.mjs`. Add a general law in `LAWS.bend` proving that out-of-bounds cycle steps are rejected.
- **Confidence**: high.

---

### 3. `run_model.mjs` defaults `spread_limit_pence` to the initial `limit_pence`, ignoring `limit_changes`
- **Severity**: error
- **Where**: `run_model.mjs` lines 50–54, 98–105
- **Finding**: When `limit_changes` is used (e.g. an April up-rating) and a payment has `period: "none"` without an explicit `spread_limit_pence`, `run_model.mjs` spreads it using the initial `limit_pence` rather than the earnings limit in force in the week the payment is treated as paid.
- **Evidence**:
  - `run_model.mjs` line 98: `const limit = whole(input.limit_pence, 'limit_pence');`
  - Line 105: `const pays = input.pays.map(p => payment(p, limit))...` (does not consult `limits`).
  - Concrete example: `limit_pence: 19600` (2025/26), `limit_changes: [{ from_week: 2, limit_pence: 20400 }]` (2026/27 from assessed week 2), `weeks: 10`, and a £600.00 one-off bonus due in week 5 (`due: 5, period: 'none', kind: 'one_off'`).
    - Under reg 6(2)(b) using week 5's limit (£204.00): `floor(60000 / 20401) = 2` weeks at £300.00/wk -> **2 weeks lost** (weeks 6 and 7).
    - In `run_model.mjs` (using initial limit £196.00): `floor(60000 / 19601) = 3` weeks at £200.00/wk -> compared against £204.00 in weeks 6–8 -> **0 weeks lost**.
- **Suggested change**: Default `spread_limit_pence` to the limit applicable to `p.due` (consistent with the chosen up-rating reading), or require `spread_limit_pence` explicitly whenever both `limit_changes` and `period: "none"` are present.
- **Confidence**: high.

---

### 4. Several "What is proved" rows in `README.md` overstate what `LAWS.bend` proves (helper-only laws, trivial unfoldings, and single fixed examples presented as general)
- **Severity**: error
- **Where**: `README.md` ("What is proved" tables); `LAWS.bend` lines 103–135, 290–397
- **Finding**: `README.md` states that `"Proved" means checked by machine for every amount, limit and date the statement allows ... The few statements about one particular pay history say so.` Several table rows without that qualifier are actually proved only for a single fixed example or for an internal helper function that does not capture the whole rule.
- **Evidence**:
  - **"A week is judged on the week before it and nothing later"** (`LAWS.bend` lines 103–110, `the_week_before_decides`): only unfolds one step of `M.judge`. It is **false** of `M.treated_as_employed` whenever averaging is used (a later week can change an earlier week's average or unlock the `gateway`), and under reg 6(2)(a) a payment's span depends on the next due date.
  - **"Pay in a disregarded week never counts, however large"** (`LAWS.bend` lines 113–119): proved only on `M.judge`; false of `M.treated_as_employed` (Finding 1).
  - **"When the limit rises, a wage between the old and new figures is over against one and not the other"** (`LAWS.bend` lines 124–134): two separate single-week `M.over` lemmas that do not touch `limits`, `judge`, or the one-week lag at up-rating.
  - **"Unless pay has changed more than once, or the pattern is not working every week, nothing can be averaged. One lasting pay rise is not enough."** (`LAWS.bend` lines 326–339): `without_the_gateway_nothing_is_averaged` takes `M.gateway(facts, amounts) == False` as a hypothesis without characterising `gateway`; `one_change_does_not_open_averaging` is a single fixed 4-week list (`[180, 180, 210, 210]`), not a general theorem.
  - **"With a recognisable cycle, only one complete cycle may be used."** (`LAWS.bend` lines 358–362, `part_of_a_cycle_is_not_allowed`): proves only `permitted_step(4n, Step{True, first, 2n, ...}) == False` (fixed `4` and `2`), not general `weeks != cycle` (and fails for truncated cycles, Finding 2).
  - **"In a cycle, an absence outside the pattern is left out of the average; otherwise it stays in."** (`LAWS.bend` lines 365–373): proved only for a fixed 2-week list `[worked, away]` with `[False, True]` on `M.window`.
  - **"Over by any amount, the whole week's allowance goes" / pay-rise cliff laws** (`LAWS.bend` lines 68–97): proved on `M.week_income` (a standalone single-week helper never called by `treated_as_employed` or `run_model.mjs`). `the_allowance_goes_for_each_week` (lines 440–442) tests only one fixed 3-week list `[True, False, True]`.
  - **Helper-only reg 8(2) / reg 6(3) / absence-monotonicity laws**: `a_second_regular_payment_adds_nothing`, `two_employers_add_up`, `arrears_are_added_to_the_regular_pay` test only 2-entry cells in `M.week_amount`; `a_one_off_waits_for_the_salary_weeks_to_end` tests only `M.Pay.first_week`; `leaving_a_week_out_never_lowers_the_average` tests only `M.divide` (and includes degenerate `fewer = 0`, where `den = 0`).
- **Suggested change**: Either strengthen the laws in `LAWS.bend` to be general and end-to-end (on `treated_as_employed` / `earnings` / `averaged`, with general `weeks != cycle`, general single-step-change gateway failure, and general list-level absence filtering), or mark each helper-only / fixed-example row explicitly in `README.md`.
- **Confidence**: high.

---

### 5. Omitting reg 10(3) care-charge deductions (and `R` in reg 6(2)(b)) is a major gap for real carers and is under-signposted
- **Severity**: gap
- **Where**: `MODEL.bend` lines 28, 65–79; `README.md` ("The rule in four steps", "Readings taken", "What is left out"); 1996 regs 6(2)(b), 10(3), 10(4)(b)
- **Finding**: `README.md` tells users "Money is net earnings" and puts reg 10 under "What is left out", while setting `R = 0` in reg 6(2)(b). For Carer's Allowance specifically, reg 10(3)(b) allows deducting replacement care charges up to **50% of net earnings** (and reg 10(4)(b) deducts half of pension contributions), and `R` directly reduces the number of weeks a one-off payment counts for under reg 6(2)(b).
- **Evidence**:
  - 1996 reg 10(3)(b): "In the case of entitlement to carer's allowance ... there shall be disregarded or deducted as appropriate from a claimant's net earnings— ... (b) any care charges to which Schedule 3 applies up to a maximum deduction ... of 50% of his net earnings less those sums, if any, specified in Schedule 1 which are disregarded."
  - 1996 reg 6(2)(b): `P / (Q + R)` where `R` is the total of reg 10(2)/(3) disregards/deductions.
  - Concrete example: a carer with £300/wk net pay from their payslip who pays £100/wk for replacement care has countable earnings of **£200/wk** ($\le £204$, not over). Entering payslip net pay (£300) into the model wrongly reports them over the limit. Similarly, on a £500 one-off bonus with `R = £100` care charges, `floor(500 / (204.01 + 100)) = 1` week instead of `floor(500 / 204.01) = 2` weeks.
- **Suggested change**: In `README.md`, make prominent right at the top ("Money is net earnings") that for CA this means *after* tax, NI, half of pension contributions (reg 10(4)(b)), and allowable replacement care charges up to 50% (reg 10(3)(b)), and note that `spread_limit_pence` must be increased by `R` if reg 10(3) deductions apply to a one-off payment.
- **Confidence**: high.

---

### 6. `README.md` cites a 2026 DWP reassessment statement ("April 2015 to September 2025"), £86.45, and DMG paragraphs not verifiable from the packet
- **Severity**: gap
- **Where**: `README.md` ("What writing it down brought out", "Readings taken", "Worked examples")
- **Finding**: `README.md` states that DWP said its averaging guidance "in place from April 2015 to September 2025 'did not accurately reflect the statutory position'" and uses £86.45 as the 2026/27 CA weekly rate, plus eight DMG paragraph citations (15013, 15429, 15431, 15452, 15453, 15456, 15757, 15758). None of these is in the packet (`REVIEW_CH3` discusses only the **2020** operational guidance and `REVIEW_CH5` gives the 2025/26 rate of £83.30).
- **Evidence**:
  - `REVIEW_CH3` paras 3.6.4–3.6.6 refer only to the 2020 operational guidance and state (as of Nov 2025) "It is not clear whether DWP expects the issues it has identified with the 2020 guidance to have any impact on carers who accrued overpayments under its use."
  - `README.md` cites a September 2026 GOV.UK management-information page and a 2022 copy of DMG ch. 15, neither included in the packet.
  - Note also: citing a **2022** copy of DMG ch. 15 after DWP replaced its averaging guidance in late 2025/2026 risks citing superseded guidance.
- **Suggested change**: Verify the 2026 reassessment quote, the £86.45 2026/27 rate, and whether DMG ch. 15 was amended after 2022 before publication, and include the authoritative source dates/excerpts in the repository notes.
- **Confidence**: high (that these are absent from the packet).

---

### 7. Undisclosed assumptions and edge-case quirks in `MODEL.bend` and `run_model.mjs`
- **Severity**: gap
- **Where**: `MODEL.bend` lines 132–153 (`after_one`, `after_regular`), 224–235 (`capped`), 298–311 (`changes`, `gateway`), 381–386 (`apply_steps`); `run_model.mjs` lines 67, 105
- **Finding**: Several behaviours that change answers are not disclosed in `README.md`.
- **Evidence**:
  1. **Final payment when employment ends (reg 6(2)(a))**: `run_model.mjs` line 67 requires `next >= due + 1`, but `README.md` does not tell users that when a job ends, reg 6(2)(a) requires entering the *hypothetical* next due week ("or would if the employment was continuing"). Entering `due + 1` for a final monthly salary undercounts it as 1 week instead of 4 or 5.
  2. **Two regular payments from one source in the same `due` week**: `run_model.mjs` forbids `next == due` (so the user must set `next` to a later week, as in `examples.json`), and `capped` keeps whichever payment appears *first* in the input array even though under reg 7(b) both are treated as paid on the same day.
  3. **Two `OneOff` payments from the same source in one salary month**: `after_one` only checks `Regular`, so both one-offs are moved to the same week (`due + weeks`) and summed together.
  4. **Reg 8(3) gateway edge effects**: A £0 week before employment starts counts as a change (`[£0, £200, £210]` has 2 changes and opens averaging after a single pay rise), and a future change at the end of the horizon unlocks averaging for earlier weeks. Conversely, a single overtime week in the middle (`[£200, £220, £200]`) has 2 changes (opens averaging), while the same overtime week at the end (`[£200, £200, £220]`) has 1 change (does not).
  5. **Overlapping `averaging` steps**: Later steps in `averaging[]` silently overwrite earlier steps' `apply` ranges.
  6. **Rounding per-calculation vs at the end (reg 5)**: `README.md` discloses rounding only at the end (per DMG 15013), but note that for two employers each paying £442.03/month (`£102.0069`/wk), rounding each reg 8(1) calculation under reg 5 ("any calculation") gives `£102.00 + £102.00 = £204.00` (not over), whereas rounding only at the end gives `£204.0138` -> **over** (4 or 5 weeks lost).
- **Suggested change**: Document items 1–5 in `README.md` (and note item 6 under "Rounding").
- **Confidence**: high.

---

### 8. Unreduced rational denominators in `Amount.add` risk silent 53-bit JavaScript `Number` overflow
- **Severity**: gap
- **Where**: `MODEL.bend` lines 240–261 (`add_by`, `Amount.add`, `total`), 346–353 (`divide`, `mean`); `run_model.mjs` line 130
- **Finding**: `Amount.add` never reduces fractions by GCD (it only checks whether one denominator divides the other), and `run_model.mjs` line 130 uses `Math.floor(a.num / a.den)`, indicating that Bend 2 compiles `Nat` to IEEE-754 JS `Number` (safe up to $2^{53} - 1 \approx 9 \times 10^{15}$), not `BigInt`. Summing or averaging several payments with coprime `days` denominators can silently overflow `Number.MAX_SAFE_INTEGER` and return wrong answers.
- **Evidence**:
  - `MODEL.bend` line 247: `Amount{Nat.add(Nat.mul(a, d), Nat.mul(c, b)), Nat.mul(b, d)}`.
  - Concrete example: averaging 9 weeks with coprime `days` periods `11, 13, 15, 17, 19, 23, 29, 31` plus a monthly `52` gives `den = 744,447,493,640` and `num ~ 1.5 × 10^{16} > 2^{53} - 1`. (Even 6 coprime denominators plus `52` and `over`'s multiplication by `1 + limit` reaches `~5 × 10^{15}`.)
  - Also, `Amount.add` has no general proof in `PROOF.bend` (only spot-checked on 13 denominators in `test_carers_allowance_earnings_model.py`).
- **Suggested change**: Confirm how Bend 2 compiles `Nat` in `carers_allowance_earnings.mjs` (not in packet). If it uses JS `Number`, either guard `assess` against unsafe integers (`Number.isSafeInteger`) or reduce fractions / use `BigInt` in JS.
- **Confidence**: medium (depends on how Bend 2 2.0.40 compiles `Nat` to JS; `Math.floor(a.num / a.den)` is strong evidence for `Number`, since `Math.floor` throws on `BigInt`).

---

### 9. Methodology and framing: what each audience will attack, and the biggest unguarded failure mode
- **Severity**: improvement
- **Where**: Whole work (`MODEL.bend`, `LAWS.bend`, `README.md`, `run_model.mjs`, `mutation_check.py`)
- **Finding**: Parameterising reg 8(3) discretion as an input is the right core design, but the set of choices `MODEL.bend` allows is both wider and narrower than reg 8(3), and the proofs/examples/mutants leave a blind spot at the boundary between `MODEL.bend` and `run_model.mjs`.
- **Evidence**:
  - **Choices allowed vs reg 8(3)**: *Too wide*: under 8(3)(b), allows arbitrary multi-step windows without enforcing "more accurately" or `CG/4941/2003` rationality (and under 8(3)(a), allows truncated cycles, Finding 2). *Too narrow*: a single static `Facts{not_every_week, cycle}` cannot model a carer whose job/pattern changes mid-year, and cannot model DMG 15456 (excluding an unusually high week) or averaging total pay over pay-period length.
  - **What each reviewer attacks first**:
    - *Welfare-rights lawyer*: omitting reg 10(3) 50% care-charge deductions and `R` (Finding 5), disregarded weeks feeding into averages (Finding 1), and omitting reg 9(1)(b)–(j) (holiday/sick/termination pay).
    - *DWP policy official*: presenting all five choices in the 10-week example ("five choices open under (b)") as equally open without the statutory "more accurately" / rationality constraint (`REVIEW_CH3` para 3.5.7), and relying on a 2022 copy of DMG ch. 15.
    - *Formal-methods specialist*: helper-only and fixed-example laws presented as general proofs (Finding 4), `run_model.mjs` sitting outside the verified boundary (Finding 3), and unproved/unreduced `Amount.add` (Finding 8).
  - **Most likely undetected failure mode**: a bug in `run_model.mjs` (which `bend PROOF.bend` and `mutation_check.py` do not check) or a specification assumption shared across `MODEL.bend`, `LAWS.bend`, and `examples.json` (like Findings 1 and 2). Also note `mutation_check.py` has no mutants targeting `calendar`, `place`, `apply_steps`, or `window` truncation.
- **Suggested change**: Add a note in `README.md` distinguishing statutory discretion ("more accurately", applied rationally) from the wider set of inputs `Step` accepts; add unit tests for `run_model.mjs` edge cases (`limit_changes` + `NoPeriod`, out-of-bounds `averaging`, `disregarded` + `averaging`); add end-to-end laws and `calendar`/`window` mutants.
- **Confidence**: high.

---

### 10. Fitness for a public calculator: required safeguards, unrepresentable inputs, and unsafe outputs
- **Severity**: gap
- **Where**: `run_model.mjs` (`assess`), `README.md` ("Use it")
- **Finding**: Wrapping `assess` directly in a web form for carers would risk misleading people in DWP debt unless the UI blocks unsupported cases, translates calendar dates, and refuses to display a single "amount owed" figure.
- **Evidence**:
  - **Real-carer inputs the model cannot take**: (1) gross pay, tax, NI, 50% pension deductions (reg 10(4)(b)), and **replacement care charges up to 50% of net earnings** (reg 10(3)(b)) / Schedule 1 disregards (`R`); (2) **calendar paydays and benefit weeks** (Monday–Sunday) and employment end dates (hypothetical `next`); (3) **self-employment** (regs 11–13) or mixed employed + self-employed work; (4) **holiday pay, sick/parental leave pay, pay in lieu of notice, termination compensation, and work expenses** (regs 9(1)(b)–(j), 9(3), 6(4)–(8)); (5) **mid-year job or work-pattern changes** (switching between cycle and irregular work); (6) a one-off payment starting before an overlapping regular payment (`run_model.mjs` throws `RangeError`).
  - **Outputs unsafe to show**: (1) a single `allowance_lost_pence` presented as "what you owe DWP" or "your overpayment" (ignores recoverability, 35-hour caring condition, overlapping benefits, and DWP's averaging choice); (2) `averaging_used: true` when no week actually changed (Finding 2); (3) any result combining `disregarded_weeks` + `averaging` (Finding 1) or `limit_changes` + `period: "none"` (Finding 3) until fixed.
  - **What a public page must do / refuse to do**: Gate up-front and refuse (with signposting) self-employment, care-charge deductions (until modelled), and termination/holiday/sick pay; take calendar dates rather than 0-indexed benefit weeks; show a *range* of outcomes (unaveraged vs reasonable averaging options) rather than a single verdict; clearly state it checks only the earnings condition and is not a debt calculation; and signpost independent welfare-rights advice and the 1-month Mandatory Reconsideration / appeal window (`REVIEW_CH3` para 3.5.14).
- **Suggested change**: Add a short "Before building a calculator on this" checklist to `README.md` covering these inputs, refusals, and output warnings.
- **Confidence**: high.

---

### 11. Minor working-note rounding slip in `examples.json`
- **Severity**: improvement
- **Where**: `examples.json` — "The same, averaged over each cycle" and "The same, first cycle's average carried to the second" (4-4-5, £190/wk)
- **Finding**: The `working` strings state the cycle average as `£192.25`, whereas under reg 5 (dropping fractions of a penny) the exact figure `(8 × 760×12/52 + 5 × 950×12/52) / 13 = £192.2485...` floors to `£192.24`.
- **Evidence**: `129960 / 676 = 192.24852...`. Does not affect `caught_weeks` (`[]` / `[9..13]`) because it is well below £204.
- **Suggested change**: Change `£192.25` to `£192.24` (or `£192.248...`) in those two `working` notes for consistency with reg 5.
- **Confidence**: high.

---

## Follow-through on the eight earlier findings

1. **Omitting regs 6 and 7 (monthly 4/5 weeks, £200 bonus under 6(2)(b) + 6(3))**: **Resolved** (`MODEL.bend` lines 65–87, 127–164; `LAWS.bend` lines 203–284; `README.md` "What writing it down brought out" #2–3).
2. **Reg 8(1)(a) misread (sub-week periods scaled up)**: **Resolved** (`MODEL.bend` lines 92–104; `LAWS.bend` lines 140–145; `examples.json` "Three days' pay of £100 is not scaled up").
3. **Reg 8(3) unconstrained fixed-block menu**: **Partly resolved**. Gateway (`298–311`), (a)/(b) split (`314–321`), absence-disregard (`337–344`), and explicit windows (`Step`, `290–291`) are built, but `permitted_step` allows truncated partial cycles at the end of the horizon (Finding 2) and several reg 8(3) laws are fixed examples (Finding 4).
4. **Claims 1, 2, 3, 7, 9 false or misleading**: **Mostly resolved**. Claims 1, 2, 9 were removed/reframed; week 0, reg 8(2)(a) disregards, 31-day months, and 4-4-5 under reg 8(1)(b)(iv) vs 8(1)(b)(i) were added; "entitled" was replaced with "treated as gainfully employed". However, the new disregarded-week claim is false when averaging is used (Finding 1).
5. **Omitted statutory edge cases**: **Partly resolved**. Reg 8(2), multiple employers, `limit_changes`, and `disregarded` are modelled, and reg 9(1)(b)–(j) / reg 6(4)–(8) are listed as left out. However, `limit_changes` is not wired into `NoPeriod`'s default `spread_limit_pence` (Finding 3) and `disregarded` is not excluded before averaging (Finding 1).
6. **Core data abstraction (flat weekly list -> payment-event model)**: **Resolved** (`MODEL.bend` `Pay`, `Period`, `Sort`, `calendar`, `earnings`, `averaged`, `judge`).
7. **Framing and missing high-value claims**: **Partly resolved**. Framing is much tighter, and four of the five suggested claims were added, but several are proved only on helper functions or fixed examples, and the up-rating lag claim was reduced to a single-week `over` check (Finding 4).
8. **Exact comparison vs rounding (check regs 3–5)**: **Resolved**. Reg 5 of the 1996 Regulations was checked and implemented (`MODEL.bend` lines 53–58; `README.md` "Readings taken: Rounding"; boundary cases in `examples.json`).

---

## Things I could not check

1. **`PROOF.bend` and `NAT.bend`** (not in packet; proofs were taken as checked per instructions).
2. **`carers_allowance_earnings.mjs` and Bend 2.0.40 JS codegen** (not in packet), so I could not verify directly whether `Nat` compiles to JS `Number` (inferred from `Math.floor(a.num / a.den)` in `run_model.mjs`) or how `whole`'s recursion is compiled for large `pence`.
3. **DMG Chapter 15** (paragraphs 15013, 15429, 15431, 15452, 15453, 15456, 15757, 15758) and whether the 2022 copy cited in `README.md` remains current after 2025/26 guidance revisions.
4. **The 2026/27 Carer's Allowance weekly rate (£86.45)** and **the 2026 DWP reassessment statement ("April 2015 to September 2025")** — neither is in the packet.
5. **Schedules 1–3 and regulations 11–13 of the 1996 Regulations** (self-employment, disregards, care charges), and **full text of tribunal decisions** (`CG/4941/2003`, `CG/2780/2012`, `KR v SSWP [2023]`).

---

## What is sound

- **Regulation quotations in `README.md`**: Every direct quotation from 1996 regs 5, 6(2)(a)–(b), 6(3), 7(b), 8(1)(a), 8(2), 8(3), 9(1)(a) and 1976 reg 8(1), 8(2)(a) matches `REGULATIONS.txt` accurately.
- **Core reg 5 + reg 8(1) arithmetic**: `over` (exact cross-multiplied floor comparison), `days_amount` (`days <= 7` unscaled; `days > 7` × 7 / `days`), and `weekly` (`Month` × 12/52, `ThreeMonths` × 4/52, `Year` / 52) faithfully implement 1996 regs 5 and 8(1)(a)–(b).
- **Reg 6(2)(b) whole-week division**: `whole(pence, limit, limit)` accurately computes `floor(pence / (limit + 1))` for all `pence, limit >= 0`, matching `spread_weeks_are_not_more_than_the_money` and `spread_weeks_are_not_one_fewer`.
- **Worked examples recomputed**: All 5 README table cases, all inline README calculations (including £204.01–£290.44, £176.81, £884.04/£884.05, £892.80, and the `684/676` / £201.63 4-4-5 threshold), and all 15 sampled `examples.json` cases (covering reg 8(1)(a)–(b), reg 5 boundaries, reg 6(2)(a)–(b), reg 6(3), reg 8(2), two employers, arrears, up-rating readings, disregarded week without averaging, and reg 8(3)(a)–(b) averaging) match the regulation wording (aside from the minor `working` note rounding in Finding 11 and the disclosed use of the 2026/27 rate on older-limit cases). All 61 cases are present in `examples.json`.
- **Review citations**: Every paragraph citation to `REVIEW_CH3` and `REVIEW_CH5` (3.3.4, 3.5.5–3.5.8, 3.5.12, 3.5.17–3.5.18, 3.6.17, 3.7.1, 3.9.5) is accurate and fairly stated.
