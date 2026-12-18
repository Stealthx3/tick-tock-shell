<!--
SPDX-FileCopyrightText: Tick-Tock contributors
SPDX-License-Identifier: GPL-2.0-or-later
-->

# How smooth is it?

Plays an animation on the real program, with real input, at 120 Hz on the GPU, and says what each thread did for each frame. For every thread that changes how something moves; run it on the Dell, through `dell-slot`.

```sh
cmake -S tools/smoothness -B build-probe -G Ninja && cmake --build build-probe        # the probe; needs Qt's private headers
~/tt-work/dell-slot sh tools/smoothness/run.sh home <build>/bin build-probe/ttframes.so out/before
```

Build the shell as it is packaged (`-DCMAKE_BUILD_TYPE=RelWithDebInfo`): a debug build is several times slower.

| Option | |
|---|---|
| `--times N` | play it N times, each with a fresh program (3) |
| `--only reel-zoom,pie-zoom` | only these animations (the ways there are always played) |
| `--size 1920x1080 --scale 1` | the screen (3440x1440 at 1.25, the maintainer's main one) |
| `--nodes` | count what is built again in each frame instead of timing it |

## What it says

| Column | |
|---|---|
| first | from the input reaching the program to its first frame |
| length, frames | from the first frame to the last |
| gap | the longest time between two frames while something was being worked out (worst run in brackets). A picture that stood still with nothing to do is no gap. |
| dropped | frames missing at 120 Hz in such gaps |
| GUI/frame | processor time of the GUI thread per frame, median / most |
| draw/frame | sync and render on the render thread per frame, median / most |
| GUI held | the longest the GUI thread did not get back to its events. An animation that isn't an Animator or a shader stands still that long. |
| budget | `budgets.json`: "direct" follows the hand, "opening" appears after a press, "leaving" goes away, "moving" goes somewhere by itself, "resting" should draw nothing. The exit code is 1 when one is broken. |

The budgets are PLACEHOLDERS until the maintainer has compared them with what they feel.

## How

- `ttframes.cpp` is preloaded into the program and changes nothing in it. It listens to each window's scene graph signals, and takes the GUI thread as idle only in its event loop's own wait.
- `session.sh` gives KWin's headless output a mode of 120 Hz (KWin 6.7 and later; before that it stays at 60, and `screen.txt` says so).
- Loops that run only when nothing else wants the processor hold its clock up: otherwise the governor drops it between two animations and the same work reads up to three times longer.
- KWin's Scale effect is switched off, in the headless KWin's own `kwinrc` only. It is on by default and animates every window and layer surface that opens or closes, so its motion and its frames mix with ours. `session.sh` asks KWin whether it is loaded and gives no numbers if it is; `effects.txt` lists the effects that are. Numbers from before 2026-12-18 were measured with it on: don't compare openings and closings across that date.
- Input goes through KWin's fake input protocol, as from a device.

## The scenarios

`home`: the home pie, a submenu, the A to Z reel, the search. `timepiece`: the Timepiece at rest, the pointer over it, a status pie, its move (`TT_FACE=classic` for the other face). `notifications`: two arrive, their arcs run, one is withdrawn.

## Another program, another animation

Add `scenarios/<name>.sh`: `app`, `ready` and `play`, with `mark <animation>` before each input and `unmark` after it, and `expect` to make sure the program did it: a scenario that lost its way gives no numbers. Put the animation's name under its kind in `budgets.json`.

## Without a GPU, in CI

`tick-tock-shell.integration.steady-motion` (`tests/rebuildwatch.h`) counts what is built again per frame on Qt's null backend, the same on a slow machine as on a fast one.
