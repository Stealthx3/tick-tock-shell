#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Config lint for the session's kwinrc (audit SH-09): every group and key it
# sets must be one KWin reads, by the installed kwin.kcfg. [Plugins] holds
# <plugin id>Enabled keys, which no kcfg lists. Then the edge-tiling defaults
# must read back from [Windows] through the session's XDG_CONFIG_DIRS, and the
# on-screen keyboard's input method from [Wayland], unless the user chose one.
# Usage: test-session-kwinrc.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

kcfg=""
for dir in $(echo "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr : ' ') /usr/share; do
    [ -r "$dir/config.kcfg/kwin.kcfg" ] && { kcfg="$dir/config.kcfg/kwin.kcfg"; break; }
done
if [ -z "$kcfg" ]; then
    echo "kwin.kcfg not installed: skipped"
    exit 77
fi

# "group<TAB>key" for every entry KWin declares.
awk '
    match($0, /<group name="[^"]*"/) { g = substr($0, RSTART + 13, RLENGTH - 14) }
    /<entry / {
        k = ""
        if (match($0, / key="[^"]*"/)) k = substr($0, RSTART + 6, RLENGTH - 7)
        else if (match($0, / name="[^"]*"/)) k = substr($0, RSTART + 7, RLENGTH - 8)
        if (k != "") print g "\t" k
    }' "$kcfg" >"$TT/known"

# "group<TAB>key" for every key the session sets ([$i] and other flags dropped).
awk '
    /^[[:space:]]*(#|$)/ { next }
    /^\[/ { g = $0; sub(/^\[/, "", g); sub(/\].*$/, "", g); next }
    { k = $0; sub(/=.*/, "", k); sub(/\[.*$/, "", k); print g "\t" k }' "$SRC/session/xdg/kwinrc" >"$TT/set"

OUT=""
tab=$(printf '\t')
while IFS="$tab" read -r group key; do
    if [ "$group" = Plugins ]; then
        case "$key" in *Enabled) tt_ok "[Plugins] $key" ;; *) OUT="not a plugin switch"; tt_bad "[Plugins] $key" ;; esac
    elif grep -qxF "$group$tab$key" "$TT/known"; then
        tt_ok "[$group] $key is a KWin setting"
    else
        OUT="$kcfg has no $key in [$group]"; tt_bad "[$group] $key is a KWin setting"
    fi
done <"$TT/set"

tt_run
dirs=$(sed -n 's/^XDG_CONFIG_DIRS=//p' "$TT/started.env" 2>/dev/null)
for kv in ElectricBorderTiling=true ElectricBorderMaximize=true ElectricBorderCornerRatio=0.25; do
    tt_check "session reads [Windows] ${kv%%=*} as ${kv#*=}" \
        test "$(TT_READ_DIRS="$dirs" tt_read kwinrc Windows "${kv%%=*}")" = "${kv#*=}"
done

# The on-screen keyboard: Plasma Keyboard is the session's input method by
# default, and a choice of the user's own, "None" (an empty value) too, wins.
im=/usr/share/applications/org.kde.plasma.keyboard.desktop
tt_check "session reads [Wayland] InputMethod as Plasma Keyboard" \
    test "$(TT_READ_DIRS="$dirs" tt_read kwinrc Wayland InputMethod)" = "$im"
printf '[Wayland]\nInputMethod=\n' >"$TT/user/.config/kwinrc"
tt_check "the user's own \"None\" wins" test -z "$(TT_READ_DIRS="$dirs" tt_read kwinrc Wayland InputMethod)"
printf '[Wayland]\nInputMethod=/usr/share/applications/org.fcitx.Fcitx5.desktop\n' >"$TT/user/.config/kwinrc"
tt_check "the user's own input method (Fcitx 5) wins" \
    test "$(TT_READ_DIRS="$dirs" tt_read kwinrc Wayland InputMethod)" = /usr/share/applications/org.fcitx.Fcitx5.desktop
rm -f "$TT/user/.config/kwinrc"

tt_done
