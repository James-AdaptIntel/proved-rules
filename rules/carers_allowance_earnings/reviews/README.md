# Outside reviews

Each piece was read against the law by a second model from a different maker (Google
Gemini 4 Neon, `google/gemini-4-neon`, called through OpenRouter on 8 December 2026). The
reviewer was told the proofs already passed and was asked to look for what a proof cannot
show: where the rule parts from the wording, where a claim says less than its plain-words
sentence, and what a reader is not told.

Every finding was then checked against the code and the wording before anything was
changed. Some were wrong, and those are marked.

Each folder holds `prompt.md` (what was asked) and `review.md` (the reply, as received).
The reviews quote file and line numbers from the work as it stood when it was sent, before
the fixes below, so they will not always match the files here.

| Folder | What was reviewed | Cost |
|---|---|---|
| [`design/`](design/) | The design for the earnings model (`DESIGN.md`), before anything was built | $0.45 |
| [`code/`](code/) | The earnings model as built: code, claims and method | $0.80 |

## Carer's Allowance, the design: what was done

The first finding changed the design. The draft left out regulations 6 and 7 of the 1996
Regulations (which weeks a payment belongs to) and so got the number of weeks wrong for
monthly pay and for a one-off bonus. The model as built starts from those two regulations.
The second review, below, went back over all eight findings from this one.

## Carer's Allowance, as built: what was done with each finding

1. **Disregarded weeks feeding an average.** The claim is narrowed and both readings are
   stated. The behaviour is unchanged.
2. **Averaging periods running past the weeks supplied.** Taken. The model now declines to
   average them and the runner refuses them.
3. **Which limit is used to spread a one-off.** Taken. It is the limit in force when the
   payment is due.
4. **Claims shown as general that were not.** Taken in part. The claims on the conditions
   for averaging, whole cycles, absences and the allowance are now general, and the page
   says which claims are about one step. The claims about the cliff and the row on a rise
   in the limit stay as they were: they were checked and say what the page says.
5. **Care charges, and which figure to enter.** Taken in the wording. They are still not
   worked out by the program.
6. **Sources not in what was sent.** The guide was re-read in its current copy.
7. **Behaviours not stated.** Taken. Two one-offs moved into the same weeks are now
   refused.
8. **Exact fractions outgrowing JavaScript numbers.** The built module stops and does not
   answer wrongly, and the runner reports a `RangeError`.
9. **Method.** Planted mistakes added for the order of averaging and where a period
   starts. A change of work pattern part-way and leaving out an unusually high week remain
   unmodelled, and the page says so.
10. **Safeguards for a public calculator.** Not a matter for the model. They were carried
    into the design of the calculator page.
11. **Rounding in two working notes.** Taken.
