#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Runs the session script's check against this machine's real KWin and
# plasmashell. With TICKTOCK_EXPECT_PLASMA=in-range or out-of-range the verdict
# must match; without it the test only reports.
# Usage: test-installed-plasma.sh <built tick-tock-session> <supported-plasma.conf>
out=$(TICKTOCK_SUPPORTED_PLASMA="$2" sh "$1" --check 2>&1); rc=$?
echo "$out"
case "${TICKTOCK_EXPECT_PLASMA:-}" in
    in-range)     [ "$rc" -eq 0 ] ;;
    out-of-range) [ "$rc" -eq 1 ] ;;
    "")           echo "(no TICKTOCK_EXPECT_PLASMA: report only)"; exit 0 ;;
    *)            echo "TICKTOCK_EXPECT_PLASMA must be in-range or out-of-range" >&2; exit 2 ;;
esac
