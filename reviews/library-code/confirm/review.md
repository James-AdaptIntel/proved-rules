1. **Severity 2 — `check.py`, `finish()` (lines 38–42)**
   `subprocess.run(..., capture_output=True, timeout=STEP_LIMIT)` kills only the direct child process when `STEP_LIMIT` expires, not its process group (from memory of Python's `subprocess.py`).
   **Concrete case:** `check.py` runs `bend` (a shell script that spawns `bun`) and `mutation_check.py` (which spawns `bend` -> `bun` in a `ThreadPoolExecutor`). If a step times out, killing only the direct child leaves grandchild `bun` processes running and holding the stdout/stderr pipe file descriptors open; `subprocess.run`'s cleanup read of stdout/stderr can then block until those grandchildren exit, defeating the 15-minute timeout. `test_run_stops_a_step_that_takes_too_long` in `tests/test_check.py` only spawns a single `python` process, so it does not exercise this.
   **Change:** Use `subprocess.Popen(..., start_new_session=True)` on POSIX and call `os.killpg(proc.pid, signal.SIGKILL)` on `TimeoutExpired` before waiting. Add a test in `tests/test_check.py` where the timed-out command spawns a sleeping child that inherits stdout/stderr.

2. **Severity 2 — `tests/library.test.mjs` (line 12) and `tests/server.test.mjs` (lines 9, 29, 64, 78, 102)**
   Finding 18 fixed `/` splitting in `lib/check_rule.mjs`, but these two test files still convert `URL` objects to filesystem paths with `.pathname` instead of `fileURLToPath(...)`.
   **Concrete case:** On Windows, `new URL('../mcp/server.mjs', import.meta.url).pathname` evaluates to `/C:/...`, which fails when passed to `spawn('node', [server])` or `workedExamples(...)`. (`index.mjs` and `tests/check_rule.test.mjs` already use `fileURLToPath`.)
   **Change:** Replace `new URL(...).pathname` with `fileURLToPath(new URL(...))` in both test files.

3. **Severity 3 — `EVIDENCE.txt`, `REVIEW_RECORD.md` (finding 7 and failed-run account), `tests/test_check.py` (`test_no_planted_mistake_holds_a_large_number`, lines 339–344)**
   `EVIDENCE.txt` supports the account that `10000n` caused `term_lower` to hit Bun's call stack limit, that no proof passed that should have failed (the old `mutation_check.py` mislabelled crashes as `"PASSED"`), and that GitHub's run breaking the same way is an inference. With the stricter `proofs_hold` and `refused` checks, a stack overflow can no longer pass wrongly—it fails safely. However, all runs in `EVIDENCE.txt` (including the 64/64 clean CHAPS runs with `5000n`) were on **macOS arm64**, whereas `check.yml` runs on **ubuntu-latest (x86_64 Linux)** with an unpinned Homebrew `bend`/Bun. Stack limits and frame sizes differ across OS/architecture and Bun versions (and JIT tiering under load can vary frame size), so 64/64 on macOS arm64 does not prove that `5000n` in the real CHAPS claim—or a planted number just under `3000`—cannot overflow on CI. In addition, `test_no_planted_mistake_holds_a_large_number` only inspects `MUTANTS` replacement strings, not `MODEL.bend`, `LAWS.bend`, or `PROOF.bend`.
   **Change:** Run the same load check of `bend PROOF.bend` on `ubuntu-latest` (or note in `REVIEW_RECORD.md` that `5000n` has only been stress-tested on macOS arm64), and keep `AT_ONCE` low if CI ever reports a `RangeError` under `NEITHER REFUSED NOR PASSED`.

4. **Severity 3 — `check.py`, `module_is_current()` (lines 98–101)**
   Lines in `<rule>.mjs.sha256` are parsed with `digest, _, name = line.strip().partition("  ")` and skipped whenever `name` is empty.
   **Concrete case:** A non-empty malformed line—for example, a neighbouring-model entry written with a single space (`<64-hex> ../other_rule/MODEL.bend`) instead of two spaces—has `name == ""` and is silently ignored rather than failing the check.
   **Change:** Skip only blank lines (`if not line.strip(): continue`) and fail if `not name` or `not re.fullmatch(r"[0-9a-f]{64}", digest)`.

5. **Severity 4 — `check.yml` and `requirements-ci.txt`**
   On `ubuntu-latest` with Python 3.12, `pip install --require-hashes -r requirements-ci.txt` will work with the single wheel hash per package because all five packages are pure-Python wheels and those four are `pytest`'s only Linux/3.12 dependencies (from memory of `pip` and `pytest`). Note that `requirements-ci.txt` would fail on Windows (where `pytest` also requires `colorama`) or under `--no-binary`. In `check.yml`, `brew install bend` remains unpinned while Lean is pinned to `4.34.0`; if an upstream `bend` update changes its `--verdict` Lean requirement or its `.mjs` output, CI will break without warning (which is the intended behaviour for `.mjs` drift).

6. **Severity 4 — `REVIEW_RECORD.md` (finding 11) and `mcp/server.mjs` (`handle`, lines 124–133)**
   The reason for not taking finding 11 is sound: MCP's `RequestId` schema forbids `null` in all revisions and 2025-11-25 makes `id` optional on error responses, so omitting `id` when no valid request `id` exists is the right choice for MCP.

Confirmed: 1, 2, 4, 5, 6, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 21.