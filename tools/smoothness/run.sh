#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# run.sh: plays a scenario on a real program, in a headless KWin of its own at
# 120 Hz on the GPU, with the input KWin would get from the devices, and
# reports how smooth each animation was (report.py; README.md).
#
# Usage: run.sh [options] <scenario> <build>/bin <ttframes.so> <out dir>
#   --times N     play it N times, each with a fresh program (default 3)
#   --size WxH    the screen's pixels (default 3440x1440)
#   --scale S     its scale (default 1.25)
#   --only NAMES  only these animations, separated by commas
#   --nodes       count what is rebuilt in each frame instead of timing it
#   --matrix F    tick-tock-input's desktop-release1.json
#                 (default: beside <build>, in src/tick-tock-input/data)
# <out dir> must be new or empty: nothing is ever deleted.
set -u
here=$(cd "$(dirname "$0")" && pwd)
times=3 size=3440x1440 scale=1.25 only="" nodes=0 matrix=""
while :; do
    case "${1:-}" in
        --times) times="$2"; shift 2 ;;
        --size) size="$2"; shift 2 ;;
        --scale) scale="$2"; shift 2 ;;
        --only) only="$2"; shift 2 ;;
        --nodes) nodes=1; shift ;;
        --matrix) matrix="$2"; shift 2 ;;
        -*) echo "run.sh: unknown option $1" >&2; exit 2 ;;
        *) break ;;
    esac
done
[ $# -eq 4 ] && [ -f "$here/scenarios/$1.sh" ] || { sed -n '9,21p' "$0" >&2; exit 2; }
scenario="$here/scenarios/$1.sh"
bin=$(cd "$2" && pwd) || exit 2
probe=$(realpath "$3")
mkdir -p "$4" && out=$(cd "$4" && pwd) || exit 2
[ -z "$(ls -A "$out")" ] || { echo "run.sh: $out is not empty" >&2; exit 2; }
mkdir -p "$out/world/config" "$out/world/data" "$out/world/cache" "$out/world/runtime"
chmod 700 "$out/world/runtime"
[ -n "$matrix" ] || matrix="$bin/../../src/tick-tock-input/data/desktop-release1.json"
python3 -I "$here/apps.py" "$out/world/data" 200

# KWin's Scale effect is on by default and animates every window and layer
# surface that opens or closes, on top of our own motion: off, in this KWin's
# own kwinrc only. session.sh checks that it is.
printf '[Plugins]\nscaleEnabled=false\n' >"$out/world/config/kwinrc"

# A laptop's governor drops the clock between two animations, and the same
# work then reads up to three times longer. Loops that run only when nothing
# else wants the processor hold it up (tick-tock-themes, 2026-12-15).
loops=""
for c in $(seq 0 $(($(nproc) - 1))); do
    taskset -c "$c" chrt -i 0 sh -c 'while :; do :; done' &
    loops="$loops $!"
done
session=""
stop() {
    # shellcheck disable=SC2086
    kill $loops 2>/dev/null
    [ -n "$session" ] && kill -TERM -- "-$session" 2>/dev/null
}
trap stop EXIT
trap 'exit 130' INT TERM

TT_MATRIX=$(realpath "$matrix")
export TT_SCENARIO="$scenario" TT_BIN="$bin" TT_PROBE="$probe" TT_OUT="$out" TT_TIMES="$times" \
    TT_SIZE="$size" TT_SCALE="$scale" TT_ONLY="$only" TT_NODES="$nodes" TT_MATRIX
HOME="$out/world" XDG_CONFIG_HOME="$out/world/config" XDG_DATA_HOME="$out/world/data" XDG_CACHE_HOME="$out/world/cache" \
    XDG_RUNTIME_DIR="$out/world/runtime" LANG=C.UTF-8 LC_ALL=C.UTF-8 XDG_MENU_PREFIX=plasma- XDG_CURRENT_DESKTOP=KDE \
    KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 \
    env -u WAYLAND_DISPLAY -u DISPLAY setsid timeout -k 5 $((120 + times * 120)) dbus-run-session -- \
    kwin_wayland --virtual --width "${size%x*}" --height "${size#*x}" --no-lockscreen --exit-with-session "$here/session.sh" \
    >"$out/kwin.log" 2>&1 &
session=$!
wait "$session"
python3 -I "$here/report.py" "$out"
