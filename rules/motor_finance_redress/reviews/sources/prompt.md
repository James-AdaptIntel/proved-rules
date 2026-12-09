You are an independent reviewer with expertise in United Kingdom consumer credit regulation (the FCA's Motor Finance Consumer Redress Scheme, CONRED 5 and CONRED 6, made by instruments FCA 2026/19 and FCA 2026/20 with policy statement PS26/3) and in formal methods. You are auditing a finished piece of work: a machine-checked model, written in Bend 2, of who is owed redress under the scheme and how much, with seven switches for the readings challenged before the Upper Tribunal, whose hearing is listed for February and March 2027. It will be published openly in a library of rules that people and AI assistants can call, so an error here could mislead a consumer, an adviser or a lender about money. A separate audit is checking the code; you are checking the reading against the sources. Every finding will be checked against the sources by the author, so be specific, cite the rule or paragraph, and do not soften.

## The packet
1. `rule/README.md`: the plain-words page.
2. `rule/MODEL.bend`: the rule as a program. Line numbers are shown.
3. `rule/LAWS.bend`: the claims. Line numbers are shown.
4. `rule/rule.json`: the machine-readable description.
5. `rule/examples.json`: the worked cases. Their figures were worked out by a second program written in Python from the rules, not from the model.
6. `rule/run_model.mjs`: the JavaScript wrapper.
7. `sources/FCA_2026_19.txt`: the instrument making CONRED 5, full text (extracted from the PDF, so tables may be ragged).
8. `sources/FCA_2026_20.txt`: the instrument making CONRED 6, full text.
9. `sources/TA1_EXCERPT.txt`: PS26/3 Technical Annex 1, paragraphs 4.144 to 4.148 and Table 11.
10. `sources/PS26_3_EXCERPT.txt`: the passages of PS26/3 that mention 28 January 2021.
11. `sources/RETAINED_RULES.txt`, `sources/SUSPENSION_ORDER.txt`, `sources/DIRECTIONS_26_OCT_2026.txt`, `sources/FCA_HEARING_STATEMENT.txt`, `sources/FCA_CALCULATION_PAGE.txt`: the Upper Tribunal's suspension order of 1 July 2026, the FCA's list of the rules that stay in force, the Tribunal's directions of 26 October 2026, and two FCA web pages.
12. `sources/VW_GROUNDS.txt`, `sources/CAAF_GROUNDS.txt`, `sources/MERCEDES_GROUNDS.txt`, `sources/CONSUMER_VOICE_GROUNDS.txt`: the four statements of grounds.
13. `sources/JOHNSON_EXCERPT.txt`: Johnson v FirstRand [2025] UKSC 33, paragraphs 290 to 293 and 321 to 324.

Bend 2 is recent and you may not know its syntax well. Where a finding depends on how Bend 2 behaves, say so and mark your confidence. A `law` is a theorem statement; each `for` line introduces a universally quantified variable (the `+` only marks that it may be used more than once); `{a == b : T}` is an equation at type T. `Nat.sub` is truncated subtraction; `Nat.div` rounds down. Every law is checked by the Bend checker and rechecked by its Lean-verified kernel: do not try to re-verify proofs. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of a source not in the packet, say so.

Your reply has a hard limit of 65,536 tokens, your own reasoning included. Keep your reasoning short, report at most 30 findings, most serious first, each in a few sentences with the rule or paragraph it rests on, and finish your reply.

## What to audit

A. **Model against the rules.** Walk the model against CONRED 5.1 (application, the definitions in 5.1.1R and 5.1.3R, the dates in 5.1.6R, the credit limits in 5.1.17R and 5.1.18R), 5.2.18G to 5.2.25R (relevant arrangements and their exceptions), 5.3 (unfairness, disclosure, loss and its rebuttal), and 5.4 (the remedies, the 5th percentile, the APR adjustment, the payments differential, the caps, the compensatory interest and its table), and the same in CONRED 6. Find any agreement where the model's answer is not what the wording supports: a date, a threshold, a table figure, a rounding, an "at least" read as "more than", a cap applied where it should not be or missed where it should.

B. **What is in force.** The page says that during the Tribunal's suspension only the first two steps are in force. Check that against the suspension order and the list of retained rules. Is it right, is it stated prominently enough, and does `rule.json` say the same?

C. **The seven switches.** For each, is it a fair statement of the ground it names, is the model's switch what that ground asks for, and is the direction the page gives for it ("never less", "never more", "can go either way", "no figure") right? Is any ground that bears on an answer the model gives left without a switch, and is that said?

D. **The calculation.** The payments differential (option 3, 5.4.10R), the market adjusted APR (the multiplier, the discretionary commission floor), the interest from each payment date, the caps of 5.4.19R to 5.4.22R, and the rounding of each figure. Check the README's hand-checkable case (£592) and the commission repayment for the facts of Johnson yourself.

E. **What the rule takes as decided or leaves out.** The other conditions of a scheme case, the actual payments option, early settlement, payments not made, the lender's own data. Is each stated, and is anything that changes an answer left out without being said?

F. **Laws against README.** For every statement under "What is proved", find the law in `LAWS.bend` and say whether the formal statement says what the plain sentence says. Report hypotheses that make a law vacuous or narrower than its sentence, and anything the page calls proved that is only tested.

G. **Worked examples.** Check at least ten cases of `examples.json` against the wording, including the threshold cases. Report any whose `working` text misstates a rule, a figure or a date.

H. **README and rule.json accuracy and tone.** Any quotation that differs from the packet; any rule number, date or figure you can check; any overclaim; anything a consumer or a lender could misread as advice about their own agreement.

## Files sent

- `rule/README.md`
- `rule/MODEL.bend`
- `rule/LAWS.bend`
- `rule/rule.json`
- `rule/examples.json`
- `rule/run_model.mjs`
- `sources/FCA_2026_19.txt`
- `sources/FCA_2026_20.txt`
- `sources/TA1_EXCERPT.txt`
- `sources/PS26_3_EXCERPT.txt`
- `sources/RETAINED_RULES.txt`
- `sources/SUSPENSION_ORDER.txt`
- `sources/DIRECTIONS_26_OCT_2026.txt`
- `sources/FCA_HEARING_STATEMENT.txt`
- `sources/FCA_CALCULATION_PAGE.txt`
- `sources/VW_GROUNDS.txt`
- `sources/CAAF_GROUNDS.txt`
- `sources/MERCEDES_GROUNDS.txt`
- `sources/CONSUMER_VOICE_GROUNDS.txt`
- `sources/JOHNSON_EXCERPT.txt`
