#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# End-to-end check for milestone M0: in a headless nested KWin, plasmashell
# loads the Tick-Tock shell package, and the package is empty (no panels).
# Usage: test-nested-shell-package.sh <nested-session.sh> <staged share dir> <shell id>
set -u
NESTED="$1"
STAGE="$2"
SHELL_ID="$3"
# TICKTOCK_TEST_KEEP=<dir> keeps the logs and the nested home there.
if [ -n "${TICKTOCK_TEST_KEEP:-}" ]; then
    home="$TICKTOCK_TEST_KEEP"; rm -rf "$home"; mkdir -p "$home"
else
    home=$(mktemp -d)
    trap 'rm -rf "$home"' EXIT
fi
result="$home/result"

cat >"$home/probe.sh" <<PROBE
#!/bin/sh
# Runs inside the nested session as KWin's session command.
QT_FORCE_STDERR_LOGGING=1 plasmashell --no-respawn -p "$SHELL_ID" >"$home/plasmashell.log" 2>&1 &
pid=\$!
ready=no
for i in \$(seq 1 90); do
    if dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.NameHasOwner string:org.kde.plasmashell 2>/dev/null | grep -q 'boolean true'; then
        ready=yes; break
    fi
    kill -0 \$pid 2>/dev/null || break
    sleep 1
done
# Wait until plasmashell has created the desktops from the shell package.
answer=""
for i in \$(seq 1 60); do
    answer=\$(dbus-send --session --print-reply=literal --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
        string:'print("panels=" + panels().length + " desktops=" + desktops().length)' 2>&1 | tr -s ' \n' ' ')
    case "\$answer" in *desktops=[1-9]*) break ;; esac
    kill -0 \$pid 2>/dev/null || break
    sleep 1
done
# plasmashell saves the layout to plasma-<shell>-appletsrc shortly after.
rc=appletsrc=no
for i in \$(seq 1 20); do
    [ -f "\$XDG_CONFIG_HOME/plasma-$SHELL_ID-appletsrc" ] && { rc=appletsrc=yes; break; }
    sleep 1
done
echo "ready=\$ready \$answer \$rc" >"$result"
kill \$pid 2>/dev/null
wait \$pid 2>/dev/null
exit 0
PROBE

TICKTOCK_NESTED_HOME="$home/nested" timeout 150 sh "$NESTED" --virtual --size 1280x800 --data "$STAGE" -- sh "$home/probe.sh" >"$home/kwin.log" 2>&1

echo "result: $(cat "$result" 2>/dev/null || echo none)"
if grep -q 'ready=yes' "$result" 2>/dev/null \
    && grep -q 'panels=0 ' "$result" \
    && grep -Eq 'desktops=[1-9]' "$result" \
    && grep -q 'appletsrc=yes' "$result"; then
    echo "ok: $SHELL_ID loaded in a nested kwin_wayland --virtual, with no panels"
    exit 0
fi
echo "FAIL: the shell package did not load as expected"
echo "--- kwin_wayland (last lines)"; tail -n 20 "$home/kwin.log"
echo "--- plasmashell (last lines)"; tail -n 30 "$home/plasmashell.log" 2>/dev/null
exit 1
