# shellcheck shell=sh disable=SC2034,SC2154
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The controls (tick-tock-controls' demo, with a menu of its own): a flip
# slice on and off, a dial step by step and fast, the destructive pull
# snapping at its notch and going back, and confirmed.
app="$TT_HERE/scenarios/controls-demo.sh"
export TT_MENU="$TT_HERE/scenarios/controls-menu.json"
ready() { grep -q "TT ready" "$log" 2>/dev/null; }
# at <degrees> <distance>: a point from the pie's centre, 0 at the top.
at() { awk -v cx="$cx" -v cy="$cy" -v a="$1" -v d="$2" 'BEGIN { t = a * 3.14159265 / 180; printf "%.1f %.1f", cx + d * sin(t), cy - d * cos(t) }'; }
# out <from> <to> <px a step>: along the pulled slice, 16 ms a step.
out() { awk -v cx="$cx" -v cy="$cy" -v from="$1" -v to="$2" -v step="$3" 'BEGIN { s = (to >= from) ? step : -step; for (d = from; (s > 0 ? d <= to : d >= to); d += s) printf " move %.1f %.1f sleep 16", cx, cy + d }'; }
play() {
    # shellcheck disable=SC2046
    {
        set -- $(grep "TT ready" "$log" | tail -n 1 | sed 's/^.*TT ready //')
        cx=${3%,*}; cy=${3#*,}; R=$(printf '%.0f' "$4"); half=$((R * 6 / 10))
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.5 2>/dev/null # room for the dial both ways
        fake move $(at 0 "$half") sleep 500
        want flip-on glass-tap-rising=1
        mark flip-on; fake move $(at 0 "$half") sleep 60 click left sleep 600; unmark
        want flip-off glass-tap-falling=1
        mark flip-off; fake move $(at 0 "$half") sleep 60 click left sleep 600; unmark
        fake move $(at 180 "$half") sleep 500
        want pull-notch glass-click=1
        mark pull-notch; fake move $(at 180 "$half") sleep 60 down left sleep 100 $(out "$half" $((R + 150)) 5) sleep 200 $(out $((R + 150)) $((R + 20)) 5) sleep 200 up left sleep 600; unmark
        want pull-done glass-click=1 soft-chime=1
        mark pull-done; fake move $(at 180 "$half") sleep 60 down left sleep 100 $(out "$half" $((R + 150)) 5) sleep 300 up left sleep 1900; unmark
        fake move $((${cx%.*} - 300)) "${cy%.*}" sleep 200 click right sleep 900
        set -- $(grep "TT summoned\|TT ready" "$log" | tail -n 1)
        cx=$((${cx%.*} - 300)); cy=${cy%.*}
        fake move $(at 90 "$half") sleep 500
        want dial-open glass-tick-high=1
        mark dial-open; fake move $(at 90 "$half") sleep 60 click left sleep 900; unmark
        expect "the dial opens" "$(grep -c "TT control dial" "$log")" 1
        want dial-step glass-tick-fine=6
        mark dial-step; fake move $(at 90 "$half") sleep 100 wheel 15 sleep 250 wheel 15 sleep 250 wheel 15 sleep 250 wheel -15 sleep 250 wheel -15 sleep 250 wheel -15 sleep 500; unmark
        want dial-fast glass-tick-fine=5-60
        mark dial-fast; fake move $(at 90 "$half") sleep 100 $(awk 'BEGIN { for (i = 0; i < 40; ++i) printf " wheel %d sleep 12", i < 20 ? -15 : 15 }') sleep 500; unmark
        want dial-back glass-tick-low=1
        mark dial-back; fake key 1 sleep 900; unmark
        if wanted rest; then sleep 1; rest 10; fi
    }
}
