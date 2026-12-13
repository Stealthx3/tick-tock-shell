#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# tick-tock-session --restore-plasma (audit SH-06): the first login keeps the
# shared settings it replaces in ticktockrc [Saved], and --restore-plasma puts
# them back, except a setting the user changed since.
# Usage: test-session-restore.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

cfg="$TT/user/.config"
tab=$(printf '\t')
w() { "$TT_KWRITE" --file "$cfg/$1" --group "$2" --key "$3" "$4"; }
expect() { # expect <name> <value> <file> <group...> <key>
    name="$1"; want="$2"; shift 2
    got=$(tt_read "$@")
    if [ "$got" = "$want" ]; then tt_ok "$name"; else OUT="got: '$got', wanted '$want'"; tt_bad "$name"; fi
}
restore() { # like tt_run, with --restore-plasma
    rm -f "$TT/log/lookandfeel"
    OUT=$(env -i HOME="$TT/user" XDG_CONFIG_HOME="$cfg" XDG_RUNTIME_DIR="$TT/run" PATH="$TT/bin:$TT/sysbin" \
        XDG_CONFIG_DIRS="$TT/etc-xdg" "$@" sh "$SESSION" --restore-plasma 2>&1)
    RC=$?
}
# plasma-apply-lookandfeel's stand-in records the theme it applies.
tt_stub plasma-apply-lookandfeel "echo \"\$*\" >>\"$TT/log/lookandfeel\"
[ \"\$1\" = --apply ] && \"$TT_KWRITE\" --file kdeglobals --group KDE --key LookAndFeelPackage \"\$2\"
exit 0"

wtw_kde="Alt+Tab${tab}Meta+Tab,Alt+Tab${tab}Meta+Tab,Walk Through Windows"
next_kde="Meta+Tab,Meta+Tab,Walk through activities"
w kglobalshortcutsrc kwin "Walk Through Windows" "$wtw_kde"
w kglobalshortcutsrc plasmashell "next activity" "$next_kde"
w kdeglobals KDE LookAndFeelPackage org.kde.breezedark.desktop
w kdeglobals Sounds Theme ocean
tt_run
expect "first login: the global theme is left alone" org.kde.breezedark.desktop kdeglobals KDE LookAndFeelPackage
tt_check "first login: no global theme applied" test ! -s "$TT/log/lookandfeel"
expect "first login: Ember sound theme" org.ticktock.ember kdeglobals Sounds Theme
expect "first login: Walk Through Windows changed" "Alt+Tab,Meta+Tab${tab}Alt+Tab,Walk Through Windows" \
    kglobalshortcutsrc kwin "Walk Through Windows"
expect "saved: Walk Through Windows" "$wtw_kde" ticktockrc Saved WalkThroughWindows
expect "saved: no Reverse entry before" "<unset>" ticktockrc Saved WalkThroughWindowsReverse
expect "saved: no global theme (none was changed)" "" ticktockrc Saved LookAndFeelPackage
expect "saved: no title bar middle click before" "<unset>" ticktockrc Saved CommandActiveTitlebar2
tt_run
expect "a second login keeps the first saved value" "$wtw_kde" ticktockrc Saved WalkThroughWindows

# The user changes the inactive title bar binding afterwards: that one stays.
w kwinrc MouseBindings CommandInactiveTitlebar2 Lower
rm -f "$TT/started.env"
restore
tt_check "--restore-plasma exits 0" test "$RC" -eq 0
tt_check "--restore-plasma never starts Plasma" test ! -e "$TT/started.env"
expect "restored: Walk Through Windows" "$wtw_kde" kglobalshortcutsrc kwin "Walk Through Windows"
expect "restored: Reverse back to KDE's default (no entry)" "" kglobalshortcutsrc kwin "Walk Through Windows (Reverse)"
expect "restored: Walk through activities" "$next_kde" kglobalshortcutsrc plasmashell "next activity"
expect "removed: the overview's Meta+Tab" "" kglobalshortcutsrc kwin "Tick-Tock Window Overview"
expect "restored: active title bar middle click (no entry)" "" kwinrc MouseBindings CommandActiveTitlebar2
expect "kept: the inactive one the user changed" Lower kwinrc MouseBindings CommandInactiveTitlebar2
tt_check "restored: no global theme applied (none was changed)" test ! -s "$TT/log/lookandfeel"
expect "restored: the sound theme" ocean kdeglobals Sounds Theme
expect "markers cleared" "" ticktockrc Session MetaTabFreed
expect "saved values cleared" "" ticktockrc Saved WalkThroughWindows

# A login from an older Tick-Tock applied Ember and saved the theme before it:
# --restore-plasma still puts that theme back.
rm -rf "$cfg"; mkdir -p "$cfg"
w kdeglobals KDE LookAndFeelPackage org.ticktock.ember.desktop
w ticktockrc Saved LookAndFeelPackage org.kde.breezedark.desktop
restore
tt_check "older login: the saved global theme is applied back" grep -qx -- "--apply org.kde.breezedark.desktop" "$TT/log/lookandfeel"
expect "older login: the saved theme is cleared" "" ticktockrc Saved LookAndFeelPackage

# Nothing saved (no Tick-Tock login yet): nothing changes.
rm -rf "$cfg"; mkdir -p "$cfg"
w kdeglobals KDE LookAndFeelPackage org.kde.breeze.desktop
restore
tt_check "nothing saved: exits 0 without applying a theme" test "$RC" -eq 0 -a ! -e "$TT/log/lookandfeel"

tt_done
