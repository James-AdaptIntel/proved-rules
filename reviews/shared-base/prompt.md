You are an independent reviewer with expertise in proof assistants, dependently typed languages, mutation testing and Python tooling. Please audit one change to an open library of UK rules ("The Rules"). Each rule is a small model written in Bend 2 (`MODEL.bend`), with claims about it (`LAWS.bend`) proved in `PROOF.bend`. `bend PROOF.bend` checks the proofs, and `bend PROOF.bend --verdict` rechecks them with a Lean-proven kernel. Each rule also lists planted mistakes in `mistakes.py`. `mutation_check.py` plants each one in a copy of the rule and shows that the claim it names stops being provable and that a worked example changes. `check.py` runs all of this for every rule, and GitHub runs `check.py` once per rule.

## The change

Until now each rule mostly started from scratch. Three rules carried their own copy of a library of arithmetic lemmas (`NAT.bend`), one rule had a `BOOL.bend`, and five rules each defined the same `Date` type and their own date functions. The change:

1. creates a top-level folder `base/` (beside `rules/`, not under it, because `check.py` and CI treat every folder under `rules/` as a rule), holding:
   - `NAT.bend`, the union of the three lemma libraries, and `BOOL.bend`;
   - `DATE.bend`, one `Date` type with the calendar, weekday, order and business-day functions;
   - claims about `DATE.bend` (`LAWS.bend`), their proofs (`PROOF.bend`) and planted mistakes (`mistakes.py`);
2. moves the rules `app_scam_deadlines`, `app_scam_reimbursement`, `app_scam_scope`, `section_75_cca` and `chaps_scam_reimbursement` onto `base/DATE.bend`, and every rule except `motor_finance_redress` onto `base/NAT.bend` and `base/BOOL.bend`, deleting the per-rule copies (`motor_finance_redress` is being edited elsewhere and moves later);
3. teaches `check.py`, `mutation_check.py` and the GitHub workflow about `base/`. A rule may now plant a mistake in `base/DATE.bend` when its claim depends on a shared definition.

Two lemmas had the same name with different statements. `Bool.or_absorbs` was split, with the guarded one renamed `Bool.or_absorbs_guarded`. For `Nat.le_add_left_self`, one version was kept. All other lemmas with the same name had identical statements and were merged.

The author reports that every rule passes `check.py` (including the Lean recheck), that every planted mistake is caught (base 19 of 19; the rules' counts are unchanged from before), and that the npm package tests and Python tests pass. The compiled modules and their hashes were rebuilt and are left out of the packet.

## The packet
1. `DIFF.patch`: the whole change, except the compiled `.mjs` modules, their `.sha256` files and the new `base/` folder. Deleted files appear in full as removals.
2. `BASE.txt`: every file of the new `base/` folder.

Every point you raise will be checked by the author, by running it or by reading the code, so be specific. Name the file and the line or definition, and give a concrete case (an input, a planted mistake, a repository state) that shows the problem. You cannot run anything. Where you rely on memory of how Bend 2 behaves, say so and say how sure you are.

## What to check

A. **Did any claim change its meaning?** Apart from names (`M.Date` becoming `D.Date`, `M.before` becoming `D.days_before_month`, and so on), each rule's claims in `LAWS.bend` should say exactly what they said before. Look for any claim that became weaker, gained a hypothesis or lost a case.

B. **The merged lemma libraries.** Can two lemmas from different rules, merged under one name, differ in a way that matters (argument order, implicit arguments, `+` markers)? Is the `Nat.le_add_left_self` choice safe for every proof that used the other version?

C. **The date model.** Is anything in `base/DATE.bend` wrong as a calendar: leap years (including 2100 and 2000), month lengths, weekdays, the day after the last day of a month or year, the ordering? Do the claims in `base/LAWS.bend` pin these down, or could a wrong calendar still pass every claim? Name a mistake that would survive.

D. **The checking code.** In `mutation_check.py`, a mistake may be planted in the rule's `MODEL.bend` or in `base/DATE.bend` (`homes()`, `plant()`). Can a mistake planted in `base/DATE.bend` be "caught" for the wrong reason, or leak into another rule's run? Can the copy of `base/` used for one rule's run differ from the one the rule really imports? In `check.py`, can a rule's `.sha256` now name a file that lets a stale module pass? Is `base` checked on GitHub with the same strength as a rule?

E. **What can break later.** A change to `base/DATE.bend` now affects five rules. Is there anything that would let one of them go stale without a check failing?

F. **What to delete or simplify.** Anything in the change that is not needed, or that could be simpler.
