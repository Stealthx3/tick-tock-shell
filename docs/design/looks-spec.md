# Tick-Tock looks spec

Edition 5.13. The values behind plates pp. 27 (themes), 28 (motion and sound) and 29 (color). The JSON twin is `looks-spec.json`; plates are in `plates/`. A value marked * is not drawn in the book; it was set by approval on 30 Nov 2026 and is listed at the end with where it comes from.

Shape geometry is in px of a 400 x 400 specimen with the pie radius R given per shape; fractions are of R. Times are in ms at the default animation speed (the half-speed look). Colors are hex or rgba.

Release 1 ships one look, Ember (rule 1.17).

## Shapes

### Ember: Glass disc with clock ticks

Pie radius R in the specimen: 140 px.

| Color | Value |
|---|---|
| background | #16303a, #2b2230 |
| disc | rgba(14,17,24,0.84) |
| fill | rgba(255,255,255,0.045) |
| fillStroke | rgba(255,255,255,0.07) |
| rim | rgba(255,255,255,0.10) |
| accent | #FFB23F |
| label | #E9EDF3 |
| labelOnAccent | #0E1116 |
| dimmed | rgba(14,17,24,0.66) laid over the slice |
| hub | #151A23 |
| hubStroke | rgba(255,255,255,0.12) |
| hubTitle | #FFFFFF |
| hubSub | rgba(233,237,243,0.6) |
| danger | fill rgba(255,90,90,0.10); label #FF8A8A |
| shadow | color rgba(0,0,0,0.45); blur 0.08; offsetY 0.05; radius 1.02 |

| Geometry | Value |
|---|---|
| discOuter | 1.129 |
| sliceInner | hub + 6 px (0.36 + 6/140 = 0.403) |
| hubRadius | 0.36 |
| gapDeg | 1.4 |
| cornerRadius | 0 |
| rimWidth | 1.5 |
| ticks | perTurn 60; boundary from R + 4; to R + 14; width 2; color rgba(255,255,255,0.55); minor from R + 9; to R + 14; width 1; color rgba(255,255,255,0.18); cap round |
| hand | arc amber band from hub radius - 5 to hub radius, half width min(0.45 x slice span, 30 deg); notch triangle from hub radius + 1 to + 9, 8 deg wide |
| labelRadius | (hub + 6 + R) / 2 |
| iconSize | 2.4 x label size; aimed 2.16 x with the name below at 0.74 x |
| dimmed opacity | 0.34 |
| texture | Smoked glass: translucency only, no grain image; scale —; opacity 0.84 |
| backdrop blur | 20 * |

Opening: durationMs 280; curve cubic-bezier(0.33, 1, 0.68, 1); scaleFrom 0.55; opacityFrom 0; stagger —; what the whole disc grows from 55 percent and fades in.

Sound as written: Glass ticks as the aim crosses each slice, a soft chime on select; ambiance: a low, warm room tone.

### Petal: Separate rounded petals

Pie radius R in the specimen: 174 px.

| Color | Value |
|---|---|
| background | #efe9df |
| fill | #f4c6b8, #f2a65a, #c9dcc4, #bcd3e6, #e6c9e0, #f1ddb0, #d9d2c6, #c8e0dc |
| rim | rgba(90,74,58,0.25) |
| accent | #e07a2e |
| label | #3a2f26 |
| labelOnAccent | #ffffff |
| dimmed | label and petal at 34 percent * |
| hub | #fffaf2 |
| hubStroke | rgba(90,74,58,0.25) |
| hubTitle | #3a2f26 |

| Geometry | Value |
|---|---|
| petal | path M0 -64 C 38 -60 42 20 0 52 C -42 20 -38 -60 0 -64 Z; centerRadius 110; length 116; maxHalfWidth 30 |
| aimedScale | 1.12 |
| hubRadius | 0.207 |
| gapDeg | 15.1 |
| cornerRadius | fully rounded petal |
| rimWidth | 1.5 |
| ticks | — |
| dimmed opacity | 0.34 * |
| texture | Matte paper grain: fractal noise, 2 octaves, seed 3, warm brown (0.35, 0.30, 0.25); scale 0.9; opacity 0.1 |
| backdrop blur | 0 * |

Opening: durationMs 440; curve cubic-bezier(0.33, 1, 0.68, 1); perPetal durationMs 176; offsetMs 33; from radius 10; scale 0.3; opacity 0; order clockwise from 12.

Sound as written: A paper rustle on open, a muted pluck per slice; ambiance: a light breeze through leaves.

### Orbit: Buttons on an orbit, no disc

Pie radius R in the specimen: 161 px.

| Color | Value |
|---|---|
| background | #0d1633, #1b1036 |
| fill | #1d2a4a |
| rim | rgba(143,183,255,0.5) |
| orbitLine | color rgba(143,183,255,0.35); width 2; dash 2 7 |
| accent | #7cf0d0 |
| aimLine | color #7cf0d0; width 3 |
| label | #dfe8ff |
| labelOnAccent | #06211b |
| dimmed | button at 34 percent * |
| hub | #0b1226 |
| hubStroke | rgba(143,183,255,0.6) |
| hubTitle | #ffffff |

| Geometry | Value |
|---|---|
| orbitRadius | 128 |
| button | radius 33; aimedRadius 40 |
| hubRadius | 0.186 |
| gapDeg | 15.1 |
| cornerRadius | round buttons |
| rimWidth | 1.5 |
| ticks | — |
| glow | blur 6 |
| dimmed opacity | 0.34 * |
| texture | Flat, with a soft glow: no texture; glow on the aimed button; scale —; opacity — |
| backdrop blur | 0 * |

Opening: durationMs 360; curve cubic-bezier(0.33, 1, 0.68, 1); from orbitRadius 0; opacity 0; what buttons travel out along their own direction.

Sound as written: A rising blip per slice, a soft whoosh out to the button; ambiance: a slow, faint pad.

### Facet: Ring of straight-edged facets

Pie radius R in the specimen: 150 px.

| Color | Value |
|---|---|
| background | #1a1630, #0d0b1a |
| fill | top rgba(233,228,255,0.55); bottom rgba(106,90,205,0.25) |
| rim | rgba(255,255,255,0.5) |
| cut | rgba(255,255,255,0.18) |
| accent | from #ff9de2; to #8f6bff |
| label | #f3f0ff |
| labelOnAccent | #1a0f2e |
| dimmed | facet at 34 percent * |
| hub | #120e24 |
| hubStroke | rgba(255,255,255,0.5) |
| hubTitle | #ffffff |

| Geometry | Value |
|---|---|
| facet | inner 58; outer 150; straightEdges true |
| hubRadius | 0.333 |
| gapDeg | 0 |
| cornerRadius | 0 |
| rimWidth | 1.2 |
| ticks | — |
| dimmed opacity | 0.34 * |
| texture | Cut crystal gradients: linear gradients, no grain; scale —; opacity — |
| backdrop blur | 12 * |

Opening: durationMs 400; curve cubic-bezier(0.33, 1, 0.68, 1); perFacet durationMs 200; offsetMs 25; from rotateDeg -40; opacity 0.

Sound as written: A crystal ping per facet, a bright clink on select; ambiance: an airy shimmer.

### Analog: Dial with a sweeping hand

Pie radius R in the specimen: 156 px.

| Color | Value |
|---|---|
| background | #2a2c30, #141518 |
| fill | center #d9dde2; at80 #9aa1aa; edge #6c727a |
| rim | #2b2e33 |
| accent | #b3261e |
| label | #1f2226 |
| labelOnAccent | #b3261e |
| dimmed | label at 34 percent * |
| hub | #1f2226 |
| hubTitle | #1f2226 |

| Geometry | Value |
|---|---|
| face | radius 156; bezel 12 |
| hand | length 86; tail 22; width 10 |
| cap | radius 12; pin 4 |
| hubRadius | 0.077 |
| gapDeg | — |
| cornerRadius | — |
| rimWidth | 12 |
| ticks | perTurn 60; major every 15; from 138; to 152; width 3; minor from 146; to 152; width 1; color #2b2e33 |
| labelRadius | 108 |
| dimmed opacity | 0.34 * |
| texture | Brushed metal: fractal noise stretched across (0.004 x 0.9), 2 octaves, seed 7, gray 0.2; scale 0.004, 0.9; opacity 0.22 |
| backdrop blur | 0 * |

Opening: durationMs 520; curve cubic-bezier(0.33, 1, 0.68, 1); hand sweeps from 12 to the aim; labels fade in over the first 77 percent.

Sound as written: Clockwork ticks as the hand sweeps, a detent click on select; ambiance: a mantel clock ticking.

### Wire: Outlines only

Pie radius R in the specimen: 150 px.

| Color | Value |
|---|---|
| background | #05060a |
| fill | none |
| fillAimed | rgba(255,61,166,0.22) |
| rim | #3df5ff |
| accent | #ff3da6 |
| label | #bffcff |
| labelOnAccent | #ff8fcc |
| dimmed | outline at 34 percent * |
| hub | none, #3df5ff ring |
| hubTitle | #ffffff |

| Geometry | Value |
|---|---|
| slice | inner 56; outer 150 |
| hubRadius | 0.293 |
| gapDeg | 4 |
| cornerRadius | 0 |
| rimWidth | 1.8 |
| ticks | — |
| glow | blur 3 |
| labelRadius | 104 |
| dimmed opacity | 0.34 * |
| texture | Neon glow on black: glow only; scale —; opacity — |
| backdrop blur | 0 * |

Opening: durationMs 360; curve cubic-bezier(0.33, 1, 0.68, 1); what every outline draws on (stroke dash offset to 0); labels fade in.

Sound as written: An electric crackle as outlines draw, a short synth bleep per slice; ambiance: a low neon hum.

## Palettes

| | Ember (default) | Tidepool | Graphite | Paper | Signal |
|---|---|---|---|---|---|
| background | #16303a, #2b2230 | #0f3b40, #14242c | #3a3a3c, #1c1c1e | #e8e4dc, #c9d3d8 | #202020, #000000 |
| disc | rgba(14,17,24,0.84) | rgba(8,32,36,0.86) | rgba(28,28,30,0.86) | rgba(250,250,248,0.90) | rgba(0,0,0,0.96) |
| fill | rgba(255,255,255,0.045) | rgba(200,255,245,0.045) | rgba(255,255,255,0.045) | rgba(20,24,30,0.045) | rgba(255,255,255,0.045) |
| rim | rgba(255,255,255,0.10) | rgba(200,255,245,0.10) | rgba(255,255,255,0.10) | rgba(20,24,30,0.10) | rgba(255,255,255,0.10) |
| accent | #FFB23F | #FF7A66 | #F2F2F0 | #E2711D | #FFE600 |
| labelOnAccent | #0E1116 | #14110f | #111111 | #ffffff | #000000 |
| label | #E9EDF3 | #DDF2EF | #D8D8D6 | #1E2228 | #FFFFFF |
| hub | #151a23 | #0c2a2e | #232325 | #ffffff | #000000 |
| hubTitle | #ffffff | #ffffff | #ffffff | #111418 | #FFFFFF |
| hubSub | rgba(233,237,243,0.6) | rgba(221,242,239,0.6) | rgba(216,216,214,0.6) | rgba(30,34,40,0.6) | rgba(255,255,255,0.8) |
| danger | #FF8A8A | #FFB3A8 | #FF9C9C | #C23B3B | #FF6B6B |
| dimmed | rgba(14,17,24,0.66) laid over the slice | rgba(8,32,36,0.66) laid over the slice | rgba(28,28,30,0.66) laid over the slice | rgba(250,250,248,0.66) laid over the slice | rgba(0,0,0,0.66) laid over the slice |
| dimmed opacity | 0.34 | 0.34 | 0.34 | 0.34 | 0.34 |
| backdrop blur (px) | 20 * | 20 * | 20 * | 28 * | 0 * |

## Overlay and the hubless fan's plate

| | Value |
|---|---|
| pieScrim | desktop none; touchAndTv rgba(0,0,0,0.40) to rgba(0,0,0,0.45) |
| widgetOverlayDim | rgba(6,8,12,0.62) |
| widgetOverlayBlur | 24 * |
| apex plate (hubless fans) | height withSub 62; nameOnly 42; width max(13 x name length, 8.6 x sub length, 110) + 40; cornerRadius height / 2; fill rgba(11,14,19,0.9); stroke color rgba(255,178,63,0.6); width 1.5; name size 22; weight 650; color #E9EDF3; sub size 14; color rgba(233,237,243,0.7); place on the fan’s center line, 14 px outside the rim; units px at 1080p |

## Motion (default half-speed look)

| Effect | Value |
|---|---|
| bloom | durationMs 280; curve cubic-bezier(0.33, 1, 0.68, 1); scaleFrom 0.55; opacityFrom 0 |
| selectFlash | durationMs 180; color #FFF3DC; curve cubic-bezier(0.33, 1, 0.68, 1); then close * |
| close | durationMs 220; curve cubic-bezier(0.32, 0, 0.67, 0); scaleTo 0.73; opacityTo 0 * |
| aimFill | durationMs 120; curve cubic-bezier(0.33, 1, 0.68, 1) * |
| aimDrain | durationMs 180; curve cubic-bezier(0.33, 1, 0.68, 1) * |
| rimFlash | durationMs 320; curve cubic-bezier(0.33, 1, 0.68, 1); band R + 3 to R + 16 over the crossed slice; color #FFB23F; from 1; to 0; hapticPulseMs 240 * |
| zoomStep | factor 1.12; durationMs 240; curve cubic-bezier(0.33, 1, 0.68, 1); additive true; around the hub * |
| aimHand | followLagMs 50; curve linear; stepSwingMs 280; stepSwingCurve cubic-bezier(0.34, 1.4, 0.64, 1); fadeMs 160 * |
| submenuBloom | node durationMs 280; curve cubic-bezier(0.33, 1, 0.68, 1); linkDrawMs 320; childRing durationMs 400; curve cubic-bezier(0.33, 1, 0.68, 1); back foldMs 300; parentRegrowDelayMs 200; parentRegrowMs 280 * |
| controlSwap | slicesOutMs 180; controlInDelayMs 80; controlBloomMs 280; backOrbitMs 440 * |
| flip | durationMs 360; curve cubic-bezier(0.65, 0, 0.35, 1); how the slice turns over like a card about its center line * |

Curves: ease-out is cubic-bezier(0.33, 1, 0.68, 1), ease-in cubic-bezier(0.32, 0, 0.67, 0), ease-in-out cubic-bezier(0.65, 0, 0.35, 1), the hand's overshoot cubic-bezier(0.34, 1.4, 0.64, 1).

## Sound (Ember)

Every event has a sound in Ember; none is silent. Each plays with its visual partner, follows its kind's volume and the Off switch, and is muted behind fullscreen apps and in Do not disturb (rule 1.18).

| Event | Sound | Target loudness (LUFS) |
|---|---|---|
| open | Glass breath: a short, soft airy swell, rising * | -28 * |
| aim | Glass tick, one per slice crossed | -30 * |
| select | Soft chime | -24 * |
| back | The glass tick, a fifth lower and softer * | -32 * |
| cancel | The glass breath reversed, falling and quieter * | -34 * |
| submenu | A lighter, higher glass tick as the child ring or node blooms * | -30 * |
| dial | A fine glass tick per step, quieter than the aim tick * | -34 * |
| notch | A firm glass click with the haptic click (detent stops and the pull-past-the-rim notch) * | -27 * |
| flip | A two-tone glass tap: rising for on, falling for off * | -28 * |
| notification | A soft two-note glass chime * | -20 * |
| ambiance | A low, warm room tone | -42 * |

Other themes, as written on p. 28 (they do not ship in release 1):

- Ember: Glass ticks as the aim crosses each slice, a soft chime on select; ambiance: a low, warm room tone
- Petal: A paper rustle on open, a muted pluck per slice; ambiance: a light breeze through leaves
- Orbit: A rising blip per slice, a soft whoosh out to the button; ambiance: a slow, faint pad
- Facet: A crystal ping per facet, a bright clink on select; ambiance: an airy shimmer
- Analog: Clockwork ticks as the hand sweeps, a detent click on select; ambiance: a mantel clock ticking
- Wire: An electric crackle as outlines draw, a short synth bleep per slice; ambiance: a low neon hum

## Set by approval (30 Nov 2026)

These values are not drawn in the book. Each was proposed in edition 5.12 and approved as listed.

| Where | Value | Basis |
|---|---|---|
| shapes.ember.backdropBlur | 20 | px; not drawn (SVG plates cannot blur what is behind); 20 px keeps text behind the glass unreadable at 84 percent |
| shapes.petal.colors.dimmed | label and petal at 34 percent | not drawn |
| shapes.petal.dimmedOpacity | 0.34 | not drawn; same as Ember |
| shapes.petal.backdropBlur | 0 | opaque paper petals need none |
| shapes.orbit.colors.dimmed | button at 34 percent | not drawn |
| shapes.orbit.dimmedOpacity | 0.34 | not drawn |
| shapes.orbit.backdropBlur | 0 | no disc |
| shapes.facet.colors.dimmed | facet at 34 percent | not drawn |
| shapes.facet.dimmedOpacity | 0.34 | not drawn |
| shapes.facet.backdropBlur | 12 | translucent facets |
| shapes.analog.colors.dimmed | label at 34 percent | not drawn |
| shapes.analog.dimmedOpacity | 0.34 | not drawn |
| shapes.analog.backdropBlur | 0 | opaque metal |
| shapes.wire.colors.dimmed | outline at 34 percent | not drawn |
| shapes.wire.dimmedOpacity | 0.34 | not drawn |
| shapes.wire.backdropBlur | 0 | black ground |
| palettes.0.backdropBlur | 20 | px; not drawn |
| palettes.1.backdropBlur | 20 | px; not drawn |
| palettes.2.backdropBlur | 20 | px; not drawn |
| palettes.3.backdropBlur | 28 | px; not drawn |
| palettes.4.backdropBlur | 0 | px; not drawn |
| effects.selectFlash | durationMs 180; color #FFF3DC; curve cubic-bezier(0.33, 1, 0.68, 1); then close | motion studies (90 x 2): the chosen slice flashes, then the pie closes |
| effects.close | durationMs 220; curve cubic-bezier(0.32, 0, 0.67, 0); scaleTo 0.73; opacityTo 0 | motion studies CLOSE (110 x 2), marked a guess there |
| effects.aimFill | durationMs 120; curve cubic-bezier(0.33, 1, 0.68, 1) | motion studies AIM.fill (60 x 2) |
| effects.aimDrain | durationMs 180; curve cubic-bezier(0.33, 1, 0.68, 1) | motion studies AIM.drain (90 x 2) |
| effects.rimFlash | durationMs 320; curve cubic-bezier(0.33, 1, 0.68, 1); band R + 3 to R + 16 over the crossed slice; color #FFB23F; from 1; to 0; hapticPulseMs 240 | motion studies AIM.flash (160 x 2) |
| effects.zoomStep | factor 1.12; durationMs 240; curve cubic-bezier(0.33, 1, 0.68, 1); additive true; around the hub | motion studies zoom study (step 1.12, 120 x 2) |
| effects.aimHand | followLagMs 50; curve linear; stepSwingMs 280; stepSwingCurve cubic-bezier(0.34, 1.4, 0.64, 1); fadeMs 160 | motion studies AIM.follow 25, hand 140, handFade 80, all x 2; following smoothly is rule 3.1 |
| effects.submenuBloom | node durationMs 280; curve cubic-bezier(0.33, 1, 0.68, 1); linkDrawMs 320; childRing durationMs 400; curve cubic-bezier(0.33, 1, 0.68, 1); back foldMs 300; parentRegrowDelayMs 200; parentRegrowMs 280 | motion studies (node 140, link 160, child ring 200, fold 150, delay 100, all x 2) |
| effects.controlSwap | slicesOutMs 180; controlInDelayMs 80; controlBloomMs 280; backOrbitMs 440 | motion studies TOCTL (90, 40, 220, x 2) |
| effects.flip | durationMs 360; curve cubic-bezier(0.65, 0, 0.35, 1); how the slice turns over like a card about its center line | motion studies flip (180 x 2) |
| sound.ember.open.sound | Glass breath: a short, soft airy swell, rising | p. 28 names no open sound for Ember |
| sound.ember.open.loudnessLUFS | -28 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.aim.loudnessLUFS | -30 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.select.loudnessLUFS | -24 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.back.sound | The glass tick, a fifth lower and softer | not stated |
| sound.ember.back.loudnessLUFS | -32 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.cancel.sound | The glass breath reversed, falling and quieter | not stated |
| sound.ember.cancel.loudnessLUFS | -34 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.submenu.sound | A lighter, higher glass tick as the child ring or node blooms | not stated |
| sound.ember.submenu.loudnessLUFS | -30 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.dial.sound | A fine glass tick per step, quieter than the aim tick | not stated |
| sound.ember.dial.loudnessLUFS | -34 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.notch.sound | A firm glass click with the haptic click (detent stops and the pull-past-the-rim notch) | not stated |
| sound.ember.notch.loudnessLUFS | -27 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.flip.sound | A two-tone glass tap: rising for on, falling for off | not stated |
| sound.ember.flip.loudnessLUFS | -28 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.notification.sound | A soft two-note glass chime | not stated |
| sound.ember.notification.loudnessLUFS | -20 | momentary loudness in LUFS at full system volume; not stated anywhere |
| sound.ember.ambiance.loudnessLUFS | -42 | integrated loudness in LUFS; not stated |
| overlay.widgetOverlayBlur | 24 | px; the plate cannot blur |
