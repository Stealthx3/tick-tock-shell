#!/bin/bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Provision the lab guest lab-tick-tock-main (Debian 13). Idempotent.
# Run from the host: scripts/lab.sh run 'bash scripts/provision.sh'
#
# - Debian's own Plasma (6.3) stays installed as the out-of-range Plasma that
#   the session script must refuse.
# - Podman images give in-range Plasma: Arch Linux (current release) and
#   Ubuntu 26.04 (the 6.6 long-term release), plus a Plasma-free Arch image.
set -euo pipefail
cd "$(dirname "$0")/.."

sudo DEBIAN_FRONTEND=noninteractive apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends \
    podman uidmap passt fuse-overlayfs slirp4netns git rsync shellcheck reuse \
    kwin-wayland plasma-workspace

# The lab display (VM Lab Standard section 7: the work stays watchable in
# virt-manager). The cloud kernel has no graphics driver, so install Debian's
# standard kernel (virtio-gpu) and boot it by default; it takes effect at the
# next reboot. On tty1 a Wayland session then shows a terminal with the live
# command log, and nested test sessions open as windows on it (see
# scripts/in-container.sh). Without the graphics driver, tty1 keeps the text feed.
# The session is sway, not Debian's KWin 6.3: the KWin 6.8 in the containers
# runs nested only in a compositor that offers wp_single_pixel_buffer_manager_v1,
# which KWin 6.3 lacks and sway (wlroots) has.
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends \
    linux-image-amd64 sway konsole fonts-noto-core breeze-cursor-theme dbus-user-session mesa-utils libgl1-mesa-dri
std="$(ls /boot/vmlinuz-*-amd64 2>/dev/null | grep -v cloud | sort -V | tail -n 1 || true)"
if [ -n "$std" ]; then
    ver="${std#/boot/vmlinuz-}"
    sudo sed -i "s|^GRUB_DEFAULT=.*|GRUB_DEFAULT=\"Advanced options for Debian GNU/Linux>Debian GNU/Linux, with Linux $ver\"|" /etc/default/grub
    sudo update-grub >/dev/null 2>&1
fi
sudo usermod -aG video,render,input "$(id -un)"
sudo install -m 0755 /dev/stdin /usr/local/bin/tick-tock-lab-feed <<'FEED'
#!/bin/sh
# The live command log in a terminal on the lab display.
exec konsole --hide-menubar --hide-tabbar -e sh -c 'echo "== lab-tick-tock-main: live log of lab commands (Ctrl-C for a shell) =="; tail -n 200 -F /var/log/lab/run.log; exec bash -l'
FEED
sudo install -d /etc/tick-tock-lab
sudo install -m 0644 /dev/stdin /etc/tick-tock-lab/sway.config <<'SWAY'
# The lab display: the live log, and nested test sessions as floating windows.
output * bg #1d2125 solid_color
default_border normal
seat * xcursor_theme breeze_cursors 24
for_window [title=".*KWin.*|.*Wayland Compositor.*"] floating enable
# A fixed name for the display's socket, so test containers can find it.
exec ln -sfn "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" "$XDG_RUNTIME_DIR/tick-tock-lab"
exec /usr/local/bin/tick-tock-lab-feed
SWAY
sudo install -m 0755 /dev/stdin /usr/local/bin/tick-tock-lab-display <<'DISPLAY'
#!/bin/sh
# The lab display on the VM's screen (software rendering: no 3D in the VM).
export XDG_SESSION_TYPE=wayland WLR_RENDERER=pixman WLR_NO_HARDWARE_CURSORS=1
export XCURSOR_THEME=breeze_cursors XCURSOR_SIZE=24
rm -f "$XDG_RUNTIME_DIR/tick-tock-lab"
exec sway --config /etc/tick-tock-lab/sway.config
DISPLAY
sudo install -m 0644 /dev/stdin /etc/profile.d/zy-tick-tock-lab-display.sh <<'PROFILE'
# Runs before the lab standard's text feed (zz-lab-console.sh) on tty1: show the
# lab display when the VM has a graphics driver, and fall back to the text feed.
if [ "$(tty 2>/dev/null)" = /dev/tty1 ] && [ "$(id -un)" = lab ] && [ -z "${LAB_CONSOLE_SHELL:-}" ] && [ -e /dev/dri/card0 ]; then
    /usr/local/bin/tick-tock-lab-display >/tmp/tick-tock-lab-display.log 2>&1 || true
fi
PROFILE

# Rootless podman over SSH: keep a user manager running and use cgroupfs, since
# lab commands do not open a logind session of their own.
sudo loginctl enable-linger "$(id -un)"
mkdir -p "$HOME/.config/containers"
printf '[engine]\ncgroup_manager = "cgroupfs"\nevents_logger = "file"\n' >"$HOME/.config/containers/containers.conf"

build() { # build TAG BASE DISTRO PROFILE
    if podman image exists "ticktock-dev:$1"; then echo "provision: ticktock-dev:$1 present"; return; fi
    podman build -q -f ci/containers/Containerfile \
        --build-arg BASE="$2" --build-arg DISTRO="$3" --build-arg PROFILE="$4" \
        -t "ticktock-dev:$1" .
}
build arch-plasma-free docker.io/library/archlinux:latest arch plasma-free
build arch-plasma      docker.io/library/archlinux:latest arch plasma
build ubuntu-plasma    docker.io/library/ubuntu:26.04     ubuntu plasma

echo "provision: running kernel $(uname -r); standard kernel ${ver:-none} (the lab display needs it: reboot once)"
echo "provision: native $(kwin_wayland --version 2>/dev/null) / $(grep -h X-KDE-PluginInfo-Version /usr/share/wayland-sessions/plasma.desktop)"
for t in arch-plasma ubuntu-plasma; do
    echo "provision: $t: $(podman run --rm --cap-add SYS_NICE "ticktock-dev:$t" sh -c 'kwin_wayland --version 2>/dev/null; grep -h X-KDE-PluginInfo-Version /usr/share/wayland-sessions/plasma.desktop' | tr '\n' ' ')"
done
