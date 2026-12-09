#!/usr/bin/env bash
# Release one version of uk-proved-rules, then rebuild and deploy the website from that tag.
#
#     tools/release.sh VERSION --site PATH          show what would happen, change nothing
#     tools/release.sh VERSION --site PATH --go     do it
#
# PATH is a checkout of the website repository. The steps are in RELEASING.md. The script
# stops at the first failure and says where it stopped.
set -euo pipefail

usage() { echo "Usage: tools/release.sh VERSION --site PATH [--go]"; exit 2; }
stop() { echo "STOPPED: $*" >&2; exit 1; }
say() { echo "== $*"; }

VERSION="" SITE="" GO=0
while [ $# -gt 0 ]; do
  case "$1" in
    --site) [ $# -ge 2 ] || usage; SITE="$2"; shift 2 ;;
    --go) GO=1; shift ;;
    -*) usage ;;
    *) [ -z "$VERSION" ] || usage; VERSION="$1"; shift ;;
  esac
done
[ -n "$VERSION" ] && [ -n "$SITE" ] || usage

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"
TAG="v$VERSION"
TMP=""
trap '[ -z "$TMP" ] || { git -C "$REPO" worktree remove --force "$TMP/proofs" >/dev/null 2>&1 || true; rm -rf "$TMP"; }' EXIT

# Wait for the one run of a workflow on a commit, then for it to finish. A new run can take
# about 20 seconds to be listed.
wait_for_run() {  # workflow, commit
  local id="" tries=0
  while [ -z "$id" ]; do
    id="$(gh run list --workflow "$1" --commit "$2" --limit 1 --json databaseId --jq '.[0].databaseId // empty')"
    [ -n "$id" ] && break
    tries=$((tries + 1))
    [ "$tries" -le 30 ] || stop "no run of $1 appeared for ${2:0:7} within five minutes"
    sleep 10
  done
  say "Watching $1 run $id"
  gh run watch "$id" --exit-status >/dev/null || stop "$1 run $id failed: $(gh run view "$id" --json url --jq .url)"
}

# ---- 1. Preconditions ----
say "Checking that it is safe to release $VERSION"
for tool in gh npm node python3 npx git; do
  command -v "$tool" >/dev/null || stop "$tool is not installed"
done
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || stop "VERSION must be plain X.Y.Z, such as 0.2.0"
[ "$(git rev-parse --abbrev-ref HEAD)" = "main" ] || stop "this checkout is on branch '$(git rev-parse --abbrev-ref HEAD)', not main"
[ -z "$(git status --porcelain)" ] || stop "this checkout has uncommitted changes"
git fetch --quiet origin main --tags || stop "git fetch failed"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || stop "main is not the same as origin/main"
[ "$(git remote get-url origin | sed -E 's#.*[:/]([^/]+/[^/]+)$#\1#; s#\.git$##')" = "James-AdaptIntel/uk-proved-rules" ] \
  || stop "origin is not James-AdaptIntel/uk-proved-rules"
ON_NPM="$(npm view uk-proved-rules version)" || stop "could not ask npm for the current version"
[ "$(printf '%s\n%s\n' "$ON_NPM" "$VERSION" | sort -V | tail -1)" = "$VERSION" ] && [ "$ON_NPM" != "$VERSION" ] \
  || stop "$VERSION is not greater than $ON_NPM, which npm has"
git rev-parse -q --verify "refs/tags/$TAG" >/dev/null && stop "tag $TAG already exists here"
[ -z "$(git ls-remote --tags origin "refs/tags/$TAG")" ] || stop "tag $TAG already exists on origin"
[ -d "$SITE" ] && SITE="$(cd "$SITE" && pwd)" || stop "no such folder: $SITE"
[ "$(git -C "$SITE" rev-parse --abbrev-ref HEAD 2>/dev/null)" = "main" ] || stop "the site at $SITE is not a git checkout on branch main"
[ -z "$(git -C "$SITE" status --porcelain)" ] || stop "the site at $SITE has uncommitted changes"
[ -f "$SITE/prototypes/build.py" ] || stop "$SITE has no prototypes/build.py"
HAVE="$(node -p "require('./package.json').version")"

if [ "$GO" -eq 0 ]; then
  say "Dry run: nothing has been changed. With --go this would:"
  if [ "$HAVE" != "$VERSION" ]; then
    echo "  1. set package.json from $HAVE to $VERSION, commit \"Version $VERSION\" and push it to main"
  else
    echo "  1. keep package.json as it is (already $VERSION)"
  fi
  echo "  2. wait for 'Check the proofs' on that commit to pass"
  echo "  3. tag $TAG, push the tag, and wait for 'Publish to npm' to pass"
  echo "  4. check that npm's gitHead for $VERSION is that commit"
  echo "  5. rebuild the site at $SITE from the tag, commit it, and deploy it to Cloudflare Pages (main)"
  echo "Everything it needs is in place. Run again with --go to release."
  exit 0
fi

# ---- 2. Version ----
if [ "$HAVE" != "$VERSION" ]; then
  say "Setting package.json to $VERSION"
  npm version "$VERSION" --no-git-tag-version >/dev/null
  git add package.json
  [ ! -f package-lock.json ] || git add package-lock.json
  git commit --quiet -m "Version $VERSION"
  git push origin main || stop "could not push to main. The version commit is local only: $(git rev-parse --short HEAD)"
fi
COMMIT="$(git rev-parse HEAD)"

# ---- 3. Check ----
say "Waiting for the check of ${COMMIT:0:7}"
wait_for_run check.yml "$COMMIT"

# ---- 4. Tag and publish ----
say "Tagging $TAG"
git tag "$TAG" "$COMMIT"
git push origin "$TAG" || stop "could not push $TAG. The commit is on main and checked; nothing is on npm"
say "Waiting for the publish of $TAG"
wait_for_run publish.yml "$COMMIT"
HEAD_ON_NPM=""
for _ in $(seq 1 30); do
  HEAD_ON_NPM="$(npm view "uk-proved-rules@$VERSION" gitHead 2>/dev/null || true)"
  [ -z "$HEAD_ON_NPM" ] || break
  sleep 10
done
[ "$HEAD_ON_NPM" = "$COMMIT" ] || stop "npm gitHead for $VERSION is '${HEAD_ON_NPM:-not shown}', not $COMMIT. The tag is pushed; the site was not touched"

# ---- 5. Site ----
say "Building the site from $TAG"
TMP="$(mktemp -d)"
git worktree add --detach "$TMP/proofs" "$TAG" >/dev/null
(cd "$SITE" && python3 prototypes/build.py --proofs "$TMP/proofs" && python3 prototypes/build_md.py) \
  || stop "the site build failed. $VERSION is on npm; the site was not changed beyond the build's own files"
if [ -n "$(git -C "$SITE" status --porcelain)" ]; then
  git -C "$SITE" add -A
  git -C "$SITE" commit --quiet -m "The Rules: uk-proved-rules $VERSION"
fi
SITE_COMMIT="$(git -C "$SITE" rev-parse HEAD)"
DEPLOY="$(cd "$SITE" && unset CLOUDFLARE_API_TOKEN && npx wrangler pages deploy --branch main 2>&1)" \
  || { echo "$DEPLOY" >&2; stop "the deploy failed. The site commit $SITE_COMMIT is local and not deployed"; }
echo "$DEPLOY" | tail -5
URL="$(echo "$DEPLOY" | grep -o -E 'https://[^ ]+\.pages\.dev' | tail -1 || true)"

# ---- 6. Report ----
say "Released"
echo "  version:     $VERSION"
echo "  commit:      $COMMIT"
echo "  npm gitHead: $HEAD_ON_NPM"
echo "  site commit: $SITE_COMMIT"
echo "  deploy:      ${URL:-see the output above}"
