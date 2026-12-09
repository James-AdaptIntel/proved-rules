# Publishing to npm

The package is `uk-proved-rules` on npm. Once a version is there, anyone can call the rules
from a program with `npm install uk-proved-rules`, or start the tool server for an AI
assistant with `npx -y uk-proved-rules`, without going through GitHub.

Every version after the first is published by `.github/workflows/publish.yml` when a tag
such as `v0.2.0` is pushed. Before anything goes to npm, that workflow checks that:

- the tag is on `main`;
- the tag matches the version in `package.json`, which is a plain version such as `0.2.0`
  (no pre-releases);
- the full check of every rule passes, the same check as every push. It includes
  `tests/package.test.mjs`, which installs the packed package into an empty project and
  uses it.

npm accepts packages only from that workflow, through trusted publishing. No npm token is
kept anywhere, and npm shows which commit and which run built each version.

## The first version, once

Trusted publishing is set up in the package's settings on npmjs.com, so the package must
already exist. The first version is therefore published by hand.

1. Make an account on npmjs.com and turn on two-factor authentication. In the GitHub
   repository's Settings, under Environments, add an environment called `npm`. Under its
   deployment branches and tags, allow only tags matching `v*`.
2. Check that the run of "Check the proofs" on the commit of `main` to be published has
   passed.
3. On a clean clone of that commit, sign in and publish:

   ```bash
   npm login
   npm test
   npm publish
   ```

4. On npmjs.com, open the package's Settings, then Trusted publishing, and add GitHub Actions
   with:
   - organization or user: `James-AdaptIntel`;
   - repository: `uk-proved-rules`;
   - workflow filename: `publish.yml`;
   - environment: `npm`.

   Under allowed actions, tick "Allow npm publish": the workflow runs `npm publish`, and
   without it npm lets the workflow only stage a version. npm then marks the trusted
   publisher as pending until the workflow has published a version, and gives two days to
   do it. The tag in step 6 publishes nothing, so release the next version within those two
   days.
5. Under Publishing access on the same page, require two-factor authentication and
   disallow tokens. From then on only the workflow can publish. Run `npm logout` on the
   computer you published from.
6. Tag the commit you published and push the tag:

   ```bash
   git tag v0.1.0 <commit>
   git push origin v0.1.0
   ```

   The workflow runs the check, sees that 0.1.0 is already on npm, published from this
   same commit, and publishes nothing. A different commit stops it with an error. The tag
   records which commit 0.1.0 came from. Trusted publishing itself is used for the first
   time with the next version.
7. Replace the GitHub install lines in `README.md` and `mcp/README.md` with the npm ones
   (`npm install uk-proved-rules`, `npx -y uk-proved-rules`). Also replace them on the
   website: The Rules page, its markdown copy and `llms.txt`.

## Every later version

One command releases a version and puts the website on exactly that version. From a clean
checkout of `main` that matches `origin/main`, with the website checked out on its own
`main`:

```bash
tools/release.sh 0.2.0 --site ../adaptive-intelligence-site          # dry run: changes nothing
tools/release.sh 0.2.0 --site ../adaptive-intelligence-site --go    # the release
```

Use the patch number for corrections, the minor number for a new rule or a new field, and
the major number for a change that breaks a caller.

The dry run checks everything that must be true first: the checkout is clean and on `main`,
the version is plain `X.Y.Z` and higher than the one on npm, the tag does not exist, the
website checkout is clean and on `main`, and `gh`, `npm`, `node`, `python3` and `npx` are
installed. It then lists the steps. With `--go` the script:

1. sets `package.json` to the version (if it is not already), commits "Version X.Y.Z" and
   pushes it to `main`;
2. waits for "Check the proofs" to pass on that commit;
3. tags the commit, pushes the tag, and waits for "Publish to npm" to pass;
4. checks that npm shows that same commit as the version's `gitHead`;
5. builds the website from the tag (`prototypes/build.py --proofs`, then `build_md.py`),
   commits the result in the website checkout and deploys it to Cloudflare Pages;
6. prints the version, the commit, npm's `gitHead`, the website commit and the deploy.

The script stops at the first failure and says which step it was on. Nothing is undone, so
what it leaves behind is exactly what it has reported: for example a version commit on
`main`, or a tag that is pushed while the website is not yet rebuilt. Fix the cause and put
right the step it names by hand. The website commit stays in the website checkout, which is
deployed from the Mac and has no remote.

The website is built with `check.py --counts`, which came after 0.1.1. A version tagged
before it cannot be built from, so 0.1.2 is the first version this script can release.

A version on npm cannot be replaced. A mistake is put right by publishing the next
version.
