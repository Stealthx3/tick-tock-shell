# Tick-Tock shell settings

Nov 28, 2026

## What can be configured

Tick-Tock works the same way on every device. Settings change what the pies hold, where things sit and how they look, never how a pie behaves. This list gathers every configurable item in artbook edition 5.10 and the approved pie-mode matrix, with its default and its source. Items marked **Proposed** are not decided yet and are tracked in the decision log.

Settings are reached from four places:

- **Settings slice** of the home pie, which also holds Power.
- **Timepiece pie** of The Timepiece: Move, Size, Clock face, Always show, Order, Notifications and Configure… (rule 4.15). Notifications holds the hide delay, Do not disturb hours and per-app rules; Configure… opens a window listing every tray app.
- **Settings slice** of the Table pie, for the Table, widgets, desktops and screens (rule 5.5).
- **Quick settings pie**, where each slice is a flip switch and the pie stays open while settings change.

The last two sections list what is fixed by design and what is still to decide.

## Pies and navigation

| Setting | Options | Default | Source |
| --- | --- | --- | --- |
| Home pie slices | Rearrange, replace or add slices | Apps, Windows, Context (3 o'clock), Table, Power actions, Settings, Music, Favorites. On a phone, six: Apps, Windows, Context, Table, Settings, Music, with Favorites as the first child of Apps and Power actions inside Settings (every phone pie has at most six slices; decided 29 Nov) | Customization, p30 |
| Context menu style | Pie, or the themed classic list | Pie; the list shows with Shift held on a right-click | Rule 2.43 |
| Classic list scope | Per app, or system-wide | Off; system-wide suits screen-reader users | Rule 2.43 |
| Pie size (zoom) | Larger or smaller while open: Ctrl and scroll, pinch, controller triggers; in XR, distance | Theme size | Pie zoom, p24 |
| Typing in a pie | System index search | On | Context pies, rule 2.35 |
| Quick-selects | Ctrl, Alt or Meta combination per slice, shown outside the rim | Assigned per slice | Rule 2.35 |
| Watch entry | Tick-Tock watch face (the face is the pie), or any face with the pie in the launcher | Tick-Tock face | Customization, p30 |
| Pie mode per device | Node chain or child ring, per device and input | The approved matrix | Pie-mode matrix |

**Proposed:**

- Force one pie mode everywhere, overriding the matrix (decision log).
- Remember the last pie size per device, with minimum and maximum limits.
- Remap quick-select combinations per slice.

Slice positions inside context pies are remembered per app and target type by stable ids (rule 2.31). That is automatic, not a setting.

## Input

| Setting | Options | Default | Source |
| --- | --- | --- | --- |
| Gaze dwell (XR) | On, so gaze alone selects; or off, so a button confirms | Off | Customization, p30; ch13 |
| Widget overlay summon | Meta+Space, the Widgets slice, four-finger pinch out; controller holds View; TV remote long-presses Home; watch swipes up | All on | Rule 5.7 |
| Overlay scope | A tap opens it on the screen in use and a second tap closes it; holding the summon opens it on every screen. Where the summon is already a hold (View on a controller, Home on a TV remote), holding 2 s longer spreads it to every screen (rule 5.7) | Both available | Rules 5.7, 5.9 |
| Pie size input | Ctrl and scroll, pinch, controller triggers, XR distance | All on | Pie zoom, p24 |

Bindings in the pie-mode matrix are approved and may change after user feedback and human testing. They are design defaults, not user settings yet.

**Proposed:**

- Rebind the overlay summon and the gestures that open pies.
- Haptic strength for detent dials and slice ticks, including off.
- The hold time for Guide (home) and Menu (context), both 2 s, and what a short press of each does. Where Guide is reserved or missing, View and Menu held together for 2 s open home instead (fixed, rule 1.2).
- Trackpad pie mode on PC handhelds, still open in the matrix (current guess: child ring).

## Looks

| Setting | Options | Default | Source |
| --- | --- | --- | --- |
| Theme | Ember, Tidepool, Graphite, Paper (light), Signal (high contrast, low vision and bright rooms) | Ember | Themes, pp. 27 to 29; rules 1.17 to 1.20 |
| Theme packs | Install a single-file pack: shapes for the disc, slices and hub; color tokens; surface textures; opening, aiming and closing animations; name, author, version and license | None installed | Theme packs, p30 |
| Clock face | Minimal, classic, detailed, digital, wide digital | Not stated | Rule 4.5 |
| Wallpaper | Dial (the clock-dial gradient), any image, slideshow or Plasma wallpaper plugin; Next, Choose, Dial and Slideshow in the Wallpaper ring | Dial | Rules 5.4, 5.5 |
| Wallpaper scope | Per screen and per virtual desktop | One wallpaper | Rules 5.8, 5.9 |

A theme or pack may change shape, color, texture and animation. It never reorders slices or changes behavior.

**Proposed:**

- Text size for slice labels and the hub.
- A default clock face, which the artbook does not name yet.

### Animation speed

Every animated effect has its own speed setting, and one **All effects** setting changes them all at once. A change to a single effect overrides All effects for that effect only.

| Setting | Options | Default |
| --- | --- | --- |
| Speed per effect | Same as all effects, Disabled (instant), 0.5× (twice the time), 1×, 1.5× (two thirds of the time), 2× (half the time) | Same as all effects |
| All effects | Disabled, 0.5×, 1×, 1.5×, 2×, applied to every effect | 1× |

The number is the speed (maintainer, 16 December 2026). 1× is the shell's own timing, called Standard below.

**Sound (decided 29 November: audio feedback and ambiance are a key part of the shell).** Every theme pack carries a sound layer, and its sounds can be set like its motion:

- **Theme sounds:** the sound layer of the active theme pack, or None. Default: the default theme's sounds (still to be designed).
- **Feedback volume:** short sounds for summoning, aiming across slices, selecting, going back or cancelling, submenus, dial detents, the pull-past-the-rim notch, flip slices, notifications and the Timepiece. Default: on (decided 29 November); the level is a guess.
- **Ambiance volume:** a quiet bed on the Table, such as the clock's tick or a tone that follows the time of day. Default: on (decided 29 November); the level is a guess.
- **Per-sound levels:** every sound event has its own level beside an **All sounds** master, which a single change overrides for that event only, as with All effects.
- **Fixed rules (rule 1.18):** no sound carries meaning alone, so each has a visual and, where possible, a haptic partner; the shell is silent behind fullscreen apps and games and honors Do not disturb; feedback is ducked or muted while media plays under a pie; in XR sounds come from where the pie is. Themes may change sounds, never slice order or behavior.

Standard is the shell's own timing for the active theme. It runs at half the speed of the original artbook timings, so the Ember bloom takes 280 ms instead of 140 ms (motion studies decision).

| Effect | What moves | Source |
| --- | --- | --- |
| Pie opening | The theme's opening, such as Ember's bloom or Petal's clockwise unfold | Themes, p28 |
| Pie closing | The pie folding back after a choice or a cancel | Themes, p28 |
| Aim highlight | The aimed slice filling, and draining as the aim moves on | Rule 1.3 |
| Hub label | The aimed slice's name and metadata changing in the hub | Rule 1.3 |
| Home and context swap | The home pie folding and the context pie opening in its place | Navigation rules |
| Child rings and node chains | A submenu unfolding outside its slice, or the next node of a chain | Pie modes, p19 |
| Pie zoom | Each step of growing or shrinking an open pie | Pie zoom, p24 |
| Controls | Flip switches flipping, detents settling, a flicked dial coasting to rest | Controls, rules 2.7 to 2.16 |
| Video pie peek | The pie fading away and back while the peek button is held | Video pie |
| The Timepiece | Dodging to an open placement, folding into the bead or sliver, opening from the bead, and returning to its default spot | Rules 4.17 to 4.21 |
| Notifications | A bead and pill arriving, the pill growing on aim, folding into the bead and docking on the recall button | Rules 6.1 to 6.4 |
| Recall list | Beads and pills coming back from the recall button | Rule 6.6 |
| Widget overlay | Windows dimming and widgets rising to the front, and the reverse | Rule 5.7 |
| Window overview | Windows gathering into groups and returning | Rules 5.13 to 5.15 |
| Alt+Tab card flip | A title bar rising out of its stack and leaning, then dropping back | Rules 5.16, 5.17 |
| Window tiling | A window settling into an edge or corner tile | Rule 5.12 |
| Virtual desktop switch | Stepping from one desktop to the next | Rule 5.8 |
| Wallpaper change | The cross-fade for Next, Choose and Slideshow | Rule 5.5 |
| XR clusters | Windows snapping into a cluster, and seams sliding to their snap points | Rules 13.2 to 13.9 |

How speed works:

- Speed changes only how long an effect takes. Every effect still ends on the same layout, so a practiced flick lands on the same slice at any speed (Themes, p28).
- Themes and theme packs set how an effect moves. Speed scales whatever the active theme provides.
- Off makes an effect instant, which also covers reduced motion.
- Movement that follows the hand directly has no speed setting, because it is not timed: the aim hand following the pointer, a dial turning under a finger, a dragged window or bead.
- The notification countdown is a duration, not an animation. It stays under Notifications.
- Proposed: input is never held back by an animation. A choice made while an effect is still running counts at once.

The effect list, the six speed steps and their names are a first guess and open for review.

## The Timepiece, notifications, the Table and windows

| Setting | Options | Default | Source |
| --- | --- | --- | --- |
| Timepiece placement | Ten placements: any corner or edge, centered or aligned; drag it or use Move in the Timepiece pie | Bottom center | Rules 4.8, 4.15 |
| Always-shown icons | Flip slices for each status glyph and tray app | Glyphs only when off, in use or needing attention | Rules 4.7, 4.12 |
| Tray app visibility | Per app: always, only when it needs attention, or never; and when: per screen, on a schedule or in full screen. In full screen is a pinned exception to rule 4.20: that one app peeks over fullscreen apps while the rest of the Timepiece stays behind (rule 4.20). Set from Configure… in the Timepiece pie | Only when it needs attention | Rule 4.15 |
| Icon order | Order slice in the Timepiece pie | Split evenly around a centered clock | Rules 4.8, 4.15 |
| Timepiece size | Size slice in the Timepiece pie | Theme size | Rule 4.15 |
| Do not disturb | On or off, from the status pie or the recall list | Off | Rules 4.13, 6.6 |
| Do not disturb hours | A schedule, from the Notifications slice of the Timepiece pie | None | Rule 4.15 |
| Notification hide delay | 3, 5, 8, 10, 15 or 30 seconds, 1 minute, or Until dismissed; set for all notifications, with an override per app. The countdown arc runs for the chosen time; hovering, aiming or an open pie still pauses it, and calls still have no countdown | 5 seconds (guess, matching Plasma) | Rules 6.2, 6.3, 6.8 |
| Widgets | Any Plasma widget, added from the Table pie | None | Rules 5.1, 5.3 |
| Per widget | From the widget pie: Configure…, Resize, Lock in place (flip), Other screen, Overlay only (flip) | Unlocked, on the Table and in the overlay | Rule 2.39 |
| Desktop folder card | \~/Desktop as a Table card, added the first time a file is dropped on bare wallpaper | Absent until then | Rule 5.6 |
| Virtual desktops | Add from the Desktops ring; widgets are shared, wallpaper can differ | One desktop | Rule 5.8 |
| Screens | Mirror, Extend, Arrange, Only this | Extend | Rule 5.9 |
| Overview grouping | Custom (by hand, groups can be renamed), By app, Tile sets | Not stated | Overview plates, pp. 101 to 104 |

The Timepiece's out-of-the-way behavior (dodge, then bead, then sliver, and behind any fullscreen app) is settled design, not a setting (rules 4.17 to 4.21). The bead's edge is moved by dragging. A click on the bead opens The Timepiece where the bead sits, in the layout of the zone it sits in (aligned near either end of an edge, centered near the middle), with the clock on the bead's spot and quarter fans only in a real corner; with no further action and still no free placement, it folds back into the bead after a set delay. Whenever the default spot is free, The Timepiece returns there on its own. On phones and tablets its own indicators replace the system time and status bar, and while an app is open it becomes a faded bead that a first tap wakes and expands. None of this is a setting.

**Proposed:**

- Per-app notification rules: mute and priority.
- A default overview grouping.
- Re-bead delay: how long an opened bead waits before folding back (guess: 6 seconds).

## Media, XR, watch and accessibility

| Setting | Options | Default | Source |
| --- | --- | --- | --- |
| Subtitles | Languages and size, from the video pie's Subtitles slice | Off | Video pie, rules 2.1 to 2.6 |
| Audio | Audio track, from the video pie | The file's default track | Video pie |
| Picture | Picture settings, from the video pie | Player defaults | Video pie |
| XR selection | Dwell on or off | Off | Ch12 |
| XR pinboards | Pinboards as flat Plasma virtual screens placed in the room; windows off them belong to the room | Set by the wearer | Rules 13.2 to 13.9 |
| XR mode | Streamed from the desktop, or on the headset | To be explored | Ch12 |
| Watch | Tick-Tock face or launcher; complications act as widgets | Tick-Tock face | Rule 5.10; ch12 |
| High contrast | Signal theme | Off | Themes, p29 |
| Screen readers | Classic list system-wide | Off | Rule 2.43 |
| Keyboard only | Menu key or Shift+F10 opens the context pie; arrows, Enter, Right and Esc move through it | Always on | Rule 2.35 |

Pie size, dwell and Signal together cover large targets, gaze-only use and low vision without changing how a pie works.

## Fixed by design, and still to decide

No setting, theme or pack changes these:

- Slice order and slice behavior (rules 1.17 to 1.20).
- Meta or Home always opens the home pie, and the hub of any context pie leads home (rule 1.2).
- An open pie takes all input until it is dismissed, with no system-reserved keys. A pie may declare its own exception, which is an app or pie declaration, not a user setting (rule 1.11).
- Pies fan inward at screen edges (rule 1.6).
- Anchored verbs point the same way in every app: the default action at the top, Copy on the left, Paste on the right, destructive at the bottom.
- Functionality a target does not offer is left out and the ring closes up; an item that exists but cannot run now stays dimmed in place, and anchored verbs take the nearest slice (rules 2.28, 2.30 and 2.31).
- Fullscreen apps keep The Timepiece fully behind them (rule 4.20).
- Legacy XEmbed tray icons are not supported (rule 4.16).

Still to decide (tracked in the decision log):

1. A setting to force one pie mode everywhere.
2. Remembered pie size and its limits.
3. Remapping quick-selects.
4. Whether rearranging the home pie may move the Context slice off 3 o'clock.
5. Guide hold time and what a short tap of Guide does.
6. Trackpad pie mode on PC handhelds.
7. Haptic strength.
8. Text size for labels and the hub.
9. Per-app notification rules, and the default hide delay.
10. Default clock face and default overview grouping.
