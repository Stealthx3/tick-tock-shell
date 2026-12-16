# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Hundreds of ticks in the A to Z reel, 45 to 125 ms apart: as far apart as a
# slowing reel's, where a stream that turns itself off too soon loses some.
. "$TT_HERE/scenarios/home.sh"
play() {
    summon; sleep 1
    expect "the home pie opens" "$(prop IsOpen)" "boolean true"
    # shellcheck disable=SC2046
    fake move $(point Apps) sleep 400 click left sleep 900
    # shellcheck disable=SC2046
    fake move $(point "All apps") sleep 400 click left sleep 1500
    expect "the reel opens" "$(prop Control)" reel
    for ms in 45 65 85 105 125; do
        want "ticks-$ms" ratchet-tick=60-300
        # There and back, so the reel never reaches its end.
        # shellcheck disable=SC2046
        { mark "ticks-$ms"; fake $(awk -v s="$ms" 'BEGIN { for (i = 0; i < 200; ++i) printf " wheel %d sleep %d", i % 100 < 50 ? 15 : -15, s }') sleep 700; unmark; }
    done
}
