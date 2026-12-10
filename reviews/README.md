# Outside reviews

Each rule keeps its outside reviews, and what was done with each finding, in its own folder:

- [`cdpa_duration`](../rules/cdpa_duration/reviews/)
- [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/)
- [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/)
- [`chaps_scam_reimbursement`](../rules/chaps_scam_reimbursement/reviews/)
- [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/)
- [`base/`](shared-base/), the files every rule shares

This folder holds the two reviews of what the rules share, one review that went through
all five rules at once, one of the copyright rule's wrapper and `rule.json`
([`cdpa-wrapper/`](cdpa-wrapper/), recorded in that rule's own folder), one of the code
behind the three payment scam rules, and one of whether those three are sound enough for a
firm to rely on.

## The shared checking code

The reviews above each cover one rule. None of them was given the code that every rule
passes through: `check.py`, the workflow that runs it on GitHub, the calling library
(`index.mjs` and `lib/`), the tool server (`mcp/`) and their tests. That code was read by a
second model from a different maker (Google Gemini 4 Neon, `google/gemini-4-neon`, called
through OpenRouter on 9 December 2026). It was asked whether the check can pass when it
should fail, what can make one machine and another disagree, how safe the workflow's
downloads are, whether any input to the library or the tool server gets a wrong answer, and
what to tighten or delete.

[`library-code/`](library-code/) holds `prompt.md` (what was asked) and `review.md` (the
reply, as received), and [`library-code/confirm/`](library-code/confirm/) holds the same for
the confirming pass. The reply quotes line numbers from the files as they stood when they
were sent, before the changes below, so they will not always match the files here. The
review cost $0.33 and the confirming pass $0.27.

Every finding was checked by reading the code or by running it before anything was changed.
There were 21. Fourteen led to a change, three were taken in part, three were not taken, and
one was a note that needed nothing. A second, confirming pass is recorded at the end.

### The failed run that was put to the reviewer

When the three payment scam rules were pushed on 9 December 2026, GitHub's first run of the
check failed on one line. Of the 20 mistakes planted in the CHAPS rule, one was reported as
"proofs PASSED", so 19 of 20 were caught. A second run of the same commit, with nothing
changed, passed every step. So the check gave two results on the same code.

As the check stood, it printed "proofs PASSED" for any run of the proofs that did not end as
a refusal, whether the proofs had passed or the run had broken, and it kept none of the
tool's output. When the reviewer was asked, the cause was not known. It was found
afterwards, by running the proofs on that one planted mistake 96 times under heavy load on
the machine the rules were written on. Three runs ended neither as a refusal nor as a pass:
bend stopped with "Maximum call stack size exceeded" and gave no verdict.

**The cause was the planted mistake itself.** It put the number `10000n` (a deduction of
100 pounds, in pence) into the model. bend writes a number out one step at a time, and a
number that size takes it to the edge of its call stack. Whether it goes over depends on
how busy the machine is. With the same mistake planted with other numbers:

| Number planted | What bend did |
|---|---|
| `100n` | Refused the proofs, every time (96 of 96 runs under the same load) |
| `10000n` | Refused the proofs on most runs; on 3 of 96 under load, an overflow and no verdict |
| `20000n` and `40000n` | An overflow and no verdict, every time |

So no proof ever passed that should have failed. On the runs that broke, bend exited with an
error and without its all-clear line, and the check failed, which is the safe direction.
What was wrong was the check's wording, which called a run that broke "PASSED", and a
planted mistake that asked more of the tool than it could reliably do. GitHub's own failed
run kept no output, so that it broke in the same way is an inference: the same planted
mistake, the same versions of bend and of its runtime, and a busy machine.

What was changed:

- The planted-mistakes checks print PASSED only for a run that finished cleanly and said
  that every proof checks. Any other run is reported as neither refused nor passed, with its
  exit code and the first lines of what the tool said, and still fails the check.
- The two planted mistakes that used `10000n` (one in the CHAPS rule, one in the Faster
  Payments rule) now plant `100n`. Each is still refused, at the claim it names, and still
  changes a worked example.
- A test refuses any planted number of 3,000 or more, in every rule. The largest number
  written in any model, claim or proof is 5000, in one claim of the CHAPS rule; the next
  largest are years. The proofs as they stand were run 64 times under the same load and
  checked every time. All of these runs were on one machine (macOS, Apple silicon). GitHub's
  machine is Linux on x86-64, where the edge may sit elsewhere; there the proofs as they
  stand have checked on each run so far. A test now refuses a number above 5000 in any
  model, claim or proof, so that a larger one is a choice and not an accident.

**Is each planted mistake refused at the claim it names?** bend stops at the first proof
that fails and names it. For the 119 planted mistakes of the three payment rules we
recorded where that was: for 63 it is the claim the mistake names; for 56 another claim or
a helper proof fails first, so the run does not show whether the named claim would fail
too. Each rule's page already says that the naming is a person's reading, checked only to
the extent that the claim exists. The mistake in the failed run is one of the 63. Since then the check shows it for
every planted mistake of every rule: see
[One runner for the planted mistakes](#one-runner-for-the-planted-mistakes) below.

### What was done with each finding

1. **A check with no planted mistakes passed.** Right. An empty list printed "0 of 0 caught"
   and passed. All five rules' checks now fail when there is nothing to try, and a test
   holds each of them to it.
2. **The two oldest rules counted any run without the all-clear line as a mistake refused,**
   so a crash would have counted. Right. Taken in part. Both now use the test the three
   payment rules use (a non-zero exit, no all-clear, and the tool's own report of a failed
   proof at a named place) and report a run that broke as above. Every planted mistake in
   both is still refused under the stricter test: 12 of 12 and 31 of 31. Not taken: one
   shared runner for all five rules. The five differ in how they copy the folder and build
   the facts, and folding them into one is a piece of work of its own. Still true of the two
   oldest rules at the time: their planted mistakes did not each name the claim they make
   false. Both are done since: see
   [One runner for the planted mistakes](#one-runner-for-the-planted-mistakes) below.
3. **The step on the built module checked two lines of the recorded hashes and ignored the
   rest.** Right, with a narrower effect than the reviewer gave it. The CHAPS rule is built
   over the Faster Payments model and records that model's hash too. A change to that model
   which changed the built module was already caught, because the module is rebuilt and
   compared byte for byte. What got through was a recorded hash for the neighbouring model
   that was out of date. Now every recorded line is checked, the two expected lines must be
   there, and a line may only name a file under `rules/`.
4. **`@unsafe` was looked for only in a rule's top folder.** Right. It is now looked for in
   every folder beneath the rule as well. A neighbouring rule's files are looked at as that
   rule's own. A model that imported a file from outside `rules/` would not have that file
   looked at; no rule does.
5. **The version of bend on GitHub is not fixed.** Right: Homebrew installs whichever version is
   current. Taken in part. `check.py` now prints the version it ran with and
   warns when it is not the one the committed modules were built with (2.0.40). If another
   version builds a different module, the step on the built module reports it. In the failed
   run both machines had the same version, so this was not its cause.
6. **The Lean installer was downloaded and run unchecked, and pytest was whatever was
   newest.** Right. The workflow now stops unless the installer is the file it was on
   9 December 2026 (by SHA-256), and installs pytest and the four packages it needs from
   `requirements-ci.txt`, each held to one version and to the hash PyPI publishes for it.
   Not covered: the Lean toolchain that the installer then fetches is not checked against a
   hash by us, and bend comes as a Homebrew bottle, which Homebrew checks against its own
   record.
7. **The failed run.** The reviewer's likeliest causes, in its order: the runtime bend runs
   on crashing or being killed while three runs went at once; the three runs getting in each
   other's way through something they share in the home folder; and, least likely, bend
   itself giving a different answer. We checked the second: an ordinary run of the proofs
   writes nothing under `~/.bend` (only the kernel for the second check lives there), and
   the runtime keeps four cached copies of the tool's own source in the home folder, written
   on first use and only read after that. Not changed: how many run at once, and whether
   each gets a home folder of its own. The cause, found afterwards, was none of the
   reviewer's three in full, and nearest its first: the tool overflowed its call stack on
   one planted mistake when the machine was busy (see above). The planted mistake was
   changed and the number run at once was left alone.
8. **No step of `check.py` had a time limit.** Right. A step that runs longer than 15 minutes
   is now stopped and reported as failed, by name. The output is also written line by line,
   so the log of a run that is stopped shows which step it was on. In the failed run every
   line carried the same time, because the output was held back until the end.
9. **A rule with no worked examples passed the step on its description.** Right. It now
   fails. (The library's tests already caught it one step later.)
10. **Very deeply nested facts would overflow and come back as an internal error.** Not
    reproduced. Lists and objects nested 20,000 deep, under a fact the rule has and under one
    it does not, were tried on all five rules: every one was refused cleanly as facts not
    accepted. The checker only goes as deep as the rule's own description goes. Kept as a
    test, so that it stays so.
11. **An error reply with no `id` should carry `"id": null`.** Not taken. JSON-RPC 2.0 says
    null. The Model Context Protocol's own schema says an id is text or a number, never
    null, and from revision 2025-11-25 makes it optional on an error reply. The server
    follows the protocol it speaks. (Read in the protocol's published schema on 9 December
    2026.)
12. **`check.py` had no tests.** Right. `tests/test_check.py` now tests each step that can be
    tested without bend: the required files, `@unsafe`, the recorded hashes and the rebuilt
    module, the challenge record, how a run of the proofs is judged, the time limit, and
    each rule's planted-mistakes check on an empty list and on a run that broke.
13. **The all-clear line was looked for in the tool's output and its errors together.**
    Right. It must now be on standard output, with an exit code of 0, and with no report of
    a failed proof anywhere.
14. **A test named two rules' functions and the word "Proved".** Right. It now calls
    whatever function the rule's description names, and compares with the status sentence
    the library builds.
15. **Options in an `enum` were compared in a way that depends on the order of an object's
    keys.** Right, though no rule uses an object as an option. Taken the other way round: an
    option must be text, a number, true, false or null, a description with any other kind of
    option is refused, and options are compared exactly.
16. **The `today` option took text in any form.** Right: `08/12/2027` was compared as text
    and gave the wrong answer about the review date without saying so. It must now be a
    real date written YYYY-MM-DD, or a Date, and anything else is an error.
17. **The tool server did not look at the `jsonrpc` member.** Right. A request that does not
    say `"2.0"` is now refused.
18. **A folder name was taken by splitting on `/`,** which would fail on Windows. Changed.
    Nothing here has been run on Windows.
19. **Paths with no test.** Taken in part. Tests were added for a batch, for parameters and
    arguments of the wrong kind, for a wrong `jsonrpc`, for the `today` option, for a module
    changed after it was checked, and for `lib/check_rule.mjs` on a rule with no examples, a
    wrong name, a keyword the checker does not support and a file that is not JSON. Not
    added: a rule that throws an error of its own making, and a rule whose status is
    "reviewed". No rule does either, and each would need a rule made up for the test.
20. **What `module_sha256` vouches for.** The reviewer noted that it was the hash on record,
    not the hash of the file being run. Taken further than asked. The library now hashes the
    built module on disk each time and refuses to answer if it is not the one recorded. The
    tool server's page says what the hash covers: the module built from the model, not the
    hand-written wrapper beside it and not `rule.json`.
21. **The second check of the proofs can be skipped on a contributor's machine and is always
    run on GitHub.** A note. `check.py` says so in its output each time it is skipped. No
    change.

The reviewer also listed what it looked at and found sound: names such as `__proto__` and
paths such as `../` as rule or property names, numbers too large to be exact, the workflow's
pinned actions and read-only permission, a pull request from a fork and the cache, a test
run that collects no tests, and requests of both eras of the protocol in one session. What
it said about the cache and about pytest it said from memory, and we did not test either.

### The confirming pass

The files after the changes above, with this record and the runs behind the account of the
failed run, went back to the same reviewer. It was asked whether each change does what the
record says, whether the account of the cause is supported, and what the changes may have
broken. It traced 17 of the 21 changes and found them complete, agreed with the reason for
not taking finding 11, and raised six points on the rest:

1. **A step that is stopped for taking too long could leave what it started running,** and
   wait on it. Right: tried here, a stopped step waited a further ten seconds on a process
   it had started, which was still running afterwards. Each step now runs in a session of
   its own and is stopped with everything it started. A test starts such a process and
   checks that it is gone.
2. **Two test files still turned an address into a path in a way that fails on Windows.**
   Right. Changed, as finding 18 was.
3. **The runs behind the account of the failed run were all on one kind of machine.** Right.
   Said above, with the test on numbers in models, claims and proofs. The reviewer agreed
   that the runs support the cause given, that no proof passed that should have failed, and
   that a run that breaks now fails the check and cannot pass it.
4. **A line in the recorded hashes that was not a hash, two spaces and a name was passed
   over in silence.** Right. Such a line now fails the step.
5. **The pinned list of packages would not install on Windows,** where pytest needs one
   more. A note. The list is what GitHub's Linux machine installs; nothing changed.
6. **Finding 11.** The reviewer agreed with the reason for not taking it.

No review, by a person or a model, shows that a rule reads its source correctly.

## A review of all five rules

An outside review that went through all five rules was passed on by James on 9 December
2026. [`all-rules/review.md`](all-rules/review.md) is the reply as it was received. This
project did not send for it, so there is no prompt and no cost to record, and which model
wrote it is not recorded.

It has ten findings. Every one was checked by reading the code or by running it before
anything was changed. Eight are about one rule each. What was done with each of those is
in that rule's own record, and each is an entry in that rule's `challenges.json`:

| Finding | Rule | What came of it |
|---|---|---|
| 1.1 A foreign joint work with one author living and a co-author already dead gets no date | [`cdpa_duration`](../rules/cdpa_duration/reviews/) | Taken: a death already recorded for a known author now holds the UK term up, and the case gets its home date. Law 2 was restated and law 5 gained a condition because of it |
| 2.1 The day of the week counted a day at a time from 2000 | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Measured, then taken in part: a year is stepped over in one move, with a claim that this is the same |
| 2.2 A request made on the day of the report and answered the next day | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Reading kept. The case is on the page for a specialist, with a worked example and two claims |
| 3.1 Adding weekly amounts can outgrow the numbers JavaScript holds | [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/) | Taken: a case that was refused is now answered |
| 3.2 Two regular payments that both cover the week a one-off is due in | [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/) | Taken: the one-off starts after the last of them to end |
| 3.3 The test for averaging compares figures before rounding | [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/) | Kept, and now said on the page with the other reading and a worked example |
| 3.4 Moving the week of a limit change also moves the limit a one-off is spread by | [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/) | Said on the page, with three worked examples. No new input |
| 4.1 An excluded payment extends the 13 months | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Reading kept. The case is a worked example and the page asks for a specialist to look at it |

The review had nothing on the CHAPS rule. Two findings are about the library as a whole.

**5.1 The front page counted claims about every case together with claims about one worked
case.** Right. The 54 claims then shown for Carer's Allowance were 40 that hold for every
amount, limit and week, and 14 about one pay history or one sum each. The rule pages said
which was which; the front page did not. Taken. The front page now gives both numbers for
every rule, and they are counted by script from each rule's `LAWS.bend`: a claim that
names at least one thing that can vary holds in every case, and a claim that names none is
about a single case.

| Rule | Claims | For every case | Single cases |
|---|---|---|---|
| `cdpa_duration` | 34 (its 18 laws) | 28 | 6 |
| `carers_allowance_earnings` | 58 | 42 | 16 |
| `app_scam_reimbursement` | 157 | 114 | 43 |
| `chaps_scam_reimbursement` | 46 | 35 | 11 |
| `app_scam_deadlines` | 52 | 29 | 23 |

These are the numbers after the changes above, which added claims to three rules.

Until now nothing held the front page's numbers to the files. `check.py` has a new step,
"front page counts", which fails for a rule unless its row gives the number of claims, the
split, the number of worked examples and the number of planted mistakes that the rule's
own files hold. The step has tests, and one more test holds the front page's total of
planted mistakes to the sum over the rules. The Faster Payments rule's own page had said
115 and 42 where the count is 114 and 43, and was corrected; the copyright rule's page now
gives the split beside its "18 laws as 34 open claims".

The reviewer also asked for the split on the website. Nothing outside this repository was
changed.

**5.2 Before adding a sixth rule, have one specialist read one rule's list of readings.**
Noted. Nothing in the repository changes for it. The front page already says that none of
the rules has been reviewed by a specialist and what that review would be, and every rule
page lists its readings for that purpose. Whether to do this before the next rule is for
the authors to decide.

## One runner for the planted mistakes

9 December 2026. Two things left open above, done together because they change the same
files.

**One runner.** Each rule had its own copy of the planted-mistakes check, five in all. There
is now one, [`mutation_check.py`](../mutation_check.py) at the top of the library. Each rule
keeps only its list, in `rules/<rule>/mistakes.py`, and, for the Carer's Allowance rule,
the one function that turns its answer into the terms its worked examples use. The runner
builds the facts for the worked examples the way the rest of the library does
([`lib/examples.mjs`](../lib/examples.mjs)), copies any neighbouring rule a rule imports,
and judges a run of the proofs as before: refused means a non-zero exit, no all-clear on
standard output, and SOME PROOFS FAIL with a `Location:` line on standard error; a run that
is neither refused nor passed is reported with its exit code and the tool's first lines and
fails the check; an empty list fails; and each mistake must change a worked example. One
difference: a worked example that the changed rule refuses outright counts as changed, as
it did in the three payment rules' checks and not in the two oldest.

**The claim each mistake breaks, shown.** bend stops at the first proof that fails, so a
refusal of the whole proofs file does not show which claim a mistake breaks. Every planted
mistake in every rule now names a claim, and the runner checks that claim's proof on its
own: in a copy of `PROOF.bend` that keeps only that proof and the proofs it rests on (bend
lets a proof use only a claim whose own proof is there), with every other claim left open,
bend must name that proof, or one it rests on, as the place that fails. Before any mistake
is tried, each claim named is checked the same way on the rule as written and must hold, so
that a refusal is the mistake's doing.

All 170 planted mistakes are caught this way. For each, the claim it names is shown to fail
on its own: for 144 bend names that claim's own proof, and for 26 a proof that claim's proof
rests on, and the runner's output says which. In the runs that check the whole proofs file,
bend stopped first at the named claim for 83 of the 170; for the other 87, it was another
claim or a helper that happened to come first.

| Rule | Planted mistakes | At the claim's own proof | At a proof it rests on | Claims named |
|---|---|---|---|---|
| `cdpa_duration` | 15 | 10 | 5 | 13 |
| `carers_allowance_earnings` | 34 | 27 | 7 | 30 |
| `app_scam_reimbursement` | 66 | 56 | 10 | 59 |
| `chaps_scam_reimbursement` | 20 | 20 | 0 | 16 |
| `app_scam_deadlines` | 35 | 31 | 4 | 26 |

The two oldest rules had no claim named for any mistake. Their 49 mistakes now each name
one, chosen from the claims each mistake breaks on its own (below). In the three payment
rules no name had to change: each mistake already named a claim whose proof it breaks on
its own, including the 56 that the count above found failing first somewhere else.

**What this shows, and what it does not.** It shows that the proof written for the named
claim no longer checks once the mistake is planted. It does not show that the claim has
become false: a proof can stop fitting a changed model while the claim it proves stays
true. The runs show this happening. Checked one by one, "69 years for 70" breaks the proofs
of 15 of the copyright rule's 34 claims. One of them says that copyright never runs past
the end of the 70th year after the last known author's death
(`no_later_than_the_last_known_death`), which stays true with 69 years. That the named
claim is the one the mistake makes false is a person's reading, and the rule pages say so.
`python3 mutation_check.py rules/<rule> --suggest` lists, for each mistake, every claim
whose proof it breaks on its own, which is how the claims for the two oldest rules were
chosen.

Showing that a claim is false would take a counterexample: facts for which the changed
rule and the claim disagree. For a claim about a single case whose proof is only that both
sides compute to the same thing, a refusal already is one. For a claim that holds in every
case it would mean recording, for each mistake, the facts that break it. That is not done.

## A second review of the shared code

A second outside review of the code every rule passes through was passed on by James on
9 December 2026. [`shared-code-second/review.md`](shared-code-second/review.md) is the
reply as it was received. This project did not send for it, so there is no prompt and no
cost to record, and which model wrote it is not recorded. The reviewer then sent sketches
of code for three of its suggestions. They are not kept here, and none was used as
drafted.

It makes twelve suggestions. Every one was checked by reading the code or by running it
before anything was changed. Four were taken, one was taken in part, one was tested and
needed no change, one was not taken because the library already does it, and five are
noted for the authors to decide.

| | Suggestion | What came of it |
|---|---|---|
| 1.1 | Hash each built module when it is loaded | Not taken: `index.mjs` already does |
| 1.2 | Random tests of the wrappers | Taken, with no new dependency. They found one fault, now fixed |
| 1.3 | A separate reference version of each rule to compare against | Noted |
| 1.4 | Guard against proof shortcuts | Tried 23 ways. bend refuses every one, so no check was added |
| 2.1 | A weekly watch on the sources and the bank holidays | Taken in part: a weekly watch built on the record of sources the library already keeps |
| 2.2 | Decide how a rule is versioned before a source changes | Taken |
| 3.1 | Citations or steps in every answer | Noted |
| 3.2 | Readings and what is left out as resources for an assistant | Taken |
| 3.3 | Publish to npm with provenance and generated types | Noted |
| 3.4 | An entry point for a browser | Taken |
| 4.1 | A review sheet for specialists | Noted |
| 4.2 | A published comparison with official guidance and public calculators | Noted |

### 1.1 Hash each built module when it is loaded

The reviewer said `index.mjs` reads the recorded hash and attaches it to the answer without
hashing the file. That is not so. `describe()` hashes the built module on disk with SHA-256
on every call and throws if it is not the hash recorded for it (`moduleHash` in
[`index.mjs`](../index.mjs)), and `run()` goes through `describe()`. The test "a module
changed after it was checked is refused, an untouched copy is not" in
`tests/library.test.mjs` holds it there. Nothing was changed.

### 1.2 Random tests of the wrappers

Right that the proofs stop at the built module. Each rule's `run_model.mjs` and
`lib/schema.mjs` are ordinary JavaScript, and until now only the worked examples and
hand-written tests went through them.

[`tests/random.test.mjs`](../tests/random.test.mjs) now builds cases from each rule's own
description of its input in `rule.json`, with a seeded generator written in the file (the
reviewer suggested a library for this; the project takes no dependencies). For each rule
it runs every worked example unchanged, the first worked example with one thing moved to
an edge (a list at its shortest and longest, a number at its least, at its most and at a
million, an optional fact left out), 2,000 random sets of facts that fit the description,
and 2,000 with one thing broken (a wrong type, a date that is not a day, a missing or
unknown key, a value JSON cannot hold). One thing must be true of every case: `run` either
returns an answer that fits the rule's description of its output, or refuses with a
`RuleInputError` that says why. Any other error, a case that takes over two seconds, and a
case that never ends are failures. The seeds and counts are fixed, so a failure can be run
again, and the whole file takes about five seconds.

It found one fault. The copyright rule's built module throws a piece of text, not an
error, when a year or a year plus the term is past the largest number the module holds
(2^48 - 1), and the wrapper let it through. A work made in the year 281,474,976,710,586 or
later, or an author recorded as dying then, got neither an answer nor a refusal the caller
could read. The wrapper now refuses those facts in words, as the Carer's Allowance wrapper
already did for its own sums, and "a year too large for the copyright model is refused,
not thrown as a string" in `tests/library.test.mjs` holds it. No real work is affected.

Nothing else came out, at these counts or at 4,000 and 4,000 under four different seeds.
How far the random cases reach differs by rule. Every random set of facts for the
copyright rule is answered. For the three payment rules and Carer's Allowance most are
refused, rightly, because dates and amounts chosen at random rarely make a claim that hangs
together:

| Rule | Random well-formed cases answered, of 2,000 | Edge cases answered | Refused |
|---|---|---|---|
| `cdpa_duration` | 2,000 | 38 | 2 |
| `carers_allowance_earnings` | 295 | 124 | 26 |
| `app_scam_deadlines` | 854 | 33 | 2 |
| `app_scam_reimbursement` | 176 | 99 | 8 |
| `chaps_scam_reimbursement` | 169 | 49 | 9 |

So for those rules the test is mostly a test that bad facts are refused cleanly, and a
smaller test of answers. It checks that an answer has the right shape, not that it is the
right answer: that is what the worked examples and the proofs are for.

### 1.3 A separate reference version of each rule

Noted, and left for the authors. A second version of each rule in plain Python, compared
with the built module on thousands of random cases, would be a second reading of each
source as well as a second program, and that is a piece of work for each rule. The
Carer's Allowance tests already compare the module's fractions with exact fractions
worked out in Python.

### 1.4 Proof shortcuts

The reviewer asked for a check that every law in `LAWS.bend` has a proof and that no hole
or assumption can slip into `PROOF.bend` or `NAT.bend`. Before adding one, each way of
leaving a claim unproved that could be thought of was tried on a copy of the copyright
rule, to see what bend 2.0.40 and the Lean recheck already refuse.
[`shared-code-second/proof_shortcuts.py`](shared-code-second/proof_shortcuts.py) is the
experiment and [`proof_shortcuts.txt`](shared-code-second/proof_shortcuts.txt) is what it
printed. It adds a false claim (that a number plus one is the same number) with one way of
not proving it, runs `bend PROOF.bend`, and judges the run as `check.py` does.

| Tried | What bend said |
|---|---|
| A law with no proof, in `LAWS.bend` or in `NAT.bend`, used or not | "1 TODO found", or "an unfilled law has none" where a proof leans on it |
| A proof that is a hole: `?TODO`, a named hole, or a hole in a helper | "1 TODO found", or the hole shown against the claim |
| `@unsafe` on the proof or on a helper it uses, in `PROOF.bend` or `NAT.bend` | "relies on unsafe or foreign code". The Lean recheck refuses it too |
| The same written `def name?`, or `@ unsafe` with a space, neither of which holds the text `@unsafe` | The same refusal, from bend and from the Lean recheck |
| A proof or a helper that calls itself without getting smaller | "expected a call smaller than" |
| A helper whose body is a JavaScript file, given the claim as its type | Refused: a foreign definition must return `IO` |
| The claim stated again with weaker words, in the proof's own type or as a second law of the same name | Refused as a syntax error, or "expected a fresh name" |
| A `PROOF.bend` that does not import `LAWS.bend` | "PROOF.bend must import ./LAWS.bend" |
| A looping definition in `MODEL.bend` that nothing uses, marked unsafe in any of the three spellings | "relies on unsafe or foreign code" |

The control, a true claim with a real proof, passes both checkers. All 23 shortcuts are
refused with a non-zero exit and SOME PROOFS FAIL, which is what `check.py` already
requires. So no check was added.

One thing the experiment showed about `check.py` itself. Its step "nothing is marked
@unsafe" searches for that text, and two other spellings mean the same to bend. The step
does not see them. bend does, and refuses each, so nothing gets through, and the step is
left as it is: a plainer message for the common spelling, not the guard. The guard is
bend, at the version the library is checked with. The script takes about ten seconds and
should be run again when that version changes.

Two shortcuts are outside what bend can see and are covered elsewhere. A law deleted from
`LAWS.bend` leaves fewer claims, and the front page counts step fails when the number of
claims is not the number on the front page. Claims that are true but say too little are
what the planted mistakes are for.

### 2.1 A weekly watch on the sources

Taken in part, and built on what was there. The reviewer's sketch kept a new file of
hashes and compared pages from legislation.gov.uk and the bank holiday list against it.
The library already had the record ([`check_quotations.py`](../check_quotations.py) and
each rule's `sources.json`), and it does more than compare hashes: it looks for every
quotation on a rule's page in the source, word for word. So the watch runs that.

**The two earlier rules now have a record.** Three rules had a `sources.json`. The
copyright rule and the Carer's Allowance rule, written before the checker, did not, so
nothing had ever looked for their quotations by machine. Both now have one and both pass.

| Rule | Sources | Passages in quotation marks | Found word for word | The page's own words |
|---|---|---|---|---|
| `cdpa_duration` | 3 | 42 | 20 | 22 |
| `carers_allowance_earnings` | 5 | 82 | 70 | 12 |

Getting there turned up slips of transcription and nothing worse. No quotation differs
from its source in substance.

- Copyright: six quotations opened a sentence or a heading with a capital letter the Act
  does not have ("During that period" for "during that period", and the like). They are
  now as the Act has them. One ran across the mark legislation.gov.uk puts where an
  amendment begins ("a work of joint authorship or a work of co-authorship") and is now two
  quotations. The words of the earlier version of section 12, "an EEA state", are word for
  word in that version, which is not one of the sources read, so they are now in italics
  and not in quotation marks.
- Copyright: the page quotes section 9(5) ("by reasonable inquiry") and section 178
  ("there is no human author"), and both were checked and are word for word. Neither
  section was among the rule's sources. Both now are, in `rule.json` and in the record.
- Carer's Allowance: "earnings in the immediately preceding week have exceeded £204" has
  the same amendment mark before the figure, so the figure now sits outside the quotation
  marks, and one "Exceeded" lost its capital.
- Carer's Allowance: the page quotes DWP's own words that its guidance "did not accurately
  reflect the statutory position" and links to the page they are on, which was not among
  the rule's sources. It now is. The words are there, word for word.
- The passages listed as the page's own words are names of inputs, earlier wordings of a
  claim, labels and symbols such as "no date yet" and "a < b". They are listed in each
  record's `not_quotations`, where anyone can see what is not being checked.

Because two rules gained sources, the sources carried with their answers changed, and so
did the sample answer in [`mcp/README.md`](../mcp/README.md).

**The watch.** `python3 check_quotations.py --watch report.md` runs the check for every
rule that has a `sources.json` and writes one report. A workflow,
[`watch-sources.yml`](../.github/workflows/watch-sources.yml), runs it every Monday and
when started by hand. When a source is no longer the file that was read, a quotation is
no longer found, a source is gone from its address, or a record is out of step with its
rule, it opens one issue, or adds a comment to the one already open. The job that fetches
other people's files has read-only access and keeps no token. The job that writes to
issues can do only that, checks out nothing and runs no code from the repository.

A source that could not be fetched is reported as that and not as a change. This matters
in practice: on 9 December 2026 Pay.UK's server refused the request for the Faster
Payments reimbursement rules (HTTP 403), as it had refused earlier ones, and three rules
quote that document. In such a week the report says the source was not checked and that
quotations which may be from it were not looked for, the run carries a warning, and no
issue is opened. That document is checked only when someone runs the check with a copy
saved by hand (`--sources`).

What was tested here: eleven tests of `--watch` against a local web server (a changed
source, a missing quotation, a source gone, a server that refuses, a record out of step,
nothing to report); the workflow's two shell steps, run on this machine with a stand-in
for the `gh` command, for the case with an open issue and the case without; and the
search for the open issue, read-only, against the real repository. What cannot be tested
until the workflow is on GitHub: that the schedule fires, that the runner installs
`pdftotext`, that the report passes from one job to the next, that the token may open and
comment on issues, and which publishers refuse GitHub's machines.

**Not taken.** The reviewer's file of hashes and drift script, since the library's own
record does that work. Reading legislation.gov.uk's XML: the pages are what the rules
quote, and the check reads them. A watcher for bank holidays: the time limits rule keeps
no bank holidays (its `figures_on_file` is empty and the caller supplies them), and the
official list is already one of that rule's recorded sources, so the weekly watch says
when it changes like any other.

### 2.2 How a rule is versioned

Right that this is better decided before the first source changes. The policy, approved
by James: a rule's name stays tied to one version of its source. A change to a figure
alone stays in the same rule, since the caller supplies the figure. A change to the words
is a new rule in a new folder, and the old rule stays callable.
["When a source changes"](../CONTRIBUTING.md#when-a-source-changes) in the guide for
contributors sets it out.

Three optional fields in `rule.json` record it: `in_force_from`, `in_force_to` and
`superseded_by`. The check accepts them and refuses dates that are not dates or are the
wrong way round, a successor that is the rule itself or is not in the library, and a
successor given without the last day in force. A rule that names a successor says so in
one sentence of the caution that travels with every answer, and in its description to an
assistant. No rule here has been replaced, so none has the fields, and no rule was renamed.
The tests use made-up rules: one that exists only in the test, and a copy of the library
with a made-up successor to the copyright rule (`tests/versions.test.mjs`, and four tests
in `tests/check_rule.test.mjs`).

The reviewer's other option, one rule with a table of dates choosing between versions
inside the library, was not taken. Which version applies to a case turns on dates the rule
may not be given, and a caller who wants the old answer should be able to ask for it by
name.

### 3.1 Citations or steps in every answer

Noted, and left for the authors. It is a change to what every rule returns, and so to
every rule's model, claims and worked examples. Two rules already return the grounds for
their answer in their own terms.

### 3.2 Readings and what is left out, as resources

Taken. The tool server now answers `resources/list` and `resources/read`. Each rule offers
three: its readings, what it leaves out, and its whole page, cut from the rule's
`README.md` by its headings ([`mcp/resources.mjs`](../mcp/resources.mjs)). A page without
one of the headings offers what it has. The capability is declared in every revision the
server speaks. The shapes were checked against the published schema and specification for
each revision on 9 December 2026, and they differ in one place the server follows: an
address that is not a resource gets error -32002 in the revisions up to 2025-11-25 and
-32602 in 2026-07-28. An address is matched against the list and never used as a path, so
nothing outside the rule pages can be read. Thirteen tests cover listing, reading, an
unknown address and a page without headings (`tests/server.test.mjs`).

### 3.3 Publish to npm with provenance and generated types

Noted, and left for the authors. Publishing is a decision about the project and an account
only its owner has. Types could be generated from each `rule.json` whenever that is
wanted.

### 3.4 An entry point for a browser

Right. `index.mjs` reads files, so a page had to import a rule's wrapper directly and got
the bare answer: no check of the facts against the rule's description, and no status,
caution or review date.

The part of `index.mjs` that needs no files (checking the facts, checking the answer,
building what is returned) is now [`lib/envelope.mjs`](../lib/envelope.mjs), and
`index.mjs` calls it. Every test `index.mjs` had still passes unchanged.
[`browser.mjs`](../browser.mjs) is a second way in, generated by
[`lib/build_browser.mjs`](../lib/build_browser.mjs) from each rule's `rule.json` and
recorded hash, and it calls the same code, so the same rule and facts get the same answer
from either. `package.json` points a browser to it. The copyright wrapper asked for Node's
file modules at its first line, which a browser cannot give; it now asks for them only
when run from the command line, as the other four did.

What is checked: `check.py` has a new library step that fails unless `browser.mjs` is
exactly what the script generates, so it cannot fall behind a rule. The tests hold that
nothing `browser.mjs` loads imports a Node module, that it gives what `index.mjs` gives
for every worked example of every rule (219 of them, on two dates) and refuses what it
refuses in the same words, and that it loads and answers in a Node process where every
Node module is refused and there is no `process` (`tests/browser.test.mjs`). It was also
loaded once by hand in a browser, from a plain file server, and answered.

What the browser entry does not check, and says so at its head and on the front page:
that the module it runs is the one that was checked. `index.mjs` hashes each built module
before running it. A page cannot do that to a file it has been served, so in a browser
`module_sha256` is the hash recorded when `browser.mjs` was generated. No bundler was
tried.

### 4.1 and 4.2 A review sheet for specialists, and a published comparison

Both noted, and left for the authors. Neither is a change to the code. A sheet for a
specialist would be drawn from each rule's list of readings, which is written for that
reader. A comparison with the worked examples in DWP's guide and with public calculators
would be new work on each rule, and its results would belong in that rule's record.

## Getting ready to publish to npm

The package was made ready for the npm registry on 9 December 2026: a workflow that
publishes a version when its tag is pushed, a test of the package as installed, and the
steps in [`RELEASING.md`](../RELEASING.md). Nothing was published. Before the change was
pushed it was read by Gemini 4 Neon (`google/gemini-4-neon`, through OpenRouter, reasoning
effort low). [`npm-release/`](npm-release/) holds `prompt.md` (what was asked) and
`review.md` (the reply, as received). The review cost $0.18. The reply quotes line numbers
from the files as they were sent.

There were nine findings. Six led to a change, two were taken in part and one was not taken.

1. **`registry-url` in the workflow.** It writes an `.npmrc` that points npm at a token
   the workflow does not have, and npm's own registry is the default anyway. Removed.
2. **The new test on Windows.** It runs `npm` and the installed command by name, which
   Windows does not allow. Not taken: the check already needs bend and a POSIX shell, and
   no one checks this library on Windows.
3. **`npm test` ran in the job that may ask for npm's publishing credentials.** It was
   already run by the full check, which has no such permission, so it was removed from the
   publishing job.
4. **The step that leaves a version already on npm alone.** It would also have let through
   a version someone else published. Taken in part: it now lets a version through only if
   npm says it was published from the commit being tagged, and stops with an error
   otherwise. The step stays, because the first version has to be published by hand.
5. **The tag was checked only after the long check.** Moved to a job of its own that runs
   first, so a wrong tag is refused in seconds.
6. **A pre-release would have been published as the latest version.** Only plain versions
   such as `0.2.0` are published.
7. **`npx -y uk-proved-rules` relies on the package having one command.** Noted. No
   change while there is one.
8. **Files only the checks use were in the package.** `lib/` now ships only
   `envelope.mjs` and `schema.mjs`, the two files the rules need when they run. The
   package test installs the package and uses it, so a file left out fails there.
9. **Gaps in `RELEASING.md`.** Taken in part: creating the `npm` environment on GitHub,
   limited to `v*` tags, and `npm logout` were added. The sentence that tagging the first
   version shows the workflow works was corrected: trusted publishing is first used with
   the next version. Also from the reply: `publishConfig` was removed, because an
   unscoped package is public anyway.

## A review of the payment scam rules' code

A second outside review passed on by James on 9 December 2026 went through the code behind
the three payment scam rules and the parts of `lib/` they use.
[`scam-rules-code/review.md`](scam-rules-code/review.md) is the reply as it was received.
This project did not send for it, so there is no prompt and no cost to record, and which
model wrote it is not recorded.

It has eight findings. Each was checked by running the code before anything was changed.
Six are about the two reimbursement rules; what was done with each is in those rules' own
records and their `challenges.json`:

| Finding | Rule | What came of it |
|---|---|---|
| 1.1 The size every claim is answered up to left out payments that are not reimbursable and earlier linked claims | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/), [`chaps_scam_reimbursement`](../rules/chaps_scam_reimbursement/reviews/) | Taken: the size is restated to count them, with a test. Nothing had been answered wrongly |
| 1.2 The flag for an excess entered where none is allowed is false on a linked claim | both | Taken: `rule.json` says what the flag means and how to tell whether any excess is not allowed |
| 2.1 Money recovered on a linked claim is worked out against that claim only | both | Taken: now among what is left out |
| 2.2 The claim about what comes back was made only for a claim that is not linked | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Taken: proved for a linked claim too |
| 3.1 The two wrappers are nearly the same | both | Taken afterwards, as a change of its own: one shared wrapper, every answer and refusal the same before and after |
| 3.2 `times_over` does work in proportion to the square of its steps | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Measured and not taken: 0.05 ms for each further receiving firm |

Two are about the library and the website.

**1.3 Counts on the website's page that were out of date.** Right. The page's Carer's
Allowance section said 54 claims and 71 cases worked by hand, where the counts above it
said 58 and 78. Those two numbers were typed into the page; every other count there comes
from one table. They now come from it too. The page is in the website's own repository,
not this one.

**3.3 `browser.mjs` loads every rule when it is loaded.** True. Not taken at first, then
done the same day at James's request. `browser.mjs` now loads a rule's code the first time
that rule is run, and only after its facts fit its input description; `list()` and
`describe()` load none, since the descriptions are written into `browser.mjs`. Each address
is written out in full, so a bundler can still find every rule's files. A page that loads
`browser.mjs` gets about 108 KB of it and its two helpers, then only the rule it runs: from
18 KB for the copyright rule to 104 KB for the CHAPS rule, which brings the Faster Payments
rule's files with it, where before it got all five rules, about 184 KB. A test runs it in a
Node process and checks that importing it, listing and describing load no rule, that facts
which do not fit load nothing, and that running a rule loads that rule's files once. The
test that nothing loaded asks for Node now follows `import()` too, and refuses one whose
address is not written out.

## A third review of the payment scam rules

A third outside review passed on by James on 9 December 2026 asked whether the three
payment scam rules are sound enough for banks, payment firms and compliance teams to rely
on. [`scam-rules-finance/review.md`](scam-rules-finance/review.md) is the reply as it was
received. This project did not send for it, so there is no prompt and no cost to record,
and which model wrote it is not recorded.

Every finding was checked by running the rules or by reading the scheme rules before
anything was changed. Those about one or more of the rules are in those rules' own
records, and each is an entry in their `challenges.json`:

| Finding | Rule | What came of it |
|---|---|---|
| 1.1 The page said linked claims are paid as one claim holding all their payments would be | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/), [`chaps_scam_reimbursement`](../rules/chaps_scam_reimbursement/reviews/) | Taken: the page now says what is proved, and a table of seven cases where the two differ is tested in both rules |
| 1.2 A first claim with nothing reimbursable, and vulnerability on a later linked claim | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Taken: both are among the readings, with their figures and the other reading |
| 1.3 A notice to the receiving firm dated before the victim was paid | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Taken: refused, with tests and a reading |
| 1.3 The dates in the worked example of the receiving firm's five business days | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Taken: the working gives the order of events |
| 2.1 Prove that stopping the clock and bank holidays never bring a day forward | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Taken: six claims proved, four planted mistakes aimed at them |
| 2.2 A claim about months held for numbers that are not months | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Taken: made for months 1 to 11 |
| 2.3 Rule 6.3 names clause 5.5 only, where the CHAPS rules add clause 5.6 | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | Taken: the reading on the receiving firm's limit sets this out |
| 3.1 The scheme's other time limits, and the CHAPS business days | [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/) | Agreed, and open |
| 3.2 The regulator's reporting codes, and a rule for whether a claim is in scope | [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/) | The codes are not taken into the rule; scope is a rule of its own |
| 3.3 Partial recoveries on several receiving firms, hybrid claims, and Pay.UK's Best Practice Guide | both reimbursement rules | Kept out until the guide can be read and cited |
| 3.4 Paragraph 5.12 of SR1 when the victim was paid less than required | both reimbursement rules | Confirmed, and said on the page and in `rule.json`. The fix is open: it needs a reading of how a shortfall is shared among several receiving firms, and is to be made once in the wrapper the two rules now share |

Two are about the library and the website.

**1.4.1 The website was said not to show the payment scam rules.** Not so when checked. On
9 December 2026 the page at `the-rules` was dated 9 December, had the panel that `#scams`
opens, and gave Carer's Allowance 58 claims and 78 worked examples. The reviewer seems to
have read an earlier copy. Nothing was changed. The website's own count treats the three
payment scam rules as one entry; it is in the website's repository, not this one.

**1.4.2 The tracks table said Money and consumer rights had 1 rule proved, where the
library has 3.** Right. The table in this front page and in `WISHLIST.md` now says 3, and
nothing had held it to the library. `check.py` has a new library step, "the tracks count
the rules proved in each", which fails unless each track's Proved figure is the number of
rules the library table lists under that area, every rule folder has a row, and every area
is a track. Six tests cover it (`tests/test_check.py`).

Three smaller suggestions were about how the library is used.

- **Types generated from each `rule.json`.** Noted, as before (3.3 of the second review of
  the shared code): they can be generated whenever the library is published to npm.
- **The clause behind each figure in the answer.** Noted, as before (3.1 there). It is a
  change to what every rule returns. The two reimbursement rules already name, for each
  payment, every ground on which it is not reimbursable.
- **Subresource integrity for `browser.mjs`.** Noted. A page can give a hash for
  `browser.mjs` in its script tag, but that covers that one file and not the rule modules it
  imports, which would need their own hashes in the page's import map. The head of
  `browser.mjs` and the front page already say that in a browser the module run is not
  checked against its recorded hash.

## A review of the shared base

When the number and Boolean lemmas and the date model were moved into `base/` (one copy for
every rule, instead of one per rule), the change was read by a second model from a different
maker (Google Gemini 4 Neon, `google/gemini-4-neon`, through OpenRouter, on 10 December
2026). It cost $0.84. It was asked whether any claim changed its meaning, whether the merged
lemma files lost or duplicated anything, whether the date model is right and the claims pin it
down, whether the checking code treats `base/` as strongly as a rule, what can break later,
and what to delete. [`shared-base/prompt.md`](shared-base/prompt.md) is what was asked and
[`shared-base/review.md`](shared-base/review.md) is the reply, as received. Its line numbers
are those of the files as they stood when they were sent.

It found no change of meaning in any rule's claims. Every finding was checked by reading the
code or by running it before anything was changed. There were 13: ten led to a change, and
three needed none.

**What was done with each finding**

1. **A: did any claim change its meaning?** No, and a read of the diff agrees. No change.
2. **B, `Nat.le_add_left_self`.** Safe, as the reviewer says: the two forms have different
   arguments and the one call site was updated. No change.
3. **B and F1, duplicate lemmas.** Right. `Bool.or_left_swap` stated `Bool.or_swap`, and
   `Nat.min_le_left` and `Nat.min_le_right` stated `Nat.min_le_l` and `Nat.min_le_r`. They are
   removed, and the three uses in the copyright rule now name the kept ones. A search of every
   lemma in `NAT.bend` and `BOOL.bend` for the same statement under another name found no
   others.
4. **B and F2, `Bool.or_absorbs_guarded` is used by one rule.** Right. It is back in
   `rules/app_scam_scope/PROOF.bend`.
5. **C1, nothing in `base/LAWS.bend` named `same`, `weekend`, `listed`, `business`, `nth` or
   `after`.** Right: the claims about them lived in the deadlines rule. The general ones moved
   to `base/LAWS.bend` with their proofs and planted mistakes (a Saturday and a Sunday are
   never business days, a listed day is not, any other day is; a date is the same as itself and
   not as one that differs in a part; what `listed`, `after` and `nth` give in each case), with
   short claims for the helpers under the calendar. Every function in `base/DATE.bend` is now
   named by a claim there. The deadlines rule keeps its worked cases.
6. **C2, the leap year rule pinned at nine points.** Right. A new claim states it for every
   year, written out from the divisors 4, 100 and 400, and not from the model. A mistake that
   makes every 200th year a leap year is caught by it and by no other claim.
7. **C3, other months in a leap year.** Right. A new claim says every month but February is as
   long in a leap year as in another. A mistake swapping April and May in a leap year, which
   still makes 366 days, is caught by it and by nothing else.
8. **D1, the lemma files were not rechecked by the Lean kernel.** Right: `--verdict` was only
   given to `PROOF.bend`, so a lemma no proof uses was never rechecked. With the verdict on,
   `check.py base` now runs `bend BOOL.bend --verdict` and `bend NAT.bend --verdict` too, as
   its own step, with a test.
9. **D2, `copy()` took `base/` from the library root and `homes()` from beside the rule.**
   Right, and harmless inside the library. Both now read it from beside the rule's `rules/`,
   with a test.
10. **D3, isolation and the hashes.** Sound, as the reviewer found. No change.
11. **E, a change to `base/DATE.bend` leaves rule modules stale, and can break their planted
    mistakes.** Right, and CI would have caught it. `CONTRIBUTING.md` and `STARTER_PROMPT.md`
    now say to rebuild and check every rule that imports it, and how to find them. The second
    point is a note: a rewording of `DATE.bend` can break a rule's `mistakes.py`; it is caught
    by `check.py` and said in the same place.
12. **F3, leftover headings.** Right. They are removed or renamed where something still sits
    under them.
13. **F4, the deadlines proofs kept their own copy of the calendar proofs.** Right. The claims
    and proofs of the calendar and of business days now exist once, in `base/`. The deadlines
    rule imports `base/PROOF.bend` for the one order lemma it leans on, and the planted-mistake
    check follows a claim of the rule into the proofs it uses there, so that a mistake is
    still tried on one claim at a time.

**One thing the reviewer could not have seen, left for later.** `base/DATE.bend` is used with
two year conventions: years from 2000 (the deadlines rule and the scam rules, `25n` for
2025) and full years (the section 75 rule, `2025n`). The order, leap years, month lengths
and next day give the same answers for both, because 2000 is a multiple of 400. The day of
the week is right only for years from 2000. This is said at the head of `DATE.bend` and under
`weekday`. It is left for a later change, because settling it means changing what the models
pass in, and with it the `run_model.mjs` files.

