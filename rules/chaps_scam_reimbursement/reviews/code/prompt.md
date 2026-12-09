You are an independent code auditor with expertise in JavaScript, Python test design and formal methods. You are auditing the code of a finished piece of work: a machine-checked model, written in Bend 2, of the reimbursement arithmetic for CHAPS APP scam claims. It is a thin layer over a Faster Payments model in a neighbouring folder (audited separately), with a JavaScript wrapper, tests and a check that plants mistakes. It will be published in an open library whose rules people and AI assistants call through `run(facts)`. A separate review is checking the reading of the rules against the sources; you are checking the code. Every finding will be checked by the author by running it, so be specific: give the input, what the code returns and what it should return.

## The packet
1. `MODEL.bend`: the CHAPS layer. Line numbers are shown. It imports `../app_scam_reimbursement/MODEL.bend` as `F`.
2. `LAWS.bend`: the 41 claims.
3. `PROOF.bend`: the proofs; they cite the Faster Payments folder's laws (`FL.`), helper laws (`FP.`) and arithmetic (`N.`), which are not included.
4. `FPS_MODEL.bend`: the Faster Payments model. Line numbers are shown.
5. `run_model.mjs`: the hand-written wrapper. The built module `chaps_scam_reimbursement.mjs` (generated, not included) holds this layer's functions under their own names and the Faster Payments model's under keys beginning `../app_scam_reimbursement/MODEL:`; the wrapper's `model` proxy looks a name up in both.
6. `rule.json`: the description, with the input and output shapes.
7. `examples.json`: 22 worked examples (compact JSON).
8. `test_model.py`: the pytest file. It began as a copy of the Faster Payments rule's test file.
9. `mutation_check.py`: plants 15 mistakes in copies of this layer.
10. `build.sh` and the `.sha256` record (three lines: this model, the built module, and the Faster Payments model it was built with).
11. `README.md`: the plain-words page, for what the code is said to do.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **The wrapper, `run_model.mjs`.** Any input for which it returns a wrong answer, an answer where it should refuse, or a refusal where it should answer. In particular the `model` proxy (can a name resolve to the wrong function, or a caller's key reach it?), money recovered after the victim was paid (the refusal below the required reimbursement, the one receiving firm rule, the three figures), and anything carried over from the Faster Payments wrapper that is wrong for CHAPS (messages, clause numbers, names).

B. **The layer against the Faster Payments model.** `plain` clears three findings before calling F's functions, while `lifted`, `barred` and `in_time` are worked from the original payments. Trace `sent`, `payment_grounds`, `payments_reimbursable`, `not_reimbursable`, `to_victim`, `firms_owe` and the linked-claim functions: is there any place where a cleared finding is read when the original was wanted, or the original when the cleared one was wanted?

C. **The wrapper against `rule.json`.** Anything the input or output shape promises that the wrapper does not do, or the reverse. Any description left over from the Faster Payments rule that is untrue for CHAPS.

D. **Tests that prove less than they claim.** For each test in `test_model.py`: does it test what its name and docstring say? Is `_by_hand` an independent statement of the CHAPS arithmetic, or does it share a mistake with the model? Does `test_beside_the_faster_payments_rule` really check what the README says of it? Which behaviours have no test?

E. **The planted-mistakes check.** For each of the 15 mutants, say whether the claim it names is really made false by the mistake (give a counter-case in a line). Name any important kind of mistake in this layer that is not planted. The check copies the neighbouring folder's `.bend` files beside each mutant: can that make it pass when it should fail?

F. **Build and supply.** The module is built from two models in two folders. Can the published module differ from either source without a check failing (for example if the Faster Payments model changes and only its own folder is rebuilt)?

G. **The examples.** Recompute at least twelve cases in `examples.json` and report any expected value that is wrong or any `working` text that does not match its numbers.

H. **Anything private or out of place.** Names of people, email addresses, local file paths, secrets, or mentions of how the files were produced, anywhere in the packet.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the code gives a wrong result or a check can pass when it should fail; gap: something material is untested or unstated; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact code and a concrete input with the result), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually traced). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 before
the changes made after this review.]
