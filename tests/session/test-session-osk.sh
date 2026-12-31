#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The on-screen keyboard for any text field that gets the focus (the
# maintainer, 2026-12-31): on KWin 6.6, tick-tock-session gives KWin
# KWIN_IM_SHOW_ALWAYS=1 through a runtime drop-in on plasma-kwin_wayland.service
# for its own login, and takes it away at the end; only with tick-tock-input's
# keyboard watcher installed, which turns it off while a keyboard is connected. KWin 6.7 and later ignore the
# variable (a visibility mode replaced it), so they get no drop-in. The
# variable never reaches the user manager's environment, and a drop-in left by
# a crashed session goes at the start of the next login that is not Tick-Tock's,
# where tick-tock-input's keyboard watcher also puts back what it changed.
# Usage: test-session-osk.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

kwin_d="$TT/run/systemd/user/plasma-kwin_wayland.service.d"
during='cp "$XDG_RUNTIME_DIR/systemd/user/plasma-kwin_wayland.service.d/50-tick-tock.conf" "'"$TT"'/during.dropin" 2>/dev/null'
tt_stub keyboard-watcher-installed "exit 0"
run() { # run <Plasma version> [watcher]
    rm -f "$TT/during.dropin" "$TT/log/systemctl"
    tt_run TT_PLASMA="$1" TICKTOCK_KWIN_DROPIN="$SRC/session/systemd/plasma-kwin_wayland.conf" TT_STARTPLASMA_HOOK="$during" \
        TICKTOCK_KEYBOARD_WATCHER="${2:-$TT/bin/keyboard-watcher-installed}"
}

run 6.6.7
tt_check "KWin 6.6: the session starts" test "$RC" -eq 0
tt_check "KWin 6.6: while Plasma runs, KWin's drop-in is there" test -s "$TT/during.dropin"
tt_check "KWin 6.6: it sets KWIN_IM_SHOW_ALWAYS=1 for KWin" grep -qx 'Environment=KWIN_IM_SHOW_ALWAYS=1' "$TT/during.dropin"
tt_check "KWin 6.6: it is the installed file" cmp -s "$TT/during.dropin" "$SRC/session/systemd/plasma-kwin_wayland.conf"
tt_check "KWin 6.6: the variable is not in Plasma's environment" sh -c "! grep -q '^KWIN_IM_SHOW_ALWAYS=' '$TT/started.env'"
tt_check "KWin 6.6: afterwards the drop-in is gone" test ! -e "$kwin_d/50-tick-tock.conf"
tt_check "KWin 6.6: systemd reloaded after it went" grep -qx -- '--user daemon-reload' "$TT/log/systemctl"

run 6.6.7 "$TT/no-watcher"
tt_check "KWin 6.6 without tick-tock-input's watcher: the session starts" test "$RC" -eq 0
tt_check "KWin 6.6 without the watcher: no drop-in (nothing would turn it off with a keyboard)" test ! -e "$TT/during.dropin"

for v in 6.7.5 6.8.3; do
    run "$v"
    tt_check "KWin $v: the session starts" test "$RC" -eq 0
    tt_check "KWin $v: no KWin drop-in (it ignores the variable)" test ! -e "$TT/during.dropin"
done

# The drop-in can't be copied: the session warns and starts all the same.
rm -f "$TT/during.dropin"
tt_run TT_PLASMA=6.6.7 TICKTOCK_KWIN_DROPIN="$TT/missing.conf" TT_STARTPLASMA_HOOK="$during" TICKTOCK_KEYBOARD_WATCHER="$TT/bin/keyboard-watcher-installed"
tt_check "missing drop-in: the session starts" test "$RC" -eq 0
tt_check "missing drop-in: a warning says what is lost" sh -c "echo \"\$1\" | grep -q 'only for a finger'" _ "$OUT"

# A crashed Tick-Tock session's drop-in, at the start of the next login.
sed -e "s#@TICKTOCK_SHELL_PACKAGE@#org.ticktock.desktop#" -e "s#@TICKTOCK_KEYBOARD_WATCHER@#/nonexistent#" \
    "$SRC/session/plasma-env/tick-tock-leftovers.sh.in" >"$TT/leftovers.sh"
mkdir -p "$kwin_d"
cp "$SRC/session/systemd/plasma-kwin_wayland.conf" "$kwin_d/50-tick-tock.conf"
rm -f "$TT/log/systemctl" "$TT/user-manager.env"
env -i PATH="$TT/bin:$TT/sysbin" XDG_RUNTIME_DIR="$TT/run" TICKTOCK_SESSION=1 sh -c ". '$TT/leftovers.sh'"
tt_check "a Tick-Tock login: KWin's drop-in stays" test -e "$kwin_d/50-tick-tock.conf"
env -i PATH="$TT/bin:$TT/sysbin" XDG_RUNTIME_DIR="$TT/run" sh -c ". '$TT/leftovers.sh'"
tt_check "plain Plasma login: a drop-in left behind is removed" test ! -e "$kwin_d/50-tick-tock.conf"
tt_check "plain Plasma login: systemd reloaded before KWin starts" grep -qx -- '--user daemon-reload' "$TT/log/systemctl"
rm -f "$TT/log/systemctl"
env -i PATH="$TT/bin:$TT/sysbin" XDG_RUNTIME_DIR="$TT/run" sh -c ". '$TT/leftovers.sh'"
tt_check "plain Plasma login with no drop-in: no reload" sh -c "! grep -q daemon-reload '$TT/log/systemctl' 2>/dev/null"

# The on-screen keyboard setting tick-tock-input's watcher changed in kwinrc,
# after a crash: the watcher puts it back at the next plain Plasma login.
tt_stub keyboard-watcher "echo \"\$*\" >>\"$TT/log/watcher\""
sed -e "s#@TICKTOCK_SHELL_PACKAGE@#org.ticktock.desktop#" -e "s#@TICKTOCK_KEYBOARD_WATCHER@#$TT/bin/keyboard-watcher#" \
    "$SRC/session/plasma-env/tick-tock-leftovers.sh.in" >"$TT/leftovers.sh"
leftovers() { env -i PATH="$TT/bin:$TT/sysbin" HOME="$TT/user" XDG_RUNTIME_DIR="$TT/run" "$@" sh -c ". '$TT/leftovers.sh'"; }
rm -f "$TT/log/watcher"
leftovers
tt_check "plain Plasma login, nothing the watcher changed: it is not run" test ! -e "$TT/log/watcher"
mkdir -p "$TT/user/.local/state/tick-tock"
echo '{}' >"$TT/user/.local/state/tick-tock/keyboard-autoshow.json"
leftovers
tt_check "plain Plasma login after a crash: the watcher puts the setting back" grep -qx -- '--restore' "$TT/log/watcher"
rm -f "$TT/log/watcher"
leftovers TICKTOCK_SESSION=1
tt_check "a Tick-Tock login: the watcher's own run does that" test ! -e "$TT/log/watcher"

if command -v systemd-analyze >/dev/null 2>&1; then
    # The drop-in on Plasma's unit as KWin ships it (but its BusName, which
    # needs a D-Bus socket unit here): systemd reads both.
    d=$(mktemp -d)
    unit=plasma-kwin_wayland.service
    mkdir -p "$d/$unit.d" "$d/runtime"
    cp "$SRC/session/systemd/plasma-kwin_wayland.conf" "$d/$unit.d/50-tick-tock.conf"
    printf '[Unit]\nDescription=KDE Wayland Compositor\nPartOf=graphical-session.target\n[Service]\nExecStart=/bin/true\nSlice=session.slice\n' >"$d/$unit"
    OUT=$(XDG_RUNTIME_DIR="$d/runtime" SYSTEMD_UNIT_PATH="$d:" systemd-analyze --user --no-pager verify "$d/$unit" 2>&1)
    tt_check "$unit: systemd reads the drop-in" test -z "$OUT"
    rm -rf "$d"
fi

tt_done
