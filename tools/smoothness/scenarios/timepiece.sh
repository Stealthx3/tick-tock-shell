# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Timepiece (tick-tock-timepiece): at rest on the detailed face, the
# pointer over the clock and the band, a status pie from it, and its move to
# another edge and back. TT_FACE chooses the face (detailed).
app="$TT_BIN/tick-tock-timepiece"
mkdir -p "$XDG_CONFIG_HOME"
printf '[Timepiece]\nFace=%s\n' "${TT_FACE:-detailed}" >"$XDG_CONFIG_HOME/ticktockrc"
tp() { dbus-send --session --print-reply=literal --dest=org.ticktock.Timepiece /Timepiece "org.ticktock.Timepiece.$@" 2>/dev/null | sed 's/^ *variant *//; s/^ *//; s/ *$//'; }
ready() { [ -n "$(tp IconRect string:volume)" ]; }
placed() { sed -n 's/^Placement=//p' "$XDG_CONFIG_HOME/ticktockrc"; }
play() {
    # The clock's middle, bottom-center, 30 px above the edge.
    x=$(awk "BEGIN { print int(${TT_SIZE%x*} / $TT_SCALE / 2) }")
    y=$(awk "BEGIN { print int(${TT_SIZE#*x} / $TT_SCALE - 30) }")
    fake move 300 300 sleep 800
    mark tp-rest; sleep 6; unmark
    mark tp-hover; fake move "$x" "$((y - 160))" sleep 200 move "$x" "$y" sleep 900; unmark
    mark tp-hover-band; fake move "$((x + 120))" "$y" sleep 300 move "$((x + 160))" "$y" sleep 300 move "$((x + 200))" "$y" sleep 500; unmark
    fake move 300 300 sleep 600
    mark tp-pie; tp OpenFan string:status >/dev/null; sleep 1.2; unmark
    mark tp-pie-close; fake key 1 sleep 900; unmark
    fake key 1 sleep 400
    # It moves to the left edge and back: it slides and takes its new pose.
    mark tp-move; tp SetDefaultPlacement string:left-top >/dev/null; sleep 2; unmark
    expect "the clock has moved" "$(placed)" left-top
    mark tp-move-back; tp SetDefaultPlacement string:bottom-center >/dev/null; sleep 2; unmark
}
