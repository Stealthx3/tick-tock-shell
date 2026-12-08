#!/bin/sh
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
#
# scripts/pins-refresh.py's arguments (audit SH-17), with --only so that no
# call reaches GitHub. Usage: test-pins-refresh.sh <source dir>
SRC="$1"
command -v python3 >/dev/null 2>&1 || { echo "python3 not installed: skipped"; exit 77; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pass=0
fail=0
a=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
b=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
run() { cp "$SRC/version-pins.txt" "$work/version-pins.txt"; OUT=$(cd "$work" && python3 "$SRC/scripts/pins-refresh.py" "$@" 2>&1); RC=$?; }
check() { if eval "$2"; then pass=$((pass + 1)); echo "ok   $1"; else fail=$((fail + 1)); echo "FAIL $1"; echo "$OUT" | sed 's/^/     /'; fi; }
pin() { awk -v r="tick-tock-$1" '$2 == r { print $3 }' "$work/version-pins.txt"; }

run --only tick-tock-table=zzz
check "a commit that is not 40-hex exits 2" '[ "$RC" -eq 2 ]'
check "and leaves the file as it was" 'cmp -s "$SRC/version-pins.txt" "$work/version-pins.txt"'
run --only table=abc123
check "a short commit id exits 2" '[ "$RC" -eq 2 ]'
run --only tick-tock-tabel=$a
check "an unknown component exits 2" '[ "$RC" -eq 2 ] && echo "$OUT" | grep -q "unknown component"'
run --only table
check "a component without =commit exits 2" '[ "$RC" -eq 2 ]'
run --only tick-tock-table=$a
check "the long name moves the pin" '[ "$RC" -eq 0 ] && [ "$(pin table)" = "$a" ]'
check "--only leaves the other pins" '[ "$(diff "$SRC/version-pins.txt" "$work/version-pins.txt" | grep -c "^>")" -eq 1 ]'
run --only table=$a windows=$b
check "the short name moves the pin" '[ "$RC" -eq 0 ] && [ "$(pin table)" = "$a" ] && [ "$(pin windows)" = "$b" ]'
check "the change is printed" 'echo "$OUT" | grep -q "^tick-tock-windows .* -> bbbbbbb$"'

echo "pins-refresh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
