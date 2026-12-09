You are an independent reviewer with expertise in JavaScript, testing and input validation. This is a confirming review. Earlier today a code audit by you of the same rule made nine findings (`reviews/code/review.md`, cut off by your length limit part-way through the ninth; a second run, `reviews/code/review-second-run.md`, added three points). The author checked each and changed the rule; `reviews/README.md` is the record of what was done, under "The code audit". This part of the confirming review covers the wrapper, its description and the tests: findings 2, 4, 5, 7, 8 and 9 and the second run's point on reading grounds twice (10 in the record). A separate part covers the claims.

The rule is a machine-checked model of whether an authorised push payment scam claim over Faster Payments falls within the reimbursement requirement at all. `run_model.mjs` checks the input, splits sums of money into whole millions and what is left over, calls the built module (`app_scam_scope.mjs`, built from `MODEL.bend`, not in the packet: its functions take and return the model's data as plain objects) and lays out the answer. `test_model.py` tests it, with `_by_hand`, the rule written again in Python, and random claims. `rule.json` describes the input and the answer, and is what callers read first. `examples.json` holds 34 worked examples, run through the wrapper by the library's checker.

Since the earlier audit the input also changed for the review against the sources: the payer has a new required fact `service_user`; the sending account no longer has `provided_to_a_service_user`; every failure with no code of its own now gives code vii.

## The packet

In `rule/`: `run_model.mjs`, `rule.json`, `test_model.py`, `examples.json`, `MODEL.bend` (for reference).
In `reviews/`: `README.md` (the record), `code/review.md` and `code/review-second-run.md` (your earlier replies).

All the files are below this brief, each between `===== FILE` and `===== END OF` lines, the files in `rule/` with line numbers.

## What to check

A. Findings 2, 4, 5, 7, 8 and 9 and point 10: done as the record says, and right?
B. The wrapper: find any input it now answers wrongly, refuses wrongly, or answers when it should refuse, including through the new `service_user`, the year 0000, own and inherited properties, getters, grounds that are not a list, seven grounds, and the order of its checks. Does `rule.json` describe exactly what the wrapper accepts and gives (required fields, limits, `maxItems`, `uniqueItems`, descriptions of `reimbursable` and the codes)?
C. The tests: does the start-date sweep, the names test, the coverage count and each new refusal test test what it says? Does `_by_hand` still share any of the model's logic so closely that a mistake in both would pass?
D. The worked examples: work by hand every example whose answer is code vii, and the new ones (two payments on 31 December 2023 and 30 September 2024; the firm of ten that is a charity; party to the fraud alone; claiming dishonestly alone; the payer who is not a service user). Report any you disagree with.
## How to answer

Your reply and your reasoning together are limited to 65,536 tokens, and an earlier review of this rule was cut off by that limit. Keep your reasoning to what the questions need, keep the reply under 5,000 words, and finish every finding you start.

First, a table with one row for each finding of the earlier review that is in your scope: the finding's number, **Done as the record says?** (yes, in part, or no) and one line of evidence (file and line).

Then numbered findings, most serious first: anything a change got wrong, anything it broke elsewhere, anything the record says was done that was not, and anything in your scope the earlier review missed. For each: **Severity** (error: the work says or does something wrong; gap: something material is missing; improvement), **Where** (file and line), **Finding** in one or two sentences, **Evidence** (the exact wording or code, and a concrete case), **Suggested change**, **Confidence** (high, medium or low, with the reason if not high).

Then "Things I could not check" and "What is sound" (only points you actually tested). No general praise and no summary of the material.

## Files sent

- `rule/run_model.mjs`
- `rule/rule.json`
- `rule/test_model.py`
- `rule/examples.json`
- `rule/MODEL.bend`
- `reviews/README.md`
- `reviews/code/review.md`
- `reviews/code/review-second-run.md`
