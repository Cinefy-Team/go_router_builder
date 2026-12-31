#!/usr/bin/env bash
# Brings a new go_router_builder release from flutter/packages into this repo.
#
# It leaves the result in the local clone and writes `status` (and more) to
# $GITHUB_OUTPUT; pushing and opening the pull request or issue is done by the
# workflow. It never force pushes and never merges into main.
#
# Environment:
#   TARGET         version to sync; empty means the latest stable on pub.dev
#   UPSTREAM_REPO  where the original lives (default: flutter/packages)
#   SKIP_TESTS     "1" skips the test suites (only for tests of this script)
#   REPORT_DIR     where logs and the report go (default: a temp folder)
set -euo pipefail

UPSTREAM_REPO="${UPSTREAM_REPO:-https://github.com/flutter/packages}"
REPORT_DIR="${REPORT_DIR:-$(mktemp -d)}"
OUT="${GITHUB_OUTPUT:-/dev/stdout}"
VERSION_RE='^[0-9]+\.[0-9]+\.[0-9]+$'
PKG=packages/go_router_builder
PY="$(command -v python3 || command -v python)"

mkdir -p "$REPORT_DIR"

emit() { printf '%s=%s\n' "$1" "$2" >> "$OUT"; }
finish() { emit status "$1"; emit report "$REPORT_DIR/report.md"; echo "status: $1"; exit 0; }

current="$(tr -d '[:space:]' < UPSTREAM_VERSION)"
[[ "$current" =~ $VERSION_RE ]] || { echo "UPSTREAM_VERSION is not X.Y.Z: $current" >&2; exit 1; }

# Only X.Y.Z reaches the commands below: versions with a pre-release or build
# suffix, and anything else, are refused here.
latest="${TARGET:-}"
if [ -z "$latest" ]; then
  latest="$(curl -fsS https://pub.dev/api/packages/go_router_builder \
    | "$PY" -c 'import json,sys; print(json.load(sys.stdin)["latest"]["version"])')"
fi
[[ "$latest" =~ $VERSION_RE ]] || { echo "Not a stable X.Y.Z version: $latest" >&2; exit 1; }
emit version "$latest"
emit current "$current"

if [ "$latest" = "$current" ] || [ "$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -1)" = "$current" ]; then
  echo "Up to date: we have $current, upstream has $latest."
  finish none
fi

branch="update/$latest"
emit branch "$branch"
if git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
  echo "Branch $branch already exists: nothing to do."
  finish exists
fi

tag="go_router_builder-v$latest"
work="$(mktemp -d)"
git clone --quiet --filter=blob:none --no-checkout --depth 1 --no-tags "$UPSTREAM_REPO" "$work/up"
if ! git -C "$work/up" fetch --quiet --depth 1 origin "refs/tags/$tag:refs/tags/$tag" 2>/dev/null; then
  printf 'The tag `%s` does not exist in %s.\nThe release is on pub.dev but not tagged yet; run the workflow again later.\n' \
    "$tag" "$UPSTREAM_REPO" > "$REPORT_DIR/report.md"
  finish no_tag
fi
git -C "$work/up" sparse-checkout init --cone
git -C "$work/up" sparse-checkout set "$PKG"
git -C "$work/up" checkout --quiet "$tag"

# 1) `upstream` always holds the pure original, so the merge below is a
#    three-way merge with our changes preserved.
git checkout --quiet main
git checkout --quiet -B upstream origin/upstream 2>/dev/null || git checkout --quiet upstream
rm -rf "$PKG"
mkdir -p packages
cp -R "$work/up/$PKG" "$PKG"
rm -rf "$PKG/.dart_tool"
git add -A "$PKG"
if git diff --cached --quiet; then
  echo "upstream branch already has $latest."
else
  git commit --quiet -m "chore: import go_router_builder $latest from flutter/packages"
fi

# 2) Merge it into a new branch cut from main.
git checkout --quiet -b "$branch" main
if ! git merge --quiet --no-ff upstream -m "chore: merge go_router_builder $latest from upstream" 2>"$REPORT_DIR/merge.log"; then
  git diff --name-only --diff-filter=U > "$REPORT_DIR/conflicts.txt"
  git merge --abort
  git checkout --quiet main
  git branch -q -D "$branch"
  {
    echo "The merge of upstream $latest conflicts with our changes in:"
    echo
    sed 's/^/* `/; s/$/`/' "$REPORT_DIR/conflicts.txt"
    echo
    echo 'The `upstream` branch has the original release. To resolve it:'
    echo
    echo '```'
    echo "git fetch origin"
    echo "git checkout -b $branch origin/main"
    echo "git merge origin/upstream"
    echo "# fix the conflicts, then run the tests and open the pull request"
    echo '```'
  } > "$REPORT_DIR/report.md"
  finish conflict
fi
printf '%s\n' "$latest" > UPSTREAM_VERSION
git add UPSTREAM_VERSION
git commit --quiet -m "chore: update upstream to $latest"

# 3) The official suite, ours (the extra files in test_inputs) and the example.
results="$REPORT_DIR/results.txt"
: > "$results"
failed=0
run_suite() { # name, directory, commands...
  local name="$1" dir="$2"; shift 2
  local log="$REPORT_DIR/$name.log"
  if [ "${SKIP_TESTS:-0}" = "1" ]; then echo "$name: skipped" >> "$results"; return; fi
  if (cd "$dir" && "$@") > "$log" 2>&1; then
    echo "$name: passed ($(grep -Eo '\+[0-9]+: All tests passed' "$log" | tail -1 | sed 's/: All.*//'))" >> "$results"
  else
    echo "$name: FAILED" >> "$results"; failed=1
    tail -n 25 "$log" > "$REPORT_DIR/$name.tail"
  fi
}
run_suite "unit-tests" "$PKG" bash -c 'flutter pub get && dart test'
run_suite "builder-cases" "$PKG" bash -c 'dart run tool/run_tests.dart'
run_suite "example" example bash -c 'flutter pub get && dart run build_runner build -d && flutter test'

changelog="$(awk -v v="$latest" '$0=="## "v{f=1;next} /^## /{if(f)exit} f' "$PKG/CHANGELOG.md" | sed '/^$/{N;/^\n$/D}')"
{
  echo "Brings go_router_builder \`$latest\` (we had \`$current\`) from flutter/packages, tag \`$tag\`."
  echo
  echo "### Upstream changelog"
  echo
  echo "${changelog:-_No entry for this version in CHANGELOG.md._}"
  echo
  echo "### Tests"
  echo
  sed 's/^/* /' "$results"
  echo
  echo 'Nothing is merged automatically: review the diff and merge when it is fine.'
} > "$REPORT_DIR/report.md"

if [ "$failed" = "1" ]; then
  {
    echo
    echo "### What failed"
    for t in "$REPORT_DIR"/*.tail; do
      [ -e "$t" ] || continue
      echo; echo "\`$(basename "$t" .tail)\`, last lines:"; echo '```'; cat "$t"; echo '```'
    done
  } >> "$REPORT_DIR/report.md"
  finish tests_failed
fi
finish ready
