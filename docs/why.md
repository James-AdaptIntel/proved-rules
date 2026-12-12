[← Back to README](../README.md)

# Why Proved Rules exists

## Not "the law in Lean"

If you have seen a country's law put "into Lean" recently, this is a different thing, and
the difference matters if you are going to rely on an answer.

- **The meaning is the program.** Each rule here is one provision or one scheme, written as
  a program whose answer is the rule's answer, with claims about that program proved.
  Putting a whole statute book into a prover can check its structure at scale: that
  references point somewhere and definitions do not collide. A proof says nothing about
  what the law requires until the meaning of each provision is written down too, and
  checked against the words.
- **A proof is about a reading, and we say so.** A machine can show a rule keeps its
  claims. It cannot show the words were read the right way. So every choice of reading is
  listed, every answer carries a caution saying the reading has not been shown right, and
  the readings are open to specialist review and to [challenge](../README.md#contribute) from
  anyone.
- **Tested where proofs cannot reach.** Worked examples at the edges, deliberate mistakes
  the checks must catch, and every quotation checked word for word against its source
  every week.

Lean is used here too, to recheck the proofs. That is not what makes a rule worth relying
on. [Why no single proof covers the law](#why-no-single-proof-covers-the-law) sets out the
whole argument.

## Infrastructure, not another web calculator

Some of these rules already have a calculator on a website somewhere. This is a different
category of software, and the difference is the point.

### 1. An unbroken chain of custody, from Parliament to the screen

Most legal and operational software breaks trust at every handoff: statute, policy memo,
guidance, developer ticket, hand-coded logic, stale deployment. Here, the loop is closed.

- **Written from the source.** Each rule starts from the legislation or the scheme itself,
  not a summary of it, and quotes it. Every choice of reading is listed in plain English
  where it can be disputed, with what the other reading would give where it can. Where
  statute, FCA guidance or pending appeals admit more than one reading, the rule exposes
  each grey area as an explicit typed switch rather than burying a guess in code.
- **Machine-proved and rechecked.** Every claim is proved in Bend 2, rechecked by a small
  kernel itself proved correct in Lean, and stress-tested against deliberate planted
  mistakes: 512 across the library, all refused. See [How it works](../README.md#how-it-works).
- **Hash-pinned.** Each built JavaScript module is tied by SHA-256 to the model it was
  built from, `index.mjs` refuses a module that does not match, and every answer carries
  the rule's status, caution, sources and review date.

### 2. Drop-in legal determinism for the AI era

Every charity, bank, council and startup building an AI assistant faces the same blocker:
language models are fluent, but they hallucinate arithmetic and statutory edge cases. Any
assistant can call these rules over the Model Context Protocol, or a program can call them
directly. See [Quickstart](../README.md#quickstart).

- **No hallucinations on the rule, once it is called.** Facts go in; the rule's answer
  comes out, with its status, a caution to pass on, its sources and what it does not cover.
  A model offered the tool does not always call it, so an assistant should make the call
  and show the rule's answer itself: see [building on the tools](../mcp/README.md#if-you-build-an-assistant-on-these-tools).
- **No data leaves the user's machine.** The modules run locally with no keys, no remote
  server and no per-call cost.
- **Outlasts any one model.** Models improve every few months. The proved rule underneath
  stays true.

### 3. Audit and testing plumbing at national scale

A web form serves one person at a time. A proved rule is a small file other software calls,
and a reference oracle.

- **Test before you pay.** Departments, banks and payroll vendors can test their own
  software and guidance against the reference rule before launch, and again whenever the
  law changes.
- **Find everyone affected, fast.** When an error surfaces, run the rule across historical
  records in seconds rather than reviewing case by case for years.
- **Show the spread, not a guess.** Where the law leaves discretion or open legal
  readings, a rule exposes the options as switches so counsel or an organisation can run
  whole-book what-if checks and see how far apart the answers are, as the Carer's
  Allowance, motor finance, EU record disposition and UK MiFIR rules do.

The calculators on our pages are there to show the rules working. The rule underneath is
what this library is for.

## Why no single proof covers the law

Putting the law into a theorem prover does not, by itself, make an AI's answer to a legal
question safe to rely on. "Is this law right?" is at least three different questions, and
work on one does not answer the others.

| Question | What it looks at | What a proof can show | What it cannot |
|---|---|---|---|
| **Is the law consistent with itself?** | The text: cross-references, definitions, dates | That a reference points to a provision in force, or that two dates cannot both hold | What any provision means |
| **Can its gaps be exploited?** | Combinations of provisions that give an outcome nobody intended | That, on a given reading, such a combination exists | Whether a court would read it that way |
| **Is it applied as written?** | An answer for one person's facts, set beside what was actually paid or decided | That the answer follows from those facts under a stated reading | That the reading is right, or that the facts were entered correctly |

A fourth question, what the law means in a disputed case, belongs to courts and tribunals.
None of the three settles it.

[Lexifina's work](https://lexifina.com/blog/logical-errors-in-us-law) on United States
federal law is mostly at the first question. This library works at the third: each rule is
a reference that other software, guidance and records can be checked against. Writing a
rule down exactly also turns up gaps of the second kind.

**Inside every layer, a proof is about a reading.** Someone, or some model, decides what
the words mean before anything is written down, and the machine checks only what follows
from that decision. Michael Bommarito's
[account of compiling the law](https://michaelbommarito.com/blog/compiling-the-law/)
gives an example: a minimum of \$3,000 written into a model as 300,000 cents, a hundredfold
error, passed every formal check, a separate model's review and two independent engines
that agreed with each other. One test at exactly \$3,000 caught it.

So the proofs here are one of four kinds of check, and each covers what the others cannot.

| Check | What it covers | Where it is |
|---|---|---|
| Proofs | The rule keeps every claim made about it, in every case | `LAWS.bend`, `PROOF.bend` |
| Worked examples and planted mistakes | The answers at the edges are the ones the words give, and the claims are strong enough to catch real errors | `examples.json`, `mistakes.py` |
| Listed readings, with outside review | The words were read the right way | each rule's `README.md`; [reviewers wanted](https://github.com/James-AdaptIntel/proved-rules/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22+Wanted) |
| Challenges | Anyone can still show a rule is wrong, reviewed or not | each rule's `challenges.json` |

A rule is only as good as the weakest of the four. The proofs are the part a machine can
finish; the readings are the part only people can, and they stay open.
