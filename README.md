# The Rules

**Written UK, EU and financial regulatory rules, turned into machine-proved software, ready for the AI era.**

Every year, billions of pounds are mispaid, disputed or wasted because the rules in Acts,
regulations and contracts drift apart from the guidance, spreadsheets and software that
apply them. As AI assistants enter public and financial life, asking a language model to
guess the law makes that problem worse.

The Rules turns written UK, EU and regulatory rules into small, dependency-free,
machine-checked modules that run anywhere: in a browser, locally across millions of
records, inside enterprise test suites, or behind any AI assistant. Each rule is written
as a small program with switchable legal readings where the wording leaves room for
interpretation, with claims about that program proved by machine, and built into a plain
JavaScript file anyone can run.

**The AI handles the conversation. The proved rule decides.**

The open library holds ten rules — 1,079 claims proved, 541 worked examples, and 512
planted mistakes all refused — across UK statutory and benefit law, payment-scam
reimbursement schemes, FCA motor finance redress, EU institution record disposition, and
UK MiFIR / FCA MAR 14 transaction reporting scope. Law is the first example, not the
limit: the same method fits any written rule that decides an outcome for people, such as
a benefit regulation, a compensation scheme, a planning limit or a pay calculation. The
library is meant to grow, and [anyone can add to it](#add-to-it).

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
  the readings are open to specialist review and to [challenge](#try-to-break-a-rule) from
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
  mistakes: 512 across the library, all refused. See [How it is checked](#how-it-is-checked).
- **Hash-pinned.** Each built JavaScript module is tied by SHA-256 to the model it was
  built from, `index.mjs` refuses a module that does not match, and every answer carries
  the rule's status, caution, sources and review date.

### 2. Drop-in legal determinism for the AI era

Every charity, bank, council and startup building an AI assistant faces the same blocker:
language models are fluent, but they hallucinate arithmetic and statutory edge cases. Any
assistant can call these rules over the Model Context Protocol, or a program can call them
directly. See [Using the rules](#using-the-rules).

- **No hallucinations on the rule, once it is called.** Facts go in; the rule's answer
  comes out, with its status, a caution to pass on, its sources and what it does not cover.
  A model offered the tool does not always call it, so an assistant should make the call
  and show the rule's answer itself: see [building on the tools](mcp/README.md#if-you-build-an-assistant-on-these-tools).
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

## The library

| Rule | Area | Where the rule is written | What is there | Challenged | Status |
|---|---|---|---|---|---|
| [How long copyright lasts](rules/cdpa_duration/) | Copyright | Section 12 of the Copyright, Designs and Patents Act 1988 | 18 laws (34 formal claims: 28 for every case, 6 single cases) proved, 24 worked examples, 15 planted mistakes all refused | [15 challenges: 15 changed, 0 held](rules/cdpa_duration/challenges.json) | Proved |
| [The Carer's Allowance weekly earnings limit](rules/carers_allowance_earnings/) | Benefits | Regulation 8 of the 1976 Regulations and regulations 5 to 8 of the Computation of Earnings Regulations 1996 | 58 claims proved (42 for every case, 16 single cases), 78 worked examples, 34 planted mistakes all refused | [26 challenges: 24 changed, 2 held](rules/carers_allowance_earnings/challenges.json) | Proved |
| [Reimbursing the victim of a push payment scam](rules/app_scam_reimbursement/) | Money and consumer rights | Pay.UK's Faster Payments reimbursement rules (Schedule 4) and the Payment Systems Regulator's Specific Requirement 1 | 205 claims proved (153 for every case, 52 single cases), 96 worked examples, 89 planted mistakes all refused | [76 challenges: 67 changed, 8 held, 1 open](rules/app_scam_reimbursement/challenges.json) | Proved |
| [Reimbursing the victim of a push payment scam sent by CHAPS](rules/chaps_scam_reimbursement/) | Money and consumer rights | The Bank of England's CHAPS reimbursement rules (Annex A to the CHAPS Reference Manual), set beside the Faster Payments rules | 79 claims proved (62 for every case, 17 single cases), 35 worked examples, 31 planted mistakes all refused | [34 challenges: 32 changed, 2 held](rules/chaps_scam_reimbursement/challenges.json) | Proved |
| [The time limits for reimbursing a push payment scam](rules/app_scam_deadlines/) | Money and consumer rights | Pay.UK's Faster Payments reimbursement rules (Schedule 4), rules 3.3, 4.5 to 4.9 and 5.7, and Specific Requirement 1 | 68 claims proved (31 for every case, 37 single cases), 29 worked examples, 45 planted mistakes all refused | [31 challenges: 26 changed, 4 held, 1 open](rules/app_scam_deadlines/challenges.json) | Proved |
| [Is a push payment scam claim covered at all?](rules/app_scam_scope/) | Money and consumer rights | Pay.UK's Faster Payments reimbursement rules (Schedule 4), rules 3.2 and 3.10 and section 10, Specific Direction 20, and the regulator's Compliance Data Reporting Standard, metric 2.3 | 106 claims proved (91 for every case, 15 single cases), 35 worked examples, 46 planted mistakes all refused | [52 challenges: 51 changed, 1 held](rules/app_scam_scope/challenges.json) | Proved |
| [Is the lender liable too? Purchases on a credit card or a loan](rules/section_75_cca/) | Money and consumer rights | Sections 75 and 75A of the Consumer Credit Act 1974 | 124 claims proved (94 for every case, 30 single cases), 44 worked examples, 50 planted mistakes all refused | [48 challenges: 42 changed, 3 held, 3 open](rules/section_75_cca/challenges.json) | Proved |
| [Motor finance commission redress, with the Upper Tribunal's choices as switches](rules/motor_finance_redress/) | Money and consumer rights | The FCA Handbook, CONRED 5 and CONRED 6 (instruments FCA 2026/19 and FCA 2026/20), most of it suspended by the Upper Tribunal | 312 claims proved (207 for every case, 105 single cases), 132 worked examples, 152 planted mistakes all refused | [83 challenges: 72 changed, 8 held, 3 open](rules/motor_finance_redress/challenges.json) | Proved |
| [EU and EIB record disposition and hold gating](rules/eu_record_disposition/) | EU institutions and records | Regulation (EU) 2018/1725, Council Regulation (EEC, Euratom) No 354/83 (as amended by Regulations 1700/2003 and 2015/496), and the EIB Historical Archives Q&A / Data Protection Statement | 34 claims proved (34 for every case, 0 single cases), 30 worked examples, 23 planted mistakes all refused | [11 challenges: 8 changed, 0 held, 3 open](rules/eu_record_disposition/challenges.json) | Proved |
| [UK transaction reporting instrument scope (UK MiFIR Art. 26(2) and FCA MAR 14)](rules/uk_transaction_reporting_scope/) | Money and consumer rights | Regulation (EU) No 600/2014 (UK MiFIR), Article 26(2), FCA PS26/15, and FCA Handbook MAR 14 (from 3 April 2028) | 59 claims proved (37 for every case, 22 single cases), 38 worked examples, 27 planted mistakes all refused | [9 challenges: 7 changed, 2 held](rules/uk_transaction_reporting_scope/challenges.json) | Proved |

**Challenged** counts every attempt to find fault with the rule, and what came of it:
"changed" means something was put right as a result, "held" means the rule stood, and
"open" means it is not yet settled. So far
every challenge has come from us: from the outside reviews we commissioned and from our
own reading of the rules. The next ones should come from you: see [Try to break a rule](#try-to-break-a-rule).

**Proved** means every check described below passes. **Reviewed** means a lawyer, adviser
or other specialist has also checked the list of readings the rule takes, and their review
is linked. One review is enough for Reviewed; we aim for at least two, by people who did
not see each other's work first, and the table will show how many there have been. A
review does not close a rule: it stays open to challenge from anyone, and every challenge
is logged as before. None of the rules has been reviewed yet; each area has an issue
asking for reviewers.

Each rule has its own page in plain words: the wording of the source, what has been proved
beside it, the choices of reading that were made, and what is left out.

These can be tried in a browser, with nothing to install and zero data leaving your
machine, at [provedrules.com](https://provedrules.com/) (see also
[the open library](https://provedrules.com/library) and
[how each rule is written, proved and checked](https://provedrules.com/method)):

- [UK MiFIR & FCA MAR 14: whole-book blotter audit and 9 legal readings](https://provedrules.com/uk-transaction-reporting-scope) — and the [4-stage reporting pipeline walkthrough](https://provedrules.com/uk-transaction-reporting-pipeline).
- [Motor finance commission redress (CONRED 5 and 6)](https://provedrules.com/motor-finance), with seven Upper Tribunal switches and a 10,000-agreement synthetic book.
- [Push payment scams: Faster Payments and CHAPS reimbursement, time limits and reconciliation](https://provedrules.com/app-scams).
- [EU and EIB record disposition and hold gating](https://provedrules.com/eu-record-disposition), with 4 switchable readings and OpenText Extended ECM RM reconciliation.
- [Carer's Allowance weekly earnings limit](https://provedrules.com/carers-allowance).
- [When copyright ends](https://provedrules.com/copyright).

Nothing here is legal advice, and nothing here decides anyone's case.

## Add to it

One shared, checked library is more use than many separate copies, so the aim is for new
rules, and faults found in the existing ones, to come back here. There are four ways to
help, and only one of them needs code.

- **The quickest: [try to break a rule](#try-to-break-a-rule).** Point a model of your
  choice at one and send us what it finds.
- **If you build software:** add a rule. [CONTRIBUTING.md](CONTRIBUTING.md) is the
  step-by-step guide, and [STARTER_PROMPT.md](STARTER_PROMPT.md) is a prompt you can give
  a coding assistant to draft one with you. One command, `python3 check.py`, runs every
  check, and the same check runs on every pull request.
- **If you know a subject** (law, welfare advice, planning, payroll, any field with written
  rules): you do not need to read code. Read the list of readings on a rule's page and
  [say where one is wrong](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md),
  or [suggest a rule](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=suggest-a-rule.md)
  that is worth doing.
- **If you run an advice service, a charity or a product:** take the built modules and use
  them. See [Using the rules](#using-the-rules).

### Try to break a rule

A rule that has been attacked many times, by different people with different models, and
put right each time it was wrong, is worth more than one nobody has tested. So every rule
keeps a public record of the challenges made to it, in its `challenges.json`, and the table
above shows the count.

To add to it, give [CHALLENGE_PROMPT.md](CHALLENGE_PROMPT.md) to any capable model along
with a rule's page and its source, and
[send us what it finds](https://github.com/James-AdaptIntel/proved-rules/issues/new?template=challenge-a-reading.md).
One condition keeps this useful: a challenge must give a concrete case. The facts, the
answer the rule gives, the answer the source gives, and the words of the source that say
so.

Every challenge is logged, whether it leads to a change or not. If it shows a fault, the
rule is fixed and your case joins its worked examples for good. If the rule stands, the
record says why. An honest attempt that finds nothing is worth logging too, with the cases
that were tried.

### Rules worth doing next

[WISHLIST.md](WISHLIST.md) lists rules worth writing down and proving, grouped into tracks:
a large system broken into pieces small enough for one person to finish. Each piece says
where the rule is written, what it would settle, how big the system it governs is, whether
an official calculator already exists, and where to start. Every figure there was read from
its source.

| Track | Proved | Wanted |
|---|---|---|
| Benefits | 1 | 2 |
| Tax | 0 | 3 |
| Planning | 0 | 5 |
| Renting | 0 | 2 |
| Education | 0 | 2 |
| Pay and work | 0 | 5 |
| Councils | 0 | 2 |
| Money and consumer rights | 7 | 3 |
| Buying for the public | 0 | 1 |
| Travel and trade | 0 | 3 |
| Copyright | 1 | 0 |
| EU institutions and records | 1 | 0 |

To take one, open an issue saying so, so that two people do not do the same work.

### Beyond public law

The library is open under the MIT licence, and the same method applies wherever an
organisation has complex written rules that cannot afford to drift:

- **Financial services, insurance and pensions:** policy wordings, excesses and sub-limits,
  FCA redress and interest calculations, pension tax allowances, and scheme commutation
  rules.
- **Commercial contracts and royalties:** tiered rebates, SLA penalty credits, rent reviews,
  construction payment-notice deadlines (JCT/NEC), and multi-party revenue waterfalls.
- **Utilities, health and local services:** Ofgem/Ofwat automatic compensation standards,
  social care means-testing, and business-rates relief.
- **AI agent guardrails:** company spending limits, refund rules and approval hierarchies
  compiled into proved tools, so an AI agent checks the rule instead of guessing it from a
  prompt.

To have your own rules written and proved this way, and run across your own records,
privately, [talk to Adaptive Intelligence](https://provedrules.com/contact).

### Why Britain can lead here

Britain will not out-spend the United States or the Gulf on the computing power that trains
frontier AI models. What it can own is the verified rule layer that lets AI be deployed
safely across public life and commerce. The law is already open data on legislation.gov.uk;
the state is the largest user, with one department alone paying out more than £300 billion
a year under statutory rules; and the world already contracts under English law. The full
case is under [Why it matters](https://provedrules.com/writing/public-services).

## What "proved" means here

A test tries a rule on a handful of cases. A proved claim is a statement about all of them
at once: any years, any number of authors, any amount of pay. "The order the authors are
listed in makes no difference" is one. "Earning exactly the limit is not over it; a penny
more is" is another.

Each rule follows the same five steps.

| Step | File | What it is |
|---|---|---|
| The source | quoted in `README.md` | The words as made, for law from legislation.gov.uk |
| A reading | listed in `README.md` | The choices made where the words leave room, written down so they can be disputed |
| The rule | `MODEL.bend` | A small program: facts in, answer out |
| The claims | `LAWS.bend` | Statements about the rule. Most must hold in every case; the rest each work through one particular case |
| The proofs | `PROOF.bend`, and the lemmas in `base/` | An argument for each claim, checked line by line by a machine |

The language is [Bend 2](https://bend-lang.com), which calls the claims "laws". Its checker
is itself rechecked by a small kernel that has been proved correct in
[Lean](https://lean-lang.org), a theorem prover, so the result does not rest on trusting
one program.

**What a proof does not show:** that the reading of the source is the right one. A mistake
of interpretation written into both the rule and the claims would pass. That is why every
choice of reading is listed, and why the part worth a lawyer's or an adviser's time is that
list and not the logic.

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
rule down exactly also turns up gaps of the second kind, as the next section shows.

**Inside every layer, a proof is about a reading.** Someone, or some model, decides what
the words mean before anything is written down, and the machine checks only what follows
from that decision. Michael Bommarito's
[account of compiling the law](https://michaelbommarito.com/blog/compiling-the-law/)
gives an example: a minimum of $3,000 written into a model as 300,000 cents, a hundredfold
error, passed every formal check, a separate model's review and two independent engines
that agreed with each other. One test at exactly $3,000 caught it.

So the proofs here are one of four kinds of check, and each covers what the others cannot.

| Check | What it covers | Where it is |
|---|---|---|
| Proofs | The rule keeps every claim made about it, in every case | `LAWS.bend`, `PROOF.bend` |
| Worked examples and planted mistakes | The answers at the edges are the ones the words give, and the claims are strong enough to catch real errors | `examples.json`, `mistakes.py` |
| Listed readings, with outside review | The words were read the right way | each rule's `README.md`; [reviewers wanted](https://github.com/James-AdaptIntel/proved-rules/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22+Wanted) |
| Challenges | Anyone can still show a rule is wrong, reviewed or not | each rule's `challenges.json` |

A rule is only as good as the weakest of the four. The proofs are the part a machine can
finish; the readings are the part only people can, and they stay open.

## UK MiFIR & FCA MAR 14 transaction reporting

The [UK transaction reporting scope rule](rules/uk_transaction_reporting_scope/) checks
whether a financial instrument falls within UK transaction reporting on a given UTC
execution date across three periods: current UK MiFIR Article 26(2), temporary FCA
PS26/15 supervisory relief (3 August 2026 to 2 April 2028), and the 3 April 2028 FCA
Handbook MAR 14 cutover (assuming HM Treasury repeals statutory UK MiFIR Article 26(2)).
It exposes **9 switchable legal readings** over 59 proved claims, 38 worked examples and
27 planted mistakes, all refused (`reviewed_by: null`, not legal advice).

### 4-panel whole-book blotter audit

Both the [browser workspace](https://provedrules.com/uk-transaction-reporting-scope) and
the local multi-core runner [`studies/mifir_blotter/run.mjs`](studies/mifir_blotter/run.mjs)
audit a normalised 31-column trade blotter CSV (or a seeded synthetic book) with zero
trade-data egress, producing four panels (plus `exceptions.csv` and `summary.md`):

1. **Panel 1 — Live reconciliation (UTC execution date):** Compares what UK rules require
   against what was reported to an ARM or the FCA, surfacing missed reports (such as Market
   Watch 65 multi-layer immediate-underlying blind spots), unnecessary reports (such as
   deep-underlying traps), excluded non-reportable events (such as repos/SFTs), missing
   reference data, and FCA FIRDS `Upcoming RCA` / T+7 flags. On the 10,000-trade synthetic
   book (`seed 2026`, planted rates rather than market prevalence): `995` missed reports
   (all MW65 chains), `1,510` unnecessary reports (`810` deep-underlying traps), and `126`
   excluded events still reported.
2. **Panel 2 — Temporary FCA relief (PS26/15, 3 Aug 2026–2 Apr 2028):** Separates trades
   eligible for supervisory flexibility (`1,633` / `17.0%`: `990` EU-only and `643` UK EMIR
   FX) from FX and crypto red flags that must still be reported (`403` FX trades without
   UK EMIR cover — `133` non-EMIR UK branch and `270` EMIR same-trade match missing — plus
   `554` cryptoasset derivatives).
3. **Panel 3 — 3 April 2028 cutover (MAR 14):** Replays the same book onto `2028-04-03`:
   `3,516` trades leave scope (EU-only, Gibraltar-only and FX derivatives), `816` EU-listed
   options on UK shares stay reportable under a shifted legal trigger (Limb A → Limb B via
   the underlying UK share — FCA FIRDS tags `54,590` Eurex options on UK shares such as HSBC,
   Diageo and Rio Tinto as `DE` rather than `GB`, so filtering on FCA country code alone
   silently drops reportable trades), and `812` legacy ESMA 2017 OTC TOTV rows require
   re-testing under MAR 14.5.4G.
4. **Panel 4 — 9 legal readings sensitivity:** Flips each of the 9 unresolved readings live
   to show exact trade-count changes across Panels 1–3 before briefing external counsel.

Run the blotter audit locally across all CPU cores:

```bash
node studies/mifir_blotter/run.mjs --synthetic --size 10000 --seed 2026 --cores all
node studies/mifir_blotter/run.mjs --csv your_blotter.csv --cores all --out out/
```

### 4-stage reporting pipeline and proved boundary

The [4-stage pipeline walkthrough](https://provedrules.com/uk-transaction-reporting-pipeline)
shows how raw trading and reference data flow into the proved scope rule and where the
formal proof boundary sits:

- **Stage 1 — Extracts & reference data** *(deterministic, not proved)*: OMS/FIX trade
  extracts, entity master, FCA/ESMA FIRDS snapshots, and a dated MIC register dropping
  systematic internaliser (SI) firm MIC rows per Market Watch 70.
- **Stage 2 — Completeness & excluded events** *(deterministic, tested, not proved)*:
  Tri-state enrichment (`true` / `false` / `unknown`) halts at `enrichment_incomplete` when
  a required lookup is missing instead of silently returning `not_required`, and screens out
  non-reportable events such as commercial repos under RTS 22 Art. 2(5)(a) / MAR 14.2.4R(1).
- **Stage 3 — Instrument scope** *(proved model `uk_transaction_reporting_scope.mjs` via
  tested JS wrapper `run_model.mjs`)*: Evaluates normalised facts side by side on the
  execution date and projected onto `2028-04-03` under the active legal readings.
- **Stage 4 — Reconciliation** *(deterministic, tested, not proved)*: Reconciles all 9 scope
  states (the 8 kernel statuses plus Stage 2's `enrichment_incomplete`, alongside
  `excluded_sft_pre_kernel`) against ARM or FCA report status (`accepted`, `pending`,
  `rejected`, `no_report_found`).

What the open MIT rule leaves out (entity exemptions beyond UK EMIR status, full RTS 22 /
MAR 14.2.4R event exclusions, CSSR/branch attribution, populating the 65/52 XML report fields,
and live OMS/FIRDS/EMIR connectors) is listed in [`rules/uk_transaction_reporting_scope/rule.json`](rules/uk_transaction_reporting_scope/rule.json).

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
- **UK MiFIR & MAR 14:** Immediate-underlying blind spots (Market Watch 65), non-EMIR UK
  branches and cryptoasset derivatives staying reportable during PS26/15 relief, and
  EU-listed options on UK shares shifting from Limb A to Limb B on 3 April 2028 even when
  FCA FIRDS carries a non-GB country code (such as `54,590` Eurex options on UK shares tagged
  `DE`).
- **Motor finance redress:** On 10,000 synthetic agreements (`studies/motor_finance_book/`),
  individual Upper Tribunal switches move total redress from £9.57m down to £5.24m (−45.2%)
  or up to £14.94m (+56.2%).
- **CHAPS vs Faster Payments:** On identical findings, CHAPS has Firm B pay £24,950 against
  £10,612.50 while the victim receives £49,900 rather than £84,900.
- **EU and EIB record disposition:** An expired KYC record under an unsynced OLAF or ECA hold
  returns `HOLD_SUSPEND_DISPOSAL` instead of destruction; without a hold, expired personal
  data returns `DELETE_REQUIRED_1725` before AI indexing (or `REVIEW_PERIODIC_1725` under
  Reading 4).

The rule pages give the working for each.

## How it is checked

Every rule in the library passes the same five checks, and a new rule has to pass them
before it is merged.

1. **The proof checker.** `bend PROOF.bend` checks every claim.
2. **A second, proved checker.** `bend PROOF.bend --verdict` rechecks them with the kernel
   proved correct in Lean.
3. **Worked examples.** Answers worked out by hand from the wording (`examples.json`), run
   through the built module, which must be the one the rule produces.
4. **Planted mistakes.** `mutation_check.py` puts deliberate errors into copies of the
   rule: 69 years for 70, a month taken as four weeks, averaging without the conditions
   the regulation sets, an excess taken before the maximum. Every one must be refused by
   the proofs, must break the proof of the claim it names when that proof is checked on
   its own, and must change at least one worked example. All 512 are. That the named claim
   is false, and not only that its proof no longer checks, is a person's reading.
5. **An outside review.** A second model, from a different maker, read each rule against
   its source and looked for where the two part. Its findings, including the ones that were
   right, are in each rule's `reviews/` folder with what was done about each.
   The code that runs these checks, and the code you call, was reviewed the same way: that
   record is in [`reviews/`](reviews/).

Those checks run when a rule changes. The Bend 2 and Lean 4 proofs cover `MODEL.bend`
against `LAWS.bend` over normalised facts; the generated JavaScript is verified by worked
examples and parity tests, while the hand-written JS wrappers (`run_model.mjs`),
batch/blotter runners and upstream or downstream pipeline stages are deterministic and
tested rather than formally proved.

A source can change when nothing here has, so once a week a scheduled check fetches every
source a rule quotes and looks for each quotation in it, word for word. A source that is no
longer the file that was read, or a quotation that is no longer found, opens an issue. A
publisher that refuses the request is reported as not checked that week, not as changed.

## Run it yourself

You need [Bend](https://bend-lang.com) 2.0.41, Node and Python with pytest. For the second
checker you also need Lean 4.34.0. On a Mac:

```bash
brew install bend node elan-init
```

Homebrew installs the latest Bend and keeps no earlier one. If `bend version` does not say
2.0.41, [get that release](CONTRIBUTING.md#getting-the-right-bend).

```bash
elan toolchain install leanprover/lean4:v4.34.0
```

```bash
python3 -m pip install pytest
```

Then, from the top of the repository, check every rule:

```bash
python3 check.py
```

Or one rule, leaving out the second checker if you do not have Lean:

```bash
python3 check.py rules/cdpa_duration --no-verdict
```

The first run with the second checker builds the kernel, which takes about a minute. To see
a mistake refused, change `70n` to `69n` in `rules/cdpa_duration/MODEL.bend` and run the
check again.

To print a rule's worked examples, run this in its folder:

```bash
node run_model.mjs examples.json
```

## Using the rules

Each rule ships as a plain JavaScript module (`cdpa_duration.mjs`,
`carers_allowance_earnings.mjs`, `app_scam_reimbursement.mjs` and so on), built by Bend from
`MODEL.bend`. The modules have no
dependencies, need no key or server, and run in a browser or in Node. They are 11 to 135
kilobytes each. Each rule folder also holds a `rule.json`: for
[copyright](rules/cdpa_duration/rule.json),
[Carer's Allowance](rules/carers_allowance_earnings/rule.json),
[Faster Payments scams](rules/app_scam_reimbursement/rule.json),
[CHAPS scams](rules/chaps_scam_reimbursement/rule.json),
[the scam time limits](rules/app_scam_deadlines/rule.json),
[whether a scam claim is covered](rules/app_scam_scope/rule.json),
[card and loan purchases](rules/section_75_cca/rule.json),
[motor finance redress](rules/motor_finance_redress/rule.json),
[EU and EIB record disposition](rules/eu_record_disposition/rule.json) and
[UK MiFIR transaction reporting scope](rules/uk_transaction_reporting_scope/rule.json). It says in plain words
what the rule answers, what facts it needs, what it hands back, how far it can be trusted
and when its source was last read. `index.mjs` at the top of the repository calls any rule
the same way and keeps that information with the answer, and `browser.mjs` does the same
in a browser.

A rule's name stays tied to one version of its source. When only a figure changes, such as
a limit that goes up each April, the rule stays as it is: you supply the figure, or, where
the rule holds its figures on file, the new figure is added for its own period, and a case
from an earlier period is still answered with the figure of its day. When
the words change, the new version is added as a new rule and the old one stays callable,
saying in its caution which rule follows it. See
[When a source changes](CONTRIBUTING.md#when-a-source-changes).

### Call a rule from a program

Install it from npm:

```bash
npm install proved-rules
```

```js
import { run } from 'proved-rules';

const facts = {
  work: { computer_generated: false, made: 1990, available: null, uk_origin: true, origin_term: null },
  authors: [{ known_from: 1990, died: 2000, uk_national: true }],
};
const result = await run('cdpa_duration', facts);
console.log(result.answer, result.status, result.caution);
```

`result.answer` is `{ expires_end_of: 2070 }`. The answer always arrives with its `status`
(`proved` or `reviewed`), a `caution` to pass on to the person, the `sources`, the dates the
source was read and is due to be read again, and what the rule leaves out. If the facts do
not fit what the rule asks for, `run` throws a `RuleInputError` listing each problem by
path. `list()` gives the rule names and `describe(name)` gives a rule's `rule.json`.

In a browser, import the same `list`, `describe` and `run` from `browser.mjs`, which is
generated from each rule's `rule.json` and is where the package's `browser` condition
points. It checks the facts and the answer the same way and returns the same thing. It
loads a rule's code only when that rule is first run, and only once the facts fit, so a page
that runs one rule downloads that rule and nothing of the others. One
check is missing there: `index.mjs` hashes each built module before running it and refuses
one that has been changed, and a page cannot do that to a file it has been served, so in a
browser `module_sha256` is the hash recorded when `browser.mjs` was generated. Serve the
files unchanged from a commit that passed the checks. They load as plain modules with no
build step. A bundler has not been tried, and would have to be told to leave `node:fs` and
`node:url` alone: each rule's wrapper asks for them only when run from the command line.

```js
import { run } from './proved-rules/browser.mjs';
```

To stream JSONL records across a whole file locally, use [`lib/batch.mjs`](lib/batch.mjs)
(or the multi-core runners in [`studies/mifir_blotter/run.mjs`](studies/mifir_blotter/run.mjs)
and [`studies/motor_finance_book/run.mjs`](studies/motor_finance_book/run.mjs)):

```bash
node lib/batch.mjs uk_transaction_reporting_scope < records.jsonl
```

### How fast they run

`node benchmark.mjs` times the first two rules on your machine. On an Apple M2 desktop it put a
million made-up works through the copyright rule in under a second, and assessed 100,000
Carer's Allowance claims, 1.1 million benefit weeks, in about two seconds.

On a 32-core server (`studies/speed/speed.json`), measured across all eight benchmarked rules
using `lib/batch.mjs` on synthetic normalised cases, throughput ranges from 3 seconds to 4.7
minutes per million records on all 32 vCPUs:

- **`uk_transaction_reporting_scope`:** `50,300` synthetic normalised rows a second on one
  vCPU (about 4 seconds per million on all 32 vCPUs).
- **`eu_record_disposition`:** `131,715` a second on one vCPU (about 3 seconds per million on
  all 32 vCPUs).
- **`motor_finance_redress`:** `259` a second on one vCPU (about 4.7 minutes per million on
  all 32 vCPUs).

These figures time running the compiled rule on synthetic normalised inputs — not extracting
or joining upstream OMS, FCA FIRDS, UK EMIR or records-management data.

### Give the rules to an AI assistant

The rules can be offered to any assistant that supports the Model Context Protocol, as one
tool per rule. The server speaks protocol revision 2026-07-28 and the earlier revisions
2025-11-25, 2025-06-18, 2025-03-26 and 2024-11-05. Start it with:

```bash
npx -y proved-rules
```

or, from a clone of this repository, `node mcp/server.mjs`. Most assistants take a
configuration like this:

```json
{
  "mcpServers": {
    "proved-rules": {
      "command": "npx",
      "args": ["-y", "proved-rules"]
    }
  }
}
```

It runs on your own machine and sends nothing anywhere. The assistant supplies the facts;
the rule decides; the status and caution come back with every answer. Each rule's
readings, what it leaves out and its whole page are also offered as resources, so an
assistant can read them when a case turns on one.

The rule decides only when it is called. Left to choose, a model will sometimes answer from
memory instead, or call the rule and then give its own answer. An assistant built on these
tools should require the call for the questions a rule covers and show the person the
rule's answer as it came back. More in [mcp/README.md](mcp/README.md).

## How it was made

A language model read the law and drafted the rule, the claims and the proofs, under a
person's direction. The checker refused anything that did not hold. A second model, from a
different maker, challenged the result, and each of its findings was checked against the
code and the wording before anything was changed. Section 12 took a day. The earnings
rules, two sets of regulations, took less than a day more.

What is left for people is the part only they can do: deciding whether each reading is the
right one. That is a short list for each rule, and it needs no logic to review.

## Where this comes from

[Adaptive Intelligence](https://www.adaptiveintelligence.tech) is an AI consulting and
engineering firm in Oxford. The method is already in use at TrackForge, a company that grew
out of this work, where the rules that decide who can claim what on a piece of music are
written as proved models and the production code is tested against them.

This was prompted by [Lexifina's work](https://lexifina.com/blog/logical-errors-in-us-law)
on United States federal law and by a public call for anyone doing the same for UK law.

## Licence

The code is under the [MIT licence](LICENSE): copy it, change it, build on it. Work added
to the library is under the same licence.

If you would like to back a larger piece of work, such as taking an area of rules through
specialist review, [get in touch](https://provedrules.com/contact).

## Sources

Each rule's `README.md` and `sources.json` list every source it uses, the link to it, the
date it was last read and the SHA-256 hash of what was read:

- UK legislation and government guidance from `legislation.gov.uk` is Crown copyright,
  licensed under the
  [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
- Verbatim quotations from Financial Conduct Authority (FCA) Handbook instruments and FCA
  publications (including `PS26/15`, `CP26/34`, Market Watch 65 and 70, `FCA 2026/52`,
  `CONRED 5`, `CONRED 6`, and `PS26/3`) are FCA copyright (see [`NOTICE`](NOTICE)).
- EU legislation (`EUR-Lex`), Pay.UK, Bank of England and European Investment Bank (EIB)
  published materials are cited in their respective rule folders.

The MIT licence covers the code and the commentary, not the quoted legislation, FCA materials
or third-party scheme rules.
