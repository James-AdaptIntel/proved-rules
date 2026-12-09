You are an independent reviewer with expertise in United Kingdom payments regulation (the Payment Systems Regulator's reimbursement requirement for authorised push payment scams, Pay.UK's Faster Payments reimbursement rules and the Bank of England's CHAPS reimbursement rules) and in formal methods. You are auditing a finished piece of work: a machine-checked model, written in Bend 2, of the time limits in Pay.UK's Faster Payments reimbursement rules: the five business days to pay the victim, stopping the clock, the 35 business day limit, and the receiving firm's five business days. It works out weekends from the date; the caller supplies the bank holidays. It will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a victim, an adviser or a firm. A separate audit is checking the code; you are checking the reading against the sources. Every finding will be checked against the sources by the author, so be specific and do not soften.

## The packet
1. `README.md`: the plain-words page.
2. `MODEL.bend`: the rule as a program. Line numbers are shown. Years are counted from 2000 (2025 is 25).
3. `LAWS.bend`: the 44 claims.
4. `rule.json`: the machine-readable description.
5. `examples.json`: 23 worked examples with the days counted by hand (compact JSON; the default list of bank holidays is the three divisions of the official list taken together).
6. `run_model.mjs`: the JavaScript wrapper.
7. `SCHEDULE_4.txt`: Pay.UK's FPS reimbursement rules, version 4.0, 1 May 2026, full text.
8. `SR1.txt`: Payment Systems Regulator, Specific Requirement 1 (July 2024, corrected), full text.
9. `PS25_5_EXCERPT.txt`: paragraphs 3.20 to 3.40 of the consolidated policy statement PS25/5 (not a legal instrument).
10. `ROADMAP.txt`: the text of the regulator's APP scams policy roadmap page, read 9 December 2026.
11. `BANK_HOLIDAYS.txt`: the official GOV.UK list for October 2024 to December 2028, by division, as it stood on 9 December 2026.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction (never below 0); `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

## What to audit

A. **Model against the rules.** Walk every function in `MODEL.bend` against rules 3.3, 4.5 to 4.9, 4.13 and 5.7, the definition of Business day, and SR1 paragraphs 5.3 to 5.7. Find any set of dates where the model's answer is not what the wording supports.

B. **The reading that matters most.** The model does not count a day if the clock is stopped at the end of it: the day a request is sent is not counted, the day its answer is received is counted, and a request answered the same day stops nothing. Is that a reading the wording supports? Are the three other readings in the README stated fairly, and is "within one business day for each request" correct for each? Is there wording anywhere in the packet that settles it? Is the warning given prominently enough for a rule that people will rely on for a date?

C. **The day of the report.** The model does not count it. Is that right for rule 3.3 ("within five Business days of the Victim reporting"), rule 4.9 and rule 5.7? Does rule 3.4 or any other provision say when a claim is taken to be reported (for example a report outside business hours or on a non-business day)?

D. **The 35th business day.** The model takes the time limit for paying as the earlier of the fifth counted day and the 35th business day, resting on rules 4.9 and 4.13. Is that sound? Is it right that the 35 days run whether or not the clock is stopped? Is it right that the fifth counted day, if it falls after the 35th business day, is disregarded?

E. **Several requests.** Rule 4.8 and rule 4.9(i). Does treating a day as stopped when any request stops it give the right answer for overlapping, adjoining and separate requests? Does the five-day count continue or begin again?

F. **Bank holidays.** Is "a bank holiday in any part of the United Kingdom" correctly applied? Check the README's examples of Scottish and Northern Irish holidays against `BANK_HOLIDAYS.txt`. Is the README right to leave public holidays that are not bank holidays to the caller? Is leaving the list to the caller, with a weekday off the list counted as a business day, a risk that is stated strongly enough?

G. **The receiving firm.** Rule 5.7. Is the model's reading right, and is it right that stopping the clock does not move it?

H. **The calendar.** Check `leap`, `month_length`, `before`, `eve`, `weekday`, `tomorrow` for any date from 2000 to 2199 where they could be wrong (the year offset, 2100, month ends).

I. **Laws against README.** For every statement under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or narrower than its sentence. Is the paragraph "Not proved, and tested instead" accurate?

J. **Worked examples.** Recount every row of the README's table and at least twelve cases from `examples.json` by hand from the wording and `BANK_HOLIDAYS.txt`. Report any you disagree with, with your count. Check the days of the week given.

K. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any clause number, date or version you can check; any overclaim; anything a victim or a firm could misread as advice; what is left out that should be covered (for example rule 4.11's third business day) and whether it is said.

## How to answer
Numbered findings, most serious first. For each: **Severity** (error: the work says something false; gap: something material is missing; improvement), **Where** (file and line, or rule or paragraph), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and concrete numbers or dates), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then: "Things I could not check"; "What is sound" (only points you actually tested). No general praise and no summary of the material. Keep deliberation short and write the findings. You have about 12,000 words at most: put the serious findings first and finish every finding you start.

## Packet

[The packet followed here: this rule's files named above, as they stood on 9 December 2026
before the changes made after this review, and the source texts named above. The source
texts are not reproduced here: each can be read at the address in this rule's README.]
