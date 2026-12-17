# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The home pie and the A to Z reel (tick-tock-home): open, aim, a submenu,
# the reel's opening, its zoom, its spin, the way back, a pie's zoom, close.
app="$TT_BIN/tick-tock-home"
export TICKTOCK_HOME_DRY_RUN=1
ready() { grep -q "warmed up in\|no warm-up" "$log" 2>/dev/null; }
home() { dbus-send --session --print-reply=literal --dest=org.ticktock.Home /Home "$@" 2>/dev/null | sed 's/^ *variant *//; s/^ *//; s/ *$//'; }
prop() { home org.freedesktop.DBus.Properties.Get string:org.ticktock.Home "string:$1"; }
summon() { home org.ticktock.Home.SummonAt int32:1376 int32:576 >/dev/null; }
point() {
    for _ in $(seq 1 40); do
        p=$(home org.ticktock.Home.SlicePoint "string:$1")
        [ -n "$p" ] && { sleep 0.3; echo "$p"; return; }
        sleep 0.1
    done
}
close() {
    for _ in 1 2 3 4; do
        [ "$(prop IsOpen)" = "boolean false" ] && break
        fake key 1 sleep 500
    done
    sleep 0.4
}
# Ctrl and the wheel, eight notches 40 ms apart: zoom -15 in, zoom 15 out. KWin
# lets go of every key when the tool that pressed it ends, so each holds its own.
zoom() {
    by=$1
    set --
    for _ in 1 2 3 4 5 6 7 8; do set -- "$@" wheel "$by" sleep 40; done
    fake keydown 29 sleep 60 "$@" sleep 700 keyup 29 sleep 100
}
# click_on <animation> <slice> <seconds>: moves there, waits, clicks: one call,
# since the screen has no pointer between two, and a press that comes with a
# new one is lost. report.py counts from the click.
click_on() {
    p=$(point "$2")
    mark "$1"
    # shellcheck disable=SC2086
    fake move $p sleep 500 click left sleep "$3"
    unmark
}
play() {
    mark pie-open; summon; sleep 1; unmark
    expect "the home pie opens" "$(prop IsOpen)" "boolean true"
    if wanted pie-aim; then
        # Round the ring in a second and a half, a pointer report every 8 ms.
        path=$(awk 'BEGIN { for (i = 0; i <= 180; ++i) { a = i * 2 * 3.14159265 / 180; printf " move %.1f %.1f sleep 8", 1376 + 100 * sin(a), 576 - 100 * cos(a) } }')
        fake move 1376 476 sleep 300
        # shellcheck disable=SC2086
        { mark pie-aim; fake $path sleep 300; unmark; }
    fi
    click_on submenu-open Apps 900
    click_on reel-open "All apps" 1500
    expect "the reel opens" "$(prop Control)" reel
    if wanted reel-zoom; then
        mark reel-zoom-in; zoom -15; mark reel-zoom-out; zoom 15; unmark
    fi
    if wanted reel-spin; then
        mark reel-spin
        fake wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 900
        unmark
    fi
    if wanted reel-letter; then
        mark reel-letter; fake key 31 sleep 1200; unmark # S
    fi
    expect "the reel is still there" "$(prop Control)" reel
    mark reel-back; fake key 1 sleep 900; unmark
    expect "Back leaves the reel" "$(prop Control)" ""
    mark submenu-back; fake key 1 sleep 900; unmark
    expect "Back leaves the submenu" "$(prop IsOpen)" "boolean true"
    if wanted pie-zoom; then
        fake move 1376 476 sleep 300
        mark pie-zoom-in; zoom -15; mark pie-zoom-out; zoom 15; unmark
    fi
    if wanted search-open; then
        mark search-open; fake key 48 sleep 1000; unmark # B, typed into the pie
        mark search-close; fake key 1 sleep 900; unmark
    fi
    mark pie-close; fake key 1 sleep 700; unmark
    close
    expect "the pie closes" "$(prop IsOpen)" "boolean false"
}
