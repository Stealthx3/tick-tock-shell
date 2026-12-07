#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tick-tock-autostart and the autostart entries (audit SH-08): the gate on
# TICKTOCK_SESSION, a missing component said once and not failed, and a
# TryExec naming each entry's program.
# Usage: test-session-autostart.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
AUTOSTART="$SRC/session/tick-tock-autostart"
tt_stub tt-component "echo ran >>\"$TT/log/component\""

run() { # run [VAR=value ...] -- <program>
    rm -f "$TT/log/component" "$TT/log/logger"
    OUT=$(env -i PATH="$TT/bin:$TT/sysbin" "$@" 2>&1); RC=$?
}
run sh "$AUTOSTART" tt-component
tt_check "outside the Tick-Tock session nothing runs" test "$RC" -eq 0 -a ! -e "$TT/log/component"
run TICKTOCK_SESSION=1 sh "$AUTOSTART" tt-component
tt_check "in the Tick-Tock session the program runs" test "$RC" -eq 0 -a -e "$TT/log/component"
run TICKTOCK_SESSION=1 sh "$AUTOSTART" no-such-program
tt_check "a missing program exits 0" test "$RC" -eq 0
tt_check "a missing program is logged" grep -q "no-such-program is not installed" "$TT/log/logger"

for entry in "$SRC"/session/xdg/autostart/*.desktop; do
    name=$(basename "$entry")
    program=$(sed -n 's/^Exec=tick-tock-autostart \([^ ]*\).*/\1/p' "$entry")
    tryexec=$(sed -n 's/^TryExec=//p' "$entry")
    OUT="Exec program '$program', TryExec '$tryexec'"
    tt_check "$name: TryExec names its program" test -n "$program" -a "$tryexec" = "$program"
    if command -v desktop-file-validate >/dev/null 2>&1; then
        OUT=$(desktop-file-validate "$entry" 2>&1)
        tt_check "$name: desktop-file-validate" test -z "$OUT"
    fi
done

tt_done
