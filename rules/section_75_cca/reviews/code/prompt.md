You are an independent code auditor with expertise in JavaScript, Python test design and formal methods. You are auditing the code of a finished piece of work: a machine-checked model, written in Bend 2, of sections 75 and 75A of the Consumer Credit Act 1974 (whether the lender is liable alongside the supplier for one purchase paid for with credit), with a JavaScript wrapper, tests and a check that plants mistakes. It will be published in an open library whose rules people and AI assistants call through `run(facts)`. A separate review checks the reading of the Act against the sources; you are checking the code. Every finding will be checked by the author by running it, so be specific: give the input, what the code returns and what it should return.

## The packet
1. `MODEL.bend`: the rule. Line numbers are shown. A sum of money is whole thousands of pounds, pounds and pence.
2. `LAWS.bend`: the 103 claims.
3. `PROOF.bend`: the proofs. `N.` names are Boolean and order lemmas from a neighbouring folder, not included.
4. `section_75_cca.mjs`: the JavaScript module the Bend compiler emits from `MODEL.bend` (generated).
5. `run_model.mjs`: the hand-written wrapper. `run(facts)` is what callers use.
6. `rule.json`: the description, with the input and output shapes.
7. `examples.json`: worked examples (compact JSON).
8. `test_model.py`: the pytest file, which holds a second working of the rule in Python.
9. `mistakes.py` and `mutation_check.py`: the planted mistakes and the program that plants them.
10. `build.sh` and the `.sha256` record.
11. `README.md`: the plain-words page, for what the code is said to do.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access.

## What to audit

A. **The wrapper, `run_model.mjs`.** Any input for which it returns a wrong answer, an answer where it should refuse, or a refusal where it should answer. Cover: date parsing, the splitting of pence into the model's sum (including very large sums and the edges of each limit), wrong types, null, unknown keys, prototype keys, arrays where objects are expected, sparse arrays, optional facts left out, and anything it works out itself instead of asking the model.

B. **The model.** `before`, `more`, the dates, the section 12 functions, `charge_card`, the grounds, `renovation_agreement`, `condition_met`, `route_of`: any input where the result is not what the comments say.

C. **The wrapper against `rule.json`.** Anything the input or output shape promises that the wrapper does not do, or the reverse.

D. **Tests that prove less than they claim.** For each test in `test_model.py`: does it test what its name and docstring say? Is the second working independent, or could it share a mistake with the model? What input class is never generated?

E. **The planted mistakes.** For each, say whether the claim it names is really made false by the mistake (give a counter-case in a line) or whether the proofs would be refused only because a proof's wording stopped fitting. Name any important kind of mistake that is not planted and would pass.

F. **The claims.** Without re-verifying proofs: is any claim vacuous, or true of almost any model, so that it adds nothing? Is there a wrong model that satisfies every claim? Give it. Which properties would a careful reader expect that are absent?

G. **The examples.** Work at least twelve cases of `examples.json` by hand and report any expected value that is wrong or any `working` text that does not match its facts.

H. **Build and supply, and anything private or out of place.** Anything that would let the published module differ from `MODEL.bend` without a check failing. Names of people, email addresses, local file paths, secrets, or mentions of how the files were produced, anywhere in the packet.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the code gives a wrong result or a check can pass when it should fail; gap: something material is untested or unstated; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact code and a concrete input with the result), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually traced). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 before the changes made after this review.]
