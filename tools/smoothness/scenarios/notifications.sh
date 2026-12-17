# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Notifications (tick-tock-notifications): one arrives, a second, their arcs
# run down, one grows under the pointer and is taken back.
app="$TT_BIN/tick-tock-notifications"
note() { dbus-send --session --print-reply=literal --dest=org.freedesktop.Notifications /org/freedesktop/Notifications "org.freedesktop.Notifications.$@" 2>/dev/null; }
ready() { [ -n "$(note GetServerInformation)" ]; }
# say <app> <title> <words>: for 12 seconds; its number.
say() { note Notify "string:$1" uint32:0 string:mail-unread "string:$2" "string:$3" array:string: dict:string:variant: int32:12000 | awk '{ print $2 }'; }
play() {
    fake move 300 300 sleep 300
    mark nt-arrive; id=$(say Post "New mail" "Lunch on Friday? There is a table by the window, and the weather should be fine by then."); sleep 1.2; unmark
    expect "a notification is there" "$([ -n "$id" ] && echo yes)" yes
    mark nt-second; say Chat "Alex" "Are you there?" >/dev/null; sleep 1.2; unmark
    mark nt-arc; sleep 4; unmark
    mark nt-withdraw; note CloseNotification "uint32:$id" >/dev/null; sleep 1.2; unmark
}
