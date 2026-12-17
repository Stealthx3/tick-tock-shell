# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The home pie and the A to Z reel (tick-tock-home): the first sound after
# login, aiming slowly and fast, a submenu, the reel at full speed, the way
# back, after a long silence, a choice, and the program at rest.
app="$TT_BIN/tick-tock-home"
export TICKTOCK_HOME_DRY_RUN=1
python3 -I "$TT_HERE/../smoothness/apps.py" "$XDG_DATA_HOME" 200
kbuildsycoca6 >/dev/null 2>&1
ready() { grep -q "warmed up in\|no warm-up" "$log" 2>/dev/null; }
home() { dbus-send --session --print-reply=literal --dest=org.ticktock.Home /Home "$@" 2>/dev/null | sed 's/^ *variant *//; s/^ *//; s/ *$//'; }
prop() { home org.freedesktop.DBus.Properties.Get string:org.ticktock.Home "string:$1"; }
summon() { home org.ticktock.Home.SummonAt int32:960 int32:540 >/dev/null; }
point() {
    for _ in $(seq 1 40); do
        p=$(home org.ticktock.Home.SlicePoint "string:$1")
        [ -n "$p" ] && { sleep 0.3; echo "$p"; return; }
        sleep 0.1
    done
}
# circle <turns> <seconds>: round the ring, a pointer report every 8 ms.
circle() { awk -v t="$1" -v s="$2" 'BEGIN { n = int(s * 125); for (i = 0; i <= n; ++i) { a = i * t / n * 2 * 3.14159265; printf " move %.1f %.1f sleep 8", 960 + 100 * sin(a), 540 - 100 * cos(a) } }'; }
# spin <notches> <ms>: the wheel, a notch every <ms>.
spin() { awk -v n="$1" -v s="$2" 'BEGIN { for (i = 0; i < n; ++i) printf " wheel 15 sleep %d", s }'; }
click_on() {
    p=$(point "$2")
    # shellcheck disable=SC2086
    fake move $p sleep 400
    mark "$1"
    # shellcheck disable=SC2086
    fake move $p sleep 60 click left sleep "$3"
    unmark
}
play() {
    # shellcheck disable=SC2046
    {
        want pie-open-first glass-breath=1
        mark pie-open-first; summon; sleep 1.2; unmark
        expect "the home pie opens" "$(prop IsOpen)" "boolean true"
        fake move 960 440 sleep 500
        if wanted sweep; then
            want aim-slow ratchet-tick=4-40
            mark aim-slow; fake $(circle 1 4) sleep 300; unmark
            want aim-fast ratchet-tick=4-120
            mark aim-fast; fake $(circle 4 2) sleep 300; unmark
            want aim-whip ratchet-tick=4-120
            mark aim-whip; fake $(circle 10 2) sleep 300; unmark
        fi
        want submenu-open glass-tick-high=1
        click_on submenu-open Apps 900
        want reel-open glass-tick-high=1 ratchet-tick=0-2
        click_on reel-open "All apps" 1500
        expect "the reel opens" "$(prop Control)" reel
        if wanted reel; then
            want reel-step ratchet-tick=6-8
            mark reel-step; fake $(spin 6 300) sleep 400; unmark
            want reel-fast ratchet-tick=10-200
            mark reel-fast; fake $(spin 40 25) sleep 1200; unmark
            want reel-full ratchet-tick=10-200
            mark reel-full; fake $(spin 120 8) sleep 1200; unmark
        fi
        want reel-back glass-tick-low=1
        mark reel-back; fake key 1 sleep 900; unmark
        expect "Back leaves the reel" "$(prop Control)" ""
        want submenu-back glass-tick-low=1
        mark submenu-back; fake key 1 sleep 900; unmark
        want pie-close glass-breath-falling=1
        mark pie-close; fake key 1 sleep 900; unmark
        expect "the pie closes" "$(prop IsOpen)" "boolean false"
        if wanted silence; then
            sleep 12 # the sound manager suspends an output after 5 s
            want pie-open-later glass-breath=1
            mark pie-open-later; summon; sleep 1.2; unmark
            want pie-close-later glass-breath-falling=1
            mark pie-close-later; fake key 1 sleep 900; unmark
        fi
        if wanted choose; then
            want pie-open-again glass-breath=1
            mark pie-open-again; summon; sleep 1; unmark
            p=$(point Apps); fake move $p sleep 400 click left sleep 900
            p=$(point "All apps"); fake move $p sleep 400 click left sleep 1500
            want choose soft-chime=1 ratchet-tick=0-1
            mark choose; fake key 28 sleep 1900; unmark
            expect "a choice closes the pie" "$(prop IsOpen)" "boolean false"
        fi
        if wanted rest; then sleep 1; rest 10; fi
    }
}
