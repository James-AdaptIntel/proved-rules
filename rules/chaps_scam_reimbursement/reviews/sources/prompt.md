You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams, Pay.UK's Faster Payments reimbursement rules and the Bank of England's CHAPS reimbursement rules) and in formal methods. You are auditing a finished piece of work: a machine-checked model, written in Bend 2, of the same reimbursement arithmetic for CHAPS payments under the Bank of England's CHAPS reimbursement rules. It does not restate the arithmetic: it is a thin layer over the Faster Payments model (also in the packet, already reviewed separately) with the one difference the author found in the wording, and it proves how the two rules stand beside each other. It answers only claims made wholly of CHAPS payments. It will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a victim, an adviser or a firm. A separate audit is checking the code; you are checking the reading against the sources. Every finding will be checked against the sources by the author, so be specific and do not soften.

## The packet
1. `README.md`: the plain-words page for the CHAPS rule.
2. `MODEL.bend`: the CHAPS layer. Line numbers are shown. `F.` names are the Faster Payments model's.
3. `LAWS.bend`: the 41 claims.
4. `rule.json`: the machine-readable description.
5. `examples.json`: 22 worked examples with answers worked by hand (compact JSON).
6. `run_model.mjs`: the JavaScript wrapper.
7. `FPS_MODEL.bend`: the Faster Payments model this layer uses. Line numbers are shown.
8. `CHAPS_RULES.txt`: Bank of England, Annex A to the CHAPS Reference Manual, CHAPS reimbursement rules, full text as extracted from the PDF on 9 December 2026.
9. `CHAPS_NOTES.txt`: the Bank's explanatory notes to those rules.
10. `SD21.txt`: Payment Systems Regulator, Specific Direction 21 (September 2024), full text.
11. `PS24_5_EXCERPT.txt`: paragraphs 2.5 to 2.8 and 3.76 to 3.77 of policy statement PS24/5 (not a legal instrument).
12. `SCHEDULE_4.txt`: Pay.UK's FPS reimbursement rules, version 4.0, full text, for the comparison.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **Is the arithmetic really the same?** The README's table "The two texts side by side" says each step is worked the same under both texts except rule 3.11(1). Go through `CHAPS_RULES.txt` against `SCHEDULE_4.txt` clause by clause for every clause that bears on which payments are reimbursable, the amount, the excess, the maximum, linked claims, the contributions (5.5, 5.6) and recovered money (section 6), for a claim made wholly of CHAPS payments. Report every difference in wording that could change an answer and that the README does not report. Report any row of the table that cites a clause wrongly.

B. **The one difference.** Is the README's account of CHAPS rule 3.11(1) against FPS rule 3.11(1) correct? Does the model (`plain`, `all_plain`, and its use of `F.lifted`) do exactly what the CHAPS wording supports? Is it right that under the CHAPS wording the second half of rule 3.11(1) has nothing further to do once rule 3.6 is applied? Is there a case where vulnerability with a material impact at one payment should save only that payment and not the claim, or the reverse?

C. **The figures.** The CHAPS rules write £85,000 and £100 into the definitions. Does the model apply them as the definitions and rule 4.15 support for a CHAPS-only claim and its linked claims?

D. **Hybrid claims left out.** Is the README's reason sound and fairly put? Could a CHAPS-only answer from this rule mislead someone whose claim is in fact hybrid, and is the warning strong enough? Is it right that a linked claim whose earlier claims held Faster Payments payments falls outside?

E. **Money recovered (rule 6.3).** The rule answers only when at least the required reimbursement has been recovered, and refuses a smaller sum. Is that the right place to stop on the CHAPS wording? Is the answer it gives in the case it answers right, including "subject to any amounts due ... under the FPS reimbursement rules" for a CHAPS-only claim? Is requiring that the contribution has been paid a fair reading?

F. **Laws against README.** For every statement under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or narrower than its sentence. Is the statement that a receiving firm can owe more under the CHAPS wording correct, and are its figures right?

G. **Readings and drafting points.** Are the readings fair and the other readings fairly stated? Are the two drafting points (rule 4.15's "the full value of the CHAPS APP scam payments", and "clause 4.4.ii") accurately described and measured in tone? Is there a drafting point or a reading that is missing?

H. **Worked examples.** Recompute every row of the README's tables and at least twelve cases from `examples.json` from the CHAPS wording. Report any you disagree with, with your working.

I. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any clause number, date or version you can check; any overclaim; anything a victim could misread as advice; any statement about what other people or firms do.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or rule or paragraph), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and concrete numbers or dates), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: this rule's files named above, as they stood on 9 December 2026
before the changes made after this review, and the source texts named above. The source
texts are not reproduced here: each can be read at the address in this rule's README.]
