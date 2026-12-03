#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/queue-pr.sh <component> <pr-number>...   e.g. scripts/queue-pr.sh themes 41 42
# Scans the lines each PR adds with scripts/pii-scan.mjs (the PII standard, with this machine's private
# identity file) and queues its merge (auto-merge, merge commit). Run from this repository's root.
# Prints one line per PR; a PR with findings is not queued.
set -u
c="$1"; repo="Stealthx3/tick-tock-$c"; shift
tmp="$(mktemp -d)"; chk=".pii-pr-check.txt"   # pii-scan only scans files inside the repository
trap 'rm -rf "$tmp" "$chk"' EXIT
for n in "$@"; do
  gh pr diff -R "$repo" "$n" > "$tmp/diff" 2>/dev/null || { echo "$c#$n: diff unavailable, not queued"; continue; }
  grep '^+' "$tmp/diff" | grep -v '^+++' | cut -c2- > "$chk"
  if ! node scripts/pii-scan.mjs scan "$chk" > "$tmp/scan" 2>&1; then
    echo "$c#$n: CHECK BY EYE, not queued:"; grep -vE 'CLEAN|^\s*$' "$tmp/scan" | head -5 | sed 's/^/  /'; continue
  fi
  ok=0; for i in 1 2 3; do gh pr merge -R "$repo" "$n" --auto --merge >/dev/null 2>&1 && { ok=1; break; }; sleep 5; done
  [ $ok = 1 ] && echo "$c#$n: clean, queued" || echo "$c#$n: clean, queueing failed"
done
