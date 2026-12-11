#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The skip gate (audit SH-01): ctest counts a skipped test (SKIP_RETURN_CODE)
# as passed, so a missing package or device silently turned whole e2e suites
# off. Fail when ctest's log shows a skipped test that the allow-list does not
# allow for this CI leg.
#   ci/check-skips.sh <ctest log> <allow-list> <leg>
# Allow-list lines: "<leg or *> <extended regex for the whole test name> <why>".
set -u
log="${1:?ctest log}"
allow="${2:?allow-list}"
leg="${3:?leg}"

skipped=$(sed -nE 's/^.*Test +#[0-9]+: ([^ ]+) .*\*\*\*Skipped.*$/\1/p' "$log" | sort -u)
fail=0
count=0
for test in $skipped; do
    count=$((count + 1))
    why=$(awk -v leg="$leg" -v test="$test" '
        /^[[:space:]]*(#|$)/ { next }
        ($1 == leg || $1 == "*") && test ~ ("^(" $2 ")$") {
            $1 = ""; $2 = ""; sub(/^ +/, ""); print (length($0) ? $0 : "allowed"); exit }' "$allow")
    if [ -n "$why" ]; then
        echo "check-skips: allowed skip on $leg: $test ($why)"
    else
        echo "::error::$test was skipped on $leg, and ci/allowed-skips.txt does not allow it"
        fail=1
    fi
done
echo "check-skips: $count skipped on $leg"
exit "$fail"
