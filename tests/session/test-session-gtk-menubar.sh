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
# Usage: test-session-gtk-menubar.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

ini="$TT/user/.config/gtk-3.0/settings.ini"
rc2="$TT/user/.gtkrc-2.0"
gmenu="$TT/run/systemd/user/plasma-gmenudbusmenuproxy.service.d/50-tick-tock.conf"
# What the session's files hold while Plasma runs.
during='cp "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" "'"$TT"'/during.ini" 2>/dev/null
cp "$HOME/.gtkrc-2.0" "'"$TT"'/during.rc2" 2>/dev/null
cp "$XDG_RUNTIME_DIR/systemd/user/plasma-gmenudbusmenuproxy.service.d/50-tick-tock.conf" "'"$TT"'/during.dropin" 2>/dev/null'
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
tt_check "the drop-in holds the proxy back only in a Tick-Tock login" grep -qx 'ConditionEnvironment=!TICKTOCK_SESSION=1' "$TT/during.dropin"
tt_check "while Plasma runs: no appmenu-gtk-module for GTK 3" test "$(key "$TT/during.ini" gtk-modules)" = colorreload-gtk-module
tt_check "while Plasma runs: no gtk-shell-shows-menubar" test -z "$(key "$TT/during.ini" gtk-shell-shows-menubar)"
tt_check "while Plasma runs: other GTK 3 settings stay" test "$(key "$TT/during.ini" gtk-theme-name)" = Breeze
tt_check "while Plasma runs: no appmenu-gtk-module for GTK 2" test -z "$(key "$TT/during.rc2" gtk-modules)"
tt_check "while Plasma runs: other GTK 2 settings stay" grep -qx 'gtk-theme-name="Breeze"' "$TT/during.rc2"
tt_check "afterwards: the drop-in is gone" test ! -e "$gmenu"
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
