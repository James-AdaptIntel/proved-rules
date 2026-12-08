You are an independent reviewer with expertise in United Kingdom social security law and in formal methods. You are auditing a DESIGN, before it is built, for a machine-checked model of part of the Carer's Allowance rules. Every finding you make will be checked by a person against the regulation text, so a wrong or vague finding costs time. Say plainly when you are unsure, and never state the content of a provision, case or guidance document that is not in the packet as if you had read it: mark it "from general knowledge, unverified".

## The packet
1. `DESIGN.md`: the design, its proposed claims, planned examples, and the designer's own doubts.
2. `REGULATIONS.txt`: current text, read from legislation.gov.uk on 8 December 2026, of regulations 2, 6, 7, 8, 9 and 10 of the Social Security Benefit (Computation of Earnings) Regulations 1996 and regulations 4 and 8 of the Social Security (Invalid Care Allowance) Regulations 1976. Treat this as the authority on wording. Numbering letters appear on their own lines because the text was flattened from XML; in regulation 6(2)(b) the formula printed as "PQ+R" is P divided by (Q + R).
3. `REVIEW_CH3.txt` and `REVIEW_CH5.txt`: chapters 3 (earnings averaging) and 5 (the cliff edge) of the Independent Review of Carer's Allowance Overpayments (Sayce, published November 2025). Note it gives the 2025 limit of £196; the limit is £204 from 6 April 2026.

## What to audit: the whole methodology, not only the details

A. **Reading of the regulations.** Is each element of the proposed model a fair reading of the text: the regulation 8(1) conversions; when 8(3) applies and what it permits; the gainful-employment test and its one-week lag; strict "exceeded". Work through regulations 6, 7 and 8 together for an employed earner and say precisely how a payment becomes a weekly amount attributed to particular benefit weeks. The design skips regulations 6 and 7: say what that omission gets wrong, with concrete numbers.

B. **The designer's doubts a to e.** Answer each from the text, with your confidence.

C. **Each proposed claim, 1 to 9 and the optional taper claim.** Is it true of the regulations as written? Is it true of the proposed model but false of the regulations? Is it vacuous, trivial, or misleading to a lay reader? Give a counterexample with numbers wherever one exists. For claim 4, work out from regulation 6 what actually happens to a one-off £200 bonus paid to a monthly-paid carer earning just under the limit, and whether the review's "about £300 lost" is what the regulations produce.

D. **Edge cases the logic must handle.** List them concretely, each with the provision that makes it matter: for example part weeks and the definition of "benefit week"; the first and last weeks of a claim or of a job; two payments falling in one benefit week (regulation 8(2)); two employers; holiday pay, sick pay, bonuses, arrears and final payments under regulation 9 and 6(3) to (7); a limit that changes mid-history at up-rating; weeks disregarded under regulation 8(2) of the 1976 Regulations; payments for periods of odd length; zero-earnings weeks inside a cycle ("including ... periods in which the claimant does no work ... but disregarding any other absences"); what "fluctuates and has changed more than once" requires as a precondition.

E. **Modelling discretion.** The design turns a legal discretion into an input parameter and proves statements over all values of it. Is that a sound way to represent regulation 8(3)? What set of choices is actually "permitted", and is the design's set (none, cycle of k, n weeks, a year) too wide, too narrow or wrongly shaped? Is fixed-block averaging what a decision-maker or tribunal does? Could a decision-maker lawfully choose an averaging period that makes the claimant worse off?

F. **What the demonstration can honestly claim.** The work is meant to show that the regulations fix some things (the cliff edge) and leave others open (averaging), and to make the width of the discretion exact. Would a welfare-rights lawyer, a DWP policy official and a formal-methods specialist each accept that framing? What would each attack first? Is there any statement in the design that overstates what the review found or what the regulations say?

G. **Missing claims.** Properties that matter and are not proposed, especially ones that would catch a plausible modelling error or that a carer or adviser would most want to know.

H. **The approach as a whole.** Is a weekly list of net earnings the right abstraction, or does it throw away structure the law depends on (payment dates, pay periods, benefit weeks)? Would you restructure the model? Keep it small: say what the smallest faithful model is.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the design says something false of the regulations; gap: something material is missing; improvement), **Where**, **Finding** in one or two sentences, **Evidence** quoting the regulation wording you rely on and giving concrete numbers where relevant, **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then three short sections: "Answers to doubts a to e"; "Things I could not check from the packet"; "What is sound" (only points you tested). No general praise, no summary of the packet. Keep deliberation short and write the findings.

## Packet
