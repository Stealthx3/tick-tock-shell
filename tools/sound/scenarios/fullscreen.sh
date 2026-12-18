# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The home pie over a fullscreen program (rule 1.18: the shell is silent
# there, maintainer 2026-12-17), with the Timepiece running, which tells
# every program's sound gate. The fullscreen program is a plain test window.
. "$TT_HERE/scenarios/home.sh"
tp() { dbus-send --session --print-reply=literal --dest=org.ticktock.Timepiece /Timepiece org.freedesktop.DBus.Properties.Get string:org.ticktock.Timepiece "string:$1" 2>/dev/null | sed 's/^ *variant *//; s/^ *//; s/ *$//'; }
presence() { # wanted, or "not:" and the one it must leave
    for _ in $(seq 1 60); do
        case "$1" in not:*) [ "$(tp Presence)" != "${1#not:}" ] && return ;; *) [ "$(tp Presence)" = "$1" ] && return ;; esac
        sleep 0.1
    done
}
play() {
    # The Timepiece knows when a fullscreen app is on top (rule 4.20); every
    # program's sound gate follows it (tick-tock-themes, round 32).
    QML_IMPORT_PATH="$TT_BIN" TICKTOCK_INPUT_MATRIX="$TT_MATRIX" "$TT_BIN/tick-tock-timepiece" >"$TT_OUT/timepiece.log" 2>&1 &
    timepiece=$!
    presence placed
    "$TT_BIN/notifications-test-window" Fullscreen --fullscreen >"$TT_OUT/fullscreen.log" 2>&1 &
    front=$!
    presence behind
    expect "the Timepiece is behind the fullscreen window" "$(tp Presence)" behind
    sleep 0.5
    want over-fullscreen
    mark over-fullscreen; summon; sleep 1
    expect "the pie opens over it" "$(prop IsOpen)" "boolean true"
    # The fullscreen window has the keyboard: a second summon closes the pie.
    summon; sleep 0.9; unmark
    expect "the pie closes" "$(prop IsOpen)" "boolean false"
    kill "$front"; wait "$front" 2>/dev/null
    presence not:behind
    sleep 1
    want without glass-breath=1 glass-breath-falling=1
    mark without; summon; sleep 1; fake key 1 sleep 900; unmark
    kill "$timepiece"; wait "$timepiece" 2>/dev/null
}
