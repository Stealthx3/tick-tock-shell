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

echo "provision: native $(kwin_wayland --version 2>/dev/null) / $(grep -h X-KDE-PluginInfo-Version /usr/share/wayland-sessions/plasma.desktop)"
for t in arch-plasma ubuntu-plasma; do
    echo "provision: $t: $(podman run --rm --cap-add SYS_NICE "ticktock-dev:$t" sh -c 'kwin_wayland --version 2>/dev/null; grep -h X-KDE-PluginInfo-Version /usr/share/wayland-sessions/plasma.desktop' | tr '\n' ' ')"
done
