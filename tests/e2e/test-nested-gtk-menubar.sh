#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# GTK menu bars stay in their windows in the Tick-Tock session (the
# maintainer's decision of 2026-12-17), in a headless nested KWin with the real
# pieces of the chain: kded's appmenu module with its registrar running (a
# stand-in owns org.kde.kappmenuview, as tick-tock-context-pies does),
# kde-gtk-config's kded module handing gtk-modules to GTK apps on Wayland, and
# appmenu-gtk-module.
#   1. GTK's settings as a Plasma login with its global menu leaves them
#      (appmenu-gtk-module, gtk-shell-shows-menubar=1), then the session's
#      login step (tick-tock-gtk-menubar in-window): a GTK 3 window's own
#      GtkMenuBar and a GtkApplication menu bar are in the window, and so is
#      GTK 4's (where GTK 4 is installed).
#   2. The same files without the login step (as before the fix): a GTK 3
#      GtkApplication menu bar leaves its window (height 0), which shows this
#      test can see the problem. GTK 4 keeps its bar either way.
#   3. The session's end (restore) puts the global-menu settings back.
# Usage: test-nested-gtk-menubar.sh <tick-tock-gtk-menubar> <gtk-menubar-app.py>
set -u
HELPER="$1"
APP="$2"
skip() { echo "skip: $*"; exit 77; }
for t in kwin_wayland kded6 dbus-run-session kreadconfig6 kwriteconfig6 python3; do
    command -v "$t" >/dev/null 2>&1 || skip "$t is not installed"
done
python3 -c "import gi; gi.require_version('Gtk', '3.0'); from gi.repository import Gtk" 2>/dev/null || skip "python-gobject with GTK 3 is not installed"
# GTK 4 is checked where it is installed (CI installs it).
gtk4=0
python3 -c "import gi; gi.require_version('Gtk', '4.0'); from gi.repository import Gtk" 2>/dev/null && gtk4=1
found() { # found <file name> <dir pattern...>
    n="$1"; shift
    for d in "$@"; do [ -e "$d/$n" ] && return 0; done
    return 1
}
# shellcheck disable=SC2086
found libappmenu-gtk-module.so /usr/lib/gtk-3.0/modules /usr/lib/*/gtk-3.0/modules /usr/lib64/gtk-3.0/modules || skip "appmenu-gtk-module is not installed"
# shellcheck disable=SC2086
found gtkconfig.so /usr/lib/qt6/plugins/kf6/kded /usr/lib/*/qt6/plugins/kf6/kded /usr/lib64/qt6/plugins/kf6/kded || skip "kde-gtk-config's kded module is not installed"

home=$(mktemp -d)
runtime=$(mktemp -d /tmp/tt-gtk.XXXXXX)
trap 'rm -rf "$home" "$runtime"' EXIT
mkdir -p "$home/config/gtk-3.0"
cat >"$home/session.sh" <<'SESSION'
#!/bin/sh
h="$TT_HOME"; r="$h/result"; : >"$r"
export GDK_BACKEND=wayland
dbus-update-activation-environment WAYLAND_DISPLAY XDG_RUNTIME_DIR XDG_CONFIG_HOME HOME 2>/dev/null
check() { if [ "$3" = "$2" ]; then echo "check $1 ok" >>"$r"; else echo "check $1 FAIL want '$2' got '$3'" >>"$r"; fi; }
info() { echo "info $*" >>"$r"; }
owned() { dbus-send --session --print-reply=literal --dest=org.freedesktop.DBus / org.freedesktop.DBus.NameHasOwner "string:$1" 2>/dev/null | awk '{print $2}'; }
kded() { dbus-send --session --print-reply --dest=org.kde.kded6 /kded "org.kde.kded6.$1" "string:$2" >/dev/null 2>&1; }
ini() { kreadconfig6 --file "$XDG_CONFIG_HOME/gtk-3.0/settings.ini" --group Settings --key "$1"; }
seed() { printf '[Settings]\ngtk-modules=appmenu-gtk-module\ngtk-shell-shows-menubar=1\n' >"$XDG_CONFIG_HOME/gtk-3.0/settings.ini"; }
bar() { # mode: the bar's height in the window (0: not in it)
    : >"$h/app.out"
    timeout 30 python3 "$TT_APP" "$h/app.out" "$1" >>"$h/apps.log" 2>&1
    info "$1 $(tr '\n' ' ' <"$h/app.out")"
    sed -n 's/^bar //p' "$h/app.out"
}
inwindow() { [ -n "$1" ] && [ "$1" -gt 0 ] && echo yes || echo no; }

start() { # kded as Plasma starts it, and the registrar's menu view
    kded6 >>"$h/kded.log" 2>&1 &
    kdedPid=$!
    i=0; while [ "$i" -lt 50 ] && [ "$(owned org.kde.kded6)" != true ]; do sleep 0.1; i=$((i + 1)); done
    kded loadModule appmenu
    kded loadModule gtkconfig
    python3 -c '
from gi.repository import Gio, GLib
Gio.bus_own_name(Gio.BusType.SESSION, "org.kde.kappmenuview", Gio.BusNameOwnerFlags.NONE, None, None, None)
GLib.MainLoop().run()' &
    view=$!
    i=0; while [ "$i" -lt 50 ] && [ "$(owned com.canonical.AppMenu.Registrar)" != true ]; do sleep 0.1; i=$((i + 1)); done
}
stop() {
    kill "$view" "$kdedPid" 2>/dev/null
    i=0; while [ "$i" -lt 50 ] && [ "$(owned org.kde.kded6)" = true ]; do sleep 0.1; i=$((i + 1)); done
}

# 1. The login step, then kded as Plasma starts it.
seed
sh "$TT_HELPER" in-window
check login-takes-the-module-out "" "$(ini gtk-modules | tr ':' '\n' | grep -x appmenu-gtk-module)"
check login-takes-shows-menubar-out "" "$(ini gtk-shell-shows-menubar)"
start
check registrar-runs true "$(owned com.canonical.AppMenu.Registrar)"
check gtk-settings-served true "$(owned org.gtk.Settings)"
check gtk3-widget-bar-in-the-window yes "$(inwindow "$(bar gtk3-widget)")"
check gtk3-app-bar-in-the-window yes "$(inwindow "$(bar gtk3-app)")"
[ "$TT_GTK4" = 1 ] && check gtk4-bar-in-the-window yes "$(inwindow "$(bar gtk4-app)")"
stop

# 2. Without the login step: GTK 3 loses its menu bars (the bug).
seed
start
check without-the-step-registrar-runs true "$(owned com.canonical.AppMenu.Registrar)"
# A GtkApplication menu bar (Inkscape's kind) leaves the window everywhere.
# Whether appmenu-gtk-module also hides a plain GtkMenuBar differs by system
# (Ubuntu 26.04 and Arch: yes; the Dell's Ubuntu 26.10: no), so that is noted.
check without-the-step-gtk3-app-bar-gone no "$(inwindow "$(bar gtk3-app)")"
info "without the step, a plain GtkMenuBar in the window: $(inwindow "$(bar gtk3-widget)")"
[ "$TT_GTK4" = 1 ] && check without-the-step-gtk4-bar-stays yes "$(inwindow "$(bar gtk4-app)")"
[ "$TT_GTK4" = 1 ] || info "GTK 4 is not installed here: not checked"
stop

# 3. The session's end puts the global menu's settings back.
printf '[Settings]\n' >"$XDG_CONFIG_HOME/gtk-3.0/settings.ini"
kwriteconfig6 --file ticktockrc --group Saved --key GtkAppMenuModule3 true
kwriteconfig6 --file ticktockrc --group Saved --key GtkShellShowsMenubar3 1
sh "$TT_HELPER" restore
check end-puts-the-module-back appmenu-gtk-module "$(ini gtk-modules)"
check end-puts-shows-menubar-back 1 "$(ini gtk-shell-shows-menubar)"
echo done >>"$r"
SESSION
chmod +x "$home/session.sh"
TT_HOME="$home" TT_HELPER="$HELPER" TT_APP="$APP" TT_GTK4="$gtk4" HOME="$home" XDG_CONFIG_HOME="$home/config" XDG_DATA_HOME="$home/data" \
XDG_RUNTIME_DIR="$runtime" KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 LIBGL_ALWAYS_SOFTWARE=1 \
    timeout 180 dbus-run-session -- kwin_wayland --virtual --width 1024 --height 768 --no-lockscreen \
    --exit-with-session "$home/session.sh" >"$home/kwin.log" 2>&1
echo "--- result"; cat "$home/result" 2>/dev/null
if [ -s "$home/result" ] && grep -q '^done' "$home/result" && ! grep -q '^check .* FAIL' "$home/result"; then
    echo "ok: GTK menu bars stay in their windows"
    exit 0
fi
echo "--- apps"; tail -n 20 "$home/apps.log" 2>/dev/null
echo "--- kded"; tail -n 20 "$home/kded.log" 2>/dev/null
echo "--- kwin"; tail -n 15 "$home/kwin.log"
exit 1
