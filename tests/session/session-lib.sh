# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Shared harness for tests/session/test-session-*.sh: runs the built
# tick-tock-session against stand-ins, with the real kreadconfig6 and
# kwriteconfig6 on a private config folder. Sourced, not run.
#
#   . session-lib.sh          after setting SESSION (built script) and SRC (source dir)
#   tt_need_kconfig           exit 77 (skip) without kreadconfig6/kwriteconfig6
#   tt_run [VAR=value ...]    run the session; sets RC and OUT
#   tt_read <file> <group...> <key>   read the private config (nested groups allowed)
#   tt_ok <name> / tt_bad <name> / tt_check <name> <command...> / tt_done
#
# Stand-ins (in $TT/bin), each logging to $TT/log/<name>:
#   kwin_wayland, plasmashell   print Plasma $TT_PLASMA (default 6.8.3)
#   startplasma-wayland         saves its environment to $TT/started.env, lists the
#                               restart drop-in into $TT/log/dropin, runs
#                               $TT_STARTPLASMA_HOOK (sh -c) and exits $TT_STARTPLASMA_STATUS
#   systemctl, logger           log their arguments; systemctl show-environment
#                               prints $TT/user-manager.env
#   plasma-apply-lookandfeel    exits $TT_LNF_STATUS (default 0)
#   qtpaths6                    --qt-version prints $TT_QT_VERSION (default: the real one)
#   kwriteconfig6               the real one, except that it fails for --file $TT_KWRITE_FAIL
# Unknown tools are not on PATH: only $TT/sysbin's basic tools are.

TT=$(mktemp -d)
trap 'rm -rf "$TT"' EXIT
mkdir -p "$TT/sysbin" "$TT/bin" "$TT/log" "$TT/user/.config" "$TT/run" "$TT/etc-xdg"
for t in sh awk grep sort sed cat env head tail mkdir mktemp rm chmod timeout cp kill sleep ls tr wc dirname basename; do
    p=$(command -v "$t") && ln -s "$p" "$TT/sysbin/$t"
done
TT_PASS=0
TT_FAIL=0
TT_KREAD=$(command -v kreadconfig6 || true)
TT_KWRITE=$(command -v kwriteconfig6 || true)
TT_QTPATHS=$(command -v qtpaths6 || command -v qtpaths || true)

tt_need_kconfig() {
    if [ -z "$TT_KREAD" ] || [ -z "$TT_KWRITE" ]; then
        echo "kreadconfig6/kwriteconfig6 not installed: skipped"
        exit 77
    fi
}

tt_stub() { # tt_stub <name> <body>
    printf '#!/bin/sh\n%s\n' "$2" >"$TT/bin/$1"
    chmod +x "$TT/bin/$1"
}

tt_stub kwin_wayland 'echo "kwin ${TT_PLASMA:-6.8.3}"'
tt_stub plasmashell 'echo "plasmashell ${TT_PLASMA:-6.8.3}"'
tt_stub startplasma-wayland "env >\"$TT/started.env\"
ls \"\${XDG_RUNTIME_DIR:-/nonexistent}/systemd/user/plasma-plasmashell.service.d\" >\"$TT/log/dropin\" 2>&1
[ -n \"\${TT_STARTPLASMA_HOOK:-}\" ] && sh -c \"\$TT_STARTPLASMA_HOOK\"
exit \${TT_STARTPLASMA_STATUS:-0}"
tt_stub systemctl "echo \"\$*\" >>\"$TT/log/systemctl\"
case \" \$* \" in *' show-environment '*) cat \"$TT/user-manager.env\" 2>/dev/null ;; esac
exit 0"
tt_stub logger "echo \"\$*\" >>\"$TT/log/logger\""
tt_stub plasma-apply-lookandfeel "echo \"\$*\" >>\"$TT/log/lookandfeel\"; exit \${TT_LNF_STATUS:-0}"
tt_stub qtpaths6 "case \"\$1\" in
--qt-version) if [ -n \"\${TT_QT_VERSION:-}\" ]; then echo \"\$TT_QT_VERSION\"; else exec \"$TT_QTPATHS\" --qt-version; fi ;;
*) exit 1 ;;
esac"
if [ -n "$TT_KREAD" ]; then ln -s "$TT_KREAD" "$TT/bin/kreadconfig6"; fi
if [ -n "$TT_KWRITE" ]; then
    tt_stub kwriteconfig6 "prev=
for a in \"\$@\"; do
    if [ \"\$prev\" = --file ] && [ -n \"\${TT_KWRITE_FAIL:-}\" ] && [ \"\$a\" = \"\$TT_KWRITE_FAIL\" ]; then
        echo \"\$*\" >>\"$TT/log/kwriteconfig6-failed\"; exit 1
    fi
    prev=\$a
done
exec \"$TT_KWRITE\" \"\$@\""
fi

tt_run() { # tt_run [VAR=value ...]; sets RC and OUT
    rm -f "$TT/started.env" "$TT/log/dropin"
    OUT=$(env -i HOME="$TT/user" XDG_CONFIG_HOME="$TT/user/.config" XDG_RUNTIME_DIR="$TT/run" \
        PATH="$TT/bin:$TT/sysbin" XDG_CONFIG_DIRS="$TT/etc-xdg" XDG_DATA_DIRS="$TT/share" \
        TICKTOCK_SUPPORTED_PLASMA="$SRC/session/supported-plasma.conf" TICKTOCK_NO_DIALOG=1 \
        TICKTOCK_PROFILE=/dev/null TICKTOCK_XDG_DIR="$SRC/session/xdg" \
        TICKTOCK_PLASMASHELL_DROPIN="$SRC/session/systemd/plasma-plasmashell.conf" \
        TICKTOCK_GMENU_DROPIN="$SRC/session/systemd/plasma-gmenudbusmenuproxy.conf" \
        TICKTOCK_GTK_MENUBAR="$SRC/session/tick-tock-gtk-menubar" \
        "$@" sh "$SESSION" 2>&1)
    RC=$?
}

tt_read() { # tt_read <file> <group> [<group> ...] <key>; cascade: $TT_READ_DIRS
    _cmd="\"\$TT_KREAD\" --file '$1'"; shift
    while [ $# -gt 1 ]; do _cmd="$_cmd --group '$1'"; shift; done
    _cmd="$_cmd --key '$1'"
    env -i HOME="$TT/user" XDG_CONFIG_HOME="$TT/user/.config" XDG_CONFIG_DIRS="${TT_READ_DIRS:-$TT/etc-xdg}" \
        TT_KREAD="$TT_KREAD" PATH="$TT/sysbin" sh -c "$_cmd" 2>/dev/null
}

tt_ok()  { TT_PASS=$((TT_PASS + 1)); echo "ok   $1"; }
tt_bad() { TT_FAIL=$((TT_FAIL + 1)); echo "FAIL $1"; echo "$OUT" | sed 's/^/     /'; }
tt_check() { # tt_check <name> <command...>: ok when the command succeeds
    _name="$1"; shift
    if "$@"; then tt_ok "$_name"; else tt_bad "$_name"; fi
}
tt_done() {
    echo "$(basename "$0"): $TT_PASS passed, $TT_FAIL failed"
    [ "$TT_FAIL" -eq 0 ]
}
