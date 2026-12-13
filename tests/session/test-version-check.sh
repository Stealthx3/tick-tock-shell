#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Unit tests for the session script's Plasma check, with stand-ins for
# kwin_wayland, plasmashell and startplasma-wayland on PATH.
# Usage: test-version-check.sh <built tick-tock-session> <supported-plasma.conf>
set -u
SESSION="$1"
CONF="$2"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pass=0
fail=0

# A PATH with only basic tools, so a real KWin or Plasma on this machine never
# answers in place of the stand-ins.
mkdir -p "$work/sysbin"
for t in sh awk grep sort sed cat env head mkdir mktemp rm chmod timeout; do
    p=$(command -v "$t") && ln -s "$p" "$work/sysbin/$t"
done
SYSPATH="$work/sysbin"

fake() { # fake <dir> <kwin version|-> <plasmashell version|->
    rm -rf "$1"; mkdir -p "$1"
    if [ "$2" != - ]; then printf '#!/bin/sh\necho "kwin %s"\n' "$2" >"$1/kwin_wayland"; chmod +x "$1/kwin_wayland"; fi
    if [ "$3" != - ]; then printf '#!/bin/sh\necho "plasmashell %s"\n' "$3" >"$1/plasmashell"; chmod +x "$1/plasmashell"; fi
    # tick-tock-windows' overview effect, so the session keeps its plain
    # XDG_CONFIG_DIRS (test-session-fallback.sh covers it missing).
    mkdir -p "$work/share/kwin/effects/ticktock-overview"
    : >"$work/share/kwin/effects/ticktock-overview/metadata.json"
    printf '#!/bin/sh\nenv >"%s/started.env"\n' "$work" >"$1/startplasma-wayland"
    chmod +x "$1/startplasma-wayland"
}

run_session() { # run_session <bin dir> [env...]; sets RC, OUT
    rm -f "$work/started.env"
    dir="$1"; shift
    OUT=$(env -i HOME="$work/homedir" PATH="$dir:$SYSPATH" XDG_CONFIG_DIRS=/etc/xdg XDG_DATA_DIRS="$work/share" \
        TICKTOCK_SUPPORTED_PLASMA="$CONF" TICKTOCK_NO_DIALOG=1 TICKTOCK_PROFILE=/dev/null TICKTOCK_XDG_DIR=/tt/xdg "$@" sh "$SESSION" 2>&1)
    RC=$?
}

ok()  { pass=$((pass + 1)); echo "ok   $1"; }
bad() { fail=$((fail + 1)); echo "FAIL $1"; echo "$OUT" | sed 's/^/     /'; }

expect_start() { # expect_start <name> <kwin> <plasmashell> [env...]
    name="$1"; fake "$work/bin" "$2" "$3"; shift 3
    run_session "$work/bin" "$@"
    if [ "$RC" -eq 0 ] && [ -f "$work/started.env" ] \
        && grep -qx 'PLASMA_DEFAULT_SHELL=org.ticktock.desktop' "$work/started.env" \
        && grep -q "^XDG_CONFIG_DIRS=$work/homedir/.config/tick-tock:/tt/xdg:/etc/xdg\$" "$work/started.env" \
        && [ -d "$work/homedir/.config/tick-tock" ]; then ok "$name"; else bad "$name"; fi
}

expect_refuse() { # expect_refuse <name> <kwin> <plasmashell> <text in message> [env...]
    name="$1"; fake "$work/bin" "$2" "$3"; text="$4"; shift 4
    run_session "$work/bin" "$@"
    if [ "$RC" -ne 0 ] && [ ! -f "$work/started.env" ] && echo "$OUT" | grep -qF "$text"; then ok "$name"; else bad "$name"; fi
}

expect_start  "current release 6.8 starts"        6.8.3  6.8.3
expect_start  "previous release 6.7 starts"       6.7.5  6.7.5
expect_start  "long-term release 6.6 starts"      6.6.7  6.6.7
expect_refuse "6.5 is refused"                    6.5.5  6.5.5  "this system has Plasma 6.5.5, and Tick-Tock supports Plasma 6.6, 6.7, 6.8"
expect_refuse "6.9 is refused"                    6.9.0  6.9.0  "Plasma 6.9.0"
expect_refuse "6.8.90 (6.9 in development) is refused" 6.8.90 6.8.90 "Plasma 6.8.90"
expect_refuse "Plasma 5 is refused"               5.27.11 5.27.11 "Plasma 5.27.11"
expect_refuse "mixed KWin and plasmashell refused" 6.8.1 6.7.5  "from different Plasma releases"
expect_refuse "missing kwin_wayland refused"      -      6.8.1  "kwin_wayland is not installed"
expect_refuse "missing plasmashell refused"       6.8.1  -      "plasmashell is not installed"
expect_refuse "unreadable version refused"        garbage 6.8.1 "cannot read the KWin version"
expect_refuse "missing range file refused"        6.8.1  6.8.1  "supported Plasma versions is missing" TICKTOCK_SUPPORTED_PLASMA="$work/none.conf"
expect_start  "developer override starts 6.9"     6.9.0  6.9.0  TICKTOCK_SKIP_PLASMA_CHECK=1

# The KWin version probe runs with no session bus, so it cannot start the
# desktop portal before the compositor exists (apps at login then got no color
# scheme).
fake "$work/bin" 6.8.3 6.8.3
printf '#!/bin/sh\necho "$DBUS_SESSION_BUS_ADDRESS" >"%s/kwin-bus"\necho "kwin 6.8.3"\n' "$work" >"$work/bin/kwin_wayland"
run_session "$work/bin" DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
if [ "$RC" -eq 0 ] && [ "$(cat "$work/kwin-bus" 2>/dev/null)" = "unix:path=/dev/null/no-bus" ]; then
    ok "the KWin version probe gets no session bus"
else
    bad "the KWin version probe gets no session bus (it saw '$(cat "$work/kwin-bus" 2>/dev/null)')"
fi

# plasmashell's version comes from Plasma's session file when there is one.
mkdir -p "$work/share/wayland-sessions"
printf '[Desktop Entry]\nName=Plasma\nX-KDE-PluginInfo-Version=6.7.2\n' >"$work/share/wayland-sessions/plasma.desktop"
expect_start  "session file 6.7.2 matches KWin 6.7.2" 6.7.2 garbage
expect_refuse "session file 6.7.2 against KWin 6.8.1" 6.8.1 6.8.1 "KWin 6.8.1 and plasmashell 6.7.2"
printf '[Desktop Entry]\nName=Plasma\nX-KDE-PluginInfo-Version=6.5.4\n' >"$work/share/wayland-sessions/plasma.desktop"
expect_refuse "session file 6.5.4 refused"   6.8.1 6.8.1 "KWin 6.8.1 and plasmashell 6.5.4"
rm -rf "$work/share"

# --check only reports and never starts the session.
fake "$work/bin" 6.8.3 6.8.3
OUT=$(env -i PATH="$work/bin:$SYSPATH" XDG_DATA_DIRS="$work/share" TICKTOCK_SUPPORTED_PLASMA="$CONF" sh "$SESSION" --check 2>&1); RC=$?
if [ "$RC" -eq 0 ] && [ ! -f "$work/started.env" ] && echo "$OUT" | grep -qF "is supported"; then ok "--check accepts 6.8"; else bad "--check accepts 6.8"; fi
fake "$work/bin" 6.3.6 6.3.6
OUT=$(env -i PATH="$work/bin:$SYSPATH" XDG_DATA_DIRS="$work/share" TICKTOCK_SUPPORTED_PLASMA="$CONF" sh "$SESSION" --check 2>&1); RC=$?
if [ "$RC" -eq 1 ] && echo "$OUT" | grep -qF "refused"; then ok "--check refuses 6.3"; else bad "--check refuses 6.3"; fi

echo "version check: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
