# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""rest.py <pid> <seconds>: what each thread of a program does in that time: processor time and how often it wakes."""
import json
import os
import sys
import time


def threads(pid):
    found = {}
    for tid in os.listdir(f"/proc/{pid}/task"):
        try:
            with open(f"/proc/{pid}/task/{tid}/status") as f:
                status = dict(line.rstrip("\n").split(":\t", 1) for line in f if ":\t" in line)
            with open(f"/proc/{pid}/task/{tid}/schedstat") as f:
                ran = int(f.read().split()[0])
        except (OSError, ValueError):
            continue
        found[tid] = (status["Name"], ran / 1e6, int(status["voluntary_ctxt_switches"]))
    return found


pid, seconds = sys.argv[1], float(sys.argv[2])
before = threads(pid)
time.sleep(seconds)
after = threads(pid)
print(json.dumps({"seconds": seconds, "threads": [
    {"name": name, "ms": round(ms - before.get(tid, (name, 0, 0))[1], 3), "wakeups": woken - before.get(tid, (name, 0, 0))[2]}
    for tid, (name, ms, woken) in after.items()]}))
