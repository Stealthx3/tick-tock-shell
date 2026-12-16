# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The home pie over a fullscreen program (rule 1.18: the shell is silent
# there). The fullscreen program is the controls' demo, muted.
. "$TT_HERE/scenarios/home.sh"
play() {
    TICKTOCK_SOUND_BACKEND=qt PULSE_SERVER=none QML_IMPORT_PATH="$TT_BIN" TICKTOCK_INPUT_MATRIX="$TT_MATRIX" \
        "$TT_BIN/tick-tock-controls-demo" >"$TT_OUT/fullscreen.log" 2>&1 &
    front=$!
    sleep 3
    fake key 1 sleep 800
    want over-fullscreen
    mark over-fullscreen; summon; sleep 1; fake key 1 sleep 900; unmark
    kill "$front"; wait "$front" 2>/dev/null
    sleep 1
    want without glass-breath=1 glass-breath-falling=1
    mark without; summon; sleep 1; fake key 1 sleep 900; unmark
}
