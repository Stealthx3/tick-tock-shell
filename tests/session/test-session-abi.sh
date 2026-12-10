#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The session's start-up check against the build's record (built-with):
# - the context-pies platform theme (Qt private API) is set only while the
#   installed Qt is the one Tick-Tock was built with (audit SH-03);
# - a KWin other than the title bar hook's is logged (audit SH-02);
# - this build's own record names the Qt and KWin that are installed here.
# Usage: test-session-abi.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
p=$(command -v readlink) && ln -s "$p" "$TT/sysbin/readlink"

mkdir -p "$TT/qt"
qt_now() { rm -f "$TT/qt/"*; : >"$TT/qt/libQt6Core.so.$1"; ln -s "libQt6Core.so.$1" "$TT/qt/libQt6Core.so.6"; }
printf 'qt=6.10.2\nqtcore=%s\nkwin=6.8.3\n' "$TT/qt/libQt6Core.so.6" >"$TT/built-with"
theme() { sed -n 's/^QT_QPA_PLATFORMTHEME=//p' "$TT/started.env" 2>/dev/null; }
logged() { grep -qF "$1" "$TT/log/logger" 2>/dev/null; }
run() { rm -f "$TT/log/logger"; tt_run TICKTOCK_BUILT_WITH="$TT/built-with" "$@"; }

qt_now 6.10.2; run
tt_check "same Qt: the platform theme is Tick-Tock's" test "$(theme)" = ticktock
if logged "title bar hook was built"; then tt_bad "same KWin: no hook warning"; else tt_ok "same KWin: no hook warning"; fi

qt_now 6.11.0; run
tt_check "Qt updated: the session still starts" test "$RC" -eq 0 -a -f "$TT/started.env"
tt_check "Qt updated: Plasma's own platform theme stays" test -z "$(theme)"
tt_check "Qt updated: the reason is logged" logged "Qt is 6.11.0 now, and Tick-Tock was built with Qt 6.10.2"

run QT_QPA_PLATFORMTHEME=gtk3
tt_check "a platform theme the user chose stays" test "$(theme)" = gtk3

rm -f "$TT/qt/"*; run TT_QT_VERSION=6.10.2
tt_check "no Qt Core link: qtpaths6 answers, same Qt" test "$(theme)" = ticktock
run TT_QT_VERSION=6.10.3
tt_check "no Qt Core link: qtpaths6 answers, other Qt" test -z "$(theme)"

qt_now 6.11.0; rm -f "$TT/log/logger"; tt_run TICKTOCK_BUILT_WITH="$TT/none"
tt_check "no record (an older build): the platform theme is set as before" test "$(theme)" = ticktock

qt_now 6.10.2; run TT_PLASMA=6.8.4
tt_check "KWin updated: the session still starts" test "$RC" -eq 0 -a -f "$TT/started.env"
tt_check "KWin updated: the hook mismatch is logged" \
    logged "KWin is 6.8.4 now, and Tick-Tock's title bar hook was built for KWin 6.8.3"

# This build's record, against this machine.
record="$(dirname "$SESSION")/built-with"
if [ -r "$record" ]; then
    qt=$(sed -n 's/^qt=//p' "$record"); lib=$(sed -n 's/^qtcore=//p' "$record"); kwin=$(sed -n 's/^kwin=//p' "$record")
    real=$(readlink -f "$lib" 2>/dev/null)
    OUT="record: qt=$qt qtcore=$lib -> $real kwin=$kwin"
    tt_check "this build's record: its Qt Core link names Qt $qt" test -n "$qt" -a "${real##*/libQt6Core.so.}" = "$qt"
    if [ -n "$kwin" ] && command -v kwin_wayland >/dev/null 2>&1; then
        running=$(kwin_wayland --version 2>/dev/null | awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^[0-9]+\.[0-9]+/) { print $i; exit } }')
        OUT="$OUT; kwin_wayland --version: $running"
        tt_check "this build's record: KWin $kwin is the installed KWin" test "$kwin" = "$running"
    fi
fi

tt_done
