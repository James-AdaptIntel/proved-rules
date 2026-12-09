### Findings

#### 1. `node run_model.mjs examples.json` crashes on the first worked example
- **Severity:** error
- **Where:** `rule/run_model.mjs` line 210 (`rule/README.md` line 222)
- **Finding:** The documented CLI invocation `node run_model.mjs examples.json` passes the raw case object from `examples.json` (including its metadata keys `name`, `source`, `working`, and `expect`) straight into `assess()`, which rejects unknown keys via `only(input, FACTS, 'an agreement')`.
- **Evidence:**
  ```js
  // rule/run_model.mjs:209-210
  for (const example of file.cases) {
    const got = assess({ ...file.defaults, ...example.facts ?? example });
  ```
  In `rule/examples.json`, cases have no `facts` key; case 0 has keys `name`, `source`, `working`, `discretionary_commission`, `expect`. Evaluating `example.facts ?? example` yields `example`, so `assess(...)` immediately throws `RangeError: name is not one of the facts of an agreement`. (`test_model.py` never exercises this CLI path; it strips those keys in `_facts()` and pipes JSON via stdin.)
- **Suggested change:** Strip `name`, `source`, `working`, `expect` (and any `null` override values, matching `_facts()` in `test_model.py`) before calling `assess`, and add a pytest test running `node run_model.mjs examples.json`.
- **Confidence:** high

---

#### 2. Repeated property reads in `run_model.mjs` allow stateful getters to bypass validation
- **Severity:** error
- **Where:** `rule/run_model.mjs` lines 83, 112–118, 129–130, 141–146, 152–153
- **Finding:** `assess()` reads properties on `input`, `input.readings`, and elements of `input.adequately_disclosed` multiple times—once to validate and again to compare or pass to `model.assess`—so a getter can pass a valid value during checks and an out-of-range value into the model.
- **Evidence:**
  ```js
  // rule/run_model.mjs:112-118
  for (const key of REQUIRED) if (input[key] === undefined) refuse(`${key} must be given`);
  const agree = date(input.agreement_date, 'agreement_date');
  const first = date(input.first_payment_date, 'first_payment_date');
  const redress = date(input.redress_date, 'redress_date');
  if (input.first_payment_date < input.agreement_date) refuse('first_payment_date is before agreement_date');
  if (input.redress_date < input.agreement_date) refuse('redress_date is before agreement_date');
  if (input.redress_date > LAST_REDRESS_DATE) refuse(`redress_date must be no later than ${LAST_REDRESS_DATE}...`);
  ```
  Concrete input:
  ```js
  let n = 0;
  assess({
    agreement_date: '2018-05-14', first_payment_date: '2018-06-14', term_months: 48,
    total_amount_of_credit_pence: 1000000, total_charge_for_credit_pence: 210000,
    commission_pence: 80000, apr_basis_points: 990,
    get redress_date() { return ++n <= 2 ? '2029-06-01' : '2027-06-01'; },
  });
  ```
  Calls 1–2 (lines 112 and 115) return `'2029-06-01'`, which parses as `{ $: 'Date', year: 2029, month: 6, day: 1 }`; calls 3–4 (lines 117–118) return `'2027-06-01'`, bypassing `> '2028-12-31'`. The model silently computes 0% interest for 2029 (`head(Nil{}) = 0n`). The same TOCTOU affects `agreement_date`, `first_payment_date`, `discretionary_commission`, `flag()`, `total_payments_made_pence`, `readings`, and `adequately_disclosed` (`for..of` vs `.includes()`).
- **Suggested change:** Read each property once into a local variable (or snapshot own enumerable properties into a plain null-prototype object), compare the saved date strings, and copy `adequately_disclosed` once into a local array/Set before validating and checking membership.
- **Confidence:** high

---

#### 3. `apr_adjustment: "by_year"` does not give "no figure" for every hybrid case outside 2017–2020, and its law is vacuous
- **Severity:** error
- **Where:** `rule/README.md` lines 42, 168–171; `rule/MODEL.bend` lines 785–795; `rule/LAWS.bend` lines 678–680, 939–953
- **Finding:** `README.md` claims as "proved for every agreement" that under `apr_adjustment: "by_year"`, years outside 2017–2020 give "no figure in a hybrid case", yet `MODEL.bend` returns `£0` (not no figure) whenever the APR is at or below the 5th percentile, and `LAWS.bend` neither proves this over `assess` nor proves `hy_result(HyNo11{})` is `NoFig`.
- **Evidence:**
  ```bend
  // rule/MODEL.bend:785-793
  def hybrid(+cf: Cfg, minimal: Bool, mo: Opt, ...) -> Hy:
    match minimal:
      case True{}:
        HyMin{}
      case False{}:
        match mo:
          case Nope{}:
            HyNo11{}
  ```
  Concrete input: case 16 of `examples.json` (`agreement_date: '2016-09-01'`, `apr_basis_points: 290`, `discretionary_commission: { rate_basis_points: 250, lowest_rate_basis_points: 100 }`) with `readings: { apr_adjustment: 'by_year' }`. Because `minimal` is checked before `mo`, `assess()` returns `remedy: "hybrid"`, `minimal_cost_of_credit: true`, `redress_pence: 0`, `no_figure_because: null`. (`test_model.py` line 506 explicitly works around this with `and not made["minimal_cost_of_credit"]`.)
  Furthermore, `LAWS.bend` only checks `M.mult` on 4 individual years (2016, 2021, 2024, 2010—not universally), has no law tying `Nope{}` to `NoFig{Table11{}}` in `hybrid`/`assess`, and `no_multiplier_is_no_figure` (`at_least(M.Pay{c}, M.hy_result(M.HyNo11{})) == True{}`) would still pass if `hy_result(HyNo11{})` returned `Pay{0n}` (since `0 <= c` for all `c: Nat`).
- **Suggested change:** Qualify the README claim ("no figure in a hybrid case above the 5th percentile"), add a universal law over `year < 2017 || year > 2020` and `Conred6{}` proving `M.hybrid(..., False{}, M.mult(scope, True{}, year), ...)` gives `M.NoFig{M.Table11{}}`, and replace `no_multiplier_is_no_figure` with `{M.hy_result(M.HyNo11{}) == M.NoFig{M.Table11{}} : M.Res}`.
- **Confidence:** high

---

#### 4. Planted mistake #41 does not falsify its named claim
- **Severity:** error
- **Where:** `rule/mistakes.py` lines 257–262; `rule/LAWS.bend` lines 227–233
- **Finding:** Mutant #41 weakens the commission-repayment condition from `and(very, or(tied, dca))` to `or(very, or(tied, dca))`, which leaves its named claim `the_remedy_is_commission_repayment_when_the_conditions_hold` completely true; `mutation_check.py` accepts it only because the existing proof script stops fitting.
- **Evidence:**
  ```python
  # rule/mistakes.py:257-262
  (
      "commission repayment where the commission is very high or the arrangement is tied, and not both",
      "Bool.or(every, Bool.and(high, Bool.and(very, Bool.or(tied, dca))))",
      "Bool.or(every, Bool.and(high, Bool.or(very, Bool.or(tied, dca))))",
      "the_remedy_is_commission_repayment_when_the_conditions_hold",
  ),
  ```
  In `LAWS.bend` lines 227–233, the hypothesis is `Bool.and(high, Bool.and(very, Bool.or(tied, dca))) == True{}`. Whenever that hypothesis holds, `high = True`, `very = True`, and `or(tied, dca) = True`, so the mutated expression `or(False, and(True, or(True, True)))` still evaluates to `True`, and `M.remedy(...)` is still `CommissionRepayment{}`. No counter-case exists for the named claim.
- **Suggested change:** Change the named claim for mutant #41 to `the_remedy_is_the_hybrid_otherwise` (genuine counter-case: `dca = False, high = True, tied = False, very = True`).
- **Confidence:** high

---

#### 5. Planted mistake #47 does not falsify its named claim
- **Severity:** error
- **Where:** `rule/mistakes.py` lines 295–300; `rule/LAWS.bend` lines 354–361
- **Finding:** Mutant #47 changes cap 1 from `90%` of `C` to `100%` of `C`, leaving its named claim `the_hybrid_redress_is_no_more_than_c` (`fig <= c`) completely true for every natural number `c`; `mutation_check.py` passes only because the proof stopped fitting.
- **Evidence:**
  ```python
  # rule/mistakes.py:295-300
  (
      "cap 1 as 100% of C",
      "Nat.div(Nat.add(Nat.mul(9n, c), 5n), 10n)",
      "Nat.div(Nat.add(Nat.mul(10n, c), 5n), 10n)",
      "the_hybrid_redress_is_no_more_than_c",
  ),
  ```
  For every `c: Nat`, `floor((10 * c + 5) / 10) = c`, so `min(h, cap1, cap2, cap3) <= cap1 = c` remains universally true. No counter-case exists for `the_hybrid_redress_is_no_more_than_c`.
- **Suggested change:** Either change the named claim to `the_hybrid_figures_are_built_as_the_rules_say` (counter-case: `c = 10`, giving `cap1 = 10 != 9`), or mutate `9n` to `11n` ("cap 1 as 110% of C") so `the_hybrid_redress_is_no_more_than_c` is genuinely falsified (counter-case: `c = 10, d = 30, cap2 = 20, cap3 = Nope{}`, giving `fig = 11 > 10`).
- **Confidence:** high

---

#### 6. `test_every_year_s_credit_limit_and_5th_percentile` skips CONRED 6 in 2014 and does not assert the boundary outcomes
- **Severity:** error
- **Where:** `rule/test_model.py` lines 418–446
- **Finding:** The test skips `scheme == 6 and year == 2014` in its loop and appends a single broken substitute using 2007's APR and £10,000 credit, so CONRED 6's 2014 credit limit (£56,000) and 5th percentile (4.20%) are never tested; moreover, the test never asserts `scheme_case` or `redress_pence`, only equality with `_by_hand`.
- **Evidence:**
  ```python
  # rule/test_model.py:428-430, 441-446
  if year not in fifths or (scheme == 6 and year == 2014):
      continue
  agreed = first_day if scheme == 5 or year < 2014 else date(2014, 2, 1)
  ...
  agreements.append({**agreements[0], "agreement_date": "2014-02-01",
                     "first_payment_date": "2014-03-01"})
  ...
  for facts, entry in zip(agreements, answers, strict=True):
      assert entry == {"answer": _by_hand(facts)}, facts
  ```
  `agreements[0]` is year 2007, scheme 6, with `apr_basis_points = 690` (not `420`/`421`) and `total_amount_of_credit_pence = 1_000_000` (not `5_600_000`/`5_600_001`). Thus the appended 2014 CONRED 6 case tests neither boundary. And if a table entry were wrong in both `MODEL.bend` and `_by_hand`, the test would still pass because it never checks `answer["scheme_case"]` or `answer["redress_pence"] == 0` / `> 0`.
- **Suggested change:** Remove `or (scheme == 6 and year == 2014)` from line 428 (the `else date(2014, 2, 1)` on line 430 already handles it), delete line 441, and explicitly assert `minimal_cost_of_credit` / `redress_pence == 0` vs `redress_pence > 0` for the APR pairs and `scheme_case is True` vs `scheme_case is False` for the credit pairs.
- **Confidence:** high

---

#### 7. Unfilled template placeholder `CHALLENGES-TO-FILL` left in `README.md`
- **Severity:** error
- **Where:** `rule/README.md` line 319
- **Finding:** The published README ends with an unreplaced template marker `CHALLENGES-TO-FILL`.
- **Evidence:**
  ```markdown
  ## Challenges

  [`challenges.json`](challenges.json) records every attempt to find fault with the rule and
  what came of it: CHALLENGES-TO-FILL. To make one, see
  [`CHALLENGE_PROMPT.md`](../../CHALLENGE_PROMPT.md).
  ```
- **Suggested change:** Replace `CHALLENGES-TO-FILL` with the actual summary from `challenges.json`.
- **Confidence:** high

---

#### 8. `run_model.mjs` does not enforce `rule.json`'s `maxItems: 3` on `adequately_disclosed`
- **Severity:** error
- **Where:** `rule/run_model.mjs` lines 142–144; `rule/rule.json` (`input.properties.adequately_disclosed`)
- **Finding:** `rule.json` constrains `adequately_disclosed` to `"maxItems": 3`, but `run_model.mjs` accepts arrays of arbitrary length containing duplicate arrangement names.
- **Evidence:**
  ```js
  // rule/run_model.mjs:142-144
  const disclosed = input.adequately_disclosed === undefined ? [] : input.adequately_disclosed;
  if (!Array.isArray(disclosed)) refuse('adequately_disclosed must be a list');
  for (const name of disclosed) if (!ARRANGEMENTS.includes(name)) refuse(...);
  ```
  Concrete input: a valid agreement with `adequately_disclosed: ['tied', 'tied', 'tied', 'tied']` violates `rule.json`'s JSON Schema (`maxItems: 3`) yet is accepted without error by `assess()`.
- **Suggested change:** Reject arrays with duplicates (or length > 3) in `run_model.mjs`, and add `"uniqueItems": true` to `rule.json` if duplicates are not allowed.
- **Confidence:** high

---

#### 9. Interest date-walking (`walk`, `segment`, `between_dates`) and `kk_pred` are unproved; `LAWS.bend` tests dead-code `span` instead
- **Severity:** gap
- **Where:** `rule/MODEL.bend` lines 500–539; `rule/LAWS.bend` lines 906–913, 999–1091; `rule/README.md` line 153
- **Finding:** `README.md` states under "What is proved" that "The interest is exactly the simple interest at each year's rate, over 365 days or 366 in a leap year, rounded once, half a penny up", but `LAWS.bend` never proves any functional property of `walk`, `segment`, `between_dates`, or `kk_pred()`, and `whole_calendar_years_are_counted_by_their_own_length` tests `M.span`, which is dead code never called anywhere in `MODEL.bend`.
- **Evidence:**
  `walk`, `segment`, `between_dates`, and `kk_pred` do not appear anywhere in `LAWS.bend`. `span` (lines 500–505 of `MODEL.bend`) is called only by itself and by `LAWS.bend` line 910; `walk` (lines 507–512) duplicates the day-counting logic inline. If `walk` were mutated to always return `0n`, every law in `LAWS.bend` that touches `between` or `over_payments` (`no_days_from_a_date_to_one_no_later_than_it`, `the_eight_percent_table_gives_no_fewer_units_between_two_dates`, `the_eight_percent_table_gives_no_fewer_units_over_all_the_payments`, `the_eight_percent_answer_is_never_less_than_the_table_answer`) would still hold (`0 == 0` and `0 <= 0`). Thus all 184 laws would still check.
- **Suggested change:** Have `walk` call a shared helper (or test `walk` / `between` directly on concrete single-year, cross-year, and leap-year spans in `LAWS.bend`), add a law pinning `1n + M.kk_pred() == 10000 * 365 * 366` (written as products of small numbers), remove dead `span`, and narrow the README wording to state that only `interest_div` and monotonicity of `between` are proved.
- **Confidence:** high

---

#### 10. `M.remedy` is dead code; `cap3_of`, `figures` wiring, and `nc_of`-to-`core` wiring are unproved
- **Severity:** gap
- **Where:** `rule/MODEL.bend` lines 436–447, 747–784, 865–908; `rule/LAWS.bend` lines 227–247, 972–985, 1225–1233
- **Finding:** Several decision stages claimed as proved in `README.md` are either proved only on dead code or only on isolated sub-functions without wiring to `assess`:
  - `M.remedy` and `M.remedy_from` (lines 436–447) are never called anywhere in `MODEL.bend` (`assess` uses `crr_flag` and `after_f`), so Claim 6 (`LAWS.bend` lines 227–247) checks dead code.
  - `cap3_of` has no functional law (only monotonicity in `g` at line 1225); replacing `Nat.sub(t, tac)` with `t` or `0n` would pass all 184 laws.
  - `figures` has no law connecting `D` to `payment(apr) - payment(adjusted)` or `cap2` to `payment(apr) - payment(p5)` or `g_all` to `over_payments`.
  - The `nc_of` laws (lines 972–985) test only one scheme each (`Conred5` for `no_commission` and `covered`; `Conred6` for `above_limit`) and never connect `nc` to `after_b`/`core` (`scase == False` and `res == Pay{0n}`).
- **Evidence:** Search of `MODEL.bend` shows `remedy_from` and `remedy` are defined at lines 436 and 446 and referenced nowhere else in `MODEL.bend`. No law in `LAWS.bend` inspects `Ans.scase`, `Ans.remedy`, `Ans.nc`, or `cap3_from`.
- **Suggested change:** Use `remedy` inside `assess` (or prove the remedy laws over `after_f`/`assess_with`), remove unused `remedy_from`/`remedy` if superseded, prove `nc_of` universally over `Conred5`/`Conred6` and connect it to `core`, and add functional laws for `cap3_of` and `figures`.
- **Confidence:** high

---

#### 11. `cap_pair` cannot distinguish `NoCap{}` from `Cap{0n}`, leaving the pre-6-April-2008 CONRED 6 no-limit rule unproved
- **Severity:** gap
- **Where:** `rule/MODEL.bend` lines 307–312, 325–334; `rule/LAWS.bend` lines 475–476, 511–515
- **Finding:** `cap_value` maps both `NoCap{}` (no credit limit) and `Cap{0n}` (£0 limit, rejecting all positive credit) to `0n`, and `LAWS.bend` has no law showing `cap_of` returns `NoCap{}` before 6 April 2008 or that `credit_ok(False{}, NoCap{}, credit) == True{}`.
- **Evidence:**
  ```bend
  // rule/MODEL.bend:307-312
  def cap_value(c: Cap) -> Nat:
    match c:
      case NoCap{}:
        0n
      case Cap{k}:
        k
  ```
  `the_credit_limit_for_conred_6_in_2007_to_5_april_2008_start` and `the_credit_limit_for_conred_6_in_5_april_2008` both assert `Nat.is_eq(M.cap_value(M.cap_of(...)), 0n) == True{}`. If `cap6_from` returned `Cap{0n}` instead of `NoCap{}`, all credit > £0 before 6 April 2008 would be rejected while every law in `LAWS.bend` still passed.
- **Suggested change:** Assert `{M.cap_of(M.Conred6{}, d) == M.NoCap{} : M.Cap}` directly (and universally for `earlier(d, Date{2008n, 4n, 6n}) == True{}`), and add a law `{M.credit_ok(False{}, M.NoCap{}, credit) == True{} : Bool}`.
- **Confidence:** high

---

#### 12. Whole-answer switch monotonicity laws use `at_least`, which is trivially satisfied if either side returns `NoFig`
- **Severity:** gap
- **Where:** `rule/LAWS.bend` lines 638–647, 1298–1323, 1515–1570, 1729–1855; `rule/README.md` lines 40, 43, 162–166
- **Finding:** `at_least(a, b)` evaluates to `True{}` whenever either `a` or `b` is `NoFig{...}`, so the whole-answer laws for `eight_percent`, `55_and_26`, `every_case`, and `by_year` (2017–2020) do not prove that those switches preserve the existence of a figure.
- **Evidence:**
  ```bend
  // rule/LAWS.bend:638-647
  def at_least(a: M.Res, b: M.Res) -> Bool:
    match a:
      case M.Pay{x}:
        match b:
          case M.Pay{y}:
            Nat.is_le(y, x)
          case M.NoFig{w}:
            True{}
      case M.NoFig{v}:
        True{}
  ```
  If `eight_percent` or `55_and_26` were mutated to return `NoFig` on every case, `the_eight_percent_answer_is_never_less_than_the_table_answer` and `the_55_and_26_answer_is_never_more_than_the_39_and_10_answer_on_the_whole_answer` would still check. `README.md` states the caveat "wherever both give one" for `every_case` and `by_year`, but omits it for `55_and_26` and `eight_percent`.
- **Suggested change:** Either strengthen `at_least` for `eight_percent`, `55_and_26`, and `by_year` (2017–2020) to require `NoFig` on one side iff `NoFig` on the other (for `every_case`, `Pay` on `as_made` implies `Pay` on `every_case`), or explicitly add "wherever both give a figure" to `README.md` for `55_and_26` and `eight_percent`.
- **Confidence:** high

---

#### 13. `redress_rules` quashed laws do not prove "every other answer unchanged" on non-scheme cases
- **Severity:** gap
- **Where:** `rule/LAWS.bend` lines 1455–1512; `rule/README.md` lines 39, 158–159
- **Finding:** `quashing_the_redress_rules_changes_nothing_without_loss` requires the intermediate `info_loss(...) == False{}`, omitting non-scheme-cases (such as `Outside{}` or credit above the limit) where `info_loss` is `True{}` yet the answer has `loss: false` and `redress_pence: 0`. Also, `quashing_the_redress_rules_gives_no_figure_where_there_is_loss` hardcodes `s1q = False{}, liabq = False{}` and conditions on `info_loss` under `high55` rather than the rules as made.
- **Evidence:**
  ```bend
  // rule/LAWS.bend:1511-1512
  for +hl: {info_loss(M.info_of(M.high(high55, comm, tcc, credit), ...)) == False{} : Bool}
  {M.assess_with(..., True{}, ...) == M.assess_with(..., False{}, ...) : M.Ans}
  ```
  Consider an agreement outside both schemes (`agreement_date: '2025-01-01'`) with an undisclosed tie (`info_loss == True{}`). It is not covered by line 1485 (hypothesis `hl` is false) nor by line 1455 (`h0` is false).
- **Suggested change:** Add laws covering `scope == Outside{}`, `nc != NcNone{}`, `s1q == True` on `Conred6`, and `liabq == True`, proving `assess_with(..., redq=True, ...) == assess_with(..., redq=False, ...)` regardless of `info_loss`, and note in `README.md` that under `high_commission: 55_and_26`, `redress_rules: quashed` tracks loss under the active liability reading.
- **Confidence:** high

---

#### 14. Ceiling division (`pounds_up`, `thousands`) is only checked on 4 single values each
- **Severity:** gap
- **Where:** `rule/LAWS.bend` lines 66–113, 543–554, 989–991; `rule/README.md` lines 113–121
- **Finding:** The universal de-minimis and credit-limit laws are stated in terms of `M.pounds_up(c)` and `M.thousands(credit)` rather than raw pence (`c <= 15000`, `c <= 12000`, `credit <= 100000 * k`), while `pounds_up` and `ceil_div(_, 1000n)` are only checked on 4 single numbers each (`0, 1, 100, 101` and `0, 1, 1000, 1001`).
- **Evidence:** `credit_is_counted_in_whole_thousands_of_pounds` (`LAWS.bend` line 991) merely repeats `M.thousands`'s one-line definition (`M.thousands(p) == M.ceil_div(M.pounds_up(p), 1000n)`). No universal law in `LAWS.bend` proves `Nat.is_le(M.pounds_up(c), k) == Nat.is_le(c, Nat.mul(100n, k))` or `Nat.is_le(M.thousands(c), k) == Nat.is_le(c, Nat.mul(100000n, k))`.
- **Suggested change:** Prove the general lemma `Nat.is_le(M.ceil_div(a, 1n+mp), k) == Nat.is_le(a, Nat.mul(k, 1n+mp))` in `LAWS.bend` (or state the de-minimis and credit-limit laws directly in pence).
- **Confidence:** high

---

#### 15. Important classes of mistakes are absent from `mistakes.py`
- **Severity:** gap
- **Where:** `rule/mistakes.py`
- **Finding:** Several critical parts of `MODEL.bend` have zero planted mistakes in `mistakes.py`—including the parts least covered by `LAWS.bend`.
- **Evidence:** No mutant in `mistakes.py` alters:
  1. `walk`, `segment`, `between_dates`, or `over_payments` (e.g. off-by-one day count in `walk`, wrong `2007n` offset in `skip`, using `agree` instead of `first` in `over_payments`);
  2. `cap3_of` / `cap3_from` (e.g. forgetting `Nat.sub(t, tac)` or dropping interest on cap 3);
  3. `figures` payment wiring (e.g. swapping `b` and `e`, or `Nat.sub(b, a)`);
  4. `cap6_from` returning `Cap{0n}` instead of `NoCap{}`;
  5. `cfg()` constants (`steps`, `kp`, `d`, `b`, `bits`);
  6. `muladd` carry propagation or `spill` fuel truncation;
  7. rounding down in `interest_div` (dropping `bump(...)`) or `payment_from` (dropping `+ s` in `muladd(power, 2*p, s, ...)`).
- **Suggested change:** Add planted mistakes for each of these (after strengthening `LAWS.bend` per findings 9–11 so the proofs catch them).
- **Confidence:** high

---

#### 16. Gaps in `test_model.py` refusal and switch tests
- **Severity:** gap
- **Where:** `rule/test_model.py` lines 453–582
- **Finding:** Several documented wrapper refusals and switch combinations have no test, and one assertion under `AS_MADE` is overly permissive.
- **Evidence:**
  - `_spoilt()` (lines 545–573) never tests: amounts above `LARGEST_CREDIT` (`2_147_483_648`) or `LARGEST_AMOUNT` (`68_719_476_736`) on any of the four pence fields; `apr_basis_points > 10000`; `rate_basis_points` or `lowest_rate_basis_points` `< 0` or `> 10000`; dates outside 1900–2199 (`'1899-12-31'`, `'2200-01-01'`); non-leap 29 February (`'2019-02-29'`, `'1900-02-29'`); `null` for `discretionary_commission`, `readings`, `adequately_disclosed`, `total_payments_made_pence`; or invalid calendar dates in `first_payment_date`/`redress_date`.
  - `test_what_the_proofs_say_about_the_switches_holds` (lines 453–511) removes all readings (`facts.pop("readings", None)`) before toggling one switch at a time, so it never tests single-switch monotonicity with other switches active.
  - `test_what_the_proofs_say_about_the_rules_as_made_holds` line 533 asserts `answer["redress_pence"] in (0, None)` even though `None` is impossible under the rules as made (`facts.pop("readings", None)`).
- **Suggested change:** Add all missing boundary/type cases to `_spoilt()`, run a second pass of switch monotonicity with random background readings, and tighten line 533 to `assert answer["redress_pence"] == 0`.
- **Confidence:** high

---

#### 17. Build script and local test leave supply-chain and reproducibility gaps
- **Severity:** gap
- **Where:** `rule/build.sh` lines 1–8; `rule/test_model.py` lines 253–267
- **Finding:** `build.sh` does not run the Lean-verified kernel (`--verdict`), does not pin or record the Bend compiler version (or `Base`), does not run `pytest`, and uses macOS `shasum`; meanwhile, `test_model.py` only compares hashes against `.sha256` without rebuilding, so tampering with both `motor_finance_redress.mjs` and `.sha256` passes `pytest`.
- **Evidence:**
  ```bash
  # rule/build.sh:1-8
  #!/bin/bash
  set -eu
  cd "$(dirname "$0")"
  bend MODEL.bend --check-only
  bend PROOF.bend
  bend MODEL.bend -o motor_finance_redress.mjs
  shasum -a 256 MODEL.bend motor_finance_redress.mjs > motor_finance_redress.mjs.sha256
  cat motor_finance_redress.mjs.sha256
  ```
  `MODEL.bend` imports `Base` (line 23), which is provided by the installed Bend toolchain and not hashed; a different Bend version or modified `Base` can emit a different `motor_finance_redress.mjs` from an unchanged `MODEL.bend`. `run_model.mjs` is also outside the hash file.
- **Suggested change:** In `build.sh`, check `bend --version`, run `bend PROOF.bend --verdict` (or document why CI runs it), support both `sha256sum` and `shasum -a 256`, and run `pytest test_model.py`. Ensure CI always runs `check.py`'s rebuild-and-diff step against a pinned Bend
