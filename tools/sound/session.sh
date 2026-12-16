#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Inside run.sh's nested KWin: the sound server, then the scenario. A scenario
# sets `app` (the command) and defines `ready` (true once the program can be
# used) and `play` (the steps, each after `mark`).
export QT_QPA_PLATFORM=wayland
dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_RUNTIME_DIR XDG_CONFIG_HOME XDG_DATA_HOME \
    XDG_CACHE_HOME HOME XDG_CURRENT_DESKTOP 2>/dev/null
kscreen-doctor output.Virtual-0.addCustomMode.1920.1080.120000.full >/dev/null 2>&1
kscreen-doctor output.Virtual-0.mode.1920x1080@120 >/dev/null 2>&1
kbuildsycoca6 >/dev/null 2>&1

sound_up() {
    pipewire >>"$TT_OUT/pipewire.log" 2>&1 &
    server=$!
    for _ in $(seq 1 50); do pw-cli info 0 >/dev/null 2>&1 && break; sleep 0.1; done
    wireplumber >>"$TT_OUT/wireplumber.log" 2>&1 &
    manager=$!
    pipewire-pulse >>"$TT_OUT/pulse.log" 2>&1 &
    pulse=$!
    for _ in $(seq 1 50); do output tt-out && break; sleep 0.1; done
    [ "$TT_QUANTUM" = 0 ] || pw-metadata -n settings 0 clock.force-quantum "$TT_QUANTUM" >/dev/null
    sleep 1
}
sound_down() { kill "$pulse" "$manager" "$server"; wait "$pulse" "$manager" "$server" 2>/dev/null; }
# output <sink>: makes it the default one, as Plasma's volume control does.
output() { pw-metadata 0 default.configured.audio.sink "{ \"name\": \"$1\" }" 2>/dev/null | grep -q configured; }

record() {
    "$TT_TOOLS/ttsoundrecord" tt-out "$TT_OUT/sound-$n" 170 >"$TT_OUT/path-$n.txt" &
    recorder=$!
    other=""
    if [ "$TT_SWITCH" = 1 ]; then
        "$TT_TOOLS/ttsoundrecord" tt-out-2 "$TT_OUT/other-$n" 170 >"$TT_OUT/other-path-$n.txt" &
        other=$!
    fi
    for _ in $(seq 1 50); do grep -q path "$TT_OUT/path-$n.txt" && break; sleep 0.1; done
    expect "the recorder knows its own delay" "$(cut -d' ' -f1 "$TT_OUT/path-$n.txt")" path
}

fake() { "$TT_BIN/ticktock-home-fake-input" "$@"; }
wanted() { [ -z "$TT_ONLY" ] || case ",$TT_ONLY," in *",$1,"*) true ;; *) false ;; esac; }
now() { python3 -I -c 'import time; print(time.clock_gettime_ns(time.CLOCK_MONOTONIC) // 1000)'; }
# mark <name>: what follows is the step <name>. unmark: it is over.
mark() { printf '%s %s\n' "$1" "$(now)" >>"$TT_OUT/marks-$n.txt"; }
unmark() { mark -; }
# want <step> <sound>=<n> or <sound>=<least>-<most>...: what has to be heard in it. A
# step's own sounds; any other is reported as one nobody expected.
want() { echo "$@" >>"$TT_OUT/wants-$n.txt"; }
# expect <what> <is> <should be>: a scenario that lost its way measures something else.
expect() { [ "$2" = "$3" ] || echo "run $n: not so: $1 (\"$2\", not \"$3\")" >>"$TT_OUT/astray.txt"; }
# rest <seconds>: what the program does while nobody does anything.
rest() {
    mark rest
    python3 -I "$TT_HERE/rest.py" "$pid" "$1" >"$TT_OUT/rest-$n.json"
    unmark
}

. "$TT_SCENARIO"
sound_up
n=1
while [ "$n" -le "$TT_TIMES" ]; do
    # shellcheck disable=SC2034 # log: for the scenarios
    log="$TT_OUT/app-$n.log"
    helpers=""
    [ "$TT_RESTART" = 1 ] || record
    if [ "$TT_CALL" = 1 ]; then
        # A call: it records the microphone and plays a voice (silence here, so the recording stays readable).
        pw-record --target tt-mic --latency 256 /dev/null >/dev/null 2>&1 & helpers="$helpers $!"
        pw-cat --playback --latency 256 --rate 48000 --channels 1 --format s16 --raw /dev/zero >/dev/null 2>&1 & helpers="$helpers $!"
    fi
    env TICKTOCK_SOUND_PLUGIN="$TT_TOOLS/ttsoundprobe.so" TTSOUND_REAL="$TT_PLUGIN" TTSOUND_OUT="$TT_OUT/asked-$n.txt" \
        QML_IMPORT_PATH="$TT_BIN" TICKTOCK_INPUT_MATRIX="$TT_MATRIX" QT_FORCE_STDERR_LOGGING=1 "$app" >"$log" 2>&1 &
    pid=$!
    for _ in $(seq 1 150); do ready && break; sleep 0.1; done
    sleep 1.5
    if [ "$TT_RESTART" = 1 ]; then
        sound_down
        sleep 1
        sound_up
        record
    fi
    if [ "$TT_SHARE" = 1 ]; then
        # A screen share: it records the program's own stream, 1440 frames at a time.
        pw-record --target "Tick-Tock sounds" --latency 1440 "$TT_OUT/share-$n.wav" >/dev/null 2>&1 & helpers="$helpers $!"
        sleep 0.5
    fi
    if [ "$TT_SWITCH" = 1 ]; then
        while :; do sleep 0.7; output tt-out-2; sleep 0.7; output tt-out; done & helpers="$helpers $!"
    fi
    ps -eLo pid,cls,rtprio,comm | awk -v a="$pid" -v b="$server" -v c="$recorder" '$4 ~ /^data-loop/ && ($1 == a || $1 == b || $1 == c) { print $2, $3 }' >"$TT_OUT/priority-$n.txt"
    pw-top -b >"$TT_OUT/top-$n.txt" 2>/dev/null & helpers="$helpers $!"
    play
    sleep 0.5
    # shellcheck disable=SC2086
    kill $helpers 2>/dev/null
    # shellcheck disable=SC2086
    kill "$pid" "$recorder" $other
    # shellcheck disable=SC2086
    wait "$pid" "$recorder" $other 2>/dev/null
    n=$((n + 1))
done
sound_down
exit 0
