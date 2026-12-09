You are an independent reviewer with expertise in npm packaging and publishing, GitHub Actions, software supply-chain safety, Node.js test design and the Model Context Protocol. Please audit one change to an open library of UK rules. Each rule is a small machine-checked model written in Bend 2, built to a JavaScript module, with a wrapper. People call the rules through `run(name, facts)` in `index.mjs`, and AI assistants through the tool server in `mcp/server.mjs`. Until now the package has been installable only from GitHub (`npm install github:James-AdaptIntel/uk-proved-rules`, `npx -y github:James-AdaptIntel/uk-proved-rules`). The change prepares it to be published on the npm registry as `uk-proved-rules`. Nothing has been published yet.

Every point you raise will be checked by the author by running it or by reading the code, so be specific: name the file and line, and give a concrete case (an input, a repository state or a sequence of events) that shows the problem. You cannot run anything and have no web access: where you rely on memory of how npm, GitHub Actions or Node behave, say so, and say how sure you are. The author read npm's documentation on 9 December 2026: trusted publishing needs npm CLI 11.5.1 or later and Node 22.14.0 or later, `id-token: write`, and GitHub-hosted runners; no token is needed and provenance is generated automatically; `repository.url` in package.json must match the GitHub repository exactly; trusted publishing is configured in the package's settings on npmjs.com (organization or user, repository, workflow filename, optional environment), and the documentation does not say whether that can be done before the package's first version exists.

## The packet
1. `DIFF.patch`: the whole change.
2. `publish.yml`: the new workflow, `.github/workflows/publish.yml`.
3. `check.yml`: the existing check of every rule, now also callable from another workflow.
4. `package.json`: as it will be published.
5. `tests/package.test.mjs`: the new test of the package as installed.
6. `RELEASING.md`: the steps for the owner.
7. `index.mjs`, `mcp/server.mjs`: what the package exposes, for reference.
8. `PACK.txt`: the output of `npm pack --dry-run`, the files the package would hold.

## What to check

A. **Can the workflow publish what it should not?** A tag not on `main`; a tag that does not match `package.json`; a failed or skipped check; a tag pushed from a fork or by a pull request; a tag moved after the check ran; two tags pushed at once. Is the order of steps right, and is `git merge-base --is-ancestor "$GITHUB_SHA" origin/main` after `fetch-depth: 0` a sound test? Does calling `check.yml` with `uses:` run the same check as on a push, with the permissions it needs and no more?

B. **Supply chain and permissions.** Action pins, `persist-credentials`, `id-token: write` only on the publishing job, the `npm` environment, `registry-url` in `setup-node` (does the `.npmrc` it writes, or a placeholder `NODE_AUTH_TOKEN`, get in the way of trusted publishing?), and whether `npm test` before `npm publish` can run code that reaches the publishing credentials. Does `npm publish` run any lifecycle script here?

C. **The "already on npm" step.** It skips publishing when `npm view uk-proved-rules@VERSION version` succeeds. Can it skip when it should publish, or publish when it should skip (registry down, a name taken by someone else first, a version string npm normalises)?

D. **package.json.** Is anything a user would need missing from `files` (compare `PACK.txt`), or is anything there that should not be? `exports` (a `browser` and a `default` condition, no `types`), `bin` (one entry, `uk-proved-rules-mcp`: will `npx -y uk-proved-rules` run it?), `engines`, `publishConfig`, `repository`. Is the version 0.1.0 right for a first public release?

E. **The new test.** Does it show what its comment says? Could it pass with a broken package (for example by resolving `uk-proved-rules` to the repository rather than the installed copy), or fail on another machine (Windows paths, npm's cache, `--offline`, the temporary folder, a rule added later)?

F. **RELEASING.md.** Is each step right and in the right order for npm as you know it? Anything missing that would leave the package less safe than it should be, or the owner stuck?

G. **What to delete or simplify.** Anything in the change that is not needed.

Number your findings, say for each how serious it is (would publish something wrong, would fail, or a small improvement), and end with anything you think should be done before the first version is published.
