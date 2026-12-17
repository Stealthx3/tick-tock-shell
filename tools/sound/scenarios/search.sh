# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The search (tick-tock-home): the first letter typed into the pie, more
# letters, the arrow keys over the results, choosing one (the select chime,
# maintainer 2026-12-17), and Esc.
. "$TT_HERE/scenarios/home.sh"
play() {
    summon; sleep 1
    want search-open
    mark search-open; fake key 48 sleep 1200; unmark # B
    expect "the search opens" "$(prop SearchActive)" "boolean true"
    want search-type
    mark search-type; fake key 30 sleep 150 key 46 sleep 900; unmark # a, c
    want search-arrows
    mark search-arrows; fake key 108 sleep 200 key 108 sleep 200 key 103 sleep 500; unmark
    want search-choose soft-chime=1
    mark search-choose; fake key 28 sleep 1900; unmark
    expect "a choice closes it" "$(prop IsOpen)" "boolean false"
    summon; sleep 1
    fake key 48 sleep 1200
    want search-esc
    mark search-esc; fake key 1 sleep 1200; unmark
    fake key 1 sleep 900
}
