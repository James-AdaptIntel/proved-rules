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
| 1.1 | A foreign joint work with one author living and a co-author already recorded as dead gets no date, though the UK term cannot end before 70 years after that death | Confirmed, and still open | Made 1990, protected at home until 2080, one author living, a co-author who died in 2025: the UK term cannot end before 2095, so 2080 could be given, and the model says no date yet. Reading choice 7 already said the floor was simple and that a co-author recorded as dying later would put it later. The reviewer's change was tried in a copy and gives 2080. It was not made, because laws 2 and 5 as written then fail: they count no date yet as longer than any date, so a recorded death that turns it into a date looks like a shorter term (with a co-author who died in 2000 the answer stays no date yet; with one who died in 2025 it becomes 2080). Making the change means restating those two laws, and no law is weakened here without the authors deciding it. Until then the case is a worked example with today's answer, and reading choice 7 says what is not answered and why. |

The rule now has 22 worked examples. Its 18 laws are 26 formal claims: 22 hold in every
case and 4 are about a single case.
