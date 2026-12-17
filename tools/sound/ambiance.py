# SPDX-FileCopyrightText: Tick-Tock contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""ambiance.py <out dir> <tick-tock-themes source>: the ambiance's level, whether its loop has a seam, what it costs."""
import array, json, os, sys, wave
out, themes = sys.argv[1], sys.argv[2]
both = array.array("f")
with open(os.path.join(out, "sound-1.f32"), "rb") as f:
    both.frombytes(f.read())
heard = both[0::2]
with wave.open(os.path.join(themes, "themes/ember/sounds/warm-room-tone.wav")) as w:
    loop = [v / 32768 for v in array.array("h", w.readframes(w.getnframes()))]
n, r = len(loop), 48000
start = len(heard) - 13 * r  # faded in by then
peak = max(abs(v) for v in heard[start:])
print(f"loop {n / r:.2f} s; peak heard {peak:.4f}, the file's {max(map(abs, loop)):.4f}")
# Where in the loop it is, then whether every sample after that is the loop's.
# One channel spread over two may be given to each 3 dB lower.
gain = min((1.0, 0.5 ** 0.5), key=lambda g: abs(peak - g * max(map(abs, loop))))
print(f"played at {gain:.3f} of the file in each channel")
loop = [v * gain for v in loop]
best = min(range(0, n, 1), key=lambda o: sum(abs(heard[start + k * 97] - loop[(o + k * 97) % n]) for k in range(12)))
bad = [i for i in range(12 * r) if abs(heard[start + i] - loop[(best + i) % n]) > 2e-4]
seams = [i for i in range(12 * r) if (best + i) % n == 0]
print(f"{len(seams)} seams in 12 s; {len(bad)} samples that are not the loop's" + (f", the first {bad[0] / r * 1000:.1f} ms in (seams at {[round(s / r * 1000) for s in seams]} ms)" if bad else ""))
silent = run = 0
for v in heard[start:start + 12 * r]:
    run = run + 1 if abs(v) < 1e-5 else 0
    silent = max(silent, run)
print(f"longest silence {silent / r * 1000:.1f} ms")
asked = open(os.path.join(out, "asked-1.txt")).read().split("\n") if os.path.exists(os.path.join(out, "asked-1.txt")) else []
loops = [l for l in asked if l.startswith("loop ") and not l.endswith(" -1")]
print("played through " + ("the shell's sound stream (a loop in the sound backend)" if loops else "Qt's media player"))
rest = json.load(open(os.path.join(out, "rest-1.json")))
t, s = rest["threads"], rest["seconds"]
print(f"all day: {sum(x['ms'] for x in t) / s:.2f} ms of processor and {sum(x['wakeups'] for x in t) / s:.0f} wakeups a second, " + ", ".join(
    f"{x['name']} {x['wakeups'] / s:.0f}" for x in sorted(t, key=lambda x: -x["wakeups"])[:5]))
