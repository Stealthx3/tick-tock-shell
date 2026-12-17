# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""report.py <out dir> [--json]: what run.sh recorded, one row per animation (README.md explains the columns).

Medians over the repetitions; the worst repetition in brackets where it matters. Exits 1 when a budget
(budgets.json) is broken. With --nodes it only counts what was rebuilt.
"""
import collections
import glob
import json
import os
import re
import statistics as st
import sys

HZ = 120
FRAME = 1e6 / HZ


def read(path):
    rec = collections.defaultdict(list)
    for line in open(path, errors="replace"):
        f = line.split()
        if f and f[0] in "GSRFIN" and all(re.fullmatch(r"-?\d+", x) for x in f[1:]):
            rec[f[0]].append([int(x) for x in f[1:]])
    return rec


def marks(path):
    out = [(n, int(t)) for n, t in (line.split() for line in open(path))]
    return [(name, t, out[i + 1][1] if i + 1 < len(out) else t + 2_000_000) for i, (name, t) in enumerate(out) if name != "-"]


def one(rec, start, end):
    """One animation, once."""
    inputs = [i for i in rec["I"] if start <= i[0] < end]
    begin = inputs[0][0] if inputs else start
    if len(inputs) > 1 and inputs[0][1] == 2 and inputs[1][1] == 3:
        begin = inputs[1][0]  # a click chooses as the button comes up
    wheel = [i[0] for i in inputs if i[1] == 31]
    if wheel and inputs[0][1] in (6, 7, 31):
        begin = wheel[0]  # not the Ctrl held down for it
    count = collections.Counter(w for w, t in rec["F"] if begin <= t < end)
    if not count:
        return None
    window = count.most_common(1)[0][0]
    frames = [t for w, t in rec["F"] if w == window and begin <= t < end]
    gui = [g for g in rec["G"] if g[1] > begin and g[0] < end]
    draw = [(s[1], s[2], s[3]) for k in "SR" for s in rec[k] if s[0] == window and s[2] > begin and s[1] < end]

    def busy(a, b):
        """How long the program worked in [a, b]: processor time, or the whole wait when the GUI thread hung in one."""
        total = 0
        for s, e, cpu in gui:
            part = min(b, e) - max(a, s)
            if part > 0:
                total += part if e - s > 2 * FRAME else cpu * part / max(1, e - s)
        for s, e, _ in draw:
            total += max(0, min(b, e) - max(a, s))
        return total

    gaps = [(b - a, busy(a, b)) for a, b in zip(frames, frames[1:])]
    # A gap with no work in it is a picture that stood still, not a stutter.
    moving = [g for g, work in gaps if g < 2.5 * FRAME or work >= 0.5 * (g - FRAME)]
    dropped = sum(max(0, round(g / FRAME) - 1) for g in moving)
    # Work per frame: what each thread did from one frame to the next.
    per_gui, per_draw = [], []
    for a, b in zip([begin] + frames, frames):
        per_gui.append(sum(cpu * max(0, min(b, e) - max(a, s)) / max(1, e - s) for s, e, cpu in gui))
        per_draw.append(sum(e - s for s, e, _ in draw if a < e <= b))
    nodes = [n for n in rec["N"] if n[0] == window and begin <= n[1] < end]
    return {
        "first": (frames[0] - begin) / 1000, "length": (frames[-1] - frames[0]) / 1000, "frames": len(frames),
        "gap": max(moving, default=0) / 1000, "dropped": dropped,
        "gui": st.median(per_gui[1:] or per_gui) / 1000, "gui_max": max(per_gui[1:] or per_gui) / 1000, "gui_first": per_gui[0] / 1000,
        "draw": st.median(per_draw) / 1000, "draw_max": max(per_draw) / 1000,
        "held": max((e - s for s, e, _ in gui), default=0) / 1000,
        "rebuilt": st.median(n[3] + n[4] for n in nodes) if nodes else None, "rebuilt_max": max((n[3] + n[4] for n in nodes), default=None),
    }


def main():
    out = sys.argv[1]
    if os.path.exists(f"{out}/astray.txt"):
        print("No numbers: the scenario did not do what it says.")
        print(open(f"{out}/astray.txt").read().rstrip())
        return 1
    runs = collections.OrderedDict()
    for path in sorted(glob.glob(f"{out}/frames-*.txt")):
        rec, times = read(path), marks(path.replace("frames-", "marks-"))
        for name, start, end in times:
            row = one(rec, start, end)
            if row:
                runs.setdefault(name, []).append(row)
    if not runs:
        print(f"nothing was measured: see {out}/app-1.log and kwin.log")
        return 1
    if "--json" in sys.argv:
        print(json.dumps(runs))
        return 0
    log = open(sorted(glob.glob(f"{out}/app-*.log"))[0], errors="replace").read()
    for what in ("(OpenGL )?RENDERER: [^V]*", "(threaded|basic) render loop", r"using vsync: [\d.]+ ms"):
        found = re.search(what, log)
        print(found[0].strip() if found else f"not found in the log: {what}", end="; ")
    print(" ".join(open(f"{out}/screen.txt").read().split()) if os.path.exists(f"{out}/screen.txt") else "")
    counted = any(r["rebuilt"] is not None for v in runs.values() for r in v)
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "budgets.json")) as f:
        budgets = json.load(f)
    kinds = {n: k for k, b in budgets.items() for n in b["animations"]}
    broken = 0
    if counted:
        print(f"{'animation':16} {'frames':>6} {'rebuilt per frame: median':>26} {'most':>6}")
        for name, v in runs.items():
            print(f"{name:16} {st.median(r['frames'] for r in v):6.0f} {st.median(r['rebuilt'] or 0 for r in v):26.0f} {max(r['rebuilt_max'] or 0 for r in v):6.0f}")
        return 0
    print(f"{'ms':16} {'runs':>4} {'first':>7} {'length':>7} {'frames':>6} {'gap':>14} {'dropped':>12} {'GUI/frame':>15} {'draw/frame':>15} {'GUI held':>9}  budget")
    for name, v in runs.items():
        def mid(key):
            return st.median(r[key] for r in v)

        def top(key):
            return max(r[key] for r in v)
        kind = kinds.get(name)
        over = [f"{key} {mid(key):.1f} > {limit}" for key, limit in budgets[kind]["limits"].items() if mid(key) > limit] if kind else []
        broken += bool(over)
        print(f"{name:16} {len(v):4} {mid('first'):7.1f} {mid('length'):7.0f} {mid('frames'):6.0f} {mid('gap'):7.1f} ({top('gap'):4.0f}) {mid('dropped'):5.0f} ({top('dropped'):4.0f})"
              f" {mid('gui'):6.1f} / {mid('gui_max'):6.1f} {mid('draw'):6.1f} / {mid('draw_max'):6.1f} {mid('held'):9.1f}  {kind or 'none'}: {'; '.join(over) or 'kept'}")
    return 1 if broken else 0


sys.exit(main())
