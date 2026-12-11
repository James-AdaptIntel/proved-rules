# How to add a rule

This library holds UK rules written as small programs, with statements about each one
proved by machine. The rules already here are listed on the [front page](README.md). This
page is how to add the next rule, whether it is law or not: a benefit regulation, a
compensation scheme, a planning limit, a pay calculation, a published policy.

You do not need to be a specialist in proofs. The checker refuses logic that does not
hold. What it cannot do is tell you whether you have read the words correctly, so most of
the care goes there.

**Not writing code?** Skip to [Help without writing code](#help-without-writing-code).

## What a rule is made of

Each rule is one folder under `rules/`, named in lower case with underscores, holding:

| File | What it is |
|---|---|
| `README.md` | The source quoted, with a link. Every choice of reading. What is left out. The claims in plain words |
| `MODEL.bend` | The rule: facts in, answer out |
| `LAWS.bend` | Claims about the rule that must hold in every case |
| `PROOF.bend` | A proof of each claim. It imports the number and Boolean lemmas from `base/`; its own helpers sit above the claim they serve |
| `examples.json` | Cases worked out by hand from the wording, each with its expected answer |
| `figures.json` | For each number and comparison in `MODEL.bend`, the words of the source it comes from, or why it does not come from them |
| `rule.json` | The rule described for programs and AI assistants: the question, the inputs and answer, status, sources and dates |
| `run_model.mjs` | A small wrapper that passes JSON to the built module and returns its answer, and exports `run(facts)` |
| `test_model.py` | Runs the worked examples through the built module |
| `mistakes.py` | Deliberate mistakes, each naming the claim it breaks, which the proofs and the examples must catch |
| `build.sh` | Builds `<name>.mjs` from `MODEL.bend` and records its hash |
| `<name>.mjs`, `<name>.mjs.sha256` | The built module and the hashes that tie it to its source |
| `reviews/` | What a second model was asked, what it said, and what you did about each finding |
| `challenges.json` | The running record of every challenge to the rule and what came of it |
| `sources.json` | The day each source was read and the SHA-256 of what was read, and any passage in double quotation marks that is the page's own words |

[`rules/cdpa_duration/`](rules/cdpa_duration/) is the one written first and the better one
to copy from.

## The steps

### 1. Pick a rule with edges

Start with one section, one schedule or one scheme, where:

- the source is public and specific, and you can link to it;
- the facts it needs are concrete: dates, amounts, counts, yes or no;
- getting it wrong costs someone time or money.

The front page has [a list of rules worth doing](README.md#rules-worth-doing-next). Open an
issue to say which one you are taking, so two people do not do the same work.

Leave things out on the first pass, such as transitional provisions and rare cases, and say
so. A small rule that is honest about its edges is worth more than a large one that is not.

### 2. Set up

You need [Bend](https://bend-lang.com) 2.0.41, Node and Python with pytest, and Lean 4.34.0
for the second checker. On a Mac:

```bash
brew install bend node elan-init
```

```bash
elan toolchain install leanprover/lean4:v4.34.0
```

```bash
python3 -m pip install pytest
```

#### Getting the right Bend

Homebrew installs the latest Bend and keeps no earlier one, so it may give a newer release
than the one the modules here were built with. Check with `bend version`. If it does not
say 2.0.41, run that release from its tag, as the check on GitHub does:

```bash
brew install bun
git clone --depth 1 --branch v2.0.41 https://github.com/bendlang/bend.git ~/bend-2.0.41
mkdir -p ~/bend-2.0.41/bin
printf '#!/bin/sh\nBEND_NO_TELEMETRY=1 exec "%s" "%s" "$@"\n' "$(brew --prefix bun)/bin/bun" "$HOME/bend-2.0.41/bend2/main.ts" > ~/bend-2.0.41/bin/bend
chmod +x ~/bend-2.0.41/bin/bend
export PATH="$HOME/bend-2.0.41/bin:$PATH"
```

The last line holds for that terminal only. Add it to your shell's profile to keep it.

Then check that the existing rules pass on your machine before you change anything:

```bash
python3 check.py
```

### 3. Write the readings down first

Before any code, write the top of your rule's `README.md`:

- the source, quoted, with a link and the date you read it;
- every place where the words leave a choice, and the reading you take. Number them. Where
  you can, say what the other reading would change;
- the facts your rule takes as already decided (for example "the work's country of origin"
  or "net earnings after the deductions the regulations allow");
- what is left out.

This list is the part a lawyer or adviser will read, and the part a proof cannot check.
The existing rules show the shape:
[the copyright readings](rules/cdpa_duration/README.md#which-reading-this-takes),
[the earnings readings](rules/carers_allowance_earnings/README.md#readings-taken-and-the-other-readings) and
[the reimbursement readings](rules/app_scam_reimbursement/README.md#readings-taken-and-the-other-readings).

Put a quotation in double quotation marks and nothing else in them. Where a rule has a
`sources.json`, `python3 check_quotations.py rules/your_rule` fetches each source again,
looks for every passage in double quotation marks (in `README.md`, `rule.json`,
`examples.json` and the comments of the `.bend` files), and every `quote` in `figures.json`,
word for word in the sources, and
says if a source has changed since it was read. It needs `pdftotext` for sources that are
PDFs. If a site refuses the download, save the file yourself and pass the folder with
`--sources`. Run it with `--record` when you have read the sources, to write the hashes
and the day. A passage in double quotation marks that is your own words, such as the name
of an input or an old wording of a claim, goes in the `not_quotations` list of
`sources.json`, so that the list of what is not a quotation is in plain sight.

The same check runs every Monday for every rule with a `sources.json`. See
[When a source changes](#when-a-source-changes).

Quote only text you are allowed to reproduce. Legislation and most government guidance are
under the Open Government Licence. If your source is not under an open licence, link to it
and quote only the short passages the rule turns on.

### 4. Write the rule, the claims and the proofs

`MODEL.bend` is the rule as a function from facts to an answer. Keep it small and keep it
close to the wording, so someone can read the two side by side.

`LAWS.bend` holds the claims. Good ones are statements a reader of the source would expect
to be true of every case:

- **Edges.** Exactly the limit is not over it; a penny more is.
- **Order.** The order the authors are listed in makes no difference.
- **Direction.** A later death never gives a shorter term.
- **Bounds.** The answer is never earlier than this or more than that.
- **Each provision.** One claim for each thing the source says in terms.

Write the numbers out in the claims. Do not borrow them from the rule, or a wrong number in
the rule carries its own claim with it.

**Use `base/`, and add to it only what two rules need.** The folder `base/` holds what
rules share: `NAT.bend` and `BOOL.bend` (the number and Boolean lemmas the proofs lean on)
and `DATE.bend` (the `Date` type, the order of dates, the calendar, the day of the week and
business days counted forward with a list of bank holidays), with its own `LAWS.bend`,
`PROOF.bend`, `mistakes.py` and `figures.json` (step 6). Do not write a lemma or a date function again: import them,
for example `import ../../base/NAT.bend as N`, `import ../../base/BOOL.bend as B` and
`import ../../base/DATE.bend as D` in `MODEL.bend`, `LAWS.bend` and `PROOF.bend`. A lemma or
a function goes into `base/` only when a second rule needs it (or, for the calendar, when
it is plainly part of it), with a claim and a proof there, and a planted mistake for the
model; `python3 check.py base` checks it like a rule. A lemma that only your rule needs
stays in your rule's `PROOF.bend`. List each base file your `MODEL.bend` imports in
`build.sh`'s `shasum` line, as `rules/chaps_scam_reimbursement/build.sh` does, so that a
change to it shows up as a stale module.

**A change to `base/DATE.bend` touches every rule that imports it.** Their built modules
hold its text, so each one must be rebuilt (`rules/<name>/build.sh`) and checked with
`python3 check.py rules/<name>`, not only `python3 check.py base`. Find them with
`grep -l "base/DATE.bend" rules/*/MODEL.bend rules/*/build.sh`. Their `mistakes.py` plant text in
`DATE.bend` too, so a rewording there can break them. A change to `NAT.bend` or `BOOL.bend`
changes no module, but every proof leans on them: run `python3 check.py` for the lot.

`PROOF.bend` proves each claim. Nothing in a rule may be marked `@unsafe`: Bend does not
vouch for a definition marked that way. Run the checker after every change:

```bash
bend PROOF.bend
```

Most people will draft all three with a coding assistant.
[STARTER_PROMPT.md](STARTER_PROMPT.md) is a prompt for that. Bend 2 is new, so a model
should learn the syntax from the rules here and from the checker's messages, not from
memory.

### 5. Work examples by hand

Put 15 or more cases in `examples.json`, each worked out from the wording, not from your
rule, with the expected answer and a note of the provision it comes from. Aim them at the
edges: the limit exactly, the day before and the day after, the empty list.

Use invented cases or ones already public. Do not put a real person's details in.

`run_model.mjs` passes a case to the built module, and `test_model.py` runs them all and
compares. Copy both from an existing rule and change the names and fields.

### 6. Trace every number and comparison

A proof shows that the claims follow from the rule. It cannot show that a number in the rule
is the number in the source: if the claims are written from the same slip as the rule, a
figure a hundred times too large passes every proof (Michael Bommarito reports
[a case](https://michaelbommarito.com/blog/compiling-the-law/)). So `figures.json` ties
each number and each comparison in `MODEL.bend` to the words, and `check_figures.py` refuses a
rule where they part.

It is a file beside the rule, not marks in the code. The model stays as readable as it was, an
annotation can quote a long passage or a row of a table, and adding or correcting one does not
change the model or the module built from it. The cost is that an entry names its place by
the code itself, as `mistakes.py` does, so a change to that code must change the entry too.

```json
{
  "entries": [
    {
      "in": "within",
      "code": "Nat.add(13n, months(year, month))",
      "quote": "no more than 13 months after",
      "figure": "13 months",
      "unit": "months"
    }
  ],
  "allow": [
    { "in": "months", "code": "Nat.mul(year, 12n)", "reason": "Months in a year, to count months from a date." }
  ],
  "helpers": { "before": "<" }
}
```

An entry in `entries` has:

| Field | What it holds |
|---|---|
| `in`, `code` | The definition in `MODEL.bend`, and the text in it. `code` must stand there once, or as many times as `times` says |
| `quote` | The passage of the source, whole words as written, or a list of passages. `check_quotations.py` looks each one up in the sources |
| `figure` | The figure as the source writes it (`£204`, `70 years`, `7 October 2024`, `39%`), or a list of them for a table. The passage must hold it |
| `unit` | What the code counts in: `pence`, `pounds`, `thousand_pounds`, `millions`, `sum` (thousands, pounds and pence), `days`, `weeks`, `months`, `years`, `count`, `percent`, `tenths`, `hundredths`, `thousandths`, `thousandths_left` (a reduction of 24.2% held as 758), `one_in` (10% held as 10, one part in ten), `date`, `date_from_2000` |
| `words` | For a comparison, the words that give it (`exceeded`, `not more than`, `at least`). They must be in the passage, whole, and where the comparison is with a figure, said of that figure |
| `one_more` | `true` where the code holds one more than the source's figure, with `why`: the day after a period's last day, or 2 for "more than once" |
| `of` | The thing compared, as the code writes it: `exceeded` means that thing is strictly greater |
| `means`, `why` | The comparison the words give (`<`, `<=`, `>`, `>=`, `==`) and the reason, where the words are not in the checker's table or are read another way here |
| `in_place_of` | Where the figure compared takes another's place in the source's sentence (a challenger's 55% for the rule's 39%): the figure the words are said of, with `why` |
| `set_by` | For money and rates, which change by order: the `instrument` and the `date` it takes effect |
| `edges` or `no_edges` | For a comparison: the worked examples either side of the line, or why there are none (below) |
| `on_file` | In place of `in` and `code`, the name of a figure in `rule.json`'s `figures_on_file`. Every figure on file needs one |
| `not_in_sources` | For a figure on file that the rule never uses itself and no listed source gives: where it came from. Every run of the check warns of it |

Every number other than 0 and 1, every comparison, and every `1n+` outside a `case` (one
added to something, which moves a line by one) needs an entry or a place on the
`allow` list. The list is for what does not come from the source: calendar arithmetic, the
workings of a date comparison, a list searched, the number of steps a division takes. Each
has a `reason`, and is read by whoever reviews the rule. A figure or a line the source states
does not go there.

Comparisons are the calls `Nat.is_lt`, `is_le`, `is_gt`, `is_ge`, `is_eq`, `min` and `max`.
A rule's own comparison, such as `before(a, b)`, is named under `helpers` with what it says of
its first argument against its second, so that each call of it is traced too.

**Code from `base/`.** A rule runs the code it imports, so `base/figures.json` is checked as
well. `base/` has no source of its own: it has an `allow` list and no `entries`, and
`python3 check_figures.py base` refuses a number or comparison without a reason in any file
of `base/` that a `MODEL.bend` imports. In a rule:

- Its comparison helpers are named for you, as your model writes them (`D.earlier(a, b)`,
  `D.no_later(a, b)`), and each call needs an entry or a place on your `allow` list.
- A line of `base/` can be what your source says: that a Saturday or Sunday is not a
  business day. Give an entry for it with `"in": "D.weekend"` and the code as it stands in
  `base/DATE.bend`. Where `base/figures.json` marks a line `quoted_by_each_user`, every rule
  that calls its definition, or a function of `base/` that does, must have that entry.
- A rule's `allow` list cannot name a line of `base/`; the reason belongs in
  `base/figures.json`.

**Edges.** A comparison taken from the source draws a line, and the line is where rules go
wrong. `edges` names a worked example at it and one unit below and above:

```json
"edges": { "field": "price_pence", "below": "a penny under", "at": "exactly £100", "above": "a penny over" }
```

`field` is where the input stands in a case. The line is the entry's `figure` (in
`input_unit`, where the case counts in another unit than the code), or, with `base`, another
input of the same case plus `offset`. The check reads each named case and refuses one that
does not stand where it says. A side with no case says why: `{"none": "..."}`; a comparison
with no line to stand either side of says why in `no_edges`. Work each answer out from the
wording before you run it.

**What the check cannot tell.** It compares what you wrote down with the code and with the
passage; it does not understand either.

- Whether you quoted the passage that governs that line of the rule.
- Whether the code counts in the `unit` you named. A figure of £120 compared with a sum still
  in pence reads the same as one compared with a sum in pounds. The worked examples at the
  edges are what catch this, because they give the sum as a caller would and run the built
  rule.
- Which of two things is the one compared, where neither is a figure.
- Whether a helper does what you say it does, or an allowed passage is only workings.
- A comparison with no worked example because the line is not an input of a case.

Those are a person's reading, and `figures.json` is written to be read beside the model.

```bash
python3 check_figures.py rules/your_rule
python3 check_figures.py base            # if you changed base/
```

### 7. Describe the rule in `rule.json`

`rule.json` is how a program, or an AI assistant, learns what your rule is for and what to
give it. Copy one from an existing rule. It holds the plain question the rule answers, a
`status` (`"proved"` until a specialist has reviewed it), the `caution` that must travel with
every answer, the `sources` with links, `checked_on` (the date you read the source) and
`review_by` (when it should be read again), and `not_covered`. Three more fields are
optional and are for a rule whose source has been replaced: see
[When a source changes](#when-a-source-changes). Two parts are schemas:
`input` describes the facts the rule takes and `output` the answer it gives, each property in
plain words with its units. Describe only what the wrapper really accepts.

A figure such as a rate, a limit or a list of bank holidays is the caller's to supply,
unless the rule holds it on file. A rule may hold one only in `MODEL.bend`, for a stated
period, with the source and the day it was read on its page. Then the input may be left
out, and the wrapper uses the figure on file for the period the case falls in. It refuses a
case that no figure on file covers rather than guess, uses a figure the caller gives in
place of the one on file, and says in every answer which figure it used and whether it was
given or on file. The claims must show that leaving the input out gives exactly the answer
with the figure on file given, and that outside the period there is no answer; plant
mistakes that those claims catch. List a numeric figure in `figures_on_file` with
`"used_when_left_out": true`, and leave its input out of `required`. A figure listed
without that mark is there for reference, and the caller must supply it.

Your wrapper must export `run(facts)`, which takes the facts and returns an object. The check
refuses a rule whose worked examples do not fit its own description, or whose answers do not
fit `output`, so the description cannot drift from the rule. A schema may use only the
keywords `lib/schema.mjs` enforces, and the check says so if you use another. Once the file
passes, the rule is a tool for assistants with no other change: `index.mjs` and
`mcp/server.mjs` find it by its `rule.json`.

### 8. Plant mistakes

`mistakes.py` holds a list of deliberate errors, `MUTANTS`: a number off by one, a condition
swapped, a clause dropped. Each gives a name, the text of `MODEL.bend` it replaces, what
goes in its place, and the claim in `LAWS.bend` it should make false. Copy the shape from
an existing rule. The library's one runner applies each to a copy of your rule:

```bash
python3 mutation_check.py rules/your_rule
```

A mistake is caught only if `bend PROOF.bend` refuses it, the claim it names is refused on
its own, and at least one worked example changes. bend stops at the first proof that
fails, so "refused on its own" is checked separately: the runner keeps only the named
claim's proof and the proofs it rests on, leaves every other claim open, and requires bend
to name one of those as the place that fails. Each claim named must first hold that way on
the rule as written. If a planted mistake gets through, you are missing a claim or an
example. Add it.

To find which claims a mistake breaks, run
`python3 mutation_check.py rules/your_rule --suggest`. It lists, for each mistake, every
claim whose proof it breaks on its own; name the one that says what the mistake gets
wrong. A refused proof shows that the proof no longer checks, not that the claim is false:
a change to a number can break the proof of a claim it leaves true. That the claim you name
is false is your reading, and the page should say so.

If your rule's answer is not in the terms its worked examples use, give `mistakes.py` an
`as_worked(answer)` function that turns one into the other, as the Carer's Allowance rule
does.

Keep the numbers you plant small. bend writes a number out one step at a time, and a planted
`10000n` once took it to the edge of its call stack: refused on most runs, and on a few an
overflow with no verdict. The library's tests refuse a planted number of 3,000 or more. A
run of the proofs that ends neither as a refusal nor as a pass is reported with what the
tool said, and fails the check.

Ten is a reasonable floor. Plant the mistakes a tired person would make.

### 9. Have a second model challenge it

Give the source, your `README.md`, the rule and the claims to a model from a different
maker than the one that drafted them. Ask it where the code departs from the wording, what
you have assumed without saying, and which cases you have not thought about.

Save what you asked and what it said, as received, in `reviews/`, with a `README.md`
saying what you did about each finding. Check every finding against the code and the
wording before you act on it. Some will be wrong. Record those too, and why.

Then start the rule's `challenges.json` with one entry for each finding: what was said, and
whether it led to a change (`changed`) or the rule stood (`held`). Copy the shape from an
existing rule. This is the first page of the record that other people's challenges will be
added to.

### 10. Build and check

```bash
./build.sh
```

```bash
python3 check.py rules/your_rule
```

`check.py` runs everything: the required files, that `rule.json` describes the rule and fits its worked examples, that nothing is `@unsafe`, that every number and comparison traces to the source (`check_figures.py`), both checkers,
that the built module is the one your `MODEL.bend` produces, the worked examples and the
planted mistakes (`mutation_check.py`), and then the tests for the library and the tool server. If you do not have Lean, add `--no-verdict`; the pull request will run
the second checker for you.

### 11. Open a pull request

Add a row for your rule to the table in the front page `README.md`, with status "Proved"
and the tally `check.py` prints for your challenge record, and open a pull request. Then:

1. The same `check.py` runs automatically. Nothing is merged until it passes.
2. A maintainer reads the readings, the claims in plain words and the review record. Expect
   questions about readings more than about code.
3. Once merged, the rule is listed as **Proved**. It becomes **Reviewed** when a lawyer,
   adviser or other specialist has checked the list of readings and their review is linked.
   We aim for at least two reviews, by people who did not see each other's work first, and
   a reviewed rule stays open to challenge like any other.

Leave any Claude co-author line or "Generated with Claude Code" line out of your commit
messages and out of the pull request's description: a check refuses them. To be told
before you push, run `python3 tools/check_commit_messages.py --install` once in your
clone.

By opening a pull request you agree that your contribution is under the
[MIT licence](LICENSE), like the rest of the library.

## What gets merged

- The source is public, linked and quoted accurately.
- Every choice of reading is listed, and what is left out is stated.
- Every number and comparison traces to the words, or is allowed with a reason, and each line
  the source draws has worked examples either side of it, or says why not.
- `python3 check.py rules/your_rule` passes, second checker included.
- Each planted mistake is caught by the proofs, at the claim it names, and by an example.
- The review record is there, including the findings you rejected.
- The page says plainly that it is not advice and decides no one's case.

## How a challenge is handled

Whoever looks after the rule runs the case through the built module and reads the words
quoted. Then one of two things happens, and both are logged in the rule's
`challenges.json` with the date, who sent it and the model they used:

- **Changed.** The challenge was right. The rule, its claims or its page is put right, the
  case is added to `examples.json` so it can never slip back, and where the proofs let the
  fault through, a claim or a planted mistake is added so the same kind of fault is caught
  next time.
- **Held.** The rule stood. The record says why, usually by pointing at the reading the
  rule takes or at what it says it leaves out. If the reading itself is in doubt, that is
  a question for a specialist, and the challenge stays `open` until one has answered.

A report that a model tried and found nothing is logged as held if it lists the cases it
tried. General comment without a case is not logged.

## When a source changes

Every Monday a workflow ([`watch-sources.yml`](.github/workflows/watch-sources.yml))
fetches each source named in a rule's `sources.json` again and looks for every quotation in
it, as `python3 check_quotations.py --watch report.md` does on your own machine. If a
source is no longer the file that was read, or a quotation is no longer found, it opens an
issue, or adds a comment to the one already open. A source that could not be fetched is
listed in the run's summary as that, and is not reported as a change: some publishers
refuse requests from GitHub's machines, and their documents are checked only when someone
runs the check with a copy saved by hand. The watch does not replace `review_by`, which is
the day a person reads the source again whether or not anything has been reported.

For a web page, "the file that was read" means the text of the page's own content: what is
inside `<main>` (with the title block that the Payment Systems Regulator puts above it), or
inside `<div id="content">` on legislation.gov.uk. A new menu or footer is not reported. A
page laid out in neither way is compared whole.

When that issue arrives, or you learn another way that a source has changed, read what
changed against the rule's page. It is one of three things.

- **Nothing the rule rests on changed.** A page was laid out again, or an amendment touched
  a part the rule does not use. Run `python3 check_quotations.py rules/your_rule --record`
  to record the new copy, set `checked_on`, and say in the pull request what changed and
  why it makes no difference.
- **Only a figure changed.** A limit or a rate went up and the words stayed the same. The
  rule keeps its name. Where the caller supplies the figure, its code stays as it is, and a
  case from an earlier year is still answered with the figure of its day. Where the rule
  holds the figure on file, add the new figure to `MODEL.bend` for its own period, from the
  day it takes effect, so that a case from an earlier period is still answered with the
  figure of its day; give the new period its claims and planted mistakes. For a list such as
  the bank holidays, refresh it from the source and record the new copy. Either way, update
  `figures_on_file`, the page, any worked example that is meant to show the current figure,
  and the record of the sources.
- **The words changed, so that the same facts could get a different answer.** Do not edit
  the rule. A rule's name stays tied to one version of its source: someone looking at a
  case from before the change still needs the old answer, and a caller who has been using
  the rule must not find it answering a different question under the same name. Add the
  new version as a new rule, in its own folder under a new name, by the steps above. The
  old name with the year the new version takes effect is a reasonable choice, such as
  `app_scam_reimbursement_2028`. The old rule stays in the library and can still be called.

When a rule is replaced this way, three optional fields in `rule.json` record it:

| Field | On which rule | What it holds |
|---|---|---|
| `in_force_to` | the old one | The last day the version of the source it follows was in force, as `YYYY-MM-DD` |
| `superseded_by` | the old one | The name of the rule that follows the source as it stands after that day |
| `in_force_from` | the new one | The first day the version of the source it follows was in force |

From then on every answer from the old rule says in its `caution` which rule to use for the
source as it now stands, the answer carries the fields, and the rule's description to an AI
assistant says the same. The check refuses a `superseded_by` that names the rule itself or
a rule that is not in the library, one given without `in_force_to`, and dates that are not
dates or are the wrong way round.

The library does not choose between versions for a caller. Which version applies to a case
turns on dates the rule may not be given, such as the day a payment was made or the week a
claim is for, so the caller chooses the rule, and the caution says when there is a later
one. No rule here has been replaced yet, so none has these fields.

## Help without writing code

The most useful contributions need no code at all.

- **Try to break a rule.** Give [CHALLENGE_PROMPT.md](CHALLENGE_PROMPT.md) to a model of
  your choice with a rule's page and its source, and
  [send what it finds](https://github.com/James-AdaptIntel/uk-proved-rules/issues/new?template=challenge-a-reading.md).
  A challenge must give a concrete case: the facts, the answer the rule gives, the answer
  the source gives, and the words that say so. Leave out anything that identifies a real
  person.
- **Challenge a reading.** Every rule lists the readings it takes. If one is wrong, or a
  court or tribunal has said otherwise, open the same kind of issue quoting the words that
  say so.
- **Suggest a rule.** [Tell us](https://github.com/James-AdaptIntel/uk-proved-rules/issues/new?template=suggest-a-rule.md)
  which rule, where it is written, and who is hurt when it is applied wrongly. A few worked
  cases make it much easier for someone to pick up.
- **Review a rule.** If you are a specialist in an area a rule covers and are willing to
  check its readings, say so in an issue, or take one of the open review issues. That
  review is what moves a rule from Proved to Reviewed. A second review, done without
  seeing the first, is just as welcome, and a reviewed rule can still be challenged.
