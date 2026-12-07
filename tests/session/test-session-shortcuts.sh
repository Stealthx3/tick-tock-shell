#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The session's first-login shortcut and mouse-binding writes:
# - Meta+Tab freed from Walk Through Windows and Walk through activities, and
#   given to the window overview, also when kglobalaccel stored "none,none"
#   for it (audit LW-01);
# - the title bar middle click;
# - markers set only after every write succeeded (audit SH-05).
# Usage: test-session-shortcuts.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

tab=$(printf '\t')
cfg="$TT/user/.config"
overview="Meta+Tab,Meta+Tab,Tick-Tock: window overview"
fresh() { rm -rf "$cfg"; mkdir -p "$cfg"; rm -f "$TT/log/"*; }
expect() { # expect <name> <value> <file> <group...> <key>
    name="$1"; want="$2"; shift 2
    if [ "$(tt_read "$@")" = "$want" ]; then tt_ok "$name"; else OUT="got: $(tt_read "$@")"; tt_bad "$name"; fi
}

# First login.
fresh; tt_run
expect "Walk Through Windows keeps Alt+Tab only" "Alt+Tab,Meta+Tab${tab}Alt+Tab,Walk Through Windows" \
    kglobalshortcutsrc kwin "Walk Through Windows"
expect "Walk Through Windows (Reverse) keeps Alt+Shift+Tab only" \
    "Alt+Shift+Tab,Meta+Shift+Tab${tab}Alt+Shift+Tab,Walk Through Windows (Reverse)" \
    kglobalshortcutsrc kwin "Walk Through Windows (Reverse)"
expect "Walk through activities loses Meta+Tab" "none,Meta+Tab,Walk through activities" \
    kglobalshortcutsrc plasmashell "next activity"
expect "the window overview gets Meta+Tab" "$overview" kglobalshortcutsrc kwin "Tick-Tock Window Overview"
expect "MetaTabFreed marker set" true ticktockrc Session MetaTabFreed
expect "title bar middle click (active)" "Operations menu" kwinrc MouseBindings CommandActiveTitlebar2
expect "title bar middle click (inactive)" "Operations menu" kwinrc MouseBindings CommandInactiveTitlebar2
expect "TitleBarMiddleClickSet marker set" true ticktockrc Session TitleBarMiddleClickSet

# LW-01: the live Dell's dead entry is repaired on a later login.
"$TT_KWRITE" --file "$cfg/kglobalshortcutsrc" --group kwin --key "Tick-Tock Window Overview" "none,none,Tick-Tock: window overview"
tt_run
expect "a stored none,none is repaired to Meta+Tab" "$overview" kglobalshortcutsrc kwin "Tick-Tock Window Overview"

# The user's own choices stay.
"$TT_KWRITE" --file "$cfg/kglobalshortcutsrc" --group kwin --key "Tick-Tock Window Overview" "none,Meta+Tab,Tick-Tock: window overview"
tt_run
expect "an overview shortcut the user removed stays removed" "none,Meta+Tab,Tick-Tock: window overview" \
    kglobalshortcutsrc kwin "Tick-Tock Window Overview"
"$TT_KWRITE" --file "$cfg/kglobalshortcutsrc" --group kwin --key "Tick-Tock Window Overview" "Meta+O,Meta+Tab,Tick-Tock: window overview"
tt_run
expect "an overview shortcut the user changed stays" "Meta+O,Meta+Tab,Tick-Tock: window overview" \
    kglobalshortcutsrc kwin "Tick-Tock Window Overview"
fresh
"$TT_KWRITE" --file "$cfg/kwinrc" --group MouseBindings --key CommandActiveTitlebar2 "Lower"
tt_run
expect "a title bar middle click the user set stays" Lower kwinrc MouseBindings CommandActiveTitlebar2
expect "the other title bar binding is still set" "Operations menu" kwinrc MouseBindings CommandInactiveTitlebar2

# SH-05: a failed write leaves the marker unset, so the next login retries.
fresh; tt_run TT_KWRITE_FAIL=kglobalshortcutsrc
expect "MetaTabFreed stays unset when kglobalshortcutsrc cannot be written" "" ticktockrc Session MetaTabFreed
tt_check "the failure is logged" grep -q "could not free Meta+Tab" "$TT/log/logger"
tt_check "the session still starts" test "$RC" -eq 0 -a -f "$TT/started.env"
tt_run
expect "the next login frees Meta+Tab" true ticktockrc Session MetaTabFreed
expect "and binds the overview" "$overview" kglobalshortcutsrc kwin "Tick-Tock Window Overview"
fresh; tt_run TT_KWRITE_FAIL=kwinrc
expect "TitleBarMiddleClickSet stays unset when kwinrc cannot be written" "" ticktockrc Session TitleBarMiddleClickSet
tt_check "that failure is logged" grep -q "could not set the title bar middle click" "$TT/log/logger"

tt_done
