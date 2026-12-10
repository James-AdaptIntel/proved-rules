### A. Did any claim change its meaning?

No. Across all five rules moved onto `base/DATE.bend` (`app_scam_deadlines`, `app_scam_reimbursement`, `app_scam_scope`, `chaps_scam_reimbursement`, `section_75_cca`), every claim in `LAWS.bend` has the same meaning as before:

- In `app_scam_reimbursement`, `app_scam_scope`, and `chaps_scam_reimbursement`, only the `Date` type qualifier changed (`M.Date` / `F.Date` → `D.Date`).
- In `app_scam_deadlines`, the moved definitions in `base/DATE.bend` (`Date`, `next`, `shift`, `leap`, `february`, `from_zero`, `month_length`, `days_before_month`, `year_shift`, `eve`, `weekday`, `roll`, `tomorrow`, `ahead`, `same`, `earlier`, `no_later`, `weekend`, `listed`, `business`, `after`, `nth`) are identical to the removed definitions in `rules/app_scam_deadlines/MODEL.bend`.
- In `section_75_cca`, `M.before(a, b)` became `D.earlier(a, b)` (identical definition), and `on_or_after(a, b)` (`Bool.not(before(a, b))`) became `D.no_later(b, a)` (`Bool.not(D.earlier(a, b))`), which is definitionally identical.

---

### B. The merged lemma libraries

- **`Nat.le_add_left_self` is safe.** In `base/NAT.bend`, `Nat.le_add_left` is the 4-argument form (`c <= d -> c <= b + d`) and `Nat.le_add_left_self` is the 2-argument form (`m <= k + m`). The only call site of the 2-argument form in the diff (`rules/cdpa_duration/PROOF.bend`, lines 1031 and 1036) was updated to `N.Nat.le_add_left_self(70n, made)`.
- **Duplicate lemmas survived the merge:**
  - `base/BOOL.bend`: `Bool.or_swap` (lines 118–133) and `Bool.or_left_swap` (lines 176–191) state the exact same theorem, differing only in `+` markers on `a, b, c`.
  - `base/NAT.bend`: `Nat.min_le_l` (line 369) and `Nat.min_le_left` (line 649) are identical; `Nat.min_le_r` (line 382) and `Nat.min_le_right` (line 634) are identical.
- **Rule-specific lemma in `base/BOOL.bend`:** `Bool.or_absorbs_guarded` (lines 157–174) is only used by `rules/app_scam_scope/PROOF.bend` (line 739) and its comment still refers to "in scope or reimbursable, a payment". That contradicts the stated policy in `base/BOOL.bend` and `CONTRIBUTING.md` ("A lemma is added here only when two rules need it").

---

### C. The date model

`base/DATE.bend` is correct as a Gregorian calendar (from 2000 onward for `weekday`, and for both full years and years-from-2000 for `leap`, `month_length`, `tomorrow`, and `earlier`). Leap years (`2000`, `2024`, `2100`, `2400`), month lengths, `eve(0n) = 4n` (Friday 31 Dec 1999), and rollover at month/year boundaries are all right.

However, **`base/LAWS.bend` does not pin down all of `base/DATE.bend`**. Mistakes that would pass `python3 check.py base`:

1. **Zero coverage of business-day and search functions:** `base/DATE.bend` defines `same`, `weekend`, `listed`, `business`, `after`, and `nth`, but **none of them appear in `base/LAWS.bend` or `base/mistakes.py`**. Replacing `def weekend(weekday: Nat) -> Bool:` with `False{}` (or `Nat.is_le(6n, weekday)` so Saturday is a business day), or replacing `def nth(...)` with `0n`, would pass every claim in `base/LAWS.bend`. (They are currently only checked indirectly by `rules/app_scam_deadlines`.)
2. **Leap-year rule only pinned at 9 points:** `base/LAWS.bend` tests `D.leap` on `0n, 24n, 25n, 28n, 100n, 400n, 2024n, 2100n, 2400n`. A broken `leap` that returns `True{}` for `200n` (2200), or swaps `20n` (2020) and `21n` (2021) so the leap-year count before 2024 is unchanged, would pass every claim in `base/LAWS.bend`.
3. **Non-February month lengths in leap years:** `base/LAWS.bend` only checks `D.month_length(m, False{})` for months 0–11 and `D.month_length(1n, True{})`. Swapping e.g. April to 31 and May to 30 when `leap == True{}` still sums to 366 days and passes every claim in `base/LAWS.bend`.

---

### D. The checking code

1. **`base/NAT.bend` and `base/BOOL.bend` are not Lean-rechecked (`--verdict`) on their own.**
   In `check.py`, `lemmas_hold(base)` (lines 324–330) runs `bend BOOL.bend` and `bend NAT.bend` without `--verdict`, and `base_steps` (lines 347–348) only passes `--verdict` to `bend PROOF.bend`. Any lemma in `base/NAT.bend` or `base/BOOL.bend` that `base/PROOF.bend` does not use (e.g. `Nat.div_mod`, `Nat.one_quotient`) is never rechecked by the Lean kernel during `check.py base` (assuming Bend 2's `--verdict` only checks definitions reachable from the target file; I am moderately sure of this, and the comment in `lemmas_hold` — "so that a lemma no proof uses is checked too" — implies the same). Fix: when `verdict` is `True`, run `["bend", name, "--verdict"]` in `lemmas_hold` (or add a verdict step for them).
2. **`mutation_check.py:copy()` hardcodes `ROOT / "base"` instead of `rule.parent.parent / "base"`.**
   In `mutation_check.py` line 262:
   ```python
   shared = ROOT / "base" if not is_base(rule) else rule
   ```
   Meanwhile `homes(folder)` (line 280) looks at `folder.parent.parent / "base" / "DATE.bend"`. For rules inside `ROOT / "rules"`, both point to the same directory. For any out-of-tree rule or test fixture in `tmp_path`, `copy()` silently copies the real repository's `ROOT / "base"` rather than the `base/` beside `rule.parent`. Changing line 262 to `rule.parent.parent / "base" if not is_base(rule) else rule` makes `copy()` and `homes()` consistent.
3. **Isolation and `.sha256` checks look sound:**
   - Planted mistakes in `base/DATE.bend` cannot leak between rules because `try_mistake` copies `base/` into a fresh `TemporaryDirectory` per mutant and mutates `scratch / "base" / "DATE.bend"`.
   - `check.py:module_is_current()` still rebuilds `MODEL.bend` in a temp dir and diffs the `.mjs` output, so a `.sha256` file naming a `base/` file cannot let a stale `.mjs` pass `check.py`.
   - `.github/workflows/check.yml` runs `python check.py base --no-library` as its own matrix job, with the same strength as a rule except for point 1 above (and the intentional absence of `examples.json` / `.mjs`).

---

### E. What can break later

- **Local edits to `base/DATE.bend` leaving rule `.mjs` modules stale:** `CONTRIBUTING.md` and `STARTER_PROMPT.md` tell contributors to run `python3 check.py base` after changing `base/`. That does not check whether the five rules importing `base/DATE.bend` have stale `.mjs` / `.sha256` files or broken `mistakes.py` snippets. CI will catch it, so it won't merge silently, but updating the docs to note that changes to `base/DATE.bend` require rebuilding/checking dependent rules would prevent surprises.
- **Fragile `mistakes.py` coupling:** Because rules can now plant text-replacement mistakes into `base/DATE.bend`, reformatting or refactoring `base/DATE.bend` can break `mutation_check.py` for dependent rules (caught by CI).

---

### F. What to delete or simplify

1. **Remove duplicate lemmas:**
   - Delete `Bool.or_left_swap` from `base/BOOL.bend` and use `B.Bool.or_swap` in `rules/cdpa_duration/PROOF.bend` (lines 409, 428, 540).
   - Delete `Nat.min_le_left` and `Nat.min_le_right` from `base/NAT.bend` (keeping `Nat.min_le_l` and `Nat.min_le_r`).
2. **Move `Bool.or_absorbs_guarded` back to `rules/app_scam_scope/PROOF.bend`**, since it is rule-specific and only used there.
3. **Remove leftover merge comments:**
   - `base/BOOL.bend` lines 74–75 (`# Addition\n# --------`).
   - `base/NAT.bend` lines 696–697 (`# The calendar\n# ------------`) and lines 736–737 (`# Dates and sums\n# --------------`).
   - `base/DATE.bend` lines 201–202 (duplicate `# -------------` under `# Business days`).
4. **Deduplicate calendar proofs in `rules/app_scam_deadlines/PROOF.bend`:** `app_scam_deadlines/PROOF.bend` still carries its own ~150-line copy of `every_month_has_a_day`, `a_year_moves_the_day_on`, `the_next_day.either`, `the_next_day.is_a_day`, etc., which are now proved in `base/PROOF.bend`. Importing `../../base/PROOF.bend` (or `base/LAWS.bend`) would avoid maintaining two copies.

<!-- model google/gemini-4-neon, tokens 228169 in / 10101 out, cost $0.836022 -->
