# Tick-Tock Release 1 development plan: the desktop shell

Nov 29, 2026

## About this plan

Release 1 is the first shipping version of Tick-Tock: a replacement for the Plasma shell on desktop and laptop computers, on Linux only. This plan gathers everything in the existing project documentation that bears on that release and arranges it as a plan for building it: what is in scope, the architecture and host, the eleven components in build order, the milestones, the working methods, testing, the technical risks, and the questions that are still open.

The plan adds no new design. Every design rule, decision and technical finding below comes from an existing document and carries a citation in square brackets. Where the sources disagree with each other, the disagreement is listed under "Conflicts between sources" rather than settled here. Where this plan sets something of its own, such as the milestone order, it says so; the plan as a whole was approved on 29 November (18:03 UTC).

### Source key

| Key | Document | Version used | Where |
|---|---|---|---|
| CS | *Tick-Tock case study: doing it better, or differently* | 77-page PDF of 29 Nov 2026, citing artbook ed. 5.9; page numbers are PDF pages | `reports/Tick-Tock-case-study.pdf` |
| KF | *KDE foundations: what to fork, and how to live beside Plasma* | 17-page PDF of 29 Nov 2026; plan approved 29 Nov | `reports/KDE-foundations.pdf` |
| AB | *Tick-Tock artbook* | Edition 5.9, 211 pages; rules cited by number (rule 4.17 is the 17th rule of chapter 4) | `tick-tock-artbook/out/tick-tock-artbook-ed5.9.pdf` |
| MS | Motion studies | Version 53, with `brief.md` and `guesses.md` | [artifact](https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj); `tick-tock-mockups/motion/` |
| MX | Tick-Tock device and input matrix | Revision 85 | [artifact](https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm) |
| SL | Tick-Tock shell settings | Revision 45 | [artifact](https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R) |
| DL | Tick-Tock decision log | Revision 190 (header dated 28 Nov) | [artifact](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA) |
| XC | Documentation cross-check, 29 November | Revision 1 | [artifact](https://claude.ai/artifact/UAeAJQ4tjUCLow2stMMutB) |
| PN | Planning phase folder notes | `The timepiece.png` (placement sketch) and *Scale Independence in Marking Menus* (Kurtenbach et al.) | `Tick-Tock/Planning phase/` |

## 1. Release 1 at a glance

- **What ships:** the Tick-Tock shell for desktops and laptops, on KDE Plasma on Linux, Wayland only [CS p. 14, "Release 1: the desktop"; CS p. 5, Foreword]. It is installed as its own login session beside the system's Plasma session [KF p. 12].
- **Inputs:** mouse, touchpad, keyboard, pen and touch screen [CS p. 14]. Desktop and laptop touch screens were added to release 1 on 29 November [CS pp. 14 and 17].
- **What it builds:** ten of the eleven components at desktop scope; the video pie and the Music slice's media pie move to after release 1 (Stealthx3, 29 Nov, 17:50 UTC). The pie engine gets both pie modes from the start, because the keyboard-only row already uses child rings [CS p. 14].
- **Why first:** the shell package, KWin and plasmashell's plumbing are richest on the desktop, and every later release reuses this one [CS p. 14].
- **First technical test:** a prototype shell package that opens a pie at the cursor on a global shortcut and lists and activates windows, on Plasma Wayland, with no KWin plugin [CS p. 11, "Architecture"; CS p. 20, "Recommendation"].
- **Joining KDE:** the project applies to the KDE Incubator once release 1 is complete (Stealthx3, 29 Nov, 18:02 UTC). This replaces the earlier plan to apply after the first desktop prototype [KF p. 14; CS p. 21, "Forks, repositories and other KDE versions"].
- **License:** GPL-2.0-or-later for every part (decided 29 Nov) [KF p. 15; CS p. 5].

### Release order around it

Release 1 is the desktop; release 2 adds controllers and PC handhelds; release 3 adds TV and HTPC. That order was decided on 29 November; releases 4 (Linux tablets and phones) and 5 (flat XR on the Steam Frame) and the later hosts are recommended, not decided [CS pp. 14 to 17, "Roadmap"]. All five Linux releases run the same Plasma shell package [CS p. 14]. Release 1 therefore has to leave room for the later rows of the matrix without building them.

## 2. Scope

### Form factor and platform

- Desktops and laptops on KDE Plasma, Wayland only. Plasma 6.8 dropped the X11 session; X11 apps still run through Xwayland [CS p. 18, "Plasma today"].
- Plasma 6.8 is the current stable release (6.8.0 on 14 Oct 2026), built on Qt 6.11 and KDE Frameworks 6.30; 6.9 is due on 23 Feb 2027; 6.6 is the long-term release, supported until about Feb 2029 [CS p. 18; KF p. 2].
- Supported Plasma range: the current release, the previous one, and the 6.6 long-term release; the session refuses to start outside that range [KF pp. 10 and 12]. Whether 6.6 is covered from release 1 onward is an open point [KF p. 16] (see section 10).
- x86-64 is the release 1 build target [CS p. 14, "The path at a glance"].

### Inputs: the release 1 rows of the device and input matrix

Pointers that travel get node chains; inputs that step get child rings [MX, intro; AB rule 1.9, p. 12]. The mode switches the moment the active input changes [MX; AB p. 19]. The rows below are the desktop rows in release 1 [MX rev. 85; CS p. 32, "Pie modes by device and input"].

| Input | Pie mode | Home pie | Context pie | Aim, then select | Back and out |
|---|---|---|---|---|---|
| Mouse | Node chain | Meta at the pointer, or click the clock | Right-click | Pointer direction from the hub; release or click | Click a parent node; Esc or right-click goes back a level, then closes |
| Touchpad | Node chain | Meta, or tap the clock | Two-finger tap; three-finger click (a middle click) on a title bar for the window pie (maintainer, 2026-12-04) | Pointer direction; release or tap | Tap a parent node; Esc or a two-finger tap |
| Keyboard only | Child ring | Meta at the pointer (maintainer, 2026-12-04) | Menu key or Shift+F10 at the focus or caret | Arrow keys step one slice; Enter or a Ctrl, Alt or Meta quick-select | Esc goes back a level, then closes |
| Pen | Node chain | Tap the clock, or Meta | Barrel button | Pen direction; lift | Tap a parent node; the barrel button cancels |
| Touch screen | Node chain (guess, as on tablets) | Tap the clock, or press it and slide | Press and hold | Drag toward a slice; lift | Tap a parent node; press and hold cancels; a tap on the hub goes home |

Rules every row shares in release 1:

- **Hit targets reach the screen edge.** Each slice's target is its whole angular sector from the hub out to the screen edge; a click, tap or release anywhere in it selects [AB rule 1.12, p. 13; MX "Hit targets and cancel"].
- **Cancel** is a return to the hub before release, Esc, or the input's right-click action. Inside a submenu, Esc and right-click go back one level; at the top level they close the pie (decided 29 Nov, 17:27 UTC) [MX; CS p. 26; MS v53].
- **An open pie takes all hardware input** until it is dismissed; unbound input is ignored and a matching shortcut triggers its slice; a pie may declare a pass-through exception [AB rule 1.11, p. 12; CS p. 32].
- **Typing searches** and Ctrl, Alt or Meta combinations quick-select [AB rules 2.35 and 2.44; MX "Typing and quick-selects"].
- **Meta always opens the home pie,** even over fullscreen apps and games [CS p. 49; AB rule 4.21].

### Out of scope for release 1

- **The desktop controller row** (hold Guide 2 s, hold Menu 2 s, stick aim, B back) belongs to release 2, together with gamepad capture [CS pp. 16 and 17, "Every matrix row has a release" and "What each release asks of the components"]. See section 9 for where other sources still list it on the desktop.
- PC handhelds, TV and HTPC, tablets and phones, XR, the watch, Android and Windows [CS p. 14].
- Hosts other than KDE Plasma, and search providers other than KRunner [CS p. 37].
- Legacy XEmbed tray icons (never supported) [AB rule 4.16; CS p. 48].
- Flatpak packaging of the shell, which cannot work because KWin refuses its privileged protocols to sandboxed clients [KF p. 13; CS p. 74].
- Plasma 5 [KF p. 13].
- **The video pie** (the letterbox arc, component 10) and **the music pie** opened by the home pie's Music slice, which controls whatever media is playing [AB rule 1.5; project wishlist, 29 Nov]. Both move to after release 1 (Stealthx3, 29 Nov, 17:50 UTC). The case study's roadmap placed the letterbox arc in release 1 [CS p. 15]; that roadmap is being updated by its owning thread. The Music slice keeps its slot on the home pie (seventh clockwise from the top), dimmed, so the home pie's directions do not change when it arrives (interpretation, following AB rules 2.28 and 2.30).

## 3. Decisions this plan rests on

| Decision | Settled | Source |
|---|---|---|
| Release 1 is desktop and laptop, Linux only; Plasma first | 29 Nov | CS pp. 5 and 14 |
| Desktop and laptop touch screens are in release 1; they use node chains (the mode is a guess) | 29 Nov | CS pp. 14 and 17; MX |
| Release 2 controllers and PC handhelds, release 3 TV | 29 Nov | CS p. 14 |
| Fork none of KWin, plasma-workspace, libplasma or KRunner; copy only leaf pieces | 29 Nov (approved) | KF pp. 9 and 15; CS p. 21 |
| Run as its own login session on the installed Plasma; support current, previous and 6.6 LTS | 29 Nov (approved) | KF pp. 12 and 15 |
| Three layers (core, renderer, Plasma host) | 29 Nov (approved as part of the KF plan) | KF p. 10 |
| One GitHub project per component, plus an integration project; this replaces the one-repository layout of the KDE foundations plan | 29 Nov, 17:57 UTC | Stealthx3, in this plan's thread; supersedes KF p. 10 |
| Every Tick-Tock GitHub project is public until Stealthx3 says otherwise (replaces "private for now" of 17:59 UTC) | 29 Nov, 18:08 UTC | Stealthx3, in this plan's thread |
| Claude Code creates the GitHub projects, as the first step of the integration session | 29 Nov, 18:08 UTC | Stealthx3, in this plan's thread |
| License GPL-2.0-or-later for every part | 29 Nov | KF p. 15; CS p. 5 |
| Apply to the KDE Incubator once release 1 is complete (replaces "after the first desktop prototype") | 29 Nov, 18:02 UTC | Stealthx3, in this plan's thread; replaces KF p. 14 |
| No taskbar; the Exposé-style window overview is the only switcher | 28 and 29 Nov | AB rules 1.1, 5.13 to 5.15; CS p. 54 |
| Esc, right-click and B go back one level in a submenu | 29 Nov, 17:27 UTC | CS p. 26; MX; MS v53 |
| Default animation speed is the half-speed look (bloom 280 ms) | 29 Nov | MS brief "Timing"; SL "Animation speed"; CS p. 63 |
| Sound on by default, every sound with a visual partner, silent behind fullscreen and under Do not disturb | 29 Nov | AB rule 1.18; SL "Sound" |
| The video pie and the music pie move to after release 1 | 29 Nov, 17:50 UTC | Stealthx3, in this plan's thread |
| This plan, including the milestones, the thread split and the Claude Code handoff | 29 Nov, 18:03 UTC | Stealthx3, in this plan's thread |
| Pull requests go through the integration session, which reviews them and merges them once required checks pass; threads never merge their own; no human review | 29 and 30 Nov | the maintainer, in the integration thread |
| A disposable Dell Latitude E5470 (Intel graphics, Plasma 6.7) is the lab for real hardware and the live session; the VM guest stays for the Arch and Ubuntu containers | 30 Nov | the maintainer |
| Status pie: Wi-Fi and Bluetooth are flip slices, held for a list of networks or devices; Tray apps lists every tray app, hidden ones included | 30 Nov | the maintainer; AB 4.13 (ed. 5.12) |
| Moving The Timepiece: hold still 600 ms, or Meta+drag; the tray peek is the icon alone at its spot; tray settings gain Per screen and On a schedule; the microphone glyph is in release 1 | 30 Nov | the maintainer; AB 4.12, 4.15, 4.20 |
| The home pie's Recent holds recently used apps | 30 Nov | the maintainer; AB 1.5 |
| Release 1 ships Ember as its only theme; feedback sounds use the session's default audio quantum | 30 Nov | the maintainer; AB 1.17 |
| Themes are partial: every themeable part is optional and falls back to Ember, the default. A setting chooses the theme source: Tick-Tock's own themes (default; later an IceTheme receiver) or the Plasma theme, with Ember filling the rest | 30 Nov | the maintainer |
| Context pies use category slices with submenus wherever possible, in fixed places; the file pie's eight categories (Open, Share, Organize, Mark, Remove, Info, Edit, More); on an image, Organize leads with Set as wallpaper | 30 Nov | the maintainer; AB 2.17 (ed. 5.12) |
| An element with no pie of its own gets a dynamic pie built from its own context menu (DBusMenu, or Qt menus through a platform theme bridge) | 30 Nov | the maintainer; AB 2.17 |
| The window pie is the title bar's context pie and its eight slices are categories (Shade dropped: KWin 6 has none). The hook: the maintainer files a KWin merge request adding windowMenuRequested to scripting; until KDE merges it, a small KWin plugin is the one allowed compiled exception | 30 Nov | the maintainer; CS p. 44 |
| The window pie inside the overview and the Alt+Tab deck is drawn by Tick-Tock's Qt-only QML modules loaded into KWin's QML engine (not a KWin plugin) | 30 Nov | the maintainer; AB 5.18 |
| The detent dial takes uneven stops; release 1 adds two built-in bindings, accent color (color wheel) and night light (hub pad), to volume and brightness (extends section 5.4) | 30 Nov | the maintainer; AB 2.11, 2.13, 2.16 |
| The Table: New ▸ Folder and File are created then renamed in place; a right-click on any widget opens the widget pie, with the widget's own actions inside; Add widget becomes a Widgets category (Add, Manage, Remove) | 30 Nov | the maintainer; AB 2.39, 5.5 |
| The widget overlay's four-finger pinch belongs to the input layer; the desktop controller row stays in release 2, as a draft file release 1 does not load | 30 Nov | integration session, following plan section 9 |

## 4. Architecture and the desktop host

### The three layers

| Layer | Holds | Depends on | Ships as |
|---|---|---|---|
| Core | Menu and context model, action and workflow engine, input intents, layout rules, theme format; a versioned data format | C++ standard library, optionally Qt Core | A library with its own version |
| Renderer | The QML pie, controls, Timepiece and overlays | Qt 6, Kirigami and other KDE Frameworks (binary compatible across KF6) | A QML module per Frameworks major version |
| Plasma host | Shell package, Table containment, KWin scene effects and scripts, session files, settings overlay | libplasma, plasma-activities, libtaskmanager, libnotificationmanager, KWin scripting, plasma-wayland-protocols | Versioned and branched with Plasma |

[KF p. 10, "Three layers by stability"; CS pp. 10 and 11, "Architecture"]

Dependencies point one way only: host to renderer to core. CI enforces this by building the core and renderer with no Plasma packages installed [KF p. 10]. The engine sits behind a platform interface modeled on Kando's `Backend` class: get context, list and activate windows, launch, simulate input, own the home key [CS p. 11]. The menu format is versioned from the first release, a lesson from Kando's schema migrations [CS p. 10, "How Tick-Tock does it better"].

### How Tick-Tock replaces the Plasma shell

- **A custom plasmashell shell package**, started from a copy of `org.kde.plasma.desktop`, renamed, and selected with `PLASMA_DEFAULT_SHELL` [CS p. 18, "Three ways to replace plasmashell", option 1; CS p. 20, "Recommendation"]. It inherits plasmashell's access to KWin's privileged protocols, its ownership of Meta as a global shortcut, its restart path (`plasma-plasmashell.service` with `Restart=on-failure`, plus KCrash) and the whole Plasma widget ecosystem [CS pp. 18 to 20].
- **A login session of its own.** A `tick-tock.desktop` session file runs a script that puts `~/.config/tick-tock` first in `XDG_CONFIG_DIRS`, checks the installed KWin and plasmashell versions against the supported range, sets `PLASMA_DEFAULT_SHELL` and runs `startplasma-wayland` [KF p. 12]. People choose Plasma or Tick-Tock at login.
- **No compiled KWin plugins.** The window overview and Alt+Tab use QML scene effects, KWin scripts and window-switcher packages [KF p. 9; CS p. 54]. The one known exception is opening the window pie in place of KWin's title bar menu, which likely needs a small KWin hook or a shell-supplied decoration, kept as small as possible [CS p. 44, "One conflict with the lineage advice"].
- **Upstream first.** A change Tick-Tock needs inside KWin, plasmashell or KRunner is written as an upstream merge request; while in review it may sit in a short `patches/` queue, each patch linked to its request [KF p. 11].
- **Copied leaf pieces:** the QML of KWin's Overview effect as the start of the window overview, and Plasma Mobile's session and settings-overlay pattern; Milou's result list is read as a reference only [KF pp. 2 and 9].

### Repositories and branches

Each component is its own GitHub project, and one integration project ties them together (Stealthx3, 29 Nov, 17:57 UTC). This replaces the single repository with `core/`, `renderer/` and `hosts/plasma/` in the KDE foundations plan [KF p. 10]; the three layers and their one-way dependency direction stay as approved, but now inside each project. Every project is public on GitHub until Stealthx3 says otherwise (Stealthx3, 29 Nov, 18:08 UTC).

| Project | Component | Owns | Depends on |
|---|---|---|---|
| `tick-tock-shell` | Integration and Plasma host (section 4) | Shell package, `tick-tock.desktop` session and script, CI across Plasma versions, version pins of every project, `docs/design-sources.md`, review of shared-interface changes, the release | Every component project |
| `tick-tock-pie-engine` | 5.1 Pie engine | The menu model and its data format | None |
| `tick-tock-input` | 5.2 Input layer | The matrix data | `tick-tock-pie-engine` |
| `tick-tock-home-search` | 5.3 Home pie and search | | Engine, input |
| `tick-tock-controls` | 5.4 Controls | | Engine, input |
| `tick-tock-context-pies` | 5.5 Context pies | | Engine, input; the reel from controls |
| `tick-tock-timepiece` | 5.6 The Timepiece | | Engine, controls, context pies |
| `tick-tock-notifications` | 5.7 Notifications | | Engine, Timepiece (recall button) |
| `tick-tock-windows` | 5.8 Windows | | Engine, context pies, Timepiece (overview button) |
| `tick-tock-table` | 5.9 The Table and widgets | | Engine, context pies |
| `tick-tock-themes` | 5.11 Themes and customization | The theme format | Engine, and every component's settings |

Dependencies follow the component table [CS p. 12]. The video pie (5.10) gets its own project after release 1.

- **Layers inside a project.** A project holds only the layers it needs, as separate CMake targets: core code with no Qt GUI or Plasma dependency, renderer code on Qt 6 and KDE Frameworks, host code on Plasma [KF p. 10]. Host code a component needs, such as a KWin script or the Table containment, lives in that component's project; `tick-tock-shell` owns the session and the shell package that loads them.
- **Linking projects.** Each project installs a versioned CMake package (`find_package(TickTockPieEngine 0.x REQUIRED)` and so on) and a QML module. In development `tick-tock-shell` pulls every project at the pinned commit as a CMake `FetchContent` dependency or a git submodule, so one build covers the whole shell. Shared formats carry a version number from the first commit [CS p. 10].
- **Version pins.** `tick-tock-shell` records the exact version of every component project that makes up a release, and its CI is the one place where all of them are built and tested together.
- **Plasma branches.** Only host code follows Plasma's versions: `master` builds against Plasma's development branch, with one stable branch per supported Plasma release [KF p. 10]. Core and renderer code in the component projects versions on its own.
- **CI.** Every component project builds and tests on its own, and its core and renderer targets build with no Plasma packages installed [KF p. 10]. `tick-tock-shell` runs the nightly build against Plasma's development branch and runs every change against each supported release [KF p. 11].
- **Public.** Every project is public from its first push, until Stealthx3 says otherwise; no session changes a project's visibility on its own. Because everything is public, nothing secret is ever committed: no tokens, keys, personal paths or credentials, and CI secrets live only in GitHub's secret store.
- **Licensing.** Copied files keep their SPDX headers; KDE's licensing policy asks for REUSE-style SPDX headers on every file before KDE Review [KF pp. 9 and 14].
- **Joining KDE later.** Joining KDE means moving the Plasma host to KDE's GitLab [KF p. 14]. Separate projects can move one at a time or be merged back into fewer projects if KDE asks; this is a check for the application after release 1.

**Trade-offs of one project per component.** Each project has a clear owner, its own history and CI, and a Claude Code session that sees only its own code. The cost is more setup (eleven projects with CI), changes to a shared interface that touch several projects at once and must land in order, and version pins to keep current. The integration project carries that cost so component sessions do not.

**Local folders.** The eleven project folders exist on Stealthx3's computer under `Projects/Git/`, each with `README.md` (scope, dependencies, prototype, done check, sources), `CLAUDE.md` (standing rules) and `docs/status.md`. They are plain folders: the integration session in Claude Code turns each one into a git repository, creates its public GitHub project and pushes it (section 6, "Handoff to Claude Code").

### Languages and toolkit

- C++ for the engine and host glue, matching Plasma's settings (plasma-workspace builds as C++23, plasma-desktop and layer-shell-qt as C++20, against Qt 6.11 and KF 6.30) [CS p. 71, "Languages"].
- QML and JavaScript for every surface [CS p. 71].
- JSON for menus, themes and the device and input matrix [CS p. 71].
- Rust through CXX-Qt only if the engine grows large; it adds a second toolchain [CS p. 71].

### Packaging

The shell ships as a distribution package or a home-directory install, never as a Flatpak; apps it launches can still be Flatpaks [CS p. 74; KF p. 13]. Tested images (KDE Linux style, matched by systemd-sysext) are for devices in releases 2 to 4, not for release 1 [KF p. 13].

## 5. Components and build order

The shell divides into eleven components (ten of them in release 1; the video pie follows later), each with its own development cycle: design settled in the artbook, then a prototype for the technical questions, then the build, tested against the artbook's plates [CS pp. 11 and 12, "Components and their development cycles"]. The order follows the dependencies [CS p. 12].

| # | Component | Depends on | Builds on (KDE and Qt) | Artbook |
|---|---|---|---|---|
| 1 | Pie engine | Nothing | Qt Quick, Qt Quick Shapes, layer-shell-qt | Ch. 1, pp. 12 to 30; ch. 2, pp. 32 to 37 |
| 2 | Input layer | 1 | libinput through KWin, KWin gesture handlers, layer-shell exclusive focus | Rules 1.8 to 1.12; pp. 19 to 23; p. 147 |
| 3 | Home pie and search | 1, 2 | KRunner framework, Baloo | Rule 1.5; rules 2.44 to 2.49, pp. 58 to 62 |
| 4 | Controls inside the pie | 1, 2 | PipeWire, MPRIS, PowerDevil | Rules 2.7 to 2.16, pp. 38 to 46 |
| 5 | Context pies | 1, 2, 4 | DBusMenu, KFileItemActions, a Qt platform theme | Rules 2.17 to 2.43, pp. 47 to 57; atlas pp. 63 to 80 |
| 6 | The Timepiece | 1, 4, 5 | libclock, StatusNotifierWatcher, libdbusmenuqt, window-management protocol | Ch. 4, rules 4.1 to 4.21, pp. 81 to 102 |
| 7 | Notifications | 1, 6 | libnotificationmanager | Ch. 6, rules 6.1 to 6.8, pp. 131 to 139 |
| 8 | Windows | 1, 5, 6 | KWin Overview, Window View and TabBox; libtaskmanager; KWin tiling | Rules 5.12 to 5.18, pp. 120 to 128 |
| 9 | The Table and widgets | 1, 5 | plasmashell containments, folder view, layer-shell, KWin blur | Rules 5.1 to 5.9, pp. 103 to 119 |
| 10 | The video pie (after release 1) | 1, 2, 5 | MPRIS, libkmpris | Rules 2.1 to 2.6, rule 1.7 |
| 11 | Themes and customization | 1 and every component's settings | The engine's geometry and look split | Rules 1.13 to 1.20, pp. 27 to 30 |

[Table: CS p. 12; artbook columns from CS chapters and AB ed. 5.9 table of contents]

The desktop host's look is in AB pp. 146 to 150, with rule 7.1: "Desktop: a KDE Plasma shell package. The Table is empty by default, Plasma-widget friendly, with a minimal tray." [AB rule 7.1, p. 146; CS p. 18, "Desktop host"]

The subsections below give each component's release 1 scope. "Prototype", "Done when" and "Check first" come from the component's Development cycle section in the case study unless another source is cited.

### 5.1 Pie engine

- **Release 1 scope:** the menu and context model with its versioned data format; the layout engine (node chains, child rings, the edge fan, zoom); the pie's state machine; the QML renderer with the default look [CS p. 29].
- **Design rules:** two ways in (Meta for home, the context trigger for context) and the hub leading home [AB rules 1.2 to 1.5, p. 12]; edge fan at screen edges [AB rule 1.6]; node chain and child ring [AB rule 1.9, pp. 19 to 21]; hit targets to the screen edge and cancel [AB rule 1.12, p. 13]; zoom changes only size [AB rule 1.15, p. 24]; at most eight slices, more become a reel [AB rule 2.21]; submenus below the third level open as a list [AB rule 2.23].
- **Clock-launched pies have no hub:** the clock takes the hub's place and the aimed name sits on a plate past the fan's apex [MS v50; AB rule 4.2, p. 90].
- **Scale independence.** The engine hit-tests by angle alone outside the hub [CS pp. 26 and 27]. Proposals from the marking-menu paper, recommended but not decided: set node-chain thresholds in millimetres scaled by zoom rather than Kando's fixed pixels; re-read the whole stroke on release when live corner detection found too few levels; keep frequent commands within two levels; never gate selection on an animation, and let a fast stroke skip the bloom of the pies it passes [CS pp. 26 to 28; PN, *Scale Independence in Marking Menus*; XC "Checked, no conflict"].
- **Builds on:** Qt Quick and the Qt Quick Shapes curve renderer; Qt SCXML or a hand-written state machine; layer-shell-qt for the pie surface [CS p. 29; CS p. 71, "Programming techniques"].
- **Prototype:** a pie that opens at the cursor on Meta in a nested `kwin_wayland` session, in both modes, with the edge fan and zoom; the first half of the roadmap's first test [CS p. 29].
- **Done when:** every slice can be hit anywhere in its sector out to the screen edge; a stroke gives the same result as a node chain and as child rings at every zoom; the state machine's tables for Back, hub-to-home and dismissing pass [CS p. 29].
- **Check first:** getting the pointer position at the moment Meta is pressed, before the pie surface exists [CS p. 29; CS p. 19, "Pros of replacing plasmashell"].
- **Motion reference (desktop studies):** Aim; Choose in one stroke; Release in the hub; Cancel; Home and context swap in place; Submenus as a chain of nodes; Esc in a submenu; Edge fan; Pie zoom; Targets reach the screen edge; Flick far out and let go [MS v53, desktop platform; `guesses.md` "Desktop"].

### 5.2 Input layer

- **Release 1 scope:** intents from keyboard, mouse, touchpad, touch and pen; the matrix as data that picks mode and bindings; hot-plugging and hand-off between devices; holding all input while a pie is open; dwell and switch access [CS p. 35, adapted to release 1 by leaving out the controller per CS pp. 16 and 17].
- **Intent model:** summon, aim (absolute or relative), step, select, back, home, plus feedback such as the haptic tick [CS p. 30, "First-class inputs"].
- **Builds on:** libinput through KWin, KWin's gesture handlers for scripts, layer-shell's exclusive keyboard focus [CS p. 35]; KWin's `SwipeGestureHandler` and pinch handler from a packaged script [CS p. 72].
- **Prototype:** the release 1 desktop rows of the matrix on one pie, switching mode the moment the active input changes [CS p. 35].
- **Done when:** every row in scope summons, aims, selects, goes back and goes home with no other device, and a change to the matrix is an edit to data, not code [CS p. 35].
- **Check first:** a global three-finger press (libinput's hold gesture is forwarded only to the surface under the pointer); reassigning KWin's own touchpad gestures (four-finger swipes for Overview and the grid, three- and four-finger swipes for desktops, three-finger pinch for zoom) [CS pp. 30 and 35].

### 5.3 Home pie and search

- **Release 1 scope:** the eight home slices, clockwise from the top: Apps, Windows, Context, Table, Power actions, Settings, Music, Favorites, with the Power actions and Favorites rings (the Music slice stays in its slot, dimmed, until its media pie arrives after release 1); the search overlay with its five behaviors; Ctrl, Alt and Meta quick-selects [AB rule 1.5; CS p. 37].
- **Search overlay:** typing swaps the pie for the overlay in place; results grouped by source with an open window ranked above its app; best match in the accent color; inline answers for arithmetic and units; a context pie's target kept as a chip; Backspace or Esc restores the pie [AB rules 2.44 to 2.49, plates pp. 58 to 62]. The overlay is a front end on the KRunner framework through `KRunner::ResultsModel` and `RunnerManager`, getting every runner with it [CS pp. 37 and 38; KF p. 9].
- **Prototype:** typing in the home pie swaps it for the overlay with grouped KRunner results, and Enter launches the best match [CS p. 38].
- **Done when:** every home slice works from every release 1 input row, and search returns the same results as KRunner [CS p. 38].
- **Check first:** whether KRunner's results model gives the grouping and ranking needed, and how a context pie's target is passed in as a filter [CS p. 38].
- **Motion reference:** Typing searches [MS v40, v53].

### 5.4 Controls inside the pie

- **Release 1 scope:** the seven control types (the dial, detent dial, flip slices, color wheel, pull past the rim, reel, hub pad); the binding model; the built-in bindings for output volume and screen brightness; the media position and volume bindings serve the video and music pies, so they follow those after release 1 (interpretation) [CS pp. 39 to 41; AB rules 2.7 to 2.16, plates pp. 39 to 46].
- **Proposed split:** the shell's own bindings in release 1's first cycle, and the app-facing API in a later cycle once its schema and permission prompt are defined [CS p. 41]. Whether the app-facing API ships in release 1 at all is not decided (section 10).
- **Builds on:** PipeWire, MPRIS (`Volume`, `Position`, `Seek`, `SetPosition`), PowerDevil's `org.kde.ScreenBrightness`; D-Bus and an xdg-desktop-portal backend for app requests [CS p. 41].
- **Prototype:** the dial bound to output volume, turned with a wheel, a finger, a two-finger twist (and in release 2, a stick) [CS p. 41].
- **Done when:** one binding works unchanged with every input row in scope, and each control matches its plate [CS p. 41].
- **Check first:** the haptic tick on haptic touchpads [CS p. 41].
- **Motion reference:** Dial: volume; Dial: seek; Detent dial; Flip slices; Color wheel; Pull past the rim; Reel; Hub pad [MS v53]. Volume and seek are one control; only the binding changes [MS brief "The dial"; AB rule 2.9].

### 5.5 Context pies

- **Release 1 scope:** translating every readable menu into one model; slice count, anchored verbs, sections and states; the classic list; the window pie and the menu-bar pie [CS p. 45]. The context pie atlas (AB ch. 3, pp. 63 to 80) is the build list [CS p. 42].
- **Readable sources on the desktop:** KFileItemActions and service menus, Plasma contextual actions, DBusMenu (tray and global menus), natively; Qt Widgets, Qt Quick Controls, Kirigami and KXMLGUI through a Tick-Tock Qt platform theme bridge, to prototype; KWin's window menu, likely through a small hook; GTK 4 and Electron in-app menus stay the app's own lists [CS p. 44, "How each toolkit exposes its menus"].
- **Stability rules:** slices keep their places per app by stable ids; the ring closes up only between kinds of target, and an item a specific target cannot do stays dimmed in place (decided 29 Nov) [AB rules 2.28, 2.30, 2.31, plate p. 52; CS pp. 27 and 43].
- **Hollow ring** over thumbnails, file icons and selections [AB rule 2.32, plate p. 57].
- **Prototype:** tray menus over DBusMenu and file actions from KFileItemActions, the two native sources [CS p. 45].
- **Done when:** every source marked Yes opens as a pie, and slices keep their places across uses of the same app [CS p. 45].
- **Check first:** the Qt platform theme bridge for Qt Widgets and Qt Quick menus, and the KWin title bar hook [CS p. 45; DL "Context pies"].
- **Motion reference:** Hollow ring over a thumbnail; Check items; The themed list; Actions a target can't do dim in place; A hollow ring: the opening and the edge [MS v53].

### 5.6 The Timepiece

- **Release 1 scope:** the clock button and its five faces; the core (recall and overview buttons) and bands; the status pie, tray app pies and the Timepiece pie; the four ways of getting out of the way: dodge, bead, sliver, behind fullscreen [CS pp. 46 to 50; AB rules 4.1 to 4.21].
- **Placements:** ten, in any corner or along any edge, centered or aligned; bottom center is the drawn default [AB rule 4.8; SL]. Stealthx3's sketch in the Planning folder shows the same placements: centered top or bottom, left- or right-aligned top or bottom, and top- or bottom-aligned on either side [PN `The timepiece.png`; XC "Checked, no conflict"].
- **Builds on:** libclock's `AlignedTimer`, the StatusNotifierWatcher and libdbusmenuqt, layer-shell, and the window-management protocol for maximized and fullscreen state [CS p. 50]. The tray replaces Plasma's System Tray widget rather than reusing it, and leaves out `xembed-sni-proxy` [CS p. 48].
- **Prototype:** the clock and one status band on a layer-shell surface, with the status pie opening from the band [CS p. 50].
- **Done when:** dodge, bead, sliver and behind-fullscreen all match their plates (pp. 94 to 97) on a real multi-window desktop [CS p. 50].
- **Check first:** that the window-management protocol reports enough to drive dodge, sliver and behind-fullscreen [CS p. 50].
- **Motion reference:** The clock opens the home pie; four clock-fan placements; Dodge; Bead; Opening the bead; Sliver, then behind; The status pie; A tray app's pie; A tray app's pie in every placement [MS v53]. The re-bead delay is a 6 s guess [MS brief; SL "Proposed"].

### 5.7 Notifications

- **Release 1 scope:** bead and pill, the amber countdown, expanding, the notification pie, recall, the history pie, and every kind: reminders, downloads, calls, groups [CS pp. 51 and 52; AB rules 6.1 to 6.8, pp. 131 to 139].
- **Builds on:** libnotificationmanager, including KDE's `inline-reply` capability and the `org.kde.JobViewServer` interface for progress; apps keep sending notifications unchanged [CS p. 52].
- **Prototype:** bead and pill for real notifications, with the countdown and the dock on the recall button [CS p. 52].
- **Done when:** apps send notifications unchanged, every kind matches its plate, and the hide delay comes from settings [CS p. 52]. The hide delay runs from 3 s to 1 min or Until dismissed, with a per-app override; 5 s is the default guess [SL].
- **Check first:** inline reply and actions mapping onto the quick replies [CS p. 52].
- **Motion reference:** Arrive, run down, fold, dock; Hover to expand, quick reply; The recall list; A call and a download [MS v53].

### 5.8 Windows: overview, Alt+Tab, window pie and tiling

- **Release 1 scope:** the window overview with its group modes, the Alt+Tab deck, the window pie, and screen-edge tiling [CS pp. 53 to 56; AB rules 5.12 to 5.18, pp. 120 to 128].
- **One way to switch:** Alt+Tab, the overview button in the Timepiece, the Windows slice and the four-finger swipe up all open the same overview [AB rule 5.15; CS p. 54].
- **Window pie,** clockwise from the top: Maximize, Keep on top, Tile right, Move to…, Close, Minimize, Tile left, New window [AB rule 5.18; CS p. 54; MS brief].
- **Tiling:** the shell package ships KWin's edge tiling switched on (`ElectricBorderTiling`, `ElectricBorderMaximize`, corner ratio 0.25) and leaves KWin's hot corners unused [CS p. 55, "Screen-edge window tiling"].
- **Builds on:** KWin's Overview and Window View effects (QML) and TabBox switcher packages, libtaskmanager's proxy models (`TaskGroupingProxyModel`, `TaskFilterProxyModel`), KWin tiles through `workspace.tilingForScreen()` [CS pp. 54, 55 and 72]. The overview starts from a copy of the Overview effect's QML inside a Tick-Tock QML scene effect [KF p. 9].
- **Prototype:** the Alt+Tab deck as a KWin window switcher package, and the shell package shipping edge tiling on with hot corners unused [CS p. 56].
- **Done when:** every way in opens the same overview, tile sets come back as one unit, and the window pie's tile slices point the same way as the edges [CS p. 56].
- **Check first:** the window pie in place of KWin's title bar menu [CS p. 56].
- **Motion reference:** Open the window overview; Alt+Tab flips one card at a time; Open from the Timepiece, filter and regroup; Spread a group and open a window pie; Drag to regroup in Custom mode [MS v53].

### 5.9 The Table and widgets

- **Release 1 scope:** the empty Table, the clock-dial wallpaper, the Table pie, the Table card (`~/Desktop` as folder view), virtual desktops and screens, Plasma widgets, the widget pie and the widget overlay [CS pp. 57 to 59; AB rules 5.1 to 5.9].
- **Builds on:** plasmashell's containments and layout scripts (the shell package's `layout.js` creates no panels and no widgets), Plasma's folder view, a QML wallpaper plugin, layer-shell's overlay layer and KWin's blur effect [CS p. 59].
- **Prototype:** `layout.js` creating an empty Table, with the Table pie on right-click and the overlay as a second containment [CS p. 59].
- **Done when:** any widget from the KDE Store installs and runs unchanged on the Table and in the overlay [CS p. 59].
- **Check first:** shortcuts other apps register against Meta+Space, on a real system [CS p. 59; DL "Desktop"].
- **Motion reference:** The widget overlay; Switching desktops; A sideways stroke on the hub [MS v53]. The sideways hub stroke conflicts with rules 1.4 and 1.12 [XC conflict 5] (section 9).

### 5.10 The video pie

- **Moved to after release 1** (Stealthx3, 29 Nov, 17:50 UTC), together with the music pie. The notes below are kept for that later project. Release 1 still follows rule 1.7 for any pie opened over playing media: playback keeps running under it on the desktop [AB rule 1.7].
- **Scope when it is built:** the letterbox arc, its top bar, choices as shorter arcs, stepping along the arc on every input; the rules for other pies over playing media [CS pp. 60 and 61; AB rules 2.1 to 2.6, 1.7].
- **Slices,** left to right: Play/Pause, Skip 10 s, Next, Subtitles, Audio, Picture, Info, Exit; features a video lacks stay dimmed in place [AB rule 2.1; CS p. 60].
- **Builds on:** MPRIS and libkmpris (`CanPause`, `CanSeek`) [CS p. 61].
- **Prototype:** the arc over an MPRIS player with Play/Pause, Skip 10 s and Next working [CS p. 61].
- **Check first:** how the shell finds a player's letterbox bars, and a source for subtitle and audio tracks beyond MPRIS [CS p. 61].

### 5.11 Themes and customization

- **Release 1 scope:** the theme format (part of the portable spec), the default look and default sounds, theme packs with sound layers, rearranging and replacing slices, Favorites, and the settings for every component [CS p. 63].
- **Rules:** themes change shape, color, texture, animation and sound, never slice order or behavior [AB rules 1.17 to 1.20]. The default look is a glass disc with clock ticks, a hub and one accent [AB rule 1.17, p. 37]. Shipped themes: Ember (default), Tidepool, Graphite, Paper, Signal [SL "Looks"].
- **Motion and sound settings:** every animated effect has its own speed (Off, Faster, Fast, Standard, Slow, Slower, a first guess) plus an All effects master; Off covers reduced motion [SL "Animation speed"; CS p. 63]. Feedback and ambiance are on by default with per-event levels and an All sounds master; levels are guesses [SL "Sound"; AB rule 1.18].
- **Settings:** the complete list of configurable items, defaults and fixed rules is the shell settings list [SL; CS p. 63]. The lineage lesson is that the editor is most of the code: Kando's settings editor is almost four times the size of its menu renderer, so editing gets a large share of the effort and is done pie-native [CS pp. 10 and 63].
- **Builds on:** QML for theme rendering; KDE's configuration framework for storage (to choose); Kando's sound-theme shape as a format precedent; the freedesktop sound theme for notification sounds [CS p. 63].
- **Prototype:** a second theme that changes shape, color, texture, animation and sound while slice order and behavior stay the same [CS p. 63].
- **Check first:** how much settings editing can be pies, and the delay from an event to its feedback sound (Qt Multimedia or PipeWire, to be measured) [CS p. 63].

## 6. Milestones

The order below follows the component dependencies [CS p. 11] and the first-test definition [CS pp. 11 and 20]. It is set by this plan, approved on 29 November. It carries no dates or durations, because the team size and the time budget are not known yet (section 10), and the length of a release cycle is an open point [CS p. 17].

| Milestone | Contents | Exit check | Sources |
|---|---|---|---|
| M0 Groundwork | The eleven public GitHub projects, created by the integration session; `tick-tock-shell` pulling the component projects at pinned versions; CI building core and renderer targets without Plasma; nested `kwin_wayland` dev session; `tick-tock.desktop` session script with the version check | Core and renderer build Plasma-free in CI; the session starts and refuses an out-of-range Plasma | KF pp. 10 to 12; CS p. 73 |
| M1 First test | Pie engine prototype (both modes, edge fan, zoom) opening at the cursor on Meta; the window list from libtaskmanager as a pie that activates windows | A pie opens at the cursor on Meta and switches windows on Plasma Wayland with no KWin plugin | CS pp. 11, 20 and 29 |
| M2 Licensing groundwork | REUSE/SPDX headers checked on every file, so the later KDE application needs no cleanup | REUSE lint passes in every project | KF pp. 9 and 14 |
| M3 Core interaction | Input layer for the release 1 rows; home pie; search overlay on KRunner; the dial and flip slices | All five release 1 input rows summon, aim, select, go back and go home | CS pp. 35, 38, 41 |
| M4 Shell surfaces | The Timepiece (clock, bands, status pie, dodge, bead, sliver, behind); notifications; the Table with empty layout, Table pie and widgets | A day-to-day session with no Plasma panel | CS pp. 50, 52, 59 |
| M5 Windows and context | Window overview, Alt+Tab deck, window pie, edge tiling; context pies from DBusMenu and KFileItemActions, then the Qt bridge; remaining controls; widget overlay | Every atlas page readable on the desktop opens as a pie; the overview is the only switcher | CS pp. 41, 45, 56 |
| M6 Themes and settings | Theme format, default look and sounds, a second theme, settings for every component, customization | The second-theme test passes; every SL item is reachable | CS p. 63; SL |
| M7 Release hardening | Accessibility through AT-SPI, crash recovery, supported-range CI on all three Plasma versions, packaging, artbook plate comparison | Done-when checks of all ten release 1 components pass | CS pp. 73 and 74; KF p. 11 |
| After release 1: Apply to KDE | KDE Incubator application (Stealthx3, 29 Nov, 18:02 UTC) | Application filed | KF p. 14 |

### Splitting the work across threads

The components were designed to be developed separately: each has its own development cycle with its own scope, dependencies, prototype and exit check [CS pp. 11 and 12]. That makes one project thread per component a natural fit, with three limits that shape how the split is done:

- **The dependencies are steep at the start.** The pie engine depends on nothing and every other component depends on it; the input layer is the second dependency of most [CS p. 12]. Threads for later components would otherwise wait on those two or build against an interface that is still moving.
- **Separate projects, shared interfaces.** Each component is its own GitHub project (section 4, "Repositories and branches"). The menu model, the theme format and the matrix data are shared by every component [CS pp. 11 and 71], so each has one owning project, and changes to them are reviewed by the integration project.
- **Integration needs an owner.** The first test, the session script, CI against three Plasma versions and the release itself cross every component [CS pp. 11 and 20; KF pp. 11 and 12].

The structure follows the design phase, where each document has one owning thread and component threads hand changes to it in a `brief.md`:

| Thread | Owns | Opens |
|---|---|---|
| Release 1 plan and integration (`tick-tock-shell`) | This plan, the project layout, CI, the session and host, milestones, version pins, review of shared-interface changes | Now |
| Pie engine and input layer (`tick-tock-pie-engine`, `tick-tock-input`) | Components 1 and 2 together in one thread working in both projects: the first test (M1) needs both, and the intent model and the state machine are tightly coupled | At M0 |
| Home pie and search | Component 3 | After M1, once the engine's menu model is stable |
| Controls | Component 4 | After M1 |
| The Table and widgets | Component 9 | After M1 |
| The Timepiece | Component 6 | After M1, starting with the clock and bands; its pies need controls and context pies |
| Context pies | Component 5 | Once the controls thread has flip slices, the reel and pull past the rim |
| Notifications | Component 7 | Once the Timepiece has its recall button |
| Windows | Component 8 | Once context pies has the window pie's model |
| The video pie and the music pie | Component 10 and the Music slice's pie | After release 1 |
| Themes and customization | Component 11 | After M1 for the theme format; settings work runs beside every other thread |

Working rules for the component threads:

- Each works in its own project, on a branch, opens pull requests there, and keeps that project's `docs/status.md` up to date (see Handoff to Claude Code below). The integration thread moves the version pin in `tick-tock-shell` once a change is merged and passes the combined build.
- A change to a shared interface is proposed to the integration thread, never made directly.
- Each thread's exit check is its component's "Done when" in section 5.
- Design questions go to the owning document's thread (artbook, case study or decision log), not into the component thread.

Prerequisites: the GitHub projects, which the integration session creates as its first step (section 4), and the team size, because the number of component threads open at once should not exceed the people available to review their pull requests (section 10).

### Handoff to Claude Code

Development is expected to move to Claude Code once coding starts. The thread split above carries over directly: each component thread becomes a Claude Code session in its own project, and the integration thread becomes the session that reviews and merges pull requests (Stealthx3, 29 Nov, 17:53 UTC). What changes is where the shared knowledge lives, because a new session knows only what its project and its first prompt tell it.

**Each project is the shared memory for its sessions.**

- A `CLAUDE.md` at the root of every project holds the same standing rules, so a session started in any one of them follows them: the three layers and their dependency direction [KF p. 10]; no forks of large KDE projects and no compiled KWin plugins, with the title bar hook as the one exception [KF p. 9; CS p. 44]; upstream merge requests and the `patches/` queue [KF p. 11]; Wayland only and no XEmbed [CS p. 18; AB rule 4.16]; GPL-2.0-or-later with SPDX headers on every file [KF pp. 14 and 15]; the supported Plasma range [KF p. 12]; every project public until Stealthx3 says otherwise, so no secrets in any commit; and the build, nested-session and test commands (section 7). `tick-tock-shell` keeps the master copy.
- Each project's `README.md` replaces the design-phase `brief.md`: it starts from that component's subsection in section 5 (scope, builds on, prototype, done when, check first, design sources). Its `docs/status.md` adds status, open points and interface needs as work goes on.
- Each shared format is documented in its owning project: the menu model in `tick-tock-pie-engine`, the matrix data in `tick-tock-input`, the theme format in `tick-tock-themes` [CS pp. 11 and 71].
- `docs/design-sources.md` in `tick-tock-shell` links the artbook edition, the motion studies, the matrix, the settings list and the decision log, so a session can check a plate or a timing without this project's context.

**How sessions work.**

- One session per component thread, working in that component's project on a branch, so parallel sessions never edit the same checkout. Each session gets access only to the projects it works in, plus read access to the ones it depends on.
- Pull requests are the handoff between sessions. A change to a shared format is opened in its owning project and reviewed by the integration session before it merges; the integration session is the only one that changes the standing rules in `CLAUDE.md` and the version pins.
- Code sessions do not settle design. A question the artbook, the matrix or the settings list does not answer is raised to the project and routed to the owning document's thread, and the code waits on it or uses a clearly marked placeholder.

**What runs where.**

- Cloud sessions build the code and run the unit, QML and headless end-to-end tests, including a nested `kwin_wayland --virtual` session [CS p. 73].
- Tests that need real hardware (pen, touch screen, haptic touchpad, several monitors) and the full Tick-Tock login session run on Stealthx3's Linux machine, through a session on that computer. Which of that hardware is available is still open (section 10).

**First steps.**

1. The integration session's first task is creating the projects (Stealthx3, 29 Nov, 18:08 UTC). It runs in Claude Code on Stealthx3's Linux machine, where the GitHub CLI is signed in to Stealthx3's account, because cloud sessions cannot create a GitHub project: for each folder in `Projects/Git/` it runs `git init`, makes the first commit, creates the public GitHub project with `gh repo create --public` and pushes. `tick-tock-shell` already carries a design pack in `docs/design/` (this plan, the case study, KDE foundations, the artbook rules and full text, the matrix, the settings list, the motion brief and guesses, the cross-check), indexed in `docs/design-sources.md`, so later sessions, in the cloud or on that machine, can work without this project's context.
2. The first Claude Code session is the integration session, started in `tick-tock-shell` with the starting prompt in `docs/handoff/` there. It builds M0 (section 6): the build and CI skeleton in every project, the session script and the nested `kwin_wayland` dev session, and fills in the build and test commands in each `CLAUDE.md`.
3. Once M0 merges, the pie engine and input layer session starts on M1 with the second prompt in the same file, and writes the first draft of the menu model in `tick-tock-pie-engine`.

## 7. How to build it faster

- **QML first, C++ when measured;** restart with `plasmashell --replace`; `qml` and `qmlpreview` for live edits [CS pp. 73 and 74].
- **A nested session:** `kwin_wayland --width --height --exit-with-session` runs the shell in a window, and `--virtual` runs it headless in CI, so a crashing prototype never takes down the working desktop [CS pp. 73 and 74].
- **Widgets alone:** `plasmoidviewer` for the Table, the Timepiece bands and widget layouts [CS pp. 73 and 74].
- **Plasma from source** with kde-builder for tracking the development branch; a private-prefix Plasma is for developers only, never for users [CS p. 73; KF p. 12].
- **Models apart from views,** proxy models for grouping, an explicit state machine, an intent layer driven by matrix data, geometry in the engine and looks in the theme, `svgtoqml` for artbook icons, compiled QML [CS p. 71, "Programming techniques"].
- **Try menus before the renderer exists:** Kando can show a custom menu sent over its local IPC on KDE Wayland, so the home, context and Table pies can be tried with people early; prototypes only, since that IPC has no authentication [CS pp. 73 and 74].
- **Reuse table:** libplasma, layer-shell-qt, libtaskmanager, KWin effects, KRunner and Baloo, libnotificationmanager, StatusNotifierWatcher and libdbusmenuqt, libkmpris, libclock, PowerDevil [CS p. 72].

## 8. Testing and acceptance

### Test levels

1. Unit tests for the engine's models, state machine and geometry [CS pp. 73 and 74].
2. QML component tests [CS pp. 73 and 74].
3. End-to-end UI tests with selenium-webdriver-at-spi, which starts a nested `kwin_wayland`, records video and synthesizes keyboard, pointer and touch input; this forces the pie to expose its slices to screen readers [CS pp. 73 and 74].
4. **The artbook as the reference image:** the plates are generated from scene data, so the same scenes can be rendered from the real QML and compared [CS pp. 73 and 74].
5. **The motion studies as the timing reference:** every timing is tagged as sourced or a guess; the desktop set has 48 studies across mouse and keyboard, trackpad, touch screen and gamepad [MS brief "Platforms and inputs"]. `guesses.md` lists 85 desktop timing and look guesses and 140 desktop input-mapping guesses still to confirm [MS `guesses.md`].
6. **Supported-range CI:** nightly against Plasma's development branch and per change against each supported release [KF p. 11].
7. **Editor and CI checks:** `qmllint`, `qmlformat`, the QML language server, `qmlprofiler`, GammaRay [CS pp. 73 and 74].

### Hardware coverage needed for release 1

Each release 1 input row has to be tested on real hardware: a mouse; a touchpad, preferably one haptic touchpad for the tick [CS p. 41]; a pen with a barrel button; a laptop or monitor touch screen; a keyboard with a Menu key; and a multi-monitor setup for the per-screen rules [AB rules 5.9 and 1.12; CS p. 27]. Which of these Stealthx3 already owns is not known (section 10).

## 9. Technical risks and checks to run first

| Risk or check | Component | Source |
|---|---|---|
| Pointer position at the moment Meta is pressed, before the pie surface exists | Pie engine | CS pp. 19 and 29 |
| A global three-finger press, and reassigning KWin's touchpad gestures | Input layer | CS pp. 30 and 35 |
| Meta+Space and four-finger pinch against KWin's and other apps' shortcuts | Table, input | CS p. 59; DL "Desktop" |
| KRunner's results model giving the grouping and ranking the overlay needs | Search | CS p. 38 |
| The Qt platform theme bridge for Qt Widgets and Qt Quick menus | Context pies | CS pp. 44 and 45 |
| The window pie in place of KWin's title bar menu (the one KWin hook) | Context pies, windows | CS pp. 44 and 56 |
| The window-management protocol reporting enough for dodge, sliver and behind | Timepiece | CS p. 50 |
| Inline reply and actions mapping onto quick replies | Notifications | CS p. 52 |
| Haptic ticks on haptic touchpads | Controls | CS p. 41 |
| Feedback-sound latency | Themes | CS p. 63 |
| API churn: Plasma ships a feature release every four months, with no stability promise for shell QML or KWin's C++ plugin API | Host | CS p. 19, "Cons and risks"; KF p. 2 |
| Scope: a real shell needs notifications, a tray host, a task switcher, OSDs, the desktop and multi-monitor handling; people notice any gap at once | All | CS p. 19, "Cons and risks" |
| A crash leaves a blank desktop: rely on `plasma-plasmashell.service` and KCrash, and keep escape hatches (Alt+Tab, recovery) | Host | CS pp. 13 and 19 |

### Conflicts between sources

These are inconsistencies found while assembling this plan. They are listed for the owners of each document, not resolved here.

1. **Desktop controller in release 1.** The artbook's desktop chapter lists the inputs as "Keyboard and mouse, touchpad, controller" and its gestures mention holding Guide [AB p. 146, ch. 7], and the input layer's prototype in the case study includes the controller [CS p. 35]. The roadmap puts the desktop controller row in release 2 [CS p. 14]. This plan follows the roadmap.
2. **Touch screen in the release 1 row list.** The roadmap's "Every matrix row has a release" table lists only mouse, touchpad, keyboard and pen for release 1, while the release 1 text and the matrix include the desktop touch screen (decided 29 Nov) [CS pp. 14 and 16; MX]. This plan includes it.
3. **Target Plasma version.** The case study targets Plasma 6.8 Wayland [CS pp. 5, 11, 18]; the approved KDE plan supports current, previous and 6.6 LTS [KF p. 12], and the case study warns that targeting the LTS freezes the project on older Qt [CS p. 18]. Whether 6.6 is supported from the start is open [KF p. 16].
4. **Overview group modes.** The case study and artbook draw four modes (By app, Tile sets, Custom, Ungrouped) [CS p. 56]; the settings list offers three (Custom, By app, Tile sets) [SL].
5. **Sideways stroke on the hub** for switching desktops [AB rule 5.8; MS study "A sideways stroke on the hub"] against the hub leading home and strokes picking slices [AB rules 1.4 and 1.12] [XC conflict 5].
6. **Decision log age.** The decision log's header is dated 28 Nov and several of its open rows are already settled (cancel by clicking outside, old window and notification pie orders) [XC "Decision log"]. Its open rows are used below only where no later source settles them.

## 10. Open questions

### Unknown and needed before scheduling

- **Test hardware:** which of the devices in section 8 Stealthx3 owns. Not yet known.
- **Team size and time budget:** how many people and how much time per week. Not yet known. Milestones in section 6 carry no dates until this is known.
- **Length of each release cycle** [CS p. 17].

### Technical and release decisions

- Whether release 1 supports Plasma 6.6 LTS from the start [KF p. 16].
- Whether the eleven projects move to KDE's GitLab [KF p. 14] as they are or merged into fewer; checked at the KDE Incubator application after release 1.
- How Tick-Tock's controller handling and KWin's game controller plugin divide the work; it matters for release 2 but shapes the input layer now [KF p. 16; CS p. 72].
- Whether a live swap between Plasma and Tick-Tock, as Bigscreen offers, is worth building before release 3 [KF p. 16].
- Whether the app-facing control API (D-Bus service, portal backend, permission prompt) is in release 1; its service and method names and schema are not fixed [CS p. 41].
- The settings storage framework [CS p. 63].
- Whether Alt+Space keeps opening plain KRunner; tap versus hold versus double-tap on Meta [CS p. 38].

### Design points still open that release 1 touches

| Area | Open point | Source |
|---|---|---|
| Pie engine | A setting to force one pie mode everywhere | CS p. 29; SL; DL |
| Pie engine | Whether parent nodes in a chain keep their own targets; where sectors stop on several screens (guesses) | CS pp. 26 and 27 |
| Pie engine | Quarter fan in a screen corner | DL "Edges"; CS p. 47 |
| Pie engine | Remembered zoom and its limits | SL; DL "Zoom" |
| Pie engine | Whether the aimed slice shows its name under the icon (pending card) | DL "Pending" |
| Input | Touch screen node chains on the desktop (guess); pen barrel button as cancel (interpretation); a click in a destructive slice's sector aims but does not run it (interpretation) | MX; CS pp. 26 and 27 |
| Input | Which combination each slice shows: Alt with the app's mnemonic, Ctrl with its shortcut, Meta for shell slices (guess) | MX "Open points"; DL "Keyboard" |
| Input | Three-finger press as the touchpad window-pie summon | DL "Desktop"; AB p. 150 |
| Controls | Scroll step per notch, pull distance and notch haptics, Back button's orbit position | DL "Controls" |
| Context pies | Where KWin's leftover window-menu items go (Fullscreen, No border, Shortcut, Window rules) | CS p. 45; DL |
| Timepiece | Default clock face (classic drawn), icon order and odd-icon side, sizes, re-bead delay (6 s guess) and whether it is a setting, whether one status glyph opens the status pie aimed at it | CS pp. 47 and 50; SL; DL "Clock and tray" |
| Notifications | Countdown color, default hide delay (5 s guess), kinds with no countdown, history pie layout | CS p. 52; SL; DL "Notifications" |
| Windows | Default group mode and set of modes, Alt+Tab quick tap and Shift+Tab, card-flip timing, shared icon for the overview button and slice | CS p. 54; DL "Window overview" |
| Windows | Tiling zone layout and slice-to-edge direction vocabulary; a pie summoned mid-drag | CS pp. 55 and 56; DL "Windows" |
| Themes | Default theme sounds and volumes; whether the shell follows the Plasma color scheme; the pack format and what packs may carry | CS pp. 62 and 63; SL; DL "Themes", "Theme packs" |

## Sources

- **Case study:** *Tick-Tock case study: doing it better, or differently*, 77 pages, 29 Nov 2026 (`reports/Tick-Tock-case-study.pdf` and `.md`). Chapters used: Foreword (pp. 4 and 5), Overview (pp. 9 and 10), Architecture (pp. 10 to 13), Roadmap (pp. 14 to 17), Desktop host (pp. 18 to 21), Checked against the wishlist (p. 22), the eleven component chapters (pp. 25 to 63), Building it faster (pp. 71 to 74), Open items (p. 75).
- **KDE foundations:** *KDE foundations: what to fork, and how to live beside Plasma*, 17 pages, 29 Nov 2026 (`reports/KDE-foundations.pdf`). Plan approved 29 Nov 2026.
- **Artbook:** *Tick-Tock artbook*, edition 5.9, 211 pages (`tick-tock-artbook/out/tick-tock-artbook-ed5.9.pdf`); rules from `out/rulemap.json`; desktop chapter 7, pp. 146 to 150.
- **Motion studies:** version 53, https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj, with `tick-tock-mockups/motion/brief.md` and `guesses.md`.
- **Device and input matrix:** revision 85, https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm.
- **Shell settings list:** revision 45, https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R.
- **Decision log:** revision 190, https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA.
- **Documentation cross-check, 29 November:** https://claude.ai/artifact/UAeAJQ4tjUCLow2stMMutB.
- **Planning phase folder:** `The timepiece.png` (Timepiece placement sketch); Kurtenbach, G., Fitzmaurice, G., Khan, A. and Almeida, D., *Scale Independence in Marking Menus*, Alias research paper.
- External code and specifications are cited through the case study and the KDE foundations report, which link each one.
