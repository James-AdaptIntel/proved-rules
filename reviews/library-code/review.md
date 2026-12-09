### Severity 1 — Check can pass when it should fail, or caller can get a wrong answer

1. **Severity 1 — Empty `MUTANTS` list passes `mutation_check.py`**
   - **Where:** `rules/chaps_scam_reimbursement/mutation_check.py`, `main()` (lines 253–255) (and the other payment rules that share this outline).
   - **Concrete case:** If `MUTANTS = []`, `results` is empty, `all([])` is `True`, and `mutation_check.py` prints `0 of 0 caught` and exits `0`. `check.py` reports `ok planted mistakes are all caught: 0 of 0 caught`.
   - **Change:** Fail when `MUTANTS` is empty: `return 0 if caught and all(caught) else 1`.

2. **Severity 1 — Loose refusal check in the two oldest rules counts crashes and kills as "refused"**
   - **Where:** `rules/cdpa_duration/mutation_check.py` and `rules/carers_allowance_earnings/mutation_check.py` (as described in the packet: any run missing `ALL PROOFS CHECK` counts as refused).
   - **Concrete case:** A planted mistake causes `bend` to segfault, get OOM-killed (exit 137), or fail to find a file. `ALL PROOFS CHECK` is absent, so the mutant is counted as caught even though no proof failed.
   - **Change:** Extract the runner logic from `chaps_scam_reimbursement/mutation_check.py` (including the strict `refused` check and `_not_refused`) into one shared module (e.g. `lib/mutation_runner.py`) and have all five rules call it with their `MUTANTS` list.

3. **Severity 1 — `module_is_current` ignores imported-file hashes in `.sha256`**
   - **Where:** `check.py`, `module_is_current()` (lines 84–98), compared with `rules/chaps_scam_reimbursement/build.sh` (line 13).
   - **Concrete case:** `build.sh` writes three lines to `chaps_scam_reimbursement.mjs.sha256`: `MODEL.bend`, `chaps_scam_reimbursement.mjs`, and `../app_scam_reimbursement/MODEL.bend`. `module_is_current()` only checks `"MODEL.bend"` and `module`. If `../app_scam_reimbursement/MODEL.bend` is edited in a way that does not change the emitted `.mjs` (e.g., comments, unused definitions) or its hash line in `.sha256` is stale or corrupted, `module_is_current()` still passes.
   - **Change:** Verify every `digest  name` entry present in `<rule>.mjs.sha256` against `(rule / name).read_bytes()`, in addition to requiring that `"MODEL.bend"` and `module` are present in `recorded`.

4. **Severity 1 — `no_unsafe` only scans top-level `*.bend` files**
   - **Where:** `check.py`, `no_unsafe()` (lines 48–52).
   - **Concrete case:** A rule places a helper in `rules/<rule>/sub/helper.bend` containing `@unsafe` and imports it from `MODEL.bend`. `rule.glob("*.bend")` does not descend into subdirectories, so `no_unsafe` passes.
   - **Change:** Use `rule.rglob("*.bend")` instead of `rule.glob("*.bend")`.

---

### Severity 2 — Real weaknesses that need a change

5. **Severity 2 — Unpinned `bend` (and `bun`) in CI causes unannounced drift between local runs and GitHub**
   - **Where:** `check.yml`, `Install bend` step (lines 26–33).
   - **Concrete case:** `brew install bend` installs whatever version is current in Homebrew core. A new `bend` release can change the JS emitted by `bend MODEL.bend -o ...` (breaking `module_is_current` on `main` with no repo changes) or change `bend`'s stdout/stderr wording (breaking `proofs_hold` and `mutation_check.py`).
   - **Change:** Pin the `bend` version (e.g., assert `bend version` matches a pinned constant or install a pinned release artifact/commit) so upgrades are explicit commits.

6. **Severity 2 — Unverified `elan` binary download and unpinned `pytest` in CI**
   - **Where:** `check.yml`, `Install Lean 4.34.0` (lines 35–40) and `Check every rule` (lines 49–52).
   - **Concrete case:** `elan.tar.gz` is downloaded and executed (`elan-init`) without checking its SHA-256 hash. `python -m pip install --quiet pytest` installs whatever version is latest on PyPI with no pin or hash check.
   - **Change:** Hardcode the expected SHA-256 for `elan-x86_64-unknown-linux-gnu.tar.gz` (v4.1.2) and verify it with `sha256sum -c` before extracting. Pin `pytest==<version>` (or use a `requirements-ci.txt` with `--require-hashes`).

7. **Severity 2 — The failed CI run (`CI_LOG_EXCERPT.txt`) and `AT_ONCE = 3`**
   - **Where:** `rules/chaps_scam_reimbursement/mutation_check.py`, `AT_ONCE = 3` (line 40) and `_check()` (lines 222–247).
   - **Analysis of the failed run:** On the old code, `proofs PASSED` was printed whenever `refused` was `False` (any non-timeout exit that lacked `SOME PROOFS FAIL` or `Location:` on stderr). The likeliest causes on `ubuntu-latest` (Linux x86-64) with `AT_ONCE = 3` are:
     1. A transient Bun/Linux crash or signal (SIGSEGV/SIGABRT/SIGKILL/OOM) under 3x concurrent memory load — exits non-zero without `SOME PROOFS FAIL` / `Location:`.
     2. Contention on shared state under `~/.bend` if `bend` reads/writes it concurrently across the 3 worker processes.
     3. A genuine non-deterministic soundness bug in `bend 2.0.40` (least likely).
   - **How the new `_not_refused` distinguishes them:** `PASSED` now strictly means exit 0 + `ALL PROOFS CHECK` (cause 3). `NEITHER REFUSED NOR PASSED` with code `-9`/`137` points to OOM/SIGKILL; `-11`/`139` or `-6`/`134` points to a Bun crash; exit `1` with a JS/FS error points to runtime or `~/.bend` contention.
   - **Change:** Make concurrency configurable via an environment variable (defaulting to `2` in CI, or `1` if the 30-minute workflow timeout allows) and pass a per-mutant `HOME` or verify `bend` does not write to `~/.bend` during non-`--verdict` runs.

8. **Severity 2 — `check.py` has no per-step timeouts**
   - **Where:** `check.py`, `run()` (lines 32–34).
   - **Concrete case:** `bend PROOF.bend --verdict` hangs on a bad proof or Lean kernel issue. Locally it hangs indefinitely; in CI it burns the full 30-minute job timeout and GitHub kills the job without printing which step hung or any summary.
   - **Change:** Add a `timeout` parameter to `run()` (e.g., `600` seconds for `--verdict` / `mutation_check.py`, `120` for fast steps), catching `subprocess.TimeoutExpired` and returning `(False, f"timed out after {timeout}s")`.

9. **Severity 2 — `lib/check_rule.mjs` passes on zero worked examples**
   - **Where:** `lib/check_rule.mjs` (lines 90–113).
   - **Concrete case:** A rule has `"cases": []` in `examples.json`. `check_rule.mjs` exits `0` with `0 worked examples fit the description`. (Currently `tests/library.test.mjs` catches this in the final library step, but `check_rule.mjs` itself does not.)
   - **Change:** Add `if (examples.length === 0) bad('examples.json must have at least one worked example');`.

10. **Severity 2 — Deeply nested input crashes `validate()` with an unhandled `RangeError`**
    - **Where:** `lib/schema.mjs`, `check()` (line 45) and `index.mjs`, `run()` (lines 68–70).
    - **Concrete case:** A caller sends a deeply nested array/object (e.g. 10,000 levels deep) to `run()` or MCP `tools/call`. `validate()` runs *outside* the `RangeError` `try/catch` in `index.mjs`, overflowing the call stack. `run()` throws a raw `RangeError` instead of `RuleInputError`, and `mcp/server.mjs` returns `-32603 Internal error` and logs a stack trace to stderr.
    - **Change:** Add a recursion depth limit (e.g. `depth > 64`) in `lib/schema.mjs`'s `check()`, returning a clean validation problem (`input is nested too deeply`).

11. **Severity 2 — `mcp/server.mjs` omits `id: null` on `-32700` and `-32600` error responses**
    - **Where:** `mcp/server.mjs`, `handle()` (lines 122, 128) and `lines.on('line')` (line 150).
    - **Concrete case:** A client sends malformed JSON or a batch array `[...]`. The server replies `{"jsonrpc":"2.0","error":{"code":-32700,"message":"Parse error"}}` without `"id": null`. JSON-RPC 2.0 Section 5 requires `"id": null` when the request ID could not be determined; strict clients will reject the response.
    - **Change:** Include `id: null` in those three error responses and update the two assertions in `tests/server.test.mjs`.

12. **Severity 2 — `check.py` itself has no automated tests**
    - **Where:** `tests/` (no test file for `check.py` or `lib/check_rule.mjs`).
    - **Concrete case:** A refactor to `check.py` breaks `module_is_current`, `no_unsafe`, or `proofs_hold` so it silently passes on a broken rule; nothing in CI catches it.
    - **Change:** Add a fast `tests/test_check.py` (using `tmp_path`, mocking `bend` where needed) covering: (a) `files_present` missing a required file or `reviews/*.md`; (b) `no_unsafe` catching `@unsafe` in top-level and nested `.bend` files; (c) `module_is_current` failing on stale `.sha256` (including imported files) and on rebuilt-byte mismatch; (d) `challenge_record` failing on bad IDs, dates, or README tally mismatch; (e) `proofs_hold` rejecting exit 0 without `ALL PROOFS CHECK` and non-zero with `ALL PROOFS CHECK`.

---

### Severity 3 — Worth tightening

13. **Severity 3 — `proofs_hold` checks combined `stdout + stderr`**
    - **Where:** `check.py`, `run()` and `proofs_hold()` (lines 32–40).
    - **Concrete case:** `bend` prints `ALL PROOFS CHECK` only on stdout, but `run()` merges `stdout + stderr`.
    - **Change:** Return stdout and stderr separately (or check `done.stdout` directly in `proofs_hold`).

14. **Severity 3 — `tests/library.test.mjs` hardcodes rule wrapper names and `"proved"` status**
    - **Where:** `tests/library.test.mjs` (lines 34 and 48).
    - **Concrete case:** Line 34 does `name === 'cdpa_duration' ? { expires_end_of: wrapper.expiresEndOf(facts) } : wrapper.assess(facts)`. Adding a new rule that exports `run` (as `rule.json` specifies) without `assess` breaks the test. Line 48 asserts `envelope.caution.startsWith('Proved by machine')`, which will break as soon as any rule moves to `status: "reviewed"`.
    - **Change:** Call `wrapper[rule.entry.export](facts)` (or test `wrapper.run` directly) and assert `envelope.caution.startsWith(statusSentence(rule))`.

15. **Severity 3 — `lib/schema.mjs` `same()` depends on object key order**
    - **Where:** `lib/schema.mjs`, `same()` (line 34).
    - **Concrete case:** If a future schema uses an object in `enum`, `{a: 1, b: 2}` and `{b: 2, a: 1}` will not match under `JSON.stringify(a) === JSON.stringify(b)`.
    - **Change:** Use a small recursive structural equality helper instead of `JSON.stringify`.

16. **Severity 3 — `index.mjs` `today` option accepts invalid dates silently**
    - **Where:** `index.mjs`, `run()` (lines 89–90).
    - **Concrete case:** Calling `run(name, facts, { today: '08/12/2027' })` compares `'08/12/2027' > '2027-12-08'` lexicographically and returns `past_review_date: false` wrongly; `new Date('invalid')` throws `RangeError`.
    - **Change:** Validate that a string `given` matches `/^\d{4}-\d{2}-\d{2}$/` and a `Date` is not `NaN`, throwing a `TypeError` otherwise.

17. **Severity 3 — `mcp/server.mjs` does not validate `message.jsonrpc === '2.0'`**
    - **Where:** `mcp/server.mjs`, `handle()` (lines 120–129).
    - **Concrete case:** `{"jsonrpc": "1.0", "id": 1, "method": "ping"}` is accepted as a valid JSON-RPC 2.0 request.
    - **Change:** Reject messages where `message.jsonrpc !== '2.0'` with `-32600`.

18. **Severity 3 — `lib/check_rule.mjs` uses `folder.split('/').pop()`**
    - **Where:** `lib/check_rule.mjs` (line 39).
    - **Concrete case:** On Windows, `resolve()` returns backslashes, so `folderName` becomes the full path and fails the `rule.name !== folderName` check.
    - **Change:** Use `basename(folder)` from `node:path`.

19. **Severity 3 — Untested error paths in `mcp/server.mjs`, `index.mjs`, and `lib/check_rule.mjs`**
    - **Where:** `tests/server.test.mjs`, `tests/library.test.mjs`.
    - **Concrete case:** No test covers: (a) `mcp/server.mjs` returning `-32603` when a rule throws a non-`RuleInputError`; (b) `mcp/server.mjs` rejecting a batch array `[...]` or non-object `params`/`arguments`; (c) `index.mjs` with `status: "reviewed"` or an output-schema mismatch; (d) any failure path of `lib/check_rule.mjs`.
    - **Change:** Add focused test cases for these paths.

---

### Severity 4 — Notes

20. **Severity 4 — What `describe().module_sha256` does and does not vouch for**
    - **Where:** `index.mjs`, `moduleHash()` (lines 38–46).
    - **Note:** `module_sha256` is the hash *recorded* in `<name>.mjs.sha256`, not a runtime hash of `<name>.mjs`, and it does not cover `run_model.mjs` or `rule.json`. That is fine given `check.py` verifies it in CI, as long as callers understand it identifies the built Bend artifact rather than providing runtime tamper detection. Also, splitting on `\n` without `.trim()` will fail if a `.sha256` file ever has CRLF line endings.

21. **Severity 4 — `--no-verdict` locally vs `--verdict` in CI**
    - **Where:** `check.py` (line 115).
    - **Note:** `--no-verdict` clearly prints that the Lean kernel recheck was skipped, and CI always runs without `--no-verdict`. This is an expected local/CI difference; no change needed beyond keeping the warning prominent.

---

### Looked at and found sound
- **Prototype-pollution / path-traversal safety:** `lib/schema.mjs` uses `Object.hasOwn` and `Object.entries` consistently; `index.mjs`'s `known()` and `mcp/server.mjs`'s `callTool()` check rule names against `list()` from `readdirSync`, blocking `__proto__`, `constructor`, and `../`.
- **Safe integers and non-finite numbers:** `lib/schema.mjs` enforces `Number.isSafeInteger` for `integer` and `Number.isFinite` for `number`.
- **Workflow actions, permissions, and fork PR cache isolation:** All four GitHub Actions in `check.yml` are pinned to full commit SHAs; `permissions` is `contents: read`; `pull_request` (not `pull_request_target`) is used; and (relying on memory of GitHub Actions cache scoping) fork PRs write caches to their own PR ref and cannot poison the `~/.bend` cache used by `main`.
- **Empty pytest collection:** `pytest` exits with code 5 when 0 tests are collected (relying on memory of pytest), which `check.py` treats as a failure.
- **MCP era mixing and notifications:** `mcp/server.mjs` handles per-request modern/legacy switching cleanly and drops notifications (requests without `id`) without replying.