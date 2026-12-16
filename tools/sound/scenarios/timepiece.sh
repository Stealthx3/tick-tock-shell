# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Timepiece (tick-tock-timepiece): the wheel over its volume icon, a pie
# from it, its move to another place, folding into its bead behind a
# fullscreen program and coming back, and at rest.
app="$TT_BIN/tick-tock-timepiece"
tp() { dbus-send --session --print-reply=literal --dest=org.ticktock.Timepiece /Timepiece "org.ticktock.Timepiece.$@" 2>/dev/null | sed 's/^ *variant *//; s/^ *//; s/ *$//'; }
ready() { [ -n "$(tp IconRect string:volume)" ]; }
play() {
    fake move 300 300 sleep 800
    over=$(tp IconRect string:volume | tr ',' ' ' | awk '{ print $1 + $3 / 2, $2 + $4 / 2 }')
    # shellcheck disable=SC2086
    fake move $over sleep 900
    # A wheel event that comes with a new device is lost: each call moves first.
    # shellcheck disable=SC2086
    want volume-wheel glass-tick-fine=5
    mark volume-wheel; fake move $over sleep 100 wheel 15 sleep 300 wheel 15 sleep 300 wheel 15 sleep 300 wheel -15 sleep 300 wheel -15 sleep 600; unmark
    want volume-wheel-fast glass-tick-fine=12
    # shellcheck disable=SC2046,SC2086
    mark volume-wheel-fast; fake move $over sleep 100 $(awk 'BEGIN { for (i = 0; i < 12; ++i) printf " wheel %d sleep 50", i < 6 ? 15 : -15 }') sleep 600; unmark
    fake move 300 300 sleep 600
    want fan-open glass-breath=1
    mark fan-open; tp OpenFan string:status >/dev/null; sleep 1.2; unmark
    want fan-close glass-breath-falling=1
    mark fan-close; fake key 1 sleep 900; unmark
    fake key 1 sleep 400
    want move
    mark move; tp SetDefaultPlacement string:left-top >/dev/null; sleep 2; unmark
    want move-back
    mark move-back; tp SetDefaultPlacement string:bottom-center >/dev/null; sleep 2; unmark
    if wanted rest; then sleep 1; rest 10; fi
}
