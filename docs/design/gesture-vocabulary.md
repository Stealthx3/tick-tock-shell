# Tick-Tock gesture vocabulary

**Approved by the maintainer on 30 December 2026, with all six answers below as proposed (drafted 23 December 2026).
Work on it started on 31 December 2026, with touch gestures on the Steam Deck first.**

This is the first part of release 1.5. It names the gestures every device shares and gives each timing one home.
Devices still differ in how a gesture is made; the matrix still decides what it does. Nothing here changes which
gesture opens, aims, selects or goes back in the approved device and input matrix.

It builds on artbook rules 1.8 to 1.12, 1.15, 2.17, 2.18 and 5.7, the device and input matrix (revision 95) and
`tick-tock-input`'s matrix data (format 15).

## Decisions (approved 30 December 2026)

| # | Question | Answer |
|---|---|---|
| 1 | Are the gestures below the full set? | Yes, with no double tap: recognising one would delay every single tap |
| 2 | One press and hold for every pointer, pen and finger? | Yes: 500 ms within 12 px |
| 3 | Does moving The Timepiece keep its longer hold? | Yes: 600 ms, as artbook plate p. 92 draws it, under its own name |
| 4 | Does holding Wi-Fi, Bluetooth or Night light to open its list use the shared 500 ms? | Yes; today it borrows the 600 ms |
| 5 | Does a held Meta+Space (overlay on every screen) use the shared 500 ms? | Yes; today it is a 400 ms placeholder |
| 6 | Are dwell and switch access built in release 1.5? | No: their names are reserved, and they stay in release 2 |

## The gestures

| Gesture | Meaning | Carries |
|---|---|---|
| `press`, `release` | A button, key, tip or finger goes down or up. Passed on at once, never held back | Which one, where |
| `move` | The pointer, pen or finger moves | Where |
| `tap` | Down and up again, before the hold time and within the hold distance | Which one, where |
| `hold` | Down for the hold time without leaving the hold distance | Which one, where |
| `stroke` | Down, moved past the hold distance, and up | Direction, distance |
| `flick` | A stroke still moving fast when let go | Direction, speed |
| `drag` | Moving while down, reported as it happens | Distance so far |
| `scroll` | Wheel or two-finger scroll | Notches, or pixels where the device gives them |
| `pinch` | Two or more fingers closing or opening | Notches, number of fingers |
| `twist` | Two fingers turning | Degrees, clockwise positive |
| `point` | A direction with no position: a stick now, gyro or gaze later | Angle, tilt |
| `pull` | An analog trigger | 0 to 1 |
| `modifier-tap` | Meta or Alt pressed and let go alone | Which one |
| `chord` | Keys or buttons together, such as Ctrl+plus, or View with Menu | Which ones |
| `dwell`, `switch` | Reserved for accessibility | To be defined in release 2 |

## Rules

1. **Presses are never delayed.** `press`, `release` and `move` go through at once. A recogniser adds `tap`, `hold` or
   `stroke` beside them and never swallows the release that ends a held summon.
2. **Movement alone never chooses** (the pie navigation rule, 1 December). A `stroke` or `flick` chooses only through
   its release on a slice, exactly as today. Pull slices stay the exception.
3. **One press, one result.** A press ends as a `tap`, a `hold` or a `stroke`, never two of them. A `hold` that then
   moves goes on as a `drag`, so hold, drag and lift on a slice still chooses it.
4. **A lost press is cancelled.** If the window hides, the input is taken away or a second finger lands, the first
   press ends with no gesture and chooses nothing.
5. **Holds are judged by the events' own times,** not by when a timer runs, so a busy computer cannot turn a tap into
   a hold.
6. **Global triggers stay in KWin** (Meta, Alt, the four-finger pinch, title bars). Tick-Tock's recognisers see input
   only over Tick-Tock's own surfaces.

## Timings and distances

Values marked *guess* have no source in the design documents. The approved answers settle the hold times; the other
*guess* values stay placeholders until a real device checks them.

| Name | Value | Today |
|---|---|---|
| Press and hold | 500 ms, 12 px (*guess*) | The same in the matrix, context pies' title bar and the Table's widgets; notifications write 500 ms themselves |
| Hold to move The Timepiece | 600 ms | 600 ms (plate p. 92) |
| Hold for a slice's list (Wi-Fi, Bluetooth, Night light) | 500 ms (*guess*) | 600 ms, in the Timepiece |
| Held Meta+Space | 500 ms (*guess*) | 400 ms placeholder, in the Table |
| Controller summon (Guide, Menu, or View with Menu) | 2 s | 2 s in the draft row; nothing reads a controller yet |
| Overlay to every screen, when the summon is already a hold | 2 s more | 2 s more (rule 5.7) |
| Flick speed | 600 px/s (*guess*) | 600 px/s placeholder, for the Timepiece's bead |
| Pinch, one zoom notch | 12% | 12% placeholder, after the motion studies' notch |
| Twist or zoom, whichever comes first over a control | 8° or 6% (*guess*) | The same, placeholder |
| Stick counts as centered below | 15% tilt (*guess*) | The same, placeholder |
| Trigger counts as pressed past | Half its travel (*guess*) | The same, placeholder |

## What the controller adds

The matrix already sets these; this gives them gesture names.

| Action | Gesture |
|---|---|
| Home | `hold` Guide for 2 s; the chord View with Menu for 2 s where Guide is reserved or missing |
| Context | `hold` Menu for 2 s |
| Aim | `point` with the left stick, or `press` on the D-pad to step |
| Select | A, on its `release`, only if it was pressed with the pie open |
| Back | `press` B |
| Zoom, and pull past the rim | `pull` on the triggers; the right one pulls when a pull slice is aimed |

Open: letting the stick spring back to center must neither choose nor lose the aimed slice before A is pressed. The
design documents do not say how long the aim lasts; the proposal is until another slice is aimed or the pie closes.

## Next

- The gestures become matrix format 16 or later. The December 4 evaluation says format 10, but the project has since
  reached 15.
- The device and input matrix and the artbook take over the approved values, and this draft gives way to them.
- Shared timings then replace the local ones in the Timepiece, the Table and notifications. Context pies already read
  the matrix.
