#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# ci/check-skips.sh (audit SH-01) on sample ctest logs.
# Usage: test-check-skips.sh <source dir>
SRC="$1"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pass=0
fail=0
expect() { # expect <name> <exit status> <leg>
    out=$(sh "$SRC/ci/check-skips.sh" "$work/log" "$work/allow" "$3" 2>&1); rc=$?
    if [ "$rc" -eq "$2" ]; then pass=$((pass + 1)); echo "ok   $1"
    else fail=$((fail + 1)); echo "FAIL $1 (exit $rc, wanted $2)"; echo "$out" | sed 's/^/     /'; fi
}

cat >"$work/log" <<'LOG'
  1/4 Test   #1: tick-tock-shell.integration.cores ...........   Passed    0.01 sec
  2/4 Test   #2: tick-tock-windows.e2e.check .................***Skipped   0.00 sec
  3/4 Test   #3: tick-tock-table.e2e.atspi ...................***Skipped   0.00 sec
  4/4 Test   #4: tick-tock-shell.session.version-check .......   Passed    0.20 sec
100% tests passed, 0 tests failed out of 4
LOG
printf '# comment\ndebian-13  .*\\.e2e\\..*  out of range\n' >"$work/allow"
expect "skips on a leg with no allowance fail" 1 ubuntu-26.04
expect "skips the leg allows pass" 0 debian-13
printf '*  tick-tock-windows\\.e2e\\.check  reason\n' >"$work/allow"
expect "one allowed, one not: fail" 1 arch
printf '*  tick-tock-windows\\.e2e\\.check\nubuntu-26.04 tick-tock-table\\.e2e\\.atspi why\n' >"$work/allow"
expect "every skip allowed (wildcard and leg)" 0 ubuntu-26.04
printf '*  tick-tock-windows\\.e2e\n*  tick-tock-table\\.e2e\\.atspi\n' >"$work/allow"
expect "a pattern matches whole names only" 1 arch
sed -i '/Skipped/d' "$work/log"; : >"$work/allow"
expect "no skips: pass" 0 arch

echo "check-skips: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
