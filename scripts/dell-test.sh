#!/usr/bin/env bash
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: dell-test.sh <component> [branch] [ctest-regex]   e.g. dell-test.sh timepiece pie-layouts renderer
# Fetches the pushed branch (default: the current branch here) into ~/tt-work/<component> on the Dell
# ($TICKTOCK_DELL, default ticktock-dell), builds it against ~/src/live with 2 jobs and runs ctest
# (headless or nested KWin only; nothing is installed). Prints the commit, the counts and the failures;
# the logs stay in ~/tt-work/<component>/*.log.
set -euo pipefail
component="${1:?component, e.g. timepiece}"
component="${component#tick-tock-}"
branch="${2:-$(git branch --show-current)}"
regex="${3:-.}"
SSH_AUTH_SOCK= ssh -o BatchMode=yes -o ConnectTimeout=10 "${TICKTOCK_DELL:-ticktock-dell}" \
    "bash -s -- $(printf '%q %q %q' "$component" "${branch:-main}" "$regex")" <<'REMOTE'
set -u
export CMAKE_BUILD_PARALLEL_LEVEL=2
component=$1 branch=$2 regex=$3
work=$HOME/tt-work/$component live=$HOME/src/live
qml=$live/tick-tock-shell/build/bin
mkdir -p "$work"
src=$work/git
[ -d "$src/.git" ] || git clone -q "https://github.com/Stealthx3/tick-tock-$component" "$src" || exit 1
git -C "$src" fetch -q origin "$branch" && git -C "$src" checkout -qf --detach FETCH_HEAD || exit 1
echo "$component $branch $(git -C "$src" log -1 --format=%h)"
# The end-to-end tests' input driver, from the live tick-tock-input sources.
fake=
if [ "$component" != input ]; then
    cmake -S "$live/tick-tock-input" -B "$work/dt-input" -G Ninja -DBUILD_TESTING=ON \
        -DTICKTOCK_PIEENGINE_QML_DIR="$qml" >"$work/input.log" 2>&1 \
        && cmake --build "$work/dt-input" >>"$work/input.log" 2>&1 || echo "note: input test driver failed to build (input.log)"
    fake=$(find "$work/dt-input" -name ticktock-fake-input -type f 2>/dev/null | head -1)
fi
dirs=()
for m in PIEENGINE CONTROLS INPUT THEMES CONTEXTPIES HOMESEARCH NOTIFICATIONS TABLE TIMEPIECE WINDOWS; do
    dirs+=("-DTICKTOCK_${m}_QML_DIR=$qml")
done
cmake -S "$src" -B "$work/dt-build" -G Ninja -DBUILD_TESTING=ON "${dirs[@]}" \
    -DTICKTOCK_INPUT_MATRIX="$live/tick-tock-input/data/desktop-release1.json" \
    -DTICKTOCK_FAKE_INPUT_EXECUTABLE="$fake" >"$work/configure.log" 2>&1 \
    || { echo "configure failed:"; grep -A5 -E "CMake Error" "$work/configure.log" | head -20; exit 1; }
cmake --build "$work/dt-build" >"$work/build.log" 2>&1 \
    || { echo "build failed:"; grep -E -A3 "error:|FAILED:" "$work/build.log" | head -30; exit 1; }
grep -E "tests need|; skipped$" "$work/configure.log" | head -5
# A private session bus: on the Dell other sessions' pies (the live session, other
# threads' tests) share the user bus and close ours (one pie at a time).
dbus-run-session -- ctest --test-dir "$work/dt-build" -R "$regex" --timeout 300 --output-on-failure >"$work/ctest.log" 2>&1
status=$?
grep -E "tests passed|Total Tests|No tests were found" "$work/ctest.log"
[ $status -eq 0 ] || grep -E "check .* FAIL|FAIL!|Loc:|Actual|Expected|\*\*\*|^[[:space:]]+[0-9]+ - " "$work/ctest.log" | head -40
exit $status
REMOTE
