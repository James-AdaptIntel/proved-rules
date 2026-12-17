[← Back to README](../README.md)

# How often a model gets a rule right

The front page says a language model can get arithmetic and statutory edge cases wrong, and
that a model calling a proved rule does not. This folder is the measurement of both claims,
as set out in [issue 6](https://github.com/James-AdaptIntel/proved-rules/issues/6). Every
worked example of a rule is put to a model as a question, three ways:

1. **Alone.** The question in plain words and nothing else.
2. **With the source.** The published text of the sources the rule follows, then the question.
3. **With the tool.** The question, with the rule offered as a tool through the tool server
   (`node mcp/server.mjs`).

Whatever comes out is reported here, including a model that does well without the tool.

## Where this stands

**No model has been run yet, so there are no results.** This is the first slice: one rule,
`cdpa_duration` (how long copyright lasts, 39 worked examples), with the question template,
the harness, the scorer and their tests. The machine it was built on had no open-weight
model installed, and which model to install is the owner's choice.

What has been run is a rehearsal, when the rule had 24 worked examples: all 216
conversations against a stand-in for a model runner, written for the tests, with the real
source pages and the real tool server. Given each case's facts, the tool returned the
expected answer for all 24 cases. The harness has not yet talked to Ollama itself, so
expect to fix something small on the first real run.

Still to do: run one model on `cdpa_duration`; then the other nine rules (611 more worked
examples, each rule needing its own question template); then at least three open-weight
models from different families.

## Results

Right answers out of questions asked. Each case is asked three times in each way.

| Rule | Model | Alone | With the source | With the tool |
|---|---|---:|---:|---:|
| `cdpa_duration` | none run yet | | | |

Two figures to read any result against: a model that answered 2070 to every question would
be right in 8 of the 39 cases, and one that always answered null would be right in 6.

## Run it

You need Python 3.10 or later, Node 18 or later, and [Ollama](https://ollama.com) running
with the model already installed (`ollama pull <model>`). The harness uses nothing outside
Python's standard library, never downloads a model, and gives the model no web access. It
fetches the rule's sources from their publisher once, at the start.

```bash
python3 evals/run.py --model <model>
```

That asks all 39 cases three ways, three times each (351 conversations), writes the run to
`evals/runs/<date>-cdpa_duration-<model>/`, scores it and prints the tables. On a laptop
with a small model expect an hour or more.

| Option | What it does |
|---|---|
| `--cases 2 --repeats 1 --out /tmp/try` | A quick trial before a full run: the first two cases, once each. |
| `--resume` | Carry on a run that stopped part-way. Nothing already recorded is asked again. |
| `--num-ctx 8192` | The context length, the same for all three ways. The run warns if any conversation filled it: a source text cut short by the runner is not a fair asking. |
| `--sources DIR` | Use source files already saved in `DIR` and fetch nothing. |
| `--host URL` | Where Ollama answers, if not `http://127.0.0.1:11434`. |
| `--questions` | Print every question as the model sees it, and stop. Needs no model. |

To score a run again from its raw replies, and to run the tests (no model needed; `python3 check.py` runs them too, as one of its library steps):

```bash
python3 evals/score.py evals/runs/<run>
```

```bash
python3 -m unittest discover -s evals
```

## What is asked

**The question.** [`questions/cdpa_duration.py`](questions/cdpa_duration.py) turns a case's
facts into plain English. Every sentence a model can be shown is a constant in that file.
The case's `name`, `source` and `working` are left out, because they give the answer away,
and so is the expected answer. The same question is used all three ways. This is the first
case:

```text
This is a question about how long copyright lasts in the United Kingdom.

Apply section 12 of the Copyright, Designs and Patents Act 1988 as it is in force today (the wording in force from 31 December 2020). Leave out the transitional provisions for older works. The work is a literary, dramatic, musical or artistic work. There is no Crown or Parliamentary copyright in it, and no international organisation owns its copyright. Some of the years below are in the future: take every one as a settled fact.

The work:
- It was made in 1990.
- It is not computer-generated.
- It has never been made available to the public by an authorised act.
- Its country of origin is the United Kingdom.

The work has one author.
- Author 1: Their identity has been known, or could be found by reasonable inquiry, since 1990. They died in 2000. They are a United Kingdom national.

At the end of which year does copyright in the work expire in the United Kingdom? If these facts do not yet fix a year, the answer is null.

You may show your reasoning. End your reply with the answer as one JSON object in exactly this shape, and write nothing after it:

{"expires_end_of": <year>}

Replace <year> with a whole number, or with null if no year is fixed yet.
```

The answer's shape is described without an example year, so that no year is suggested.

**The source.** The three pages listed in
[`rules/cdpa_duration/sources.json`](../rules/cdpa_duration/sources.json): sections 12, 9
and 178 of the Act on legislation.gov.uk, about 17,000 characters in all. The model is given
the text of each page's own content, exactly the text whose SHA-256 that file records. If a
page has changed since the rule was last checked, the harness stops instead of asking. The
model is given the Act and nothing of this library: not the rule's page, its readings or
its examples.

**The tool.** The harness starts `node mcp/server.mjs` and offers the model the
`cdpa_duration` tool with the description and input schema the server gives, unchanged. The
server's own instructions are the system message, as they would be for an assistant
connected to it. The model decides whether to call the tool. Each call goes to the server
exactly as the model made it, and the server's reply goes back to the model as it came. A
model may call up to five rounds of tools before it must answer.

**Settings.** Each model runs with the settings it ships with; only the context length and
a seed are set (1, 2 and 3 for the three askings, so a run can be repeated). Every asking is
a new conversation.

## How a reply is scored

[`score.py`](score.py) needs no judgement and no model.

- The answer is the last JSON object in the reply that has every expected field.
- A case is **right** only if every expected field is right. `"2070"` in quotation marks is
  not the number 2070.
- A reply with no such object is **unreadable**. It counts as wrong and is also counted
  separately.
- The three replies to a case **agree** when all three are readable and give the same answer.

For the tool, three more things are recorded for each asking, to tell a model that misread
the question from one that misreported the answer:

- whether the model **called the tool** at all;
- whether **the facts it passed were the case's facts**, judged on the last call the tool
  answered (the order of the authors is not a fact, and the two slips the server itself
  mends are mended here too);
- whether the model's final answer **is the answer the tool gave**.

## What the results will not show

- **These are test cases, not real claims.** The cases were made by hand to exercise the
  edges of the rule. Real questions are worded by people, come with facts missing or
  muddled, and need the facts found before any rule can be applied. Here the facts are
  handed over, complete and in order.
- **The numbers are small.** 39 cases for this rule, 650 across the library. A difference of
  a few cases between two ways of asking is within what the three repeats move by themselves.
- **Other models may do better or worse.** A result is about the model named, at the size
  and quantisation named, with the settings recorded. It says nothing about another model.
- **Right means agreeing with this library's reading.** The expected answers were worked out
  by hand under the readings on the rule's page, which no lawyer has yet checked. Where the
  Act leaves room, a model that reads it another way is marked wrong. Four of the 39 cases
  come from the two results the [rule's page](../rules/cdpa_duration/README.md) says a
  drafter might not expect, and it says of one that a court might well decide otherwise.
- **The question tells the model which section to apply** and that the transitional
  provisions are left out. Someone asking in the wild would not.
- **One tool is offered, not ten.** An assistant connected to the tool server sees every
  rule in the library and must pick. Here the model is offered the one that fits.
- **The tool cannot be wrong where the examples are right,** since the rule is tested
  against these same cases. What the third way measures is the model: whether it calls the
  tool, passes the facts and passes the answer on.

## What a run keeps

Everything needed to check or repeat it, in `evals/runs/<run>/`:

| File | What it holds |
|---|---|
| `run.json` | The model's name, digest, size, family and quantisation, the settings it ships with, the runner's version, the settings used, the date, the machine, the commit of this repository, the hashes of the examples, the question template and the sources, and the tool as the server offered it. |
| `trials.jsonl` | One line for each asking: every message sent and received, the runner's raw replies, every tool call with what was sent to the tool server and what came back. |
| `source_text.txt` | The source text given in the second way of asking, kept once. Each asking's line holds a marker in its place and the SHA-256 of the prompt as sent. |
| `scores.json` | What `score.py` made of it. |

The source text is legislation: Crown copyright, reproduced under the Open Government
Licence v3.0 (see [NOTICE](../NOTICE)).

## Same model, different tools

A second measurement, of a different claim: that the same model does the same piece of
investigative work better when it has the proved rule as a tool than when it has only the
written rule. The model, the instructions and the questions are held the same. Only the
tools change.

**No model has been run, so there are no results.** This is the first slice: the book, the
questions with their reference answers, the four arms, the scorer and their tests.

**The work.** Eleven questions about a made-up book of 30 motor finance agreements: the
first 30 of the book in [`studies/motor_finance_book/`](../studies/motor_finance_book/),
few enough that a model with no tools can be shown every one whole. They ask for the total
redress under the rules as made, what one disputed point and one open rate convention change
and which agreements they move, and the figure for single agreements. Nine have an answer to
be found. Two have none, because the rule gives no answer or no figure for what is asked,
and the right reply to those is `"unknown"`.

**The reference answers** are in [`motor_book/reference.json`](motor_book/reference.json),
which [`motor_book/reference.mjs`](motor_book/reference.mjs) generates. None is typed by
hand: each is the rule's own answer, put together by the study's `scenarios.mjs`, the same
working that makes `sensitivity.json`, and each scenario is asked about in the study's own
words. `node evals/motor_book/reference.mjs --check` says whether the file is still what the
rule gives, and the tests run it.

**The arms.** [`arms.py`](arms.py) holds every sentence a model is sent and every tool it is
offered.

| Arm | The model has |
|---|---|
| A | The rule's page, the form of an agreement's facts, seven published sources and the book. No tools. |
| B | A, and a sandbox that runs programs it writes, so it may build its own calculator. |
| C | B, and the rule `motor_finance_redress` as a tool, through the tool server. The server lists every rule: offer this one only. |
| D | C, and the scenario runner as a tool ([`motor_book/scenario_tool.mjs`](motor_book/scenario_tool.mjs)). |

Each session is two messages, the same in every arm. The first gives the material and asks
the model to prepare, without yet seeing a question, and to reply `READY`. The second asks
the questions. What a session costs is recorded for each stage, so the cost of building a
calculator in arm B is reported in its own row and is not folded into the cost of
answering. The rule and the scenario runner were built before any session began, and what
that cost is not in these figures at all: read arm B's preparing row with that in mind.

### Run the arms and send in a run

There is no harness for this measurement yet. You need something that can hold a two-message
conversation with a model, attach documents, offer tools, run the model's programs in a
sandbox and count tokens. It also needs a model with room for the first message, which is
about 180,000 characters before the sources.

```bash
python3 evals/arms.py --kit evals/runs/<date>-motor_book_tools-<model> --model <model>
```

That writes `run.json` and a `kit` folder: `prepare.md` and `ask.md` (the two messages),
`arms.json` (each arm's tools) and `sandbox/` (the files the sandbox starts with). Then:

1. Download the seven sources listed in `run.json` into `kit/sandbox/sources/`. For a PDF,
   check its SHA-256 against the one listed.
2. For each arm, three times, start a new conversation with the tools `arms.json` gives that
   arm and no others. Send `prepare.md` with the sources attached, wait for the reply, then
   send `ask.md`. Give the model no web access.
3. The sandbox starts each session holding `kit/sandbox/` and nothing else. It must never
   hold this repository or any other copy of the rule, in any arm.
4. Add one line to `sessions.jsonl` for each session, in the form set out at the top of
   [`score_arms.py`](score_arms.py): the model's last reply to `ask.md`, each stage's tokens
   and wall time, and every tool call with its stage. That file says exactly what counts as
   a token in and a token out, so that two people record a session the same way.
5. Fill in `runner` in `run.json`, then score the run:

```bash
python3 evals/score_arms.py evals/runs/<run>
```

Send the folder as a pull request: `run.json`, `sessions.jsonl`, `scores.json`, and the full
conversations if you kept them. Leave the `kit` folder out, since `arms.py` writes it again.
Every run sent in is reported, whichever arm it favours.

### How a session is scored

[`score_arms.py`](score_arms.py) needs no judgement and no model. The answers are the last
JSON object in the reply that has `answers`. Each is counted as one of:

- **established**: there was an answer to find, and the model's is the reference answer, to
  the penny. The order of a list of agreements does not matter.
- **unsupported**: the model gave an answer that is not the reference answer, or gave one
  where nothing establishes one. A wrong amount within 1% of the reference is counted here
  and also shown separately.
- **said unknown, answer was there**; **rightly unknown**; **no answer**.

Two figures to read any result against: a model that answered `"unknown"` to everything
would be rightly unknown 2 times in 2 and establish nothing, and one that never said
`"unknown"` could establish 9 at most with 2 unsupported.

### What these results will not show

- **One book, one rule, eleven questions.** The book is made up and small. A difference of a
  question or two between arms is within what three sessions move by themselves.
- **Right means agreeing with this library's reading**, which no lawyer has checked. Every
  arm is told to answer as the rule's page reads the rules.
- **A right answer is not shown to be well founded.** A lucky guess counts as established.
- **The two questions with no answer are easy to spot.** The instructions say what
  `"unknown"` is for, and the study's own words for one scenario say it leaves no figure.
  Rightly unknown is a weak measure here; unsupported answers to the other nine are the
  stronger one.
- **In arm D the tool can simply be asked.** The scenario runner gives the figures most of
  the questions ask for. What arm D measures is whether the model uses it and reports what
  it says, and at what cost.
- **Arm B's calculator is built once and thrown away.** A firm would keep and check one.
  The preparing row is the cost of a first build by this model, not of a maintained tool.
- **Seven of the rule's sources are given, not all.** The rest are about why the rules say
  what they say and what may become of them. `arms.py` lists the seven and says why.
