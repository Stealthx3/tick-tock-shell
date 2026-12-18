#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# One leg of the "plasma" CI job, run as root inside the distribution's
# container with the checkout as the working folder (.github/workflows/ci.yml):
#   ci/run-plasma.sh <distro> <leg>
#     distro  arch | ubuntu | debian (ci/install-deps.sh)
#     leg     the leg's name in ci/allowed-skips.txt
#   CMAKE_ARGS, CTEST_ARGS  extra arguments for the configure and test steps
# Installs the dependencies, builds the whole shell, runs ctest, then fails
# when a test skipped that ci/allowed-skips.txt does not allow for this leg
# (audit SH-01: skips count as passes in ctest).
set -eu
distro="${1:?distro}"
leg="${2:?leg}"

sh ci/install-deps.sh "$distro" plasma
# shellcheck disable=SC2086
# TICKTOCK_THEMES_GTK=ON, TICKTOCK_THEMES_QT_STYLE=ON: a missing dependency
# fails here, as in the package.
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTING=ON -DTICKTOCK_BUILD_HOST=ON -DTICKTOCK_THEMES_GTK=ON -DTICKTOCK_THEMES_QT_STYLE=ON ${CMAKE_ARGS:-}
cmake --build build

# Inputs some components' e2e tests look for, from this build: the context-pies
# host (tick-tock-windows' titlebar case) and the pie engine's AT-SPI survey
# tool (tick-tock-windows' reader case).
contextpies=$(find "$PWD/build/bin" -name tick-tock-context-pies -type f 2>/dev/null | head -n 1)
[ -n "$contextpies" ] && export TICKTOCK_TEST_CONTEXTPIES="$contextpies"
walk=$(find "$PWD/build/_deps" -path '*/tests/e2e/atspi-walk.py' 2>/dev/null | head -n 1)
[ -n "$walk" ] && export TICKTOCK_ATSPI_WALK="$walk"
echo "run-plasma: TICKTOCK_TEST_CONTEXTPIES=${TICKTOCK_TEST_CONTEXTPIES:-} TICKTOCK_ATSPI_WALK=${TICKTOCK_ATSPI_WALK:-}"
ls -l /dev/dri 2>/dev/null || echo "run-plasma: no /dev/dri"

set +e
# shellcheck disable=SC2086
{ ctest --test-dir build --output-on-failure ${CTEST_ARGS:-}; echo $? >build/ctest.status; } 2>&1 | tee build/ctest.log
status=$(cat build/ctest.status)
# Passing tests' output isn't in --output-on-failure's log, so a slow but green
# nested session (home-search#95 warns past 540 s of a 780 s cap) would go
# unseen. Print those warnings from ctest's full log.
slow=$(grep -a -h 'warning: the nested session took' build/Testing/Temporary/LastTest*.log 2>/dev/null)
[ -n "$slow" ] && printf 'run-plasma: slow nested sessions:\n%s\n' "$slow"
sh ci/check-skips.sh build/ctest.log ci/allowed-skips.txt "$leg"
gate=$?
[ "$status" -eq 0 ] && [ "$gate" -eq 0 ]
