#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# GTK menu bars stay in their windows in the Tick-Tock session (the
# maintainer's decision of 2026-12-17), and a plain Plasma login gets back its
# global-menu setup: while Plasma runs, Plasma's GTK menu proxy is held back by
# a runtime drop-in, and appmenu-gtk-module and gtk-shell-shows-menubar are out
# of GTK's settings; afterwards both are back, with whatever else changed
# meanwhile kept. Also after a session that ended without its cleanup, and
# through --restore-plasma.
# The proxy is held back by the running session itself (its pid), not by
# TICKTOCK_SESSION, which a crashed session can leave in the user manager:
# after the session, or with a stale pid file, the drop-in stops nothing. The
# session's end clears TICKTOCK_SESSION in D-Bus's activation environment too,
# and every Plasma login that is not Tick-Tock's takes Tick-Tock's leftovers
# out of the user manager's environment (plasma-workspace/env).
# Usage: test-session-gtk-menubar.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

ini="$TT/user/.config/gtk-3.0/settings.ini"
rc2="$TT/user/.gtkrc-2.0"
gmenu="$TT/run/systemd/user/plasma-gmenudbusmenuproxy.service.d/50-tick-tock.conf"
# The drop-in's ExecCondition as systemd runs it (%t, $$), as a script:
# exit 0 lets the proxy start, 1 holds it back.
sed -n 's/^ExecCondition=//p' "$SRC/session/systemd/plasma-gmenudbusmenuproxy.conf" \
    | sed -e "s#%t#$TT/run#g" -e 's/\$\$/$/g' >"$TT/cond.sh"
cond() { eval "$(cat "$TT/cond.sh")"; }
tt_stub dbus-update-activation-environment "echo \"\$*\" >>\"$TT/log/dbus-env\""
# What the session's files hold while Plasma runs.
during='cp "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" "'"$TT"'/during.ini" 2>/dev/null
cp "$HOME/.gtkrc-2.0" "'"$TT"'/during.rc2" 2>/dev/null
cp "$XDG_RUNTIME_DIR/systemd/user/plasma-gmenudbusmenuproxy.service.d/50-tick-tock.conf" "'"$TT"'/during.dropin" 2>/dev/null
(eval "$(cat "'"$TT"'/cond.sh")"); echo $? >"'"$TT"'/during.cond"'
key() { sed -n "s/^$2=//p" "$1" 2>/dev/null; }
seed() { # as a Plasma login with its global-menu applet leaves the files
    mkdir -p "$(dirname "$ini")"
    printf '[Settings]\ngtk-theme-name=Breeze\ngtk-modules=colorreload-gtk-module:appmenu-gtk-module\ngtk-shell-shows-menubar=1\n' >"$ini"
    printf 'gtk-theme-name="Breeze"\ngtk-modules=appmenu-gtk-module\n' >"$rc2"
}
reset() { rm -f "$TT/during."* "$TT/log/"* "$TT/user/.config/ticktockrc"; rm -rf "$TT/user/.config/gtk-3.0" "$rc2"; }

reset
seed
tt_run TT_STARTPLASMA_HOOK="$during"
tt_check "the session starts" test "$RC" -eq 0
tt_check "while Plasma runs: the proxy's drop-in is there" test -s "$TT/during.dropin"
tt_check "the drop-in checks the running session, not an environment variable" grep -q '^ExecCondition=.*%t/tick-tock/session.pid' "$TT/during.dropin"
tt_check "while Plasma runs: the proxy is held back" test "$(cat "$TT/during.cond")" = 1
tt_check "while Plasma runs: no appmenu-gtk-module for GTK 3" test "$(key "$TT/during.ini" gtk-modules)" = colorreload-gtk-module
tt_check "while Plasma runs: no gtk-shell-shows-menubar" test -z "$(key "$TT/during.ini" gtk-shell-shows-menubar)"
tt_check "while Plasma runs: other GTK 3 settings stay" test "$(key "$TT/during.ini" gtk-theme-name)" = Breeze
tt_check "while Plasma runs: no appmenu-gtk-module for GTK 2" test -z "$(key "$TT/during.rc2" gtk-modules)"
tt_check "while Plasma runs: other GTK 2 settings stay" grep -qx 'gtk-theme-name="Breeze"' "$TT/during.rc2"
tt_check "afterwards: the drop-in is gone" test ! -e "$gmenu"
tt_check "afterwards: the pid file is gone" test ! -e "$TT/run/tick-tock/session.pid"
( cond ); tt_check "afterwards: a drop-in left behind would let the proxy start" test $? -eq 0
tt_check "afterwards: TICKTOCK_SESSION cleared in D-Bus's activation environment" grep -qx 'TICKTOCK_SESSION=' "$TT/log/dbus-env"
tt_check "afterwards: GTK 3's modules are back" test "$(key "$ini" gtk-modules)" = colorreload-gtk-module:appmenu-gtk-module
tt_check "afterwards: gtk-shell-shows-menubar is back" test "$(key "$ini" gtk-shell-shows-menubar)" = 1
tt_check "afterwards: GTK 2's module is back" test "$(key "$rc2" gtk-modules)" = appmenu-gtk-module
tt_check "afterwards: nothing left in [Saved]" test -z "$(tt_read ticktockrc Saved GtkAppMenuModule3)$(tt_read ticktockrc Saved GtkShellShowsMenubar3)$(tt_read ticktockrc Saved GtkAppMenuModule2)"

# A module kde-gtk-config adds while the session runs stays.
reset
seed
tt_run TT_STARTPLASMA_HOOK='kwriteconfig6 --file "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" --group Settings --key gtk-modules colorreload-gtk-module:window-decorations-gtk-module'
tt_check "a module added meanwhile stays, and ours is back" \
    test "$(key "$ini" gtk-modules)" = colorreload-gtk-module:window-decorations-gtk-module:appmenu-gtk-module

# Nothing of the global menu in the files: nothing to take out or put back.
reset
mkdir -p "$(dirname "$ini")"
printf '[Settings]\ngtk-modules=colorreload-gtk-module\n' >"$ini"
cp "$ini" "$TT/before.ini"
tt_run TT_STARTPLASMA_HOOK="$during"
tt_check "no global menu: GTK 3's settings are the same while Plasma runs" cmp -s "$TT/before.ini" "$TT/during.ini"
tt_check "no global menu: and afterwards" cmp -s "$TT/before.ini" "$ini"
tt_check "no global menu: nothing saved" test -z "$(tt_read ticktockrc Saved GtkAppMenuModule3)"
tt_check "no global menu: no GTK 2 file made" test ! -e "$rc2"

# A session killed before its cleanup: the next login keeps the first record,
# and its own end puts everything back.
reset
seed
tt_run TT_STARTPLASMA_HOOK="kill -KILL \$(awk '{ print \$4 }' /proc/\$PPID/stat)"
tt_check "killed: the settings are still out" test "$(key "$ini" gtk-modules)" = colorreload-gtk-module
tt_check "killed: the record stays" test "$(tt_read ticktockrc Saved GtkShellShowsMenubar3)" = 1
# The drop-in and the pid file are left behind, and the user manager still has
# TICKTOCK_SESSION=1: a plain Plasma login in the same user manager.
tt_check "killed: the drop-in and the pid file are left" test -e "$gmenu" -a -e "$TT/run/tick-tock/session.pid"
( cond ); tt_check "killed, then a plain Plasma login: the proxy starts" test $? -eq 0
sed "s#@TICKTOCK_SHELL_PACKAGE@#org.ticktock.desktop#" "$SRC/session/plasma-env/tick-tock-leftovers.sh.in" >"$TT/leftovers.sh"
printf 'HOME=/x\nTICKTOCK_SESSION=1\nPLASMA_DEFAULT_SHELL=org.ticktock.desktop\nQT_QPA_PLATFORMTHEME=ticktock\n' >"$TT/user-manager.env"
rm -f "$TT/log/systemctl"
env -i PATH="$TT/bin:$TT/sysbin" sh -c ". '$TT/leftovers.sh'"
tt_check "plain Plasma login: Tick-Tock's leftovers leave the user manager" \
    grep -qx -- '--user unset-environment TICKTOCK_SESSION PLASMA_DEFAULT_SHELL QT_QPA_PLATFORMTHEME' "$TT/log/systemctl"
printf 'TICKTOCK_SESSION=1\nPLASMA_DEFAULT_SHELL=org.kde.plasma.desktop\nQT_QPA_PLATFORMTHEME=gtk3\n' >"$TT/user-manager.env"
rm -f "$TT/log/systemctl"
env -i PATH="$TT/bin:$TT/sysbin" sh -c ". '$TT/leftovers.sh'"
tt_check "plain Plasma login: values that are not Tick-Tock's stay" grep -qx -- '--user unset-environment TICKTOCK_SESSION' "$TT/log/systemctl"
printf 'TICKTOCK_SESSION=1\n' >"$TT/user-manager.env"
rm -f "$TT/log/systemctl"
env -i PATH="$TT/bin:$TT/sysbin" TICKTOCK_SESSION=1 sh -c ". '$TT/leftovers.sh'"
tt_check "a Tick-Tock login: nothing taken out" test ! -s "$TT/log/systemctl"
rm -f "$TT/user-manager.env"
rm -f "$gmenu"
tt_run
tt_check "next login's end: the module is back" test "$(key "$ini" gtk-modules)" = colorreload-gtk-module:appmenu-gtk-module
tt_check "next login's end: gtk-shell-shows-menubar is back" test "$(key "$ini" gtk-shell-shows-menubar)" = 1

# --restore-plasma after a session that never cleaned up.
reset
seed
tt_run TT_STARTPLASMA_HOOK="kill -KILL \$(awk '{ print \$4 }' /proc/\$PPID/stat)"
rm -f "$gmenu"
OUT=$(env -i HOME="$TT/user" XDG_CONFIG_HOME="$TT/user/.config" PATH="$TT/bin:$TT/sysbin" \
    TICKTOCK_GTK_MENUBAR="$SRC/session/tick-tock-gtk-menubar" sh "$SESSION" --restore-plasma 2>&1)
tt_check "--restore-plasma: the module is back" test "$(key "$ini" gtk-modules)" = colorreload-gtk-module:appmenu-gtk-module
tt_check "--restore-plasma: gtk-shell-shows-menubar is back" test "$(key "$ini" gtk-shell-shows-menubar)" = 1
tt_check "--restore-plasma: GTK 2's module is back" test "$(key "$rc2" gtk-modules)" = appmenu-gtk-module

tt_done
