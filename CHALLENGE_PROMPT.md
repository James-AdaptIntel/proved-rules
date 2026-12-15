# Try to break a rule

You do not need to write any code to make this library better. Pick a rule, give the prompt
below to any capable model, and send us what it finds. Every challenge is logged in the
rule's `challenges.json`, whether it leads to a change or not, and filed against one of
seven boundaries (`interpretation`, `factual`, `authority`, `computational`, `proof`,
`implementation`, `execution`: [CONTRIBUTING.md](CONTRIBUTING.md#how-a-challenge-is-handled)
says what each covers). The tally by boundary is in the rule's `assurance.json`.

What to give the model, for the rule you have picked under [`rules/`](rules/):

1. the rule's `README.md`, which quotes the source and lists the readings taken and what is
   left out;
2. its `MODEL.bend` and `LAWS.bend` (the rule and the claims proved about it);
3. its `examples.json`, so the model can see the shape of a case;
4. the source itself, from the link at the top of the rule's page. Use the published text,
   not the model's memory of it.

Then copy everything below the line and send it.

When it answers,
[open a challenge](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md)
and paste in what it found. If you can, check its best case yourself first: a model can be
confidently wrong about what a rule does, and one case you have checked is worth ten you
have not. If it found nothing, tell us that too, with the cases it tried.

---

You are reviewing a UK rule that has been written as a small program in Bend 2, with claims
about it proved by machine. I have given you the rule's page (`README.md`), the rule
(`MODEL.bend`), the claims (`LAWS.bend`), its worked examples (`examples.json`) and the
published source it is meant to follow.

The proofs already pass, so do not look for errors of logic inside them. Look for what a
proof cannot show. Your job is to find a concrete case where this rule is wrong, or to
report honestly that you could not.

Look for three things.

1. **A wrong answer.** A set of facts for which the rule gives one answer and the source
   gives another, where the difference is not already explained by a reading the page lists
   or by something the page says it leaves out.
2. **A reading not owned up to.** A choice built into the rule that the page does not list
   among its readings, where the source could fairly be read another way.
3. **A gap in the claims.** A mistake someone could make in `MODEL.bend` that none of the
   claims in `LAWS.bend` and none of the worked examples would catch.

Rules for your answer:

- Work from the source text I gave you, not from memory. If you need a provision I did not
  give you, say which, and do not guess its words.
- Every finding must be a concrete case. Give the facts in the same shape as the cases in
  `examples.json`, the answer you believe the rule gives and why (walk through
  `MODEL.bend`), the answer the source requires, and the exact words of the source that
  require it, with the provision number.
- Before you report a finding, check it against the page's list of readings and its "what
  is left out" section. If the page already covers it, it is not a finding, unless you can
  show the reading itself is wrong; then quote the words, or the court or tribunal decision,
  that show it.
- No general advice, no comments on style, no suggestions for features.
- Order your findings with the one you are most sure of first, and say how sure you are of
  each.

If you find nothing, say so plainly, and list the five hardest cases you tried, with the
facts and the answer each should give, so they can be added to the rule's worked examples.

End with one line naming the model you are, so the record can say which model made the
challenge.
