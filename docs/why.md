[← Back to README](../README.md)

# Why Proved Rules exists

> **Intelligence where it is needed. Computation everywhere else.**  
> **Name the judgements. Calculate the rest.**

Institutions accumulate reasoning in statutes, regulations, guidance, and scheme rules, then spend continual effort applying those decisions across policies, spreadsheets, and application code. Over time, copies drift away from the written source, interpretations get buried inside implementations, and discrepancies surface years later one case at a time.

Artificial intelligence leaves two choices. You can **employ** intelligence on every record, asking a model to read the rule and work out the answer case by case and getting variable results, or you can **accumulate** intelligence once into small, verifiable, locally executable machinery that people, software, and AI agents can all call.

We fix the smallest possible part of the system (the computational consequences of explicitly stated assumptions) so the largest possible part remains adaptable.

---

## A rule as a function

Once the relevant judgements of law and fact have been named, the computable part of a rule is a function:

```
outcome = F(facts, readings, version)
```

The discipline is deciding what belongs inside `F`. Qualitative assessments and unresolved legal questions do not have to be solved computationally before computation can begin; they move to the boundary and enter as typed arguments (such as whether a customer was vulnerable, whether disclosure was adequate, or which reading of a provision applies).

Across a population, execution is separate from analysis:

- **Population execution:** applying the rule to prepared records gives per-record outcomes `Y_i = F(X_i, R, V)`, producing `P(R, V) = (Y_1, ..., Y_N)` (or `Y_i = F(X_i, R_i, V_i)` where records span multiple regimes or cohorts).
- **Population analysis:** an aggregation or summary operation `A(R, V) = G(P(R, V))` computes totals, reportable counts, refusals, distributions, or reconciliation deltas against existing software, without letting an analyst or AI agent alter `F`.

Holding two arguments constant while varying the third turns one function into multiple tools:

| Hold constant | Vary | What it shows |
|---|---|---|
| `readings`, `version` | `facts` | How the rule applies to an individual case or a whole book |
| `facts`, `version` | `readings` | Where competing legal interpretations change the result and by how much |
| `facts`, `readings` | `version` | What a regulatory amendment or historical regime change moves |

Where a rule exposes multiple switches, **a scenario is an admissible assignment of findings, not an arbitrary combination of switches**. Two readings that change nothing individually can interact jointly, and readings that apply consistently across a book constrain which population extremes can occur together.

---

## Unknown is not no

A conventional calculator exists to return a figure. A proved rule also says when an answer cannot legitimately be returned, distinguishing:

- a **determination** (for example, `£0`, a redress figure, a date, or a scope verdict),
- a **spread across readings** where the source leaves open choices,
- **no figure / inapplicable** where the rule does not produce a figure in those circumstances, and
- a **refusal** where mandatory facts or conditions are not met. An unestablished fact is never silently read as `false` or zero.

Evaluating a rule separates three independent properties:

| Property | Question |
|---|---|
| **Completeness** | Have all relevant findings been supplied? |
| **Determinacy** | Do the established findings suffice to determine the requested outcome? |
| **Correctness** | Are the findings, reading, and computation actually right? |

An incomplete record can support a determinate answer, while a complete record can support a wrong answer. Asking for the **smallest additional judgement, fact, or authority** required to settle a result turns universal quantification (`∀`) into two distinct capabilities:

1. **Verification:** proving that stated properties hold for every valid input in the model's domain, not only tested examples.
2. **Discovery:** proving structural propositions that no run over a non-exhaustive sample can show by observation alone. One example is the formal proof in [Research Note 001](../studies/firds_uk_underlying_001/README.md) ([`rca_insufficiency.bend`](../studies/firds_uk_underlying_001/formal/rca_insufficiency.bend)) showing that `Upcoming RCA` alone cannot determine UK MAR 14 transaction-reporting scope under the modelled reading.

---

## Seven boundaries of a proved rule

The seven boundaries sit at the edges of `F`: three governing what enters, two governing the function itself, and two governing the compiled machinery. Together they provide a working taxonomy for locating where any discrepancy or disagreement belongs.

```
             THE WORLD OUTSIDE THE RULE

       Source             Evidence            Authority
         |                   |                    |
         v                   v                    v
   Interpretation         Factual             Authority
      boundary            boundary             boundary
         |                   |                    |
         +-------------------+--------------------+
                             |
                             v
      +----------------------------------------------+
      |                                              |
      |                A PROVED RULE                 |
      |                                              |
      |     outcome = F(facts, readings, version)    |
      |                                              |
      |            Computational boundary            |
      |       What follows without judgement?        |
      |                                              |
      |            ----- Proof boundary -----        |
      |      What have we established about it?      |
      |                                              |
      +----------------------+-----------------------+
                             |
                   Implementation boundary
                             |
                             v
                  Executable local module
                             |
                     Execution boundary
                             |
                             v
            ONE RECORD OR AN ENTIRE POPULATION
               People  •  Software  •  AI agents
```

| Boundary | Question it answers | In this repository |
|---|---|---|
| **1. Interpretation** | Which wording applies, and what does it mean? | `sources.json` (checked weekly word for word), numbered readings in each rule's `README.md`, typed switches |
| **2. Factual** | What is established about this case? | Input schemas in `rule.json`, explicit refusals when mandatory fields are missing, `examples.json` |
| **3. Authority** | Who is entitled to adopt a finding? | `status`, `caution`, and `reviewed_by` metadata (`null` until external specialist review); logged `challenges.json` |
| **4. Computational** | What follows without further judgement? | Pure deterministic `MODEL.bend` separated from upstream extraction and AI commentary |
| **5. Proof** | What has been established about that computation? | `LAWS.bend` + `PROOF.bend` rechecked by BendTT (a kernel proved sound in Lean), alongside finite `mistakes.py` checks |
| **6. Implementation** | Does the delivered machinery preserve the model? | Direct compilation from `MODEL.bend`, SHA-256 digests (`<rule>.mjs.sha256`), and worked-example / differential tests |
| **7. Execution** | How is the machinery applied across the real population? | Dependency-free local `.mjs`, `lib/batch.mjs`, `browser.mjs`, and `mcp/server.mjs` |

At each boundary, we distinguish separately what is **stated**, what is **enforced**, what has been **proved**, and what remains an **assumption**. Formalisation does not abolish error. Executing the wrong interpretation at population speed is a real risk, so naming the boundaries gives error fewer places to hide. See the [Assurance boundary](assurance-boundary.md) for the exact scope of machine-checked proofs, finite tests, cryptographic hashes, and external responsibilities.

**No invisible influence:** a proved rule is designed so that, within its specified execution environment, commentary, confidence, and caller identity are not inputs to `F`. Any change in output should trace to a changed finding, version, implementation, or execution condition; an unexplained change is a defect to investigate.

---

## Infrastructure for software and AI agents

| | Reading buried in code | Reading explicit and variable |
|---|---|---|
| **Intelligence applied on each case** | General prompting and opaque reasoning | Structured AI analysis under specified assumptions |
| **Intelligence applied when building the rule** | Conventional software and hardcoded rules engines | **A proved rule** *(and switchable spreadsheets)* |

A well-structured spreadsheet with assumption switches occupies the same bottom-right corner. What separates a proved rule is proving mathematical properties over **every** valid input in the model's domain, testing deliberate mutations, pinning the compiled module by SHA-256, and exposing it locally for batch runs and AI tools.

Over the Model Context Protocol ([`mcp/README.md`](../mcp/README.md)), an assistant extracts candidate facts, identifies what is missing, invokes the local rule, and explains the result, without guessing the arithmetic or sending customer records off the machine. Because verified rules accumulate independently of the models that helped draft them, better models make rules cheaper to build and check without invalidating the library already built.

---

## Not "the law in Lean"

If you have seen a country's statute book put "into Lean" recently, this is a different thing, and the difference matters if you are going to rely on an answer:

- **The meaning is the program.** Each rule in [the library](../README.md#the-library) is one provision or scheme written as an executable program whose answer is the rule's answer, with claims about that program proved. Putting an entire statute book into a prover checks structure at scale (that cross-references resolve and definitions do not collide) but proves nothing about what a provision calculates until its operational meaning is written down and checked against the text.
- **A proof is about a reading, and we say so.** A proof checker shows that the model satisfies its stated claims under its stated assumptions; it cannot show that the words were read the right way. Every choice of reading is listed on each rule's page, every answer carries `caution` and `reviewed_by` provenance (`null` until reviewed by an independent specialist), and every reading stays open to public [challenge](../README.md#contribute).
- **Tested where proofs cannot reach.** Proofs are rechecked by BendTT (whose consistency, termination, and equality soundness are proved in Lean), while worked examples, deliberate planted mistakes, and weekly verbatim quotation checks test the boundaries that formal proofs do not cover.

[Why no single proof covers the law](#why-no-single-proof-covers-the-law) sets out the complete argument.

---

## Why no single proof covers the law

Putting law into a theorem prover does not, by itself, make an answer safe to rely on. "Is this law right?" is at least three different questions, and work on one does not answer the others:

| Question | What it looks at | What a proof can show | What it cannot |
|---|---|---|---|
| **Is the law consistent with itself?** | The text: cross-references, definitions, dates | That a reference points to a provision in force, or that two dates cannot both hold | What any provision means |
| **Can its gaps be exploited?** | Combinations of provisions giving an unintended outcome | That, on a given reading, such a combination exists | Whether a court would read it that way |
| **Is it applied as written?** | An answer for one set of facts beside what was paid or decided | That the answer follows from those facts under a stated reading | That the reading is right, or that the facts were entered correctly |

A fourth question, what the law means in a disputed case, belongs to courts and tribunals. None of the three settles it.

[Lexifina's work](https://lexifina.com/blog/logical-errors-in-us-law) on United States federal law works mainly on the first question. This library works mainly on the third: each rule is an explicit reference that software, guidance, and records can be checked against (and writing a rule down precisely also surfaces gaps of the second kind).

**Inside every layer, a proof is about a reading.** Someone decides what the words mean before anything is formalised, and the checker verifies only what follows from that decision. Michael Bommarito's [account of compiling the law](https://michaelbommarito.com/blog/compiling-the-law/) gives a sharp example: a minimum of \$3,000 written into a model as `300,000` cents, a hundredfold error, passed formal checks, an independent model review, and two separate engines that agreed with each other. One boundary test at exactly \$3,000 caught it.

So machine-checked proofs are one of four complementary checks, and each covers what the others cannot:

| Check | What it covers | Where it lives |
|---|---|---|
| **Proofs** | The model keeps every claim made about it across the claim's domain | `LAWS.bend`, `PROOF.bend` |
| **Worked examples and planted mistakes** | Edge answers match the source text, and the claims are strong enough to reject deliberate errors | `examples.json`, `mistakes.py` |
| **Listed readings, with outside review** | Whether the source wording was read accurately | Each rule's `README.md`; [reviewers wanted](https://github.com/James-AdaptIntel/proved-rules/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22+Wanted) |
| **Challenges** | Anyone can show a rule is wrong; every challenge is logged whether it changed the rule or not | Each rule's `challenges.json` |

**How the last two work in practice.** No single model's answer is trusted, including the answer of the model that helped write the rule. Each rule goes to models from other makers with a fixed, public brief ([CHALLENGE_PROMPT.md](../CHALLENGE_PROMPT.md)): find a concrete case where the rule gives one answer and the source another. A finding counts only once the case has been run or the text checked, because a reviewing model can be confidently wrong as well; where the rule was right, the challenge is logged as `held`. What review cannot supply is authority: `reviewed_by` stays `null` until a qualified person has checked the readings. Totals by outcome and by boundary are in [assurance-register.json](assurance-register.json), and the steps are set out in the [README](../README.md#how-it-is-checked).

A rule is only as reliable as the weakest of these four boundaries. See [Assurance boundary](assurance-boundary.md), the [README](../README.md), and the essays at [provedrules.com/writing](https://provedrules.com/writing) for how each rule is built, hashed, and checked.
