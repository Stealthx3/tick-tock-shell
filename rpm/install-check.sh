#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Install the Fedora package into a plain fedora:45 (no development packages,
# no weak dependencies, as the .deb's check installs without Recommends), check
# the session file, the binaries and the session's version check, then remove
# it and check that nothing of it is left. Run as root inside the container:
#   podman run --rm --cap-add=SYS_NICE -v "$PWD:/src:ro" -v "$PWD/out:/out:ro" \
#       registry.fedoraproject.org/fedora:45 sh /src/rpm/install-check.sh /out
# kwin_wayland carries the CAP_SYS_NICE file capability; without it in the
# bounding set the kernel refuses to run it, and --check cannot read KWin's
# version.
set -eu

out="${1:?folder with the package}"
dnf="dnf -y -q --setopt=install_weak_deps=False --setopt=retries=5"

$dnf install "$out"/tick-tock-[0-9]*.x86_64.rpm >/tmp/install.log 2>&1 || { tail -n 40 /tmp/install.log; exit 1; }
rpm -q tick-tock
rpm -V tick-tock || { echo "rpm -V: installed files differ from the package" >&2; exit 1; }

for tool in kreadconfig6 kwriteconfig6 systemctl kwin_wayland plasmashell startplasma-wayland \
        tick-tock-session tick-tock-autostart tick-tock-gtk-menubar; do
    command -v "$tool" >/dev/null || { echo "missing after install: $tool" >&2; exit 1; }
done
for f in /usr/share/wayland-sessions/tick-tock.desktop /usr/share/tick-tock/supported-plasma.conf \
        /usr/share/tick-tock/built-with /usr/libexec/tick-tock/boot-splash-name; do
    [ -e "$f" ] || { echo "missing after install: $f" >&2; exit 1; }
done
# The keyboard tools, where Fedora keeps such programs: SELinux labels
# /usr/lib64/libexec as libraries, and the login screen starts the first one.
for f in greeter-compositor keyboard-present keyboard-watcher; do
    [ -x "/usr/libexec/tick-tock/$f" ] || { echo "missing after install: /usr/libexec/tick-tock/$f" >&2; exit 1; }
done
if [ -e /usr/lib64/libexec ]; then echo "installed into /usr/lib64/libexec:" >&2; find /usr/lib64/libexec >&2; exit 1; fi
watcher=$(sed -n 's/^TryExec=//p' /etc/xdg/autostart/org.ticktock.KeyboardWatcher.desktop)
[ -x "$watcher" ] || { echo "the keyboard watcher's autostart entry names a missing program: $watcher" >&2; exit 1; }
grep -q '^Exec=.*tick-tock-session' /usr/share/wayland-sessions/tick-tock.desktop
# Each autostart component's restart drop-in, in a folder the package owns.
for u in app-org.ticktock.Notifications@autostart.service \
        app-org.ticktock.Home@autostart.service \
        app-org.ticktock.Timepiece@autostart.service \
        app-org.ticktock.Windows@autostart.service \
        app-org.ticktock.ContextPies@autostart.service; do
    d=/usr/lib/systemd/user/$u.d
    [ -f "$d/50-tick-tock-restart.conf" ] || { echo "missing after install: $d/50-tick-tock-restart.conf" >&2; exit 1; }
    rpm -qf "$d" >/dev/null || { echo "not the package's: $d" >&2; exit 1; }
done
# Every library the package's programs and plugins need is there.
rpm -ql tick-tock | while read -r f; do
    [ -f "$f" ] && [ ! -L "$f" ] || continue
    case "$(head -c 4 "$f" | od -An -c | tr -d ' ')" in
        177ELF) if ldd "$f" 2>/dev/null | grep -q 'not found'; then echo "unresolved libraries: $f" >&2; ldd "$f" | grep 'not found' >&2; exit 1; fi ;;
    esac
done

# su (util-linux) is not in the container image; Fedora desktops have it.
$dnf install util-linux >/dev/null 2>&1
useradd -m proof
su proof -c "tick-tock-session --check"

rpm -ql tick-tock >/tmp/files
$dnf remove tick-tock >/tmp/remove.log 2>&1 || { tail -n 40 /tmp/remove.log; exit 1; }
left=$(while read -r f; do [ -e "$f" ] && [ ! -d "$f" ] && echo "$f"; done </tmp/files || :)
if [ -n "$left" ]; then echo "left after removal:" >&2; echo "$left" >&2; exit 1; fi
if ls /etc/xdg/autostart/org.ticktock.* 2>/dev/null; then echo "autostart entries left" >&2; exit 1; fi
if ls -d /usr/lib/systemd/user/app-org.ticktock.* 2>/dev/null; then echo "restart drop-ins left" >&2; exit 1; fi
echo "install check: passed"
