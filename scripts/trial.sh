#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/trial.sh
# The daily trial: the whole shell from today's main of every component, through the full CI, on a throwaway
# branch (trial-<date>). Moves no pin on main. Prints "no pin changed" and stops if there is nothing new;
# otherwise waits (about 70 minutes), prints the failed jobs with their failure lines, and deletes the branch.
# Run from this repository's root; skip it while a round's own pins PR is in CI.
set -eu
repo=Stealthx3/tick-tock-shell; b="trial-$(date +%F)"; w="$(mktemp -d)"
cleanup() { git worktree remove --force "$w" 2>/dev/null || true; git branch -qD "$b" 2>/dev/null || true; }
trap cleanup EXIT
git fetch -q origin
git worktree add -q -B "$b" "$w" origin/main
moved=$(cd "$w" && python3 scripts/pins-refresh.py); echo "$moved"
[ "$moved" = "no pin changed" ] && exit 0
git -C "$w" commit -qam "Daily trial: every component's main" >/dev/null
git -C "$w" push -qf origin "$b"
sha=$(git -C "$w" rev-parse HEAD)
gh workflow run ci.yml -R "$repo" --ref "$b"
run=; for _ in $(seq 20); do sleep 6; run=$(gh run list -R "$repo" --workflow ci.yml --commit "$sha" -L 1 --json databaseId -q '.[0].databaseId'); [ -n "$run" ] && break; done
[ -n "$run" ] || { echo "the trial did not start"; exit 1; }
echo "trial: https://github.com/$repo/actions/runs/$run"
rc=0; gh run watch "$run" -R "$repo" --interval 60 --exit-status >/dev/null 2>&1 || rc=1
gh run view "$run" -R "$repo" --json jobs -q '.jobs[]|"\(.conclusion)\t\(.name)"'
[ $rc = 0 ] || gh run view "$run" -R "$repo" --log-failed 2>/dev/null | grep -E '\*\*\*Failed|\*\*\*Timeout|FAIL|error:|tests failed' | cut -f1,3- | cut -c1-240 | head -40
git push -q origin --delete "$b" || true
exit $rc
