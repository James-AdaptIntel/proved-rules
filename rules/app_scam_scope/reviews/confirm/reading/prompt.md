You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams and Pay.UK's Faster Payments reimbursement rules). This is a confirming review. Earlier today a review by you of the same rule against its sources made ten findings (`reviews/sources/review.md`, which quotes line numbers from the files as they were then). The author checked each against the sources and changed the rule; `reviews/README.md` is the record of what was done about each, under "Against the sources". You are checking that record against the files as they now are.

The rule is a machine-checked model, written in Bend 2, of whether an authorised push payment (APP) scam claim over Faster Payments falls within the reimbursement requirement at all, and which reason codes of the regulator's Compliance Data Reporting Standard (CDRS) match each refusal. It will be published openly, so an error here could mislead a victim, an adviser or a firm. Its claims pass the proof checker, so do not look for proof errors. Every quotation in the README has been matched against the sources by a script, so do not retype quotations; check whether each one supports what is said beside it.

The main changes: `app_scam` is now answered for whether the firm takes the payment as part of an APP scam claim to be assessed, with a civil dispute, party to the fraud and a dishonest claim left as grounds (reading 11, with both readings); the payer has a new fact `service_user`, and the test of whether the sending account is provided to a service user was removed because it asks the same of the same person (reading 2); reading 1 lists six places where rule 3.10 and the definition part; every failure of the definition that has no code of its own is now code vii (readings 14 and 15); a paragraph says a payment outside this requirement may be refunded another way; readings 2, 4 and 6 give PS25/5's answers on virtual accounts, indirect participants and records.

## The packet

In `rule/`: `README.md` (the page, with readings numbered 1 to 17), `MODEL.bend` (the rule as a program), `rule.json` (the machine-readable description, which callers read first).
In `reviews/`: `README.md` (the record of changes), `sources/review.md` (your earlier findings).
In `sources/`: `SCHEDULE_4.txt` (Pay.UK's FPS reimbursement rules, version 4.0, 1 May 2026), `SD20.txt` (Specific Direction 20, amended July 2024), `CDRS.txt` (the Compliance Data Reporting Standard, October 2024; ticks show as `ü`), `PS25_5.txt` (the consolidated policy statement PS25/5, May 2025; not a legal instrument). All in full.

All the files are below this brief, each between `===== FILE` and `===== END OF` lines; the files in `rule/` are shown with line numbers.

## What to check

A. For each of findings 1 to 10 of your earlier review: was it done as the record says, and is what was done right against the sources?
B. Reading 11 and the `app_scam` input. Is the reading now taken defensible on the wording, is the other reading fairly stated, and is what each would do to the 13 months right? Is a caller told plainly enough how to answer `app_scam`?
C. The service user. Is it right that a payer who is not a service user is not a Consumer, and that the sending account's own service-user test adds nothing once the payer's is asked? Is anything lost by removing it (for instance an account provided to someone other than the payer)?
D. Code vii for every failure of the definition with no code of its own. Is that defensible on the CDRS and PS25/5 4.9, and is the other reading (no code) fairly stated? Is any sentence about the codes stronger than the packet supports?
E. Anything the changes now say that is stronger than the sources, or that a victim, an adviser or a firm could misread as advice; and anything new that contradicts another part of the page or of `rule.json`.
## How to answer

Your reply and your reasoning together are limited to 65,536 tokens, and an earlier review of this rule was cut off by that limit. Keep your reasoning to what the questions need, keep the reply under 5,000 words, and finish every finding you start.

First, a table with one row for each finding of the earlier review that is in your scope: the finding's number, **Done as the record says?** (yes, in part, or no) and one line of evidence (file and line).

Then numbered findings, most serious first: anything a change got wrong, anything it broke elsewhere, anything the record says was done that was not, and anything in your scope the earlier review missed. For each: **Severity** (error: the work says or does something wrong; gap: something material is missing; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and a concrete case), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then "Things I could not check" and "What is sound" (only points you actually tested). No general praise and no summary of the material.

## Files sent

- `rule/README.md`
- `rule/MODEL.bend`
- `rule/rule.json`
- `reviews/README.md`
- `reviews/sources/review.md`
- `sources/SCHEDULE_4.txt`
- `sources/SD20.txt`
- `sources/CDRS.txt`
- `sources/PS25_5.txt`
