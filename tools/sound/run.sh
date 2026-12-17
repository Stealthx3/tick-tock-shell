#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# run.sh: plays a scenario on a real program in a headless KWin of its own,
# with a PipeWire of its own whose only output is a null sink, records that
# sink and reports on every sound (report.py; README.md). Nothing is heard and
# the session's own sound server is never touched.
#
# Usage: run.sh [options] <scenario> <build>/bin <harness build> <out dir>
#   --times N      play it N times, each with a fresh program (default 3)
#   --quantum N    force the graph to N frames a cycle (default: the graph's own, 1024)
#   --share        another app records the shell's own stream, as a screen share does
#   --call         another app records the microphone and plays (silence), as a call does
#   --switch       the default output changes every 700 ms
#   --restart      the sound server restarts once the program is there, before the first step
#   --busy N       N programs that use the whole processor
#   --only NAMES   only these steps, separated by commas
#   --plugin FILE  another build of ticktock_sound_pipewire.so, for a before and after
#   --themes DIR   tick-tock-themes' source (default: beside <build>, in src/)
# <out dir> must be new or empty: nothing is ever deleted.
#
# In a real session the threads that mix sound have real-time priority. A
# session started over ssh may not ask for it, and then any load makes dropouts
# that nobody at the machine would hear. Give this shell the right first:
#   sudo prlimit --pid $$ --rtprio=95:95 --nice=31:31
# Without it the report says so and doesn't count dropouts.
set -u
here=$(cd "$(dirname "$0")" && pwd)
times=3 quantum=0 share=0 call=0 switch=0 restart=0 busy=0 only="" themes="" plugin=""
while :; do
    case "${1:-}" in
        --times) times="$2"; shift 2 ;;
        --quantum) quantum="$2"; shift 2 ;;
        --share) share=1; shift ;;
        --call) call=1; shift ;;
        --switch) switch=1; shift ;;
        --restart) restart=1; shift ;;
        --busy) busy="$2"; shift 2 ;;
        --only) only="$2"; shift 2 ;;
        --themes) themes="$2"; shift 2 ;;
        --plugin) plugin=$(realpath "$2"); shift 2 ;;
        -*) echo "run.sh: unknown option $1" >&2; exit 2 ;;
        *) break ;;
    esac
done
[ $# -eq 4 ] && [ -f "$here/scenarios/$1.sh" ] || { sed -n '10,21p' "$0" >&2; exit 2; }
scenario="$here/scenarios/$1.sh"
bin=$(cd "$2" && pwd) || exit 2
tools=$(cd "$3" && pwd) || exit 2
mkdir -p "$4" && out=$(cd "$4" && pwd) || exit 2
[ -z "$(ls -A "$out")" ] || { echo "run.sh: $out is not empty" >&2; exit 2; }
[ -n "$plugin" ] || plugin="$bin/ticktock/ticktock_sound_pipewire.so"
[ -f "$plugin" ] || { echo "run.sh: no $plugin" >&2; exit 2; }
[ -n "$themes" ] || themes="$bin/../../src/tick-tock-themes"
themes=$(cd "$themes" && pwd) || exit 2
[ -x "$bin/ticktock-home-fake-input" ] || { echo "run.sh: no $bin/ticktock-home-fake-input: configure with -DBUILD_TESTING=ON" >&2; exit 2; }
w="$out/world"
mkdir -p "$w/config/pipewire/pipewire.conf.d" "$w/config/wireplumber/wireplumber.conf.d" "$w/data" "$w/cache" "$w/state"
# The socket's path has to be short, and the recordings may lie deep.
runtime=$(mktemp -d "${TMPDIR:-/tmp}/ttsound.XXXXXX")

# Two outputs and a microphone, none of them real, and no look at real devices.
cat >"$w/config/pipewire/pipewire.conf.d/ttsound.conf" <<CONF
context.objects = [
  { factory = adapter args = { factory.name = support.null-audio-sink node.name = tt-out media.class = Audio/Sink
    audio.position = [ FL FR ] audio.rate = 48000 node.driver = true priority.session = 2000 priority.driver = 2000 } }
  { factory = adapter args = { factory.name = support.null-audio-sink node.name = tt-out-2 media.class = Audio/Sink
    audio.position = [ FL FR ] audio.rate = 48000 node.driver = true priority.session = 1000 priority.driver = 1000 } }
  { factory = adapter args = { factory.name = support.null-audio-sink node.name = tt-mic media.class = Audio/Source/Virtual
    audio.position = [ MONO ] audio.rate = 48000 node.driver = true priority.session = 500 priority.driver = 500 } }
]
CONF
cat >"$w/config/wireplumber/wireplumber.conf.d/ttsound.conf" <<CONF
wireplumber.profiles = {
  main = { hardware.audio = disabled hardware.bluetooth = disabled hardware.video-capture = disabled }
}
CONF

session=""
hogs=""
stop() {
    # shellcheck disable=SC2086
    [ -z "$hogs" ] || kill $hogs 2>/dev/null
    [ -z "$session" ] || kill -TERM -- "-$session" 2>/dev/null
    rm -rf "$runtime"
}
trap stop EXIT
trap 'exit 130' INT TERM
for _ in $(seq 1 "$busy"); do
    sh -c 'while :; do :; done' &
    hogs="$hogs $!"
done
export TT_SCENARIO="$scenario" TT_BIN="$bin" TT_TOOLS="$tools" TT_HERE="$here" TT_OUT="$out" TT_TIMES="$times" TT_QUANTUM="$quantum" \
    TT_SHARE="$share" TT_CALL="$call" TT_SWITCH="$switch" TT_RESTART="$restart" TT_ONLY="$only" TT_PLUGIN="$plugin"
TT_MATRIX=$(realpath "$themes/../tick-tock-input/data/desktop-release1.json")
export TT_MATRIX
python3 -I -c 'import json, sys; json.dump(dict(a.split("=", 1) for a in sys.argv[2:]), open(sys.argv[1], "w"))' "$out/setup.json" \
    "scenario=$1" "times=$times" "quantum=$quantum" "share=$share" "call=$call" "switch=$switch" "restart=$restart" "busy=$busy"
HOME="$w" XDG_CONFIG_HOME="$w/config" XDG_DATA_HOME="$w/data" XDG_CACHE_HOME="$w/cache" XDG_STATE_HOME="$w/state" \
    XDG_RUNTIME_DIR="$runtime" LANG=C.UTF-8 LC_ALL=C.UTF-8 XDG_MENU_PREFIX=plasma- XDG_CURRENT_DESKTOP=KDE \
    KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 \
    env -u WAYLAND_DISPLAY -u DISPLAY -u PULSE_SERVER -u PIPEWIRE_REMOTE -u PIPEWIRE_RUNTIME_DIR setsid \
    timeout -k 5 $((60 + times * 180)) dbus-run-session -- \
    kwin_wayland --virtual --width 1920 --height 1080 --no-lockscreen --exit-with-session "$here/session.sh" >"$out/kwin.log" 2>&1 &
session=$!
wait "$session"
python3 -I "$here/report.py" "$out" "$themes"
