#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The session's login steps that the version check's stand-ins never reached
# (audit SH-07): the current activity and Ember (the Meta+Tab, title bar,
# drop-in and cleanup steps have their own test-session-*.sh files).
# Usage: test-session-firstlogin.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

cfg="$TT/user/.config"
fresh() { rm -rf "$cfg"; mkdir -p "$cfg"; rm -f "$TT/log/"*; }
w() { "$TT_KWRITE" --file "$cfg/$1" --group "$2" --key "$3" "$4"; }
expect() { # expect <name> <value> <file> <group...> <key>
    name="$1"; want="$2"; shift 2
    got=$(tt_read "$@")
    if [ "$got" = "$want" ]; then tt_ok "$name"; else OUT="got: '$got', wanted '$want'"; tt_bad "$name"; fi
}

# The current activity: the first one in [activities] when none was saved.
a1=11111111-2222-3333-4444-555555555555
a2=aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee
fresh
printf '[activities]\n%s=Default\n%s=Work\n\n[activities-icons]\n%s=icon\n' "$a1" "$a2" "$a2" >"$cfg/kactivitymanagerdrc"
tt_run
expect "no saved current activity: the first known one" "$a1" kactivitymanagerdrc main currentActivity
"$TT_KWRITE" --file "$cfg/kactivitymanagerdrc" --group main --key currentActivity "$a2"
tt_run
expect "a saved current activity stays" "$a2" kactivitymanagerdrc main currentActivity
fresh; tt_run
expect "no activities yet: nothing written (kactivitymanagerd makes Default)" "" kactivitymanagerdrc main currentActivity

# Ember's sounds, once; never a global theme or color scheme at login
# (maintainer, 2026-12-13: dark mode only when settings or the chosen theme ask).
fresh; tt_run
tt_check "no global theme is applied at login" test ! -s "$TT/log/lookandfeel"
expect "Ember: sound theme" org.ticktock.ember kdeglobals Sounds Theme
expect "Ember: marker" true ticktockrc Session EmberThemeApplied
w kdeglobals Sounds Theme ocean
tt_run
expect "Ember: the sound theme is set only once" ocean kdeglobals Sounds Theme
fresh; w kdeglobals KDE LookAndFeelPackage org.kde.breezedark.desktop; tt_run
expect "the user's global theme stays" org.kde.breezedark.desktop kdeglobals KDE LookAndFeelPackage
tt_check "still no global theme applied" test ! -s "$TT/log/lookandfeel"
fresh; rm "$TT/bin/plasma-apply-lookandfeel"; tt_run
tt_check "without plasma-apply-lookandfeel the session still starts" test "$RC" -eq 0 -a -f "$TT/started.env"

tt_done
