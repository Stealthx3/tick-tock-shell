#!/usr/bin/env python3
# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
# Usage: scripts/pins-refresh.py [component=sha ...]   Moves every pin in version-pins.txt to its repository's
# main (or to the given commit), and prints only the pins that changed.
import re, subprocess, sys
over = dict(a.split("=", 1) for a in sys.argv[1:])
path = "version-pins.txt"; out = []; changed = []
for line in open(path):
    m = re.match(r"^(\S+)(\s+)(tick-tock-(\S+))(\s+)([0-9a-f]{40})\s*$", line)
    if m:
        sha = over.get(m[4]) or subprocess.check_output(
            ["gh", "api", f"repos/Stealthx3/{m[3]}/commits/main", "-q", ".sha"], text=True).strip()
        if sha != m[6]: changed.append(f"{m[3]} {m[6][:7]} -> {sha[:7]}")
        line = f"{m[1]}{m[2]}{m[3]}{m[5]}{sha}\n"
    out.append(line)
open(path, "w").writelines(out)
print("\n".join(changed) if changed else "no pin changed")
