#!/usr/bin/env bash
# Release one version of uk-proved-rules.
#
#     tools/release.sh VERSION          show what would happen, change nothing
#     tools/release.sh VERSION --go     do it
#
# package.json on main must already be at VERSION: main is protected, so that change arrives
# through a pull request like any other. The steps are in RELEASING.md. The script stops at
# the first failure and says where it stopped.
set -euo pipefail

usage() { echo "Usage: tools/release.sh VERSION [--go]"; exit 2; }
stop() { echo "STOPPED: $*" >&2; exit 1; }
say() { echo "== $*"; }

VERSION="" GO=0
while [ $# -gt 0 ]; do
  case "$1" in
    --go) GO=1; shift ;;
    -*) usage ;;
    *) [ -z "$VERSION" ] || usage; VERSION="$1"; shift ;;
  esac
done
[ -n "$VERSION" ] || usage

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"
TAG="v$VERSION"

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
for tool in gh npm node git; do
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
HAVE="$(node -p "require('./package.json').version")"
[ "$HAVE" = "$VERSION" ] \
  || stop "package.json on main says $HAVE, not $VERSION. Change it in a pull request, merge it, then run this again"
COMMIT="$(git rev-parse HEAD)"

if [ "$GO" -eq 0 ]; then
  say "Dry run: nothing has been changed. With --go this would:"
  echo "  1. wait for 'Check the proofs' on ${COMMIT:0:7} to pass"
  echo "  2. tag it $TAG, push the tag, and wait for 'Publish to npm' to pass"
  echo "  3. check that npm's gitHead for $VERSION is that commit"
  echo "Everything it needs is in place. Run again with --go to release."
  exit 0
fi

# ---- 2. Check ----
say "Waiting for the check of ${COMMIT:0:7}"
wait_for_run check.yml "$COMMIT"

# ---- 3. Tag and publish ----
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
[ "$HEAD_ON_NPM" = "$COMMIT" ] || stop "npm gitHead for $VERSION is '${HEAD_ON_NPM:-not shown}', not $COMMIT. The tag is pushed"

# ---- 4. Report ----
say "Released"
echo "  version:     $VERSION"
echo "  commit:      $COMMIT"
echo "  npm gitHead: $HEAD_ON_NPM"
echo "Nothing to do for the website: provedrules.com rebuilds itself from main."
