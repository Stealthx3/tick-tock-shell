#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/watch-checks.sh [--green] [--minutes N] <component>#<pr>...   e.g. themes#41 shell#116
# Waits until every pull request has merged (--green: until its checks have passed) and stops at the FIRST
# failed check, conflict or closed PR, printing that job's failure lines. A queued PR whose checks fail
# never merges by itself, so waiting for "merged" alone can wait forever (home-search#110, 2026-12-16).
# Exit 0: all done. 1: something failed. 3: time is up.
set -u
green=0; minutes=150
while :; do case "${1:-}" in
  --green) green=1; shift ;;
  --minutes) minutes="$2"; shift 2 ;;
  *) break ;;
esac; done
[ $# -gt 0 ] || { sed -n 4,8p "$0"; exit 2; }

report() { # repository, pr: the failed jobs and their failure lines
  gh pr checks "$2" -R "$1" 2>/dev/null | awk -F'\t' '$2=="fail"{print $1"\t"$4}' | while IFS=$'\t' read -r name url; do
    echo "  failed: $name"
    gh api "repos/$1/actions/jobs/${url##*/}/logs" 2>/dev/null |
      grep -E '\*\*\*Failed|\*\*\*Timeout|FAIL|error:|tests failed' | sed -E 's/^[0-9T:.-]+Z //' | head -12 | cut -c1-220 | sed 's/^/    /'
  done
}

end=$(( $(date +%s) + minutes * 60 )); left=("$@")
while [ ${#left[@]} -gt 0 ]; do
  next=()
  for p in "${left[@]}"; do
    repo="Stealthx3/tick-tock-${p%#*}"; n="${p#*#}"
    read -r state merge < <(gh pr view "$n" -R "$repo" --json state,mergeable -q '"\(.state) \(.mergeable)"' 2>/dev/null)
    case "${state:-}" in
      MERGED) echo "$p: merged"; continue ;;
      CLOSED) echo "$p: CLOSED without merging"; exit 1 ;;
      "") next+=("$p"); continue ;; # GitHub did not answer: ask again
    esac
    [ "$merge" = CONFLICTING ] && { echo "$p: CONFLICT with main"; exit 1; }
    checks=$(gh pr checks "$n" -R "$repo" 2>/dev/null | cut -f2)
    if grep -qx fail <<<"$checks"; then echo "$p: a check FAILED"; report "$repo" "$n"; exit 1; fi
    if [ $green = 1 ] && [ -n "$checks" ] && ! grep -qx pending <<<"$checks"; then echo "$p: checks passed"; continue; fi
    next+=("$p")
  done
  left=("${next[@]+"${next[@]}"}")
  [ ${#left[@]} -eq 0 ] && break
  [ "$(date +%s)" -ge "$end" ] && { echo "time is up, still waiting for: ${left[*]}"; exit 3; }
  sleep 45
done
