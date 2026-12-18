# Tick-Tock motion studies: handoff brief

The motion studies show every settled shell behavior as a timed, scrubbable animation, per platform and per input. They are the motion reference for the artbook, the case study and the implementation. Open guesses are listed in `guesses.md` beside this file.

- Page: https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj (version 56), offline copy `motion-studies.html`
- Source: `src/` (`src.html` plus `c_*.js` parts; `node build.js` writes the page, with icons from `icons.json`)
- Stills: `stills/<platform>/<input>/<study>-<input>-<ms>.png`, two frames per study and input, full size
- Grounding: artbook edition 4.4 rules and plates, the approved device x input matrix (artbook 1.5), and Stealthx3's rulings of 28 and 29 Nov

## How to read a study

Each study has a stage, a playhead and transport (play, scrub, 1/2 and 1/4 speed, frame stepping), a beat lane, a timing table and notes. The timing table tags each row with its source: a rule number, an artbook page, a dated decision, or **guess**. On platforms with more than one input, an input switch redraws the pointer and the input strip names what each input does for the event at the playhead. The Input map table lists every event for every input of that platform.

## Platforms and inputs

| Platform | Inputs | Studies |
|---|---|---|
| Desktop | Mouse + keyboard, Trackpad, Touch screen, Gamepad | 48 |
| Handheld PC | Built-in controls, Touch screen, Trackpads | 49 (desktop replays, the letterbox arc, View and the notification pie) |
| Tablet | Touch screen, Pen, Folio touchpad + keys | 49 (desktop replays, plus the pen through a tool pie) |
| TV / HTPC (no pointer remote) | TV remote, Gamepad | 14 (centred home and context pies, fullscreen apps, app overview, All apps reel, letterbox arc, controls) |
| TV + pointer remote | Pointer remote | 38 (desktop replays, letterbox arc) |
| Phone | Touch screen | 10 |
| Watch | Crown or bezel, Touch + tilt | 6 |
| XR | Gaze + buttons, Controller ray, Controller stick | 15 |

Replays reuse the desktop drawing with that platform's input bindings. Bindings derive from the desktop columns: handheld from the gamepad, touch and trackpad columns (Guide becomes the Steam button; keyboard and multi-finger steps fall back to buttons); tablet pen from the mouse column (barrel button for right-click; keys and wheel fall back to fingers); TV remote from the gamepad column and pointer remote from the mouse column. Without a pointer remote the TV opens every app borderless and fullscreen and opens the home and context pies in the centre of the screen, except where a pie states otherwise (Stealthx3, 29 Nov), so only the controls and a notification are replayed there; with a pointer remote it behaves like a desktop and gets the full set of replays. The pointer-remote set leaves out the keyboard study and the Timepiece placement (clock and tray app fans), dodge and bead studies, which assume a desktop of windows.

## Timing

All shell timings play at double the authored values (Stealthx3, 29 Nov: the half-speed look is the default). The page authors at 1x and multiplies by 2.

| Element | Authored | Shown |
|---|---|---|
| Bloom out of the hub (Ember), 55% to 100%, ease-out | 140 ms | 280 ms |
| Close (bloom in reverse) | 110 ms (guess) | 220 ms |
| Aimed slice fill / drain | 60 / 90 ms (guess) | 120 / 180 ms |
| Rim flash on a slice crossing | 160 ms (guess) | 320 ms |
| Notification bead fade at the recall button | 160 ms | 320 ms |

Every animated effect gets its own speed setting plus an All effects master (shell settings list).

## Motion rulings shown in the studies

**The pie**
- A pie cancels three ways (Stealthx3, 29 Nov): back to the hub and let go, Esc, or a right-click or its equivalent on the input (two-finger tap, press and hold on touch as a guess, pen barrel button, B, Back). Lifting or clicking away from the pie chooses the slice under the line; it never cancels.
- Slice targets extend invisibly to the edge of the screen (Stealthx3, 29 Nov): each slice's wedge runs from the hub to the screen edge; only the hub is a dead zone. Study "Targets reach the screen edge" shows them dashed.
- Picking a non-control slice closes the pie. Control slices (dial, detent, flip, color wheel, pull, reel, hub pad) keep it open.
- A control opened from a slice takes the pie's place as its own pie and resets held input; the orbiting Back bead restores the previous pie.
- The aim hand follows the pointer smoothly in the default look; themes may change it.
- Releasing a context summon in the hub without reaching a slice leaves the pie open, for every input.
- Desktop and TV with any pointing device open submenus as node chains; stick, D-pad and touch use child rings.
- More than eight slices switch to an A to Z reel; selecting the reel's hub picks the name under the marker.
- An action that one target can't do stays in its slot, dimmed; the ring closes up only between kinds of target (a file, a link, an image each have their own ring with no empty slots) (Stealthx3, 29 Nov). A dimmed slice takes no aim highlight and a click on it does nothing (guess).

**Controllers**
- Hold Guide 2 s for home and Menu 2 s for a context pie, on every controller including XR. There is no keep-holding stroke: the pie stays open until A or B.
- Dials turn by rotating the left stick, or step one tick with D-pad left and right. Controllers skip the dial's grip steps.

**Context pies**
- Over content that must stay visible (thumbnails, file and folder icons, text selections, links) the context pie is a hollow ring: the same overall size as a regular pie, a band about a quarter of the radius deep. Its aim hand is a thin amber line from the home dot ending in a nub past the outer rim.
- Window pie: a full pie with the window title in the hub; clockwise from 12: Maximize, Keep on top, Tile right, Move to…, Close, Minimize, Tile left, New window.
- Pull past the rim vibrates faster nearer the notch, clicks into place with one strong haptic click, holds still when locked, and resumes if dragged back out.

**The dial**
- Volume and seek are one control and behave exactly the same (Stealthx3, 29 Nov): wheel notch or D-pad press = one tick, the left stick rotates it, the slider handle in the hub drags along its bar, a press on the surface outside the hub turns it by the angle swept, Back on the rim. Only the bound value, the step (2% or 10 s) and what the hub shows change. The seek context adds chapter marks and a preview frame; the bumper jump was removed.

**Video**
- The video pie is the letterbox arc: a wide shallow arc in the black bar below the picture, with name, time, progress and the aimed slice in the top bar. Playback continues under it.

**The Timepiece**
- The clock-launched home fan sits on the top edge of the bands, with the clock and core pills over its base; corners take quarter fans. The aimed item's name sits on a plate just past the fan's apex in every placement.
- Dodge: placements are checked nearest first round the edges (clockwise first on a tie; order and pace are guesses). A placement counts only if it covers no window; the stack rotates round a corner only into an open side; with every placement covered it folds into the bead.
- Opening the bead: a click expands it where the bead sits (turned 90° on a side edge), in the layout of the zone the bead sits in: aligned near either end of an edge, centered near the middle; the clock stays on the bead's spot, and its fans are quarter fans only in a real corner (maintainer, 2026-12-18; it was always the centered layout). Left alone with no free placement it re-beads after a delay (6 s shown, guess). If a placement frees, it dodges there.
- As soon as the default spot (centered bottom) is free, The Timepiece returns there on its own, from any placement, the open bead or the bead.
- Tray app pies follow the status and Tray fan placement rules (Stealthx3, 29 Nov): each radiates from its icon and rests on the inner edge of The Timepiece in every placement, a half circle centered on an edge, a quarter fan in a corner, opening away from a side edge.
- The sliver is only for a single maximized window playing media; fullscreen keeps The Timepiece fully behind.

**Notifications**
- Arrive, run down an amber timer, fold into a bead and dock; the bead fades on reaching the recall button. A download uses the same timer; its progress is the bead filling like glass in the app color.

**Window overview**
- The Exposé overview is the only way to move between windows and apps (the switcher pie is gone). Studies cover opening, Alt+Tab, opening from The Timepiece with type-to-filter and regrouping, spreading a group, and Custom-mode drag.

## Platform specifics

- **Phone**: no system time or status bar; The Timepiece's clock and its own indicators (Wi-Fi, battery) replace them. With an app open The Timepiece is a faded bead above the gesture bar; the first tap wakes it and expands it in place, and left alone it folds back after a delay (guess). No clock-only Timepiece layout on any form factor. Also: edge fan with child ring and apex name plate; one stroke from the clock (lifting outside closes); press and hold a photo opens a hollow image pie; notifications dock into The Timepiece above the gesture bar (placement is a guess); the status fan opens a volume dial; window overview as a row of app cards (layout is a guess).
- **Watch**: the pie opens with a tap at the dial's centre (stays open) or a press at the centre pulled outward (single stroke), and grows out of the dial's centre from a point (Stealthx3, 29 Nov); the crown then aims and its press chooses; a notification's context pie (six slices, guessed); notifications dock to a recall dot at 12 (guess); the crown turns a timer dial in detents.
- **XR**: window clusters (snap edge to edge into a flat cluster with a cluster bar, bend a seam into a hinge and move the bent cluster, pull a window out past 15 cm), pinboards (pin and tile on a board, focus stepping, resize a board with its desktop, step the board to the next desktop), the quick pie anchored to the controller (hold the stick; the pie rides on the controller; tilt aims, letting go chooses); dwell with gaze, zoom by distance; home pie with a child ring for gaze and stick and a node chain for the ray; hold Menu 2 s on a window for the window pie; notifications dock into the floating Timepiece; status pie and volume dial (ray grab is a guess); window overview as groups on an arc around the wearer (layout is a guess).

## Added in version 40

- **Typing searches** (desktop, replayed on handheld and tablet): the first key turns the hub into a search field and the slices into results; each key narrows them and the ring closes up; the best match is pre-aimed and Enter opens it (rule 2.35; motion and pre-aim are guesses).
- **Phone**: Share to a contact (Share has more than eight targets, so it opens as a reel in the image pie's place; flick, tap a letter, tap the hub); press and hold a word (hollow text ring; Cut and Paste stay in place, dimmed, on a read-only message); the recall list (beads at the left edge, pills across the screen: guess).
- **Watch**: Settings opens in place (no room outside the face for a child ring: guess) and Do not disturb flips with the pie staying open; the recall list scrolled by the crown.
- **XR**: the cluster pie from ⋯ on the cluster bar, opening with Flatten aimed, straightens every hinge (plate xs9); resizing inside a cluster snaps level with a seam and lights a horizontal hinge line (plate xs5).
- **TV without a pointer remote**: the window overview as a row of app cards (guess), and All apps as a reel on the D-pad (held right repeats, down jumps a letter: guesses).
- **Handheld PC**: a short press of View opens the overview and a hold opens the widget overlay (hold time a guess); holding Menu 2 s over a showing notification opens its fan on top of the pill.
- **Tablet**: a drawing app's tool pie held open by a thumb lets the pen through (rule 1.11 exception); sliding the thumb to Eraser and lifting chooses it.

## Open items

- `guesses.md` lists every timing, look and input mapping tagged as a guess, per study.
- The artbook still states the Ember bloom at 140 ms (p. 26); the shown default is 280 ms.
- TV remote keeping hold-OK-to-aim is an open guess.

## Added in version 44
- **Beyond the drawn pie** (Stealthx3, 29 Nov: slice targets run invisibly to the screen edge). Dashed wedges show the invisible targets in these studies only.
  - *Flick far out and let go* (desktop, replayed on handheld, tablet and TV with a pointer remote): a flick that overshoots by a whole screen still chooses the slice under the line.
  - *A hollow ring: the opening and the edge* (context pies): the opening round the photo is the hub, so nothing is aimed there; far out at the top edge still aims Open.
  - *The whole screen aims* (phone): the thumb roams the left edge, right edge and top; only the angle from the clock counts.
  - Existing: *Targets reach the screen edge* and *Cancel: back to the hub, Esc or right-click*.
- *Actions a target can't do dim in place* (was *Missing actions close the ring*) and the phone *Press and hold a word* now keep Cut and Paste in their slots, dimmed.

## Added in version 45
- **Phone child rings: lift, then tap** (Stealthx3, 29 Nov). No stroke carries on past the rim into a child ring. Lifting on a slice with a submenu opens its child ring and the pie waits; a second touch anywhere outside the hub picks in that ring by direction. *Edge fan and child ring* is reworked (Settings, then a tap high on the screen toward Wi-Fi, with the ring's invisible targets dashed); *One stroke from the clock* notes the rule. Guess: directions past either end of the child ring pick the nearest end item.

## Added in version 46
- **Timepiece pies placed as on the desktop** (Stealthx3, 29 Nov). Phone home fans (*Edge fan and child ring*, *One stroke from the clock*, *Window overview*, *App open: the faded bead*, *The whole screen aims*) now radiate from the clock and rest on the top edge of the bands, with the clock drawn over the base. The phone status fan radiates from the status band, and its volume dial stays in place, cut off at the bands' top edge; it is no longer centered on the screen. The XR status pie is a fan from the floating Timepiece's status band in the same way; it is no longer a full ring above it. The TV keeps centered pies when there is no pointer remote (Stealthx3's TV rule), and the XR home pie studies still show the summoned pie in the room.
- **Watch face** (Stealthx3, 29 Nov): status indicators and tray apps sit in the battery window above the center. The notification recall button and the task switcher are complications spaced wide apart. Stealthx3 (16:41 UTC): both sit under the center, recall on the left and the task switcher on the right (exact spots: guess). This replaces the recall dot at 12.
- **Watch notifications are full screen** (Stealthx3, 29 Nov): a large bead and pill take over the face behind a dark layer, then retreat, shrinking, and fade into the recall complication, as on the desktop. *The recall list* opens from the recall complication.

## Version 47
- Watch complications moved under the center (Stealthx3, 29 Nov).
- Rule numbers follow artbook 5.5/5.6: the old 1.12 to 1.19 are now 1.13 to 1.20 (zoom is 1.15, XR zoom-as-distance is 1.16).

## Version 48
- Watch (Stealthx3, 29 Nov, 16:46 UTC): no task switcher button on the face. The notification recall is the only complication, centered in the lower area of the dial. The watch has no task switcher at all (Stealthx3, 16:48 UTC): no button and no slice; the watch home pie keeps Workout.

## Version 50
- **Clock-launched pies have no hub** (Stealthx3, 29 Nov, 16:55 UTC): the clock takes the hub's place. The fan's glass starts just outside the clock, and back on the clock is the hub. This applies to every clock fan: desktop and its four other placements (replayed on handheld, tablet and TV with a pointer remote), and the phone home fans. Status and tray pies keep their hub.

## Version 51
- Touch cancel by press and hold is confirmed (Stealthx3, 29 Nov); the guess tags are gone.
- Node-chain study: desktop and laptop touch screens ship in release 1 and use node chains, as tablets do (node chains on touch: guess).
- TV with a pointer remote: when the remote goes idle, windows stay as they are until a D-pad remote or controller is used, then every app goes borderless fullscreen and pies open centered (noted in the platform intro).

## Version 52
- **Watch recall list = the bead ring** (direction A, picked by Stealthx3, 29 Nov; plate `watch-recall/wr1-ring.png`). A tap on the recall complication sends one bead per notification up along a dotted path onto the rim. The aimed bead grows with an amber ring and its pill fills the center (title, message, app and age). The crown, one detent per bead, or a finger sliding along the rim steps between beads; a tap on the center opens. Clear all and Do not disturb sit as two large slots in the bottom gap; Clear all sends every bead back into recall.
- Guesses carried from the plate: the newest bead sits at 7:30, next to recall, and the rest follow clockwise; Clear all and Do not disturb in the bottom gap; more than eight notifications group by app (not drawn).

## Version 53
- **Esc in a submenu goes back one level** (Stealthx3, 29 Nov, 17:27 UTC). Inside a submenu, Esc, B, right-click or the input's equivalent go back one level, and only at the top level do they close the pie. New study *Esc in a submenu: back one level*: Home › Settings › Sound, then Esc three times (Sound folds and Settings regrows, then back to Home, then the pie closes). The regrow motion reuses Back on a node (guess).
- No earlier study showed Esc closing a submenu in one step. Wording updated in the cancel study (applies at the top level), the node-chain notes (Esc or right-click goes back a level) and the color wheel (Back or Esc returns to the drawing pie).

## Version 54
Stealthx3's review answers (29 Nov, 17:28 to 17:31 UTC) and the cross-check wording fixes:
- **No sideways hub stroke**: the Table study "A sideways stroke on the hub" is removed.
- **Video arc**: the first slice is Play/Pause, not Resume.
- **Controllers where Guide is reserved or missing**: holding View and Menu together for 2 s opens home. XR studies (Steam Frame) show View and Menu; other gamepad cells add the alternative.
- **Pointerless home over a fullscreen app**: The Timepiece shows only while home is open (TV overview study).
- **XR**: a room window gets the distance window pie (Bring closer, Push away, Resize, Curve, Close, Pin to wall, Follow me, Side by side); pinboard windows keep the standard pie. The status pie is the desktop one with Night light swapped for Passthrough; Recenter lives in the room's context pie. The window overview shows the whole room grouped by pinboard; only Alt+Tab is scoped to a pinboard.
- **Phones get six slices per pie**: the image pie, the share reel's image pie and the text ring now have six slices (which two drop: guess). The home fans keep eight until the open card on which home slices move is answered.
- **Widget overlay**: where the summon is already a hold (View), holding 2 s longer spreads it to every screen (row in the handheld View study).
- **Handheld trackpads** use child rings, as the sticks do (already so; now cited). The Esc-in-a-submenu study is left out on handhelds.
- Wording: header cites artbook edition 5.9; "The eight controls" is now "The seven controls"; the desktop status pie now has the artbook's eight slices (Wi-Fi, Bluetooth, Brightness, Volume, Do not disturb, Night light, Battery, Tray apps).

## Version 56
- **Phone home pie** (Stealthx3, 29 Nov 17:33 UTC): Apps, Windows, Context, Table, Settings, Music. Favorites is the first child of Apps and Power actions moves into Settings. From the clock it is a fan of six slices left to right (plate phone-six p6-3); every phone home study now uses it. A full six-slice ring on a phone is the turned hexagon, slots at 1, 3, 5, 7, 9 and 11 o'clock (Stealthx3, 29 Nov), so Context keeps 3; no full phone home ring is drawn in the studies.
- **Video arc order** (Stealthx3, 29 Nov): left to right as the plates draw it, Exit, Info, Subtitles, Back 10 s, Play/Pause, Skip 10 s, Audio, Picture. Play/Pause starts aimed (guess), so the video study steps left twice to reach Subtitles. Next is gone; Back 10 s is new.
- The phone image and text pies still show the version 54 placeholder cuts until the artbook's six-slice cuts are approved.
