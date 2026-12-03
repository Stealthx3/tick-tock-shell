#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/open-prs.sh   Lists every Tick-Tock repository's open PRs: number, merge state, auto-merge, title.
for r in context-pies controls home-search input notifications pie-engine shell table themes timepiece windows; do
  gh pr list -R "Stealthx3/tick-tock-$r" --json number,title,mergeStateStatus,autoMergeRequest \
    -q '.[]|"'"$r"' #\(.number) \(.mergeStateStatus) auto=\(.autoMergeRequest!=null) \(.title)"' 2>/dev/null
done
