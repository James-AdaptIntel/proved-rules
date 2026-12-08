## Findings

### 1. Omitting regulations 6 and 7 makes the model misstate how payments map to benefit weeks and gets Claim 4 (the £200 bonus) wrong
- **Severity**: error
- **Where**: `DESIGN.md` — "Proposed model", Claim 4, "Worked examples planned" (NHS £200 bonus, pay-rise arrears), Doubt (a)
- **Finding**: Skipping regulations 6 and 7 of the 1996 Regulations produces the wrong number of weeks lost both for one-off bonuses and for monthly pay. In particular, Claim 4's statement that a one-off £200 bonus causes a monthly-paid carer to lose the allowance for the whole month ("about £300 lost") is not what regulation 6(2)(b) and 6(3) produce for a bonus not paid in respect of a period.
- **Evidence**:
  - Under reg 7(b), for a claimant's own CA entitlement, earnings are treated as paid "on the first day of the benefit week in which the payment is due to be paid." (Reg 7(a) applies only to adult dependency increases.)
  - Under reg 6(2)(a), a payment *payable in respect of a period* is taken into account from that reg 7 date to "the day before the date on which earnings of the same kind (excluding earnings of the kind mentioned at regulation 9(1)(a) to (j)) and from the same source would, or would if the employment was continuing, next be treated as paid under that regulation." For a monthly-paid carer, consecutive reg 7 dates are either **4 benefit weeks (28 days) or 5 benefit weeks (35 days)** apart depending on calendar alignment — not a uniform 52/12 weeks. Each of those 4 or 5 benefit weeks gets the reg 8(1)(b)(i) weekly amount $12a/52$.
  - Under reg 6(2)(b), a payment *not* payable in respect of a period (such as a one-off bonus under reg 9(1)(a)) is taken into account over $\lfloor P / (Q + R) \rfloor$ weeks ("less any fraction of a whole number"), where $P$ is net earnings, $Q$ is the relevant earnings limit plus 1p, and $R$ is reg 10(2)/(3) disregards/deductions.
  - Concrete numbers for a **£200 one-off bonus** ($P \le £200$, $R = 0$):
    - At the 2026 limit (£204): $Q = £204.01$, so $\lfloor 200 / 204.01 \rfloor = \mathbf{0}$ **weeks**.
    - At the 2025 limit (£196): $Q = £196.01$, so $\lfloor 200 / 196.01 \rfloor = \mathbf{1}$ **week** (or 0 weeks if tax/NI reduces net $P$ below £196.01).
    - At the 2020/21 Covid limit (£128, `REVIEW_CH3` para 3.6.17 fn 75): $Q = £128.01$, so $\lfloor 200 / 128.01 \rfloor = \mathbf{1}$ **week**.
  - Further, under reg 6(3), because a bonus (reg 9(1)(a)) is excluded from "earnings of the same kind" in reg 6(2)(a) and comes from the same source, if its period overlaps the normal monthly salary's period, the two periods are **stacked end-to-end** ("equal to the aggregate length of those periods"), not summed into the same weeks. So under reg 6(2)(b) + 6(3), the £200 bonus costs 0 weeks (at £204) or 1 week (at £128, ~£67), not ~£300.
  - The review's "about £300 lost" (`REVIEW_CH3` para 3.5.18) arises only if the £200 bonus is treated as **payable in respect of the month** under reg 6(2)(a) + 8(1)(b)(i) (e.g. bundled into monthly pay): e.g. £850/month ($£196.15$/wk $\le £204$) + £200 = £1,050/month ($£242.31$/wk $> £204$), losing 4 or 5 benefit weeks (at 2025/26 rate £83.30/wk: £333.20 or £416.50; at Covid rates ~£67–£69/wk: ~£270–£350).
- **Suggested change**: Model reg 6(2)(a), 6(2)(b), 6(3), and 7(b) directly. Rewrite Claim 4 to (i) give the exact single-week non-monotonicity band ($L - w < e < A$) and the monthly-period band ($e < 4A$ or $5A$ depending on benefit-week alignment), and (ii) explicitly contrast how a one-off bonus behaves under reg 6(2)(b) + 6(3) versus when bundled into a monthly pay period under reg 6(2)(a) + 8(1)(b)(i).
- **Confidence**: high (on the text of regs 6 and 7; medium on whether DWP/tribunals treat a reg 6(2)(b) floor of 0 as "no weeks" vs a 1-week minimum, as no case law on $\lfloor P/(Q+R) \rfloor = 0$ is in the packet).

---

### 2. Regulation 8(1)(a) is misread: periods shorter than a week are NOT scaled up by 7/days
- **Severity**: error
- **Where**: `DESIGN.md` — "Proposed model" (reg 8(1) conversions), Claim 5
- **Finding**: The design applies `x7/days` to "any other period" besides week, month, three months, and year, which scales up payments for periods shorter than 7 days. Regulation 8(1)(a) expressly prescribes the opposite: if the period does not exceed a week, the weekly amount is the unscaled payment itself.
- **Evidence**: Reg 8(1)(a): "where the period in respect of which a payment is made— (a) **does not exceed a week**, the weekly amount shall be **the amount of that payment**; (b) **exceeds a week**, ... (iv) in any other case, by multiplying the amount of the payment by 7 and dividing the product by the number equal to the number of days in the period in respect of which it is made."
  - Concrete example: A carer paid £100 for a 3-day period (e.g. first/last partial week of a job, or a casual shift). Under reg 8(1)(a), weekly earnings = **£100** ($\le £204$, entitled). Under the design's `x7/days`, weekly earnings = $100 \times 7 / 3 = \mathbf{£233.33}$ ($> £204$, disentitled).
- **Suggested change**: Split the period conversion on `days <= 7` (weekly amount = `amount`) versus `days > 7` (monthly/quarterly/yearly/other `x7/days`). Update Claim 5 to state this sub-week behaviour explicitly.
- **Confidence**: high.

---

### 3. Regulation 8(3) is modelled as an unconstrained menu of fixed-block averages, omitting its statutory gateway, the mutual exclusivity of (a) and (b), and the absence-disregard rule
- **Severity**: error
- **Where**: `DESIGN.md` — "Proposed model" (averaging methods), Claims 6, 7, 8, 9, Doubts (b) and (c)
- **Finding**: The design allows any averaging method (`none`, `cycle of k`, `n weeks`, `a year`) to be applied to any history via fixed consecutive blocks from week 1. That misrepresents the legal structure of reg 8(3) in four ways: it omits the threshold precondition, ignores that (a) and (b) are mutually exclusive, ignores the absence-disregard rule in (a), and invents fixed-block slicing that is not in the regulation.
- **Evidence**:
  - **Gateway omitted**: Reg 8(3) applies only "[w]here the amount of the claimant's net earnings **fluctuates and has changed more than once**, or a claimant's **regular pattern of work is such that he does not work every week**." A single permanent pay rise (e.g. `[180, 180, 210, 210]`, changed once) or steady weekly pay does not trigger reg 8(3). Yet the design's Claim 6 ("one large week can lose five") would allow 5-week averaging on `[180, 180, 180, 180, 400]` where earnings changed only once.
  - **(a) and (b) are mutually exclusive**: Reg 8(3)(a) applies "**if there is a recognisable cycle of work**" (over one complete cycle); reg 8(3)(b) applies "**in any other case**" (over 5 weeks or such other period as enables average weekly earnings to be determined more accurately). A decision-maker cannot choose 5-week or 52-week averaging under (b) if there is a recognisable cycle, nor cycle averaging under (a) if there is none. Also, "a year" is not a distinct statutory category — it is simply $n = 52$ under (b) (or a 52-week cycle under (a)).
  - **Disregarded absences in (a)**: Reg 8(3)(a) specifies "(including, where the cycle involves periods in which the claimant does no work, those periods **but disregarding any other absences**)". Example: a 4-week cycle `[200, 200, 220, 0]` where week 4 is a planned cycle break has average $620 / 4 = £155 \le £204$; if week 4 is an unplanned absence (e.g. unpaid sick leave), it is disregarded and the average is $620 / 3 = £206.67 > £204$. A flat list of weekly numbers cannot distinguish the two.
  - **Fixed consecutive blocks are an artefact**: Reg 8(3) modifies the weekly amount for a decision period (prospectively from a past reference window per `CG/2780/2012`, `REVIEW_CH3` para 3.5.5, or retrospectively over a period per `KR v SSWP [2023]`, para 3.5.6). Cutting a history into fixed blocks `[1..k], [k+1..2k], ...` is not in the regulation, leaves trailing partial blocks undefined, and makes outcomes depend arbitrarily on which week is week 1.
- **Suggested change**: Add an explicit `reg8_3_eligible` predicate; enforce the `(a)` vs `(b)` split (remove `a year` as a separate constructor); tag zero-earnings weeks as `plannedCycleBreak` vs `otherAbsence`; and replace fixed consecutive blocks with explicit averaging window(s) (or, if fixed blocks are kept as a simplifying assumption for one theorem, label them explicitly as a *modelling idealisation*, not a rule of reg 8(3)).
- **Confidence**: high.

---

### 4. Claims 1, 2, 3, 7, and 9 are false of the regulations as stated, or legally misleading
- **Severity**: error
- **Where**: `DESIGN.md` — "Claims proposed for proof", Claims 1, 2, 3, 7, 9
- **Finding**: Several proposed claims are true of the simplified model only because the model omits statutory rules (the one-week lag at week 0, reg 8(2)(a) disregards, reg 6(2)(b) lump sums, reg 8(1)(b)(iv) odd periods, and mid-history up-rating).
- **Evidence**:
  - **Claim 1** ("at or under the limit in every week $\implies$ entitled in every week"):
    1. *Week-0 boundary*: Under 1976 Regs reg 8(1), entitlement in week 1 depends on earnings in week 0 (the benefit week prior to the claim, reg 2(1)(b)). If week 0 > £204, week 1 is lost even if weeks $1..N$ are all $\le £204$.
    2. *Overstatement*: Reg 8(1) only determines that the carer is "not treated as gainfully employed", not overall entitlement to CA (which requires 35 hours caring, etc.).
    3. *31-day calendar month*: A carer earning £28.80/day (£201.60 in every 7-day week $\le £204$) paid monthly earns $31 \times £28.80 = £892.80$ in a 31-day month; reg 8(1)(b)(i) converts this to $892.80 \times 12 / 52 = £206.03 > £204$.
  - **Claim 2** ("over the limit in every week $\implies$ entitled in no week"):
    1. *1976 Regs reg 8(2)(a)*: Earnings are **disregarded** for any week treated as a caring week under reg 4(2) (temporary break in caring / hospitalisation). If week $t-1$ is a reg 4(2) week, the carer is *not* treated as gainfully employed in week $t$ even if earnings in week $t-1$ exceeded £204.
    2. *Week-0 boundary*: If week 0 $\le £204$, week 1 is not lost even if weeks $1..N$ all exceed £204.
  - **Claim 3** ("the amount lost does not depend on the size of the excess"): True only for a single benefit week's already-determined weekly earnings under 1976 Regs reg 8(1). False across a history because (i) under reg 6(2)(b), a larger lump sum increases the number of weeks lost ($\lfloor P/(Q+R) \rfloor$); and (ii) under reg 8(3) averaging, a larger excess in one week can tip an entire averaging period over the limit, losing $k$ weeks instead of 0 or 1.
  - **Claim 7** (4-4-5 pay calendar): The arithmetic ($60w > 52L$, i.e. $w > £176.80$ when $L = £204$) is correct if each packet is treated as "a month" under reg 8(1)(b)(i). However, framing this as requiring reg 8(3) cycle averaging is misleading: if the pay periods are genuinely 28 days and 35 days, **reg 8(1)(b)(iv)** ($\times 7 / 28$ and $\times 7 / 35$) already yields $w \le L$ without invoking reg 8(3) at all. The error in `REVIEW_CH3` para 3.5.12 is misclassifying a 5-week packet as "a month" under 8(1)(b)(i).
  - **Claim 9** (order of weeks inside a block does not matter): Trivial in the model (commutativity of addition) and **false** of the regulations when (i) the earnings limit changes mid-block at annual up-rating (e.g. £196 $\to$ £204 on 6 April 2026), or (ii) reordering weeks changes whether the reg 8(3) gateway ("changed more than once") is met (e.g. `[180, 180, 220, 220]` fails the gateway; `[180, 220, 180, 220]` passes it).
- **Suggested change**: Qualify Claims 1–3 with their exact preconditions (week 0, "not treated as gainfully employed", absence of reg 4(2) breaks, single-week scope for Claim 3); reframe Claim 7 to show that *both* reg 8(1)(b)(iv) and reg 8(3)(a) rescue 4-4-5 pay against misclassification under 8(1)(b)(i); drop Claim 9 (it is trivial where true and false where interesting).
- **Confidence**: high.

---

### 5. Key statutory edge cases are omitted from the model (reg 8(2) double payments, multiple employers, time-varying limit, reg 9/6 special payments)
- **Severity**: gap
- **Where**: `DESIGN.md` — "Proposed model"
- **Finding**: Beyond regs 6(2) and 7, the design omits several provisions in the packet that directly alter weekly earnings or entitlement in real cases, including multi-year histories that the design itself plans as worked examples.
- **Evidence**:
  - **Two regular payments in one benefit week (reg 8(2))**: Where a regular payment from a source falls in the same benefit week as another payment of the same kind from the same source (e.g. early pay before a bank holiday), earnings taken into account in that week "shall not exceed the weekly amount determined under paragraph (1)(a) or (b) ... of the payment which under regulation 7 is treated as paid first."
  - **Two employers**: Regs 6(2)(a), 6(3), and 8(2) all apply only to earnings "from the same source". Earnings from two different employers are computed separately and **summed** in each benefit week; reg 8(2) capping and reg 6(3) stacking do not apply across sources.
  - **Time-varying earnings limit (1976 Regs reg 8(1))**: The limit changes at annual up-rating (e.g. £196 $\to$ £204 on 6 April 2026; £151 $\to$ £196 in April 2025; £128 in 2020/21). A single constant `L` cannot faithfully model multi-year histories such as the year-averaging tribunal case (`REVIEW_CH3` para 3.5.8) or the 48p/week case (`REVIEW_CH3` para 3.9.5) if they cross April.
  - **Disregarded caring-break weeks (1976 Regs reg 8(2)(a) + reg 4(2))**: Earnings in a week treated as a caring week under reg 4(2) (temporary break / hospitalisation) are disregarded.
  - **Special payments under reg 9 and reg 6(3)–(7)**:
    - *Holiday pay*: included under reg 9(1)(d) unless payable more than 4 weeks after termination/interruption of employment; priority 4th under reg 6(4)(d).
    - *Sick pay and statutory leave pay* (maternity, paternity, adoption, neonatal care): included as earnings under reg 9(1)(j).
    - *Pay in lieu of notice / remuneration*: reg 9(1)(b), (c); reg 6(5) (part of a day $\implies$ 1 week); reg 6(4)(b) priority.
    - *Termination compensation*: reg 9(1)(i), reg 9(2) (deductible remainder), reg 6(6) (non-part-time: shorter of $\lfloor \text{net} / \text{ERA 1996 s.227(1) max} \rfloor$ weeks or specified notice period), reg 6(7) + reg 8(4) (part-time: 1 week, full amount).
    - *Pay-rise arrears* (`REVIEW_CH3` paras 3.5.17–3.5.18): reg 7(b) attributes payment to the benefit week it is **due to be paid**, not when the work was performed, causing a spike unless spread under reg 6(2)(b) or averaged under reg 8(3).
  - **365/366-day year vs 52-week divisor**: Under reg 8(1)(b)(iii), a yearly payment is divided by 52 (364 days), and under 8(1)(b)(ii) a 3-month payment is multiplied by 4/52 (91 days), which disagrees slightly with a constant daily wage over a 365-day year or 92-day quarter (relevant to Claim 5).
- **Suggested change**: Add `limit : BenefitWeek -> Pence`, `disregarded : BenefitWeek -> Bool`, `source : SourceId`, and reg 8(2) capping to the core model. Explicitly list reg 9(1)(b)–(j) and reg 6(5)–(7) termination/holiday/leave payments as out of scope (alongside reg 10 net-earnings deductions) if you do not model them, rather than silently dropping them.
- **Confidence**: high.

---

### 6. The core data abstraction (a flat list of weekly net earnings) throws away the structure the law depends on; a small payment-event model is needed
- **Severity**: gap
- **Where**: `DESIGN.md` — "Proposed model" (Input), Doubt (d)
- **Finding**: Modelling the input as "a list of weekly net earnings figures" conflates pay weeks with benefit weeks and makes it impossible to express regulations 6, 7, 8(1)(a), 8(2), and 8(3)(a) faithfully.
- **Evidence**: Reg 6(2)(a) depends on the gap between consecutive reg 7 benefit-week start dates; reg 6(2)(b) and 6(3) depend on whether a payment is in respect of a period and whether it is of the same kind and source; reg 8(2) depends on source and payment order within a benefit week; reg 8(3)(a) depends on whether a £0 week is a planned cycle break or an unplanned absence; and 1976 Regs reg 8(1) introduces a one-week lag from `week 0`.
- **Suggested change**: Restructure around the **smallest faithful model** (still small enough for Bend 2):
  1. Time indexed by `BenefitWeek : Nat` (with `0` as the pre-claim week), a limit schedule `limit : BenefitWeek -> Pence`, and `disregarded : BenefitWeek -> Bool`.
  2. Input: a list of `Payment` records `{ amount : Pence, dueWeek : BenefitWeek, source : SourceId, kind : Normal | Bonus, period : NoPeriod | Days Nat | Month | ThreeMonths | Year, nextDueWeek : Option BenefitWeek }`, plus `absence : BenefitWeek -> Bool` for unplanned absences.
  3. **Layer 1 (Regs 6, 7, 8(1)–(2))**: Map each `Payment` to a range of `BenefitWeek`s and a weekly amount (exact rational, compared by cross-multiplication), applying reg 6(2)(a), 6(2)(b), 6(3), 8(1)(a)/(b), and 8(2), then summing across sources per benefit week.
  4. **Layer 2 (Reg 8(3))**: Guarded by `reg8_3_eligible`; if `hasCycle k`, choice is `{None, Cycle k}` (excluding `absence` weeks from the denominator); otherwise `{None, AverageOver windows}` with explicit window definitions.
  5. **Layer 3 (1976 Regs reg 8(1)–(2))**: For `t >= 1`, `notGainfullyEmployed t` holds iff `disregarded (t - 1)` or `assessedEarnings (t - 1) <= limit (t - 1)`.
- **Confidence**: high.

---

### 7. The framing ("exact width of discretion") and the set of claims will be attacked from three directions unless tightened
- **Severity**: improvement
- **Where**: `DESIGN.md` — "Purpose", "The constraint that shapes the model", "Claims proposed for proof"
- **Finding**: While separating fixed statutory rules from discretionary averaging is a strong idea, the current design overstates what the model proves about the *law* (as opposed to the model's own arithmetic) and omits the claims that would most help advisers or catch modelling errors.
- **Evidence**:
  - **What a welfare-rights lawyer will attack first**: Omitting regs 6–7 (especially reg 6(2)(b) & 6(3) on bonuses/arrears), omitting the reg 8(3) gateway and absence-disregard rule, and saying "entitled" instead of "not treated as gainfully employed".
  - **What a DWP policy official will attack first**: Treating reg 8(3) as an unconstrained choice over all $n$ via fixed blocks (ignoring the statutory criterion "more accurately" and `CG/4941/2003`'s rationality requirement, `REVIEW_CH3` para 3.5.7); blaming the statute in Claim 4 for the £200 bonus losing a month; and implying in Claim 7 that 4-4-5 pay cannot be handled under reg 8(1)(b)(iv). Also note a minor nuance on the 2020 guidance: `REVIEW_CH3` para 3.6.5 says staff reported "I've never had a case" or "once in a blue moon" (and para 3.7.1 says *irregular earners* had each week assessed separately), so labelling `none` as "the practice the review describes (no averaging)" is fair if you note "virtually no averaging / irregular-earner practice".
  - **What a formal-methods specialist will attack first**: (i) **Model-vs-law gap** — Lean/Bend 2 verifies proofs *about the formalisation*, so any unstated reading choice (no rounding, fixed blocks, omitted reg 6) makes "machine-checked" over-claimed; (ii) **trivial theorems** — Claims 1, 2, 6, 9 and the optional taper claim are elementary arithmetic facts (monotonicity of means, commutativity of addition, sign of $1 - t$) that will not catch bugs in the legal logic.
- **Suggested change**: State clearly that the model checks *a stated formalisation* of regs 6–8 (1996) and reg 8 (1976) with explicit scope boundaries, and add high-value **missing claims** that test real legal structure:
  1. **Monthly alignment disparity (reg 6(2)(a) + 7(b))**: Two carers with the same monthly salary $> 52L/12$ can lose 4 weeks vs 5 weeks in a calendar month depending on pay-date alignment with benefit weeks.
  2. **Bonus classification divergence (reg 6(2)(b) + 6(3) vs reg 6(2)(a))**: A one-off bonus $B \le L$ loses 0 weeks under reg 6(2)(b), whereas bundling it into a monthly payment under reg 6(2)(a) loses 4 or 5 weeks whenever $12(m + B) > 52L$.
  3. **Reg 8(2) double-payment shield vs two employers**: Two regular payments from one employer in the same benefit week do not cause a breach if the first's weekly amount is $\le L$, whereas two identical payments from *different* employers do sum and can breach.
  4. **Reg 8(3)(a) absence-disregard monotonicity**: Disregarding an unplanned £0 absence week inside a cycle never decreases (and strictly increases, for positive total earnings) the cycle average compared to treating it as a planned non-working week.
  5. **Up-rating lag**: A constant weekly wage $w$ with $L_{\text{old}} < w \le L_{\text{new}}$ remains disentitled in the week of up-rating and becomes not-gainfully-employed one benefit week later (1976 Regs reg 8(1)).
- **Confidence**: high.

---

### 8. "Exact comparison, no rounding" is an unverified reading choice that changes outcomes near the boundary
- **Severity**: improvement
- **Where**: `DESIGN.md` — "Proposed model", Doubt (e)
- **Finding**: Cross-multiplying to avoid division is clean mathematically, but if another provision of the 1996 Regulations (outside the packet) or DWP practice rounds fractions of a penny, exact comparison disagrees with rounded comparison right at the £204 boundary.
- **Evidence**: For $L = £204$ (20,400p), $52L/12 = £884.00$ exactly. For a monthly payment of $a = £884.01$ or $£884.02$:
  - Exact: $12 \times 88401 / 52 = 20400.2307...$p ($> 20400$p $\implies$ **over limit**); $12 \times 88402 / 52 = 20400.4615...$p ($> 20400$p $\implies$ **over limit**).
  - Rounded to nearest penny: both round to **£204.00** ($\le £204.00 \implies$ **within limit**).
  - None of the regulations in `REGULATIONS.txt` states a penny-rounding rule (only whole-week flooring in reg 6(2)(b), 6(6)(a), and 6(8)). However, regulations 1, 3, 4, and 5 of the 1996 Regulations are not in the packet.
- **Suggested change**: Check regulations 3–5 of the 1996 Regulations and the Decision Makers Guide for any fraction-of-a-penny rounding rule. If none applies, keep exact comparison and state that fact; if one exists, either model it or prove a small lemma pinpointing the exact 1p–2p monthly band where exact and rounded comparisons diverge.
- **Confidence**: medium (cannot verify regulations 3–5 of the 1996 Regulations from the packet).

---

## Answers to doubts a to e

- **a. Omitting regs 6 and 7 (especially 6(2)(b) on a one-off bonus)**: Your doubt is confirmed. Omitting regs 6 and 7 makes the design's treatment of both monthly pay (4 vs 5 benefit weeks under reg 6(2)(a) + 7(b)) and a one-off bonus (reg 6(2)(b) + 6(3)) wrong. As shown in Finding 1, a £200 one-off bonus not in respect of a period gives $\lfloor 200 / 204.01 \rfloor = 0$ weeks at the 2026 limit (1 week at the 2020/21 £128 limit), and stacks sequentially under reg 6(3) rather than tipping the whole month. **Confidence: high** (medium only on whether $\lfloor P/(Q+R) \rfloor = 0$ is applied literally as 0 weeks in practice).
- **b. Fixed consecutive blocks vs moving period / forward period**: Fixed consecutive blocks from week 1 are not in reg 8(3) and introduce arbitrary phase-alignment artefacts. Under case law summarised in `REVIEW_CH3` paras 3.5.5–3.5.8, DMs prospectively determine a standardised weekly figure from a past window and apply it forward (`CG/2780/2012`), or retrospectively average over a defined past period (`KR v SSWP [2023]`, FTT year-averaging case). Model averaging over explicit windows (or explicitly disclaim fixed blocks as an idealisation). **Confidence: high**.
- **c. Can a decision-maker lawfully average where it makes the claimant worse off?** **Yes, in principle.** Reg 8(3) contains no "most favourable to the claimant" rule; the statutory criterion in 8(3)(b) is to "enable the claimant's average weekly earnings to be determined more accurately", applied rationally (`CG/4941/2003`, `REVIEW_CH3` para 3.5.7). For example, if a claimant has a recognisable 4-week cycle `[180, 180, 180, 300]` (average £210 > £204), averaging over the cycle under 8(3)(a) lawfully loses all 4 weeks instead of 1. However, a DM cannot use reg 8(3) when its gateway ("fluctuates and has changed more than once", or regular non-working weeks) is not met, nor pick a period irrationally in order to worsen the outcome. **Confidence: high**.
- **d. Interaction of the one-week lag with reg 7's "benefit week"**: Both 1976 Regs reg 8(1) and 1996 Regs reg 6–7 operate in **benefit weeks** (7-day periods corresponding to the CA benefit week, reg 2(1)), so benefit weeks — not pay weeks or calendar months — are the right unit. Earnings attributed to benefit week $t-1$ under regs 6–7 govern gainful employment in benefit week $t$. The design's flat weekly list misses the week-0 boundary (reg 2(1)(b)) and the misalignment between pay periods and benefit weeks. **Confidence: high**.
- **e. "Exact comparison, no rounding"**: Nothing in the provisions included in `REGULATIONS.txt` rounds weekly amounts to the nearest penny (only whole-week flooring appears, in reg 6(2)(b), 6(6)(a), and 6(8)). However, regulations 3–5 of the 1996 Regulations are not in the packet, so I cannot confirm from the packet alone that no rounding rule exists elsewhere in the 1996 Regulations or the DMG. As Finding 8 shows, rounding to the nearest penny changes the outcome for monthly pay of £884.01–£884.02 at $L = £204$. **Confidence: medium** (due to missing regs 3–5).

---

## Things I could not check from the packet

1. **Regulations 1, 3, 4, and 5 of the 1996 Regulations** (including whether any general rounding rule for fractions of a penny exists, and how reg 3 interacts with reg 6/8).
2. **How reg 8(1) computes the weekly amount for a reg 6(2)(b) payment** (reg 8(1) is phrased in terms of "the period in respect of which a payment is made", whereas reg 6(2)(b) applies to payments *not* made in respect of a period) and **how tribunals treat $\lfloor P / (Q + R) \rfloor = 0$** when a one-off payment is smaller than $Q + R$.
3. **Full text of the cited tribunal decisions** (`CG/4941/2003`, `CG/2780/2012`, `KR v SSWP (CA) [2023]`, and the FTT year-averaging decision) and the **Decision Makers Guide** — I relied only on the summaries in `REVIEW_CH3`.
4. **The exact day on which a Carer's Allowance benefit week starts** (from general knowledge, unverified: Monday to Sunday for CA; the packet gives only the general definition of "benefit week" in reg 2(1)).
5. **The 2026/27 weekly rate of Carer's Allowance** (the packet gives £83.30 for 2025/26 at `REVIEW_CH5` para 5.2.1, and the £204 earnings limit from 6 April 2026 in the prompt, but not the 2026/27 CA payment rate).
6. **The unamended cross-reference in 1976 Regs reg 8(3)** (`REGULATIONS.txt` still prints a reference to the 1974 Computation of Earnings Regulations; from general knowledge, unverified: this is read as referring to the 1996 Regulations by virtue of revocation/replacement and Interpretation Act 1978 s.17(2)(a)).

---

## What is sound

- **Strict inequality for "exceeded"**: Reading 1976 Regs reg 8(1) ("have exceeded £204") strictly — so exactly £204.00 does not disentitle — is faithful to the text.
- **One-week lag**: Capturing that earnings in week $t-1$ govern gainful employment in week $t$ under 1976 Regs reg 8(1) is faithful (once week 0 is included).
- **Reg 8(1)(b) multipliers**: The fractions $\times 12/52$ (month), $\times 4/52$ (three months), $/ 52$ (year), and $\times 7 / \text{days}$ (any other period *exceeding a week*) match reg 8(1)(b)(i)–(iv), and cross-multiplying in whole pence is a sound way to avoid division rounding errors in exact arithmetic.
- **Core idea of parameterising discretion**: Representing reg 8(3) as an explicit input rather than claiming the regulation produces a single formula — and refraining from claiming the unpublished 2020 guidance was unlawful — is the right methodological stance, once constrained by the reg 8(3) gateway and the (a)/(b) structure.
- **Single-week cliff edge and non-monotonicity mathematics**: Within a single benefit week with fixed assessed weekly earnings, the cliff edge (Claim 3), the non-monotonicity of total income (first part of Claim 4), the 4-4-5 misclassification threshold $60w > 52L$ (arithmetic of Claim 7), and the optional linear-taper monotonicity condition ($t \le 100\%$) are mathematically accurate.
