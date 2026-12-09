# Outside reviews

This rule was read by a second model from a different maker (Google Gemini 4 Neon,
`google/gemini-4-neon`, called through OpenRouter on 9 December 2026): against its sources,
and as a code audit. The reviewer was told the claims were checked separately and was asked
to look for what a proof cannot show. A third pass then read the changes. A second reader
of the authors' own (Claude Opus) also read the rule without seeing the record of
challenges.

Every finding was checked against the sources or by running the code before anything was
changed, and every finding is an entry in [`challenges.json`](../challenges.json), with what
came of it.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`sources/`](sources/) | The page, model, claims, runner, description and examples against the source texts | $0.87 |
| [`code/`](code/) | The model, claims, proofs, built module, runner, tests and planted-mistakes check | $1.05 |
| [`confirm/`](confirm/) | The files after the changes made for the two reviews: whether each did what the record said, and what the changes broke | $0.75 |

The first reply to the review against the sources stopped at its length limit, having spent
nearly all its allowance thinking. It is kept as `sources/review-cut-off.md` and cost a
further $0.95. It had already found two real faults, and both were fixed. The request was
sent again with a larger allowance; `sources/review.md` is that reply, and it is complete.
It was sent the same packet, so it describes the work as it stood before those two fixes
and before claims and examples added meanwhile.

Replies quote file and line numbers from the work as it was sent, so they will not always
match the files here. Points a reply says it takes from memory were not relied on without
checking; one, on which court decided the credit card point, was wrong.

## The most serious faults found, and what was done

- **A renovation loan with a guarantee was let past the £60,260 ceiling.** A residential
  renovation agreement must be unsecured in every sense. A new fact asks about other
  security.
- **The page was wrong about old charge cards.** Most were exempt agreements before
  February 2011, so section 75 never reached them.
- **The question about arrangements would have led a card holder to the wrong answer.** It
  now says what an ordinary card purchase is, with the Court of Appeal's words.
- **A broken date comparison would have passed every claim and example.** So would swapped
  reasons. Claims and planted mistakes now cover both.
- **A charge card could be answered favourably by leaving a question out.** The question is
  now required for a running account.
- **A lender that is itself the seller got the answer neither and no more.** The answer now
  says the claim is against that lender.

## What the third pass found

Nine points, all right and all taken. The new summaries of what is exempt left out
conditions; a note on misrepresentation spoke only of England and Wales; section 10(3) was
paraphrased too widely; and two facts about security, left out, were read in the borrower's
favour. The changes made after that reply have been checked by the tests and by hand, not by
another outside pass.

## Not taken, or taken in part

- Agreements made before 20 May 1985 are still refused; only the reason given was wrong.
- The rule does not apply section 10(3) to a running account; it says how to give the
  figure.
- Conditional requirements stay in the descriptions in `rule.json`, not in its schema.
- The library's planted-mistakes check, shared by every rule, was not changed in this review;
  the point was recorded as open. It was changed afterwards, on its own: challenge 33.
