#!/bin/bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: © 2026 m-creations GmbH
# pull.sh ROOT: brings the web root of ql.m-creations.net up to date
# with the dist published on GitHub. Run from a timer on the server.
# Archives first, the index after them, so the index never names a
# file that is missing. Files are only added.
#
# ROOT/          checkout of the branch gh-pages (the index)
# ROOT/archives/ the archives, assets of the releases
set -euo pipefail

root=${1:?web root}
repo=${DIST_REPOSITORY:-m-creations/dist}
api=https://api.github.com/repos/$repo/releases

[ -d "$root/.git" ] ||
  git clone -q --branch gh-pages "https://github.com/$repo.git" "$root"

page=1
while :; do
  assets=$(curl -fsSL "$api?per_page=100&page=$page" |
             grep -o '"browser_download_url": *"[^"]*"' | cut -d'"' -f4 || true)
  [ -n "$assets" ] || break
  for url in $assets; do
    file=${url##*/}                       # <project>-<commit>.tgz
    project=${file%-*}
    target=$root/archives/$project/$file
    [ -e "$target" ] && continue
    mkdir -p "$(dirname "$target")"
    curl -fsSL -o "$target.part" "$url" && mv "$target.part" "$target"
  done
  page=$((page + 1))
done

git -C "$root" pull -q --ff-only
