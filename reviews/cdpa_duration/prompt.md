You are an independent reviewer. You are auditing a small piece of work that claims to turn one section of United Kingdom statute into a machine-checked formal model. Your findings will each be checked by a person against the source, so a wrong or vague finding costs time. Say plainly when you are unsure.

## What the work is

Section 12 of the Copyright, Designs and Patents Act 1988 (duration of copyright in literary, dramatic, musical and artistic works) has been written as a small program in Bend 2, a dependently typed language. The packet below contains:

1. `STATUTE.txt`: the current text of section 12, copied from legislation.gov.uk on 8 December 2026. Treat this as the authority on the wording.
2. `README.md`: the plain-words page for a non-specialist reader. It quotes the statute, states 18 "laws" in plain words, lists the interpretive choices made, and gives worked examples.
3. `MODEL.bend`: the rule as a program (`duration(work, authors)`).
4. `LAWS.bend`: the laws as formal claims about the model. A `law` is a theorem statement. Each `for` line introduces a universally quantified variable; a `for h: {... == ... : T}` line is a hypothesis.
5. `PROOF.bend` and `NAT.bend`: proofs of every law and the arithmetic lemmas.
6. `examples.json`, `run_model.mjs`, `test_cdpa_duration_model.py`, `build.sh`: worked examples and the test harness.

The proofs have already been checked by the Bend checker and rechecked by its Lean-verified kernel, and both pass. Do not spend effort re-verifying proof steps. A proof that passes shows only that each law holds of the model. It does not show that the model matches the statute, that the laws say what the README claims they say, or that the laws are the important ones.

Bend 2 is a recent language and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so.

## What to look for

A. **Model against statute.** Any set of facts where `duration` gives an answer the statutory wording does not support, or where the wording covers a case the model cannot represent or silently mishandles. Work through the branches of `duration` and its helpers one at a time against subsections (2) to (8). Consider edge cases: an empty author list; all authors unidentified; a mix of identified and unidentified authors; an identity that becomes known in the last year of the period, or after it; `available` earlier than `made`; `known_from` earlier than `made`; a foreign work whose country of origin has fixed no term; a foreign work with a living author; a computer-generated foreign work.

B. **Laws against README.** For each of the 18 laws, does the formal statement in `LAWS.bend` say what the plain-words sentence in the README says? Look for hypotheses that make a law vacuous or much weaker than its sentence, laws restricted to a narrower case than the sentence admits (for example only United Kingdom works, or only a single author), and any plain-words claim with no formal counterpart.

C. **Missing laws.** Properties of section 12 that matter and are not stated, especially ones that would catch a plausible error in the model which the current laws would let through.

D. **Legal reading.** Assess each of the nine choices under "Which reading this takes", and the two "results a drafter might not expect" (laws 17 and 18). Are they fair readings of the wording? Is any of them clearly wrong, or contradicted by another provision of the Act (for example sections 9(4), 9(5), 10, 10A, 15A, 178), by the transitional provisions, or by the EU term directive the section implemented? Is the README's account of Directive 2006/116/EC Article 1(3) accurate? Would a copyright lawyer regard laws 17 and 18 as genuine open questions, as settled, or as artefacts of the modelling?

E. **Undisclosed assumptions.** Anything built into the types or functions that affects the answer and that the README does not tell the reader. For example the treatment of an unidentified author as having died in year 0, or what `None` means for each optional field.

F. **Worked examples.** Recompute every row of the worked-examples table in the README and every case in `examples.json` from the statutory wording, and report any you disagree with, with your working.

G. **README accuracy.** Any quotation that differs from `STATUTE.txt`, any overclaim about what has been shown, any statement a careful lawyer or a formal-methods specialist would object to, and anything a non-specialist would be likely to misread.

H. **Harness.** Weaknesses in the test, the hash pin, the build script or the "nine deliberate errors" check as described.

I. **The approach as a whole.** This is meant as a small, honest demonstration that statute can be formalised and that doing so brings interpretive choices into the open. What would a sceptical reader attack first? What would make it more convincing or more useful, without making it much larger?

## How to answer

Give numbered findings, most serious first. For each:

- **Severity:** error (the work says something false), gap (something material is missing), or improvement.
- **Where:** file and line number, or subsection.
- **Finding:** one or two sentences.
- **Evidence:** the exact wording or code you rely on, and a concrete set of facts where relevant.
- **Suggested change.**
- **Confidence:** high, medium or low, with the reason if not high.

Then a short section "Things I could not check", and a short section "What is sound" limited to points you actually tested. No general praise and no summary of the material.

## Packet
