You are an independent code auditor with expertise in JavaScript, Python test design and formal methods. You are auditing the code of a finished piece of work: a machine-checked model, written in Bend 2, of which payments of a Faster Payments APP scam claim are reimbursable, how much the sending firm must pay the victim and how much each receiving firm owes, with linked claims and recovered money, a JavaScript wrapper, tests, a check that plants mistakes, and a script that checks quotations against their sources. An earlier version of this code was audited before; it has since been reworked and enlarged, and this is the first audit of the code as it now stands. It will be published in an open library whose rules people and AI assistants call through `run(facts)`. A separate review is checking the reading of the rules against the sources; you are checking the code. Every finding will be checked by the author by running it, so be specific: give the input, what the code returns and what it should return.

## The packet
1. `MODEL.bend`: the rule. Line numbers are shown.
2. `LAWS.bend`: the 155 claims. `PROOF.bend` and `NAT.bend` (the proofs and arithmetic lemmas) are not included.
3. `app_scam_reimbursement.mjs`: the JavaScript module the Bend compiler emits from `MODEL.bend` (generated). Natural numbers become JavaScript numbers; `nat_in` checks arguments on the way in, `nat_chk` throws when a result leaves the range of exact integers.
4. `run_model.mjs`: the hand-written wrapper. `run(facts)` is what callers use.
5. `rule.json`: the description, with the input and output shapes callers are shown.
6. `examples.json`: 69 worked examples (compact JSON).
7. `test_model.py`: the pytest file.
8. `mutation_check.py`: plants 63 mistakes in copies of the model; each must leave a well-formed model, be refused by the proofs and change a worked example, and each names a claim it is said to make false.
9. `build.sh` and the `.sha256` record.
10. `check_quotations.py`: checks every passage in double quotation marks in the rule's files against the source texts, and `sources.json`, the record it keeps.
11. `lib_schema.mjs`, `lib_examples.mjs`, `lib_check_rule.mjs`: the library's own checks that every rule must pass.
12. `README.md`: the plain-words page, for what the code is said to do.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **The wrapper, `run_model.mjs`.** Any input for which it returns a wrong answer, an answer where it should refuse, or a refusal where it should answer. Cover: validation of each field (missing, null, wrong type, negative, fractional, NaN, Infinity, numbers above 2^53, strings that look like numbers, dates that are not days of the calendar, dates in other formats), unknown keys, empty and very long lists, duplicate or odd firm labels (including `__proto__`, `constructor`, empty strings, labels differing only in case or spacing), the optional comparison figures, linked claims and recovered money.

B. **Dates.** The model works out the 13 months and 7 October 2024 itself. Find any pair of dates where the wrapper and model give a wrong answer: month ends, 29 February, the day itself, time zones (does anything use the local clock or `Date` in a way that depends on where it runs?), years far from now.

C. **Numbers.** Is there any input within what the wrapper accepts where the built module gives a wrong number and does not throw? Consider totals of long lists, `base * sent`, `2 * value`, truncated subtraction, division by zero when nothing was sent, and whether the stated size limit in `rule.json` and the README is right.

D. **The wrapper against `rule.json`.** Anything the input or output shape promises that the wrapper does not do, or the reverse.

E. **Tests that prove less than they claim.** For each test in `test_model.py`: does it test what its name and docstring say? Could it pass with the model broken (for example because the Python reference repeats the same mistake, because random cases never reach a branch, or because an assertion is vacuous)? Which behaviours of the wrapper have no test?

F. **The planted-mistakes check.** Read the 63 mutants against `MODEL.bend`. For at least twenty, chosen across the sections, say whether the claim named is really made false by the mistake (give a counter-case in a line) or whether the proofs would be refused only because a proof's wording stopped fitting. Name any important kind of mistake that is not planted. Could the check report a mistake as caught when it was not?

G. **The quotation checker.** Can `check_quotations.py` pass when a quotation is not in its source (normalisation too loose, ellipsis handling, a quotation split across files, very short quotations matching by chance)? Can a changed source go unnoticed? Anything unsafe in how it fetches or reads files?

H. **Build and supply.** Anything in `build.sh`, the hash check or the generated module that would let the published module differ from `MODEL.bend` without a check failing.

I. **Anything private or out of place.** Names of people, email addresses, local file paths, secrets, or mentions of how the files were produced, anywhere in the packet.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the code gives a wrong result or a check can pass when it should fail; gap: something material is untested or unstated; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact code and a concrete input with the result), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually traced). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 before
the changes made after this review.]
