# Edition 5.13: what changed for code

The artbook is `tick-tock-artbook-ed5.13.pdf` (218 pages; `-mobile.pdf` for phones). It prints the six edition 5.12 drafts and their look. Every value that `ed5.12-for-code.md` listed as "Proposed, needs approval" is approved: treat the placeholders as final. Rule numbers are unchanged from 5.11 and 5.12. Read this note on top of `ed5.12-for-code.md`.

## Changed rules

| Rule | Change |
|---|---|
| 2.11 | Detent stops, uneven ones included, sit evenly over five sixths of the dial, and the gap at the bottom marks both ends. With twelve stops or fewer, every stop is labeled. With more, labels fall on round values about a sixth of a turn apart, plus the current one. |
| 2.39 | A widget fits the open center at most 2 × 2 cells, 200 px each way. It gets the hollow ring, and the hub's text goes on a plate below the ring. |
| 4.12 | The microphone glyph is amber while any app records. |
| 4.15 | While The Timepiece is carried, the ten placements show as faint outlines and the nearest lights amber. On release it glides there in 280 ms. |
| 4.20 | The peek shows the icon on a small glass disc (radius 24 px) with the amber dot (radius 6 px). It fades in over 280 ms and fades out once attended. |

## New plates

| Page | Plate | Shows |
|---|---|---|
| 42 | Labels on even and uneven stops | Detent labels for zoom (9 uneven stops) and a 61-stop timer |
| 92 | Moving The Timepiece | The 600 ms hold ring, placement outlines, the lit target, the 280 ms glide |
| 95 | Status lists and live values | Wi-Fi list (Connected, strength, · password), "No devices", the Tray apps list |
| 98 | Tray settings | Columns Shows, When and In full screen; time ranges with weekday dots; screen chips; "(not running)" |
| 103 | The microphone glyph and the peek | The amber mic after Volume; the peek over a fullscreen game |
| 123 | What fits the open center | The 2 × 2 widget's hollow ring and name plate, beside a 4 × 2 widget with the full pie |

The art for these plates comes from `src/mockup-gen/ed512-scenes.js`, rendered with captions by `src/mockup-gen/ed513-plates.js`. The plate PNGs are in `assets/mockups-v2/` (ct-move, ct-lists, ct-tray-settings, ct-mic-peek, dk-widget-fit, ctl-detent-labels).

## Now final

- **Looks spec:** all 51 values. `looks-spec.md` lists them under "Set by approval (30 Nov 2026)", and `looks-spec.json` marks each with `"approved": "2026-11-30"`.
- **Numbers in rules:** 8 px overlap (4.17), 6 s bead delay (4.18), hue step 5° and page 30° (2.13), pad steps 5% and 100 K (2.16), widget overlay blur 24 px.
- **Plate values:**
  - placement outline: 400 × 80 px, dashed;
  - hold ring fill: 600 ms;
  - glide: 280 ms;
  - peek disc: radius 24 px, fill rgba(14,17,24,0.9), rim rgba(255,255,255,0.22);
  - attention dot: radius 6 px, #FFB23F;
  - peek fade: 280 ms;
  - small widget limit: 200 px;
  - detent sweep: 300°.

## Pages

New plates and pages shift the page numbers; rule numbers stay the same:
- From p. 42 on, pages move +1.
- After each new Timepiece plate, pages move one more.
- "Dodge to an open placement" is now p. 99.
- "Files live in a Table card" is now p. 115.

## Still open

- **Motion studies:** the dodge study still tries clockwise first. The approved plate and rule 4.17 go counterclockwise.
- **Desktops plate:** the dk-desktops caption still mentions a sideways hub stroke.
