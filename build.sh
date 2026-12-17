#!/bin/bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: © 2026 m-creations GmbH
# build.sh: compiles a new version of the dist m-creations with redist.
#
#   DIST_URL     address the dist is served from (default
#                http://ql.m-creations.net; plain http, because the
#                Quicklisp client speaks nothing else)
#   REDIST_BIN   redist executable, an absolute path
#   PROJECTS     list of projects (default projects.txt)
#   WORKDIR      state, sources and output (default: this checkout)
#
# The state (distinfo.sexp, distinfo/) is committed. releases/ must hold
# every archive published so far before this runs: redist packs only
# what is missing, and an archive packed twice must not replace the
# published one. Exit status 3: no project changed, no new version.
set -euo pipefail

: "${DIST_URL:=http://ql.m-creations.net}"
: "${REDIST_BIN:?absolute path of redist}"
: "${WORKDIR:=$PWD}"
: "${PROJECTS:=projects.txt}"
export STORAGE_FILE="$WORKDIR/distinfo.sexp"
export DIST_SOURCE_DIR="$WORKDIR/sources/"
export DIST_OUTPUT_DIR="$WORKDIR/releases/"

cd "$WORKDIR"
if [ ! -e "$STORAGE_FILE" ]; then
  "$REDIST_BIN" add-dist m-creations --url "$DIST_URL"
fi
# add the projects the state does not know yet
known=$("$REDIST_BIN" list projects 2>/dev/null || true)
grep -v "^#" "$PROJECTS" | while read -r name url; do
  [ -n "$name" ] || continue
  grep -qw "$name" <<<"$known" || "$REDIST_BIN" add "$url" --name "$name"
done

mkdir -p releases/archives
sums() { find releases/archives -name '*.tgz' -exec sha256sum {} + | LC_ALL=C sort; }
previous=$(sed -n 's/^release-index-url: //p' releases/m-creations.txt 2>/dev/null || true)
previous=${previous:+releases/${previous#"$DIST_URL"/}}
sums > before.sums
"$REDIST_BIN" update -v -j 4
set +e
"$REDIST_BIN" compile -v -j 4 2>&1 | tee compile.log
rc=${PIPESTATUS[0]}
set -e
if grep -q 'identical project releases' compile.log; then
  echo "no project changed"; exit 3
fi
[ "$rc" -eq 0 ] || exit "$rc"

# no archive that existed before may have changed
sums > after.sums
changed=$(LC_ALL=C comm -23 before.sums after.sums)
rm -f before.sums after.sums
if [ -n "$changed" ]; then
  echo "published archives changed:" >&2; echo "$changed" >&2; exit 1
fi

# a version with the releases of the one before it is no new version;
# the caller then throws away what this run wrote
current=$(sed -n 's/^release-index-url: //p' releases/m-creations.txt)
current=releases/${current#"$DIST_URL"/}
if [ -n "$previous" ] && cmp -s "$previous" "$current"; then
  echo "no project changed"; exit 3
fi
