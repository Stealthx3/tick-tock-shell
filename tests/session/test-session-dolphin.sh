#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Dolphin offers Copy To and Move To in the Tick-Tock session, from the
# session's own config folder: a default, never written into the user's files.
# Usage: test-session-dolphin.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

OUT=""
# Dolphin's own name for it, if Dolphin is here.
kcfg=/usr/share/config.kcfg/dolphin_contextmenusettings.kcfg
if [ -r "$kcfg" ]; then
    tt_check "Dolphin's setting is [ContextMenu] ShowCopyMoveMenu" \
        grep -q '<entry name="ShowCopyMoveMenu" type="Bool">' "$kcfg"
fi

tt_run
dirs=$(sed -n 's/^XDG_CONFIG_DIRS=//p' "$TT/started.env" 2>/dev/null)
tt_check "the session starts with its config folder in XDG_CONFIG_DIRS" \
    test "$RC" -eq 0 -a -n "$dirs"
tt_check "Dolphin's view in the session: ShowCopyMoveMenu=true" \
    test "$(TT_READ_DIRS="$dirs" tt_read dolphinrc ContextMenu ShowCopyMoveMenu)" = true
tt_check "the user's own dolphinrc is not written" test ! -e "$TT/user/.config/dolphinrc"

# Turned off in Dolphin's settings: it stays off.
printf '[ContextMenu]\nShowCopyMoveMenu=false\n' >"$TT/user/.config/dolphinrc"
tt_run
tt_check "a user's ShowCopyMoveMenu=false stays" \
    test "$(TT_READ_DIRS="$dirs" tt_read dolphinrc ContextMenu ShowCopyMoveMenu)" = false

tt_done
