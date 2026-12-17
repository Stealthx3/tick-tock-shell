# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The Table's ambiance: its own player (AmbiancePlayer.qml) with Ember's loop,
# without the Table around it. ambiance.py reads the recording: the level, the
# loop's seam and what playing all day costs (over 30 s), and which way it
# played: the shell's sound stream, or Qt's media player.
app="$TT_HERE/scenarios/ambiance-app.sh"
ready() { sleep 2; true; }
play() {
    mark ambiance; sleep 3
    python3 -I "$TT_HERE/rest.py" "$pid" 30 >"$TT_OUT/rest-$n.json"
    unmark
}
