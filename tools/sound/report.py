# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""report.py <out dir of run.sh> <tick-tock-themes source>: what was asked for, what was heard, and the difference.

The output is a null sink, so the recording is exact: each sound is in it sample for sample at the volume asked for.
Every sound asked for is looked for and taken out of the recording. What is left then is a fault (a hole, a click, a
sound nobody asked for), and a sound that is not found is missing. Standard library only. Exit code 1: a budget broken."""
import array
import bisect
import importlib.util
import json
import os
import re
import statistics
import sys
import wave

sys.dont_write_bytecode = True  # it loads a script of another checkout, and leaves nothing there
RATE = 48000
FAINT = 1e-4  # -80 dBFS: below it nothing counts as heard
out, themes = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("assets", os.path.join(themes, "tools", "generate-theme-assets.py"))
assets = importlib.util.module_from_spec(spec)
spec.loader.exec_module(assets)  # its loudness measures: one definition of "loud" for the files and for this
budgets = json.load(open(os.path.join(here, "budgets.json")))
setup = json.load(open(os.path.join(out, "setup.json")))


def lines(name):
    path = os.path.join(out, name)
    return open(path).read().splitlines() if os.path.exists(path) else []


def wav(name, cache={}):
    """A shipped sound as the mixer has it: floats, one channel."""
    if name not in cache:
        found = [os.path.join(d, f) for d, _, fs in os.walk(os.path.join(themes, "themes")) for f in fs if f == name + ".wav"]
        with wave.open(found[0]) as w:
            assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (RATE, 1, 2), found[0]
            cache[name] = [v / 32768 for v in array.array("h", w.readframes(w.getnframes()))]
    return cache[name]


class Recording:
    def __init__(self, n, name="sound"):
        both = array.array("f")
        with open(os.path.join(out, f"{name}-{n}.f32"), "rb") as f:
            both.frombytes(f.read())
        self.heard = both[0::2]
        self.same = self.heard == both[1::2]
        self.left = array.array("d", self.heard)  # what no sound has explained yet
        self.cycles = [tuple(map(int, l.split())) for l in lines(f"{name}-{n}.clock")]
        self.at = [c[1] for c in self.cycles]
        self.first = [c[0] for c in self.cycles]

    def holes(self):
        """[(time, ms, "recorder" or "graph")]: cycles the recorder missed, which say nothing about the sounds, and
        times the graph itself stood still, which are heard as a dropout."""
        found = []
        for a, b in zip(self.cycles, self.cycles[1:]):
            late = b[1] - a[1] - a[2] * 1e6 / RATE
            if len(a) > 3 and b[3] - a[3] > 1:
                found.append((a[1], late / 1000, "recorder"))
            elif abs(late) > 1000:
                found.append((a[1], late / 1000, "graph" if len(a) > 3 else "recorder"))
        return found

    def frame(self, us):
        """The frame the graph gives the output at that time."""
        i = max(0, bisect.bisect_right(self.at, us) - 1)
        frame, at, length = self.cycles[i][:3]
        return frame + min(length, int((us - at) * RATE / 1e6))

    def time(self, frame):
        i = max(0, bisect.bisect_right(self.first, frame) - 1)
        return self.cycles[i][1] + (frame - self.cycles[i][0]) * 1e6 / RATE

    def next_sound(self, start, end):
        """The first frame from `start` on with something in it."""
        i = start
        while i < end:
            block = self.left[i:i + 256]
            if max(block) > FAINT or min(block) < -FAINT:
                for k, v in enumerate(block):
                    if abs(v) > FAINT:
                        return i + k
            i += 256
        return None


def fit(rec, start, parts, until):
    """How far the recording at `start` is from the sum of `parts` (samples, volume) over their first 10 ms, or until
    the next sound may begin: 0 is exact."""
    n = min(480, max(96, until - start), len(rec.left) - start)
    if start < 0 or n < 96:
        return 9.0
    error = power = 0.0
    for i in range(n):
        want = sum(w[i] * v for w, v in parts if i < len(w))
        power += want * want
        error += (rec.left[start + i] - want) ** 2
    return (error / power) ** 0.5 if power else 9.0


def remove(rec, start, w, volume):
    for i in range(min(len(w), len(rec.left) - start)):
        rec.left[start + i] -= w[i] * volume


def locate(rec, plays, reach=RATE // 2):
    """Sets play["heard"], the frame each starts at within `reach` frames, or None."""
    i = 0
    cycle = max(c[2] for c in rec.cycles)
    while i < len(plays):
        p = plays[i]
        begin = rec.frame(p["at"])
        end = min(len(rec.left), begin + reach)
        found = None
        onset = rec.next_sound(max(0, begin - 48), end)
        tries = []
        if onset is not None:
            lead = next((k for k, v in enumerate(p["wav"]) if abs(v * p["volume"]) > FAINT), 0)
            tries = [onset - lead + d for d in (0, -1, 1, -2, 2)]
        # Else at a cycle's start, where the mixer puts a new sound.
        c = bisect.bisect_left(rec.first, begin - 2048)
        tries += [f for f in rec.first[c:c + 600] if begin - 48 <= f < end]
        for start in tries:
            for together in (1, 2, 3):  # asked for within one cycle, they may start as one
                group = plays[i:i + together]
                then = rec.frame(plays[i + together]["at"]) if i + together < len(plays) else start + 480
                if len(group) == together and fit(rec, start, [(g["wav"], g["volume"]) for g in group], then) < 0.08:
                    found = start, group
                    break
            if found:
                break
        if not found:
            p["heard"] = None
            i += 1
            continue
        start, group = found
        # Later than two cycles, and another of the same sound was asked for meanwhile: it is that one's, and this one
        # was lost.
        after = plays[i + len(group)] if i + len(group) < len(plays) else None
        if start - begin > 2 * cycle + 96 and after and after["sound"] == group[-1]["sound"] and rec.frame(after["at"]) <= start:
            p["heard"] = None
            i += 1
            continue
        for g in group:
            g["heard"] = start
            remove(rec, start, g["wav"], g["volume"])
        i += len(group)


def faults(rec, plays):
    """What is left over: [(time, ms, peak dBFS, what it looks like, the sounds playing then)]."""
    found, i, n = [], 0, len(rec.left)
    while True:
        a = rec.next_sound(i, n)
        if a is None:
            return found
        b = a
        while True:  # it ends after 5 ms without more
            c = rec.next_sound(b + 1, min(n, b + 240))
            if c is None:
                break
            b = c
        peak = max(abs(v) for v in rec.left[a:b + 1])
        silent = max(abs(v) for v in rec.heard[a:b + 1]) <= FAINT
        during = sorted({p["sound"] for p in plays if p["heard"] is not None and p["heard"] <= b and p["heard"] + len(p["wav"]) >= a})
        what = "a hole in it" if silent else "not what was asked for"
        found.append((rec.time(a), (b - a + 1) * 1000 / RATE, 20 * __import__("math").log10(peak), what, during))
        i = b + 1


def loudness(rec, start, end):
    """(momentary LUFS, true peak dBTP) of a stretch, None when silent."""
    a = rec.next_sound.__func__(type("R", (), {"left": rec.heard})(), start, end)
    if a is None:
        return None
    samples = [float(v) for v in rec.heard[a:min(end, a + 3 * RATE)]]
    while samples and abs(samples[-1]) < FAINT:
        samples.pop()
    return assets.momentary_max_lufs(samples), assets.true_peak_db(samples)


def med(values):
    return statistics.median(values) if values else None


def show(v, digits=1):
    return "-" if v is None else f"{v:.{digits}f}"


steps, sounds, problems, result = {}, {}, [], {"setup": setup, "runs": []}
for n in range(1, int(setup["times"]) + 1):
    if not os.path.exists(os.path.join(out, f"sound-{n}.f32")):
        problems.append(f"run {n}: no recording")
        continue
    rec = Recording(n)
    if not rec.cycles:
        problems.append(f"run {n}: the recording is empty")
        continue
    holes = rec.holes()
    ranks = [l.split()[0] for l in lines(f"priority-{n}.txt")]
    realtime = len(ranks) >= 3 and all(r in ("RR", "FF") for r in ranks)
    if not realtime:
        problems.append(f"run {n}: the sound threads had no real-time priority: dropouts and underruns are not counted (run.sh says how to get it)")
    files, plays, inputs, frames, loads = {}, [], [], [], []
    for l in lines(f"asked-{n}.txt"):
        f = l.split(" ")
        if f[0] == "load":
            files[int(f[3])] = re.sub(r".*/|\.wav$", "", f[4])
            loads.append(int(f[2]) / 1000)
        elif f[0] == "play":
            sound = files[int(f[3])]
            plays.append({"at": int(f[1]), "gui": int(f[2]) / 1000, "sound": sound, "volume": float(f[4]), "taken": f[5] == "1", "wav": wav(sound)})
        elif f[0] == "input":
            inputs.append((int(f[1]), f[3]))
        elif f[0] == "frame":
            frames.append(int(f[1]))
        elif f[0] == "error":
            problems.append(f"run {n}: {l}")
    other = Recording(n, "other") if os.path.exists(os.path.join(out, f"other-{n}.f32")) else None
    if other and other.cycles:
        # The output changes: each sound goes to one of the two, soon after it was asked for.
        near = 3 * max(c[2] for c in rec.cycles)
        locate(rec, plays, near)
        elsewhere = [p for p in plays if p["heard"] is None]
        locate(other, elsewhere, near)
        for p in elsewhere:
            p["elsewhere"], p["heard"] = p["heard"], None
    else:
        locate(rec, plays)
    marks = [(a, int(b)) for a, b in (l.split() for l in lines(f"marks-{n}.txt"))]
    wants = {l.split()[0]: dict(w.split("=") for w in l.split()[1:]) for l in lines(f"wants-{n}.txt")}
    spans = [(name, at, marks[i + 1][1]) for i, (name, at) in enumerate(marks) if name != "-"]
    for name, at, end in spans:
        step = steps.setdefault(name, {"plays": [], "missing": [], "loud": [], "peak": []})
        mine = [p for p in plays if at <= p["at"] < end]
        for p in mine:
            # From the last thing the hand did; a step begun by a command counts from the command.
            k = bisect.bisect_right(inputs, (p["at"], "~")) - 1
            begun = inputs[k][0] if k >= 0 and inputs[k][0] >= at else at
            p["program"] = (p["at"] - begun) / 1000
            if p["heard"] is not None:
                heard = rec.time(p["heard"])
                p["graph"] = (heard - p["at"]) / 1000
                k = bisect.bisect_right(frames, p["at"])
                if k < len(frames):
                    p["after_frame"] = (heard - frames[k]) / 1000
            elif p.get("elsewhere") is not None:
                p["graph"] = (other.time(p["elsewhere"]) - p["at"]) / 1000
            elif any(who == "recorder" and abs(p["at"] - t) < 200000 for t, _, who in holes):
                p["unseen"] = True
            elif p["taken"] and p["volume"] > 0:
                step["missing"].append(f"run {n}: {p['sound']} {(p['at'] - at) / 1000:.0f} ms into it")
            sounds.setdefault(p["sound"], []).append(p)
        step["plays"] += mine
        step.setdefault("ms", end / 1000 - at / 1000)
        counts = {}
        for p in mine:
            counts[p["sound"]] = counts.get(p["sound"], 0) + 1
        for sound, range_ in wants.get(name, {}).items():
            least, _, most = range_.partition("-")
            got = counts.pop(sound, 0)
            if not int(least) <= got <= int(most or least):
                problems.append(f"run {n}: {name}: {sound} asked for {got} times, not {range_}")
        for sound, got in counts.items():
            if name in wants:
                problems.append(f"run {n}: {name}: {sound} ({got}), which the step does not expect")
        loud = loudness(rec, rec.frame(at), rec.frame(end))
        if loud:
            step["loud"].append(loud[0])
            step["peak"].append(loud[1])
    # Asked for apart, heard as one: twice as loud, and one step less to hear.
    starts = {}
    for p in plays:
        if p["heard"] is not None:
            starts.setdefault(p["heard"], []).append(p)
    stacked = []
    for g in starts.values():  # two different ones together are what was asked for
        for sound in {p["sound"] for p in g}:
            alike = [p for p in g if p["sound"] == sound]
            if len(alike) > 1:
                stacked.append(alike)
    bad = faults(rec, plays)
    def step_at(us):
        return next((name for name, a, b in spans if a <= us < b), "between the steps")
    for g in stacked:
        steps.setdefault(step_at(g[0]["at"]), {"plays": [], "missing": [], "loud": [], "peak": []}).setdefault("stacked", []).append(len(g))
    # What the recorder missed is nobody's fault but its own: the sounds there don't count.
    def blind(a, b):
        return any(who == "recorder" and at - 1000 <= b and a <= at + (ms + cycle_ms * 2) * 1000 for at, ms, who in holes)
    cycle_ms = med([c[2] for c in rec.cycles]) * 1000 / RATE
    unseen = [f for f in bad if blind(f[0] - 60000, f[0] + f[1] * 1000)]
    bad = [f for f in bad if f not in unseen]
    worst = 0
    top = [re.sub(r"\x1b\[[0-9;]*m", "", l).split() for l in lines(f"top-{n}.txt") if "Tick-Tock" in l]
    for t in top:
        # S ID QUANT RATE WAIT BUSY W/Q B/Q ERR ...
        # ERR also counts the cycle a stream starts in; more than that is a stream that ran dry.
        worst = max([worst] + [int(x) for x in t[8:9] if x.isdigit()])
    nodes = [l.split("\t") for l in lines(f"sound-{n}.nodes")]
    states = [(int(a), s) for a, name, s in nodes if name == "Tick-Tock sounds"]
    turned = sum(s == "running" for _, s in states)
    rest = json.loads("\n".join(lines(f"rest-{n}.json")) or "null")
    quiet = next(((a, b) for name, a, b in spans if name == "rest"), None)
    running = None
    if quiet:
        before = [s for a, s in states if a <= quiet[0] + 1e6]
        running = (before[-1] if before else None) == "running" or any(s == "running" for a, s in states if quiet[0] + 1e6 < a < quiet[1])
    result["runs"].append({"faults": bad, "holes": holes, "unseen": len(unseen) + sum("unseen" in p for p in plays), "underruns": worst, "both channels alike": rec.same, "load_ms": sum(loads), "rest": rest, "running at rest": running, "turned on": turned, "plays": len(plays), "realtime": realtime, "path": (lines(f"path-{n}.txt") or ["path ?"])[0][5:],
                           "cycle": med([c[2] for c in rec.cycles])})
    for at, ms, db, what, during in bad if realtime else []:
        problems.append(f"run {n}: {step_at(at)}: {what}, {ms:.1f} ms, {db:.0f} dBFS, while {', '.join(during) or 'nothing'} played")
    for at, ms, who in holes:
        if who == "graph" and realtime:
            problems.append(f"run {n}: {step_at(at)}: the whole graph stood still for {ms:.1f} ms")
    if worst and realtime:
        problems.append(f"run {n}: the stream ran dry {worst} times")
    if running:
        problems.append(f"run {n}: the stream runs while nothing plays")

for name, s in steps.items():
    problems += [f"{name}: never heard: {m}" for m in s["missing"]]
cycle = med([r["cycle"] for r in result["runs"]]) or 0
quantum_ms = cycle * 1000 / RATE
print(f"# {setup['scenario']}: " + ", ".join(f"{k} {v}" for k, v in setup.items() if k != "scenario" and v not in ("0", "")) + f"; a cycle is {quantum_ms:.1f} ms\n")
print("| step | sounds | a second | program ms, median / most | graph ms | after its frame ms | loudest LUFS | true peak dBTP | heard as one |")
print("|---|---|---|---|---|---|---|---|---|")
for name, s in steps.items():
    if name == "rest":
        continue
    ps = s["plays"]
    prog, graph, after = ([p[k] for p in ps if k in p] for k in ("program", "graph", "after_frame"))
    gaps = [b["at"] - a["at"] for a, b in zip(ps, ps[1:]) if 0 < b["at"] - a["at"] < 400000]
    kinds = {}
    for p in ps:
        kinds[p["sound"]] = kinds.get(p["sound"], 0) + 1
    runs = max(1, len(result["runs"]))
    print(f"| {name} | " + ", ".join(f"{k} {v / runs:.3g}" for k, v in kinds.items()) + f" | {show(1e6 / med(gaps) if gaps else None, 0)} | {show(med(prog))} / {show(max(prog, default=None))} | "
          f"{show(med(graph))} / {show(max(graph, default=None))} | {show(med(after))} / {show(max(after, default=None))} | {show(max(s['loud'], default=None))} | {show(max(s['peak'], default=None))} | "
          f"{sum(s.get('stacked', [])) / runs:.3g} |")
print("\n| sound | heard of asked | volume | graph ms, median / most | on the GUI thread ms, median / most | budget |\n|---|---|---|---|---|---|")
for name, ps in sorted(sounds.items()):
    kind = next((k for k, b in budgets.items() if name in b.get("sounds", [])), None)
    limits = budgets[kind]["limits"] if kind else {}
    graph, gui, prog, after = ([p[k] for p in ps if k in p] for k in ("graph", "gui", "program", "after_frame"))
    broken = []
    if "graph_over_quantum" in limits and graph and max(graph) > quantum_ms + limits["graph_over_quantum"]:
        broken.append(f"graph {max(graph):.1f} ms, over a cycle and {limits['graph_over_quantum']}")
    if "gui" in limits and med(gui) > limits["gui"]:
        broken.append(f"GUI thread {med(gui):.2f} ms")
    if "program" in limits and med(prog) > limits["program"]:
        broken.append(f"program {med(prog):.0f} ms")
    if "after_frame" in limits and after and med(after) > limits["after_frame"]:
        broken.append(f"{med(after):.0f} ms after its frame")
    if "before_frame" in limits and after and med(after) < -limits["before_frame"]:
        broken.append(f"{-med(after):.0f} ms before its frame")
    problems += [f"{name}: {b}" for b in broken]
    print(f"| {name} | {sum(p['heard'] is not None or p.get('elsewhere') is not None for p in ps)} of {len(ps)} | {show(med([p['volume'] for p in ps]), 2)} | {show(med(graph))} / {show(max(graph, default=None))} | "
          f"{show(med(gui), 3)} / {show(max(gui), 3)} | {kind or 'none'}: {'; '.join(broken) or 'kept'} |")
for i, r in enumerate(result["runs"], 1):
    print(f"\nRun {i}: {"real-time" if r["realtime"] else "NO REAL-TIME PRIORITY"}, {r['underruns']} underruns, {len(r['faults'])} faults, {sum(h[2] == 'recorder' for h in r['holes'])} gaps of the recorder's own ({r['unseen']} sounds or faults there not counted), the stream turned on {r['turned on']} times for {r['plays']} sounds, the recorder's own path {r['path']}, loading the sounds {r['load_ms']:.1f} ms, the two channels {'alike' if r['both channels alike'] else 'DIFFERENT'}", end="")
    if r["rest"]:
        t = r["rest"]
        own = [x for x in t["threads"] if re.match(r"ticktock-sounds|data-loop|pw-", x["name"])]
        wakeups = sum(x["wakeups"] for x in own) / t["seconds"]
        print(f"; at rest the stream {'RUNS' if r['running at rest'] else 'is off'}, sound threads {wakeups:.1f} wakeups and {sum(x['ms'] for x in own) / t['seconds']:.3f} ms a second,"
              f" the whole program {sum(x['wakeups'] for x in t['threads']) / t['seconds']:.1f} and {sum(x['ms'] for x in t['threads']) / t['seconds']:.2f}", end="")
        if wakeups > budgets["rest"]["limits"]["sound_wakeups_per_second"]:
            problems.append(f"run {i}: the sound threads wake {wakeups:.1f} times a second at rest")
print("\n")
astray = lines("astray.txt")
for a in astray:
    print("ASTRAY", a)
for p in problems:
    print("-", p)
print("\nnothing wrong" if not problems and not astray else f"\n{len(problems)} to look at")
for s in steps.values():
    for p in s["plays"]:
        p.pop("wav", None)
result["steps"], result["problems"], result["astray"] = steps, problems, astray
json.dump(result, open(os.path.join(out, "report.json"), "w"), indent=1)
sys.exit(1 if problems or astray else 0)
