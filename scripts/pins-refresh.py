#!/usr/bin/env python3
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/pins-refresh.py [--only] [component=sha ...]
#   Moves every pin in version-pins.txt to its repository's main (or to the
#   given commit), and prints only the pins that changed. A component is named
#   with or without "tick-tock-" (table=..., tick-tock-table=...); the commit
#   must be a full 40-hex id. --only moves just the named components and leaves
#   the others where they are. Exit 2 on an unknown component or a bad commit.
import re, subprocess, sys

args = sys.argv[1:]
only = "--only" in args
args = [a for a in args if a != "--only"]
path = "version-pins.txt"
lines = open(path).readlines()
pin_re = re.compile(r"^(\S+)(\s+)(tick-tock-(\S+))(\s+)([0-9a-f]{40})\s*$")
known = {m[4] for m in map(pin_re.match, lines) if m}

over, errors = {}, []
for a in args:
    name, sep, sha = a.partition("=")
    short = name[len("tick-tock-"):] if name.startswith("tick-tock-") else name
    if not sep or short not in known:
        errors.append(f"unknown component '{name}' (known: {', '.join(sorted(known))})")
    elif not re.fullmatch(r"[0-9a-f]{40}", sha):
        errors.append(f"{name}: '{sha}' is not a full 40-hex commit id")
    else:
        over[short] = sha
if errors:
    print("\n".join(f"pins-refresh: {e}" for e in errors), file=sys.stderr)
    sys.exit(2)

out, changed = [], []
for line in lines:
    m = pin_re.match(line)
    if m and (m[4] in over or not only):
        sha = over.get(m[4]) or subprocess.check_output(
            ["gh", "api", f"repos/Stealthx3/{m[3]}/commits/main", "-q", ".sha"], text=True).strip()
        if sha != m[6]: changed.append(f"{m[3]} {m[6][:7]} -> {sha[:7]}")
        line = f"{m[1]}{m[2]}{m[3]}{m[5]}{sha}\n"
    out.append(line)
open(path, "w").writelines(out)
print("\n".join(changed) if changed else "no pin changed")
