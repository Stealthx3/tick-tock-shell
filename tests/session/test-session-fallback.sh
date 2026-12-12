#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# A KWin effect Tick-Tock replaces stays on when Tick-Tock's own is missing:
# the session defaults turn KWin's Overview off for ticktock-overview
# (tick-tock-windows), so without that effect installed the session must turn
# KWin's Overview back on for the login, and with it installed leave it off.
# Usage: test-session-fallback.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

overview() { # overview <key>: [Plugins] <key> as the started session reads it
    dirs=$(sed -n 's/^XDG_CONFIG_DIRS=//p' "$TT/started.env" 2>/dev/null)
    TT_READ_DIRS="$dirs" tt_read kwinrc Plugins "$1"
}

# Without tick-tock-windows' overview effect installed.
rm -rf "$TT/share/kwin"
tt_run
tt_check "no ticktock-overview: the session still starts" test "$RC" -eq 0
tt_check "no ticktock-overview: KWin's Overview stays on" test "$(overview overviewEnabled)" = true
tt_check "no ticktock-overview: KWin's Window View stays on" test "$(overview windowviewEnabled)" = true
tt_check "no ticktock-overview: its switch is off" test "$(overview ticktock-overviewEnabled)" = false
tt_check "no ticktock-overview: the session says why" \
    sh -c "grep -q 'window overview (tick-tock-windows) is not installed' '$TT/log/logger' 2>/dev/null || echo \"\$1\" | grep -q 'window overview (tick-tock-windows) is not installed'" _ "$OUT"

# With it installed (XDG_DATA_DIRS is $TT/share in the harness).
mkdir -p "$TT/share/kwin/effects/ticktock-overview"
echo '{}' >"$TT/share/kwin/effects/ticktock-overview/metadata.json"
tt_run
tt_check "ticktock-overview installed: KWin's Overview is off" test "$(overview overviewEnabled)" = false
tt_check "ticktock-overview installed: KWin's Window View is off" test "$(overview windowviewEnabled)" = false
tt_check "ticktock-overview installed: its switch is on" test "$(overview ticktock-overviewEnabled)" = true
tt_check "ticktock-overview installed: no overlay left from a login without it" \
    test ! -e "$TT/run/tick-tock-xdg/kwinrc"

tt_done
