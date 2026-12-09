Here is a review of `rules/carers_allowance_earnings` at commit `ae4c6c14` (cross-checked against all 16 entries in `challenges.json` so nothing already logged is repeated).

As before, the core regulatory modelling and exact-fraction arithmetic (`Amount.add` with `common` / GCD) are very solid. The issues below are concrete bugs, validation gaps, and inconsistencies found in `MODEL.bend`, the compiled `carers_allowance_earnings.mjs`, `run_model.mjs`, `rule.json`, and the `#carers` section of `/the-rules`.

---

### 1. Real Bugs

#### 1.1 `whole()` in `MODEL.bend` is $O(\text{pence})$ and blows the stack on small `spread_limit_pence`
In `MODEL.bend`:
```bend
def whole(pence: Nat, +limit: Nat, room: Nat) -> Nat:
  match pence room:
    case 0n _:
      0n
    case 1n+p 0n:
      1n+whole(p, limit, limit)
    case 1n+p 1n+r:
      whole(p, limit, r)
```
In the compiled `carers_allowance_earnings.mjs`, Bend compiles the `1n+r` branch into a `for (;;)` loop, **but** the `case 1n+p 0n` branch (`1n+whole(...)`) is not tail-recursive and compiles to a recursive call:
```js
if (_room_0 == 0) {
  return nat_chk($$whole(_p_0, _limit_0, _limit_0) + 1);
}
```
This creates two real runtime failure modes for `period: "none"` payments:
1. **Stack overflow on small/zero `limit_pence` or `spread_limit_pence`:** `rule.json` allows `limit_pence: 0` and `spread_limit_pence: 0`. Passing `spread_limit_pence: 0` with a £200 bonus (`pence: 20000`) triggers 20,000 nested calls to `$$whole` and crashes with `RangeError: Maximum call stack size exceeded` (which `lib/envelope.mjs` turns into a misleading *"too many weeks or items"* error).
2. **Event-loop hang on large one-offs:** Even at the £204 limit, `whole` decrements `pence` by 1 per loop iteration. A large `period: "none"` payment (e.g., £10,000,000 = `1_000_000_000` pence) runs a 1-billion-iteration loop.

**Fix:** Replace `whole(pence, limit, limit)` with `Nat.div(pence, 1n+limit)` (which compiles to `Math.trunc(a / b)` in $O(1)$ time and $O(1)$ stack, matching how `app_scam_reimbursement` already uses `Nat.div`).

---

#### 1.2 `limit_changes` entries are validated lazily and incompletely in `run_model.mjs`
In `run_model.mjs`:
```js
const changes = [...(input.limit_changes ?? [])].sort((a, b) => a.from_week - b.from_week);
const limitIn = week =>
  changes.reduce((l, c) => (week >= c.from_week ? whole(c.limit_pence, 'limit_changes') : l), limit);
```
Three issues here:
- **Future changes are never validated:** `whole(c.limit_pence, ...)` only runs if some `week` satisfies `week >= c.from_week`. Calling `assess()` directly with `weeks: 5` and `limit_changes: [{ from_week: 99, limit_pence: -500 }]` silently succeeds without throwing.
- **`from_week` is never validated in `run_model.mjs`:** Non-integer or non-numeric `from_week` values aren't checked by `whole()` when `assess()` is called directly.
- **`rule.json` has no `minimum` on `limit_changes[].from_week`:** Unlike every other week field in `rule.json`, `from_week` has only `"type": "integer"`, allowing `from_week: 0` or negative numbers to silently override `limit_pence` from week 0 onward.

**Fix:** Validate every entry in `input.limit_changes` upfront (confirming `limit_changes` is an array, `c.from_week` is a whole integer — with `"minimum": 1` in `rule.json` unless `0` is intentionally supported — and `whole(c.limit_pence, 'limit_changes.limit_pence')`).

---

### 2. Input Validation & Schema Gaps (`run_model.mjs` vs `rule.json`)

The three scam rules you built later are noticeably stricter in their wrappers and schemas than `carers_allowance_earnings`. Bringing `carers_allowance_earnings` up to the same standard closes several gaps:

1. **Contradiction on `next` when `period: "none"` (and other unused fields):**
   `rule.json` states for `pays[].next`: *"Required for every period except `"none"`, where it must be left out."* However, `run_model.mjs` does:
   ```js
   next: p.period === 'none' ? due : whole(p.next, 'next', due + 1),
   ```
   so passing `next` on a `"none"` payment is silently ignored rather than refused (same for `days` on non-`"days"`, and `spread_limit_pence` / `least_weeks` on non-`"none"`). If you want `rule.json` and `run_model.mjs` to match, explicitly refuse `next !== undefined` when `period === 'none'` (and similarly for mismatched period fields).
2. **No upper bounds on `weeks`, `pays.length`, or `pence`:**
   - `carers_allowance_earnings.mjs` builds the week list with non-tail-recursive `$blank(_weeks_0)` and `$place(...)`. Passing `weeks: 10000` (valid under `rule.json`) blows the JavaScript call stack.
   - `whole()` allows any safe integer up to $2^{53} - 1$, whereas Bend's `Nat` overflows at $2^{48} - 1$ (`281474976710655`). Unlike `app_scam_reimbursement` (which caps amounts at `281474976710655` and arrays at `1000` in both `run_model.mjs` and `rule.json`), `carers_allowance_earnings` has no `maximum` or `maxItems` in `rule.json` and no cap in `run_model.mjs`.
3. **No unknown-key rejection when `assess()` is imported directly:**
   `index.mjs` and `browser.mjs` enforce `additionalProperties: false` via `lib/schema.mjs`, so typos like `limit_pences` are caught there, but `run_model.mjs` itself doesn't have the `only()` helper that the scam wrappers use.
4. **`"applies_in": null` in `rule.json`:**
   Every scam rule populates `applies_in` with a plain-English jurisdiction string, whereas `carers_allowance_earnings/rule.json` leaves it `null`. Since `/the-rules#carers` explicitly states *"It covers employed work in England and Wales from April 2015"* and excludes Scotland's Carer Support Payment, setting `applies_in` to `"England and Wales"` (or noting the parallel NI regulations) gives AI assistants and callers the right geographic guardrail automatically.

---

### 3. Minor Edge Cases & Consistency

- **`apply_weeks` running past `weeks`:** `run_model.mjs` refuses `from_week + weeks > input.weeks` and `apply_from_week >= input.weeks`, but allows `apply_from_week + apply_weeks > input.weeks` and lets `overwrite` silently truncate at `weeks`. Either refusing it (for symmetry with `from_week + weeks`) or noting the truncation in `rule.json` avoids surprises.
- **Duplicate `permitted()` evaluation in `run_model.mjs`:**
  ```js
  const used = steps.length > 0 && model['permitted'](facts, list(steps), before);
  const after = model['averaged'](facts, list(steps), list(absent), before);
  ```
  `averaged` calls `permitted` (and therefore `changes(before)`) a second time. Passing `used` into `model['averaged_if'](used, ...)` avoids the duplicate scan, or you can keep `averaged` if you prefer the wrapper to call the exact top-level function named in `LAWS.bend` (as you chose in Challenge 22 of `app_scam_deadlines`).
- **Stale counts on `/the-rules#carers`:** As noted in the previous message, the `#carers` section on the live site still says *"54 claims about the rule are proved"* and *"71 cases were worked out by hand"*, whereas the summary card and repository are now at **58 claims** and **78 worked examples**.

If you want me to check `cdpa_duration` next (or the client-side calculator JS on `/the-rules#carers`), just say the word.
