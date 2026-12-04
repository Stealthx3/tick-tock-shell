#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: merge-main.sh   (run inside a checkout, on a feature branch)
# Fetches and merges origin/main. If docs/status.md is the only conflict, keeps both sides (union merge),
# commits, and asks for a look by eye; with any other conflict it lists the files and leaves the merge open.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
branch=$(git branch --show-current)
case "$branch" in ""|main) echo "merge-main: switch to a feature branch first"; exit 2 ;; esac
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "merge-main: commit or stash your changes first"; exit 2; }
git fetch -q origin main
if git merge -q --no-edit origin/main >/dev/null 2>&1; then
    echo "merge-main: $branch merged origin/main, no conflicts"
    exit 0
fi
conflicts=$(git diff --name-only --diff-filter=U)
if [ -z "$conflicts" ]; then
    echo "merge-main: the merge or its commit failed (a hook?); see git status"; exit 1
fi
if [ "$conflicts" != docs/status.md ]; then
    echo "merge-main: resolve by hand (merge left open):"; echo "$conflicts"; exit 1
fi
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
git show :1:docs/status.md >"$tmp/base"
git show :2:docs/status.md >"$tmp/ours"
git show :3:docs/status.md >"$tmp/theirs"
git merge-file -p --union "$tmp/ours" "$tmp/base" "$tmp/theirs" >docs/status.md
git add docs/status.md
git commit -q --no-edit
echo "merge-main: $branch merged origin/main; docs/status.md union-merged: check status.md by eye"
