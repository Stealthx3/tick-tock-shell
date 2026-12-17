# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# What the shell's stream does to others while it stays on after a sound: a
# player that asks for long cycles (2048 frames) plays silence beside it, and
# the output is suspended in that second, and later unplugged in it.
. "$TT_HERE/scenarios/home.sh"
play() {
    pw-cat --playback --latency 2048 --rate 48000 --channels 2 --format f32 --raw /dev/zero >/dev/null 2>&1 &
    player=$!
    sleep 3
    want beside-a-player glass-breath=1 glass-breath-falling=1
    mark beside-a-player; summon; sleep 0.5; fake key 1 sleep 3000; unmark
    kill "$player"; wait "$player" 2>/dev/null
    sleep 1
    want suspended glass-breath=1
    mark suspended; summon; sleep 0.6; pw-cli send-command tt-out Suspend '{}' >"$TT_OUT/suspend-$n.txt" 2>&1; sleep 1; unmark
    want after-it glass-breath-falling=1
    mark after-it; fake key 1 sleep 1500; unmark
    # Unplugged: from here on the other output has the sounds, and is recorded by other-N.
    "$TT_TOOLS/ttsoundrecord" tt-out-2 "$TT_OUT/other-$n" 60 >"$TT_OUT/other-path-$n.txt" &
    other=$!
    sleep 1.5
    want unplugged glass-breath=1
    mark unplugged; summon; sleep 0.6; pw-cli destroy tt-out >/dev/null 2>&1; sleep 1; unmark
    want after-unplugging glass-breath-falling=1
    mark after-unplugging; fake key 1 sleep 1500; unmark
    if wanted rest; then sleep 1; rest 5; fi
}
