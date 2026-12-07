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

# Ember, once: the global theme on the offscreen platform, then the sound theme
# and the marker; a failure leaves both for the next login.
fresh; tt_run
tt_check "Ember: plasma-apply-lookandfeel --apply org.ticktock.ember.desktop" \
    grep -qx -- "--apply org.ticktock.ember.desktop" "$TT/log/lookandfeel"
expect "Ember: sound theme" org.ticktock.ember kdeglobals Sounds Theme
expect "Ember: marker" true ticktockrc Session EmberThemeApplied
tt_run
tt_check "Ember: applied only once" test "$(wc -l <"$TT/log/lookandfeel")" -eq 1
fresh; tt_run TT_LNF_STATUS=1
expect "Ember failed: no marker" "" ticktockrc Session EmberThemeApplied
expect "Ember failed: no sound theme" "" kdeglobals Sounds Theme
tt_check "Ember failed: logged, retried next login" grep -q "will try again next login" "$TT/log/logger"
tt_run
expect "Ember: the next login applies it" true ticktockrc Session EmberThemeApplied
fresh; rm "$TT/bin/plasma-apply-lookandfeel"; tt_run
tt_check "without plasma-apply-lookandfeel the session still starts" test "$RC" -eq 0 -a -f "$TT/started.env"
expect "without plasma-apply-lookandfeel: no marker" "" ticktockrc Session EmberThemeApplied

tt_done
