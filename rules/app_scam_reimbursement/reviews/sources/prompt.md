You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams, Pay.UK's Faster Payments reimbursement rules and the Bank of England's CHAPS reimbursement rules) and in formal methods. You are auditing a finished piece of work: a machine-checked model, written in Bend 2, of which payments of a Faster Payments APP scam claim are reimbursable, how much the sending firm must pay the victim, how much each receiving firm owes, how linked claims share one maximum and one excess, and where recovered money goes. An earlier version, which took one set of findings for a whole claim, was reviewed before; it has since been reworked around each payment, and this is the first review of the reworked rule. It will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a victim, an adviser or a firm. A separate audit is checking the code; you are checking the reading against the sources. Every finding will be checked against the sources by the author, so be specific and do not soften.

## The packet
1. `README.md`: the plain-words page. States what is proved, the readings taken with the other readings, what is left out, and worked examples.
2. `MODEL.bend`: the rule as a program. Line numbers are shown.
3. `LAWS.bend`: the 155 claims.
4. `rule.json`: the machine-readable description.
5. `examples.json`: 69 worked examples with answers worked by hand (compact JSON; each case is the `defaults` with its own facts written over them, and `payment_defaults` beneath each payment).
6. `run_model.mjs`: the JavaScript wrapper that takes the facts and calls the built model.
7. `SCHEDULE_4.txt`: Pay.UK, Faster Payments Scheme rules, Schedule 4, FPS reimbursement rules, version 4.0, 1 May 2026, full text as extracted from the PDF. Footnotes appear at page breaks.
8. `SR1.txt`: Payment Systems Regulator, Specific Requirement 1 (July 2024, corrected), full text.
9. `NOTICE_EXCESS.txt`, `NOTICE_MAXIMUM.txt`, `CAUTION_EXCEPTION.txt`: the regulator's two notices of value and its Consumer Standard of Caution Exception.
10. `CLARIFICATIONS.txt`, `ROADMAP.txt`: the text of two of the regulator's web pages, read 9 December 2026.
11. `PS23_3_EXCERPT.txt` (paragraphs 5.41 to 5.44), `PS23_4_EXCERPT.txt` (paragraphs 6.10 to 6.25, with Table 5), `PS25_5_EXCERPT.txt` (paragraphs 3.20 to 3.40): excerpts of policy statements, which are not legal instruments.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **Model against the rules, payment by payment.** Walk every function in `MODEL.bend` against the provision it implements. Find any set of facts where the model's answer is not what the wording supports. In particular: the seven grounds for refusing a payment (rules 3.6, 3.8 and 3.11); the three vulnerability facts and which of rule 3.6, rule 3.11(1) and rule 4.15(iii) each serves; the 13 months and how the calendar is counted (month ends, leap years, the day itself); 7 October 2024; the order of the maximum and the excess; rules 5.5 and 5.6 over several receiving firms and the dropped fractions of a penny.

B. **Linked claims (rule 4.4, 4.15(ii)).** Is what is left of the maximum worked out as the wording supports (including the earlier excess)? Is a linked claim's contribution worked as rule 5.5 or 5.6 would have it? What does the model do when the earlier figures given are impossible?

C. **Money recovered (section 6, PS23/3 5.41 to 5.44).** Is the half and half reading for a part recovery supported, and is it fairly presented as a reading resting on policy and not on the rules? Are the cases refused the right ones?

D. **Laws against README.** For every statement under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or much narrower than its sentence, and any claim proved only for particular figures where the page suggests it is general.

E. **Readings.** For each item under "Readings taken, and the other readings": is the reading one the wording supports, is the other reading stated fairly, and is there a third?

F. **Worked examples.** Recompute every row of the README's worked-example tables and at least twenty cases from `examples.json`, chosen to cover each kind, from the wording. Report any you disagree with, with your working. Check that the three rows said to be the regulator's Table 5 are that table's rows.

G. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any figure, date, version or paragraph number you can check against the packet; any overclaim; anything a victim could misread as advice; any statement about what other people or firms do. The page should say what this rule does and no more.

H. **Undisclosed assumptions and scope.** Anything in the types, functions or wrapper that affects an answer and that the README does not tell the reader. Anything listed as left out that is in fact needed to answer the question as posed.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or rule or paragraph), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and concrete numbers or dates), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: this rule's files named above, as they stood on 9 December 2026
before the changes made after this review, and the source texts named above. The source
texts are not reproduced here: each can be read at the address in this rule's README.]
