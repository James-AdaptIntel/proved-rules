# UK law, written so a machine can check it

Two pieces of UK law, each written as a small program, with statements about that program
proved by machine. One is commercial, one is about public money.

| Folder | The law | What is there |
|---|---|---|
| [`cdpa_duration/`](cdpa_duration/) | How long copyright lasts: section 12 of the Copyright, Designs and Patents Act 1988 | 18 laws (26 formal claims) proved, 21 worked examples, 12 planted mistakes all refused |
| [`carers_allowance_earnings/`](carers_allowance_earnings/) | The Carer's Allowance weekly earnings limit: regulation 8 of the 1976 Regulations and regulations 5 to 8 of the Computation of Earnings Regulations 1996 | 54 claims proved, 71 worked examples, 31 planted mistakes all refused |

Each folder has its own page in plain words: the wording of the law, what has been proved
beside it, the choices of reading that were made, and what is left out.

You can try both in a browser, with nothing to install:

- [When copyright ends](https://www.adaptiveintelligence.tech/prototypes/legal-ai), which
  also sets out the case for the method.
- [Carer's Allowance and earnings: check the weeks yourself](https://www.adaptiveintelligence.tech/prototypes/carers-allowance).

Neither is legal advice, and neither decides anyone's case.

## What "proved" means here

A test tries a rule on a handful of cases. A proved claim is a statement about all of them
at once: any years, any number of authors, any amount of pay. "The order the authors are
listed in makes no difference" is one. "Earning exactly the limit is not over it; a penny
more is" is another.

Each folder follows the same five steps.

| Step | File | What it is |
|---|---|---|
| The law | quoted in `README.md` | The words as made, from legislation.gov.uk |
| A reading | listed in `README.md` | The choices made where the words leave room, written down so they can be disputed |
| The rule | `MODEL.bend` | A small program: facts in, answer out |
| The claims | `LAWS.bend` | Statements about the rule that must hold in every case |
| The proofs | `PROOF.bend`, `NAT.bend` | An argument for each claim, checked line by line by a machine |

The language is [Bend 2](https://bend-lang.com), which calls the claims "laws". Its checker
is itself rechecked by a small kernel that has been proved correct in
[Lean](https://lean-lang.org), a theorem prover, so the result does not rest on trusting
one program.

**What a proof does not show:** that the reading of the law is the right one. A mistake of
interpretation written into both the rule and the claims would pass. That is why every
choice of reading is listed, and why the part worth a lawyer's or an adviser's time is that
list and not the logic.

## What writing it down brought out

Nobody set out to find these. They fell out of stating the law exactly. Each follows from
the reading taken, and a court or tribunal might read the words differently.

- **Finding out who wrote a work can end its copyright early, and backwards in time.** A
  work made in 2000 by an unknown author and first made available in 2060 is protected to
  the end of 2130. Discover in 2100 that the author died in 2001 and the term ended with
  2071, twenty-nine years before the discovery.
- **A co-author identified late can bring an expired copyright back.**
- **A £200 bonus can cost a carer nothing, one week's allowance or a month's**, depending
  on how the same regulations are applied to it.
- **The same monthly salary costs four weeks or five**, depending on how paydays fall
  against benefit weeks.
- **Averaging is a real choice with a real spread.** One ten-week pay history, averaged in
  the ways the regulation allows, loses anything from no weeks to five. Averaging can save
  weeks and it can cost them.

The folder pages give the working for each.

## How it was checked

1. **The proof checker.** `bend PROOF.bend` checks every claim.
2. **A second, proved checker.** `bend PROOF.bend --verdict` rechecks them with the kernel
   proved correct in Lean.
3. **Worked examples.** Answers worked out by hand from the wording (`examples.json`), run
   through the rule.
4. **Planted mistakes.** `mutation_check.py` puts deliberate errors into copies of the
   rule: 69 years for 70, a month taken as four weeks, averaging without the conditions
   the regulation sets. Every one must be refused by the proofs and must change at least
   one worked example. All 43 are.
5. **An outside review.** A second model, from a different maker, read each piece against
   the law and looked for where the two part. Its findings, including the ones that were
   right, are in [`reviews/`](reviews/) with what was done about each.

## Run it yourself

You need [Bend](https://bend-lang.com) 2.0.40 and Node. For the second checker you also
need Lean 4.34.0. On a Mac:

```bash
brew install bend node elan-init
```

```bash
elan toolchain install leanprover/lean4:v4.34.0
```

Then, in either folder:

```bash
bend PROOF.bend
```

```bash
bend PROOF.bend --verdict
```

```bash
node run_model.mjs examples.json
```

```bash
python3 mutation_check.py
```

The first `--verdict` on a machine builds the kernel, which takes about a minute. To see a
mistake refused, change `70n` to `69n` in `cdpa_duration/MODEL.bend` and run
`bend PROOF.bend`: it reports `SOME PROOFS FAIL`.

The tests in [`tests/`](tests/) tie each built JavaScript module to its source by hash and
run the worked examples:

```bash
python3 -m pytest tests
```

## Using the rules

Each folder ships the rule as a plain JavaScript module (`cdpa_duration.mjs`,
`carers_allowance_earnings.mjs`), built by Bend from `MODEL.bend`, with a small wrapper
(`run_model.mjs`) that takes and returns JSON. They have no dependencies and run in a
browser or in Node. The copyright rule is a 12-kilobyte file. Anything that can call a
function can call them, a language model's tool call included: the model handles the
words, and the rule decides.

## How it was made

A language model read the law and drafted the rule, the claims and the proofs, under a
person's direction. The checker refused anything that did not hold. A second model, from a
different maker, challenged the result, and each of its findings was checked against the
code and the wording before anything was changed. Section 12 took a day. The earnings
rules, two sets of regulations, took less than a day more.

What is left for people is the part only they can do: deciding whether each reading is the
right one. That is a short list for each piece of law, and it needs no logic to review.

## Where this comes from

[Adaptive Intelligence](https://www.adaptiveintelligence.tech) is an AI consulting and
engineering firm in Oxford. The method is already in use at TrackForge, a company that grew
out of this work, where the rules that decide who can claim what on a piece of music are
written as proved models and the production code is tested against them.

This was prompted by [Lexifina's work](https://lexifina.com/blog/logical-errors-in-us-law)
on United States federal law and by a public call for anyone doing the same for UK law.

## Take it

The code is under the [MIT licence](LICENSE): copy it, change it, build on it.

The most useful things to send back are a reading you think is wrong, with the wording
that says so, and a set of facts where the rule gives an answer the law does not. Open an
issue, or [get in touch](https://www.adaptiveintelligence.tech/contact).

## Sources

Statute and regulation text is from legislation.gov.uk
([section 12](https://www.legislation.gov.uk/ukpga/1988/48/section/12),
[the 1976 Regulations](https://www.legislation.gov.uk/uksi/1976/409/regulation/8),
[the 1996 Regulations](https://www.legislation.gov.uk/uksi/1996/2745)), read 8 December
2026. Contains public sector information licensed under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
The MIT licence covers the code and the commentary, not the quoted legislation or
guidance.
