# Tick-Tock release 1: milestone checklist

Drives the progress page (`node scripts/progress.mjs`, PROGRESS-BAR-STANDARD). The milestones,
their contents and exit checks come from the release 1 plan, section 6
(`docs/design/r1-development-plan.md`); component scope is in section 5 and in each project's
`README.md`. Tick a box in the same commit (or pull request) as the work. Only the integration
project edits this file.

## Phase 0 — Groundwork (M0)
- [x] **0.1** Create the eleven public GitHub projects and push their first commit
- [x] **0.2** Integration build in `tick-tock-shell` pulls every component at a pinned commit (`version-pins.txt`)
- [x] **0.3** Component skeletons: core, renderer and host targets, a placeholder test, an exported versioned CMake package
- [x] **0.4** CI in every project; core and renderer build with no Plasma installed
- [x] **0.5** REUSE lint job in every project
- [x] **0.6** `tick-tock.desktop` session and script: overlay, Plasma version check, `PLASMA_DEFAULT_SHELL`
- [x] **0.7** Empty Tick-Tock shell package from a copy of `org.kde.plasma.desktop`
- [x] **0.8** Nested `kwin_wayland` session script, in a window and headless (`--virtual`)
- [x] **0.9** Nightly job against Plasma's development branch (stub, documented as such)
- [x] **0.10** Build and test commands in every `CLAUDE.md`; every `docs/status.md` updated

## Phase 1 — First test (M1)
- [x] **1.1** Menu model and its versioned data format (`tick-tock-pie-engine`, `docs/menu-model.md`)
- [x] **1.2** Engine: layout, hit testing by angle to the screen edge, state machine with unit tests
- [x] **1.3** QML renderer with a plain placeholder look
- [x] **1.4** Input layer: intents and the release 1 desktop rows of the matrix as data
- [x] **1.5** Check first: the pointer position at the moment Meta is pressed
- [x] **1.6** Window list pie from libtaskmanager in the nested session; version pins moved
- [x] **1.7** Exit check: a pie opens at the cursor on Meta and switches windows, with no KWin plugin

## Phase 2 — Licensing groundwork (M2)
- [x] **2.1** REUSE/SPDX headers on every file of every project, copied KDE files keeping theirs
- [x] **2.2** Exit check: REUSE lint passes in every project

## Phase 3 — Core interaction (M3)
- [x] **3.1** Input layer for the five release 1 rows: mouse, touchpad, keyboard, pen, touch screen
- [x] **3.2** Home pie with its eight slices and the Power actions and Favorites rings
- [x] **3.3** Search overlay on KRunner, with Ctrl, Alt and Meta quick-selects
- [x] **3.4** The dial and flip slices
- [ ] **3.5** Exit check: all five input rows summon, aim, select, go back and go home (pen row deferred, not passed: see Deferred checks)

## Phase 4 — Shell surfaces (M4)
- [x] **4.1** The Timepiece: clock button, bands and the status pie
- [x] **4.2** Dodge, bead, sliver and behind fullscreen
- [x] **4.3** Notifications: bead and pill, countdown, recall and history
- [x] **4.4** The Table: empty layout, Table pie and Plasma widgets
- [ ] **4.5** Exit check: a day-to-day session with no Plasma panel (deferred, not passed: see Deferred checks)

## Phase 5 — Windows and context (M5)
- [x] **5.1** Window overview, Alt+Tab deck, window pie and edge tiling
- [x] **5.2** Context pies from DBusMenu and KFileItemActions
- [x] **5.3** The Qt platform theme bridge for Qt Widgets and Qt Quick menus
- [x] **5.4** Remaining controls and the widget overlay
- [ ] **5.5** Exit check: every readable atlas page opens as a pie; the overview is the only switcher

## Phase 6 — Themes and settings (M6)
- [x] **6.1** Theme format, default look and default sounds
- [x] **6.2** A second theme
- [x] **6.3** Settings for every component, and customization
- [x] **6.4** Exit check: the second-theme test passes; every settings item is reachable

## Phase 7 — Release hardening (M7)
- [x] **7.1** Accessibility through AT-SPI
- [x] **7.2** Crash recovery and escape hatches
- [x] **7.3** CI on all three supported Plasma releases, and nightly on the development branch
- [ ] **7.4** Packaging (distribution package or home-directory install, never Flatpak)
- [x] **7.5** Artbook plate comparison
- [x] **7.6** Exit check: the done-when checks of all ten release 1 components pass (automated rows pass in every component; hand checks are on the maintainer's Dell test sheet 9)

## Deferred checks

Decided by the maintainer, 2026-12-23. Two exit checks are deferred, not passed. Since 2026-12-31 they
no longer hold up the start of release 2 work either (see "Order after release 1"). Both are still owed:
**release 2 does not ship until both pass**. Their boxes above stay open until then.

| Check | Deferred part | Why | Needed before release 2 ships |
|---|---|---|---|
| 3.5 | The pen row on real hardware | No pen tablet to test with | A pen alone summons, aims, selects, goes back and goes home |
| 4.5 | The whole check | Daily use on the workstation and the Steam Deck has only just started | The maintainer confirms day-to-day use with no Plasma panel |

Nothing else is deferred: the mouse, touchpad, keyboard and touch screen rows of 3.5, and 5.5 and 7.4,
are still due.

## Order after release 1

Decided by the maintainer, 2026-12-23, unless a row says otherwise. **Changed 2026-12-31:** release 2 work
starts now, and touch gestures for the Steam Deck come first. IceTheme holds nothing up: its receiver is
added when IceTheme is ready.

1. **Release 1.5:** the gesture vocabulary and game controllers. It comes first because how it turns
   out will guide the input methods that follow. Its touch gestures are the first piece of work, built and
   tested on the Steam Deck (2026-12-31).
2. **The video pie, the Music pie and the on-screen keyboard**, in an order not yet decided:
   - The video pie and the Music pie (`docs/design/r1-development-plan.md`, section 5.10), after release 1.5.
   - Tick-Tock's own on-screen keyboard, because release 2 targets the Steam Deck. Approved 2026-12-19
     (Timespace OS feature wishlist): a touch layout and a controller-first radial layout in the shell's themes,
     starting as a fork of Plasma Keyboard. It must work in the login screen, the lock screen and the session.
3. **The other built-in themes, and the IceTheme receiver:**
   - The themes designed so far besides Ember: Petal, Automotive, Zephyr, Frutiger, Field of flowers, AMOLED
     and Skydome. Built-in themes change look and sound only, never layout or behavior.
   - The IceTheme receiver, as one more theme source in `tick-tock-themes` (`docs/theme-format.md` there, "Theme
     sources"). It depends on IceTheme's own compiled-pack format and Qt receiver, and is added whenever those
     are ready. No other step waits for it (2026-12-31).
   - The maintainer expects this step to take the longest of the three.
4. **Release 2:** PC handhelds. It ships once the deferred checks above have passed. Switching to a game mode is
   built during release 2: a session the shell launches, not gamescope running full time (decided 2026-12-18).
   Midway through release 2, work starts on the big-screen (10-foot) layout. Release 2 ships a primitive
   version of it beside the desktop layout.
5. **Release 3:** TV and HTPC. The big-screen layout is fine-tuned and completed here.
