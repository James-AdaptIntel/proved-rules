# Outside reviews

Each rule keeps its outside reviews, and what was done with each finding, in its own folder:

- [`cdpa_duration`](../rules/cdpa_duration/reviews/)
- [`carers_allowance_earnings`](../rules/carers_allowance_earnings/reviews/)
- [`app_scam_reimbursement`](../rules/app_scam_reimbursement/reviews/)
- [`chaps_scam_reimbursement`](../rules/chaps_scam_reimbursement/reviews/)
- [`app_scam_deadlines`](../rules/app_scam_deadlines/reviews/)

This folder holds the review of what the rules share, and one review that went through all
five rules at once.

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
