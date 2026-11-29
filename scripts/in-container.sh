#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Inside the lab guest: run a command in one of the development images that
# scripts/provision.sh builds, with every Tick-Tock checkout mounted at /src.
#   scripts/in-container.sh <image> <workdir under /src> <command...>
#   images: arch-plasma-free | arch-plasma | ubuntu-plasma
# Example (from the host):
#   scripts/lab.sh run 'scripts/in-container.sh arch-plasma tick-tock-shell cmake -S . -B /tmp/b'
set -eu
image="${1:?image: arch-plasma-free | arch-plasma | ubuntu-plasma}"
workdir="${2:?workdir under /src, e.g. tick-tock-shell}"
shift 2
src="${TICKTOCK_SRC:-$HOME/src}"
exec podman run --rm --userns=keep-id --cap-add SYS_NICE -v "$src:/src:Z" -w "/src/$workdir" \
    -e TICKTOCK_EXPECT_PLASMA -e CMAKE_BUILD_PARALLEL_LEVEL="$(nproc)" \
    "localhost/ticktock-dev:$image" "$@"
