# Documentation cross-check, 29 November

Nov 29, 2026

Sources checked: artbook edition 5.9 (all rules and plate captions), the case study, the decision log, the device and input matrix, the minor guesses list, the shell settings list, the motion studies (v49), and the Planning phase folder on the local computer (including the Timepiece sketch and the scale-independence paper). Each item names the document that holds the wrong or conflicting text and the rule it should follow.

## Conflicts that need a ruling

Each of these has a decision card in the review thread.

| # | Conflict | Where |
| --- | --- | --- |
| 1 | Esc, B and right-click: rule 1.12 cancels the whole pie, but rule 2.35, the desktop, TV and handheld gesture pages, the motion studies (node chain study) and the matrix say they go back one level first | Artbook, motion studies, matrix, case study |
| 2 | Home pie over a fullscreen app without a pointer: rule 4.20 keeps the Timepiece behind, rule 4.21 brings it back | Artbook |
| 3 | Controllers where Guide is reserved (Steam Frame, Steam Deck under Steam) or missing: rule 1.2 needs Guide held 2 s, the case study plans a spare button | Artbook, case study, decision log |
| 4 | XR window pie: rule 2.40 says the same pie everywhere, the atlas and case study give XR distance verbs (Bring closer, Push away, Curve, Pin to wall, Follow me) | Artbook, case study |
| 5 | Table pie: rule 5.8 lets a sideways stroke on the hub step desktops, but rules 1.4 and 1.12 make the hub lead home and strokes pick slices | Artbook |
| 6 | Tray app rules: rule 4.15 and the settings list offer "in full screen", but rule 4.20 keeps the Timepiece behind every fullscreen app | Artbook, settings list |
| 7 | Video arc first slice is "Resume", but playback keeps running under the arc (rule 1.7) and the atlas says it plays or pauses | Artbook, motion studies |
| 8 | Phone slice count: the minor guesses (#15, #101) and the log give phones 6 slices, the home pie is 8 everywhere | Guesses list, decision log |
| 9 | XR status pie: the case study adds Passthrough and Recenter, which makes 10 slices against the cap of eight (rules 2.21, 4.13) | Case study |
| 10 | Widget overlay where the summon is already a hold (View on controllers, Home on a TV remote): rule 5.7 has no way to reach every screen | Artbook, decision log |
| 11 | Handheld trackpads: the handheld pages use child rings, but every other pointing device that travels uses node chains | Artbook, matrix |
| 12 | Window overview in XR flat Plasma modes: Alt+Tab stays inside the pinboard (rule 13.9), the overview's scope is not stated | Artbook, decision log |

## Wording fixes, no ruling needed

### Artbook (UI Artbook thread)

- Rule 1.2: "the Menu or options button" should read "the Menu button held for 2 s" (rule 2.18).
- Controls section title "The eight controls" and its overview list Dial, volume and Dial, seek as two controls. Rule 2.9 makes them one: seven controls.
- Rule 5.16: "In XR it stays inside the focused pinboard" should be scoped to the headset's flat Plasma modes, as rule 13.9 is.
- Phone gestures page footer: "flick onto a child ring" contradicts lift then tap (decided 29 Nov, 16:26 UTC).
- TV gestures page: "Child rings ... never moves" holds only without a pointer remote; with one, node chains apply (rule 11.2).
- TV and handheld pages: "B or Back leaves a ring, then closes" follows the answer to conflict 1.

### Case study (Case Study and Technical Research thread)

- Video pie, Done when: "features a player lacks close the arc up" contradicts dim in place (decided 29 Nov, 16:23 UTC).
- Overview on TV and XR "opens from the status pie": the status pie has no overview slice; it opens from the Windows slice of the home pie.
- XR "has no persistent button", while rule 4.10 places the Timepiece, whose core holds the overview button, in XR.
- Table and widgets: "a second summon covers all screens" is stale; a second summon closes the overlay and holding covers all screens (rule 5.2).
- TV widget overlay "long press of Home, then Widgets": rule 5.7 opens it with the long press alone.

### Motion studies (motion studies thread)

- Header: "Behavior follows artbook edition 4.0" should cite 5.9.
- Group title "The eight controls" should read seven.
- Node chain study: "Esc goes back a level" while other studies say Esc closes the pie (conflict 1).

### Device and input matrix

- The "What changes" row still lists Web and Messages slices.
- "The seek ring" should be the dial (rule 2.9).
- The aimed slice is said to show its key combination in the hub; rule 2.35 shows it outside the rim.
- Orbiting Back "just outside the hub at 7 o'clock"; rule 2.7 puts it just outside the control's rim.

### Minor guesses list

- The letterbox arc rows were closed as moot, but the letterbox arc became the video pie (29 Nov, 02:21 UTC); those rows are live again.
- \#28 (notification pie order), #48 (window pie order) and #56 (preview row) describe orders that are now settled differently.
- \#15 and #101 follow the answer to conflict 8.

### Shell settings list

- Home pie default still reads Apps, Windows, Context, Table, Web, Messages, Music, Settings. Current: Apps, Windows, Context, Table, Power actions, Settings, Music, Favorites.
- Tray app "in full screen" option follows the answer to conflict 6.

### Decision log (UI Artbook thread)

- Open rows already settled: cancel by clicking outside (replaced by rule 1.12), the old window and notification pie orders, the TV four-slice and preview rows, "Android status bar stays" (rule 4.10 replaces it), the Wear OS swipe-down (AsteroidOS comes first, rule 12.1), the hollow ring rows citing rule 7.26 (now 2.32), and renaming virtual desktops (they keep the word Desktop, 28 Nov).
- Decided rows not marked superseded: missing items close the ring; watch target Wear OS first; video fan hold-to-aim on a stick; context pies with More in the last slot; watch tray icons in a line; the old Table pie order; the home pie row that still lists Web and Messages.

## Local Planning phase folder

- Current: artbook 5.9, case study, KDE foundations and pie lineage PDFs match the project files.
- Stale: the decision log PDF (28 Nov), the Artbook folder (README, rule map 3.8 to 4.0, source snapshot from about edition 4.0), the Mockups briefs and the motion studies copy (28 Nov).
- Missing: the home pie, search overlay, system pies, PC handheld and watch recall sets.

## Checked, no conflict

- The Timepiece sketch matches the ten placements in rules 4.6 to 4.8.
- The scale-independence paper's compromises (hub, hollow ring, arc, fans, depth, bloom timing) are already covered in the case study. Its proposals (thresholds in millimetres, fans of five slices or fewer, skipping the bloom on fast strokes) are recommendations, not decisions.
