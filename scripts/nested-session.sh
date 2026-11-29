#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Run the Tick-Tock shell in a nested kwin_wayland, so nothing touches the
# running desktop (plan section 7; case study pp. 73 and 74): in a window on the
# current desktop, or headless with --virtual (CI and the lab).
#
# The nested session has its own D-Bus session bus and its own config, data,
# cache and state folders under $TICKTOCK_NESTED_HOME (default
# ~/.cache/tick-tock-nested), so plasmashell's settings never mix with yours.
#
# Usage: scripts/nested-session.sh [options] [-- command [args...]]
#   --virtual          headless: KWin's virtual backend, no window. In the lab,
#                      when TICKTOCK_LAB_DISPLAY names the lab display's
#                      socket, a window on it instead, so it can be watched
#   --size WxH         size of the nested screen (default 1600x900)
#   --shell ID         shell package to load (default org.ticktock.desktop)
#   --data DIR         put DIR first in XDG_DATA_DIRS; use <build>/share, where
#                      the build stages the shell package, to skip installing
#   --fresh            delete the nested home first
#   command            what KWin runs as its session; default:
#                      plasmashell --no-respawn -p <shell>
# Examples:
#   scripts/nested-session.sh --data build/share
#   scripts/nested-session.sh --virtual --data build/share -- sh my-probe.sh
set -eu

size=1600x900
shell=org.ticktock.desktop
virtual=0
data=""
fresh=0
while [ $# -gt 0 ]; do
    case "$1" in
        --virtual) virtual=1 ;;
        --size) size="$2"; shift ;;
        --shell) shell="$2"; shift ;;
        --data) data="$2"; shift ;;
        --fresh) fresh=1 ;;
        --) shift; break ;;
        -h|--help) sed -n '4,26p' "$0"; exit 0 ;;
        *) echo "nested-session: unknown option $1 (see --help)" >&2; exit 2 ;;
    esac
    shift
done
[ $# -gt 0 ] || set -- plasmashell --no-respawn -p "$shell"

for tool in kwin_wayland dbus-run-session; do
    command -v "$tool" >/dev/null 2>&1 || { echo "nested-session: $tool is not installed" >&2; exit 1; }
done
width=${size%x*}
height=${size#*x}

home="${TICKTOCK_NESTED_HOME:-${XDG_CACHE_HOME:-$HOME/.cache}/tick-tock-nested}"
[ "$fresh" = 1 ] && rm -rf "$home"
mkdir -p "$home/config" "$home/data" "$home/cache" "$home/state"
export XDG_CONFIG_HOME="$home/config"
export XDG_DATA_HOME="$home/data"
export XDG_CACHE_HOME="$home/cache"
export XDG_STATE_HOME="$home/state"
if [ -n "$data" ]; then
    data=$(cd "$data" && pwd)
    export XDG_DATA_DIRS="$data:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
fi
if [ -z "${XDG_RUNTIME_DIR:-}" ] || [ ! -w "${XDG_RUNTIME_DIR:-/nonexistent}" ]; then
    export XDG_RUNTIME_DIR="$home/runtime"
    mkdir -p "$XDG_RUNTIME_DIR"
    chmod 700 "$XDG_RUNTIME_DIR"
fi

# KWin takes the session command as one string; hand it a script that runs the
# command exactly as given, as a Wayland client of the nested KWin.
session="$home/session.sh"
{
    echo '#!/bin/sh'
    echo 'export QT_QPA_PLATFORM=wayland'
    # Services D-Bus starts on demand (kactivitymanagerd, portals) need the
    # nested display too, as startplasma provides in a real session.
    echo 'command -v dbus-update-activation-environment >/dev/null 2>&1 &&'
    echo '    dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_RUNTIME_DIR XDG_CONFIG_HOME XDG_DATA_HOME XDG_DATA_DIRS XDG_CACHE_HOME XDG_STATE_HOME LIBGL_ALWAYS_SOFTWARE 2>/dev/null'
    printf 'exec'
    for arg in "$@"; do
        printf " '%s'" "$(printf '%s' "$arg" | sed "s/'/'\\\\''/g")"
    done
    echo
} >"$session"
chmod 700 "$session"

set -- --width "$width" --height "$height" --no-lockscreen --exit-with-session "$session"
if [ "$virtual" = 1 ] && [ -n "${TICKTOCK_LAB_DISPLAY:-}" ] && [ -S "$TICKTOCK_LAB_DISPLAY" ]; then
    # Watchable in the lab: a window on the lab display (KWin's Wayland backend).
    export WAYLAND_DISPLAY="$TICKTOCK_LAB_DISPLAY"
    export LIBGL_ALWAYS_SOFTWARE=1
    unset DISPLAY
elif [ "$virtual" = 1 ]; then
    set -- --virtual "$@"
    # No GPU in CI or the lab: render in software.
    export LIBGL_ALWAYS_SOFTWARE=1
    unset WAYLAND_DISPLAY DISPLAY
fi
echo "nested-session: kwin_wayland $* (home $home)" >&2
exec dbus-run-session -- kwin_wayland "$@"
