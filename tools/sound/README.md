<!--
SPDX-FileCopyrightText: Tick-Tock contributors
SPDX-License-Identifier: GPL-2.0-or-later
-->

# What does it sound like, and when?

Plays a real program with real input, records what it gives the sound server, and says for every sound it asked for whether it was heard, when, how loud and whole. For every thread that makes something sound. It is silent: the programs run in a headless KWin with a PipeWire of their own, whose outputs are null sinks. The session's own sound is never touched.

```sh
cmake -S tools/sound -B build-sound -G Ninja && cmake --build build-sound       # needs libpipewire and tick-tock-themes' source
sudo prlimit --pid $$ --rtprio=95:95 --nice=31:31                                # real-time priority for this shell only; see below
~/tt-work/dell-slot sh tools/sound/run.sh home <build>/bin build-sound out/before
```

The build has to be configured with `-DBUILD_TESTING=ON`, for the input tool.

| Option | |
|---|---|
| `--times N` | N times, each with a fresh program: its first sound is the first after login (3) |
| `--quantum N` | the graph's cycle: 256 in a call, 1024 by default, 2048 at most |
| `--call` | another app records the microphone and plays (silence) |
| `--share` | another app records the shell's own stream |
| `--switch` | the default output changes every 700 ms; both are recorded |
| `--restart` | the sound server restarts after the program has started |
| `--busy N` | N programs that use the whole processor |
| `--plugin FILE` | another build of `ticktock_sound_pipewire.so`: before and after |
| `--only sweep,reel` | only these parts of a scenario that has parts |

## What it says

| Column | |
|---|---|
| program | from the input reaching the program to it asking for the sound |
| graph | from there to the first sample leaving for the output: at most one cycle, plus what starting the stream takes. A real device adds its own buffer, which this does not see. |
| after its frame | from the first frame after the sound was asked for to the sound; a minus means the sound comes first |
| loudest LUFS, true peak | of the whole step as it was recorded, one channel (BS.1770, as the themes' files are mastered) |
| heard as one | sounds asked for apart that started on the same sample |
| on the GUI thread | how long asking took |

Then, for each run: underruns, faults, how often the stream was turned on, and what the program does at rest. The exit code is 1 when something is to look at. The budgets are in `budgets.json`, PLACEHOLDERS until the maintainer has compared them with what they hear.

## How

- `probe.cpp` is a sound backend that writes down what the program asks for and passes it to the real one (`TICKTOCK_SOUND_PLUGIN`). It also notes the input and the frames.
- `record.cpp` records the null sink. Nothing is resampled on the way, so the recording is exact: `report.py` takes every sound out of it, sample for sample, and whatever is left is a fault.
- Input goes through KWin's fake input protocol, as from a device.

## What gave wrong numbers first

- **Without real-time priority every dropout is the harness's own.** In a real session the sound threads have it; over ssh they may not ask for it. The report says so, and then counts no dropouts.
- **The recorder can miss a cycle itself.** It looks exactly like a lost sound. The recording carries the graph's own cycle count, and sounds in such a gap are not counted.
- **The recorder hears everything a cycle late.** It plays one sample of its own first and takes that time off.
- **A lost tick looks like a late one,** since the next is identical. A sound later than two cycles belongs to the newer tick.

## The scenarios

`home`: the home pie and the A to Z reel (parts: `sweep`, `reel`, `silence`, `choose`, `rest`). `ticks`: a thousand ticks, 45 to 125 ms apart. `controls`: a flip, a dial, the destructive pull. `search`. `notifications`. `timepiece`. `fullscreen`: a pie over a fullscreen program. `hold`: beside a player, and with the output suspended and unplugged just after a sound. `ambiance`: the Table's, with `ambiance.py` for its level, its seam, what it costs over 30 s and which way it played (the shell's sound stream or Qt's media player).

Another one: `scenarios/<name>.sh` with `app`, `ready` and `play`; `mark <step>` before each input and `unmark` after it; `want <step> <sound>=<n>` for what has to be heard there, and `expect` to make sure the program did what the step says.

**Not measured:** what a real sound card adds, and how long it takes to wake after a silence. The overview and the window deck run inside KWin, the Table inside plasmashell; neither plays feedback sounds of its own today.

## Without a sound server, in CI

tick-tock-themes: `host.sound_mixer` (what the stream plays, cycle by cycle), `renderer.feedback_sounds` and `renderer.feedback_backend` (what is asked for, at which volume), and the checks of the files.
