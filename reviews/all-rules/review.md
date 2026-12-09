# Review & Improvement Suggestions for `uk-proved-rules`

This document collects technical, statutory-reading, and presentation improvements identified from reviewing all five rules (`cdpa_duration`, `carers_allowance_earnings`, `app_scam_reimbursement`, `chaps_scam_reimbursement`, and `app_scam_deadlines`) along with `index.mjs` and `run_model.mjs`.

---

## 1. `cdpa_duration` (Copyright, Designs and Patents Act 1988, s.12)

### 1.1 Fix the `floor` for foreign joint works with a living co-author

**Problem:**  
In `rules/cdpa_duration/MODEL.bend`, when a foreign work has no UK author and at least one known author is still living (`here == NotYetFixed{}`), `Term.shorter` checks whether `origin_term` is $\le$ `floor`, where `floor` is currently fixed at `seventy_years_from(made)`:

```bend
Term.limit_abroad(
  Bool.or(uk_origin, Authors.any_uk(authors)),
  origin_term,
  seventy_years_from(made),
  Term.domestic(made, available, authors)
)
```

If a joint work has **one living known author** and **one deceased known author**, the UK term cannot expire before `latest_known_death + 70`, which may be later than `made + 70`.

**Concrete counterexample:**
- Work made in `1990`, non-UK origin, `origin_term: Some{2080}`.
- Author A: known from `1990`, `Living{}`, non-UK.
- Author B: known from `1990`, `Died{2025}`, non-UK.
- Under s.12(2) & (8), UK copyright cannot end before `2025 + 70 = 2095`.
- Because `2080 <= 2095`, s.12(6) fixes expiration at **`EndOfYear{2080}`**.
- Current model checks `2080 <= 1990 + 70` (`2060`) and returns `NotYetFixed{}`.

**Suggested fix (`MODEL.bend`):**  
Compute the floor from `Nat.max(made, latest_known_death)`:

```bend
# The latest year of death among known authors who have died, or 0 if none.
def Author.known_death_year(a: Author) -> Nat:
  match a:
    case Author{known_from, life, uk}:
      match known_from life:
        case Some{_} Died{year}:
          year
        case _ _:
          0n

def Authors.latest_death_year(authors: +List) -> Nat:
  match authors:
    case Nil{}:
      0n
    case a <> rest:
      Nat.max(Author.known_death_year(a), Authors.latest_death_year(rest))

# In duration:
def duration(work: Work, +authors: +List) -> Term:
  match work:
    case Work{computer_generated, +made, available, uk_origin, origin_term}:
      match computer_generated:
        case True{}:
          EndOfYear{fifty_years_from(made)}
        case False{}:
          Term.limit_abroad(
            Bool.or(uk_origin, Authors.any_uk(authors)),
            origin_term,
            seventy_years_from(Nat.max(made, Authors.latest_death_year(authors))),
            Term.domestic(made, available, authors)
          )
```

Add a worked example in `examples.json` and a corresponding law in `LAWS.bend`.

---

## 2. `app_scam_deadlines` (Business Day Time Limits)

### 2.1 Eliminate $O(365 \cdot Y)$ recursion in `eve` and `weekday`

**Problem:**  
In `rules/app_scam_deadlines/MODEL.bend`:

```bend
def eve(+years: Nat) -> Nat:
  match years:
    case 0n:
      4n
    case 1n+fewer:
      shift(before(12n, leap(fewer)), eve(fewer))
```

For each year since 2000, `eve` calls `shift` 365 or 366 times recursively. For 2026 (`26n`), computing `weekday` takes ~9,500 recursive calls. For later dates (e.g., 2050+), this risks unnecessary runtime overhead and JS call-stack pressure.

**Suggested fix (`MODEL.bend`):**  
Since $365 \equiv 1 \pmod 7$ and $366 \equiv 2 \pmod 7$, each year only shifts the weekday by 1 or 2, and `weekday` can reduce modulo 7 before calling `shift`:

```bend
def year_shift(is_leap: Bool) -> Nat:
  match is_leap:
    case True{}:
      2n
    case False{}:
      1n

def eve(+years: Nat) -> Nat:
  match years:
    case 0n:
      4n
    case 1n+fewer:
      shift(year_shift(leap(fewer)), eve(fewer))

def weekday(date: Date) -> Nat:
  match date:
    case Date{+year, month, day}:
      shift(Nat.mod(Nat.add(day, before(from_zero(month), leap(year))), 7n), eve(year))
```

This reduces `weekday(2026-12-09)` from ~9,500 `shift` steps to ~32 steps while keeping the exact same calendar semantics and making proofs faster to check.

---

### 2.2 Highlight the "Day 0 → Day 1" pause edge case for specialist review

**Observation:**  
Because `flags` begins on `tomorrow(reported)` and `stopped_by` treats a day as uncounted only if the clock is stopped at the *end* of that day (`requested <= date < answered`):
- A request for information sent on **Day 0** (the day the claim is reported) and answered on **Day 1** stops **0 business days**—identical to a request answered immediately on Day 0.

**Suggested improvement (`README.md`):**  
The README already flags whole-day pause boundaries as the primary reading for a payments specialist to review. Add this concrete Day 0 → Day 1 example explicitly to the "Readings taken" section so a reviewer can immediately confirm whether Day 1 should count or be paused.

---

## 3. `carers_allowance_earnings` (Carer's Allowance Weekly Earnings Limit)

### 3.1 Prevent premature JS number overflow in `Amount.add`

**Problem:**  
In `rules/carers_allowance_earnings/MODEL.bend`, `Amount.add` avoids multiplying denominators only when one divides the other; otherwise it multiplies them raw (`b * d`) with no $\gcd$ reduction:

```bend
case False{} False{}:
  Amount{Nat.add(Nat.mul(a, d), Nat.mul(c, b)), Nat.mul(b, d)}
```

When averaging (`mean`) across weeks with mixed denominators (e.g., a monthly job `/52` + a 10-day or 14-day period + a one-off spread over 3 or 7 weeks), `den` grows multiplicatively, and `over` then computes `den * (1 + limit)`. Because Bend compiles `Nat` to JS numbers (`Number.MAX_SAFE_INTEGER` $\approx 9 \times 10^{15}$), a realistic multi-job averaging window can throw `RangeError: too large to work out exactly`.

**Suggested fix:**  
Either:
1. Reduce fractions via `gcd` (or use `lcm` in `Amount.add`), **or**
2. Apply the same bounded-step bitwise division/comparison technique already proved in `app_scam_reimbursement/MODEL.bend` (`times_over` / `left_over`) when comparing `over(limit, amount)`.

Sketch of `gcd`-reduced addition in `MODEL.bend` (if keeping `Nat` small):

```bend
def reduce(+num: Nat, +den: Nat) -> Amount:
  let g = Nat.gcd(num, den)
  Amount{Nat.div(num, g), Nat.div(den, g)}
```

*(Note: `gcd` termination in Bend may need a fuel parameter or well-founded recursion, so `lcm` on common statutory denominators or bitwise cross-multiplication in `over` may be simpler to prove.)*

---

### 3.2 Handle overlapping regular payments in `after_regular`

**Problem:**  
In `rules/carers_allowance_earnings/MODEL.bend`:

```bend
def after_regular(pays: +List, +source: Nat, +week: Nat) -> Nat:
  match pays:
    case Nil{}:
      week
    case p <> rest:
      after_one(p, source, week, after_regular(rest, source, week))
```

`after_one` returns the end of the **first** matching regular payment in `pays` that covers `week`. If two regular payments from the same employer overlap (say A covers weeks `0..4` and B covers weeks `2..7`), a `OneOff` due in week `3` is shifted to week `4`, which is still inside B's period.

**Suggested fix (`MODEL.bend`):**  
Take `Nat.max` across all overlapping regular payments from the same source (or explicitly reject overlapping regular + one-off combinations in `run_model.mjs`'s `refuseUnmodelledOverlap`):

```bend
def after_one_max(p: Pay, source: Nat, +week: Nat, best: Nat) -> Nat:
  match p:
    case Pay{+pence, +due, +next, from, kind, +period}:
      match kind:
        case Regular{}:
          Bool.pick(
            Nat,
            Bool.and(Nat.is_eq(from, source), covers(due, weeks_counted(period, pence, due, next), week)),
            Nat.max(Nat.add(due, weeks_counted(period, pence, due, next)), best),
            best
          )
        case OneOff{}:
          best
        case Arrears{}:
          best

def after_regular(pays: +List, +source: Nat, +week: Nat) -> Nat:
  match pays:
    case Nil{}:
      week
    case p <> rest:
      after_one_max(p, source, week, after_regular(rest, source, week))
```

---

### 3.3 Document unrounded comparison in the reg 8(3) `gateway`

**Observation:**  
In `MODEL.bend`, `gateway` tests `changes(amounts) >= 2` using `same(a, b)` on exact unrounded fractions (`a * d == c * b`), rather than reg 5 penny-rounded figures. Two weeks of `£200.001` and `£200.002` count as a fluctuation even though both round to `£200.00` under reg 5.

**Suggested improvement:**  
Add a one-line note under "Readings taken" in `rules/carers_allowance_earnings/README.md` stating that fluctuations for the reg 8(3) gateway are checked on exact weekly amounts before reg 5 rounding—or, if reg 5 rounding should precede the gateway check, compare `Nat.div(a, b)` against `Nat.div(c, d)` in `same`.

---

### 3.4 Decouple `limit_changes` from `spread_limit_pence` when testing the alternative uprating reading

**Problem:**  
In `rules/carers_allowance_earnings/run_model.mjs`:

```js
const limitIn = week =>
  changes.reduce((l, c) => (week >= c.from_week ? whole(c.limit_pence, 'limit_changes') : l), limit);
const limits = Array.from({ length: weeks }, (_, i) => limitIn(i + 1));
const pays = input.pays.map(p => payment(p, limitIn(p.due))).sort((a, b) => a.due - b.due);
```

This works cleanly on the literal reading (where calendar week $k$ is both assessed week $k$ and earnings week $k$). However, the README suggests testing the *alternative* uprating reading ("judge pay against the limit in force when it was earned") by shifting `limit_changes.from_week` by 1. Doing so also shifts `limitIn(p.due)` for any `NoPeriod` one-off payment due in that week, silently changing its spread divisor.

**Suggested fix (`README.md` / `run_model.mjs`):**  
Either note in `README.md` that callers testing the alternative uprating reading should pass `spread_limit_pence` explicitly on `NoPeriod` payments, or allow `limit_changes` to specify which reading is used rather than overloading `from_week`.

---

## 4. `app_scam_reimbursement` (Faster Payments APP Scams)

### 4.1 Check whether excluded payments should extend the 13-month reporting clock

**Problem:**  
In `rules/app_scam_reimbursement/MODEL.bend`, `in_time` computes `last_of` across **all** payments in `payments` before checking whether each payment is excluded under Rule 3.11(2)–(5) (e.g., private civil dispute, unlawful purpose, party to the fraud):

```bend
def in_time(reported: Date, payments: +List) -> Bool:
  match payments:
    case Nil{}:
      False{}
    case p <> rest:
      within(reported, last_of(rest, made_on(p)))
```

If a claim contains:
- Payment 1: genuine scam payment made **15 months** before `reported`, and
- Payment 2: private civil dispute or unlawful-purpose payment made **2 months** before `reported`,

`in_time` currently treats the entire claim as timely, making Payment 1 reimbursable.

**Suggested improvement:**  
Check whether Pay.UK Rule 3.11(6) ("final FPS APP scam payment of the claim") includes payments refused under 3.11(2)–(5) or only qualifying APP scam payments.
- If the current reading is intentional, add it to `README.md#readings-taken-and-the-other-readings`.
- If excluded payments should not extend the clock, filter `payments` by the non-timing eligibility criteria (e.g., not `dispute`, `unlawful`, `party`, `dishonest`, `before_the_start`) before computing `last_of`.

---

## 5. Cross-Repository & Governance Improvements

### 5.1 Distinguish universal theorems from proved worked cases in summary tables

**Observation:**  
In `LAWS.bend` (for example in `carers_allowance_earnings`), the headline count ("54 claims proved") combines:
- **Universally quantified theorems** (e.g., `worse_off_exactly_when`, `one_period_is_all_or_nothing`, `leaving_a_week_out_never_lowers_the_average`), and
- **Ground-term witnesses** with no quantifiers (e.g., `the_bonus_apart_catches_one_week`, `ten_weeks_in_fives`).

While the per-rule READMEs are transparent about this, formal-methods reviewers often scrutinize headline theorem counts.

**Suggested improvement:**  
Split the count in the root `README.md` table and on the website, e.g.:
- `42 universal claims + 12 proved cases` (instead of `54 claims proved`).

This keeps the presentation bulletproof against pedantic criticism.

---

### 5.2 Prioritize one external domain-expert review

**Observation:**  
All five rules currently carry `status: "proved"` (*"Not yet read by a lawyer / welfare adviser / payments specialist"*). The architecture already makes review low-friction because every interpretative choice is isolated in plain English in each rule's `README.md`.

**Suggested next step:**  
Before adding a sixth rule from `WISHLIST.md`, getting a single external specialist (e.g., a welfare rights adviser from CPAG/Carers UK for `carers_allowance_earnings`, or an IP solicitor for `cdpa_duration`) to review the plain-English readings list and flip one rule to `status: "reviewed"` will validate the end-to-end human-in-the-loop workflow and significantly raise external trust in the library.
