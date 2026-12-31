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

# The entries as installed: session/xdg/autostart as they are, and
# session/autostart/*.in with the path the build writes (here Fedora's).
mkdir -p "$TT/entries"
cp "$SRC"/session/xdg/autostart/*.desktop "$TT/entries/"
for entry in "$SRC"/session/autostart/*.desktop.in; do
    sed 's#@TICKTOCK_KEYBOARD_WATCHER@#/usr/libexec/tick-tock/keyboard-watcher#g' "$entry" >"$TT/entries/$(basename "$entry" .in)"
    OUT=$(grep -n '@' "$TT/entries/$(basename "$entry" .in)")
    tt_check "$(basename "$entry"): every value the build writes is known here" test -z "$OUT"
done
for entry in "$TT"/entries/*.desktop; do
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

# Every autostart component is started again after an abnormal end (exit 255
# when Qt's Wayland connection breaks, a crash KCrash no longer restarts): a
# drop-in for the unit the generator makes from each entry, under that unit's
# name, with a limit.
dropin="$SRC/session/systemd/autostart-restart.conf"
setting() { sed -n "s/^$1=//p" "$dropin" | tail -n 1; }
OUT="Restart=$(setting Restart) RestartPreventExitStatus=$(setting RestartPreventExitStatus) StartLimitBurst=$(setting StartLimitBurst) StartLimitIntervalSec=$(setting StartLimitIntervalSec)"
tt_check "restart drop-in: restarted on failure" test "$(setting Restart)" = on-failure
tt_check "restart drop-in: not when a component says it cannot run (exit 1)" test "$(setting RestartPreventExitStatus)" = 1
tt_check "restart drop-in: three starts a minute at most" test "$(setting StartLimitBurst)" = 3 -a "$(setting StartLimitIntervalSec)" = 60
tt_check "restart drop-in: the limit is in [Unit]" sh -c "sed -n '/^\[Unit\]/,/^\[/p' '$dropin' | grep -q '^StartLimitBurst='"
OUT=$(grep -n "TICKTOCK_RESTARTED_AUTOSTART\|autostart-restart.conf\|@autostart.service.d" "$SRC/session/CMakeLists.txt")
tt_check "restart drop-in: installed under each generated unit's name" grep -q 'DESTINATION "${KDE_INSTALL_SYSTEMDUSERUNITDIR}/app-${_entry}@autostart.service.d"' "$SRC/session/CMakeLists.txt"
restarted=$(sed -n 's/^set(TICKTOCK_RESTARTED_AUTOSTART \(.*\))$/ \1 /p' "$SRC/session/CMakeLists.txt")
count=0
for entry in "$TT"/entries/*.desktop; do
    id=$(basename "$entry" .desktop)
    count=$((count + 1))
    OUT="restarted entries:$restarted"
    tt_check "$id: has the restart drop-in" sh -c "case '$restarted' in *' $id '*) exit 0 ;; esac; exit 1"
done
OUT="$count entries"
tt_check "restart drop-in: all six components or more" test "$count" -ge 6
if command -v systemd-analyze >/dev/null 2>&1; then
    # The drop-in on each unit as the generator writes it (ExitType=cgroup
    # and all): systemd reads both without a complaint.
    for entry in "$TT"/entries/*.desktop; do
        unit="app-$(basename "$entry" .desktop)@autostart.service"
        d=$(mktemp -d)
        mkdir -p "$d/$unit.d" "$d/runtime"
        cp "$dropin" "$d/$unit.d/50-tick-tock-restart.conf"
        printf '[Unit]\nDescription=t\n[Service]\nType=exec\nExitType=cgroup\nExecStart=/bin/true\nRestart=no\n' >"$d/$unit"
        OUT=$(XDG_RUNTIME_DIR="$d/runtime" SYSTEMD_UNIT_PATH="$d:" systemd-analyze --user --no-pager verify "$d/$unit" 2>&1)
        tt_check "$unit: systemd reads the drop-in" test -z "$OUT"
        rm -rf "$d"
    done
fi

tt_done
