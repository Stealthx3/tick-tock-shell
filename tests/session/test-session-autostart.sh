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

# The notification server is started again after an abnormal end (exit 255
# when Qt's Wayland connection breaks): a drop-in for the unit the generator
# makes from its entry, under that unit's name, with a limit.
entry="$SRC/session/xdg/autostart/org.ticktock.Notifications.desktop"
dropin="$SRC/session/systemd/notifications-restart.conf"
unit="app-$(basename "$entry" .desktop)@autostart.service.d"
OUT=$(grep -n "notifications-restart.conf" -A2 "$SRC/session/CMakeLists.txt")
tt_check "notifications: the restart drop-in is installed for $unit" grep -q "/$unit\"" "$SRC/session/CMakeLists.txt"
setting() { sed -n "s/^$1=//p" "$dropin" | tail -n 1; }
OUT="Restart=$(setting Restart) RestartPreventExitStatus=$(setting RestartPreventExitStatus) StartLimitBurst=$(setting StartLimitBurst) StartLimitIntervalSec=$(setting StartLimitIntervalSec)"
tt_check "notifications: restarted on failure" test "$(setting Restart)" = on-failure
tt_check "notifications: not when it says it cannot run (exit 1)" test "$(setting RestartPreventExitStatus)" = 1
tt_check "notifications: three starts a minute at most" test "$(setting StartLimitBurst)" = 3 -a "$(setting StartLimitIntervalSec)" = 60
tt_check "notifications: the limit is in [Unit]" sh -c "sed -n '/^\[Unit\]/,/^\[/p' '$dropin' | grep -q '^StartLimitBurst='"
if command -v systemd-analyze >/dev/null 2>&1; then
    # The drop-in on a unit as the generator writes it (ExitType=cgroup and
    # all): systemd reads both without a complaint.
    d=$(mktemp -d)
    mkdir -p "$d/$unit" "$d/runtime"
    cp "$dropin" "$d/$unit/50-tick-tock-restart.conf"
    printf '[Unit]\nDescription=t\n[Service]\nType=exec\nExitType=cgroup\nExecStart=/bin/true\nRestart=no\n' \
        >"$d/app-org.ticktock.Notifications@autostart.service"
    OUT=$(XDG_RUNTIME_DIR="$d/runtime" SYSTEMD_UNIT_PATH="$d:" systemd-analyze --user --no-pager verify "$d/app-org.ticktock.Notifications@autostart.service" 2>&1)
    tt_check "notifications: systemd reads the drop-in" test -z "$OUT"
    rm -rf "$d"
fi

tt_done
