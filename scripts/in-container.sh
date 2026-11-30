#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Inside the lab guest: run a command in one of the development images that
# scripts/provision.sh builds, with every Tick-Tock checkout mounted at /src.
#   scripts/in-container.sh <image> <workdir under /src> <command...>
#   images: arch-plasma-free | arch-plasma | ubuntu-plasma
# TICKTOCK_LAB_WINDOWS=1 opens nested test sessions as windows on the lab display
# (needs 3D in the VM); TICKTOCK_HEADLESS=1 keeps them headless. The guest's
# render node is always passed in.
# Example (from the host):
#   scripts/lab.sh run 'scripts/in-container.sh arch-plasma tick-tock-shell cmake -S . -B /tmp/b'
set -eu
image="${1:?image: arch-plasma-free | arch-plasma | ubuntu-plasma}"
workdir="${2:?workdir under /src, e.g. tick-tock-shell}"
shift 2
src="${TICKTOCK_SRC:-$HOME/src}"

# The lab display (scripts/provision.sh): when it is up, hand its Wayland socket
# to the container. Tests that start a nested KWin then open it as a window
# there, so the work shows in virt-manager; elsewhere (CI) they stay headless.
display=""
sock="/run/user/$(id -u)/tick-tock-lab"
# Opt-in (TICKTOCK_LAB_WINDOWS=1) until the VM has 3D: KWin 6.8 runs in a window
# only with GPU acceleration (docs/LAB.md, "The lab display").
if [ -S "$sock" ] && [ "${TICKTOCK_LAB_WINDOWS:-0}" = 1 ] && [ "${TICKTOCK_HEADLESS:-0}" != 1 ]; then
    display="-v $(readlink -f "$sock"):/run/tick-tock-lab/wayland -e TICKTOCK_LAB_DISPLAY=/run/tick-tock-lab/wayland"
fi
# The render node, whenever the guest has one: KWin 6.8 --virtual sees it through
# sysfs, and without access it gives up on compositing and quits a few seconds
# after start. With it, KWin composites on llvmpipe (found by the context pies
# thread, 2026-11-30).
[ -e /dev/dri/renderD128 ] && display="$display --device /dev/dri/renderD128 --group-add keep-groups"

# shellcheck disable=SC2086
exec podman run --rm --userns=keep-id --cap-add SYS_NICE -v "$src:/src:Z" -w "/src/$workdir" \
    -e TICKTOCK_EXPECT_PLASMA -e CMAKE_BUILD_PARALLEL_LEVEL="$(nproc)" $display \
    "localhost/ticktock-dev:$image" "$@"
