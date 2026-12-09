Here is the audit of the change, organised into numbered findings by severity, followed by a short pre-publish checklist.

---

### Findings

#### 1. `registry-url` in `setup-node` is likely to break trusted publishing (and `npm view`)
- **Severity:** would fail
- **Where:** `.github/workflows/publish.yml`, lines 35–38
- **Concrete case:** When `actions/setup-node` runs with `registry-url: "https://registry.npmjs.org"`, it writes a temporary `.npmrc` containing:
  ```ini
  //registry.npmjs.org/:_authToken=${NODE_AUTH_TOKEN}
  registry=https://registry.npmjs.org/
  always-auth=true
  ```
  Because `publish.yml` does not set `NODE_AUTH_TOKEN` (correctly, for trusted publishing), npm sees an unset `${NODE_AUTH_TOKEN}` reference and `always-auth=true`. Depending on the npm 11.x minor version, either `npm view` (line 67) or `npm publish` (line 80) can fail with an auth/env-substitution error or attempt to authenticate with an empty token instead of OIDC.
- **Confidence / memory note:** Relying on memory of `actions/setup-node` and npm 11.5+ trusted publishing (medium–high confidence).
- **Fix:** Delete `registry-url: "https://registry.npmjs.org"` from `publish.yml`. `https://registry.npmjs.org` is already npm's default registry, so `setup-node` does not need to write an `.npmrc` at all.

---

#### 2. `tests/package.test.mjs` will fail on Windows
- **Severity:** would fail (on Windows; passes on Linux/macOS)
- **Where:** `tests/package.test.mjs`, lines 23, 27, 46, and 67
- **Concrete case:**
  - Lines 23 & 27: `spawnSync('npm', ...)` fails with `ENOENT` on Windows because the executable is `npm.cmd` and `shell: true` is not set.
  - Line 67: `spawn(join(dir, 'node_modules', '.bin', 'uk-proved-rules-mcp'), ...)` fails on Windows because npm installs a `.cmd` shim (`uk-proved-rules-mcp.cmd`) rather than a directly executable POSIX script.
  - Line 46: `join(root, 'rules', name) + '/'` mixes platform path separators with a trailing `/`.
- **Fix:** If Windows contributors or CI are ever expected, use `process.platform === 'win32' ? 'npm.cmd' : 'npm'` (or `shell: process.platform === 'win32'`) for `npm`, and spawn `process.execPath` with `join(dir, 'node_modules', 'uk-proved-rules', 'mcp', 'server.mjs')` (or `.cmd` on Windows) for the bin test.

---

#### 3. `npm test` runs in the same job that holds `id-token: write`
- **Severity:** small improvement (supply-chain hardening)
- **Where:** `.github/workflows/publish.yml`, lines 25–27 and 74–76
- **Concrete case:** Because `Test the package` runs in the `publish` job, `ACTIONS_ID_TOKEN_REQUEST_URL` and `ACTIONS_ID_TOKEN_REQUEST_TOKEN` are present in the environment during `npm test`. Any code executed by `npm test` (including `npm pack` / `npm install`) could request an OIDC token for npm. The practical risk here is low—the package has zero dependencies and only commits on `main` reach this step—so it is not a blocker, but it violates least privilege.
- **Fix:** Run `npm test` in `check.yml` (which only has `contents: read` and also gives you package-install test coverage on every PR and push to `main`), and remove it from `publish.yml`.

---

#### 4. "Already on npm" check silently succeeds if the name is taken or a tag is reused, and is only needed once
- **Severity:** small improvement
- **Where:** `.github/workflows/publish.yml`, lines 60–72
- **Concrete case:**
  - If someone else registered `uk-proved-rules@0.1.0` before you, `npm view uk-proved-rules@0.1.0 version` would succeed and the workflow would exit 0 with a notice instead of failing.
  - If the registry is down, `npm view` exits non-zero, `already` becomes `false`, and `npm publish` fails as expected—so it will not silently skip on a registry outage.
  - Because this step only exists for the one-time `v0.1.0` tag (and skips `npm publish`, meaning `v0.1.0` does **not** actually exercise the OIDC trusted-publishing handshake), keeping it permanently adds a silent-success path for future mistakes.
- **Fix:** Either remove this step after `v0.1.0` is tagged, or omit it now and accept that `v0.1.0` is tagged without running `publish.yml` (or let `npm publish` fail with E403/EPUBLISHCONFLICT if a version already exists).

---

#### 5. Tag/version validation runs *after* the 30-minute proof check
- **Severity:** small improvement
- **Where:** `.github/workflows/publish.yml`, lines 16–58
- **Concrete case:** If you push a tag `v0.2.0` while `package.json` still says `0.1.0`, or tag a commit on a feature branch instead of `main`, `check` runs first (installing `bend` and Lean 4.34.0 and checking all proofs) before `publish` rejects the tag in 2 seconds.
- **Fix:** Optional—you can add a fast `validate` job before `check`, or leave it as-is if you prefer a simpler workflow.

---

#### 6. Prerelease versions would be published as `latest`
- **Severity:** small improvement (would publish something wrong *if* a prerelease tag is ever pushed)
- **Where:** `.github/workflows/publish.yml`, lines 44 and 80
- **Concrete case:** If you ever set `"version": "0.2.0-beta.1"` and push `v0.2.0-beta.1`, the tag check passes and `npm publish` (without `--tag`) publishes `0.2.0-beta.1` under the `latest` dist-tag.
- **Confidence / memory note:** Relying on memory of npm CLI behaviour (high confidence: npm defaults `--tag` to `latest` even for prerelease semver strings).
- **Fix:** Either reject prerelease versions in the tag check (e.g. `[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]`) or pass `--tag next` when `$version` contains `-`.

---

#### 7. `npx -y uk-proved-rules` works today, but is fragile if a second `bin` is ever added
- **Severity:** small improvement
- **Where:** `package.json`, lines 26–28; `RELEASING.md`, lines 5 and 52
- **Concrete case:** `package.json` declares `"bin": { "uk-proved-rules-mcp": "mcp/server.mjs" }`. Because there is **only one** `bin` entry, `npx -y uk-proved-rules` resolves to `uk-proved-rules-mcp` even though the names differ. If you ever add a second binary (for example, a CLI runner), `npx -y uk-proved-rules` will stop working unless one of the `bin` keys is named `uk-proved-rules`.
- **Confidence / memory note:** Relying on memory of `npm exec` / `npx` bin resolution (high confidence).
- **Fix:** No change required now; just be aware of this before adding a second `bin` entry.

---

#### 8. Dev/build scripts in `lib/` are included in the published tarball
- **Severity:** small improvement
- **Where:** `package.json`, line 35 (`"lib/"`); `PACK.txt`, lines 9–14
- **Concrete case:** `PACK.txt` includes `lib/build_browser.mjs` (4.7 kB), `lib/check_rule.mjs` (6.3 kB), `lib/answers.mjs` (1.2 kB), and `lib/examples.mjs` (1.2 kB). If those are only used by `check.py` / `tests/` and not imported by `index.mjs`, `browser.mjs`, or `mcp/server.mjs`, shipping them is unnecessary (though harmless at ~13 kB).
- **Fix:** Optional—replace `"lib/"` with `"lib/envelope.mjs"` (and any other runtime file in `lib/`) if you want a minimal tarball.

---

#### 9. Minor gaps in `RELEASING.md`
- **Severity:** small improvement
- **Where:** `RELEASING.md`, steps 3–6
- **Concrete cases:**
  - **GitHub `npm` environment:** Step 4 configures `environment: npm` on npmjs.com, but does not mention creating the `npm` environment in GitHub (Settings -> Environments). GitHub Actions will auto-create it on first run in most repos, but creating it explicitly (and optionally restricting deployment tags to `v*`) is cleaner and avoids surprises.
  - **Local token cleanup:** Step 3 runs `npm login`, which stores a token in `~/.npmrc`. Running `npm logout` after step 5 is good hygiene.
  - **Step 6 expectation:** Step 6 says the `v0.1.0` tag run "shows that the workflow works", which is slightly overstated—because `0.1.0` is already on npm, `npm publish` is skipped, so the OIDC trusted-publishing configuration is not actually verified until `v0.2.0`.

---

### Checks that passed with no issues

- **Branch/tag safety (`publish.yml`):** `on: push: tags: ["v*"]` cannot be triggered from forks or PRs. `fetch-depth: 0` + `git merge-base --is-ancestor "$GITHUB_SHA" origin/main` is a sound check that the tagged commit is on `main`. `GITHUB_SHA` is pinned for the workflow run, so moving a tag mid-run cannot publish an unchecked commit. `needs: check` blocks publishing if `check.yml` fails or is skipped.
- **Action pins & permissions:** All actions in `publish.yml` and `check.yml` are pinned to full 40-char commit SHAs, `persist-credentials: false` is set on `publish.yml`, and `id-token: write` is scoped only to the `publish` job. `npm publish` runs no lifecycle scripts (only `test` is defined in `scripts`).
- **`package.json`:** `exports` (`browser` + `default`), `engines.node >= 18`, `repository.url`, `license`, and `version: "0.1.0"` are all sound. (`publishConfig.access: "public"` is redundant for an unscoped package, so you can delete it or leave it.)
- **`tests/package.test.mjs` isolation:** Packing into `tmpdir()` and running `node -e` with `cwd: dir` genuinely resolves `uk-proved-rules` from `<dir>/node_modules/uk-proved-rules`, not from the repository root, and automatically covers any new rule added later.

---

### Before publishing `0.1.0`

1. **Remove `registry-url: "https://registry.npmjs.org"`** from `.github/workflows/publish.yml` (line 38).
2. **Create the `npm` environment** in GitHub repository Settings -> Environments (and optionally restrict it to tags matching `v*`).
3. **Optionally move `npm test` into `check.yml`** so it runs without `id-token: write` and covers every PR.
4. Follow `RELEASING.md` steps 1–7, and run `npm logout` locally after step 5. Remember that OIDC trusted publishing itself will be exercised for the first time on `v0.2.0` (or `v0.1.1`).