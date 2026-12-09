You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams and Pay.UK's Faster Payments reimbursement rules) and in formal methods. You are auditing a finished piece of work that will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a victim, an adviser or a firm. It is a machine-checked model, written in Bend 2, of whether an authorised push payment (APP) scam claim over Faster Payments falls within the reimbursement requirement at all, and which reason codes of the regulator's Compliance Data Reporting Standard (CDRS) match each refusal. Its 93 claims already pass the proof checker, so do not look for proof errors. Look for what a proof cannot show: where the model departs from the wording, where a claim says less than its plain-words sentence, and what a reader is not told. A separate audit is checking the code; you are checking the reading against the sources. Every finding will be checked against the sources by the author, so be specific and do not soften.

## The packet

In `rule/`:
1. `README.md`: the plain-words page, with the readings taken (numbered 1 to 17).
2. `MODEL.bend`: the rule as a program. Sums of money are split into whole millions and what is left over (`Millions{whole, left_over}`); the wrapper splits them.
3. `LAWS.bend`: the 93 claims.
4. `rule.json`: the machine-readable description.
5. `examples.json`: 29 worked examples, worked by hand.
6. `run_model.mjs`: the JavaScript wrapper, which checks the input and lays out the answer.

In `sources/`:
7. `SCHEDULE_4.txt`: Pay.UK's FPS reimbursement rules, version 4.0, 1 May 2026, full text.
8. `SD20.txt`: the regulator's Specific Direction 20 (amended July 2024), full text.
9. `SR1.txt`: the regulator's Specific Requirement 1 (July 2024, corrected), full text.
10. `CDRS.txt`: the Compliance Data Reporting Standard, updated October 2024, full text. Metric 2.3 is the list of reason codes; the columns headed Standard A and Standard B mark (with a tick, which the text conversion shows as `ü`) which standard asks for each data point.
11. `CDRS_PAGE.txt`: the regulator's page that publishes the CDRS.
12. `COMPLIANCE_MONITORING_REGIME.txt`: Pay.UK's FPS Reimbursement Rules Compliance Monitoring Regime, version 6.0, 5 June 2026.
13. `PS25_5.txt`: the regulator's consolidated policy statement PS25/5 (May 2025). Not a legal instrument.
14. `PS23_3_EXCERPT.txt`: paragraphs 2.23 and 2.24 of policy statement PS23/3 (June 2023).
15. `POLICY_CLARIFICATIONS.txt`, `ROADMAP.txt`, `DASHBOARD.txt`: the text of three of the regulator's web pages, read 9 December 2026.

All the files are below this brief, each between `===== FILE` and `===== END OF` lines; the files in `rule/` are shown with line numbers. The sources are given in full. Every quotation in the README has already been matched against them by a script, so spend your effort on the readings, not on retyping quotations.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); a `for h: {...}` line is a hypothesis; `{a == b : T}` is an equation at type T. `Bool.or`, `Bool.and` and `Bool.not` are the usual operations.

## What to audit

A. **Model against the wording.** Walk `consumer`, `microenterprise`, `not_over_2_million`, `under_1_million`, `excluded`, `before_the_start` and `tests` in `MODEL.bend` against SD20's definitions (consumer, relevant account, account controlled by the consumer, APP scam, authorised push payment, FPS APP scam payment), SR1's, rule 3.2, rule 3.10 and the definitions in section 10 of the rule. Find any payer, account or payment for which the model's answer is not what the wording supports.

B. **Reading 1: both definitions.** The model asks for every feature of rule 3.10 and of the section 10 definition. Is that the right reading? Is anything in either one missing from the model, or asked twice in a way that matters?

C. **Reading 4: the account paid into must be a relevant account.** So a Faster Payment into an account provided by a credit union, a municipal bank or a national savings bank is out of scope. Is that what the wording says? Does anything in the packet say otherwise? Is the README's treatment of it fair and prominent enough?

D. **Readings 6 and 13: held in the UK, and international payments.** Is an account held in Jersey, Guernsey, the Isle of Man or Gibraltar correctly treated? Is code iv ("International payments") a defensible code for a Faster Payment into an account held outside the UK, and for a payment not executed in the UK?

E. **The reason codes (readings 11 to 16, and the table in "What the answer gives").** For each of the ten codes of metric 2.3, is the mapping defensible? Is there a better mapping for any failure the model gives no code (an excluded firm, an account not provided to a service user, a sending account the payer does not hold)? Is the README right that metric 2.3 is asked for under standard B only, and that standard B had not come into effect (PS25/5, the compliance monitoring regime)? Is anything said about the codes stronger than the packet supports?

F. **The claim (reading 17) and the advice in "How to use it with the reimbursement rule".** Is a claim with no reimbursable payment rightly called rejected, and one with a reimbursable payment rightly not? Is the advice to pass only the payments in scope to the reimbursement rule, because rule 3.8 counts 13 months from "the final FPS APP scam payment of the claim", right?

G. **Laws against README.** For every statement under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or narrower than its sentence, and plain sentences that claim more than the law.

H. **Worked examples.** Work at least twelve cases of `examples.json` by hand from the wording. Report any you disagree with, with your working.

I. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any clause number, date or version you can check; any overclaim; anything a victim or a firm could misread as advice; anything left out that should be covered, and whether it is said.

## How to answer

Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or rule or paragraph), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and a concrete case), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Put the serious findings first and finish every finding you start.

## Files sent

- `rule/README.md`
- `rule/MODEL.bend`
- `rule/LAWS.bend`
- `rule/rule.json`
- `rule/examples.json`
- `rule/run_model.mjs`
- `sources/SCHEDULE_4.txt`
- `sources/SD20.txt`
- `sources/SR1.txt`
- `sources/CDRS.txt`
- `sources/CDRS_PAGE.txt`
- `sources/COMPLIANCE_MONITORING_REGIME.txt`
- `sources/PS25_5.txt`
- `sources/PS23_3_EXCERPT.txt`
- `sources/POLICY_CLARIFICATIONS.txt`
- `sources/ROADMAP.txt`
- `sources/DASHBOARD.txt`
