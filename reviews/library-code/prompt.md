You are an independent reviewer with expertise in continuous integration, Python and JavaScript test design, software supply-chain safety, JSON Schema, the Model Context Protocol and formal methods. Please audit the shared checking code of an open library of UK rules. Each rule is a small machine-checked model written in Bend 2, with a JavaScript wrapper, worked examples, and a check that plants mistakes in the model. People and AI assistants call the rules through `run(name, facts)` in `index.mjs` or through the tool server in `mcp/server.mjs`. The library says in public that every rule passes one check command, `python3 check.py`, which GitHub runs on every push. So the question that matters most is whether that check can be trusted.

The per-rule files (models, claims, proofs, wrappers, planted mistakes) have each been reviewed before. The files in this packet have not, except `check_quotations.py`, which is here only so that its tests can be read. Every point you raise will be checked by the author by running it or by reading the code, so be specific: name the file, the function or line, and a concrete case (an input, a file state or a sequence of events) that shows the problem.

## The packet
1. `check.py`: the one check command. It treats every folder under `rules/` as a rule and runs ten steps on each, then two steps on the library.
2. `check.yml`: the GitHub workflow (`.github/workflows/check.yml`) that runs `check.py`.
3. `package.json`.
4. `index.mjs`: `list`, `describe`, `run`.
5. `lib/check_rule.mjs`, `lib/examples.mjs`, `lib/schema.mjs`.
6. `mcp/server.mjs` and `mcp/README.md`: the tool server.
7. `tests/library.test.mjs`, `tests/schema.test.mjs`, `tests/server.test.mjs`, `tests/test_check_quotations.py`.
8. `check_quotations.py`: run by hand, not by `check.py`, because it needs the source documents, which are not in the repository. For reference.
9. `rules/chaps_scam_reimbursement/mutation_check.py` and `rules/chaps_scam_reimbursement/build.sh`: one rule's planted-mistakes check and build script, as an example of what `check.py` drives. The other two payment rules' checks are the same in outline. The two oldest rules (`cdpa_duration`, `carers_allowance_earnings`) have an older, looser check: there a planted mistake counts as refused whenever `ALL PROOFS CHECK` is missing from the output.
10. `rules/cdpa_duration/rule.json` and `rules/cdpa_duration/run_model.mjs`: one rule's description and wrapper, as an example of what `index.mjs` and `lib/check_rule.mjs` read.
11. `CI_LOG_EXCERPT.txt`: lines from GitHub's log of the run described below.

Facts about the tools. `bend <file> --check-only` checks a file and its imports. `bend PROOF.bend` checks the proofs; when all hold it prints `ALL PROOFS CHECK` on standard output and exits 0; when one fails it exits 1 and prints `SOME PROOFS FAIL`, the mismatch and a `Location:` line on standard error. `bend PROOF.bend --verdict` does the same and then rechecks with a kernel proved correct in Lean, which it builds once and keeps under `~/.bend`. `bend MODEL.bend -o x.mjs` builds a JavaScript module. `bend` is a shell script that runs a TypeScript program on the Bun runtime. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of how GitHub Actions, Homebrew, Bun, Node or pytest behave, say so.

## A failed run, and what is known about it

The commit that added three rules was pushed and GitHub ran the workflow. The first attempt failed after 13 minutes on one line (see `CI_LOG_EXCERPT.txt`): of the 20 planted mistakes in the CHAPS rule, one was reported as `proofs PASSED, 1 worked examples changed`, so 19 of 20 were caught and the step failed. Everything else passed, including the 99 planted mistakes of the other two payment rules, which use the same test. A rerun of the same commit, with nothing changed, passed every step.

What the author established:
- On the author's machine (macOS, Apple silicon) that planted mistake is refused every time: three single runs of `bend PROOF.bend` on the changed model (each exits 1 with `SOME PROOFS FAIL` and a `Location:` line naming the expected claim, in about 6 seconds, using about 200 MB), then four full runs of the CHAPS check (20 of 20 each).
- Both machines ran bend 2.0.40 on Bun 1.4.5 (the log names both). GitHub's machine is Linux on x86-64.
- As the check then stood, `proofs PASSED` was printed for any proofs run that did not meet the test for "refused" (a non-zero exit, no `ALL PROOFS CHECK` on standard output, and both `SOME PROOFS FAIL` and `Location:` on standard error). It did not say whether the proofs had really passed or the run had ended some other way, and it kept none of the tool's output. So the cause of the failed attempt is not known. A run that passes the time limit raises an exception and would have stopped the script with a traceback, which did not happen.
- The check runs three planted mistakes at once (`AT_ONCE = 3`), each in its own copy of the folder.

What was changed since, and is in the packet: `_not_refused` in `mutation_check.py` now prints `PASSED` only for a run that exited 0 and printed `ALL PROOFS CHECK`; any other run is reported as neither refused nor passed, with its exit code and the first lines of what the tool said. Such a run still fails the check. Nothing was done to make the check pass: the cause is still unknown.

## What to check

A. **Can the check pass when it should fail?** Go through `check.py` step by step, then `mutation_check.py`, `lib/check_rule.mjs` and the workflow. Look for: a step skipped silently; a rule folder not picked up, or a folder that is not a rule taken for one; an exit code or exception lost; a step that reads a different file from the one it claims to check; a step that passes on an empty input (no examples, no planted mistakes, no tests collected, no claims); a crash, a kill or a time limit counted as a mistake "refused" or a proof "passing"; a stale built module or stale `.sha256` accepted; output from one step mistaken for another's. For each, say what state of the repository would pass wrongly.

B. **What can make the author's machine and GitHub disagree?** The failed run above is one case: say what you think the likeliest causes are, how to tell them apart from what the changed check now prints, and whether running three at once is a risk worth keeping. Also: `brew install bend` with no version fixed; the Lean recheck, which `--no-verdict` skips locally; the cached kernel under `~/.bend`, keyed on the bend version and the Lean version; time limits (the workflow's 30 minutes, the 300 seconds in `mutation_check.py`, and the steps in `check.py` that have none); the version of Node, Python and pytest; anything that depends on the clock, the locale, the temporary folder or the order of files.

C. **Supply and safety of the workflow.** Downloads and whether they are fixed to a version or checked against a hash (Homebrew, elan, Lean, pip's pytest); the actions and their pins; permissions; what a pull request from a fork could do or read; the cache (can a pull request poison the kernel that a later run on `main` trusts?).

D. **The calling library and the tool server.** Any input to `run` or to `tools/call` that gets a wrong answer, or an answer where it should be refused, or a refusal where it should answer. In particular: `lib/schema.mjs` against the JSON Schema keywords it claims to support (and what `checkSchema` lets through that `validate` then does not enforce); prototype keys such as `__proto__` and `constructor` as property names or rule names; very large or deeply nested input; numbers that are not safe integers; the path built from a rule's name; the recorded hash that `describe` returns and what it does and does not vouch for; the review-date caution; the protocol handling in `mcp/server.mjs` (a request with no `id`, a batch, a wrong version, both eras mixed, an error thrown by a rule that is not a `RuleInputError`).

E. **The tests.** A test that passes whatever the code does. Behaviour in `index.mjs`, `lib/` or `mcp/server.mjs` that no test covers and that matters. Whether `check.py` itself has any test (it has none in the packet: say what the smallest worthwhile tests of it would be).

F. **Improvements.** What to tighten and what to simplify or delete. Prefer fewer moving parts: if a step, an option or a fallback adds risk without earning its place, say so.

## How to answer

Number your findings. For each give: a severity (1 the check can pass when it should fail, or a caller can get a wrong answer; 2 a real weakness that needs a change; 3 worth tightening; 4 a note), the file and place, the concrete case, and the change you would make. Keep praise out. If you looked for something in the list above and found nothing wrong, say so in one line at the end under "Looked at and found sound", so the author knows it was covered. If you run short of space, give the findings of severity 1 and 2 first.

## Packet

[The packet followed here: the files named above, as they stood on 9 December 2026 at
commit `286abd9`, before the changes made after this review, and `CI_LOG_EXCERPT.txt`, a cut
from GitHub's log of the run described above.]
