[The request sent on 10 December 2026, as written. It is pinned to commit 72f6caf, which is b85b517 on main now, with the same files.]

You are an independent reviewer with expertise in UK consumer credit regulation, exact
arithmetic and formal methods. You are reviewing an open-source, machine-checked model of
the FCA's Motor Finance Commission Consumer Redress Scheme: CONRED 5 (agreements from 2014
to 2024, instrument FCA 2026/19) and CONRED 6 (2007 to 2014, FCA 2026/20). It decides
which agreements are scheme cases, which remedy applies, and the redress in pence. Seven
switches model readings challenged before the Upper Tribunal. Lenders, firms reviewing
lenders, and AI assistants may use it to work out money owed to consumers, so a wrong
figure or an unstated assumption matters.

Your task: **check every assumption the rule makes and tell us whether it is solid.** Where
it is not, give a concrete case. Be specific and do not soften. Every finding will be
checked by running the code.

## The repository, pinned to one commit

All files are at commit `72f6caf93341fd0d56ff442cf64e9fe7b86b4551` of
`https://github.com/James-AdaptIntel/uk-proved-rules`. Raw files are at
`https://raw.githubusercontent.com/James-AdaptIntel/uk-proved-rules/72f6caf93341fd0d56ff442cf64e9fe7b86b4551/<path>`.

Read these, in this order:

1. `rules/motor_finance_redress/README.md`: the plain-words page. It quotes the sources and
   gives "The rule in ten steps", "What is proved", "Not proved, and tested instead",
   "Readings taken, and the other readings" (readings 1 to 22) and "What is left out".
2. `rules/motor_finance_redress/rule.json`: the inputs, the outputs, the caution, what is
   not covered, and the figures on file.
3. `rules/motor_finance_redress/MODEL.bend`: the rule as a program.
4. `rules/motor_finance_redress/LAWS.bend`: the claims proved about it.
5. `rules/motor_finance_redress/run_model.mjs`: the JavaScript wrapper that checks the input
   and calls the built module.
6. `rules/motor_finance_redress/examples.json`: the worked cases. It is large; sample it,
   and use its shape for your cases.
7. `rules/motor_finance_redress/test_model.py`: the tests, including a second working of
   the answer in Python.
8. `rules/motor_finance_redress/mistakes.py` and `mutation_check.py` (repository root): the
   planted mistakes and the check that runs them.
9. `rules/motor_finance_redress/challenges.json` and `rules/motor_finance_redress/reviews/`:
   59 earlier challenges and two earlier outside reviews. **Do not raise again a point
   already logged there**, unless you can show the outcome recorded is wrong.
10. `index.mjs` and `lib/batch.mjs` (repository root): how the built module is loaded, with
    its hash checked, and how a whole file of agreements is run.

Not sent, and not to be reviewed: `PROOF.bend` and `NAT.bend` (the proofs, checked by
machine) and `motor_finance_redress.mjs` (the module built from `MODEL.bend`, tied to it by
the hash in `motor_finance_redress.mjs.sha256`).

## The sources

Use the published texts, not your memory of them. The README's "Sources" section links
every one. The main ones:

- FCA 2026/19 (CONRED 5):
  `https://api-handbook.fca.org.uk/files/instrument/GLOSSARY-FEES-DISP-CONRED/FCA%202026/19-2026-03-31.pdf`
- FCA 2026/20 (CONRED 6):
  `https://api-handbook.fca.org.uk/files/instrument/CONRED/FCA%202026/20-2026-03-31.pdf`
- Policy statement PS26/3: `https://www.fca.org.uk/publication/policy/ps26-3.pdf`
- Technical Annex 1: `https://www.fca.org.uk/publication/policy/ps26-3-technical-annex-1.pdf`
- The four statements of grounds, the FCA's response, the suspension direction, the list of
  retained rules and the directions of 26 October 2026: all linked from
  `https://www.fca.org.uk/firms/information-firms-motor-finance-complaints/legal-challenge-documents`
- The FCA's statement on errors found in the calculation:
  `https://www.fca.org.uk/news/statements/motor-finance-compensation-scheme-calculation`
- The Consumer Credit (Early Settlement) Regulations 2004 as made:
  `https://www.legislation.gov.uk/uksi/2004/1483/made`

If you cannot open a source you need, say which, and do not guess its words.

## Out of scope

- The internal logic of the proofs. They pass, and every one is rechecked by a kernel
  proved correct in Lean. Look for what a proof cannot show.
- The handling of the time to the first payment. A schedule whose first payment is not one
  calendar month after the agreement is refused, and a change to count that period in days
  is in progress. Do not report it.
- Anything about the payment scam rules elsewhere in the repository.
- Features the README lists under "What is left out". Report a listed exclusion only if
  you can show the list is wrong, or that leaving the case out changes answers the rule
  does give.

## What to check

**A. Every reading (1 to 22).** For each reading in "Readings taken, and the other
readings":
- Is it a fair reading of the words quoted?
- Is there another fair reading the page does not mention?
- Does the code in `MODEL.bend` or `run_model.mjs` do what the reading says?
- How far, in pounds, can the other reading move redress on an ordinary agreement?

Readings 15 to 22 cover payment options 1 and 2, early and part settlement, the
running-agreement cap and negative differentials. They are new since the earlier outside
reviews, so give them the most attention.

**B. Every figure.** Trace each constant in `MODEL.bend` and each entry in `rule.json`'s
figures on file to the paragraph or table of the source that gives it, and check that the
value and its unit match. This covers:
- the scheme dates and the credit limits;
- the high-commission thresholds;
- the commission-repayment conditions;
- the discretionary floor;
- the 5th percentile values and Table 11;
- the multipliers;
- the compensatory interest rate and its floor;
- the caps.
Say which source passage each comes from.

**C. Every assumption not written as a reading.** Look for choices built into the code that
the page does not list:
- day counting and leap years;
- which end of a period counts;
- the monthly rate convention and part-period compounding;
- rounding, and where it happens;
- the order in which caps and floors apply;
- what happens at exact thresholds;
- dates at the boundaries of each scheme;
- zero and very small amounts;
- 0% APR;
- balloons and fees;
- terms of 1 and 120 months.
Treat each one you find as a finding.

**D. The switches.** For each of the seven, does it model the ground it cites, in that
ground's own terms? Is the label "illustration" given wherever it should be? Is any switch
combination incoherent, or does it give a figure where the rule should give none?

**E. The facts taken as given.** The lender's own determinations are inputs:
- the arrangements;
- the exceptions;
- whether each arrangement was adequately disclosed;
- the rebuttals of unfairness and of loss.
Does the code silently assume anything beyond those inputs? Does any input interact with
another in a way the page does not say?

**F. Whether the checks really check.** Without re-verifying any proof:
- Is any claim in `LAWS.bend` vacuous, or narrower than the README's plain sentence for it?
- Is the Python working in `test_model.py` independent of the model, or could it share a
  mistake with it?
- For the planted mistakes, does each one make its named claim false, or only break a
  proof's wording? Which important kind of mistake is not planted?

**G. The wrapper and the batch runner.** Look for:
- inputs `run_model.mjs` refuses where the rule should answer, or answers where it should
  refuse;
- date parsing;
- amount limits;
- how the module's answer is mapped back to JSON;
- whether `lib/batch.mjs` reports every refusal with its reason.

Bend 2 is new, and you may not know its syntax well. A `law` is a theorem statement. Each
`for` line introduces a variable that is universally quantified. `{a == b : T}` is an
equation at type T. `Nat.sub` is truncated subtraction, and `Nat.div` rounds down. The
built module holds whole numbers exactly only below 2^48. Where a finding depends on how
Bend 2 behaves, say so and mark your confidence.

## How to answer

**1. Findings**, numbered, most serious first, at most 30. For each:
- **Severity:**
  - error: a wrong figure, or a check that passes when it should fail;
  - unstated reading: a choice the page does not own up to;
  - gap: something material that is untested or unstated;
  - improvement.
- **Where:** file and line.
- **Finding**, in one or two sentences.
- **The case:**
  - the facts, in the shape of `examples.json`;
  - the answer you believe the rule gives, and why (walk through the code);
  - the answer the source requires;
  - the source's exact words, with the provision number.
- **Size:** the effect in pounds on that case.
- **Confidence:** high, medium or low, with the reason if not high.

**2. Assumptions table.** One row for each of readings 1 to 22, each figure in B, and each
unlisted assumption you found under C. Columns: the assumption; the source passage; sound,
questionable or wrong; and one line of reason. Every row is required. This table is how we
will know the rule is solid, so do not leave a row out because it is sound.

**3. The five hardest cases you tried**, with facts and the answer each should give, so
they can be added to the worked examples.

**4. What you could not check, and why.**

No general advice, no comments on style, no summary of the material. End with one line
naming the model you are.
