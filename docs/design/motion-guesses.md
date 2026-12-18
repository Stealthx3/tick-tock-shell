# Motion studies: open guesses

Every timing, look or input mapping below is a placeholder for review. Rows marked as rules or decisions in the studies are not listed. Durations are the authored values; the page plays them doubled (default speed).

## Timing and look guesses (original studies)

### Desktop

**Aim: slice, hub, hand and tick** (aim)

- Previous slice and hub text drain back (90 ms); guess

**Choose in one stroke** (select)

- Release: the chosen slice flashes light and steps 8 px outward (90 ms); guess
- The other slices and the hub fade (90 ms); guess
- The pie shrinks back toward the hub and fades: the bloom in reverse (110 ms); guess

**Release in the hub: the pie stays open** (hubrelease)

- The hub ring glows once, so the release reads as “still open”, not as a cancel (160 ms); guess
- Click on Rename: it flashes and the pie folds away, as in a one-stroke choice (200 ms); guess

**Cancel: back to the hub, Esc or right-click** (cancel)

- Previous slice and hub text drain back (90 ms); guess

**Home and context swap in place** (swap)

- Click Context: the home slices fold back into the hub; the disc and hub stay put (90 ms); rule 1.5 (motion: guess)
- Over the file the context pie is a hollow ring: the hub opens into a viewport and the band thins to a quarter of the radius, at the same overall size (270 ms); rule 2.32, 29 Nov (motion: guess)
- Hub press: the hub darkens and sinks to 95% (60 ms); guess
- Release on the hub: an amber ring tightens onto the hub rim (160 ms); rule 1.4 (look: guess)

**Submenus as a chain of nodes** (chain)

- Crossing the commit distance (rim + 60 px) opens the submenu; rule 1.9 (distance: guess)
- Back: click a node; the later pies fold into their centers and the links retract toward it (200 ms); p. 20 (motion: guess)
- The clicked node regrows into its pie in place (140 ms); guess

**Esc in a submenu: back one level** (escback)

- The parent node regrows into its pie in place (140 ms); guess

**Edge fan at a screen edge** (edge)

- The fan blooms out of the hub like the round pie, and its arc opens from straight up to a half circle at the same time (140 ms); rule 1.6; Ember bloom (arc: guess)

**Pie zoom** (zoom)

- Each wheel notch scales the whole pie by 12% around its hub (120 ms); rule 1.15 (step: guess)
- Notches that arrive mid-step add up smoothly; nothing snaps (120 ms); guess

**Dial: volume** (dial)

- Back orbits out from the chosen slice to its place just outside the rim (220 ms); rule 2.7 (path: guess)
- Turning ratio: one tick mark (6°) per step; a haptic tick per step; guess
- Back: the dial folds into the hub and the pie’s slices bloom back (180 ms); rule 2.7 (motion: guess)

**Dial: seek** (seek)

- Turning ratio: one tick mark (6°) per step; a haptic tick per step; guess
- Back: the dial folds into the hub and the video pie returns (180 ms); rule 2.7 (motion: guess)

**Detent dial** (detent)

- The amber arc snaps to each detent with a slight overshoot and a click (120 ms); rule 2.11 (motion: guess)

**Flip slices** (flip)

- Click: the slice turns over on its own center line like a card; the state swaps at the halfway point (180 ms); rule 2.12 (motion: guess)
- Aiming only outlines a flip slice, so its on or off color stays readable (60 ms); guess

**Color wheel** (color)

- The knob follows the pen around the ring with a 25 ms lag; the hub color follows the knob (25 ms); rule 2.13 (lag: guess)

**Pull past the rim** (pull)

- Let go early: the slice springs back to the rim and nothing happens (180 ms); rule 2.14 (motion: guess)
- Vibration builds with the pull: pulses come faster and stronger the closer the slice gets to the notch (from one every 120 ms at the rim to one every 24 ms near the notch), and the stretched slice trembles with them; decided 29 Nov (rates: guess)
- Past the notch it clicks into place: the slice snaps a little beyond it and settles back, the notch flashes, and one strong haptic click fires in a brief gap in the buzz (140 ms); decided 29 Nov (timing: guess)
- Dragged back out past the notch (25 px of give), it unlocks and the vibration resumes at the strength for that distance; decided 29 Nov (give: guess)

**Reel** (reel)

- A flick spins the reel along the rim with momentum that decays (time constant 380 ms) (1500 ms); rule 2.15 (physics: guess)
- Tapping a letter on the inner ring spins the reel straight to it (320 ms); rule 2.15 (motion: guess)
- The reel folds back into its hub once the name is chosen (220 ms); guess

**Hub pad** (pad)

- Clicking a preset slice flashes it and glides the dot to the preset’s spot (220 ms); rule 2.16 (motion: guess)
- The screen tint behind follows the values live; guess

**From the keyboard** (keys)

- Opened from the keyboard, each slice’s key combination appears outside its rim, one after another clockwise (240 ms); rule 2.35 (stagger: guess)

**Hollow ring over a thumbnail** (hollow)

- The photo lifts slightly and the rest of the grid dims (140 ms); guess
- Favorite flashes, the ring closes and a small heart settles on the photo (200 ms); decided 29 Nov (heart: guess)

**Check items: click or stroke** (checks)

- The close waits for the flip to finish, so the new state is seen (110 ms); guess

**The themed list** (list)

- The list unfolds downward from the pointer, from 92% height, fading in (140 ms); rule 2.40 (motion: guess)
- Rows arrive top to bottom, 12 ms apart, each sliding down 6 px (232 ms); guess
- Click: the row flashes and the list folds back up into the pointer (200 ms); decided 29 Nov (motion: guess)

**Actions a target can’t do dim in place** (closering)

- A dimmed slice takes no aim highlight or tick, and a click on it does nothing; the pie stays open; guess

**The clock opens the home pie** (clock)

- The aimed slice’s name sits on a plate just past the fan’s apex, outside the rim on its centre line, instead of in the covered hub; decided 29 Nov (plate look: guess)
- The minute hand swings back to the time and the hour hand returns (200 ms); guess

**Clock fan in a bottom corner** (clockcorner)

- The aimed slice’s name sits on a plate just past the fan’s apex, on its centre line; decided 29 Nov (plate look: guess)

**Clock fan on the top edge** (clocktop)

- The aimed slice’s name sits on a plate just past the fan’s apex, on its centre line; decided 29 Nov (plate look: guess)

**Clock fan in a top corner** (clocktopcorner)

- The aimed slice’s name sits on a plate just past the fan’s apex, on its centre line; decided 29 Nov (plate look: guess)

**Clock fan on a side edge** (clockside)

- The aimed slice’s name sits on a plate just past the fan’s apex, on its centre line; decided 29 Nov (plate look: guess)

**Dodge: seek a free placement** (dodge)

- A window needs the spot: each placement is checked nearest first along the edges, clockwise first on a tie (110 ms); decided 29 Nov (check order and pace: guess)
- It slides along the edge to the first free placement, taking the layout of where it lands (300 ms); rules 3.8, 3.17 (timing: guess)
- It rotates 90° about its clock in a corner only when the side edge it turns onto is open; only the pills turn (340 ms); decided 29 Nov (timing: guess)

**Bead** (bead)

- With no room to dodge, the bands and core fold into the clock (160 ms); rule 3.18 (motion: guess)
- Click, hold and drag moves the bead; released near an edge it settles onto it (160 ms); rule 3.18 (settle: guess)

**Opening the bead** (beadopen)

- Click: the clock grows out of the bead on the spot where the bead sat, then the bands and core unfold from it into the layout of the zone the bead sits in: aligned near either end of an edge, centered near the middle; the clock stays on the bead's spot and the rest moves in from the edge only as far as it must; its fans are quarter fans only in a real corner (300 ms); decided 29 Nov, layout amended by the maintainer 2026-12-18 (motion: guess)
- Left alone with no free placement, it waits, then folds back into the bead in the same spot. Any action on The Timepiece starts the wait again (380 ms); decided 29 Nov (delay: guess)
- As soon as its default spot (centered on the bottom edge) is free, it goes back there on its own, from a dodge placement, from the open bead or from the bead (640 ms); decided 29 Nov (timing: guess)

**Sliver, then behind** (sliver)

- A maximized window playing media: The Timepiece folds down into a thin line on its edge (200 ms); rule 3.19 (motion: guess)

**The status pie** (status)

- Back orbits out from the chosen slice to its place just outside the rim (220 ms); rule 2.7 (path: guess)

**A tray app’s pie** (traypie)

- Hovering a tray icon lights an amber outline round it (120 ms); guess

**A tray app’s pie in every placement** (traypieplace)

- The aimed item’s name sits on a plate just past the fan’s apex, as on the clock’s fan; decided 29 Nov (for tray app pies: guess)
- Quarter fan size: radius 400 with a 120 hub gap, so six slices stay readable; guess

**The widget overlay** (overlay)

- The windows dim where they are; they never move (140 ms); rule 4.2 (timing: guess)
- A second summon closes it: widgets sink and fade, faster than they came (120 ms); rule 4.2 (timing: guess)

**Switching desktops** (desktops)

- A strip of desktop previews rises below the Desktops pie (200 ms); rule 4.8 (timing: guess)

**Alt+Tab flips one card at a time** (alttab)

- Alt+Tab opens the same overview; the most recent window starts selected (240 ms); rules 4.15, 4.16 (timing: guess)

**Open from The Timepiece, filter and regroup** (ovtray)

- Hover: an amber ring lights round the overview button in The Timepiece (120 ms); artbook plate wov-tray (timing: guess)
- The grouping switch and the group names fade in once the stacks settle (160 ms); plate wov-tray (timing: guess)
- Typing opens a search plate under the switch; groups with no match dim to a quarter (140 ms); plate wov-tray; rule 1.9 typing searches (timing: guess)
- Clearing the text fades the plate and brings every group back (160 ms); guess
- Ungrouped: the amber thumb slides to it and every stack deals out into single cards in one row (380 ms); plate wov-tray; window-overview canvas (timing: guess)

**Spread a group and open a window pie** (ovspread)

- Click a group: its windows spread into a row, most recent first (320 ms); artbook plate wov-spread (timing: guess)
- The other groups shrink to a row of small stacks below (320 ms); plate wov-spread (timing: guess)
- A keep-on-top badge pops onto the window’s corner (160 ms); guess

**Drag to regroup in Custom mode** (ovgroup)

- Press on a window: it lifts, grows 3% and leans, with a deeper shadow; it follows the pointer from where it was grabbed (120 ms); artbook plate wov-group (timing: guess)
- Drop on a group: the window slides into the back of its stack; the old group closes the gap (260 ms); guess
- Drop on the empty slot: the window becomes a new group called “New group”, its name ready to rename (260 ms); plate wov-group; guess

**Arrive, run down, fold, dock** (notiflife)

- The amber arc runs down like a clock hand; the study shortens this wait; rule 5.2 (length: guess)

**A call and a download** (notifkinds)

- A call has no countdown: its ring is full and pulses outward, once every 500 ms (500 ms); rule 5.8 (period: guess)

**Typing searches** (typesearch)

- The first key turns the hub into a search field; the slices give way to the best results from the system index (120 ms); rule 2.35 (motion: guess)
- The best match is at 12 o’clock and already aimed, so Enter chooses it (60 ms); guess
- Backspace past the first letter brings the home slices back (not shown); guess

**Targets reach the screen edge** (edgehit)

- Where a submenu has opened (child ring or next node), that pie’s targets take over past the rim; guess

### Handheld PC

**View: short for windows, held for widgets** (hhview)

- B (or View again) puts the windows back where they were (260 ms); guess
- Holding View opens the widget overlay; the hold time is 500 ms authored (1 s shown) (500 ms); plate handheld-9 (approved); hold time: guess

**A notification’s pie** (hhnotif)

- The pie is a fan on top of its pill, the sender in the hub; the timer arc pauses while it is open (140 ms); plate handheld-10 (approved); pause: guess
- A chooses; Snooze folds the pill into its bead and it docks into The Timepiece (570 ms); rules 5.3; guess for Snooze

### TV / HTPC (no pointer remote)

**Video pie: the letterbox arc** (video)

- The arc rises 44 px into the black bar below the picture and fades in; playback keeps running (140 ms); artbook ed 4.0, video pie (motion: guess)
- The top bar drops in from above: the video’s name, time played and left, a progress line and the home button (140 ms); artbook ed 4.0, video pie (motion: guess)
- Play/Pause, in the middle of the arc, starts aimed on a remote or gamepad; playback keeps running under the arc until it is chosen; order as the plates (Stealthx3, 29 Nov); aimed first: guess
- Open choices: a shorter arc grows out of the slice just above it, from the middle outward (180 ms); artbook ed 4.0 (motion: guess)
- The current choice (Off) starts aimed; guess

**Home pie in the centre; apps open fullscreen** (tvhome)

- Choosing an app closes the pie and the app grows out of the centre into a borderless fullscreen app; no window frame or title bar (320 ms); decided 29 Nov (Stealthx3); motion: guess
- The Home hold shows as a ring filling on the clock (2 s, shortened here) (600 ms); rule 1.2 (look: guess)

**Context pie in the centre** (tvctx)

- The focused tile keeps its amber outline under the dimmed screen (140 ms); guess

**Window overview: fullscreen apps** (tvov)

- Every app is fullscreen, so the overview is one row of app cards; the app that was showing shrinks into its card (320 ms); guess (as the phone overview)
- Left and right step the focus; the focused card lifts with an amber outline (120 ms); guess
- OK opens the focused app: its card grows back to fill the screen (360 ms); guess
- Back leaves the overview and returns to the app that was showing (not shown); guess

**All apps on a reel** (tvreel)

- Each press of right steps one name; holding right repeats after 300 ms, then every 110 ms (900 ms); guess (key repeat)
- Down jumps to the first name of the next letter; up jumps back a letter (260 ms); guess (the letter ring)

### TV + pointer remote

**Video pie: the letterbox arc** (tv-video)

- The arc rises 44 px into the black bar below the picture and fades in; playback keeps running (140 ms); artbook ed 4.0, video pie (motion: guess)
- The top bar drops in from above: the video’s name, time played and left, a progress line and the home button (140 ms); artbook ed 4.0, video pie (motion: guess)
- Play/Pause, in the middle of the arc, starts aimed on a remote or gamepad; playback keeps running under the arc until it is chosen; order as the plates (Stealthx3, 29 Nov); aimed first: guess
- Open choices: a shorter arc grows out of the slice just above it, from the middle outward (180 ms); artbook ed 4.0 (motion: guess)
- The current choice (Off) starts aimed; guess

### Phone

**Edge fan and child ring** (phone)

- Lifting on a slice with a submenu opens its child ring around the slice, and the pie waits for a second touch (200 ms); decided 29 Nov (Stealthx3: lift, then tap); rule 2.23 (timing: guess)
- Directions past either end of the child ring pick the nearest end item; guess

**Press and hold a photo** (phphoto)

- Press and hold on the photo: after the hold the context pie opens as a hollow ring around it, so the photo stays in view (140 ms); device matrix (phone row); rule 2.32 (hold time: guess)
- Phones get six slices per pie. Image pie, clockwise from 12: Open, Edit, Share, Move to trash, Info, Favorite; Set as wallpaper and Copy are left off; six slices (Stealthx3, 29 Nov); which two slices a phone drops is a guess

**Arrive, run down, fold, dock** (phnotif)

- The amber arc runs down like a clock hand; the study shortens the wait; rule 5.2 (length: guess)
- The bead shrinks as it slides down to the recall button in The Timepiece above the gesture bar (320 ms); rule 5.3 (place: guess)

**Status fan and the volume dial** (phdial)

- Touching the dial outside the hub and sweeping turns it by the angle swept, a tick every 2% (800 ms); decided 29 Nov (3° per 1%: guess)

**Window overview** (phwin)

- On a phone the overview is one row of app cards, one group per app; the open app’s card sits in the middle (260 ms); guess (phone layout)
- A sideways swipe slides the row one card (300 ms); guess
- Tapping a card grows it to fill the screen and the others fall away (260 ms); guess
- With an app open, The Timepiece folds into a faded bead above the gesture bar (300 ms); decided 29 Nov (timing: guess)

**App open: the faded bead** (phbead)

- The first tap wakes the bead: it brightens to full strength (120 ms); decided 29 Nov (timing: guess)
- It then expands in place into the full Timepiece: clock, its own status indicators (Wi-Fi, battery) and the core buttons (300 ms); decided 29 Nov (timing: guess)
- Left alone, it folds back into the faded bead after a delay (3 s authored, 6 s shown) (300 ms); guess (as the desktop bead)
- Table: the app slides down out of the way and The Timepiece stays expanded on the Table (360 ms); rule 1.5 (motion: guess)

**Share to a contact: the reel** (phreel)

- Press and hold the photo: the image pie opens as a hollow ring around it, six slices on a phone (140 ms); image pie (settled 29 Nov); rule 2.32; six slices (Stealthx3, 29 Nov); which two slices a phone drops is a guess
- A flick spins it with momentum (time constant 380 ms), one light tick per name (800 ms); rule 2.15 (physics: guess)
- A tap on the hub picks the name under the marker; the reel folds into its hub and a Sent pill shows (400 ms); Stealthx3 29 Nov (pill: guess)

**Press and hold a word** (phtext)

- Press and hold selects the word under the finger; two handles drop at its ends (120 ms); device matrix (phone row); look: guess
- Phones get six slices per pie: Define and Select all are left off the phone’s text ring; six slices (Stealthx3, 29 Nov); which two slices a phone drops is a guess
- Translate shows the result as a card under the message (220 ms); guess

**The recall list** (phrecall)

- On a phone the list stands at the left edge and the pills run across the screen; there is no room beside the clock (200 ms); guess (rule 5.6 aligns to the clock)
- Swiping a pill sideways dismisses it; the older ones close up (460 ms); guess

### Watch

**The face is the pie** (watch)

- Each crown detent steps one slice, or the finger aims; the hand glides there (100 ms); rules 2.7, 2.23 (timing: guess)
- Single-stroke mode: pressing the centre and pulling outward grows the pie from the centre once the finger leaves the hub; lifting on a slice chooses it (140 ms); decided 29 Nov (Stealthx3); hub threshold: guess
- The minute hand swings back to the time and the hour hand returns (200 ms); guess

**Context pie on a notification** (wctx)

- Press and hold the message: its context pie fills the face, the message’s sender in the hub (140 ms); device matrix (watch rows); hold time: guess

**Arrive, run down, fold, dock** (wnotif)

- The amber arc runs down like a clock hand; the study shortens the wait; rule 5.2 (length: guess)
- The bead retreats, shrinking, to the recall complication low on the dial and fades into it, as on the desktop; the face comes back as it goes (320 ms); rule 5.3 (place: guess)

**The crown turns a dial** (wtimer)

- Each crown detent adds a minute, with a haptic tick; with touch, sweep a finger around the rim (100 ms); device matrix (watch rows) (step: guess)
- Pressing the crown starts the timer: the dial folds into a thin amber arc on the face that runs down (310 ms); guess

**Settings in place, then a flip slice** (wsub)

- There is no room outside the face for a child ring, so Settings opens in place: the home slices fold into the hub and Settings grows out of it; the hub leads back home (230 ms); guess (as the context swap, rule 1.6)

**The recall list: the bead ring** (wrecall)

- Tapping the recall complication dims the face and opens a ring; one bead per waiting notification rises from recall onto the rim (500 ms); plate wr1 (approved 29 Nov); timing: guess
- The newest bead sits at 7:30, next to recall, and the rest run clockwise; plate wr1 (placement: guess)
- Clear all and Do not disturb are two large slots in the bottom gap, the last stops on the ring (140 ms); plate wr1 (placement: guess)
- Clear all: the beads retreat into the recall complication, newest last, and the face comes back (560 ms); decided 29 Nov (retreat into recall); timing: guess

### XR

**Aim and choose (dwell with gaze)** (xrdwell)

- With dwell on, a ring fills around the reticle while gaze rests on a slice; looking away resets it (500 ms); rule 1.10 (time: guess)

**Home pie and a submenu** (xrhome)

- Gaze and stick: A on Settings grows its child ring outside the rim, around the slice (200 ms); device matrix (XR rows); rule 2.23 (timing: guess)

**Context pie on a window** (xrctx)

- Holding Menu while gaze, the ray or focus rests on the window: a ring fills on the window, then its pie opens over it (600 ms); device matrix (XR rows: hold Menu 2 s); ring: guess
- Bring closer moves the window nearer: it grows as it comes (320 ms); guess

**Arrive, run down, fold, dock** (xrnotif)

- The amber arc runs down like a clock hand; the study shortens the wait; rule 5.2 (length: guess)
- The bead shrinks as it drops to the recall button of The Timepiece floating low in the view (320 ms); rule 5.3 (place: guess)

**Status pie and the volume dial** (xrdial)

- Gaze and stick: rotating the left stick turns the dial, a tick per step; ray: hold A on the dial and sweep the ray around it (100 ms); decided 29 Nov (controller dials); ray grab: guess

**Window overview around you** (xrov)

- View opens the overview of the whole room: one group per pinboard, plus the room’s own windows, standing on an arc around the wearer at the same distance (300 ms); Stealthx3, 29 Nov (groups by pinboard); artbook plate wov-xr (timing: guess)
- Choosing a window brings it forward to its place in the room; the other groups fall back and fade (300 ms); guess

**Windows snap into a cluster** (xrsnap)

- Within snap range the facing edge lights amber and a dashed ghost shows where it will land: flat, beside the edge, in the same plane (120 ms); plate xs1 (range 10 cm / 4°: guess)
- Letting go snaps it into place, level with the other window, with a haptic tick (140 ms); plate xs1 (snaps on release: guess)
- Two windows that snap become a cluster: one wide cluster bar grows across the top, naming the cluster and its window count (220 ms); plate xs2 (bar on top: guess)

**Bend a seam, move the cluster** (xrhinge)

- Light haptic ticks every 15°; a firmer detent at flat; guess (xs guesses list)
- The side holding fewer windows folds; the rest stays put; guess

**Break a window out of a cluster** (xrbreak)

- Past 15 cm it breaks free with a haptic click; letting go before that snaps it back; plate xs8 (15 cm: guess)
- The neighbour grows to fill the empty slot and the cluster bar recounts (300 ms); guess
- Break apart on the window or cluster pie does the same without the gesture; guess

**Pin a window to a pinboard** (xrpin)

- Letting go pins it and tiles it to that half; dropped elsewhere it pins where it lands (180 ms); plate xs11 (pin rules: guess)

**Resize a pinboard, switch its desktop** (xrboard)

- Gripping a board’s corner resizes it; the virtual desktop it shows resizes with it and its tiles reflow, as on a new monitor (1000 ms); plate xs12 (approved as a possibility, 28 Nov; reflow: guess)
- Stick left or right on the header steps the board to the next desktop; a desktop shows on only one board at a time (320 ms); guess (xs guesses list)

**Quick pie on the controller** (xranchor)

- The pie is anchored to the controller, not to the view: it rides along as the hand moves (900 ms); plate xr-3 (guess on the plate)
- Pie size: radius about 12 cm at hand distance; guess

**The cluster pie: Flatten** (xrcpie)

- Flatten straightens every hinge at once, back to the flat cluster it started as (420 ms); plate xs9 (timing: guess)

**Resize snaps to a hinge line** (xrresize)

- Near the level of a seam in the other columns the edge snaps to it (140 ms); plate xs5 (snap distance: guess)
- A snap click on the controller (120 ms); guess
- The space below the Editor waits as an open slot for another window (300 ms); guess

## Input mapping guesses

Cells shown with a guess tag on the page. Platform clones are counted, not listed, since they derive from the desktop column rules.

### Desktop

**Summon the home pie** (summon)

- Touch screen, Meta: Tap the clock

**Choose in one stroke** (select)

- Trackpad, Right press: Two-finger click and hold

**Release in the hub: the pie stays open** (hubrelease)

- Trackpad, Right press: Two-finger click and hold

**Cancel: back to the hub, Esc or right-click** (cancel)

- Trackpad, Right press: Two-finger click and hold

**Home and context swap in place** (swap)

- Touch screen, Meta: Tap the clock
- Gamepad, Click hub: Y

**Edge fan at a screen edge** (edge)

- Touch screen, Meta: Tap the clock

**Pie zoom** (zoom)

- Gamepad, Ctrl: Hold LB
- Touch screen, ▲: Spread two fingers
- Gamepad, ▲: Right stick up
- Touch screen, ▲: Spread two fingers
- Gamepad, ▲: Right stick up
- Touch screen, ▲: Spread two fingers
- Gamepad, ▲: Right stick up
- Touch screen, ▼: Pinch two fingers
- Gamepad, ▼: Right stick down
- Touch screen, ▼: Pinch two fingers
- Gamepad, ▼: Right stick down
- Touch screen, ▼: Pinch two fingers
- Gamepad, ▼: Right stick down
- Touch screen, ▼: Pinch two fingers
- Gamepad, ▼: Right stick down

**Dial: volume** (dial)

- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise

**Dial: seek** (seek)

- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise

**Color wheel** (color)

- Gamepad, Pen down: Tilt the left stick to the hue

**Pull past the rim** (pull)

- Trackpad, Right press: Two-finger click and hold
- Gamepad, Release (early): Let the right trigger go
- Gamepad, Press again: Pull the right trigger
- Gamepad, Dragged back out: Ease the trigger back
- Gamepad, Release (at notch): Let go of the trigger

**Reel** (reel)

- Mouse + keyboard, Flick: Flick the wheel
- Gamepad, Flick: Flick the right stick
- Gamepad, Tap M: RB jumps a letter

**Hub pad** (pad)

- Gamepad, Press: Right stick moves the puck
- Gamepad, Release: Let the stick center

**From the keyboard** (keys)

- Touch screen, →: Drag around the ring
- Touch screen, →: Drag around the ring
- Touch screen, →: Drag around the ring
- Touch screen, →: Drag around the ring
- Touch screen, Ctrl+X: Tap Cut
- Gamepad, Ctrl+X: A on Cut

**Check items: click or stroke** (checks)

- Trackpad, Right press: Two-finger click and hold
- Gamepad, Release: A, then B

**The themed list** (list)

- Touch screen, Shift+right-click: Two-finger press and hold
- Gamepad, Shift+right-click: LB + hold Menu for 2 s

**Dodge: seek a free placement** (dodge)

- Gamepad, Drag window: Hold Menu 2 s, Move, then stick
- Gamepad, Drag window: Hold Menu 2 s, Move, then stick
- Gamepad, Window snaps: Hold Menu 2 s, then Tile

**Bead** (bead)

- Gamepad, Window snaps: Hold Menu 2 s, then Tile
- Touch screen, Hover: Tap the bead
- Gamepad, Hover: D-pad onto the bead
- Gamepad, Press and drag: Hold A, move with the stick
- Gamepad, Release: Let go of A

**Opening the bead** (beadopen)

- Touch screen, Hover: Touch the bead
- Gamepad, Hover: D-pad onto the bead
- Gamepad, Click bead: A on the bead
- Touch screen, Hover: Touch the bead
- Gamepad, Hover: D-pad onto the bead
- Gamepad, Click bead: A on the bead
- Gamepad, Close window: Hold Menu 2 s, then Close
- Gamepad, Restore window: Hold Menu 2 s, then Restore

**Sliver, then behind** (sliver)

- Gamepad, Maximize: Hold Menu 2 s, then Maximize
- Touch screen, Push into edge: Swipe in from the edge
- Gamepad, Push into edge: D-pad down
- Gamepad, Fullscreen: Y
- Touch screen, Meta: Swipe up from the bottom edge

**The status pie** (status)

- Gamepad, Click band: View button
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise
- Touch screen, ▲: Circle a finger clockwise

**A tray app’s pie** (traypie)

- Gamepad, Click icon: D-pad to the icon, then A

**A tray app’s pie in every placement** (traypieplace)

- Gamepad, Click icon: D-pad to the icon, then A
- Gamepad, Click icon: D-pad to the icon, then A
- Gamepad, Click icon: D-pad to the icon, then A
- Gamepad, Click icon: D-pad to the icon, then A

**The widget overlay** (overlay)

- Touch screen, Meta+Space: Four-finger pinch out
- Gamepad, Meta+Space: Hold View
- Touch screen, Meta+Space: Four-finger pinch out
- Gamepad, Meta+Space: Hold View

**Switching desktops** (desktops)

- Trackpad, Right press: Two-finger click and hold

**Open the window overview** (overview)

- Touch screen, Meta: Tap the clock

**Alt+Tab flips one card at a time** (alttab)

- Trackpad, Alt down: Three-finger press
- Touch screen, Alt down: Three-finger press and hold
- Gamepad, Alt down: Hold View
- Trackpad, Tab: Three-finger slide right
- Touch screen, Tab: Slide right one step
- Gamepad, Tab: RB
- Trackpad, Tab: Three-finger slide right
- Touch screen, Tab: Slide right one step
- Gamepad, Tab: RB
- Trackpad, Tab: Three-finger slide right
- Touch screen, Tab: Slide right one step
- Gamepad, Tab: RB
- Trackpad, Tab: Three-finger slide right
- Touch screen, Tab: Slide right one step
- Gamepad, Tab: RB
- Trackpad, Alt up: Lift
- Touch screen, Alt up: Lift
- Gamepad, Alt up: Let go of View

**Open from The Timepiece, filter and regroup** (ovtray)

- Touch screen, E: E on the on-screen keyboard
- Gamepad, E: A on E, on-screen keyboard
- Touch screen, D: D on the on-screen keyboard
- Gamepad, D: A on D, on-screen keyboard
- Touch screen, Backspace: Backspace on the on-screen keyboard
- Gamepad, Backspace: X deletes a letter
- Touch screen, Backspace: Backspace on the on-screen keyboard
- Gamepad, Backspace: X deletes a letter
- Gamepad, Click Ungrouped: RB steps through the modes

**Drag to regroup in Custom mode** (ovgroup)

- Gamepad, Press: Hold A on the window
- Gamepad, Drop on group: Stick to Files, let go of A
- Gamepad, Press: Hold A on the window
- Gamepad, Drop on slot: Stick to the empty slot, let go of A

**Hover to expand, quick reply** (notifhover)

- Touch screen, Hover: Tap the pill
- Gamepad, Hover: D-pad up to the pill

**The recall list** (recall)

- Gamepad, Click recall: D-pad to the recall button, A
- Gamepad, Clear all: X

**A call and a download** (notifkinds)

- Gamepad, Answer: A answers the ringing call

**Typing searches** (typesearch)

- Touch screen, Meta: Tap the clock
- Touch screen, Type t: T on the on-screen keyboard
- Gamepad, Type t: Y opens the on-screen keyboard, then T
- Touch screen, Type e: E on the on-screen keyboard
- Gamepad, Type e: E on the on-screen keyboard
- Touch screen, Type r: R on the on-screen keyboard
- Gamepad, Type r: R on the on-screen keyboard
- Gamepad, Enter: Menu (Start) to submit, or A on Terminal

**Targets reach the screen edge** (edgehit)

- Touch screen, Meta: Tap the clock

**Flick far out and let go** (flickout)

- Trackpad, Right press: Two-finger click and hold

**A hollow ring: the opening and the edge** (hollowedge)

- Touch screen, Move in the opening: Slide the finger
- Touch screen, Move far out: Slide far out

### Handheld PC

**View: short for windows, held for widgets** (hhview)

- Touch screen, Back: Tap outside the windows
- Trackpads, Back: Click outside the windows
- Touch screen, Hold View: Press and hold the overview button
- Trackpads, Hold View: Click and hold the overview button
- Touch screen, View again: Tap the overview button
- Trackpads, View again: Click the overview button

### Tablet

**A tool pie lets the pen through** (tbpen)

- Folio touchpad + keys, Thumb holds: Hold the thumb, or hold Alt on the folio
- Folio touchpad + keys, Slide to Eraser: Right arrow on the folio
- Folio touchpad + keys, Lift: Let go of Alt

### TV / HTPC (no pointer remote)

**All apps on a reel** (tvreel)

- TV remote, Hold right: Hold right on the D-pad
- Gamepad, Hold right: Hold D-pad right, or tilt the left stick
- TV remote, Down: Down on the D-pad
- Gamepad, Down: D-pad down

### TV + pointer remote

**Video pie: the letterbox arc** (tv-video)

- Pointer remote, Open: Long press OK

### Watch

**The face is the pie** (watch)

- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag
- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag
- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag
- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag

**Context pie on a notification** (wctx)

- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag
- Touch + tilt, Detent: Tilt the wrist toward the next slice, or drag

**The crown turns a dial** (wtimer)

- Touch + tilt, Detent: Tilt the wrist, or drag, toward the next slice
- Touch + tilt, Detent: Tilt the wrist, or drag, toward the next slice
- Touch + tilt, Turn: Sweep a finger around the rim
- Touch + tilt, Turn: Sweep a finger around the rim
- Touch + tilt, Turn: Sweep a finger around the rim
- Touch + tilt, Turn: Sweep a finger around the rim
- Touch + tilt, Turn: Sweep a finger around the rim

**Settings in place, then a flip slice** (wsub)

- Touch + tilt, Detent back: Tilt the wrist toward Settings, or drag
- Touch + tilt, Detent: Tilt the wrist, or drag
- Touch + tilt, Detent: Tilt the wrist, or drag

### XR

**Zoom is distance** (xrzoom)

- Controller ray, Push: Grip the pie and push it away
- Controller ray, Push: Grip the pie and push it away
- Controller ray, Pull: Grip the pie and pull it in

**Status pie and the volume dial** (xrdial)

- Controller stick, Open status: Press View
- Controller ray, Turn: Hold A on the dial and sweep the ray
- Controller ray, Turn: Hold A on the dial and sweep the ray
- Controller ray, Turn: Hold A on the dial and sweep the ray
- Controller ray, Turn: Hold A on the dial and sweep the ray
- Controller ray, Turn: Hold A on the dial and sweep the ray

**Windows snap into a cluster** (xrsnap)

- Gaze + buttons, Grip window: Look at its title bar, hold A
- Controller stick, Grip window: Focus it, hold the grip; the left stick carries it
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip
- Gaze + buttons, Grip cluster bar: Look at the cluster bar, hold A
- Controller stick, Grip cluster bar: Focus the cluster bar, hold the grip
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip

**Bend a seam, move the cluster** (xrhinge)

- Gaze + buttons, Grip seam: Look at the seam, hold A, push your head forward
- Controller stick, Grip seam: Focus the seam, hold the grip, push the right stick forward
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip
- Gaze + buttons, Grip cluster bar: Look at the cluster bar, hold A
- Controller stick, Grip cluster bar: Focus the bar, hold the grip, pull the right stick back
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip

**Break a window out of a cluster** (xrbreak)

- Gaze + buttons, Grip title bar: Look at its title bar, hold A, lean back
- Controller stick, Grip title bar: Focus it, hold the grip, pull the right stick back
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip

**Pin a window to a pinboard** (xrpin)

- Gaze + buttons, Grip window: Look at its title bar, hold A
- Controller stick, Grip window: Focus it, hold the grip; the left stick carries it
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip

**Resize a pinboard, switch its desktop** (xrboard)

- Gaze + buttons, Grip corner: Look at the corner, hold A
- Controller stick, Grip corner: Focus the board, hold the grip, push the left stick out
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip
- Gaze + buttons, Next desktop: Look at the header, stick right

**The cluster pie: Flatten** (xrcpie)

- Controller stick, Open: Move focus to ⋯ with the stick, then A

**Resize snaps to a hinge line** (xrresize)

- Gaze + buttons, Grip edge: Look at the edge, hold A, move your head
- Controller stick, Grip edge: Focus the edge, hold the grip, push the right stick up
- Gaze + buttons, Let go: Let go of A
- Controller stick, Let go: Let go of the grip

### Platform clones

- Handheld PC: 49 replayed studies, 136 of 552 input cells tagged as guesses
- Tablet: 51 replayed studies, 102 of 576 input cells tagged as guesses
- TV / HTPC (no pointer remote): 9 replayed studies, 27 of 80 input cells tagged as guesses
- TV + pointer remote: 40 replayed studies, 32 of 144 input cells tagged as guesses
