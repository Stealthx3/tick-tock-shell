# Edition 5.12: what changed for code

The artbook is `tick-tock-artbook-ed5.12.pdf` (212 pages; `-mobile.pdf` for phones). Rule numbers are unchanged from 5.11: every new answer was merged into an existing rule. The Timepiece chapter gained one rules page, so every page from p. 84 on moves up by one: "Dodge to an open placement" is p. 95 and "Files live in a Table card" is p. 110. The looks are in `looks-spec.json` and `looks-spec.md`; plates pp. 27 to 29 are in `plates/`.

## New or changed rules

| Rule | Change |
|---|---|
| 1.5 | Apps ring: Recent (most recently used apps), All apps, Files, Internet, Office, Media, Games, Tools. Category by the desktop entry's main category: Network to Internet; Office to Office; AudioVideo, Audio, Video, Graphics to Media; Game to Games; anything else to Tools. Settings ▸ Input opens the System Settings page for the input in use (Keyboard, Mouse, Touchpad, Game Controller, Drawing Tablet, Touchscreen). |
| 1.17 | The default look is Ember; release 1 ships Ember as its only theme. |
| 2.11 | The detent dial can have uneven stops (zoom 33, 50, 67, 100%). |
| 2.12 | A flip slice turns over like a card to show its new state. |
| 2.13 | The accent color is set on the color wheel, by hue and softness only; brightness stays with the theme. Hue step 5°, page 30°. |
| 2.16 | The hub pad is round. Night light uses it: up brighter, right warmer; presets Day, Reading, Evening, Night at 12, 3, 6, 9 o'clock. Step: 5% brightness or 100 K warmth. |
| 2.17 | An element with no pie of its own gets a pie built from its own context menu (the dynamic pie). |
| 2.39 | A right-click on a widget always opens the widget pie, never the widget's own menu; Widget actions holds the widget's own actions. |
| 4.12 | Microphone-in-use glyph sits right after Volume while any app records. |
| 4.13 | Wi-Fi, Bluetooth, Do not disturb, Night light are flip slices. Hold Wi-Fi or Bluetooth: list of networks or devices. Hold Night light: its pad. Tray apps: list of every tray app, hidden ones included; choosing one activates it. Live values: network name / "Not connected" / "Off"; "N connected" / "On" / "Off"; "N apps" / "None". Lists: "Connected" on the joined one, signal strength, "· password" when one is needed, "No networks", "No devices". |
| 4.15 | Move: press and hold still 600 ms then drag, or Meta + press-drag; snaps on release to the nearest of the ten placements. Configure… opens "Tray settings": every tray app, "(not running)" beside a closed one; per app "Shows" (Always, When it needs attention, Never), "When" (Always, Per screen, On a schedule of time ranges on chosen weekdays), "In full screen" (a switch). |
| 4.17 | What covers: only application windows on the same screen and desktop; a dialog counts as its parent; skip-taskbar windows, menus, tooltips, notifications, shell surfaces and overlaps of 8 px or less do not. Ties go counterclockwise: from bottom center, bottom right before bottom left (as the plate "Dodge to an open placement" draws). |
| 4.18 | The bead folds back after 6 s, fixed, not a setting. A dropped bead stays where it lands and opens there (already in 4.18). |
| 4.19 | The sliver lies on the edge The Timepiece sat on, as long as The Timepiece and in its place. |
| 4.20 | The peek: a tray app set to show in full screen that needs attention shows only its icon, at its usual spot in the band, above the fullscreen app. |
| 5.5 | New ▸ Folder and New ▸ File are created at once in the Table card with the name ready to edit. Hub: "The Table", second line "Desktop 2 · Screen 1" (middle dot); desktop by its Plasma name, screen by its number; each part only when there is more than one. |
| 5.6 | The Table card first appears at the top right, four tiles across. |
| 5.8 | An amber outline on its preview marks the current desktop (no "Current" label). |

The ct-bead and ct-sliver plate stories now say "6 seconds" and "the edge it sat on" to match 4.18 and 4.19.

## Values the rules point to

- **Table card ("Files live in a Table card", drawn):** 620 × 420 px, 120 px from the right edge, 150 px from the top; tiles 88 px on a 146 × 160 px grid, four across.
- **Search overlay (search plates, drawn):** width 680; field height 64 (inner 48); corner radius 22; row heights 34 group header, 58 normal, 92 big, 112 with actions; icon tile 38 at radius 10; query text 26; title 19 at weight 600; subtitle 14. px at 1080p.
- **Widget overlay:** dim rgba(6,8,12,0.62) (drawn); blur 24 px (proposed).
- **Hubless fan plate:** in `looks-spec.md`, "Overlay and the hubless fan's plate".

## Proposed, needs approval

Approved on 30 Nov 2026; see ed5.13-for-code.md.

- **Looks spec:** 51 values listed under "Proposed, needs approval" in `looks-spec.md`. They are backdrop blur per shape and palette, dimmed opacity 0.34 for the non-Ember shapes, the motion timings taken from the motion studies (close, select flash, aim fill and drain, rim flash, zoom step, aim hand, submenu, control swap, flip), every Ember sound except aim and select, and every loudness target.
- **Rules settled here that carry a guessed number:** 8 px overlap (4.17), 6 s bead delay (4.18), hue step 5° / page 30° (2.13), pad step 5% / 100 K (2.16), widget overlay blur 24 px.

## Draft plates for approval (not in the book)

Approved on 30 Nov 2026 and printed in edition 5.13; see ed5.13-for-code.md.

1. **e1 Moving The Timepiece:** faint outlines of the ten placements while carried, nearest lit amber, ring fills during the 600 ms hold, 280 ms glide on release.
2. **e2 Tray settings:** layout of Shows, When, In full screen; time ranges with weekday dots; screen chips.
3. **e3 Microphone glyph and the peek:** amber mic after Volume; peek on a glass disc (radius 24) with an amber dot (radius 6), fade in 280 ms, fade out once attended.
4. **e4 Status lists:** Wi-Fi, Bluetooth and Tray apps lists and their live values.
5. **e5 Small widget's hollow ring:** threshold at most 2 × 2 cells (200 px); a plate below names the widget.
6. **e6 Detent labels:** 12 stops or fewer, all labeled; more, round values about a sixth of a turn apart plus the current one; stops spread over 300°, gap at the bottom.

## For other sessions

- **Motion studies:** the dodge study tries clockwise first; the plate "Dodge to an open placement" and rule 4.17 go counterclockwise (bottom right before bottom left). The study should follow.
- **Desktops plate (dk-desktops):** its caption still mentions the sideways hub stroke, which rule 5.8 no longer has. The caption is left as is, pending the owner.
