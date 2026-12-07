#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The session's touchpad default (audit IN-10): clickfinger on every touchpad,
# from the session's own config folder, never written into the user's files.
# Usage: test-session-touchpad.sh <built tick-tock-session> <source dir>
SESSION="$1"
SRC="$2"
. "$(dirname "$0")/session-lib.sh"
tt_need_kconfig

OUT=""
tt_check "shipped kcminputrc: [Libinput][Defaults][Touchpad] ClickMethod=2" \
    test "$(TT_READ_DIRS="$SRC/session/xdg" tt_read kcminputrc Libinput Defaults Touchpad ClickMethod)" = 2

# libinput's enum, if its header is here: clickfinger is 1 << 1.
if [ -r /usr/include/libinput.h ]; then
    tt_check "libinput.h: LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER is 1 << 1" \
        grep -Eq 'LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER[[:space:]]*=[[:space:]]*\(1 << 1\)' /usr/include/libinput.h
fi

tt_run
dirs=$(sed -n 's/^XDG_CONFIG_DIRS=//p' "$TT/started.env" 2>/dev/null)
tt_check "the session starts with its config folder in XDG_CONFIG_DIRS" \
    test "$RC" -eq 0 -a -n "$dirs"
tt_check "KWin's view in the session: ClickMethod=2" \
    test "$(TT_READ_DIRS="$dirs" tt_read kcminputrc Libinput Defaults Touchpad ClickMethod)" = 2
tt_check "the user's own kcminputrc is not written" test ! -e "$TT/user/.config/kcminputrc"

# A click method the user picked for their touchpad (KWin writes it to the
# device's own group in ~/.config/kcminputrc) stays as it is.
printf '[Libinput][1739][52619][SYNA8004:00 06CB:CD8B Touchpad]\nClickMethod=1\n' >"$TT/user/.config/kcminputrc"
tt_run
tt_check "a user's per-device ClickMethod=1 stays" \
    test "$(TT_READ_DIRS="$dirs" tt_read kcminputrc Libinput 1739 52619 'SYNA8004:00 06CB:CD8B Touchpad' ClickMethod)" = 1

tt_done
