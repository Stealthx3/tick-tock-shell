#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The session's end (audit SH-04): the restart drop-in exists while Plasma
# runs and is gone afterwards, and the user manager loses TICKTOCK_SESSION,
# PLASMA_DEFAULT_SHELL, Tick-Tock's QT_QPA_PLATFORMTHEME (and
# KDE_COREDUMP_NOTIFY when the script set it), also when the session script
# gets SIGTERM or SIGHUP while startplasma-wayland runs.
# Usage: test-session-cleanup.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"

dropin="$TT/run/systemd/user/plasma-plasmashell.service.d/50-tick-tock.conf"
unset_line() { grep -- '--user unset-environment' "$TT/log/systemctl" 2>/dev/null | tail -n 1; }
has_var() { unset_line | tr ' ' '\n' | grep -qx "$1"; }
reset() { rm -f "$TT/log/"* "$TT/user-manager.env"; }

check_cleanup() { # check_cleanup <label>
    tt_check "$1: the drop-in was there while Plasma ran" grep -qx 50-tick-tock.conf "$TT/log/dropin"
    tt_check "$1: the drop-in is gone" test ! -e "$dropin"
    tt_check "$1: TICKTOCK_SESSION cleared" has_var TICKTOCK_SESSION
    tt_check "$1: PLASMA_DEFAULT_SHELL cleared" has_var PLASMA_DEFAULT_SHELL
    if grep -qx KDE_COREDUMP_NOTIFY=1 "$TT/started.env" 2>/dev/null; then
        tt_check "$1: KDE_COREDUMP_NOTIFY cleared" has_var KDE_COREDUMP_NOTIFY
    fi
}

reset
echo QT_QPA_PLATFORMTHEME=ticktock >"$TT/user-manager.env"
tt_run
tt_check "normal end: exit status 0" test "$RC" -eq 0
check_cleanup "normal end"
tt_check "normal end: Tick-Tock's QT_QPA_PLATFORMTHEME cleared" has_var QT_QPA_PLATFORMTHEME

reset
echo QT_QPA_PLATFORMTHEME=gtk3 >"$TT/user-manager.env"
tt_run QT_QPA_PLATFORMTHEME=gtk3
OUT="$OUT
$(unset_line)"
if has_var QT_QPA_PLATFORMTHEME; then tt_bad "a platform theme the user chose stays"; else tt_ok "a platform theme the user chose stays"; fi

reset
tt_run TT_STARTPLASMA_STATUS=3
tt_check "Plasma's exit status is passed on" test "$RC" -eq 3
check_cleanup "exit status 3"

# The stand-in's parent is the session script: signal it mid-session.
for sig in TERM HUP; do
    reset
    echo QT_QPA_PLATFORMTHEME=ticktock >"$TT/user-manager.env"
    tt_run TT_STARTPLASMA_HOOK="kill -$sig \$(awk '{ print \$4 }' /proc/\$PPID/stat)"
    check_cleanup "SIG$sig"
    tt_check "SIG$sig: QT_QPA_PLATFORMTHEME cleared" has_var QT_QPA_PLATFORMTHEME
    tt_check "SIG$sig: the script exits non-zero" test "$RC" -ne 0
done

tt_done
