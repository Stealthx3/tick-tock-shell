#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# End-to-end check of the lock screen: kscreenlocker's own greeter, with
# --testing (it locks nothing), loads the staged shell package in a headless
# nested KWin. With Ember it must be Ember's, with no error in any of its files;
# also with every part broken that it can do without;
# with a broken file it needs, and with Breeze, it must be one of Plasma's,
# not the greeter's last resort. What the lock screen does is tested in
# lock_screen_test.cpp; unlocking for real needs a password, by hand
# (docs/lock-screen.md).
# Usage: test-nested-lock-screen.sh <nested-session.sh> <staged share dir> <QML dir> <shell id>
set -u
NESTED="$1"
STAGE="$2"
QML="$3"
SHELL_ID="$4"
greeter=""
for path in /usr/lib/*/libexec/kscreenlocker_greet /usr/lib/kscreenlocker_greet /usr/libexec/kscreenlocker_greet; do
    [ -x "$path" ] && greeter="$path"
done
[ -n "$greeter" ] || { echo "SKIP: kscreenlocker_greet is not installed"; exit 77; }
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT

cat >"$home/probe.sh" <<PROBE
#!/bin/sh
export QML_IMPORT_PATH="\$(cat "$home/modules")" QT_FORCE_STDERR_LOGGING=1
"$greeter" --testing --shell "$SHELL_ID" >"$home/greeter.log" 2>&1 &
pid=\$!
for i in \$(seq 1 60); do
    grep -q '^Locked at' "$home/greeter.log" && break
    kill -0 \$pid 2>/dev/null || break
    sleep 0.5
done
sleep 2 # a frame, and what comes after it
kill -0 \$pid 2>/dev/null && echo alive >>"$home/result"
kill \$pid 2>/dev/null
wait \$pid 2>/dev/null
exit 0
PROBE

echo "$QML" >"$home/modules"
# run <share dir> <global theme>: leaves greeter.log
run() {
    rm -rf "$home/nested" "$home/result" "$home/greeter.log"
    mkdir -p "$home/nested/config"
    printf '[KDE]\nLookAndFeelPackage=%s\n' "$2" >"$home/nested/config/kdeglobals"
    TICKTOCK_NESTED_HOME="$home/nested" timeout 60 sh "$NESTED" --virtual --size 1280x800 --data "$1" -- sh "$home/probe.sh" >"$home/kwin.log" 2>&1
    grep -q alive "$home/result" 2>/dev/null || fail "the greeter did not stay"
}
fail() {
    echo "FAIL: $1"
    echo "--- greeter"; cat "$home/greeter.log" 2>/dev/null
    echo "--- kwin_wayland (last lines)"; tail -n 20 "$home/kwin.log"
    exit 1
}

run "$STAGE" org.ticktock.ember.desktop
# (Plasma's audio module is not on every computer.)
grep -v '"org.kde.plasma.private.volume" is not installed' "$home/greeter.log" | grep -q 'lockscreen/ember/\|did not load' && fail "Ember's lock screen has an error"
echo "ok: Ember's lock screen"

run "$STAGE" org.kde.breeze.desktop
grep -q 'did not load: file:///usr/share' "$home/greeter.log" && fail "Plasma's lock screen did not load"
echo "ok: Plasma's lock screen with another global theme"

# The lock pie is loaded when the picture is pressed, and nothing else of
# Ember's needs tick-tock-input.
mkdir -p "$home/qml/org/ticktock"
for module in "$QML"/org/ticktock/*; do
    [ "${module##*/}" = input ] || ln -s "$module" "$home/qml/org/ticktock/"
done
echo "$home/qml" >"$home/modules"
run "$STAGE" org.ticktock.ember.desktop
grep -v '"org.kde.plasma.private.volume" is not installed' "$home/greeter.log" | grep -q 'lockscreen/ember/\|did not load' && fail "Ember's lock screen needs tick-tock-input"
echo "$QML" >"$home/modules"
echo "ok: Ember's lock screen without tick-tock-input"

mkdir "$home/share"
cp -R "$STAGE/plasma" "$home/share/"
ember="$home/share/plasma/shells/$SHELL_ID/contents/lockscreen/ember"
for part in "$ember"/Ember*.qml; do
    case "$part" in */EmberLockScreenUi.qml) ;; *) echo nonsense >"$part" ;; esac
done
run "$home/share" org.ticktock.ember.desktop
grep -q 'did not load' "$home/greeter.log" && fail "Ember's lock screen needs a part that it should do without"
grep -q 'EmberCount.qml' "$home/greeter.log" || fail "the broken parts were not even tried"
echo "ok: Ember's lock screen with all its extra parts broken"

echo nonsense >>"$ember/LoginField.qml"
run "$home/share" org.ticktock.ember.desktop
grep -q 'did not load: ember/EmberLockScreenUi.qml' "$home/greeter.log" || fail "a broken file went unnoticed"
grep -q 'did not load: file:///usr/share' "$home/greeter.log" && fail "nor did Plasma's load"
echo "ok: Plasma's lock screen where a file of Ember's is broken"
