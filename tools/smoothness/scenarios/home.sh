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
# Ctrl and the wheel, eight notches in and eight out, 40 ms apart.
zoom() {
    set --
    for _ in 1 2 3 4 5 6 7 8; do set -- "$@" wheel -15 sleep 40; done
    fake keydown 29 sleep 60 "$@"
}
unzoom() {
    set --
    for _ in 1 2 3 4 5 6 7 8; do set -- "$@" wheel 15 sleep 40; done
    fake "$@" sleep 700 keyup 29 sleep 100
}
play() {
    mark pie-open; summon; sleep 1; unmark
    if wanted pie-aim; then
        # Round the ring in a second and a half, a pointer report every 8 ms.
        path=$(awk 'BEGIN { for (i = 0; i <= 180; ++i) { a = i * 2 * 3.14159265 / 180; printf " move %.1f %.1f sleep 8", 1376 + 100 * sin(a), 576 - 100 * cos(a) } }')
        fake move 1376 476 sleep 300
        # shellcheck disable=SC2086
        { mark pie-aim; fake $path sleep 300; unmark; }
    fi
    if wanted pie-zoom; then
        fake move 1376 476 sleep 300
        mark pie-zoom-in; zoom; sleep 0.7; mark pie-zoom-out; unzoom; unmark
    fi
    p=$(point Apps)
    # shellcheck disable=SC2086
    fake move $p sleep 400
    mark submenu-open; fake click left sleep 900; unmark
    p=$(point "All apps")
    # shellcheck disable=SC2086
    fake move $p sleep 500
    mark reel-open; fake click left sleep 1500; unmark
    echo "control $(prop Control)" >>"$TT_OUT/state.txt"
    if wanted reel-zoom; then
        mark reel-zoom-in; zoom; sleep 0.7; mark reel-zoom-out; unzoom; unmark
    fi
    if wanted reel-spin; then
        mark reel-spin
        fake wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 60 wheel 15 sleep 900
        unmark
    fi
    if wanted reel-letter; then
        mark reel-letter; fake key 31 sleep 1200; unmark # S
    fi
    mark reel-back; fake key 1 sleep 900; unmark
    mark submenu-back; fake key 1 sleep 900; unmark
    if wanted search-open; then
        mark search-open; fake key 48 sleep 1000; unmark # B, typed into the pie
        mark search-close; fake key 1 sleep 900; unmark
    fi
    mark pie-close; fake key 1 sleep 700; unmark
    close
}
