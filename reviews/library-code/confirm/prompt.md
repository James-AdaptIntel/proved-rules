You are an independent reviewer with expertise in continuous integration, Python and JavaScript test design, software supply-chain safety, JSON Schema, the Model Context Protocol and formal methods. This is a confirming pass on the shared checking code of an open library of UK rules. Each rule is a small machine-checked model written in Bend 2 with a JavaScript wrapper, worked examples, and a check that plants mistakes in the model. The library says in public that every rule passes one check command, `python3 check.py`, which GitHub runs on every push.

An earlier state of these files was reviewed once. `REVIEW_RECORD.md` in the packet lists all 21 findings of that review and what the author says was done about each. It also gives the cause of a failed run on GitHub, which was not known when the first review was asked and was found afterwards. The files in the packet are the code as it stands after those changes. Your job is to check the changes and the account of the cause, not to repeat the whole review. Every point you raise will be checked by the author by running it or by reading the code, so be specific: name the file, the function or line, and a concrete case.

## The packet
1. `REVIEW_RECORD.md`: the 21 findings and what was done about each, and the account of the failed run.
2. `EVIDENCE.txt`: the runs behind that account, and the tool's own output on a run that broke and on a run that refused.
3. `check.py`, `check.yml` (the GitHub workflow), `requirements-ci.txt`.
4. `index.mjs`, `lib/check_rule.mjs`, `lib/schema.mjs`, `mcp/server.mjs`.
5. `tests/test_check.py`, `tests/check_rule.test.mjs`, `tests/library.test.mjs`, `tests/schema.test.mjs`, `tests/server.test.mjs`.
6. `rules/chaps_scam_reimbursement/mutation_check.py` (the check of one of the three newer rules) and `rules/cdpa_duration/mutation_check.py` (one of the two oldest, whose test of "refused" was tightened).

Facts about the tools. `bend PROOF.bend` checks the proofs; when all hold it prints `ALL PROOFS CHECK` on standard output and exits 0; when one fails it exits 1 and prints `SOME PROOFS FAIL`, the mismatch and one `Location:` line on standard error, and it stops at the first proof that fails. `bend` is a shell script that runs a TypeScript program on the Bun runtime. You cannot run anything and have no web access: rely on the packet, and where you rely on memory of how GitHub Actions, pip, Bun, Node or pytest behave, say so.

## What to check

A. **Each finding recorded as taken.** Does the change in the files do what `REVIEW_RECORD.md` says, completely and correctly? Name any finding where the record claims more than the files show, or where the change is wrong or only partial.

B. **Each finding recorded as not taken, or taken in part.** Is the reason sound? In particular finding 11 (`id` on an error reply) and finding 7 with the account of the cause.

C. **The account of the failed run.** Does `EVIDENCE.txt` support what the record says: that the cause was the number planted, that no proof passed that should have failed, and that GitHub's own failed run is an inference and not a certainty? Is there another explanation the evidence does not rule out? Is the remedy sound (a smaller planted number, a test that refuses a planted number of 3,000 or more, and no retry and no change to how many run at once), or does it leave the check able to fail at random or, worse, to pass wrongly? One claim in the CHAPS rule holds the number 5000 and the real proofs checked 64 times out of 64 under load: is that enough to rest on?

D. **What the changes may have broken or introduced.** In `check.py`: the time limit and what happens to a stopped step's child processes; the stricter judgement of a run of the proofs (could a real pass now be read as a failure, for example with `--verdict`?); the check of every recorded hash and of paths; the warning about the bend version. In `index.mjs`: hashing the module on every call, and what an install that is not a git clone (for example through `npx`) would do; the `today` option. In `lib/schema.mjs`: `enum` compared with `includes`. In `mcp/server.mjs`: refusing a request whose `jsonrpc` is not `"2.0"`. In `check.yml` and `requirements-ci.txt`: would the pinned install work on a clean Python 3.12, and is anything now fixed that will break without warning when its upstream changes?

E. **The new tests.** A test that passes whatever the code does, or that would fail on another machine (paths, timing, the temporary folder, a rule added later).

## How to answer

Number your findings. For each give a severity (1 the check can pass when it should fail, or a caller can get a wrong answer; 2 a real weakness that needs a change; 3 worth tightening; 4 a note), the file and place, the concrete case, and the change you would make. Keep praise out. End with one line under "Confirmed" listing the findings of the first review whose change you traced and found complete. If you run short of space, give severity 1 and 2 first.

## Packet

[The packet followed here: the record in `reviews/README.md` as it then stood, the files named
above as they stood on 9 December 2026 at commit `b965f33`, before the changes made after this
pass, and `EVIDENCE.txt`, the runs set out in the record with the tool's own output on a run
that broke and on a run that refused.]
