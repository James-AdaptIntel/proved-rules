You are an independent code auditor with expertise in JavaScript, Python test design and formal methods. You are auditing the code of a finished piece of work: a machine-checked model, written in Bend 2, of the time limits for reimbursing a Faster Payments APP scam (five business days, stopping the clock, the 35 business day limit, the receiving firm's five business days), with a JavaScript wrapper, tests and a check that plants mistakes. The caller supplies the bank holidays. It will be published in an open library whose rules people and AI assistants call through `run(facts)`. A separate review is checking the reading of the rules against the sources; you are checking the code. Every finding will be checked by the author by running it, so be specific: give the input, what the code returns and what it should return.

## The packet
1. `MODEL.bend`: the rule. Line numbers are shown. Years are counted from 2000.
2. `LAWS.bend`: the 44 claims.
3. `PROOF.bend`: the proofs. `N.` names are arithmetic lemmas from a neighbouring folder, not included.
4. `app_scam_deadlines.mjs`: the JavaScript module the Bend compiler emits from `MODEL.bend` (generated).
5. `run_model.mjs`: the hand-written wrapper. `run(facts)` is what callers use.
6. `rule.json`: the description, with the input and output shapes.
7. `examples.json`: 23 worked examples (compact JSON).
8. `test_model.py`: the pytest file.
9. `mutation_check.py`: plants 29 mistakes in copies of the model.
10. `build.sh` and the `.sha256` record.
11. `README.md`: the plain-words page, for what the code is said to do.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **The wrapper, `run_model.mjs`.** Any input for which it returns a wrong answer, an answer where it should refuse, or a refusal where it should answer. Cover: date parsing (formats, impossible days, 29 February, years outside the range, anything that depends on the local time zone or on JavaScript's `Date`), the conversion of years to and from the model's count from 2000, the conversion of a number of days back to a date (including across year ends and past 2199), duplicate and unsorted bank holidays, requests before the report or answered before they were sent, a request with no answer, a `paid_on` or contribution before the report, unknown keys, wrong types, very long lists, and the case where no 35th business day is found.

B. **The model.** `flags`, `nth`, `after`, `close_days`, `pay_days`, `either`, `limit_days`, `contribution_days`, `in_time`: any input where the result is not what the comments say, any off-by-one between a count of days and a date, any place where 0 (no day found) could be taken for a day. Recursion depth in the built module for the longest count.

C. **The wrapper against `rule.json`.** Anything the input or output shape promises that the wrapper does not do, or the reverse.

D. **Tests that prove less than they claim.** For each test in `test_model.py`: does it test what its name and docstring say? Is `_by_hand` an independent statement of the arithmetic, or could it share a mistake with the model (in particular about the day of the request and the day of the answer, which is a reading and not a calculation)? Do the random claims reach long pauses, parallel requests, and the case where the 35th business day is the limit? Which behaviours have no test?

E. **The planted-mistakes check.** For each of the 29 mutants, say whether the claim it names is really made false by the mistake (give a counter-case in a line) or whether the proofs would be refused only because a proof's wording stopped fitting. Name any important kind of mistake that is not planted.

F. **Laws.** Without re-verifying proofs: is any law vacuous, or trivially true of any model, so that it adds nothing? Which properties a careful reader would expect (for example that stopping the clock never brings the limit forward) are absent, and is that said in the README?

G. **The examples.** Recount at least twelve cases in `examples.json` and report any expected value that is wrong or any `working` text that does not match its dates.

H. **Build and supply, and anything private or out of place.** Anything that would let the published module differ from `MODEL.bend` without a check failing. Names of people, email addresses, local file paths, secrets, or mentions of how the files were produced, anywhere in the packet.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the code gives a wrong result or a check can pass when it should fail; gap: something material is untested or unstated; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact code and a concrete input with the result), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually traced). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 before
the changes made after this review.]
