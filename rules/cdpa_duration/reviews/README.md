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
