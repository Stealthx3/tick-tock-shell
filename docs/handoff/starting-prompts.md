# Starting prompts for Claude Code

Prompts 1 and 2 started development (milestones M0 and M1, both done). Prompts 3 to 7 open the threads the plan starts after M1 (plan section 6, "Splitting the work across threads"); each runs in its own Claude Code session, in its own project. Open no more of them at once than there are people to review their pull requests (plan section 10). Suggested order: 3 and 4 first (milestone M3), then 5, 6 and 7. Later prompts (context pies, notifications, windows) follow when their dependencies are ready.

Before the first prompt:

1. On the Linux machine, sign the GitHub CLI in to the account that will own the projects (`gh auth login`), if it is not already.
2. Open Claude Code in `Projects/Git/` on that machine and paste Prompt 1. Creating GitHub repositories has to happen there: cloud sessions cannot create a repository. Later prompts can run in the cloud with the repositories attached, or on the same machine.

Repositories (all public until Stealthx3 says otherwise): `tick-tock-shell`, `tick-tock-pie-engine`, `tick-tock-input`, `tick-tock-home-search`, `tick-tock-controls`, `tick-tock-context-pies`, `tick-tock-timepiece`, `tick-tock-notifications`, `tick-tock-windows`, `tick-tock-table`, `tick-tock-themes`.

## Prompt 1: integration session, milestone M0

```text
You are the integration session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Release 1 is desktops and laptops on Linux with mouse, touchpad, keyboard, pen and touch screen.

Your project is tick-tock-shell. The other ten folders are the component projects (tick-tock-pie-engine, -input, -home-search, -controls, -context-pies, -timepiece, -notifications, -windows, -table, -themes). You are running in Projects/Git/, the folder that holds all eleven.

Read first, in this order:
1. tick-tock-shell/CLAUDE.md (standing rules for every project).
2. tick-tock-shell/docs/design/r1-development-plan.md, the approved plan. Sections 4 (architecture, host, repositories), 6 (milestones and handoff), 7 (build faster) and 8 (testing) matter most for this task.
3. tick-tock-shell/docs/design-sources.md and, as needed, tick-tock-shell/docs/design/kde-foundations.md (layers, supported Plasma range, session overlay).
4. README.md and docs/status.md of each component project.

Step 0, before anything else: create the GitHub repositories.
- For each of the eleven folders: check that no file holds a secret, token, password or personal path; run git init -b main; commit everything as the initial commit; create the repository with gh repo create <folder name> --public --source=. --remote=origin --push, with the description taken from the first line of its README.md.
- Every repository is PUBLIC. Keep them public until Stealthx3 says otherwise, and never change a repository's visibility on your own.
- If gh is not signed in, or a repository with that name already exists, stop and report instead of guessing.
- Report the eleven repository URLs before going on.

Task: build milestone M0, "Groundwork". Its exit check: core and renderer targets build with no Plasma packages installed in CI, and the Tick-Tock session starts and refuses a Plasma outside the supported range.

Deliver, as pull requests (one per repository, on a branch named m0-groundwork):
- tick-tock-shell:
  - A top-level CMake build (ECM, Qt 6, KF6) that pulls every component project at a pinned commit (FetchContent or git submodules; pick one, explain why in the PR) so one build covers the whole shell, with a version-pins file.
  - The tick-tock.desktop Wayland session file and its start script: put ~/.config/tick-tock first in XDG_CONFIG_DIRS, check the installed KWin and plasmashell versions against the supported range (current and previous Plasma releases plus 6.6 LTS, kept in one data file), set PLASMA_DEFAULT_SHELL, then run startplasma-wayland. Out of range: refuse with a clear message and fall back to the login screen.
  - An empty Tick-Tock shell package started from a copy of org.kde.plasma.desktop, renamed, with SPDX headers kept on copied files.
  - A script that runs the shell in a nested kwin_wayland window (and with --virtual headless), so nothing touches the running desktop.
  - GitHub Actions CI: build and test every change; a nightly job against Plasma's development branch is allowed to start as a stub that is documented as such.
  - A REUSE lint job.
- Every component project: a minimal CMake skeleton with the layer split the plan describes (a core target with no Qt GUI or Plasma dependency, a renderer QML module target, host code only where the component needs it), one passing placeholder test, the same CI and REUSE jobs, and an exported versioned CMake package so tick-tock-shell can consume it.
- Fill in the "Build and test" section of every CLAUDE.md with the real commands, and update every docs/status.md.

Rules that matter most here:
- No forks of KWin, plasma-workspace, libplasma or KRunner, and no compiled KWin plugins.
- Wayland only; never a Flatpak.
- GPL-2.0-or-later with SPDX headers on every new file.
- Do not design UI. M0 contains no pie. If a question is not answered by the design documents, write it in docs/status.md under Open points and continue with a clearly marked placeholder.
- Build and run tests in this environment where possible (headless kwin_wayland --virtual). Anything that needs real hardware or a full login session goes on a checklist in tick-tock-shell/docs/status.md for testing on the Linux machine.

When done, report: what merged or is waiting for review, the exit check result, what could not be verified here, and the open points.
```

## Prompt 2: pie engine and input layer session, milestone M1

```text
You are the pie engine and input layer session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland).

Your projects are tick-tock-pie-engine and tick-tock-input. tick-tock-shell (read only, except for a pull request that moves version pins) holds the design documents and the integration build. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of both projects.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.1 (pie engine), 5.2 (input layer), 6 (milestone M1) and 8 (testing).
3. The artbook rules they cite in tick-tock-shell/docs/design/artbook-rules.md (at least 1.2 to 1.6, 1.9, 1.11, 1.12, 1.15, 2.21, 2.23, 4.2), the desktop rows of docs/design/device-input-matrix.md, and the desktop entries of docs/design/motion-brief.md and motion-guesses.md for timings (default speed is the half-speed look: bloom 280 ms).

Task: build milestone M1, the first test. A pie opens at the cursor on Meta, lists the open windows from libtaskmanager and activates the chosen window, on Plasma Wayland, with no KWin plugin. Work in this order:
1. The menu model and its versioned data format in tick-tock-pie-engine (this project owns that shared interface; document it in docs/menu-model.md).
2. The engine: layout (node chains and child rings, edge fan, zoom), hit testing by angle out to the screen edge, and the state machine for aim, select, back a level, hub to home and cancel, with unit tests.
3. The QML renderer with a plain placeholder look (themes come later; do not design a look).
4. The input layer in tick-tock-input: intents (summon, aim, step, select, back, home) and the release 1 desktop rows of the matrix as data, switching mode when the active input changes.
5. Check first: reading the pointer position at the moment Meta is pressed, before the pie surface exists. Report the result early in docs/status.md, since the plan treats it as a risk.
6. The window list pie wired up in tick-tock-shell's nested session, then a pull request there moving the version pins.

Exit check: a pie opens at the cursor on Meta and switches windows in the nested kwin_wayland session, with no KWin plugin, and the engine's state machine tests pass.

Design questions the documents do not answer go to docs/status.md under Open points, with a clearly marked placeholder in code. When done, report what merged, the exit check result, what needs testing on real hardware, and the open points.

## Common rules for prompts 3 to 7

Every component session follows its project's `CLAUDE.md` (standing rules, build and test, workstation standards) and reads tick-tock-shell read only. Shared interfaces it uses, read before changing anything: the menu model (`tick-tock-pie-engine/docs/menu-model.md`) and the matrix data (`tick-tock-input/docs/matrix-data.md`); a change to either is a pull request in the owning project, reviewed by tick-tock-shell. The placeholder pie look (`PieView.qml`) and the first-test app (`tick-tock-input/src/host/firsttest`) are scaffolding from M1: build on them, do not polish them. Design questions the documents do not answer go to the project's `docs/status.md` under Open points, with a clearly marked placeholder in code. When done, report what merged or waits for review, the exit check result, what needs real hardware, and the open points. A pull request that moves version pins in tick-tock-shell is the integration session's to merge.

## Prompt 3: home pie and search, milestone M3

```text
You are the home pie and search session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-home-search; tick-tock-pie-engine and tick-tock-input are read only (propose interface changes there as pull requests), tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-home-search; docs/status.md of tick-tock-pie-engine and tick-tock-input.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.3, 6 (milestone M3) and 8.
3. Artbook rules 1.2 to 1.5 and 2.44 to 2.49 in tick-tock-shell/docs/design/artbook-rules.md (plates pp. 58 to 62 are described in artbook-ed5.11.txt); the matrix's "Typing and quick-selects"; the motion studies' "Typing searches".
4. tick-tock-pie-engine/docs/menu-model.md and tick-tock-input/docs/matrix-data.md.

Task, in this order:
1. Check first, and report early in docs/status.md: whether KRunner's ResultsModel and RunnerManager give the grouping and ranking the overlay needs (results grouped by source, an open window above its app, a best match), and how a context pie's target can be passed in as a filter.
2. The home pie as a menu in the menu model: the eight slices clockwise from the top (Apps, Windows, Context, Table, Power actions, Settings, Music dimmed in place, Favorites), with the Power actions and Favorites rings. Slices whose components do not exist yet stay dimmed in place with a clear placeholder.
3. The search overlay on the KRunner framework: typing a letter or number in the pie swaps it for the overlay in place; results grouped by source; the best match in the accent; Enter launches it; Backspace or Esc restores the pie.
4. Meta opens the home pie at the pointer, taking over from the first-test app's window list; who owns Meta in a full session with plasmashell is an open point to settle with tick-tock-shell (see tick-tock-pie-engine's status).

Exit check (your share of M3): typing in the home pie swaps it for the overlay with grouped KRunner results and Enter launches the best match, in the nested kwin_wayland session, with an end-to-end test; every home slice that exists works from the mouse, keyboard and touchpad rows.
```

## Prompt 4: controls, milestone M3

```text
You are the controls session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-controls; tick-tock-pie-engine and tick-tock-input are read only (propose interface changes there as pull requests), tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-controls; docs/status.md of tick-tock-pie-engine and tick-tock-input.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.4, 6 (milestones M3 and M5) and 8.
3. Artbook rules 2.7 to 2.16 (plates pp. 39 to 46 in artbook-ed5.11.txt); the matrix's "Controls own the hub"; the motion studies' desktop entries for the dial, detent dial, flip slices, color wheel, pull past the rim, reel and hub pad (motion-brief.md and motion-guesses.md; default speed is the half-speed look).
4. tick-tock-pie-engine/docs/menu-model.md: controls are slices, so the menu model needs a way to declare one; propose that change in tick-tock-pie-engine.

Task, in this order:
1. Check first, and report early in docs/status.md: the haptic tick on haptic touchpads (what Linux, libinput and KWin offer today).
2. The binding model: a control bound to a value, with the built-in bindings for output volume (PipeWire) and screen brightness (PowerDevil's org.kde.ScreenBrightness).
3. The dial bound to output volume: turned with the wheel, a finger, a two-finger twist; one tick per step; the orbiting Back button (rule 2.7).
4. Flip slices (rule 2.12).
5. The A to Z reel (rules 2.15, 2.21), which replaces the pie engine's plain-list placeholder for more than eight slices; context pies wait for the reel, flip slices and pull past the rim.

Exit check (your share of M3): the dial turns output volume from the mouse wheel, a touchpad and the keyboard in the nested session, flip slices toggle, and the reel replaces the engine's list for long menus; tests cover the binding model and each control's state.
```

## Prompt 5: the Table and widgets, milestone M4

```text
You are the Table session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-table; tick-tock-pie-engine and tick-tock-input are read only, and tick-tock-shell is read only except for a pull request that replaces its shell package's placeholder layout.js with yours. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-table; tick-tock-shell's docs/status.md and its shell package (shell/org.ticktock.desktop and its README).
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.9, 6 (milestone M4) and 8.
3. Artbook rules 5.1 to 5.9 (plates pp. 103 to 119) and rule 7.1 (p. 146).

Task, in this order:
1. Check first, and report early: which shortcuts other apps register against Meta+Space on a real system (a checklist item for the Linux machine if it needs one).
2. The empty Table: the shell package's layout.js creating an empty Table containment, no panels and no widgets.
3. The Table pie on right-click, as a menu in the menu model.
4. The widget overlay as a second containment.

Exit check (your share of M4): in the nested session the Tick-Tock shell package loads with the empty Table, the Table pie opens on right-click, and a Plasma widget installed from the KDE Store runs on the Table; an end-to-end test covers the first two.
```

## Prompt 6: the Timepiece, milestone M4

```text
You are the Timepiece session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-timepiece; tick-tock-pie-engine and tick-tock-input are read only, tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-timepiece; docs/status.md of tick-tock-pie-engine.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.6, 6 (milestone M4) and 8.
3. Artbook chapter 4, rules 4.1 to 4.21 (plates pp. 81 to 102); the shell settings list's Timepiece entries; the motion studies' Timepiece entries (dodge, bead, sliver, the status pie).

Task, in this order:
1. Check first, and report early: whether the plasma window-management protocol reports enough (maximized, fullscreen, geometry, playing media) to drive dodge, sliver and behind-fullscreen.
2. The clock and one status band on a layer-shell surface, at the drawn default placement (bottom center).
3. The status pie opening from the band; the clock opening the home pie as a hubless fan (rule 4.2).
4. Dodge, then bead, sliver and behind-fullscreen, in that order.

Exit check (your share of M4): in the nested session the clock and a band show at bottom center, the status pie opens from the band, and the Timepiece dodges a window placed over it; end-to-end tests cover each.
```

## Prompt 7: themes and the theme format, after M1

```text
You are the themes session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-themes, which owns the theme format (a shared interface). tick-tock-pie-engine is read only except for a pull request that splits its geometry from its look; tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-themes; tick-tock-pie-engine's docs/status.md, src/core/geometry.h and src/renderer/PieView.qml (the placeholder look to replace).
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.11, 6 (milestone M6) and 8.
3. Artbook rules 1.13 to 1.20 (pp. 27 to 30); the shell settings list ("Looks", "Animation speed", "Sound"); the motion studies' timing table.

Task, in this order:
1. Check first, and report early: the delay from an event to its feedback sound with Qt Multimedia and with PipeWire, measured.
2. The theme format, versioned from its first commit and documented in docs/theme-format.md: shape, color, texture, animation and sound, and nothing that can change slice order or behavior (rule 1.19).
3. The default look (rule 1.17: a glass disc with clock ticks, a hub and one accent) as the first theme, replacing the engine's placeholder through the geometry and look split.
4. A second theme that changes shape, color, texture, animation and sound while slice order and behavior stay the same.

Exit check: the second-theme test passes (the same strokes choose the same items in both themes, checked by a test), and the theme format document is up for review by tick-tock-shell.
```

## Prompt 8: notifications, milestone M4

```text
You are the notifications session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-notifications; tick-tock-pie-engine, tick-tock-input and tick-tock-timepiece are read only (propose changes there as pull requests: the Timepiece owns the recall button and leaves its count and click to you), tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-notifications; docs/status.md of tick-tock-timepiece and tick-tock-pie-engine.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.7, 6 (milestone M4) and 8.
3. Artbook chapter 6, rules 6.1 to 6.8 (plates pp. 131 to 139); the shell settings list's notification entries (hide delay); the motion studies' notification entries ("Arrive, run down, fold, dock", "Hover to expand, quick reply", "The recall list", "A call and a download").
4. The menu model (tick-tock-pie-engine/docs/menu-model.md, version 2 when it merges).

Task, in this order:
1. Check first, and report early in docs/status.md: how libnotificationmanager's inline reply and actions map onto the quick replies (rule 6.x), including KDE's inline-reply capability and org.kde.JobViewServer progress.
2. Bead and pill for real notifications: arrive, the amber countdown, fold into a bead and dock on the Timepiece's recall button; the hide delay from settings (5 s default guess).
3. The notification pie and recall (the recall button's count and click), then the history pie.
4. Every kind: reminders, downloads (the bead filling like glass), calls, groups.

Exit check (your share of M4): in the nested session, a notification sent with notify-send arrives as a pill, runs down, folds into a bead and docks on the recall button, and recall brings it back; apps send notifications unchanged; end-to-end tests cover it.
```

## Prompt 9: context pies, milestone M5

```text
You are the context pies session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-context-pies; tick-tock-pie-engine, tick-tock-input and tick-tock-controls are read only (propose changes there as pull requests), tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-context-pies; docs/status.md of tick-tock-pie-engine, tick-tock-input and tick-tock-controls.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.5, 6 (milestone M5) and 8.
3. Artbook rules 2.17 to 2.43 (plates pp. 47 to 57) and the context pie atlas (chapter 3, pp. 63 to 80), which is the build list; the motion studies' context pie entries (hollow ring, check items, the themed list, dimmed actions).
4. The menu model version 2 (tick-tock-pie-engine/docs/menu-model.md): controls and check items in menus.

Task, in this order:
1. Check first, and report early in docs/status.md: the Tick-Tock Qt platform theme bridge for Qt Widgets and Qt Quick menus, and the KWin title bar hook for the window pie (the one KWin exception the rules allow: keep it as small as possible, or find a shell-side way).
2. Translating readable menus into the menu model, with stable slice ids per app (rules 2.28, 2.30, 2.31): DBusMenu (tray and global menus) and KFileItemActions (file actions), the two native sources.
3. Slice count, anchored verbs, sections and states; the classic list (rule 2.40); the hollow ring over thumbnails and selections (rule 2.32).
4. The window pie's model (clockwise from the top: Maximize, Keep on top, Tile right, Move to…, Close, Minimize, Tile left, New window), which tick-tock-windows then uses; the menu-bar pie.
5. The dynamic fallback pie (maintainer decision, 2026-11-30): when no case-specific pie exists for an element, build a pie from that element's own context menu (DBusMenu, or a Qt menu through the platform theme bridge), with stable slice ids. The Table's widget pie already adds an applet's own actions; the general case lives here.

Exit check (your share of M5): tray menus over DBusMenu and file actions from KFileItemActions open as pies in the nested session, and slices keep their places across uses of the same app; tests cover the translation and the stable ids.
```

## Prompt 10: windows, milestone M5

```text
You are the windows session for Tick-Tock, a pie-menu-driven shell that replaces the Plasma shell on KDE Plasma 6 (Wayland). Your project is tick-tock-windows. tick-tock-pie-engine, tick-tock-input, tick-tock-controls, tick-tock-context-pies, tick-tock-timepiece and tick-tock-home-search are read only (propose changes there as pull requests); tick-tock-shell is read only. All repositories are public until Stealthx3 says otherwise; never change their visibility, and never commit secrets.

Read first:
1. CLAUDE.md, README.md and docs/status.md of tick-tock-windows; docs/status.md of tick-tock-context-pies (and its docs/window-pie.md), tick-tock-timepiece and tick-tock-home-search.
2. tick-tock-shell/docs/design/r1-development-plan.md, sections 5.8, 6 (milestone M5) and 8; docs/design/ed5.12-for-code.md and ed5.13-for-code.md.
3. Artbook rules 5.12 to 5.18 (the window overview plates: wov-tray, wov-spread, wov-alttab, wov-group, wov-open); the motion studies' entries "Open the window overview", "Alt+Tab flips one card at a time", "Open from the Timepiece, filter and regroup", "Spread a group and open a window pie", "Drag to regroup in Custom mode".
4. The menu model version 2 (tick-tock-pie-engine/docs/menu-model.md) and the input matrix version 3 (tick-tock-input/docs/matrix-data.md).

Task, in this order:
1. Check first, and report early in docs/status.md: a Tick-Tock QML scene effect started from a copy of KWin's Overview effect QML (no compiled plugin), its group modes over libtaskmanager's proxy models, and whether KWin's tiles (workspace.tilingForScreen()) bring a tile set back as one unit.
2. The window overview: one overview for every way in (Alt+Tab, the Timepiece's overview button, the home pie's Windows slice, the four-finger swipe up), group modes, spread a group, a window pie on a window.
3. The Alt+Tab deck as a KWin window switcher (TabBox) package that flips one card at a time.
4. The window pie from tick-tock-context-pies' model (docs/window-pie.md): clockwise from the top Maximize, Keep on top, Tile right, Move to…, Close, Minimize, Tile left, New window, run against KWin. The title bar hook belongs to context pies (the window pie is the title bar's context pie, maintainer decision 2026-11-30); use it once it lands.
5. Screen-edge tiling: the session ships ElectricBorderTiling and ElectricBorderMaximize on, corner ratio 0.25, hot corners unused (propose the kwinrc lines to tick-tock-shell); the window pie's tile slices point the same way as the edges.

Exit check (your share of M5): in the nested session every way in opens the same overview, the Alt+Tab deck switches windows, the window pie's slices act on the window, and tile sets come back as one unit; end-to-end tests cover it.
```
