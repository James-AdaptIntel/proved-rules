You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams, and Pay.UK's Faster Payments reimbursement rules) and in formal methods. You are auditing a finished piece of work: a machine-checked model of how much the sending firm must reimburse the victim of a Faster Payments APP scam, and how much each receiving firm owes the sending firm. It will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a victim, an adviser or a firm. Every finding will be checked against the sources by the author, so be specific and do not soften.

## The packet
1. `README.md`: the plain-words page for a non-specialist. States what is proved beside the wording, the readings taken, what is left out, and worked examples.
2. `MODEL.bend`: the rule as a program in Bend 2 (a dependently typed language). Line numbers are shown.
3. `LAWS.bend`: the claims ("laws") as formal statements about the model. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {... == ... : T}` line is a hypothesis. `PROOF.bend` is not included: every law has been proved, checked by the Bend checker and rechecked by its Lean-verified kernel. Do not try to re-verify proofs. A proof shows only that a law holds of the model. It does not show that the model matches the rules, that a law says what the README says it says, or that the laws are the important ones. Those are your job. In the worked-case laws at the end, amounts are in units of £50 (so `1700n` is £85,000 and `2n` is £100), because the proof checker counts in unary.
4. `rule.json`: the machine-readable description (question, sources, figures on file, what is not covered, input and output shapes).
5. `examples.json`: 27 worked examples with answers worked out by hand.
6. `run_model.mjs`: the JavaScript wrapper that takes the facts and calls the built model.
7. `SCHEDULE_4.txt`: Pay.UK, Faster Payments Scheme rules, Schedule 4, FPS reimbursement rules, version 4.0, 1 May 2026, full text as extracted from the PDF on 8 December 2026. Footnotes appear at page breaks.
8. `SR1.txt`: Payment Systems Regulator, Specific Requirement 1 (July 2024, corrected), full text.
9. `NOTICE_EXCESS.txt`, `NOTICE_MAXIMUM.txt`: the regulator's two notices of value.
10. `CAUTION_EXCEPTION.txt`: the regulator's Consumer Standard of Caution Exception (December 2023).
11. `CLARIFICATIONS.txt`: the text of the regulator's "policy clarifications" web page, read 8 December 2026.
12. `PS23_4_EXCERPT.txt`: paragraphs 6.10 to 6.25 of policy statement PS23/4 (December 2023), including Table 5.
13. `PS25_5_EXCERPT.txt`: paragraphs 3.20 to 3.40 of the consolidated policy statement PS25/5 (May 2025).
14. `ROADMAP.txt`: the text of the regulator's "APP scams policy roadmap" web page, read 8 December 2026.

The legal instruments (SR1 and the notices) and the Pay.UK rules are the authority on wording. The policy statements and web pages are not legal instruments. You have no web access here: rely on the packet, and where you rely on your own knowledge of anything outside it, say so and mark it as unverified.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down.

## What to audit

A. **Model against the rules.** Walk every function in `MODEL.bend` against the provision it implements. Find any set of facts where the model's answer is not what the wording supports, or a case the wording covers that the model cannot represent or silently mishandles. Give concrete amounts in pounds and pence. Cover: the six grounds in rule 3.11 and how they relate to rules 3.6 and 3.8 and to SR1; the order of the maximum and the excess (rule 4.15, SR1 5.2); the excess for a vulnerable victim; rule 5.5 and rule 5.6, including a loss above the maximum, a loss below the excess, and several receiving firms; SR1 paragraphs 5.12 to 5.16 against rules 5.5 and 5.6.

B. **The reading on SR1 paragraph 5.15.** The README says (under "What writing it down brought out", point 2) that for an excess between nothing and the maximum, SR1 paragraphs 5.12 and 5.15 read word for word give the receiving firm £425 on a £1,000 claim with a £50 excess, while rule 5.6, Table 5 of PS23/4 and PS25/5 paragraph 3.34 give £450. Check this from the texts. Is the README's account of each text right? Is there a reading of SR1 5.12 and 5.15 that gives £450? Is it fair and accurate to put the point this way in public, and does the wording stay clear of saying the regulator or the scheme operator made a mistake?

C. **Laws against README.** For every row of every table under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or far weaker than its sentence, laws about a helper function when the sentence is about the whole rule, laws about one fixed example presented as general, and any plain-words claim with no formal counterpart.

D. **Readings.** For each item under "Readings taken, and the other readings": is the reading one the wording supports, is the other reading stated fairly, and is there a third? In particular: dropping fractions of a penny; treating vulnerability and the grounds as facts about the whole claim; cutting down an excess entered above the maximum excess; what "vulnerable" must mean for rules 3.6, 3.11(1) and 4.15(iii) and SR1.

E. **Missing laws.** Properties that matter to a victim, an adviser or a firm, or that would catch a plausible bug the present laws would let through.

F. **Undisclosed assumptions.** Anything in the types, functions or wrapper that affects an answer and that the README does not tell the reader.

G. **Worked examples.** Recompute every row of the README's worked-example table and at least fifteen cases from `examples.json`, chosen to cover each kind, from the wording. Report any you disagree with, with your working. Say whether the first three cases match Table 5.

H. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any figure, date, version or paragraph number you can check against the packet; any overclaim; anything a victim could misread as advice about their own claim or as a statement of what they are owed; anything that says or implies a firm, the regulator or Pay.UK is wrong; anything said about the consultation or the regulator's future that the packet does not support. Check `rule.json` says the same as the README.

I. **Scope.** Is the question small and well defined enough to be answered honestly from these sources? Is anything listed as left out in fact needed to answer the question as posed (for example linked claims, recovered money, time limits)? Is anything in force in version 4.0 of the rules that changes the arithmetic and that the work has missed?

J. **The methodology as a whole.** Would a payments lawyer, a bank's reimbursement operations lead and a formal-methods specialist each accept what is claimed? What would each attack first? What is the most likely way this work is wrong?

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or rule or paragraph), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and concrete numbers), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Keep deliberation short and write the findings.

## Packet

[The packet followed here: the six files of this rule named above, as they stood on
9 December 2026 before any of the changes this review led to, and the nine source texts.
The source texts are not reproduced in this repository. Pay.UK's rules are its copyright,
and all of them can be read at the addresses in this rule's README.]

## The follow-up

The first reply stopped at its length limit part-way through its fifth finding. This was
then sent, after the first message and the first reply:

Your answer was cut off by a length limit part-way through finding 5. Findings 1 to 4 arrived in full and need not be repeated. Give finding 5 again in full, then every remaining finding in the same format, most serious first, then "Things I could not check" and "What is sound". Cover what findings 1 to 4 did not: the reading on SR1 paragraph 5.15 (part B), the readings (D), undisclosed assumptions (F), the worked examples (G), accuracy and tone of README.md and rule.json including every quotation, figure, date and paragraph number (H), scope (I) and the methodology (J). Be brief in deliberation and spend the space on the findings.
