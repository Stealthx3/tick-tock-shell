# Status

Design documents: `docs/design-sources.md`. Milestone checklist and progress page: `docs/PLAN.md`. Lab: `docs/LAB.md`.

## Milestone M0 (Groundwork): built; components merged

The ten component pull requests were merged on 2026-11-29 (merge commits); this project's pull request merges once its CI is green. Exit check: *core and renderer targets build with no Plasma packages installed in CI, and the Tick-Tock session starts and refuses a Plasma outside the supported range.*

| Part of the exit check | Result (2026-11-29) |
|---|---|
| Core and renderer build with no Plasma | Passed. GitHub CI `plasma-free` job green in all ten component projects (Arch Linux, with a check that no Plasma package is installed). In the lab, the whole integration build without Plasma passes 12 tests, and all ten installed packages are found from outside. This project's own CI runs on its pull request. |
| The session starts | Passed as far as it can be checked without a login: the session script's check accepts the real KWin and plasmashell of Plasma 6.8.3 (Arch) and 6.6.7 (Ubuntu 26.04), and in a headless nested `kwin_wayland --virtual` plasmashell loads `org.ticktock.desktop` with one desktop and no panels, on both. A real login through the login manager is on the checklist below. |
| It refuses an out-of-range Plasma | Passed. On Debian 13's real Plasma 6.3.6 the script refuses with "Tick-Tock cannot start: this system has Plasma 6.3.6, and Tick-Tock supports Plasma 6.6, 6.7, 6.8. …", logs it to the journal and exits 1 without reaching `startplasma-wayland`. 18 stand-in cases (6.5, 6.9, 6.8.90, Plasma 5, mixed releases, missing tools, unreadable versions, missing range file, the developer override) pass. |

What M0 contains here:

- `CMakeLists.txt` and `version-pins.txt`: the integration build; every component at a pinned commit (FetchContent, see Decisions), with `-DTICKTOCK_LOCAL_SOURCES=<folder>` to build against local checkouts.
- `session/`: `tick-tock.desktop` (Wayland session file), `tick-tock-session` (overlay in `~/.config/tick-tock`, version check, `PLASMA_DEFAULT_SHELL`, `startplasma-wayland`), and `supported-plasma.conf`, the range as data (6.8 current, 6.7 previous, 6.6 LTS).
- `shell/org.ticktock.desktop`: the empty shell package, copied from plasma-desktop's `desktoppackage` at `Plasma/6.6` and renamed (see its `README.md`).
- `scripts/nested-session.sh`: the shell in a nested `kwin_wayland`, in a window or headless (`--virtual`), with its own D-Bus session and config folders.
- `tests/`: integration (all cores in one binary, all QML modules load, every icon name is one Ember draws or is in `tests/icons/exceptions.txt` with a reason), the session script, and the nested end-to-end test.
- CI: `ci.yml` (plasma-free; plasma on Arch (current), Ubuntu 26.10 (6.7), Ubuntu 26.04 (6.6) and Debian 13 (refused)), `nightly.yml` (KDE neon unstable), `reuse.yml`.
- Workstation standards: the lab (`lab.env`, `scripts/lab.sh`, `scripts/provision.sh`, `scripts/in-container.sh`, `ci/`), PII scan with hooks, phone alerts, the progress page; masters in `docs/standards/`.

`version-pins.txt` pins every component to its M0 merge commit on `main`.

## Milestone M1 (first test): done

Exit check, *a pie opens at the cursor on Meta and switches windows on Plasma Wayland with no KWin plugin, and the engine's state machine tests pass*: **passed** in the lab's integration build on Plasma 6.8.3 and 6.6.7 (`tick-tock-input.e2e.first-test`). Merged 2026-11-29: tick-tock-pie-engine #2 (menu model and format, layout, hit testing, state machine, placeholder renderer) and tick-tock-input #2 (intents, the desktop matrix rows as data, the first-test app and its end-to-end check). This project's `m1-pins` pins both merge commits and adds the Wayland packages the end-to-end check builds with. Both add shared interfaces, version 1, now owned by those projects: the menu format (`tick-tock-pie-engine/docs/menu-model.md`) and the matrix data (`tick-tock-input/docs/matrix-data.md`); later changes to either come here for review.

Meta and the pointer position come from a KWin script (no compiled plugin): KWin 6.8 no longer reads kwinrc's `[ModifierOnlyShortcuts]`. Details in tick-tock-pie-engine's `docs/status.md`.

## Milestone M2 (licensing groundwork): done

Exit check, *REUSE lint passes in every project*: passed. The REUSE job is green on `main` of all eleven projects (checked 2026-11-29), and every pull request runs it. Copied KDE files keep their own SPDX headers; files that cannot carry one are covered by each project's `REUSE.toml`. The verbatim workstation scripts (`scripts/*.mjs`, `scripts/lab.sh`) are annotated GPL-2.0-or-later there, like the rest of the project. REUSE is a required check on tick-tock-shell's `main`; the component projects run it on every change but do not block merges on it.

## Milestone M3 (core interaction): in progress

- **Home pie and search** (tick-tock-home-search#2 to #4, merged): the eight home slices with their rings, the search overlay on KRunner, and `tick-tock-home` on Meta through its own KWin script. In progress: `org.ticktock.Home` `SummonAnchored`, `Menu()` and `Activate(path)` for The Timepiece, and Recent as recently used apps (maintainer decision, 2026-11-30).
- **Controls**: done for M3 and M5. All seven control types are built (dial, detent dial, flip slices, the A to Z reel, pull past the rim, color wheel, hub pad; tick-tock-controls#2 to #9, binding interface v3).
- **Themes** (tick-tock-themes#2 and #4, merged): theme format v1, the default look (Ember), a second theme (Petal), the sound latency check.
- The session starts `tick-tock-home`, `tick-tock-timepiece` and `tick-tock-notifications` (autostart entries in Tick-Tock's installed session defaults, `share/tick-tock/xdg`, which `tick-tock-session` puts in `XDG_CONFIG_DIRS` after `~/.config/tick-tock`). It also enables the home pie's KWin script and frees KWin 6.8's Meta+T ("Edit Tiles") for the Table's quick-select. Like the overlay, these are defaults that a user's own `~/.config` still overrides (open point 4).

## Milestone M4 (shell surfaces): in progress

- **The Timepiece** (tick-tock-timepiece#2 to #11, merged): the clock (on Plasma's own clock), status band and live status sources, the status pie through ControlHost, tray app pies and the tray settings window, the five clock faces, dodge, bead, sliver, behind-fullscreen, drag to a placement, and the home link. In progress: maintainer decisions of 2026-11-30 (Wi-Fi and Bluetooth flips with a hold-to-list, Meta+drag, the icon-only tray peek).
- **The Table** (tick-tock-table#2 to #8, merged): the empty Table, the Table pie, the widget overlay and the widget pie, Screens, the ring of desktops with previews and a wallpaper per desktop. In progress: the Table card (rule 5.6). Exit-check gap: the widget in the test is a local Plasma widget, not one downloaded from the KDE Store (no store access in the lab); it is on the Linux machine checklist.
- **Notifications** (tick-tock-notifications#2, #3 and #5, merged): bead and pill, countdown, docking and recall, the notification and history pies, every kind, activation tokens (with a fallback for KWindowSystem before 6.19, as on Debian 13).

## Milestone M5 (context and controls)

- Controls: done (above).
- Context pies (Prompt 9): not started yet. It needs the maintainer at the desktop app to start the session.

## Smoothness (from 2026-12-16)

- **`tick-tock-shell.integration.steady-motion`** plays 15 of the pies' and controls' animations with every component as pinned, and fails when one builds a shape or lays out a text again in more of its frames than its limit. That is what made the zoom and the pull lag on 2026-12-13.
  - It runs on Qt's null graphics backend: the real scene graph, no GPU, no clock. The same shares on Qt 6.8 and 6.12, and at a quarter of one core (79 s there, 21 s otherwise). A motion that moves nothing fails too.
  - `tests/rebuildwatch.h` does the counting with public Qt alone; any component's test may take it.
  - Its limits are today's values with some room, to be lowered as the components improve. Not steady yet, with what is built again: the reel's zoom (about 11 at each notch: the tick ring's three shapes, and in the reel its hub's text, the band's edges and Back's orbit); the dial's zoom (up to 12, all of the dial); the reel's spin (about 6 in half or more of its frames: names cut to the room they have at every angle).

- **`tools/smoothness`** measures the real programs: real input through KWin, 120 Hz, the Dell's GPU, and for each animation the wait for its first frame, the longest gap, the dropped frames and what each thread did (`tools/smoothness/README.md`). Run it on the Dell, through `dell-slot`. It gives no numbers when a scenario did not do what it says.
- **KWin's Scale effect is off in the harness** (2026-12-18), in its headless KWin's own `kwinrc`; a run with it loaded gives no numbers. Earlier numbers for openings and closings had it on.
- **First numbers**, the home pie with about 200 apps at 3440x1440 and 1.25, medians of three runs (ms):

| | main, early 16 December | with tick-tock-themes#155 | with the morph too |
|---|---|---|---|
| All apps: first frame after the click | 1153 | 641 | 29 |
| Reel zoom in: longest gap | 456 | 11 | 11 |
| Reel spin: frames dropped | 28 | 28 | 0 |
| Back from the reel: longest gap | 45 | 11 | 11 |
| Aiming round the pie: longest gap | 93 | 92 | 14 |
| Pie zoom in: longest gap | 203 | 191 | 105 |
| Submenu: first frame | 111 | 101 | 57 |

  The last column holds tick-tock-themes#156, tick-tock-controls#96 and #97 and tick-tock-home-search#111. Still over the budgets (PLACEHOLDERS): the first frame of the pie, of a submenu and of the search. The pie's zoom is smooth in every notch; its 105 ms come 340 ms after the last one, when the pie stands still and is laid out once at its final size.

## Sound (from 2026-12-16)

- **The harness** (`tools/sound`): real programs, real input, recorded from null sinks in a PipeWire of its own, so nothing is heard. For every sound: whether it was heard, when, how loud and whole; and what the program costs at rest. It takes every sound it knows out of the recording, so what is left is a fault. Hard cases as options: a call, a screen share, other cycle lengths, a changing output, a restarted sound server, a busy processor.
- **Budgets** (`tools/sound/budgets.json`) are PLACEHOLDERS.
- **Loops** (branch `sound-harness-loops`): the probe forwards tick-tock-themes' `SoundLoops` too (`loop`, `loopvolume`, `loopstop` lines), so the Table's ambiance takes the shell's own sound stream under the harness as it does in a session. The `ambiance` scenario measures 30 s and says which way the ambiance played. Needs tick-tock-themes' `sound-loops` PR merged first: the probe is built against its `soundbackend.h`. On the Dell: Qt's media player 184 to 190 wakeups and 17.4 to 17.8 ms a second, the stream 47 and 3.7 to 3.8 (tick-tock-table's `docs/status/2026-12-16-ambiance-stream.md`).
- **Not measured:** a real sound card's own delay, and how long it takes to wake after a silence.
- **The decisions of 2026-12-17** (round 32) are what the scenarios expect: the volume dial ticks with the fine glass tick, choosing a search result chimes, the Timepiece sounds as it folds for a maximized window and comes back (moved by the person it is silent), and the fullscreen scenario runs the Timepiece, which tells every program's sound gate. Measured on the new components: the A to Z reel at full speed -26.1 LUFS (was -22.9), under the select chime (-23.6).

## Qt Shader Tools (2026-12-16)

`ci/install-deps.sh` installs `qt6-shadertools` (Arch) and `qt6-shadertools-dev` (Ubuntu, Debian): tick-tock-themes compiles the morph's shaders with it, at build time only. Without it the build warns and the morph is a cross-fade. Not added for KDE neon, whose package name was not checked.

## GTK menu bars in their windows (2026-12-17, branch `gtk-menubar-in-window`)

The maintainer's decision of 2026-12-17: in a Tick-Tock session, menu bars are in their windows, GTK apps included; a plain Plasma login gets back what it had.

- **What hid them** (checked in nested sessions on Ubuntu 26.04, Arch and the Dell's Ubuntu 26.10, and with real Inkscape 1.4.3): the session runs Plasma's global-menu registrar (kded `appmenu`, which starts it because tick-tock-context-pies owns `org.kde.kappmenuview`). Plasma's GTK menu proxy (`gmenudbusmenuproxy`, plasma-workspace, the user unit `plasma-gmenudbusmenuproxy.service`) sees the registrar and writes `gtk-modules` += `appmenu-gtk-module` and `gtk-shell-shows-menubar=1` into `~/.config/gtk-3.0/settings.ini` (and the module into `~/.gtkrc-2.0`; nothing into `gtk-4.0`). kde-gtk-config's kded module hands `gtk-modules` to GTK 3 apps on Wayland (`org.gtk.Settings`), reading the file when kded starts, so it takes effect from the next login. appmenu-gtk-module then sees the registrar, sets `gtk-shell-shows-menubar` in the app and exports the bar over gtk-shell, which KWin does not read: a GtkApplication menu bar (Inkscape's) leaves the window and nothing shows it. The proxy, killed at logout, leaves the values in the file. GTK 4 has no modules and asks the compositor (gtk-shell) whether to show menu bars, so it keeps them.
- **The fix:** `tick-tock-session` keeps the proxy from running in its login (`session/systemd/plasma-gmenudbusmenuproxy.conf` as a runtime drop-in whose `ExecCondition` holds it back only while the process in `$XDG_RUNTIME_DIR/tick-tock/session.pid` is a running `tick-tock-session`; checked in a real systemd), and the new `tick-tock-gtk-menubar in-window` takes `appmenu-gtk-module` and `gtk-shell-shows-menubar` out of GTK's settings before Plasma starts, keeping what it took in `ticktockrc [Saved]`. At the end of the session (and from `--restore-plasma`) `tick-tock-gtk-menubar restore` puts them back, keeping modules kde-gtk-config added meanwhile, so Plasma's global-menu setup is as it was. The registrar keeps running for the menu-bar pie.
- **A user manager that outlives the session** (another login, lingering, logging out and straight into Plasma): startplasma puts its environment back at logout, and the session's end unsets `TICKTOCK_SESSION`, `PLASMA_DEFAULT_SHELL` and Tick-Tock's `QT_QPA_PLATFORMTHEME` in systemd and now empties `TICKTOCK_SESSION` in D-Bus's own activation environment. After a crash none of that runs, and startplasma imports the user manager's environment into the next login, so a plain Plasma login would have started Tick-Tock's autostart programs, shell and platform theme. Two guards: the proxy's drop-in checks the running session, not the variable; and `plasma-workspace/env/tick-tock-leftovers.sh` (sourced at every Plasma login, before that import) takes those three out of the user manager when they hold Tick-Tock's values and the login is not Tick-Tock's.
- **Next plain Plasma login:** it finds GTK's settings as the Plasma login before left them. With its global-menu applet, Plasma's proxy and kde-gtk-config work as before. After a Tick-Tock session that crashed before its cleanup, the values are out until the next Tick-Tock login's end or `--restore-plasma`; meanwhile Plasma's own proxy writes them again, and Wayland GTK apps get them from the following Plasma login.
- **Tests:** `session.gtk-menubar` (34 checks: the drop-in holds the proxy back while Plasma runs and lets it start once the session is gone, also when the drop-in and pid file are left behind; `TICKTOCK_SESSION` cleared for D-Bus; the leftovers script in a plain Plasma login, with values not Tick-Tock's, and in a Tick-Tock login; what is taken out of GTK's settings and put back, a module added meanwhile kept, a killed session, `--restore-plasma`); `e2e.gtk-menubar` in a headless nested KWin with the real kded appmenu and registrar, kde-gtk-config and appmenu-gtk-module: GTK 3 bars (a GtkMenuBar and a GtkApplication bar) and GTK 4's stay in their windows after the login step; without it the GtkApplication bar is gone. Passed on Ubuntu 26.04, Arch and the Dell (Plasma 6.7.5; no GTK 4 there). `ci/install-deps.sh` adds GTK 3 and 4 introspection, appmenu-gtk-module and kde-gtk-config.
- **Open:** on plasma-workspace master (2026-09), the proxy became a module of `plasma-kded6-x11`, which loads every `kf6/kded-x11` module with no per-module switch, so the drop-in will not reach it there. Check this when a Plasma release has it; the login and logout steps still apply.

## Next

- Start the context pies session (Prompt 9) and an input session for matrix format version 3.
- Pin moves after each round of component merges (tick-tock-shell#9).
- Design questions waiting for the maintainer, listed in each component's Open points: Timepiece 32, 38, 40, 41; controls 25, 27 to 32; themes (which second theme ships, default sounds, plates pp. 27 to 29).
- Run the Linux machine checklist below.

## Follow-ups for components without a running session

- **tick-tock-context-pies, the dynamic fallback pie** (maintainer decision, 2026-11-30): when no case-specific pie exists, a pie is built from the element's own context menu. This is added to Prompt 9 as task 5.
- **tick-tock-input, matrix format version 3** (additive, under `when: control`), as proposed in tick-tock-controls' `docs/status.md` (Interface needs):
  - `aim(angle, tilt)`: the left stick, for the color wheel.
  - `pull(amount 0 to 1)`: the right trigger, for pull past the rim.
  - `step2(±1)`: Left and Right on a control's second axis, for the hub pad.
  - A global `overlay` intent bound to a four-finger pinch out. Input's KWin script (declarative, for PinchGestureHandler on Plasma 6.4 and later) calls the Table's `org.ticktock.Table /Overlay Summon(output, held)` (rule 5.7).
  - `keydown K` and `keyup K` in `ticktock-fake-input`, for chords in end-to-end tests (the Timepiece and the Table carry temporary local copies).
- **tick-tock-pie-engine, menu format addition:** a flip slice may carry items that open on hold. The Timepiece's Wi-Fi and Bluetooth slices detect the hold locally until the engine has this (accepted in principle, 2026-11-30).

## Decisions at M0 (integration session; engineering only, no design)

- **FetchContent, not git submodules.** The pins live in one readable data file (`version-pins.txt`) that CI, scripts and reviewers read the same way; moving a pin is a one-line diff with no submodule state to commit or update; cloud sessions and CI need no `--recursive` clones; and `FETCHCONTENT_SOURCE_DIR_<NAME>` (wrapped as `TICKTOCK_LOCAL_SOURCES`) builds against local checkouts, which is how the lab and component sessions test unmerged work. The cost is network access at configure time, which every place that builds already has.
- **The version check** compares KWin's and plasmashell's feature release (major.minor) with `supported-plasma.conf`; both must be from the same release; versions x.y.80 and later count as the next release in development and are refused. `TICKTOCK_SKIP_PLASMA_CHECK=1` is for developers on a Plasma built from source (KDE foundations p. 12) and the future nightly job.
- **plasmashell's version** is read from Plasma's own `wayland-sessions/plasma.desktop` (`X-KDE-PluginInfo-Version`), which ships with plasmashell: `plasmashell --version` needs a display that a login session does not have yet (it hangs on Debian's 6.3 and crashes on Ubuntu's 6.6 without one). A 10-second offscreen `--version` is the fallback.
- **On refusal** the script logs to stderr and the journal and, as a best effort, shows the message with `kdialog` inside a bare `kwin_wayland`, then exits 1 so the login manager shows its greeter again. Unverified at a real login (checklist).
- **The shell package** is `org.ticktock.desktop`, copied from the oldest Plasma in range (6.6) with `X-Plasma-FallbackPackage: org.kde.plasma.desktop`, so a file a newer Plasma expects falls back to the installed desktop package.
- **The overlay folder** comes first in `XDG_CONFIG_DIRS`, as in Plasma Mobile's script, which the script follows and credits.
- **Privacy:** the design documents' copies in `docs/design/` and the handoff prompt name the maintainer by the public handle (Stealthx3) instead of their first name (PII-REDACTION-STANDARD). The live originals are unchanged.

## Open points

Questions the design documents do not answer, raised here with a placeholder in place; none is settled in code.

1. **Plasma 6.6 LTS from the start** (plan section 10; KF p. 16). `supported-plasma.conf` lists 6.6 because the approved range includes it; one line to remove if the answer is no.
2. **Supported-range CI (task 7.3).** Current: Arch Linux; previous (6.7): Ubuntu 26.10; LTS (6.6): Ubuntu 26.04. These images move with their distributions, so the matrix needs a look at each Plasma release.
3. **Nightly (task 7.3).** `nightly.yml` builds KDE neon unstable's packages, not a kde-builder build (it would not fit a hosted runner). The job prints the Plasma versions it got; failures are reported upstream by hand.
4. **The settings overlay only provides defaults.** KConfig gives `~/.config` priority over `XDG_CONFIG_DIRS`, so the desktop session's `~/.config/kwinrc` still wins over `~/.config/tick-tock/kwinrc`. Plasma Mobile handles this in its environment manager by writing immutable (`[$i]`) keys into its overlay. How Tick-Tock keeps its KWin and shell settings apart from the desktop's (KF p. 12 says "kept apart") needs a design answer; route to the KDE foundations owner.
5. **Escape hatches in an empty session.** The M0 shell has no panel, so leaving the session depends on KWin's and KDE's global shortcuts (Ctrl+Alt+Del for the logout screen). The plan names escape hatches as a check (Alt+Tab, recovery); which ones the empty session must offer before M1 is open. 7.2: `tick-tock-session` adds a `Restart=always` drop-in for its own login, because plasmashell exits 0 on SIGTERM and Plasma's `Restart=on-failure` would leave it down. `e2e.crash-recovery` covers the restart (systemd's rule applied by the test) and the logout screen opening; the Alt+Tab and Ctrl+Alt+Del keys stay a hand check.
6. **Placeholder names** chosen at M0, not by a design document: shell package `org.ticktock.desktop`, session name "Tick-Tock", CMake packages `TickTock<Component>`, QML URIs `org.ticktock.<component>`. To confirm or rename before they spread.
7. **The shell package needs plasma-desktop installed** (the folder-view containment in `defaults`, the activity switcher QML in `views/Desktop.qml`, and the fallback package). Fine on any Plasma desktop; whether release 1 should depend on it is for the Table (M4).
8. **Upstream packaging bugs** to report as KDE merge requests (KF p. 11): `LibNotificationManagerConfig.cmake` (plasma-workspace 6.8.3) and `PlasmaConfig.cmake` (libplasma 6.6.7) link `KF6::ConfigCore` without finding KF6Config. Worked around in tick-tock-notifications and tick-tock-table.
9. **Toolchain minimums** (CMake 3.24, Qt 6.8, KDE Frameworks 6.13) are the lowest Debian 13 brings; the real floor follows from point 1.
10. **layer-shell-qt** is released with Plasma, so by KF p. 10 it is host code, while the plan lists it under the pie engine (renderer). Where the pie's layer-shell surface lives is open (tick-tock-pie-engine status).
11. **Translations:** the copied QML keeps the `plasma_shell_org.kde.plasma.desktop` domain, so Plasma's installed translations apply. A Tick-Tock domain comes with the first Tick-Tock strings.
12. **KWin's real-time capability in containers:** `kwin_wayland` needs CAP_SYS_NICE in the container's bounding set (CI adds it). Nothing to decide; noted for anyone adding a CI job.
13. **Ember applied once also reaches a plain Plasma login.** The session applies the Ember global theme on the first Tick-Tock login (maintainer decisions 13 and 14, 2026-12-01). `plasma-apply-lookandfeel` writes into `~/.config/kdeglobals` and `~/.config/kdedefaults`, which a plain Plasma session reads too, so the same user's Plasma desktop turns Ember as well. Keeping them apart is open point 4's question. The same holds for points 14 and the title bar middle click (`kwinrc [MouseBindings]`, written only when empty). Since audit SH-06, each first-login write keeps the value it replaces in `ticktockrc [Saved]`, and `tick-tock-session --restore-plasma` puts them back unless the user changed them since (INSTALL.md, Uninstall).
14. **Meta+Tab is freed in the user's own kglobalshortcutsrc.** kglobalaccel reads only `~/.config/kglobalshortcutsrc`, so the session writes three entries there once (KWin's Walk Through Windows pair keep only Alt+Tab, and plasmashell's Walk through activities is unbound). A plain Plasma login afterwards keeps that change too (open point 4).
15. **Render node and skip gate in CI (audit SH-01).** Until 2026-12-07, no leg of the `plasma` job had a render node (not only Arch), and none had AT-SPI or python-gobject. So all 17 tick-tock-windows e2e tests, input's e2e.menubar-alt, and the controls and table e2e.atspi tests skipped on every leg, and ctest counted them as passes. Now the job adds a vgem render node and runs the distribution's container itself (as `nightly.yml` does); install-deps adds AT-SPI and python-gobject; and `ci/run-plasma.sh` fails a leg on any skip that `ci/allowed-skips.txt` does not allow (only Debian 13's e2e, which it does not run). PLAN 7.3 stays open until this gate is green on every leg.

## Checklist for the Linux machine (real hardware or a full login session)

The workstation runs Plasma 6.6.7, inside the supported range. Running Tick-Tock there is a host exception under the VM Lab Standard and needs the maintainer's OK each time.

- [ ] Install into `/usr` (the login manager reads `/usr/share/wayland-sessions`), pick **Tick-Tock** at the login screen, and log in: plasmashell runs `org.ticktock.desktop`, the desktop is empty (no panel), `~/.config/tick-tock` exists, and `systemctl --user show-environment` shows `XDG_CONFIG_DIRS` starting with it and `PLASMA_DEFAULT_SHELL=org.ticktock.desktop`.
- [ ] Leave that session with Ctrl+Alt+Del (open point 5) and confirm the normal Plasma session is unchanged afterwards (panels, `~/.config/plasma-org.kde.plasma.desktop-appletsrc`).
- [ ] Refusal at a real login: temporarily remove the `6.6` line from the installed `supported-plasma.conf`, log in to Tick-Tock: the message window appears and closing it returns to the login screen; `journalctl -t tick-tock-session` has the message. Restore the line.
- [ ] Nested window on the running desktop: `scripts/nested-session.sh --data build/share` opens a window with an empty Tick-Tock desktop; closing it leaves the running desktop untouched.
- [ ] Crash recovery and escape hatches (task 7.2): in a Tick-Tock session, `pkill plasmashell` brings the Tick-Tock shell back within seconds (not the desktop shell; `systemctl --user cat plasma-plasmashell.service` shows the `50-tick-tock.conf` drop-in); Alt+Tab switches windows; Ctrl+Alt+Del opens the logout screen. After logging out and into plain Plasma, the drop-in is gone.
- [ ] M1 first test on the real desktop: install, enable the KWin script `tick-tock-first-test` (System Settings, Window Management, KWin Scripts), run `tick-tock-first-test`, tap Meta: the pie of open windows opens at the pointer and a flick plus click switches windows. Note what Meta does when plasmashell's launcher also has it (open point: who owns Meta).
- [ ] M4: install a widget from the KDE Store and place it on the Table and in the overlay (Meta+Space).
- [ ] M1 with a pen and with a touch screen, if available: aim, select and the barrel button or press and hold for back.

## Interface needs

- None recorded yet. The shared interfaces (menu model, matrix data, theme format) start in M1 and later; changes to them come here for review.

## Ember for GTK and Qt apps: packaging (2026-12-17, branch `gtk-ember-packaging`)

For tick-tock-themes#174 and #176 (merged), once `version-pins.txt` includes them.
- **`debian/control`:** Build-Depends `sassc`, `python3-cairo`, `libkf6dbusaddons-dev`, `libkf6coreaddons-dev`; Recommends `kde-config-gtk-style` (the follower works through kde-gtk-config), `gtk2-engines-pixbuf` (the theme's GTK 2 part) and `librsvg2-common` (GTK loads the theme's SVG check marks with it).
- **`debian/rules`:** `-DTICKTOCK_THEMES_GTK=ON`, so a missing build tool fails the package instead of leaving the theme out. The same in CI (`plasma-free`, `ci/run-plasma.sh`, nightly).
- **`ci/install-deps.sh`:** the same build tools and frameworks in every leg's base; the plasma profile adds GTK 3, GTK 4, libadwaita, Xvfb and the SVG loader, so the theme's GTK tests run instead of being left out. Every name checked on Arch, Ubuntu 26.04 and 26.10 and Debian 13; tick-tock-themes' GTK tests pass on Debian 13 (GTK 4.18, libadwaita 1.7) with exactly these packages.
- **`scripts/package-proof.sh`:** the .deb must hold `/usr/share/themes/TickTockEmber` (GTK 3 and 4 sheets, `libadwaita/ember.css`) and the `ticktockgtk` kded plugin. It fails until the pin includes #174.
- **`docs/INSTALL.md`:** what the GTK theme follower does, and to leave Ember's colours before purging.
- **Ember's Qt style** (tick-tock-themes#176, `TickTockEmber`, over Breeze): configured with `-DTICKTOCK_THEMES_QT_STYLE=ON` (package, `ci/run-plasma.sh`, nightly; not the plasma-free leg, which builds no host layer); Recommends `kde-style-breeze`; `scripts/package-proof.sh` checks `/usr/lib/<triplet>/qt6/plugins/styles/ticktockember.so`. No new Build-Depends; the plasma profile installs Breeze's Qt style and qqc2-desktop-style so the style's test runs over Breeze and through Qt Quick instead of skipping those parts (names checked on Arch, Ubuntu 26.04 and 26.10 and Debian 13).

## The boot splash on System Settings' Boot Splash page (2026-12-18)

- **Problem:** Ubuntu's boot image takes the theme only from the alternative `default.plymouth`. The page (plymouth-kcm 6.6.4) selects a theme there only if it is already registered; otherwise it registers it and stops, and the old theme stays if the choice was manual.
- **`debian/tick-tock.postinst`** now registers `ember` and `ember-still` at priority 5, below every distribution's theme, and only beside another theme, so installing still selects nothing. Entries that exist are left as they are. A trigger on `/usr/share/plymouth/themes` does the same for themes installed later, and takes our entries back if the last other theme goes while the choice is automatic.
- **Boot image:** rebuilt on upgrade only if the distribution's own rule puts our theme in it (`Theme=` in `plymouthd.conf` counts on Debian, not on Ubuntu), and on removal if any kernel's image holds it (initramfs-tools or dracut).
- **Test:** `tests/package/test-boot-splash.sh`, in throwaway Ubuntu 26.04 and Debian 13 containers; CI runs it in `package.yml`.

## Dolphin's Copy To and Move To (2026-12-18, branch `feat/dolphin-copy-move`)

- Change 6 of the file pie proposal, approved by the maintainer: `session/xdg/dolphinrc` sets Dolphin's own `[ContextMenu] ShowCopyMoveMenu=true` in Tick-Tock sessions only, so that Organize in the file pie leads with Move To in Dolphin as on the desktop. It is a default: what someone chooses in Dolphin (Configure Dolphin, Context Menu) wins, and `~/.config/dolphinrc` is not written.
- Test: `tests/session/test-session-dolphin.sh`.

## Ember's lock screen (2026-12-20, branch `feat/ember-lockscreen`)

The maintainer asked for a lock screen for the default theme and decided its look on 2026-12-20: the plates blended with the first build, the ring as the clock, Plasma's own choice of actions, Ember's backdrop until a wallpaper is picked, no weather yet. `docs/lock-screen.md` describes it.

- **Done:** `contents/lockscreen/ember/`, shown with the global themes Ember and Ember Still only; the login screen's parts come from tick-tock-themes at build time; `LockScreen.qml` goes on to the next lock screen where one does not load.
- **With The Timepiece:** the greeter reads `RecallCount` and sends `UnlockFrom` (`docs/lock-screen.md`, "The handover"). The arrival after it is tick-tock-timepiece's; without it The Timepiece is simply there.
- **Size:** `Geometry.unitFor` from tick-tock-themes (the login screen's rule); the resting clock is a share of the screen's height.
- **The handover is sent with tick-tock-themes' `LastCall`:** up to Plasma 6.7 the greeter ends with `_exit()` at once, and an asynchronous call (Qt's or Plasma's D-Bus module) is still queued then and lost (2 of 6 in the greeter before). With it 4 of 4 in the greeter and 20 of 20 in `theHandoverIsNotLost`; the greeter ends about 100 ms after Enter either way.
- **Read with tick-tock-themes' `BusProperty`:** Plasma's D-Bus module drops answers whose reply object is collected first (`theCount` failed intermittently on Ubuntu and always on Debian).
- **Media controls** are on in this package's `config.xml`, as in Plasma's, and now in the settings page's own default too.
- **Fixed with it:** on Plasma 6.8 this package's lock screen (6.6's) does not load, and kscreenlocker 6.8.4's built-in one, which showed instead, did not take the right password (tested in a container with `--testing`). Now the installed Plasma's own shows there.
- **Merge order:** tick-tock-themes' `feat/ember-lockscreen`, then its pin here, then this. Until the pin moves, the configure step stops with a message that says so.
- **Tests:** `host.lock-screen` (Plasma 6.3, 6.6 and 6.8), `e2e.lock-screen` (the greeter itself). By hand in the greeter, with a made-up person and PAM: a wrong and the right password, the states, the lock pie against stand-ins for logind and the session services, a broken file.
- **The lock pie is spread evenly** (the maintainer, 2026-12-20): only the slices that are there, the first at 12, with no empty places; before, each had a fixed place and 4 o'clock was always empty. `thePieIsEven` checks 3, 4 and 5 slices where the engine draws them, `thePieWithOneSlice` the ring with one.
- **Fixed with it:** with several screens, opening the lock pie sent the login back to the clock until the pointer moved (seen in `host.lock-screen`, which has two): the pie takes the hover, and that read as the pointer gone to another screen.
- **Open:** not seen on real hardware (the Dell was off: nothing of it on a GPU), nor in a session that is locked for real; a fingerprint reader and a smartcard only with stand-ins; buttons for 6.8's other ways to unlock.
- **Seen, not changed:** tick-tock-table calls Plasma's D-Bus module with `interface:`, which it does not know (it is `iface`): those calls go out without an interface, which Qt services forgive and others do not; and its replies can be collected before they come, as above.
- **Open, not from this change:** on Plasma 6.7, this package's copy of Plasma's lock screen has no Sleep and Hibernate, as the greeter no longer offers them that way. The installed Plasma's own has.

## The Fedora 45 package (2026-12-22, branch `feat/fedora-package`)

- Asked by the maintainer: every package build also makes a Fedora 45 RPM. Findings and the mapping from `debian/` in `docs/packaging-fedora.md`.
- **Fedora 45 ships** Plasma and KWin 6.8.4 (inside the range, as the current release), Qt 6.12.1, KDE Frameworks 6.33, PipeWire 1.6.12, WirePlumber 0.5.19, Plymouth with dracut 111, and **plasma-login-manager** as the KDE edition's login manager; SDDM 0.21 is still packaged but not installed by default, so Ember's SDDM login theme is not shown on a stock install.
- **Built here:** `rpm/tick-tock.spec` (same checkout and pins as the `.deb`, version from `debian/changelog`, exact `kwin-libs` and `qt6-qtbase` pins), `rpm/build-rpm.sh` (fresh `fedora:45`, only the BuildRequires, `rpmlint`), `rpm/install-check.sh` (plain `fedora:45`: install, session file and binaries, `tick-tock-session --check`, remove clean), and the job `rpm` in `package.yml` (artifact `tick-tock-rpm`).
- **On the lab's Fedora 45 guest** (SELinux enforcing, real Plymouth and dracut): install, labels, session check, choosing the boot theme, upgrade, the os-release trigger and removal all pass (`tests/package/test-rpm-fedora-guest.sh`). It found two faults, fixed: `Recommends: plymouth-plugin-script` (the boot themes are script themes), and the os-release trigger is on `/usr/lib` (rpm never ran one on the file).
- **Open:** a `fedora` leg in `ci.yml` (proposed in the doc, not added); SDDM's default session and the handheld profile's autologin are in branch `feat/dev-unit-profiles` (below).
- **Login manager (the maintainer, 2026-12-22):** the RPM keeps `Suggests: sddm` and never switches anyone's login manager. Development units (the lab's Fedora guest, the Steam Deck) get SDDM with Ember's login screen from `scripts/deploy-dev-unit-fedora.sh --dev-unit`, which removes plasma-login-manager and logs what it changed. Checked on the guest after a reboot; snapshot `timespace-dev`.

## Development units: default session and profiles (2026-12-22, branch `feat/dev-unit-profiles`)

- `scripts/deploy-dev-unit-fedora.sh` makes Tick-Tock the session SDDM preselects (in SDDM's state file, since SDDM 0.21 has no default-session setting; a person's own choice stays), and takes `--profile handheld` (autologin into Tick-Tock for the unit's user) or `--profile desk` (autologin off). Checked on the lab's Fedora 45 guest: the greeter preselects Tick-Tock, handheld boots straight into the Tick-Tock session, desk takes autologin away; snapshot `timespace-dev-handheld`. Details in `docs/packaging-fedora.md`.
- Found on the way: the lab's console hook (`scripts/lab.sh`) blocks any graphical autologin session of the lab user on VT1; the fix belongs in the lab standard's master.

## Sora for the lock screen's time (2026-12-22, branch `feat/lock-sora`)

- **Decided** (the maintainer, 2026-12-22): the lock screen's large time is in Sora, Ember's display face (the font set of 2026-12-16, artbook 5.19). Only that: the date, the name, the field and the login screen stay Inter.
- **The time** is Sora ExtraLight and its AM or PM Sora Regular where Sora is installed, Inter (ExtraLight and Regular, as before) where it is not (`fontFamilies` and `sora` in `ember/EmberLockScreenUi.qml`). Sora is picked by its style name: `fonts-sora`'s files carry wrong weights, and `Font.ExtraLight` drew Sora ExtraBold (tick-tock-themes, `docs/fonts.md`). Sora's figures are as high as Inter's, so the digits stay in the middle of the ring.
- **Shipped:** `fonts-sora` is a Recommends of the `.deb` (Debian 13, Ubuntu 26.04 and 26.10). Fedora 45 has no Sora: the RPM builds tick-tock-themes with `-DTICKTOCK_THEMES_SORA=ON`, which installs Sora ExtraLight and Regular with the OFL in `/usr/share/fonts/tick-tock-sora/`, and its `License` adds `OFL-1.1`. That takes effect once the themes pin includes tick-tock-themes' `feat/lock-sora`; until then the option is unused and the RPM's lock screen falls back to Inter.
- **Tests:** `host.lock-screen` `theTimesFace`: the face Qt really draws (Sora ExtraLight and Regular where installed), Inter without Sora, and the digits' middle on the ring's line. CI's Debian and Ubuntu legs install `fonts-sora` (the Sora path); Arch has none (the Inter path). Checked in containers: Ubuntu 26.04 with `fonts-sora`, Arch with Inter, and Arch with the bundled files installed as on Fedora (found by fontconfig for the person and for an `sddm` user).
- **Fixed 2026-12-25 (branch `fix/lock-time-ink`):** `theTimesFace` failed on both Ubuntu legs at 2:1x UTC ("368.907 for 371") and passed at 1:5x and 2:0x. It measured the ink of the time on show, and Sora's round figures reach past the baseline and the cap height unevenly (0, 2 and 8 by up to 1.9 % of the size above, 0, 3, 5, 6 and 8 by 1.7 % below, 1 and 7 not at all), so the ink of "2:12" sits 3.5 px higher than that of "1:56" though the baseline is the same; 48 of the 720 times of a 12-hour clock passed the 2 px limit with Sora, none with Inter. The drawing was right: the time keeps one baseline and does not hop from minute to minute. The test now measures the ink of 1 and 7, which stand on the baseline and end at the cap height in both faces.
- **Open:** where else the font set applies is the maintainer's to decide (Figtree for text, Sora for headings, the hub's aimed name and window titles, IBM Plex Mono for fixed width).

## The notification server is started again after an abnormal exit (2026-12-24, branch `fix/notifications-restart`)

- **Found:** after an unlock the notification server ended with a Wayland protocol error (Qt exits 255, no signal), and its autostart unit stayed failed for the rest of the login: systemd's xdg-autostart generator writes `Restart=no`, and KCrash only restarts crashes by signal. Cause and fix of the crash itself: tick-tock-notifications, `docs/status/2026-12-24-output-removal-burst.md`.
- **Now:** a drop-in for the generated unit, `app-org.ticktock.Notifications@autostart.service.d/50-tick-tock-restart.conf` in the systemd user unit folder (`session/systemd/notifications-restart.conf`): `Restart=on-failure` after 2 s, at most three starts a minute (as the server's own crash guard allows KCrash), not after exit status 1 (the server saying it cannot run: another one owns its name, or its surface did not load). A KCrash restart stays in the unit's cgroup (`ExitType=cgroup`), so the two never both restart. Outside the Tick-Tock session `tick-tock-autostart` exits 0, so a plain Plasma login is unchanged. If another program took `org.freedesktop.Notifications` in the gap, the restarted server takes it when it is free (tick-tock-notifications); Plasma's own popups do not run in the session.
- **Tests:** `session.autostart`: the drop-in is installed under the generated unit's name, its settings, and `systemd-analyze verify` reads it on a unit written as the generator writes it.
- **Done 2026-12-25:** the other four components have the same drop-in (next section); the file is now `session/systemd/autostart-restart.conf`.

## Home, Timepiece, Windows and Context pies are started again after an abnormal exit (2026-12-25, branch `feat/restart-dropins-all`)

The maintainer decided on 2026-12-25 that the four other autostart components get the notification server's restart rule.

- **Now:** one drop-in, `session/systemd/autostart-restart.conf`, is installed as `50-tick-tock-restart.conf` for each unit systemd's xdg-autostart generator makes from `session/xdg/autostart`: `app-org.ticktock.Notifications@autostart.service`, `app-org.ticktock.Home@autostart.service`, `app-org.ticktock.Timepiece@autostart.service`, `app-org.ticktock.Windows@autostart.service` and `app-org.ticktock.ContextPies@autostart.service` (the list is `TICKTOCK_RESTARTED_AUTOSTART` in `session/CMakeLists.txt`). Settings unchanged: `Restart=on-failure` after 2 s, at most three starts a minute, not after exit status 1. The Home entry that gives the shortcuts back in a plain Plasma login (`org.ticktock.Home.GiveBackShortcuts`, from tick-tock-home-search) is a separate unit and has no drop-in.
- **Exit status 1 means the same in all four** (read at the pinned commits): it is their only deliberate failure, for the surface not loading (Home, Timepiece) or the D-Bus object or name not taken within 10 s (Home, Windows, Context pies). A deliberate quit is 0 or SIGTERM, SIGINT or SIGHUP, which systemd counts as clean: Home and Timepiece turn those signals into a normal quit, Windows and Context pies end by them. No component uses another code for a deliberate exit. Timepiece does not exit when `org.ticktock.Timepiece` is taken; it runs on without the name.
- **Packages:** the `.deb` takes the files as installed; `scripts/package-proof.sh` checks all five. The RPM's file list now owns the five drop-in folders (`app-org.ticktock.*`, which the folder pattern missed, so the notification server's folder was left after removal); `rpm/install-check.sh` checks the drop-ins after installing and that none are left after removal.
- **Tests:** `session.autostart`: every entry in `session/xdg/autostart` has a drop-in, its settings, and `systemd-analyze verify` reads it on each unit as the generator writes it. Checked in an Ubuntu 26.04 container (systemd 259): the generator names the five units as above; with a user manager, the real entries and `tick-tock-autostart`, a component ending by SIGSEGV or exit 255 is started three times and then stays failed, exit 1 is not restarted, and SIGTERM leaves it stopped.

## Ember's font set beyond the lock screen's time (2026-12-26, branch `feat/font-plates`)

- **Decided** (the maintainer, 2026-12-26, from pictures; planning folder Font-plates-2026-12-25): Figtree for text, Sora for names and titles, IBM Plex Mono for shortcuts and fixed width. The table is in tick-tock-themes `docs/fonts.md`.
- **Lock screen:** all its text but the time is in Figtree where installed, else Inter (`textFamily` in `ember/EmberLockScreenUi.qml`; also the battery and the music card). The time stays Sora ExtraLight. The lock pie's aimed name is in Sora SemiBold, by style name.
- **Widget errors:** the error text is in Plasma's fixed-width font (`Kirigami.Theme.fixedWidthFont`), not fontconfig's "monospace".
- **Packages:**
  - The `.deb` recommends `fonts-ibm-plex`, the RPM `ibm-plex-mono-fonts`.
  - Figtree comes with tick-tock-themes (`TICKTOCK_THEMES_FIGTREE`, on), since no supported distribution packages it.
  - The RPM's bundled Sora faces are now four.
- **Needs:** tick-tock-themes, tick-tock-timepiece, tick-tock-windows and tick-tock-home-search at their font-plates merges, in the pins.

## Two exit checks deferred to release 2 (2026-12-23, branch `docs/defer-pen-daily-use`)

- **Decided** (the maintainer, 2026-12-23): the pen row of 3.5 and the whole of 4.5 (daily use with no Plasma panel) are deferred, not passed. Both must pass before release 2 starts; neither holds up release 1.5. `docs/PLAN.md`, "Deferred checks".
- **Still due before release 1.5:** the other four rows of 3.5, 5.5 and 7.4.
- **Order** (the maintainer, 2026-12-23): the video pie and the Music pie wait until release 1.5's gesture and controller work is done, since its outcome guides the input methods that follow. `docs/PLAN.md`, "Order after release 1".
- **On-screen keyboard and game mode** (the maintainer, 2026-12-23): Tick-Tock's own on-screen keyboard is one of the steps before release 2; switching to a game mode is built during release 2.
- **Big-screen (10-foot) layout** (the maintainer, 2026-12-23): started midway through release 2, which ships a primitive version; fine-tuned and completed in release 3 (TV and HTPC).
- **Themes and IceTheme** (the maintainer, 2026-12-23): the third step between releases 1 and 2 builds out the other built-in themes and the IceTheme receiver. The receiver depends on IceTheme's own Qt receiver.

## The on-screen keyboard wherever text is typed (2026-12-31, branch `feat/osk-autoshow`)

The maintainer approved on 2026-12-31: with no real keyboard connected, Plasma Keyboard comes up for any text field that gets the focus, by any input, in the session, its lock screen and (development units) SDDM. This project's part: the session's wiring of tick-tock-input's helpers (its `docs/onscreen-keyboard.md`; tick-tock-input#65), the lock screen, the development units' greeter and the packages. tick-tock-themes has the SDDM button.

- **The watcher:** tick-tock-input's `keyboard-watcher` starts in the Tick-Tock session only, as the other components do: an autostart entry through `tick-tock-autostart` (`session/autostart/org.ticktock.KeyboardWatcher.desktop.in`; the build writes the watcher's path, `<libexecdir>/tick-tock/keyboard-watcher`, which is `/usr/libexec` on Fedora and `/usr/lib/<triplet>/libexec` on Debian and Ubuntu), with the restart drop-in. Its exit status 1 (another watcher runs, no session bus, no udev) is the one the drop-in does not restart. As an autostart unit it is ordered after `graphical-session.target`, which comes after `plasma-workspace.target`, `plasma-core.target` and KWin's unit, so at logout systemd stops it before KWin and it can give KWin back the user's own setting. After a crash, `tick-tock-leftovers.sh` runs `keyboard-watcher --restore` at the next plain Plasma login, before KWin reads kwinrc, when the watcher's state file is there.

- **Plasma Keyboard by default:** `session/xdg/kwinrc` sets `[Wayland] InputMethod` to Plasma Keyboard's desktop file, as Fedora's kde-settings do for every Plasma login, so Ubuntu has an on-screen keyboard in the Tick-Tock session too. Checked in a nested KWin 6.6.7: it picks it up (`available` true, Plasma Keyboard runs); a user's own empty value ("None") wins (System Settings writes one there because this default exists: KConfigXT keeps an empty value when a system file has the key; "None" chosen in a plain Plasma session, which does not read this file, deletes the key, and then the default applies in Tick-Tock); with the file missing (plasma-keyboard not installed) KWin runs no input method, as before. IBus and Fcitx are chosen in the same setting (their desktop files offer themselves there), so a person's choice of them wins the same way; set up through `QT_IM_MODULE`/`GTK_IM_MODULE` instead, apps talk to them directly and never ask KWin. Not added: a `VirtualKeyboardEnabled=false` default against Plasma's notice on KWin 6.6. KWin 6.7 and later read that key as visibility mode "never" where `VirtualKeyboardMode` is unset, which would turn off the keyboard for a finger.
- **Session (KWin 6.6 only):** `tick-tock-session` installs `session/systemd/plasma-kwin_wayland.conf` as a runtime drop-in on `plasma-kwin_wayland.service` for its own login (as the plasmashell and GTK menu proxy drop-ins are), so KWin alone starts with `KWIN_IM_SHOW_ALWAYS=1` and shows its input method for every text field, not only after a finger. Removed when the session ends; one a crashed session left is removed by `plasma-workspace/env/tick-tock-leftovers.sh` at the start of the next login that is not Tick-Tock's, before its KWin starts. A plain Plasma login is untouched, and the variable never reaches the user manager's environment. Only where tick-tock-input's keyboard watcher is installed: without it nothing would turn the keyboard off while a keyboard is connected, and every field would bring it up. KWin 6.7 and later replaced the variable with a visibility mode (`org.kde.kwin.VirtualKeyboard.mode`, `[Wayland] VirtualKeyboardMode`) and no longer read it (checked in KWin's 6.7 and 6.8 sources), so they get no drop-in; there the mode is tick-tock-input's watcher's. KWin started without systemd (`startkderc` `systemdBoot=false`) does not get it.
- **Lock screen:** the keyboard button does what Plasma 6.8's lock and login screens do: focus the field, then `forceActivate`; a second press sets `active` off. On KWin 6.6 it first turns `enabled` on where it is off (6.7 and later have no `enabled`; writing it there was an error before). With the keyboard up, the login moves up so the buttons stay above it. On KWin 6.6.7, `forceActivate` lets the panel show only once a finger or `KWIN_IM_SHOW_ALWAYS` allowed it: with the drop-in a mouse press shows it; without, KWin activates the input method and shows nothing (checked, picture 5 below). KWin 6.8's `forceActivate` shows it for any press.
- **The lock pie's Virtual Keyboard slice** (the maintainer, 2026-12-31): there whenever KWin has a keyboard, in its place; chosen by mouse, controller pointer or keys it shuts the pie, focuses the field and brings the keyboard up (the pie closing leaves it up), and while it is up it hides it. Icons `tt-virtualkeyboard` and `tt-virtualkeyboardoff`, as the text pie's item; the words stay Plasma's translated "Virtual Keyboard" (Plasma has words for showing and hiding it only from 6.8 on).
- **A background press hides the keyboard** until the field is chosen again (the maintainer, 2026-12-31), by mouse or finger. It stays hidden whatever moves the focus by itself; if KWin shows it anyway it is hidden again. A press in the field (also where it had the focus all along) or Tab or Shift+Tab into it from another control brings it back through `forceActivate`, since KWin does not show it again for a field that is already active. Keys still type into the password; a new lock starts fresh. Seen live on KWin 6.6.7, from the button, the pie and by itself, through going back to the clock and waking. KWin 6.8 is expected to behave the same (the same calls; `forceActivate` shows it in any mode), not seen live.
- **A finger does not hide the login** (2026-12-31): with two screens, the login goes when the pointer goes to the other one, which the lock screen sees as its hover ending. A finger's press ends the hover too, so with a pointer on the screen every tap faded the login out, and a press on a button right after a tap on the background met nothing. The hover ending by a touchscreen no longer counts (`host.lock-screen` `whatThePointerTakesAway`).
- **Development units (Fedora):** `scripts/deploy-dev-unit-fedora.sh` installs `plasma-keyboard` and, where `/usr/libexec/tick-tock/greeter-compositor` is installed (the RPM's libexecdir), writes `[General] InputMethod=` (empty, as Fedora's own file has it: SDDM's default `qtvirtualkeyboard` gives the greeter `QT_IM_MODULE=qtvirtualkeyboard`, and its fields would not ask KWin for text input) and `[Wayland] CompositorCommand=` that wrapper with the arguments of Fedora's own command (read from `sddm-wayland-plasma`'s `plasma-wayland.conf`, with `--inputmethod plasma-keyboard` added if it lacks one) into its `10-tick-tock-dev-unit.conf`. Without the wrapper Fedora's command stays and the log says so. The RPM still changes no login manager.
- **Packages:** `plasma-keyboard` is a Recommends of the `.deb` and the RPM. Both take tick-tock-input's helpers in `<libexecdir>/tick-tock/` and its `share/tick-tock/greeter-osk/kwinrc` without a change: the `.deb` is one binary package of everything installed, and the RPM's file list is made from the installed tree (both folders match its `tick-tock` pattern).
- **Plasma's notice:** on KWin 6.6 each `enabled` change makes plasmashell show "On-Screen Keyboard Activated" or "Deactivated" (`Osd::virtualKeyboardEnabledChanged`, meant for plugging a keyboard in and out), so the watcher's changes show it at login and at each plug or unplug. On 6.7 and later KWin asks plasmashell for `VirtualKeyboardModeChanged`, which plasmashell 6.8 does not have, so nothing shows (read in the sources; not seen live).
- **Tests:** `session.osk` (23 checks, among them no drop-in without the watcher and the watcher's `--restore` from the leftovers script only after a crash; the drop-in on 6.6 while Plasma runs, its content, not in Plasma's environment, gone afterwards; none on 6.7 and 6.8; a missing file only warns; the leftovers script in a plain and a Tick-Tock login; `systemd-analyze verify`). `session.autostart` covers the watcher's entry as the build writes it; `session.kwinrc` the input method default and that the user's own value ("None", Fcitx 5) wins. `host.lock-screen` `theKeyboardSlice` (the slice by mouse and by keys, up and away, its icons) and `theBackgroundTakesTheKeyboardAway` (mouse and finger; nothing by itself brings it back; a press in the field or Shift+Tab into it does; keys still type; a new lock starts fresh). `host.lock-screen` `theKeyboardButton`: a KWin stand-in on the test's bus, matched to the installed Plasma's module; a mouse click turns on and `forceActivate`s with the field focused, the next sets `active` off, Space and Return on the button do the same. Passed in an Ubuntu 26.04 container (Plasma 6.6.7) with the other session and lock-screen tests and the nested lock-screen and shell-package e2e tests, and the whole lock-screen test (93) also on Arch (Plasma 6.8.4, no `enabled`).
- **Blank keys in the first pictures:** the harness gave Plasma Keyboard no platform theme and no icon theme, so Qt looked its `-symbolic` icons up in hicolor only. With what a Tick-Tock session gives KWin's children (`QT_QPA_PLATFORMTHEME=ticktock`, Ember's icons and colours) every glyph shows, light on Ember's dark keys; Ember's theme inherits Breeze Dark, which has the `-symbolic` names. Not a fault of the session.
- **Seen live (nested KWin 6.6.7 on Xvfb, `kscreenlocker_greet --testing`, Plasma Keyboard 6.6.6, mouse clicks only):** with `KWIN_IM_SHOW_ALWAYS=1` the keyboard comes up by itself on the password field; with the keyboard off at start, one click on the button brings it up and a second takes it away. Pictures are kept outside the repository.
- **Open:** on KWin 6.6, plasmashell's "On-Screen Keyboard Deactivated" notice at each login with a keyboard connected, when the watcher turns `enabled` off. The greeter on Fedora's KWin 6.8 needs the visibility mode, not `KWIN_IM_SHOW_ALWAYS` (greeter-compositor, tick-tock-input). SDDM and the Deck are still to be checked on the device.

## Release 2 work starts (2026-12-31, branch `docs/release-2-start`)

- **Decided** (the maintainer, 2026-12-31): release 2 work starts after pins round 51, with touch gestures for the Steam Deck first. IceTheme no longer holds up any other step; its receiver is added when IceTheme is ready.
- **Changes the 2026-12-23 entry above:** the pen row of 3.5 and the whole of 4.5 no longer hold up the start of release 2 work. They must pass before release 2 ships.

## The lock screen picture's press and hold (2026-12-31, branch `feat/touch-holds`)

The hold on the picture was Qt's own: 800 ms, with no limit on how far the press moves. It opened the lock pie, and the slide and the lift after it did nothing. It is now the gesture vocabulary's shared one, and hold, slide, lift on the lock pie is one stroke (artbook rule 2.17). `docs/lock-screen.md`, "The lock pie".

- **`ember/HoldArea.qml`:** a MouseArea that gives one result for a press, `tapped` or `held`, or neither. The events' own times decide, so a busy computer neither turns a quick tap into a hold nor loses a hold whose lift came before the timer. A second finger (`ember/Fingers.qml`) or a lost touch gives neither. The same two files are in tick-tock-windows, tick-tock-home-search and tick-tock-notifications.
- **The lock screen still loads without tick-tock-input:** only the lock pie imports it, in its Loader, and the shared numbers come from there. Until then the picture has the same two numbers of its own.
- **With the mouse:** the pie comes after 500 ms instead of 800 ms, and no longer once the press has moved more than 12 px; a held left button goes on as the stroke. Clicks, the right button and the keys are as they were. The pie is loaded as the picture is pressed, not as it is let go.
- **Two screens:** a slice chosen by such a stroke hid the login, since the closing pie takes the hover from the lock screen. The login now stays until the pie is gone.
- **Tests:** `host.lock-screen` `thePictureHeld` (by finger and by mouse), `theSharedHold`, `withoutTheInputModule` (not there, and broken in four ways); `e2e.lock-screen` runs kscreenlocker's own greeter without tick-tock-input.
- **Pins:** this builds and passes with tick-tock-input at the present pin, which has no `GestureValues` yet: `theSharedHold` is skipped there. The numbers follow tick-tock-input once its pin has matrix format 16.
- **Open:** a press that moved more than 12 px and is let go on the picture still opens the pie, as in any MouseArea; the vocabulary does not say. The two files could live in tick-tock-input instead of in four repositories.

## Child rings for a finger on a PC handheld (2026-12-31, branch `feat/handheld-rings`)

The device matrix gives a handheld's touch screen child rings (`docs/design/device-input-matrix.md`), but every surface opened its pies as node chains. This is the lock pie's part; each component has its own status entry of the same day.

- **The lock pie** opens in the touch screen's mode when a finger asks for it, else as a node chain. It has no submenus, so nothing looks different. The password field still loads without tick-tock-input.
- **Merge order:** tick-tock-pie-engine (rings stay on the screen); The Timepiece, home and search, the context pies, the notifications and this, in any order; tick-tock-table; tick-tock-input last, which turns the handheld's rows on by default on a handheld. One pins round can take them all.
- **A desktop** keeps its node chains.
- **Tests:** `host.lock-screen` `theLockPiesMode`, and the same as a handheld in `host.lock-screen-handheld`, with the picture's hold and the password without tick-tock-input.
- **Open:** not tried on a real handheld.
