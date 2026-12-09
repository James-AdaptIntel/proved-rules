# Outside reviews

Each piece was read against the law by a second model from a different maker (Google
Gemini 4 Neon, `google/gemini-4-neon`, called through OpenRouter on 8 December 2026). The
reviewer was told the proofs already passed and was asked to look for what a proof cannot
show: where the rule parts from the wording, where a claim says less than its plain-words
sentence, and what a reader is not told.

Every finding was then checked against the code and the wording before anything was
changed. Some were wrong, and those are marked.

This folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the fixes below, so they will not always match the files here.

| Files | What was reviewed | Cost |
|---|---|---|
| [`prompt.md`](prompt.md), [`review.md`](review.md) | The section 12 model, laws, page and examples | $1.46 |

## Section 12: what was done with each finding

| # | Finding | Verdict | What was done |
|---|---|---|---|
| 1 | Foreign work, living author: a home date earlier than any possible UK term was left undated | Confirmed | The model now gives the home date when it is no later than 70 years after the year the work was made. Two laws and worked examples added, reading choice 7 rewritten. |
| 2 | The laws only bounded the foreign rule from above | Confirmed | An exact law for the shorter of two dates, a law for no home date, a worked example. |
| 3 | Laws 9 to 13 are about the subsection (3) period, not the final answer | Confirmed | Said on the page, with the 2080 against 2071 consequence, which the model reproduces. |
| 4 | "Every term ends on 31 December" is too strong for terms taken from abroad | Confirmed | Choice 2 calls it a simplification. |
| 5 | Two input behaviours not disclosed | Confirmed | Documented. |
| 6 | Law 6's wording contradicted reading choice 8 | Confirmed | Reworded. |
| 7 | Law 1 omitted "identified in time" | Confirmed | Added. |
| 8 | Law 18's "before" case left out the co-author | Confirmed | Co-author included as unidentified; the answer is still 2071. |
| 9 | No exact law for several known authors | Lower priority | Added (part of law 4). |
| 10 | The build script re-pinned the module without checking the proofs | Confirmed | `build.sh` runs `bend PROOF.bend` first. |
| 11 | The directive says "discloses"; one record is assumed for a song | Lower priority | Article 1(3) of Directive 2006/116/EC read on EUR-Lex; it supports the point. One sentence added to law 17, one to choice 9. |
| 12 | Law 10 has no "made before made available" assumption; the planted-mistakes check had no script | Confirmed | Noted on the page; `mutation_check.py` added. |

One statement inside finding 2 was false: changing `Nat.min(x, y)` to `0n` does not pass
every proof. The point about the laws stood all the same.

## The review of all five rules

An outside review that went through all five rules was passed on by James on 9 December
2026. It is kept as it was received in
[`reviews/all-rules/review.md`](../../../reviews/all-rules/review.md) at the top of the
repository. This project did not send for it, so there is no prompt and no cost to record,
and which model wrote it is not recorded. One of its findings is about this rule. It was
checked by running the code, and it is an entry in [`challenges.json`](../challenges.json).
The number in brackets is the review's own.

| # | Finding | Verdict | What was done |
|---|---|---|---|
| 1.1 | A foreign joint work with one author living and a co-author already recorded as dead gets no date, though the UK term cannot end before 70 years after that death | Right | Reproduced: made 1990, protected at home until 2080, one author living, a co-author who died in 2025. The UK term cannot end before 2095, so 2080 is the shorter term whatever happens, and the model said no date yet. Taken. While a known author is living the model now asks whether the home date is no later than 70 years after the year made or 70 years after a death already recorded for a known author, and gives the home date if so. The case gets 2080. |

**What the change cost.** Two laws were true only because the floor ignored recorded
deaths, and because "no date yet" was counted as longer than any date. Each is refuted by
one case under the new model, so each was restated, not dropped.

- **Law 2** said a later death never gives a shorter term, for every work. Counterexample:
  the work above with a co-author who died in 2000 gets no date yet; with the co-author's
  death recorded as 2025, a later death, it gets 2080. Law 2 is now four claims. The term
  before the country-of-origin rule is never shorter with a later death, for every work.
  The final answer is never shorter where that rule does not apply: a computer-generated
  work, a work from the United Kingdom, a work with a UK author. For every work a later
  death never makes a dated answer earlier. And for every work, if it puts a date where
  there was none, that date is the country of origin's.
- **Law 5** said adding an author who died no later than the last known author changes
  nothing, given an author already identified in time and an added author who is not a UK
  national. Counterexample: the work above with its living author alone gets no date yet;
  add a known co-author, not a UK national, who died in 2025, and it gets 2080. Law 5
  gained a third condition: the added death is no later than the year the work was made or
  than a death already recorded for a known author. A second claim shows the third
  condition is not needed where the country-of-origin rule does not apply.
- **Law 15** had a claim that a home date later than 70 years after the year made gets no
  date yet. It gained the matching condition: and later than 70 years after every death
  recorded for a known author.

**What was added.** Under law 15: a claim that a recorded death within 70 years of the
home date lets the home date apply; a claim that the home date is never given on any other
ground (whenever it is the answer while a known author is living, it is no later than 70
years after the year made, or no later than 70 years after a death recorded for a known
author); and the two cases above as single-case claims. The claims write "a death recorded
for a known author" out for themselves and do not borrow the model's own test. Two worked
examples were added and the reviewer's case now expects 2080. Three planted mistakes were
added: the floor put back to the year made alone, any recorded death counted however
early, and an unidentified author's death counted. Each is refused and each changes a
worked example. With the floor put back, the claim that the co-author who died in 2025
gives 2080 is false, and the reviewer's worked example changes.

**What was not done.** A richer answer, "not fixed yet, but no later than the home date",
would let law 2 stand as it was for every work. It would change what the rule returns, so
it was left out.

The rule now has 24 worked examples and 15 planted mistakes. Its 18 laws are 34 formal
claims: 28 hold in every case and 6 are about a single case.

## The review of the wrapper and rule.json

A second review, of this rule's `run_model.mjs` and `rule.json` against the stricter
checks the payment scam rules were written with, was passed on by James on 9 December
2026. It is kept as it was received in
[`reviews/cdpa-wrapper/review.md`](../../../reviews/cdpa-wrapper/review.md) at the top of
the repository. As with the last one, there is no prompt or cost to record and the model is
not recorded. It found nothing wrong in the model or the laws. It is challenge 14 in
[`challenges.json`](../challenges.json).

| # | Finding | Verdict | What was done |
|---|---|---|---|
| 1 | Called on its own, `run_model.mjs` checks nothing: a missing `died`, `"false"` for a yes or no, a negative or fractional year and a misspelt fact all give a wrong answer, not a refusal | Right | Each reproduced. The wrapper now checks every fact as the scam wrappers do and refuses with a `RangeError`. |
| 2.1 | `authors` has no `maxItems`, and the module walks the list one call deep per author | Right | At most 1000 authors, in `rule.json` and in the wrapper. |
| 2.2 | No `maximum` on the years, so the overflow refusal is only found by running it | Right | Every year has the maximum 281474976710585, which is 2^48 - 1 - 70. The wrapper's catch for the module's overflow string could no longer be reached, so it was removed. |
| 2.3 | `applies_in` is null | Right | Filled in, so the jurisdiction is carried in every answer. |
| 3 | Optionally refuse a year made available, or a death, before the year made | Not taken | Both happen in law. A work is made when it is recorded (section 3(2)), by anyone (section 3(3)): a song performed in public before it was written down, or written down from dictation after its author died. The page says so. |
