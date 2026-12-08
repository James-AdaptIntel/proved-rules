You are an independent reviewer with expertise in United Kingdom social security law and in formal methods. You are auditing a finished piece of work: a machine-checked model of how earnings are measured against the Carer's Allowance earnings limit. It will be published openly as a demonstration, and a simple web calculator for carers and welfare advisers may later be built on it, so an error here could mislead people who are in debt to the Department for Work and Pensions. Every finding will be checked by a person against the source. Say plainly when you are unsure. Never state the content of a provision, case or guidance document that is not in the packet as if you had read it: mark it "from general knowledge, unverified".

## The packet
1. `README.md`: the plain-words page for a non-specialist. States what is proved beside the regulation wording, the readings taken, what is left out, and worked examples.
2. `MODEL.bend`: the rule as a program in Bend 2 (a dependently typed language). Line numbers are shown.
3. `LAWS.bend`: the claims ("laws") as formal statements about the model. A `law` is a theorem statement; each `for` line introduces a universally quantified variable; a `for h: {... == ... : T}` line is a hypothesis.
4. `examples.json`, `run_model.mjs`, `test_carers_allowance_earnings_model.py`, `mutation_check.py`, `build.sh`: worked examples and the harness. `PROOF.bend` (834 lines) is not included: every law has been proved, checked by the Bend checker and rechecked by its Lean-verified kernel. Do not try to re-verify proofs. A proof shows only that a law holds of the model. It does not show that the model matches the regulations, that a law says what the README says it says, or that the laws are the important ones.
5. `REGULATIONS.txt`: current text, from legislation.gov.uk on 8 December 2026, of regulations 1 to 10 of the Social Security Benefit (Computation of Earnings) Regulations 1996 (not 11 onwards) and regulations 4 and 8 of the Social Security (Invalid Care Allowance) Regulations 1976. The authority on wording. Numbering letters sit on their own lines; in regulation 6(2)(b) "PQ+R" is P divided by (Q + R).
6. `REVIEW_CH3.txt`, `REVIEW_CH5.txt`: chapters 3 and 5 of the Independent Review of Carer's Allowance Overpayments (Sayce, November 2025).
7. `EARLIER_DESIGN_AUDIT.md`: your own findings on the design before it was built.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so.

## What to audit

A. **Model against regulations.** Walk every function in `MODEL.bend` against the provision it implements. Find any set of facts where the model's answer is not what the wording supports, or a case the wording covers that the model cannot represent or silently mishandles. Give concrete payments, weeks and pence. Cover: regulation 5 rounding (direction, and at which step it is applied); regulation 6(2)(a) spans, including the last payment with no next due date; 6(2)(b) including a result of zero weeks; 6(3) placement of different kinds from one source; regulation 7(b); regulation 8(1)(a) and each limb of (b); 8(2); the 8(3) gateway, the (a)/(b) split, absences, and how an average is applied to weeks; the 1976 regulation 8(1) lag, week 0, a limit that changes at up-rating, and 8(2)(a) disregarded weeks; two sources in one week.

B. **Laws against README.** For every row of every table under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or far weaker than its sentence, laws about a helper function when the sentence is about the whole rule, laws about one fixed example presented as general, and any plain-words claim with no formal counterpart.

C. **Follow-through on the earlier audit.** For each of your eight earlier findings, say whether the built work resolves it, partly resolves it, or does not, with the line or passage.

D. **Missing laws.** Properties that matter to a carer or adviser, or that would catch a plausible bug the present laws and mutation check would let through.

E. **Undisclosed assumptions.** Anything in the types or functions that affects an answer and that the README does not tell the reader, including what each optional or default value means and anything the JavaScript wrapper does before or after calling the model.

F. **Worked examples.** Recompute the README's worked examples and a sample of at least twelve cases from `examples.json`, chosen to cover each kind, from the regulation wording. Report any you disagree with, with your working.

G. **README accuracy and tone.** Any quotation that differs from `REGULATIONS.txt`; any figure (limits, rates, dates) you can check against the packet; any overclaim; anything a carer could misread as advice about their own claim or as a statement of what they are owed; anything said about the review, the 2020 guidance or DWP that the packet does not support.

H. **The methodology as a whole.** (i) The discretion in regulation 8(3) is represented as an input. Is the set of choices the model allows the set the regulation allows? (ii) Is "the model says X weeks are caught" ever presented as "the law gives X" where the law leaves a choice or the reading is contested? (iii) Would a welfare-rights lawyer, a DWP policy official and a formal-methods specialist each accept what is claimed? What would each attack first? (iv) What is the most likely way this work is wrong that neither the proofs, the examples nor the mutation check would reveal?

I. **Fitness for a public calculator.** If a web page let a carer enter their payments and showed this model's week-by-week result, what must the page do or refuse to do so that it cannot mislead? List inputs a real carer would have that the model cannot take, and outputs that would be unsafe to show.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or regulation), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and concrete numbers), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Follow-through on the eight earlier findings" as a short list; "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Keep deliberation short and write the findings.

## Packet
