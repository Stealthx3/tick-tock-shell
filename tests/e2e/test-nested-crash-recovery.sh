#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Crash recovery and escape hatches (plan task 7.2), in a headless nested KWin:
#   1. plasmashell is ended with SIGTERM, as `pkill plasmashell` does;
#   2. it is started again as systemd would (the installed unit's ExecStart and
#      the environment's PLASMA_DEFAULT_SHELL, no -p), if the unit's Restart=
#      with Tick-Tock's drop-in says so, and comes back as the Tick-Tock shell;
#   3. the logout screen opens in that session.
# There is no systemd in the nested session: its restart rule is applied here.
# Alt+Tab and the real Ctrl+Alt+Del are a hand check (docs/status.md).
# Only the process started here is signalled, never one found by name.
# Usage: test-nested-crash-recovery.sh <nested-session.sh> <share dir> <shell id> <drop-in>
set -u
NESTED="$1"
STAGE="$2"
SHELL_ID="$3"
DROPIN="$4"
unit=""
for d in /usr/lib/systemd/user /lib/systemd/user /usr/local/lib/systemd/user; do
    [ -f "$d/plasma-plasmashell.service" ] && { unit="$d/plasma-plasmashell.service"; break; }
done
[ -n "$unit" ] || { echo "skip: plasma-plasmashell.service is not installed"; exit 77; }
exec_start=$(sed -n 's/^ExecStart=//p' "$unit" | head -n 1)
# The drop-in wins over the unit.
restart=$(cat "$unit" "$DROPIN" | sed -n 's/^Restart=//p' | tail -n 1)
greeter=""
for g in /usr/libexec/ksmserver-logout-greeter /usr/lib/ksmserver-logout-greeter \
    /usr/lib/*/libexec/ksmserver-logout-greeter; do
    [ -x "$g" ] && { greeter="$g"; break; }
done

home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
cat >"$home/probe.sh" <<PROBE
#!/bin/sh
export PLASMA_DEFAULT_SHELL="$SHELL_ID" QT_FORCE_STDERR_LOGGING=1
owned() {
    dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.NameHasOwner string:org.kde.plasmashell 2>/dev/null | grep -q 'boolean true'
}
start() {
    $exec_start >>"$home/plasmashell.log" 2>&1 &
    pid=\$!
    for i in \$(seq 1 90); do owned && break; kill -0 \$pid 2>/dev/null || break; sleep 1; done
    for i in \$(seq 1 60); do
        answer=\$(dbus-send --session --print-reply=literal --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \\
            string:'print("panels=" + panels().length + " desktops=" + desktops().length)' 2>&1 | tr -s ' \n' ' ')
        case "\$answer" in *desktops=[1-9]*) break ;; esac
        sleep 1
    done
}
start
echo "first: \$answer" >>"$home/result"
sleep 3
kill -TERM \$pid
wait \$pid
status=\$?
echo "exit=\$status" >>"$home/result"
for i in \$(seq 1 20); do owned || break; sleep 1; done
# systemd: "always" restarts any end; "on-failure" only a failed one.
if [ "$restart" = always ] || { [ "$restart" = on-failure ] && [ \$status -ne 0 ]; }; then
    start
    echo "again: \$answer" >>"$home/result"
fi
if [ -n "$greeter" ]; then
    "$greeter" --windowed >"$home/greeter.log" 2>&1 &
    g=\$!
    sleep 8
    kill -0 \$g 2>/dev/null && echo "logout=open" >>"$home/result"
    kill \$g 2>/dev/null
fi
[ -f "\$XDG_CONFIG_HOME/plasma-org.kde.plasma.desktop-appletsrc" ] && echo "desktop-shell-loaded" >>"$home/result"
kill \$pid 2>/dev/null
exit 0
PROBE

TICKTOCK_NESTED_HOME="$home/nested" timeout 210 sh "$NESTED" --virtual --size 1280x800 --data "$STAGE" -- sh "$home/probe.sh" >"$home/kwin.log" 2>&1

cat "$home/result" 2>/dev/null
echo "unit Restart with the drop-in: $restart"
if grep -q '^first:.*panels=0 ' "$home/result" && grep -q '^again:.*panels=0 desktops=[1-9]' "$home/result" \
    && ! grep -q desktop-shell-loaded "$home/result" \
    && { [ -z "$greeter" ] || grep -q 'logout=open' "$home/result"; }; then
    echo "ok: the Tick-Tock shell comes back after SIGTERM${greeter:+, and the logout screen opens}"
    exit 0
fi
echo "FAIL"
tail -n 15 "$home/plasmashell.log" "$home/greeter.log" 2>/dev/null
exit 1
