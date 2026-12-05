# Tick-Tock device and input matrix

Nov 28, 2026 · Stealthx3

The shell picks the pie mode from the device and the input in hand. Free pointers that travel get node chains. On the desktop and on TV, every pointing device (mouse, touchpad, pen and pointer remote) opens submenus as node chains. Inputs that spring back to center or step get child rings, and so do small screens. Meta or Home always opens the home pie, and each input's context trigger opens the context pie directly.

## Matrix

One row per device and input. The mode switches the moment the active input changes, for example when a controller is picked up at a desk. Back means one level out: it peels a ring or returns along a chain, the hub of a context pie leads home, and the home pie's Table slice returns to the Table.

| Device | Input | Pie mode | Home pie | Context pie | Aim | Select | Back and out |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Desktop | Mouse | Node chain | Tap Meta at the pointer, or click the clock | Right-click | Pointer direction from the hub | Release, or click | Click a parent node; Esc or right-click goes back a level, then closes |
| Desktop | Touchpad | Node chain | Tap Meta, or tap the clock | Two-finger tap; a three-finger click (a middle click) on a title bar opens the window pie (maintainer, 2026-12-04) | Pointer direction | Release, or tap | Tap a parent node; Esc or a two-finger tap |
| Desktop | Keyboard only | Child ring | Tap Meta; the pie opens at the pointer (maintainer, 2026-12-04) | Menu key or Shift+F10 at the focus or caret | Arrow keys step around the ring, one slice at a time | Enter, or a Ctrl, Alt or Meta quick-select | Esc goes back a level, then closes |
| Desktop | Pen | Node chain | Tap the clock, or Meta | Barrel button | Pen direction | Lift | Tap a parent node; the barrel button cancels |
| Desktop | Touch screen | Node chain (guess, as on tablets) | Tap the clock, or press it and slide | Press and hold | Drag toward a slice | Lift | Tap a parent node; press and hold cancels, and a tap on the hub goes home |
| Desktop | Controller | Child ring | Hold Guide for 2 s | Hold Menu for 2 s | Stick angle; the D-pad steps around the ring | A | B leaves a ring, then closes |
| PC handheld | Controller | Child ring | Hold Guide for 2 s (View and Menu together for 2 s under Steam), or tap the clock | Hold Menu for 2 s on the focused item | Stick angle; the D-pad steps around the ring | A | B leaves a ring, then closes |
| PC handheld | Touch screen | Child ring | Tap the clock | Press and hold | Slide onto a slice | Lift | Press and hold cancels; tap the hub for home |
| PC handheld | Trackpads | Child ring, like the sticks (decided 29 Nov; the one pointing device without node chains) | Tap the clock, or hold Guide for 2 s (View and Menu together for 2 s under Steam) | Two-finger tap | Pointer direction | Release, or click | A two-finger tap or B leaves a ring |
| Phone | Touch | Child ring, at most six slices | Tap the clock above the gesture bar, or press it and slide onto a slice | Press and hold | Drag toward a slice; lifting on a slice with more inside opens its child ring, and a second touch chooses in it by direction (decided 29 Nov) | Lift | Tap the hub for home; press and hold, or slide back to the hub and lift, to cancel (slice targets reach the screen edge, so lifting outside the drawn pie selects) |
| Tablet | Touch | Node chain | Tap the clock on the side edge, or press it and slide onto a slice | Press and hold | Drag toward a slice | Lift | Tap a parent node; press and hold cancels; tap the hub for home |
| Tablet | Pen | Node chain | Tap the clock | Barrel button | Pen direction | Lift | Tap a parent node; the barrel button cancels |
| Tablet | Folio touchpad and keys | Node chain | Tap Meta | Two-finger tap, or the Menu key | Pointer direction | Release, or a quick-select | Esc or a two-finger tap |
| TV / HTPC | D-pad remote | Child ring | Home button | Long press OK | The D-pad steps around the ring | OK | Back leaves a ring, then closes |
| TV / HTPC | Pointer remote | Node chain | Home button | Hold OK with the pointer still | Pointer direction from the hub; tilting the remote moves the pointer | Release OK | Point at a parent node; Back goes back a level, then closes; holding OK while moving drags instead |
| TV / HTPC | Mouse or touchpad | Node chain | Tap Meta at the pointer, or the remote's Home button | Right-click, or a two-finger tap | Pointer direction from the hub | Release, or click | Click a parent node; Esc, right-click or a two-finger tap goes back a level, then closes |
| TV / HTPC | Controller | Child ring | Hold Guide for 2 s | Hold Menu for 2 s | Stick angle; the D-pad steps around the ring | A | B leaves a ring, then closes |
| XR (Steam Frame) | Gaze plus buttons | Child ring | Look at the clock low in the view and press A, or hold View and Menu together for 2 s (Guide is reserved) | Hold Menu for 2 s while looking at the item | Gaze | A, or dwell when turned on | B leaves a ring, then closes |
| XR (Steam Frame) | Controller ray | Node chain | Hold View and Menu together for 2 s (Guide is reserved), or point at the clock and press A | Hold Menu for 2 s on the item | Ray direction | A | Click a parent node; B |
| XR (Steam Frame) | Controller stick | Child ring | Hold View and Menu together for 2 s (Guide is reserved) | Hold Menu for 2 s | Stick angle, or hold the stick for the quick pie | A, or release the stick | B leaves a ring, then closes |
| XR flat Plasma (pinboard) | Gaze or controller inside a pinboard | Child ring | The clock and A, or hold View and Menu together for 2 s (Guide is reserved) | Hold Menu for 2 s | Gaze or stick | A | B leaves a ring |
| XR flat Plasma (pinboard) | Paired keyboard and mouse | Node chain | Tap Meta | Right-click | Pointer direction | Release, or click | As on the desktop |
| Watch | Crown or bezel | Child ring | Press the crown, tap the dial's center, or pull from the center to choose in one stroke; the pie grows out from the center | Press and hold | Each crown detent or bezel click steps one slice | Press the crown | Selecting the hub opens home |
| Watch | Touch and wrist tilt | Child ring | Tap the dial's center, or pull from the center to choose in one stroke; the pie grows out from the center | Press and hold | Tilt toward a slice, or drag | Tap | Swipe to the hub |

**Hit targets and cancel (Stealthx3, 29 Nov).** A slice's target is its whole angular sector, from the hub out to the edge of the screen, so clicking or lifting outside the drawn pie selects rather than closes. A pie cancels by returning to the hub before release, with Esc, or with the right-click action of the input in hand: right-click on a mouse, a two-finger tap on a touchpad, the barrel button on a pen, press and hold on a touch screen, B on a controller, Back on a TV remote. Inside a submenu, a node chain or a child ring, Esc, B and the right-click action go back one level, and at the top level they close the pie (rule 1.12). On the watch, press and hold cancels too (rule 1.12).

The desktop as a device keeps its name. Only the home screen surface, formerly the desktop, is called the Table.

## Rules every input shares

**Typing and quick-selects.** Typing while a pie is open starts a system index search, as in current launchers. Key combinations that start with Ctrl, Alt or Meta are quick-selects for the slices of the open pie. Opened from the keyboard, each slice shows its combination outside the rim (rule 2.35); the aimed slice's own shortcut shows in the hub with its name (rule 2.34). Bare letters no longer select a slice.

**Controls own the hub.** While a control is active, such as the dial (volume and seeking alike), the hub pad or the color wheel, the hub drives that control. Each control has a small Back button orbiting just outside its rim (rule 2.7), which returns to the pie the control was opened from. On a controller, B does the same.

**Controller home.** Holding Guide for 2 seconds opens the home pie from anywhere. Where Guide is reserved (the Steam Frame, or a Steam Deck under Steam) or missing, holding View and Menu together for 2 seconds opens it instead; Guide stays the first choice wherever it is free (rule 1.2). A Table slice in the home pie returns to the Table.

**Six slices on a phone.** Every pie on a phone has at most six slices, and a list of seven or more becomes the A to Z reel. The phone's home pie is Apps, Windows, Context, Table, Settings and Music; Favorites is the first child of Apps and Power actions sits inside Settings (decided 29 Nov). Six-slice pies use the turned hexagon, with slots at 1, 3, 5, 7, 9 and 11 o'clock and Context at 3 o'clock (decided 29 Nov); in clockwise order that puts Apps at 11, Windows at 1, Table at 5, Settings at 7 and Music at 9 (interpretation). The six-slice versions of the other pies will come from the artbook.

**Home over a fullscreen app.** Meta, or the controller's home hold, opens the home pie over fullscreen apps and games. Without a pointer, the Timepiece shows only while the home pie is open, then goes back behind the app (rules 4.20 and 4.21).

**The widget overlay on every screen.** A tap of the summon opens the overlay on the screen in use and a second tap closes it; held, it opens on every screen (rule 5.7). Where the summon is already a hold, such as View on a controller or Home on a TV remote, holding it 2 seconds longer spreads the overlay to every screen (rule 5.7).

**Video pie: a letterbox arc** (rules 2.1 to 2.6). Over a playing video the pie is a wide, shallow arc in the black bar below the picture, with eight slices left to right: Exit, Info, Subtitles, Back 10 s, Play/Pause, Skip 10 s, Audio and Picture, as the plates draw them (decided 29 Nov; rule 2.1 is being updated). A top bar takes the hub's job: the video's name, time played and left, a progress line, the aimed slice and its state, and the way home.

- Controller: holding Menu for 2 s opens the arc, and it stays open. The stick tilted left or right, or the D-pad, moves one slice at a time, and A selects. Nothing has to be kept held.
- TV remote: a long press of OK opens the arc, and it stays open. The D-pad moves one slice at a time, and OK selects.
- Pointer: aims by its position along the arc.

**XR pinboards.** In the headset's flat Plasma modes, each pinboard is a flat Plasma virtual screen placed in XR space. Pinboards exist only in XR. Alt+Tab acts only on the focused pinboard's virtual screen, while the window overview shows the whole room, grouped by pinboard. Windows off the pinboards belong to the room, which is its own desktop in the desktop ring; a room window gets a window pie with distance actions, and a pinboard window keeps the standard window pie. The status pie swaps Night light for Passthrough, and Recenter is on the room's context pie (rules 2.40, 4.13 and 13.9).

**TV with and without a pointer remote.** Without a pointer remote, that is with a D-pad remote or a controller, the TV shell opens every app as a borderless fullscreen app, and the home pie and context pies open in the center of the screen (rule 11.1, artbook p. 176). A pie can state its own exception: the video pie keeps its letterbox arc below the picture, and a notification's pie keeps its fan on the pill. Even a game tile's pie opens in the center, with the hub naming the game (p. 181). With a pointer remote, the TV shell behaves more like a traditional desktop (rule 11.2): apps open in windows that move and tile, pies open at the pointer as node chains, and a game tile's pie is a hollow ring at the tile (p. 180). A TV mouse or touchpad is assumed to count as a pointer remote here. When the pointer remote goes idle or disconnects, windows stay as they are until a D-pad remote or controller is used; then every app goes borderless fullscreen and pies open centered (rule 11.3). Moving the pointer again restores the windows (interpretation).

## What changes in the artbook

Against edition 5.10. The book now has this matrix (pp. 22 and 23), node chains for the pointer remote, the 2-second Menu hold, the letterbox arc and the watch's tap or pull from the dial's center, the edge-reaching hit targets and cancel actions (rule 1.12), lift then tap for phone child rings, the TV rules 11.1 and 11.2 with a new plate (p. 181), the context pie atlas (chapter 3, pp. 63 to 80), the search overlay (rules 2.44 to 2.49), as well as the earlier changes: the home pie slices, typing search, the orbiting Back button, the 2-second Guide hold, pinboards as flat virtual screens, the Table rename and the D-pad stepping around the full ring. The rows below were written against 4.0 and still need a look in 5.10:

| Where | Now | Changes to |
| --- | --- | --- |
| p. 15, icons first | The home pie specimen shows Files and Power | The current slices: Apps, Windows, Context, Table, Power actions, Settings, Music, Favorites (on a phone, six: Apps, Windows, Context, Table, Settings, Music) |
| pp. 24 and 25, zoom; pp. 27 to 29, themes | Files is the aimed home slice | A slice that is on the home pie, such as Apps |
| p. 126, ways to open the overview | The Windows slice sits between Apps and Files | Between Apps and Context |
| Ch. 8, PC handhelds, p. 151 | Trackpads work as touchpads; submenus are child rings | Matches: child rings, like the sticks (decided 29 Nov) |
| Ch. 13, XR, p. 187 | A controller ray works as a pointer and gets a node chain | Matches; the ray row is new in this matrix |

## Open points

The matrix fills these with a guess, marked here, until they are decided.

| Open point | Guess in the matrix |
| --- | --- |
| What a short tap of Guide does | Passes to the platform, such as the Steam or Xbox overlay |
| What each modifier quick-selects | Alt with the app's menu mnemonic, Ctrl with the app's own shortcut, Meta with shell slices |
| Landscape phones | Child ring, as in portrait |
| A paired mouse inside an XR pinboard | Node chain inside that board |
| What a short press of Menu does, now that the context pie needs a 2 s hold | Passes to the app or game, as a short tap of Guide passes to the platform |
