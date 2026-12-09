You are an independent code auditor with expertise in JavaScript, Python test design and formal methods. You are auditing the code of a finished piece of work: a machine-checked model, written in Bend 2, of how much the sending firm must reimburse the victim of a Faster Payments APP scam and how much each receiving firm owes, with a JavaScript wrapper, tests and a check that plants mistakes. It will be published in an open library whose rules people and AI assistants call through `run(facts)`. A separate review is checking the reading of the rules against the sources; you are checking the code. Every finding will be checked by the author by running it, so be specific: give the input, what the code returns and what it should return.

## The packet
1. `MODEL.bend`: the rule. Line numbers are shown.
2. `LAWS.bend`: the 48 claims.
3. `PROOF.bend`: the proofs, including the helper laws they use. `NAT.bend` (general arithmetic lemmas, all proved) is not included. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel; do not try to re-verify proofs line by line. Do look for: a law whose hypotheses can never hold, a helper law that assumes what it should prove, anything marked unsafe or assumed.
4. `app_scam_reimbursement.mjs`: the JavaScript module the Bend compiler emits from `MODEL.bend` (generated; shown so you can see how numbers are handled). Natural numbers become JavaScript numbers; `nat_in` checks arguments on the way in, `nat_chk` throws the string `bend: a Nat past the largest immediate 2^48-1` when a result outgrows it, and `Nat.div` compiles to native whole-number division.
5. `run_model.mjs`: the hand-written wrapper. `run(facts)` is what callers use.
6. `rule.json`: the description, with the input and output shapes callers are shown.
7. `examples.json`: 30 worked examples with answers worked out by hand.
8. `test_model.py`: the pytest file.
9. `mutation_check.py`: plants 21 mistakes in copies of the model; each must leave a well-formed model, be refused by the proofs and change a worked example, and each names a claim it is said to make false.
10. `build.sh`: rebuilds the module and records its hash.
11. `lib_schema.mjs`, `lib_examples.mjs`, `lib_check_rule.mjs`: the library's own checks that every rule must pass (the small JSON-schema subset it supports, how worked examples are read, and the checks on `rule.json`).
12. `README.md`: the plain-words page, for what the code is said to do.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. You cannot run anything here; reason from the code.

## What to audit

A. **The wrapper, `run_model.mjs`.** Any input for which it returns a wrong answer, an answer where it should refuse, or a refusal where it should answer. Cover: validation of each field (missing, null, wrong type, negative, fractional, NaN, Infinity, numbers above 2^48 and up to 2^53, booleans given as strings or numbers, extra keys, an array with holes, a non-array); how the list is turned into the model's list and back; the order of the answers; the `catch` that turns a thrown string into a `RangeError` (can it hide a real error, or let a wrong answer through?); `receiving_firms_owe_total_pence`, the one figure the wrapper adds up itself, and the names in `grounds_for_refusal`, which the wrapper attaches (can either disagree with the model?); the command-line entry at the bottom (anything unsafe or surprising when the file is imported by a browser, by Node as a library, or run with a file argument).

B. **Numbers.** Is there any input within what the wrapper accepts where the built module gives a wrong number and does not throw? Consider `total` of a long list, `base * sent`, `2 * value`, `Nat.sub`, `Nat.min`, division by zero when nothing was sent, and whether every arithmetic result passes through `nat_chk`. The README states the limits under "What is left out" (a claim sent to one firm is answered at any size up to 281,474,976,710,655 pence; a claim spread over several firms is refused when what is shared multiplied by the amount sent to one of them passes that number, with thresholds of £331,147.03 and £331,537.07 at the figures on file). Is that the true condition, are the two thresholds right, and are there other ways to hit a limit? `MODEL.bend` works a contribution out two ways (`proportion`): is the choice between them (`Nat.is_eq(sent, 1n+v)`) right in the built module for every input?

C. **The wrapper against `rule.json`.** Anything the input or output shape in `rule.json` promises that the wrapper does not do, or the reverse (a field accepted but not described, a value the output shape forbids, `additionalProperties`, the `enum` of grounds and their order, `minItems`).

D. **The proved model against the built module.** The proofs are about Bend's own definitions; the built module uses native numbers and native division. What does `test_model.py` actually do to close that gap, and what does it leave open?

E. **Tests that prove less than they claim.** For each test in `test_model.py`: does it test what its name and docstring say? Could it pass with the model broken (for example because the Python reference repeats the same mistake, because random cases never reach a branch, or because a comparison is vacuous)? Does the random generator reach: a loss between the maximum excess and the maximum, an excess strictly between 0 and the maximum excess, a non-vulnerable victim with a loss above the maximum and a partial excess, several firms with an odd penny?

F. **The planted-mistakes check.** Read the 21 mutants against `MODEL.bend`. For each, is the claim it names really made false by the mistake (give a counter-case in a line), or would the proofs be refused only because a proof's wording stopped fitting? Which plausible mistakes are not planted? Would any listed mutant be caught only by the type checker and not by a law (so the check passes for the wrong reason)? Is there a mistake in `MODEL.bend` that no law in `LAWS.bend` and no example would catch? Name it and give the input that shows the difference.

G. **The examples.** Recompute at least fifteen cases in `examples.json` from the arithmetic in `MODEL.bend` and report any expected value that is wrong. Report any example whose `working` text does not match its numbers.

H. **Build and supply.** Anything in `build.sh`, the hash check or the generated module that would let the published module differ from `MODEL.bend` without a check failing.

I. **Anything private or out of place.** Names of people, email addresses, local file paths, secrets, or mentions of how the files were produced, anywhere in the packet.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the code gives a wrong result or a check can pass when it should fail; gap: something material is untested or unstated; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact code and a concrete input with the result), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually traced). No general praise and no summary of the material. Keep deliberation short and write the findings.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 after
the changes from the first review and before the changes from this one. In `README.md` the
tally of challenges was replaced by the words "(the tally is filled in when this review is
recorded)", which is what finding 7 refers to.]
