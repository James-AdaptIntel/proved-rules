### Further findings

#### 18. `mutation_check.py` attaches comments to the preceding block and scans them as dependencies, so an unrelated proof failure can count as "refused on its own"
- **Severity:** error
- **Where:** `mutation_check.py` lines 125–138, 164–166, 249
- **Finding:** `blocks()` splits only at non-indented non-comment lines, which glues every comment before block `B` onto the end of block `A` (the opposite of its docstring); `traced()` then scans that trailing comment with a regex and treats any mentioned proof name as a dependency of `A`, causing `alone()` to retain unrelated proofs and `refused_for()` to pass if one of them fails.
- **Evidence:**
  ```python
  # mutation_check.py:125-138, 164-166
  for line in text.splitlines(keepends=True):
      starts = line[:1] not in ("", " ", "\t", "\n", "#")
      if starts and any(not part.startswith("#") and part.strip() for part in current):
          found.append("".join(current))
          current = []
      current.append(line)
  ...
  body = defined[name].split("\n", 1)[-1]
  waiting += [used for used in re.findall(r"(?<![\w.])([\w.]+)", body) if used in defined]
  ```
  On:
  ```bend
  def Laws.a() -> T:
    body_a

  # Proof of Laws.b
  def Laws.b() -> T:
    body_b
  ```
  `blocks()` puts `# Proof of Laws.b\n` at the end of `defined["Laws.a"]`. `traced(text, "a")` finds `Laws.b` inside `body`, adds `"Laws.b"` to `wanted`, and `alone()` keeps `Laws.b` in `PROOF_ALONE.bend`. If a mutant breaks `Laws.b` while `Laws.a` still checks, `places(own)[0]` is `"Laws.b"`, which is in `uses(text, "a")`, so `refused_for()` returns `True`.
- **Suggested change:** Keep leading comments with the following `def` (flush before comment runs that follow code), and strip `#...` comments (and the `def ...:` header line) before extracting identifier references in `traced()`.
- **Confidence:** high

---

#### 19. Importing `run_model.mjs` crashes when `process.argv[1]` is not a file path, and `readings` accepts non-plain objects like `Date`
- **Severity:** error
- **Where:** `rule/run_model.mjs` lines 54–59, 78–80, 203–206
- **Finding:** Top-level CLI detection calls `realpathSync(process.argv[1])` unconditionally whenever `process.argv[1]` is truthy, crashing library imports under `node -e ... <arg>` with `ENOENT`; additionally, `only()` checks only `Object.keys(object)`, so built-in non-plain objects with no own enumerable keys pass as `readings: {}`.
- **Evidence:**
  ```js
  // rule/run_model.mjs:203-206
  if (globalThis.process?.argv?.[1]) {
    const { readFileSync, realpathSync } = await import('node:fs');
    const { fileURLToPath } = await import('node:url');
    if (fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
  ```
  Concrete inputs:
  1. `node -e "import('./run_model.mjs')" foo` sets `process.argv[1] = 'foo'`; `realpathSync('foo')` throws `ENOENT` during module import.
  2. `assess({ ...validAgreement, readings: new Date() })` (or `new Map()`, `new Set()`, `/re/`): `only()` passes because `typeof value === 'object'`, `!Array.isArray(value)`, and `Object.keys(value)` is `[]`, so `assess` silently treats `readings` as `{}` instead of refusing.
- **Suggested change:** Guard `realpathSync(process.argv[1])` (and `realpathSync(fileURLToPath(import.meta.url))`) in a `try { ... } catch { return false; }`, and in `only()` require `Object.getPrototypeOf(object) === Object.prototype || Object.getPrototypeOf(object) === null`.
- **Confidence:** high

---

#### 20. `LAWS.bend` does not pin `cfg()`'s concrete numeric constants (`dd()`, `base()`, `bits = 34n`)
- **Severity:** gap
- **Where:** `rule/MODEL.bend` lines 544–551, 960–961; `rule/LAWS.bend` lines 1859–1902; `rule/README.md` lines 149–152, 173–177
- **Finding:** `LAWS.bend` proves only that `M.dd() >= 1` and `M.base() >= 2`, and never references `M.cfg()` or pins its `bits` field to `34n`, so the proved payment and 34-bit non-saturation theorems do not tie the published `cfg()` to the FCA's `APR / 12` rate divisor (`120,000,000`) or to 34 bits.
- **Evidence:**
  ```bend
  // rule/MODEL.bend:547-551
  def dd() -> Nat:
    Nat.mul(Nat.mul(12n, 1000n), Nat.mul(100n, 100n))

  def cfg() -> Cfg:
    Cfg{48n, kk_pred(), dd(), base(), 34n}
  ```
  ```bend
  // rule/LAWS.bend:1859-1863
  law the_rules_day_count_is_one_more_than_its_predecessor:
    {M.dd() == 1n+Nat.sub(M.dd(), 1n) : Nat}

  law the_rules_digit_base_is_two_more_than_its_second_predecessor:
    {M.base() == 1n+(1n+Nat.sub(M.base(), 2n)) : Nat}
  ```
  Mutating `dd()` to `12n` (wrong by $10^7$) or changing `34n` in `cfg()` to `1n` (capping every monthly payment at 1p) leaves all 184 laws in `LAWS.bend` true.
- **Suggested change:** Add laws asserting `cfg().bits == 34n`, `cfg().d == dd()`, `cfg().b == base()`, and `dd() == 12 * 1000 * 100 * 100` (written in the same factored form if the checker cannot unfold the product, or explicitly state in `README.md` that `cfg()`'s `34n`, `120,000,000`, `4096`, and `kk_pred()` are unproved definitions).
- **Confidence:** high

---

#### 21. Worked examples and extreme-value tests miss 2020 Table 11, partial disclosure, cap-3 floor, and max-commission hybrid cases
- **Severity:** gap
- **Where:** `rule/examples.json`; `rule/test_model.py` lines 385–415
- **Finding:** Several documented rules and maximum-value paths have no worked example in `examples.json` or are skipped by `test_the_largest_figures_the_runner_takes`.
- **Evidence:**
  - `examples.json` has `apr_adjustment: "by_year"` cases for 2017, 2018, and 2019 (cases 58, 38, 39), but none for 2020: mutating `889n` in `MODEL.bend` line 709 changes 0 worked examples.
  - `total_payments_made_pence` appears only in case 2 (`1050000 > 1000000`), so Reading 11 (`total_payments_made_pence <= credit` clamping cap 3 to £0) has no worked example.
  - `adequately_disclosed` appears only in cases 13, 36, and 61 where *every* relevant arrangement is disclosed; partial disclosure (Readings 8 and 9, e.g. DCA disclosed while tie is undisclosed so loss rebuttal applies, or very high commission disclosed while tie is undisclosed so hybrid applies) has no worked example.
  - In `test_the_largest_figures_the_runner_takes` (`test_model.py` lines 396–409), `commission = most` (`68,719,476,735`) is always paired with an active undisclosed `discretionary_commission`, which triggers `commission_repayment` (never `hybrid`), so `cap1 = (9 * c + 5) // 10` ($\approx 1.69 \times 10^{12}$, the largest hybrid intermediate) is never tested at `LARGEST_AMOUNT`.
- **Suggested change:** Add worked examples for 2020 `by_year`, `total_payments_made_pence < credit`, and partial disclosure (Readings 8 and 9), and add a hybrid case with `commission_pence = most` (no DCA, no tie) and `eight_percent` to `test_the_largest_figures_the_runner_takes`.
- **Confidence:** high

---

#### 22. Stale internal notes, misnamed constants, and citation/description errors remain in `LAWS.bend`, `mistakes.py`, and `examples.json`
- **Severity:** improvement
- **Where:** `rule/LAWS.bend` lines 1691, 1724, 1857–1892, 1919–1920, 1928–1932; `rule/mistakes.py` lines 75–78, 356; `rule/examples.json` case 42
- **Finding:** Leftover development notes and naming errors remain in published comments, law names, mutant descriptions, and example citations.
- **Evidence:**
  1. `LAWS.bend` lines 1928–1932 say `"needs the payment to rise with the rate, which is not proved here (see the report on claim 11)"`—contradicting `the_payment_never_falls_when_the_rate_rises` (line 1623) and the whole-answer Claim 18 laws (lines 1729–1855), and referencing a non-existent internal report.
  2. `LAWS.bend` lines 1691, 1724, 1857, 1859, 1866, 1869, 1892 call `dd()` (`120,000,000`, the rate divisor) `"day count"`.
  3. `LAWS.bend` line 1919 names a 3-payment case `the_payment_in_a_small_setup_four_payments` (`M.payment(..., 40n, 2n, 3n) == 19n`).
  4. `mistakes.py` line 75 names mutant #12 `"high commission at 11% of the credit, which very high no longer implies"` while replacing `Nat.mul(10n, c)` with `Nat.mul(1n, c)` (100% of credit, not 11%; 11% would still be implied by 22.5%); line 356 has the production-history comment `# Interest and the payment (the second round of claims)`.
  5. `examples.json` case 42 (`"By year, for a commission repayment case from 2015"`, `"scheme": "CONRED 5"`) cites `CONRED 6 (FCA 2026/20)` in `"source"`.
- **Suggested change:** Remove the stale claim-18/report-11 comment in `LAWS.bend`, rename `"day count"` to `"rate divisor"`, fix `four_payments` (to `three_payments` or `4n` -> `15n`), correct mutant #12's name to `"100% of the credit"` and drop `"the second round of claims"`, and fix case 42's source to `CONRED 5 (FCA 2026/19)`.
- **Confidence:** high

---

#### 23. `assess_final` eagerly computes `crr_amount` twice and all three bignum `payment` calls even when `core` discards them
- **Severity:** improvement
- **Where:** `rule/MODEL.bend` lines 936–938
- **Finding:** `assess_final` evaluates `crr_amount(cf, comm, g_ac)` twice and evaluates `hybrid(...)` (including `over_payments`, `cap3_of`, and up to three full base-4096 `payment` computations) as arguments to `core(...)`, which then discards `hy` on non-scheme cases, commission-repayment cases, and quashed-rule outcomes.
- **Evidence:**
  ```bend
  // rule/MODEL.bend:936-938
  def assess_final(...) -> Ans:
    core(scope, nc, s1q, liabq, redq, info, crr, crr_amount(cf, comm, g_ac),
      hybrid(cf, minimal(scope, year_of(agree), apr), mult(scope, by_year, year_of(agree)), ..., crr_amount(cf, comm, g_ac), over_payments(n, tbl, first, redr), cap3_of(cf, paid, credit, g_ac)))
  ```
  Under strict (call-by-value) JavaScript evaluation, an agreement dated `'1900-01-01'` with `term_months: 120`, `apr_basis_points: 990`, and `redress_date: '2028-12-31'` is `Outside{}` (`minimal = False`, `mult = Has{830}`), yet computes three 120-month bignum payments and 120×128-year date walks before `core` discards them and returns `Pay{0n}`.
- **Suggested change:** Bind `c = crr_amount(cf, comm, g_ac)` once, and delay calling `hybrid(...)` and `over_payments(...)` until the `False{}` branch of `after_f` (keeping `core` as a thin decision layer if needed for proofs, or factoring the payment computation into the hybrid branch).
- **Confidence:** medium (depends on Bend 2 compiling function calls eagerly in JS; `motor_finance_redress.mjs` was not provided, though `run_model.mjs`'s plain-object/number interface indicates direct strict JS compilation).

---

### Things I could not check

- `PROOF.bend` and `NAT.bend` (not included in the packet; assumed verified by `bend` and its Lean kernel as stated).
- `motor_finance_redress.mjs` and `motor_finance_redress.mjs.sha256` (not included; could not verify the generated JS calling convention, eager vs lazy evaluation, or the exact $2^{48}$ overflow check and thrown string).
- Supporting library files referenced in the packet: `lib/answers.mjs`, `check.py`, `check_quotations.py`, `benchmark.mjs`, `sources.json`, and `challenges.json`.
- Legal faithfulness of the model's rules, tables, and readings against FCA 2026/19 (CONRED 5), FCA 2026/20 (CONRED 6), PS26/3 Technical Annex 1 Table 11, and Upper Tribunal documents (handled by a separate review).
- Live execution of `bend`, `node`, `pytest`, and `mutation_check.py`.

---

### What is sound

- **Exact arithmetic and $2^{48}$ safety within `run_model.mjs`'s limits (Section B):**
  - **Interest (`interest_div`, `times_over`, `left_over`):** With `steps = 48` and `p < 2^48`, `base` reaches `0` at `steps = 0`, so the base-case multiplication is `0`. At every recursive step, `2 * left_over < 4 * K = 5.34e9` and `sent = 2 * g <= 5.65e11` (even over `120` payments spanning 22 active rate years at 8%), so `2 * left_over + bit * sent < 5.7e11 << 2^48 ≈ 2.81e14`. Output `times_over` is at most $\approx 1.21 \times 10^{11}$ (`crr_amount`/`cap3`) or $\approx 3.8 \times 10^{10}$ (`shortfall`). Adding `bump(is_le(k, left_over))` computes $\lfloor (2pg + K)/(2K) \rfloor$, exact round-half-up.
  - **Payment (`spill`, `muladd`, `cmp`, `powers`, `quotient`, `payment`):** With `b = 4096 = 2^12`, `powers(0)` starts at `[1]` (`1 < 4096`) and every emitted digit is `Nat.mod(_, b) < 4096`. In `spill(c, c, b)`, `fuel >= c` is preserved on every step (`floor(c/b) <= c - 1` for `b >= 2`), so no carry is ever dropped. `cmp` pads shorter lists with `0n` and compares most-significant digit first. In `muladd`, with carry invariant $c \le m$, the maximum intermediate `t = x*m + y + c` is $< 5.33 \times 10^{11}$ in `powers_step` ($m \le 1.3 \times 10^8$), $< 2^{44}$ in `payment_from` ($m = 2p < 2^{32}$), and $< 2^{47} < 2^{48}$ even at the worst possible 34-bit trial multiplier in `next_m` ($m \le 2^{35} - 2$; and $< 2^{46}$ inside wrapper limits). `quotient(34, ...)` tests every bit `j = 33..0`, finding the exact half-up quotient $\lfloor (2 P q^n + S) / (2 S) \rfloor$. For `credit <= 2^31 - 1` and `APR <= 100%` ($r \le 1/12$), the maximum monthly payment occurs at `term_months = 1` and is $(2^{31}-1) \cdot 13/12 \approx 2.33 \times 10^9 < 2^{32} < 2^{34} - 1$, so 34 bits never saturates. At `term_months = 120` and `APR = 100%`, $q^{120} \le (1.3 \times 10^8)^{120} \approx 4096^{270}$ (~270 digits) with every scalar intermediate well below $2^{48}$.
  - **Other scalar expressions:** `1000 * comm` in `very_high` ($\le 6.87 \times 10^{13}$), `9 * c + 5` in `cap1` ($\le 1.69 \times 10^{12}$), and `c + d + 1` in `H` ($\le 2.33 \times 10^{11}$) all stay strictly below $2^{48}$.
- **Calendar parsing and year-split interest day-counting:**
  - `date()` in `run_model.mjs` lines 41–52 anchors on leap year `2000`, calls `setUTCFullYear(year)`, and verifies year, month, and day round-trip before enforcing `1900..2199`, properly rejecting non-leap 29 February (`2019-02-29`, `1900-02-29`), out-of-range months/days, and 2-digit year expansion; fixed-width `YYYY-MM-DD` strings in `1900..2199` compare chronologically under `<`/`>` (barring getter mutation).
  - `walk()` in `MODEL.bend` splits multi-year spans accurately at 1 January (including leap years and single-day year-boundary spans such as `2023-12-31` to `2024-01-01`), and `rates()` has exactly 22 entries matching 2007–2028 (`2 + 14 + 6 = 22`).
- **Core model decisions and planted mistakes:**
  - Scheme date windows (`2007-04-06..2014-03-31` CONRED 6; `2014-04-01..2024-11-01` CONRED 5), commission repayment bypassing the 5th-percentile cutoff (`crr_flag` and `after_f`), undisclosed-DCA bar on loss rebuttal, and 61 of the 63 planted mutants in `mistakes.py` (all except #41 and #47) genuinely falsify their named claims.
- **Independent Python formula checks in `test_model.py`:**
  - `test_the_payment_is_the_textbook_formula` checks `_payment` against exact `Fraction` textbook amortisation across terms 1–120, and `test_the_interest_is_the_sum_of_its_days` checks `_interest_units` and `_rounded` against day-by-day `Fraction` summation across 400 spans in 2007–2028.
- **Privacy and secrets scan (Section G):**
  - No author names, email addresses, local filesystem paths, API keys, or secrets appear in any file in the packet.
