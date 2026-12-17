# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Notifications (tick-tock-notifications): one arrives, five at once, one that
# asks for no sound, one folds into the recall button, and Do not disturb.
app="$TT_BIN/tick-tock-notifications"
note() { dbus-send --session --print-reply=literal --dest=org.freedesktop.Notifications /org/freedesktop/Notifications "org.freedesktop.Notifications.$@" 2>/dev/null; }
tt() { dbus-send --session --print-reply=literal --dest=org.ticktock.Notifications /Notifications "org.ticktock.Notifications.$@" >/dev/null 2>&1; }
ready() { [ -n "$(note GetServerInformation)" ]; }
# say <app> <title> <ms> [hints]
say() { note Notify "string:$1" uint32:0 string:mail-unread "string:$2" "string:Lunch on Friday?" array:string: "dict:string:variant:${4:-}" "int32:$3" >/dev/null; }
play() {
    fake move 300 300 sleep 300
    want arrive-first glass-chime-two-note=1
    mark arrive-first; say Post "New mail" 12000; sleep 2.4; unmark
    want arrive glass-chime-two-note=1
    mark arrive; say Chat "Alex" 12000; sleep 2.4; unmark
    want arrive-five glass-chime-two-note=1-2
    mark arrive-five; for i in 1 2 3 4 5; do say "App $i" "Number $i" 12000 & done; wait_for_them; sleep 2.6; unmark
    want arrive-silent
    mark arrive-silent; say Quiet "No sound" 12000 "suppress-sound,boolean:true"; sleep 1.5; unmark
    # They fold one by one as their time runs out.
    want fold glass-fold=1-9
    mark fold; sleep 14; unmark
    tt SetDoNotDisturb boolean:true; sleep 0.5
    want dnd
    mark dnd; say Chat "Held back" 3000; sleep 5; unmark
    tt SetDoNotDisturb boolean:false; sleep 1
    if wanted rest; then sleep 1; rest 10; fi
}
wait_for_them() { sleep 0.3; }
