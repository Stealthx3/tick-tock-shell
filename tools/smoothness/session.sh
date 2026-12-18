#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Inside run.sh's nested KWin: the screen at 120 Hz and its scale, then the
# scenario. A scenario sets `app` (the command) and defines `ready` (true once
# the program can be used) and `play` (the animations, each after `mark`).
export QT_QPA_PLATFORM=wayland
dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_RUNTIME_DIR XDG_CONFIG_HOME XDG_DATA_HOME \
    XDG_CACHE_HOME HOME XDG_CURRENT_DESKTOP 2>/dev/null
w=${TT_SIZE%x*} h=${TT_SIZE#*x}
# KWin's virtual output runs at 60 Hz; from KWin 6.7 it takes a mode of one's own.
kscreen-doctor "output.Virtual-0.addCustomMode.$w.$h.120000.full" >/dev/null 2>&1
kscreen-doctor "output.Virtual-0.mode.${w}x$h@120" >/dev/null 2>&1
kscreen-doctor "output.Virtual-0.scale.$TT_SCALE" >/dev/null 2>&1
sleep 1
kscreen-doctor -o 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | grep -E "Modes:|Scale:|Geometry:" >"$TT_OUT/screen.txt"
kbuildsycoca6 >/dev/null 2>&1
# The effects that run beside our own motion; Scale must not be one (run.sh).
effects() { dbus-send --session --print-reply=literal --dest=org.kde.KWin /Effects "$@" 2>&1; }
effects org.freedesktop.DBus.Properties.Get string:org.kde.kwin.Effects string:loadedEffects >"$TT_OUT/effects.txt"
scale=$(effects org.kde.kwin.Effects.isEffectLoaded string:scale | tr -s ' ')
[ "$scale" = " boolean false" ] || echo "KWin's Scale effect is not known to be off:$scale" >>"$TT_OUT/astray.txt"

fake() { "$TT_BIN/ticktock-home-fake-input" "$@"; }
wanted() { [ -z "$TT_ONLY" ] || case ",$TT_ONLY," in *",$1,"*) true ;; *) false ;; esac; }
# mark <name>: what follows is the animation <name>.
mark() { python3 -I -c 'import sys, time; print(sys.argv[1], time.clock_gettime_ns(time.CLOCK_MONOTONIC) // 1000)' "$1" >>"$marks"; }
# unmark: the animation is over; what follows is not measured.
unmark() { mark -; }

# expect <what> <is> <should be>: a scenario that lost its way measures something
# else; report.py then refuses to give numbers.
expect() { [ "$2" = "$3" ] || echo "run $n: not so: $1 (\"$2\", not \"$3\")" >>"$TT_OUT/astray.txt"; }

. "$TT_SCENARIO"
n=1
while [ "$n" -le "$TT_TIMES" ]; do
    marks="$TT_OUT/marks-$n.txt"
    log="$TT_OUT/app-$n.log"
    TTFRAMES_OUT="$TT_OUT/frames-$n.txt" TTFRAMES_NODES="$TT_NODES" LD_PRELOAD="$TT_PROBE" QML_IMPORT_PATH="$TT_BIN" \
        TICKTOCK_INPUT_MATRIX="$TT_MATRIX" QT_FORCE_STDERR_LOGGING=1 QSG_INFO=1 "$app" >"$log" 2>&1 &
    pid=$!
    for _ in $(seq 1 150); do ready && break; sleep 0.1; done
    sleep 1.5
    play
    sleep 0.6 # the probe writes out once nothing moves
    kill "$pid"
    wait "$pid" 2>/dev/null
    n=$((n + 1))
done
exit 0
