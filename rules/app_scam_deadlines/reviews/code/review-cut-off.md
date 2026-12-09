## Findings

### 1. Mutant 19 does not make its named claim false
- **Severity:** error
- **Where:** `mutation_check.py`, lines 135–140; `LAWS.bend`, `the_day_found_is_the_one_wanted`
- **Finding:** Mutant 19 (`"a day that counts passed over"`) replaces `after(nth(rest, 1n+others))` with `after(nth(rest, 2n+others))` and names `the_day_found_
