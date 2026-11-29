# Tick-Tock case study: doing it better, or differently

Nov 28, 2026

## Foreword: why Tick-Tock?

### The problem

Today's landscape of user interface design for operating systems is complicated. The established interfaces for each form factor look more and more alike, yet they often fail to follow their own design standards, even inside their own ecosystems. Dark patterns are everywhere: nudges toward the vendor's services, prompts that keep coming back until they are accepted, and settings buried where few people will find them. Legacy components sit idle and turn into stale security liabilities, kept alive only because something somewhere might still depend on them. Digital experiences have become so draining that a whole counterculture has formed around making smart devices deliberately less smart.

It is not for lack of trying. The industry has acknowledged these problems, at least quietly, and at times has tried to solve them. Microsoft, Apple and the projects behind the free desktop environments have each tried, at one point or another, to make using a device more than a chore that stands between a person and the task they opened it for. Aero, Metro, Aqua, the successive Xbox dashboards, Windows Media Center, and recent refreshes such as Apple's Liquid Glass are all admissions that the operating system's interface still has room to improve. Each brought something worth keeping, and each was eventually replaced or left behind.

On top of that, almost every major platform has tried to bring several form factors together into one cohesive experience. Windows 8 used one tile interface for tablets and desktops, Windows 10 Mobile's Continuum turned a phone into a desktop, and Samsung DeX does the same today. The free desktops have tried as well, with KDE Plasma Mobile, Ubuntu's convergence work on Ubuntu Touch, and other projects over the years. This is very hard to do well. Most interface ideas that fit one form factor or use case very well create significant compromises on another: a taskbar makes little sense on a television, a grid of large tiles wastes a desktop monitor, and a phone's gestures mean nothing to a game controller.

Tick-Tock starts from a different premise. Instead of stretching one layout across every screen, it uses one interaction, the pie, which is small enough to fit any screen and simple enough to work with any input. Everything else is built around it. Five principles guide that work.

### Elegance

**Elegance:** achieving the most with the least, so that what remains looks and feels inevitable rather than added on.

In Tick-Tock, elegance above all means **the interface gets out of the way.** The shell is there when it is called and gone when it is not:

- **Nothing on screen by default.** The Table starts empty: no panel, no taskbar, no icons and no widgets, only the wallpaper and the Timepiece.
- **Summoned, not resident.** The pie appears where it is called, does its job and closes. Choosing an ordinary slice ends the pie, and only controls stay open while a value changes.
- **The Timepiece yields to content.** It dodges windows, folds into a bead when there is no room, thins to a sliver beside a maximized player, and stays entirely behind fullscreen apps and games.
- **Content stays visible.** A pie over a photo or a game tile is a hollow ring around it, and the video pie sits in the black bar below the picture.
- **One visual language.** A glass disc, clock ticks and a single accent color for what is aimed or live. Icons come first, and the clock motif runs from the pie button to the notification countdown.

### Function

**Function:** doing the job the person came to do, directly and reliably, with as few steps and as little doubt as possible.

- **Direction is memory.** A slice keeps its place, so a stroke learned once becomes muscle memory. Common verbs point the same way in every app: the default action up, Copy left, Paste right, destructive actions down.
- **Context first.** Every pie knows what it was opened on. Right-click a file, a window, a notification or a playing video, and the pie offers what makes sense there, with the target named in the hub.
- **Work happens in place.** Volume, brightness, seeking and colors are changed inside the pie rather than in separate sliders and pop-ups. A destructive action is pulled past the rim to a notch, which replaces the confirmation dialog.
- **One way in to everything.** Typing in any pie opens the search overlay, and a key combination with Ctrl, Alt or Meta picks a slice directly.
- **Future-forward, not legacy-bound.** The shell targets Wayland only and leaves out legacy pieces such as XEmbed tray icons, which keeps the code small and the attack surface smaller.

### Flexibility

**Flexibility:** adapting to the person, the device and the moment without changing what things mean.

- **Every input is first-class.** Mouse, touchpad, keyboard, pen, touch, controllers, TV remotes, motion and gaze can each summon, aim, select and back out without help from another device.
- **The shell adapts to the input in hand.** A free pointer opens submenus as node chains, while a stick, D-pad, crown or small screen gets child rings. The switch happens the moment a different input is picked up, and a stroke means the same thing in both.
- **Generic controls.** The dial, the color wheel and the other controls bind to any value, and apps can summon them for their own values.
- **Personal, within rules.** People can rearrange and add slices, choose faces and themes, and set every animation's speed. Themes can change shape, color, texture, motion and sound, but never slice order or behavior, so nothing a person has learned breaks.

### Portability

**Portability:** carrying the same experience to new devices and platforms without starting over.

The lineage this project grows from, Gnome-Pie, Fly-Pie and Kando, was rewritten from scratch each time its platform shifted underneath it. Tick-Tock separates a portable core, holding the menu model, the input intents and the layout rules, from thin hosts for each platform. The first host is KDE Plasma on Linux, and the roadmap adds handhelds, TVs, tablets, phones and XR on the same host before moving to new ones.

Portability is also the answer to the convergence problem above. What carries from one form factor to the next is not a layout but a gesture: summon, aim, release. A home pie on a watch, a TV and a desktop offers the same slices in the same directions, while each form factor keeps the layout that suits it.

### FOSS

**FOSS (free and open-source software):** software that anyone may use for any purpose, study, change, and share, with or without changes.

- **Built on free software.** Tick-Tock builds on KDE Plasma, KWin, Qt and KDE Frameworks, and it learns openly from the MIT-licensed pie-menu lineage, with attribution.
- **Open by design.** Because the source is open, anyone can read exactly what the shell does, which leaves no room to hide the dark patterns described above.
- **A good neighbor.** Building on KDE's own extension points, rather than forking them, keeps the work useful upstream. The whole project is licensed GPL-2.0-or-later (decided 29 November), which fits KDE's licensing policy, can use MIT-licensed code from the lineage, and through its "or later" clause can be combined with the LGPLv3 parts of Qt.

## Overview: the aim, the lineage and doing it better

### What Tick-Tock aims to do

Tick-Tock is a shell, not a launcher. **The pie is the navigation:** there's no taskbar, app grid or Start menu. The Meta/Windows/Home key alone always opens the home pie, which carries a slice for whatever it was opened over. Each device's own context trigger (right-click, press and hold, or an options button) opens that context pie directly, and selecting the hub of any context pie leads back to the home pie (Artbook p. 14; the pie's rules are on p. 12 and the hub on p. 18). It targets desktop, phone, tablet, TV and HTPC, XR and the watch, which was the original inspiration (Artbook pp. 145 to 204). The bird's-eye view on pp. 4 to 10 shows the whole shell on every device.

The project's wishlist sets the goals:

1. The pie is *the* way to navigate. It's context-aware wherever it's called, and it's mapped to a standalone home key (Meta/Windows).
2. Future-forward. New hardware and software come before legacy compatibility.
3. Portable: an Android launcher is planned, and maybe a Windows shell variant long term.
4. Extremely input-flexible across phone, tablet, TV, HTPC, XR and desktop.
5. The desktop works with Plasma widgets but starts as empty as possible, with an extremely minimal tray and status area.

**The first release is Linux only,** on KDE Plasma 6.8 Wayland. Other platforms come long term, through thin hosts on the same portable engine.

### The pie lineage

Gnome-Pie, Fly-Pie and Kando are three generations of one idea by one developer, Simon Schneegans: a pie, or marking, menu for the desktop, over about fifteen years. The companion document *Pie menu lineage* analyzes them in full. Each generation kept what users loved, namely speed, direction-based selection and a strong visual identity, and each was rebuilt from scratch when the platform underneath it changed.

| | Gnome-Pie | Fly-Pie | Kando |
|---|---|---|---|
| Years active | About 2011 to 2021, archived | 2020 to 2026, low-maintenance | 2023 to now |
| Form | Standalone launcher app | GNOME Shell extension | Standalone cross-platform app |
| Stack | Vala, GTK 3, Cairo, Xlib and XTest | GJS inside the GNOME Shell process | Electron, React, TypeScript, C++ native modules |
| Platforms | Linux on X11 | GNOME Shell only | Windows, macOS and many Linux desktops |
| Why it ended or strains | Wayland removed the global hotkeys, input simulation and window placement it relied on | GNOME extensions have no stable API, so every GNOME release meant a port | Memory use, and a growing set of per-compositor backends |

Six patterns run through all three:

1. **Platform pressure, not feature requests, forced each rewrite:** X11 to Wayland, then one desktop to every desktop.
2. **The pie is the easy part; integration is the hard part.** Hotkeys, opening under the cursor, the focused window, input simulation and multi-monitor geometry fill all three issue trackers.
3. **The editor is most of the code.** Kando's settings editor (about 16,800 lines) is almost four times the size of its menu renderer (about 4,500 lines).
4. **The data model grew more general each time:** fixed actions became typed items, then composable workflows.
5. **Users value speed and feel above all,** and notice when a rewrite drops an expert feature they relied on.
6. **One maintainer's time decided the architecture.** Each stack was chosen to be buildable by one person, and platforms that couldn't be kept up were dropped.

### Tick-Tock against the lineage

All three predecessors are menus on top of someone else's desktop. Tick-Tock takes the opposite position: it is the desktop.

| | Gnome-Pie | Fly-Pie | Kando | Tick-Tock |
|---|---|---|---|---|
| What it is | A launcher | A launcher inside the shell | A launcher | The shell itself, with no taskbar or Start menu |
| Runs as | X11 app | GNOME Shell extension | Electron app | Plasma shell package, then thin hosts on a portable engine |
| Context | Limited to what X11 exposed | From inside GNOME Shell | Through per-compositor glue | The shell's own: focus, windows, and the menus apps already publish |
| Inputs | Mouse and keyboard | Mouse, keyboard and touch | Mouse, keyboard, touch, pen and gamepad | Controllers, touch, pen, motion and keyboard as equals, set by one device and input matrix |
| Submenus | Not covered by the lineage study | Node chains | Node chains | Node chains or child rings, chosen per device and input |
| Changing values | Choosing runs an action and closes | Same | Same | Controls inside the pie: the dial, flip slices, the color wheel and more |
| Windows, tray, notifications | Left to the desktop | Left to the desktop | Left to the desktop | Built in: the window overview, the Timepiece, the bead and pill |
| Form factors | Desktop | Desktop | Desktop | Desktop first, then TV, phone, tablet, XR and the watch |

### How Tick-Tock does it better

Each lesson from the lineage maps to a decision. The chapters that follow carry them out.

| What the lineage showed | Tick-Tock's response | Better or different | See |
|---|---|---|---|
| Each generation died because its core was welded to one platform: X11, then GNOME Shell. | A portable **Tick-Tock spec and engine** (menu model, input grammar, layout rules, actions) with thin hosts per platform. | Better | Architecture |
| A standalone app on Wayland can't get hotkeys, the focused window or the pointer without help from inside the compositor. Kando ships a GNOME extension and a [KWin plugin](https://github.com/kando-menu/kwin-integration) for this ([KDE backend](https://github.com/kando-menu/kando/blob/main/src/main/backends/linux/kde/wayland/backend.ts)). | On KDE, Tick-Tock **is** the shell: a Plasma shell package with the access and global shortcuts plasmashell already has. | Different | Desktop host; Artbook p. 146 |
| Kando's most persistent bugs are per-compositor glue: menu offsets on Niri ([#1299](https://github.com/kando-menu/kando/issues/1299)), multi-monitor trouble on Hyprland ([#347](https://github.com/kando-menu/kando/issues/347)) and a dbus-broker crash that took a KDE desktop down ([#855](https://github.com/kando-menu/kando/issues/855)). | **One** desktop host done deeply (KDE Plasma 6.8, Wayland only), not eleven done thinly. | Different | Desktop host |
| Electron's memory use is Kando's loudest complaint ([HN, Dec 2024](https://news.ycombinator.com/item?id=42525290)), and Electron doesn't reach phones, watches or headsets. | A native, GPU-rendered core: Qt 6/QML as the main renderer, with native renderers where a platform requires them. | Better | Architecture |
| Fly-Pie's top requests were other desktops ([#22](https://github.com/Schneegans/Fly-Pie/issues/22), [#118](https://github.com/Schneegans/Fly-Pie/issues/118)) and, from an HTPC user, gamepad support ([#226](https://github.com/Schneegans/Fly-Pie/issues/226)). Kando users asked for mouse buttons ([#433](https://github.com/kando-menu/kando/issues/433)) and stylus hover ([#1334](https://github.com/kando-menu/kando/issues/1334)). | Inputs are first-class from day one: controllers, touch screens and pads, pen and motion, through one intent model. | Better | Input layer; Artbook p. 19 |
| Kando users asked for Fly-Pie's hover mode ([#303](https://github.com/kando-menu/kando/issues/303)) and focus-free turbo mode ([#1057](https://github.com/kando-menu/kando/issues/1057)) back after the rewrite. | One stable gesture vocabulary across modes and devices. A path learned once means the same thing everywhere. | Better | Pie engine; Artbook pp. 19 to 21 |
| Users asked for context-aware menus ([Fly-Pie #153](https://github.com/Schneegans/Fly-Pie/issues/153)), which an app on Wayland couldn't deliver on its own. | Context is the core feature: every context pie is summoned *on* something and the hub names it, and the home pie keeps a slice for the context. | Better | Artbook pp. 26, 36, 149, 169 |
| Kando's settings editor (about 16,800 lines) is almost four times the size of its menu renderer (about 4,500 lines), as counted in *Pie menu lineage*. | Budget most of the effort for editing and customization, and make it pie-native. | Different | Themes and customization; Artbook p. 30 |
| Menu schemas changed between versions and needed migration; Kando now keeps versioned schemas ([settings-schemata](https://github.com/kando-menu/kando/tree/main/src/common/settings-schemata)). | Version the menu format from the first release. | Better | Architecture |
| A screen reader couldn't use Kando ([HN, Jan 2024](https://news.ycombinator.com/item?id=39206966)), and some users simply prefer the keyboard ([HN](https://news.ycombinator.com/item?id=42526573)). | Treat accessibility (switch access, dwell, keyboard paths) as part of the intent model, with escape hatches on every device. | Better | Input layer; Artbook p. 12 (rules 1.8 and 1.10) |
| One maintainer with limited time chose the fastest stack ([discussion #58](https://github.com/orgs/kando-menu/discussions/58)) and dropped platforms. | Stage the hosts: KDE first, then Android, then XR and watch. Each proves the spec before the next. | Different | Architecture |

### About this document

This case study takes what the lineage taught and sets out what Tick-Tock will do **better**, or simply **differently**. After the architecture and the desktop host, each major shell component has a chapter of its own, ending in a development cycle, because each one is planned, prototyped, built and tested on its own schedule. The later hosts (XR and the watch) follow, then methods for building faster.
Visual references point to the **Tick-Tock artbook, edition 5.10** (211 pages), written as "Artbook p. N." The artbook has four parts: a bird's-eye view, the core concepts, the core components (the pie, the Timepiece, the Table and notifications) and the form factors, with a chapter for each device type. The artbook is a separate document and stays the source of truth for how things look; its settled rules are numbered by chapter (rule 5.2 is the second rule of chapter 5) and printed on each chapter's opening page. Proposals and open questions live in the separate [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA). This document covers why, and how. Claims about KDE, Qt and the earlier projects link to their sources: upstream code (as of November 2026), specifications, developer documentation and KDE blogs. Points that could not be confirmed are marked as unverified, and a source list closes the document.
## Architecture

1. **Tick-Tock spec and engine.** This is the menu and context model, the action and workflow engine, the input intents and the slice layout rules. It's written as a small, portable library with a documented, **versioned** data format, so it can run or be reimplemented anywhere, even on a watch microcontroller.
2. **Platform interface.** It's modeled on Kando's `Backend` class ([backend.ts](https://github.com/kando-menu/kando/blob/main/src/main/backends/backend.ts)): get context (focused app or window, selection, cursor), list and activate windows or tasks, launch, simulate input, and own the home key. Each host implements what its OS allows, and the engine degrades gracefully.
3. **Renderers.** Qt 6/QML is the main renderer (KDE, Android, XR, AsteroidOS). Native renderers are used only where a platform demands it (Compose on Wear OS, C on PebbleOS).
4. **Hosts, in order:** the KDE Plasma shell package for every Linux release (desktop, PC handhelds, TV, tablets and phones, and flat XR), then AsteroidOS, the Android launcher, spatial XR on the Steam Frame, the Wear OS launcher, and a Windows app, with a Windows shell variant much later (see the Roadmap chapter).

**Toolkit.** Qt 6/QML fits best. It's KDE's own toolkit, so a Plasma shell package can embed the engine directly. It's mature on Android and Windows, and Qt Quick 3D Xr covers OpenXR headsets and Apple Vision Pro ([supported platforms](https://doc.qt.io/qt-6/qt3dxr-supported-platforms.html)). Open-source Qt is mostly LGPLv3, which needs care in app-store packaging. Flutter is the main alternative, but it can't plug into plasmashell and has no official XR support.

**First release: Linux only.** The first release targets Linux with KDE Plasma alone. Other platforms come long term, so Linux-only building blocks such as KRunner are fine for it, as long as they sit behind the platform interface.

**Roadmap.** Prove the KDE shell package first. The first test is a pie that opens at the cursor on Meta and lists and switches windows on Plasma 6.8 Wayland. The Roadmap chapter sets out which form factors and inputs each release adds.
### Components and their development cycles

The shell divides into eleven major components. Each gets its own chapter and its own development cycle: the design is settled first in the artbook, then a prototype answers the technical questions, then the component is built and tested against the artbook's plates. Every component chapter ends with a **Development cycle** section in the same form: scope, what it depends on, the KDE parts it builds on, the first prototype, when it counts as done, and what to check first. The order below follows the dependencies and is a proposal.

| # | Component | What it covers | Builds on (KDE and Qt) | Depends on |
|---|---|---|---|---|
| 1 | Pie engine | Menu model and format, layout, the two pie modes, navigation, zoom, the state machine, the renderer | Qt Quick, Qt Quick Shapes | Nothing |
| 2 | Input layer | Intents, the device and input matrix, holding input while a pie is open | libinput through KWin, SDL3, layer-shell | 1 |
| 3 | Home pie and search | The eight home slices, the search overlay, quick-selects | KRunner, Baloo | 1, 2 |
| 4 | Controls inside the pie | The seven controls, built-in bindings, the app-facing API | PipeWire, MPRIS, PowerDevil | 1, 2 |
| 5 | Context pies | Reading app menus into one model, every readable menu source | DBusMenu, KFileItemActions, a Qt platform theme | 1, 2, 4 |
| 6 | The Timepiece | The clock button, status and tray, getting out of the way | libclock, StatusNotifierWatcher, libdbusmenuqt, window-management protocol | 1, 4, 5 |
| 7 | Notifications | Bead and pill, countdown, recall, history pie | libnotificationmanager | 1, 6 |
| 8 | Windows | The window overview, Alt+Tab, the window pie, screen-edge tiling | KWin Overview, Window View and TabBox; libtaskmanager; KWin tiling | 1, 5, 6 |
| 9 | The Table and widgets | The empty Table, the Table pie, Plasma widgets, the widget overlay | plasmashell containments, folder view, layer-shell, KWin blur | 1, 5 |
| 10 | The video pie | The letterbox arc over playing video (after release 1) | MPRIS, libkmpris | 1, 2, 5 |
| 11 | Themes and customization | Theme packs (look, motion and sound), editing pies, the shell's settings | The engine's geometry and look split | 1, and every component's settings |

The hosts are separate tracks: the desktop host (the KDE Plasma shell package, next chapter) carries the first release, and the XR and watch hosts come after it.

### Questions that cross components

Open questions per form factor are tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA). The items below are the architectural ones.

- **Context model:** what "context" means per form factor (focused window, selected text or file, media playing, location on screen) and what the pie shows for each.
- **Input grammar:** how one pie works with a TV remote's D-pad, a gamepad stick, a finger, a mouse flick and the keyboard. Kando's modes (point-and-click, marking, turbo, quick-select keys) are a good starting vocabulary.
- **Escape hatches:** Alt-Tab, a regular app grid and recovery when the shell crashes. Without these the pie becomes a trap.
- **Minimum shell services** for the KDE host: which of tray, notifications, OSDs and task list to keep from Plasma, and which to rebuild around the pie.
- **Release scope:** release 1 is the desktop and laptop alone, touch screens included, and later Linux releases add one form factor at a time, PC handhelds second and TV third, with the video pie and the Music pie coming after release 1 (decided 29 November; the Roadmap chapter recommends the rest).

## Roadmap: form factors and inputs by release

The order of releases 1 to 3 and release 1's inputs were decided on 29 November; the rest is a recommended path. It starts with the desktop and adds form factors in the order that reuses the most of what the previous release built. Each step changes one thing at a time where possible: a new input on a familiar screen, or a familiar input on a new screen. Releases 1 to 5 all run the same KDE Plasma shell package on Linux, which keeps the first, Linux-only stretch on one host. The later stages bring new hosts.

### The path at a glance

| Release | Form factors | Inputs added | Pie modes in use | Host |
|---|---|---|---|---|
| 1 | Desktop and laptop | Mouse, touchpad, keyboard, pen, touch screen | Node chain; child ring for keyboard only | Plasma shell package, x86-64 |
| 2 | PC handhelds, and controllers on the desktop | Controller, handheld touch screen, handheld trackpads | Adds child rings for sticks and touch on small screens | Same package, on SteamOS desktop mode and other Linux handhelds |
| 3 | TV and HTPC | D-pad remote, pointer remote, TV mouse or touchpad, TV controller | Both modes; centered pies without a pointer (rule 11.1) | Same package with the ten-foot layout |
| 4 | Tablets and phones on Linux | Touch (tablet and phone), tablet pen, keyboard folio | Node chain on tablets, child ring on phones | Same package on Plasma Mobile's stack |
| 5 | XR, flat Plasma on the Steam Frame | Controller ray, controller stick, gaze and buttons, paired keyboard and mouse in pinboards | Both modes inside flat pinboards | Same package on ARM64 SteamOS (on device), and streamed from the desktop |
| Later | Watch, Android, spatial XR, Windows | Crown and bezel, wrist tilt, hand tracking where a headset has it | As set by the matrix | New hosts: AsteroidOS, the Android launcher, a SteamVR overlay and OpenXR, Wear OS, Windows |

### Release 1: the desktop

- **Form factors:** desktop and laptop, on KDE Plasma 6.8 Wayland.
- **Inputs:** mouse, touchpad, keyboard, pen and touch screen (the desktop rows of the device and input matrix besides the controller). Touch screens on desktops and laptops are in release 1 (decided 29 November); they use node chains, as on tablets (guess).
- **What it builds:** the components at desktop scope, except two pies that come after release 1 (decided 29 November): the video pie (component 10) and the Music pie that the home pie's Music slice opens. In release 1 the Music slice keeps its place, dimmed, so the home pie's directions do not change when it arrives (interpretation, following rule 2.28). The pie engine gets both modes from the start, because the keyboard-only row already uses child rings.
- **Why first:** the shell package, KWin and plasmashell's plumbing are richest here, and every later release reuses this one.

### Release 2: controllers and PC handhelds

- **Form factors:** the desktop with a controller, and PC handhelds of the Steam Deck class.
- **Inputs added:** controller (desktop and handheld rows), the handheld's touch screen and its trackpads.
- **What carries over:** everything from release 1. A handheld runs the same KDE Plasma desktop mode, so the host, the components and the screen layout barely change.
- **What is new:** the controller path: the 2-second Guide and Menu holds, stick aiming, D-pad stepping, B to go back, and keeping games from seeing buttons while a pie is open. Touch arrives on a small screen with child rings.
- **Why here:** the controller is the input that the TV and XR releases depend on. Building it on a screen people already know isolates the new input from a new form factor.

### Release 3: TV and HTPC

- **Form factors:** TV and HTPC.
- **Inputs added:** the D-pad remote, the pointer remote, a mouse or touchpad on the sofa, and the controller as in release 2.
- **What carries over:** the controller from release 2, which already drives child rings; the pointer remote behaves like a desktop pointer with node chains (rule 11.2); the letterbox video arc comes after release 1 and is needed by this release at the latest, since TV playback relies on it (guess on timing).
- **What is new:** the ten-foot layout with larger type, borderless fullscreen apps and centered pies when no pointer remote is present (rule 11.1), the Timepiece arriving with the home pie, and remote keys such as Home, OK, Back and Recents.
- **Why here:** a TV with a remote is a controller release with a different screen. KDE's own Plasma Bigscreen shows that the same KWin stack serves the living room.

### Release 4: tablets and phones on Linux

- **Form factors:** tablets, convertibles and Linux phones.
- **Inputs added:** touch as the main input (node chains on tablets, child rings on phones), pen on tablets, and the keyboard folio.
- **What carries over:** touch from the desktop in release 1 and the handheld in release 2, pen from the desktop in release 1, and the folio's touchpad and keys from the laptop.
- **What is new:** the phone layout: the Table as the home screen, the faded bead while an app is open, and the Timepiece replacing the status bar. On a Linux phone the shell is the system shell, as Plasma Mobile is, so the Android status-bar limit does not apply here.
- **Why here:** by now every input a tablet or phone uses exists; what changes is the size of the screen and the layout around the pie.

### Release 5: XR in flat Plasma

- **Form factors:** the Steam Frame, first with Plasma running flat on the headset (mode B1) and streamed from the desktop (mode A1).
- **Inputs added:** the controller ray (node chains), the controller stick with the quick pie, gaze with a button, and a paired keyboard and mouse inside a pinboard.
- **What carries over:** the same shell package, built for ARM64 SteamOS; the controller from release 2; each pinboard is a flat Plasma virtual screen with the desktop's own rules.
- **What is new:** pinboards and the XR rows of the matrix. Whether Plasma in flat mode receives eye gaze is unverified, so gaze may move to the spatial stage.
- **Why here:** the Frame plan in the XR host chapter calls A1 and B1 "nearly free" once the KDE shell package exists, and every input except gaze is already built.

### Later: new hosts

These leave the Linux shell package and each needs a new host, so they come after the Linux releases. In order of what carries over:

1. **Watch on AsteroidOS.** Linux with Qt and QML on Wayland, so the Qt renderer carries over. New: crown and bezel stepping, wrist tilt, and the pie on the dial. AsteroidOS is the first watch platform because it reuses the Linux host; Wear OS follows after the Android launcher (rule 12.1).
2. **Android launcher** for phones and tablets. The design from release 4 carries over; the host is new, with Qt for Android and the limits described under the per-platform reality check. The Steam Frame's on-device OpenXR pie (mode B2) shares this build.
3. **Spatial XR.** The SteamVR overlay pie (mode A2), then window clusters and pinboards in 3D, then the full OpenXR desktop (mode A3). Hand tracking joins on headsets that have it.
4. **Wear OS,** with its own Compose renderer.
5. **Windows,** as an app first and a shell variant much later.

### Every matrix row has a release

| Release | Device and input rows |
|---|---|
| 1 | Desktop mouse, desktop touchpad, desktop keyboard only, desktop pen |
| 2 | Desktop controller, PC handheld controller, PC handheld touch screen, PC handheld trackpads |
| 3 | TV D-pad remote, TV pointer remote, TV mouse or touchpad, TV controller |
| 4 | Phone touch, tablet touch, tablet pen, tablet folio touchpad and keys |
| 5 | XR controller ray, XR controller stick, XR gaze and buttons (to verify), XR pinboard gaze or controller, XR pinboard keyboard and mouse |
| Later | Watch crown or bezel, watch touch and wrist tilt |

### What each release asks of the components

Most component work happens in release 1. The video pie and the Music pie are separate projects after release 1 (decided 29 November). Later releases mostly add matrix rows to the input layer and layouts to the Timepiece, the Table and the window overview:

- **Release 2:** the input layer gains controllers and gamepad capture; the Timepiece bands take touch and trackpads on the handheld.
- **Release 3:** the input layer gains remotes; windows open borderless fullscreen without a pointer remote; the window overview's single TV row; the widget overlay as a row along the bottom third.
- **Release 4:** the phone Table, the faded bead and the Timepiece in place of the status bar; the home pie under a thumb.
- **Release 5:** the whole room in the window overview, grouped by pinboard; the status pie's Passthrough slice and Recenter on the room's context pie.

Release 2 stays controllers and PC handhelds, with TV third (decided 29 November). Desktop and laptop touch screens are part of release 1 (decided 29 November). **Open point:** how long each release cycle runs.

## Desktop host: replacing the Plasma shell on KDE

This is the first host. Its look is in Artbook pp. 146 to 150.

This section weighs building the pie shell as a **replacement for plasmashell** while keeping KWin and the rest of KDE. It compares that with staying an app (the Kando model) or an extension (the Fly-Pie model).

### Plasma today

- **Latest stable:** Plasma 6.8 (6.8.0 on Oct 14, 2026; 6.8.3 on Nov 10). It's built on Qt 6.11 and KDE Frameworks 6.30. The next feature release is 6.9 on Feb 23, 2027. Plasma 6.6 is the LTS, supported until about Feb 2029. ([schedule](https://community.kde.org/Schedules/Plasma_6))
- **Wayland only:** 6.8 dropped the X11 Plasma session; X11 apps still run through Xwayland, and 6.7, the last release with an X11 session, is supported into early 2027 ([KDE blog](https://blogs.kde.org/2025/11/26/going-all-in-on-a-wayland-future/), [David Edmundson](https://planet.kde.org/david-edmundson-2026-06-02-ex-11-prepping-for-plasmas-last-x11-supported-release/)). That rules out the X11 tools Gnome-Pie relied on, but it also means one platform to target.
- **Where things live:** KWin is the compositor and window manager. plasmashell is a separate Qt/QML process that draws the panels, desktop, wallpaper, widgets, task manager, system tray, notifications and OSDs. In the [plasma-workspace](https://github.com/KDE/plasma-workspace) source, the notification server (`libnotificationmanager`), the task model (`libtaskmanager`) and the tray applet live alongside the shell, while KRunner, ksmserver and the tray's StatusNotifierWatcher (a kded module) are separate programs in the same repository. The lock screen (kscreenlocker), power management (PowerDevil), the polkit agent, the portals and System Settings live in repositories of their own and would keep running.

### Three ways to "replace" plasmashell

1. **A custom shell package.** plasmashell already supports swappable QML shell packages. That's how Plasma Mobile, Bigscreen and Nano work: each ships its own `shell` package ([Mobile](https://github.com/KDE/plasma-mobile/tree/master/shell), [Bigscreen](https://github.com/KDE/plasma-bigscreen/tree/master/shell), [Nano](https://github.com/KDE/plasma-nano/tree/master/shell)). A new package starts as a copy of the desktop's `org.kde.plasma.desktop` ([desktoppackage](https://github.com/KDE/plasma-desktop/tree/master/desktoppackage)), renamed, and is selected with `plasmashell --shell-plugin` ([main.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/main.cpp)), the `PLASMA_DEFAULT_SHELL` variable ([shellcorona.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/shellcorona.cpp)) or a session `.desktop` file ([how-to](https://wackyideas.neocities.org/blogposts/2025/11/15/kde-custom-shells)). Tick-Tock would keep all of plasmashell's plumbing and replace the layout and UI with pie menus.
2. **A separate shell process in a custom Plasma session.** The session runs `startplasma-wayland` with the Tick-Tock binary in place of plasmashell, keeping KWin and the KDE services. Its surfaces use layer-shell through [LayerShellQt](https://github.com/KDE/layer-shell-qt/blob/master/src/interfaces/window.h), which is what Plasma's own panel uses ([panelview.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/panelview.cpp)).
3. **Fork or extend KWin itself.** This means KWin C++ plugins or effects, or a KWin fork. It's the Fly-Pie model applied to KDE.

### Pros of replacing plasmashell

- **Tick-Tock owns the whole desktop surface.** Pie menus can be the primary interface instead of a popup on top of someone else's desktop. That's the difference between a shell and a launcher.
- **It gets the context Kando has to work around.** KWin's privileged Wayland protocols, such as window management (the task list, activating windows) and fake input, are withheld only from sandboxed clients: KWin refuses them to a client that systemd runs in a Flatpak or Snap app unit ([wayland_server.cpp](https://github.com/KDE/kwin/blob/master/src/wayland_server.cpp), [clientconnection.cpp](https://github.com/KDE/kwin/blob/master/src/wayland/clientconnection.cpp)). Plasma 5 gated them through an `X-KDE-Wayland-Interfaces` key in the program's `.desktop` file ([D22589](https://phabricator.kde.org/D22589?id=62852)), and today's plasmashell `.desktop` file no longer carries one ([desktop file](https://github.com/KDE/plasma-workspace/blob/master/shell/org.kde.plasmashell.desktop.cmake)). The protocols alone don't give the pointer position or the focused window's details, which is why Kando's KDE backend needs a KWin effect plugin, or a KWin script its code calls "a bit hacky", plus the GlobalShortcuts and RemoteDesktop portals ([backend.ts](https://github.com/kando-menu/kando/blob/main/src/main/backends/linux/kde/wayland/backend.ts)). A shell is better placed: plasmashell already owns Meta as a global shortcut ([shellcorona.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/shellcorona.cpp)), and a pie surface that covers the screen learns the pointer position when the pointer enters it. That last point still needs a prototype.
- **KDE's hard parts come for free.** KWin's compositing and effects, the lock screen, power, Bluetooth and network services, portals, System Settings, KDE apps and Frameworks all stay. Option 1 also keeps the panel, tray and notification code that hasn't been replaced yet.
- **One target, Wayland only.** 6.8 removing X11 means one input and windowing model to design for, which is exactly the variable that forced Gnome-Pie's rewrite ([Gnome-Pie 0.7.1 and Wayland](https://schneegans.github.io/news/2017/07/09/gnome-pie-071.html)).
- **Qt/QML is a good fit for animated radial UI.** It renders on the GPU and runs as native code without a bundled browser engine, which matters for a process that never exits (Electron's weight is Kando's main criticism).
- **Incremental path.** Option 1 allows shipping something usable fast, then moving pieces out into option 2 one at a time.

### Cons and risks

- **The amount of work is huge, and it's the Fly-Pie trap again.** A real shell has to provide a notification server, a StatusNotifierItem tray host, a task manager, OSDs for volume and brightness, the wallpaper/desktop, multi-monitor handling and an activities UI. Users notice the moment any of these is missing. Kando shows the same pattern on a smaller scale: its settings editor is almost four times the size of the menu itself.
- **Tied to KDE and to private APIs.** Plasma's window-management and fake-input protocols are KDE-specific. They aren't supported on GNOME, wlroots compositors or other platforms. That gives up the portability Kando rewrote itself for.
- **API churn on a fast release cycle.** Plasma ships a feature release about every 4 months. The QML shell internals and KWin's C++ plugin API are not stable promises. Option 3 especially would mean a port every release, which is what wore down Fly-Pie. Targeting the 6.6 LTS reduces this but freezes the project on older Qt.
- **Weak documentation.** Shell packages and the protocol rules are mostly documented in source code and forum posts, not official guides. The KDE wiki page on shell packages was last edited in 2014 ([Plasma/shellPackage](https://community.kde.org/Plasma/shellPackage)).
- **Existing widgets are lost.** Option 2 drops the whole Plasma widget ecosystem unless the new process hosts plasmoids itself. Option 1 keeps it.
- **Packaging and session setup.** The shell needs a session entry, systemd user units and distro packaging. A crash in the shell means a blank desktop, so it needs a reliable restart path. Option 1 inherits plasmashell's: its `plasma-plasmashell.service` unit restarts it on failure ([service file](https://github.com/KDE/plasma-workspace/blob/master/shell/plasma-plasmashell.service.in)), and KCrash restarts it as well ([main.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/main.cpp)). Option 2 has to provide its own.
- **Smaller audience.** Only KDE Wayland users can use it, and a full shell replacement is a big commitment to ask of them.

### Compared with the other approaches

|  | App (Kando model) | KWin extension (Fly-Pie model) | Shell package (option 1) | Own shell process (option 2) |
| --- | --- | --- | --- | --- |
| Owns the desktop | No | Partly | Yes | Yes |
| Privileged input/window access | Only through workarounds (KWin plugin, portals) | Full | Full (inherits plasmashell's) | Full unless sandboxed |
| Work before first useful version | Low | Medium | Low to medium | High |
| Breaks on Plasma upgrades | Rarely | Every release | Sometimes | Sometimes |
| Portable beyond KDE | Yes | No | No | No, unless the platform layer is abstracted |
| Runtime weight | Heavy if Electron | Light | Light | Light |

### Recommendation

Start with **option 1, a custom plasmashell shell package**, with the pie menu as the main interface, and target Plasma 6.8 Wayland. It gets a real shell running quickly, inherits plasmashell's access and keeps the tray, notifications and widgets working while the rest is built. Write the pie engine (menu model, renderer and actions) as a separate Qt/QML module behind Tick-Tock's own platform interface. Then it can move to option 2 later, or be hosted elsewhere, without a rewrite. Avoid KWin C++ plugins unless something truly can't be done from the shell side. That's the per-release porting cost that ended Fly-Pie.

The main thing to prove first: a prototype shell package that opens a pie at the cursor on a global shortcut and lists and activates windows, all on 6.8 Wayland. If that works without KWin plugins, the approach holds up.
### Forks, repositories and other KDE versions

The companion document *KDE foundations* reads the history of KWin, plasma-workspace, libplasma, KRunner, Plasma Mobile and Plasma Bigscreen, and of the forks and add-ons built around them. Its plan for this host was approved on 29 November:

- **Fork none of the large projects.** KWinFT and Theseus' Ship stopped in 2024, Latte Dock never left Qt 5, NX Desktop was discontinued in 2025, and third-party KWin C++ effects break on every release. Only shells released with Plasma, Plasma Mobile and Bigscreen, have lasted.
- **Copy a few leaf pieces:** the QML of KWin's Overview effect for the window overview, and Plasma Mobile's session and settings-overlay pattern. Changes needed inside KWin, plasmashell or KRunner go upstream as merge requests.
- **Split the code by the stability of what it uses.** The core and renderer use only Qt and KDE Frameworks, which keep binary compatibility through KF6. The Plasma host, mostly QML, follows Plasma's version numbers and has one branch per supported Plasma release, tested nightly against Plasma's development branch.
- **Run as a session on the installed Plasma.** Tick-Tock installs its own login session that sets its shell package and a separate settings overlay, as Plasma Mobile does, and refuses to start on a Plasma outside its supported range (the current and previous releases and the 6.6 long-term release). Devices ship as tested images.
- **Join KDE once release 1 is complete** (decided 29 November): the project builds independently, with its component repositories private, until release 1 ships, then applies to the KDE Incubator, aiming for Plasma's release set. Every part, the Plasma host, the core and the renderers, is GPL-2.0-or-later (decided 29 November), so changes to the core stay open on every host.

## Checked against the wishlist

The wishlist in the Overview chapter scores each way of building Tick-Tock as follows.

### How each option scores

| Wishlist item | Kando as base (Electron app) | Fly-Pie model (compositor extension) | Plasma shell package or replacement |
| --- | --- | --- | --- |
| Pie is the primary navigation | Weak. It's a launcher on top of someone else's desktop | Medium | **Strong.** The shell owns the desktop |
| Context-aware everywhere | Weak. Needs a KWin plugin and portals just to know the focused window and cursor | Strong | **Strong.** The shell gets the window list, focus, cursor and input |
| Meta as standalone home key | Weak. On KDE Wayland it can only get shortcuts through the portal, and Meta-alone is owned by plasmashell | Strong | **Strong.** plasmashell registers Meta alone (and Alt+F1) as its own global shortcut, which today opens the app launcher ([shellcorona.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/shellcorona.cpp)) |
| Future-forward | Medium. Electron is mature but heavy | GNOME only | **Strong.** Plasma 6.8 is Wayland-only, with HDR, VRR and modern Qt |
| Portable (Android, Windows) | Medium. Windows yes, **Android no** (no Electron on Android) | None | **None by itself.** KDE only |
| Input-flexible | **Strong design precedent:** touch, pen, gamepad and keyboard quick-select already work ([#291](https://github.com/kando-menu/kando/issues/291)) | Medium | Depends on what is built, though Plasma Mobile and Bigscreen show KDE handles phone and TV |

### What changes

**Portability changes the recommendation more than anything else.** None of the three projects, and none of the KDE options, reaches an Android launcher. The same lesson from the lineage applies, only stronger: Gnome-Pie and Fly-Pie both died because their core was welded to one platform. So the shell can't *be* a Plasma shell. It needs a **portable core** with a **thin host for each platform**, and the KDE shell is just the first host.

**Kando drops from "base" to "reference."** Electron doesn't run on Android, and a launcher that's always running can't afford Electron's memory use on a phone or TV box. Kando is still the best design to learn from: its `menus.json` schema, workflow actions, input modes and theme ideas. Its MIT license allows borrowing freely, but the code would be rewritten.

**The KDE recommendation stands, as the first host.** "Context-aware everywhere" and "Meta as home" are exactly what a shell gets and an app can't. Starting with a Plasma shell package is still the fastest way to prove the concept on desktop.

**XR as a target makes the case for Qt stronger.** Qt Quick 3D Xr (Qt 6.8 and later) lists Meta Quest 3, standalone and PC-tethered, and Apple Vision Pro as its first-tier platforms; Vision Pro is the one that doesn't use OpenXR. Quest 2 and HTC Vive on Linux are second tier, and Android XR is not listed ([supported platforms](https://doc.qt.io/qt-6/qt3dxr-supported-platforms.html)). The same QML core could drive a 3D pie, and Android XR headsets would share the Android launcher host if Qt adds them. On Linux the XR desktop is still experimental. A draft KWin merge request, "VR Mode", turns KWin into a 3D desktop with Qt Quick 3D Xr on Monado or WiVRn, but it needs patched Qt and Xwayland ([KWin MR 8671](https://invent.kde.org/plasma/kwin/-/merge_requests/8671)). Earlier, Collabora's xrdesktop brought GNOME and KWin windows into VR ([xrdesktop 0.14, 2020](https://www.collabora.com/news-and-blog/news-and-events/xrdesktop-014-with-openxr-support-released.html)), and [Stardust XR](https://github.com/StardustXR/server) is a display server for VR and AR headsets on Linux. That fits the future-forward goal but would be a separate host later. Radial menus suit XR well (hand ray or gaze to aim, pinch to select), so the input grammar should include hand tracking, gaze and 6DoF controllers from the start, not as an add-on.

**Plasma-widget friendly but empty by default favors the shell package even more.** Inside plasmashell (option 1), plasmoids work as they are. The default empty state is just a default layout script that creates no panel and an empty desktop containment. plasmashell runs a Look and Feel package's `layouts/<shell>-layout.js` if there is one, and otherwise the shell package's own default layout ([shellcorona.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/shellcorona.cpp)). A minimal tray can be a stripped-down system tray widget, or a tiny status area of Tick-Tock's own on a layer-shell surface. A standalone shell process (option 2) would have to host plasmoids itself, which is a big job, so this wish argues for staying in plasmashell longer. One limit: plasmoids exist only on KDE. On Android and Windows, "widgets" would map to native app widgets or to pie-native cards, so the core should treat widgets as a host feature, not a core feature.

### Per-platform reality check

- **KDE desktop, HTPC and TV:** the best fit. Meta-alone already belongs to the shell. A shell knows the focused window, can place the pie at the cursor and can send input. Plasma Bigscreen (TV) and Plasma Mobile show that one KWin stack can serve couch and touch form factors.
- **Android launcher:** the home button and gestures land on the launcher, which is the right hook. One catch: **pressing home leaves the current app, so the launcher loses its context.** Making the pie context-aware over other apps needs an Accessibility service or an overlay. Google Play reserves the accessibility-tool exemption for services that help people with disabilities and requires every other app to show a prominent disclosure and file a declaration ([Play policy](https://support.google.com/googleplay/android-developer/answer/10964491?hl=en)). A hardware Meta key on Android is handled by the system first. Plan on "home gesture or button opens the pie" on Android, with context limited to what Android exposes.
- **Windows shell:** the hardest target. The Start key belongs to Explorer. A true shell replacement, through the Winlogon custom shell setting ([CustomShell policy](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-admx-winlogon#customshell)) or Shell Launcher on Enterprise and Education editions ([Shell Launcher](https://learn.microsoft.com/windows/configuration/shell-launcher/)), replaces Explorer and with it the taskbar, tray and notifications. A realistic path is a background app, the way Kando works on Windows: it binds a global shortcut, reads the foreground window with `GetForegroundWindow` and simulates input with `SendInput` ([Native.cpp](https://github.com/kando-menu/kando/blob/main/src/main/backends/windows/native/Native.cpp)). Grabbing the Win key alone would need a low-level keyboard hook ([LowLevelKeyboardProc](https://learn.microsoft.com/windows/win32/winmsg/lowlevelkeyboardproc)). Full shell replacement would come much later, if ever.
## Pie engine

The pie engine is the core every other component sits on: the menu and context model, the layout rules, the two pie modes, navigation, zoom and the renderer. It is the part written to be portable (see Architecture).

### Two pie modes: node chain and child ring

The shell is input- and form-factor-aware, and that is settled (design rule 1.9, Artbook p. 12). The same menu unfolds in one of two ways, and the shell switches the moment the active input changes (Artbook p. 19).

- **Node chain** (from Fly-Pie and Kando, kept as is): for a free pointer that travels, such as a mouse, touchpad, pen, finger on a large screen, or XR controller ray. Choosing a slice with more inside opens a new pie where the stroke ended, and the parent shrinks to a linked node (Artbook p. 20).
- **Child ring** (new in Tick-Tock): for inputs that spring back to center or step, such as a stick, D-pad, crown, bezel, gaze plus a button, or a motion remote, and on small screens. Submenus open as concentric rings around the same hub (Artbook p. 21).

**What's different from the lineage:** Fly-Pie and Kando only chain. Tick-Tock picks per device and input, and a stroke learned in a node chain is the same sequence of directions in child rings. That avoids the "rewrite dropped my expert gesture" complaint Kando users raised ([#303](https://github.com/kando-menu/kando/issues/303)). The approved device and input matrix (Input layer chapter) sets the mode for each case. A proposed setting to force one mode everywhere is tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA).

### Navigation: two ways in and the hub

**Two ways in** (design rules 1.2, 1.3 and 1.5, Artbook p. 12). Meta, or Home on other devices, always opens the home pie, at the pointer on pointer input. The home pie has a slice dedicated to the context. Selecting it swaps the home pie for the context pie of whatever it was summoned over, such as the window, file, selection or player, in the same spot and exactly as a right-click would open it; that pie's hub leads back home. Each device's own context trigger opens that context pie directly, the way a right-click menu works today but with more in it: right-click with a mouse, press and hold on touch, the options button on a remote, and holding Menu for 2 s on a controller, matching the 2 s Guide hold for home (the full list is in the Context pies chapter). On a controller, holding the Guide button for 2 seconds opens the home pie, and its Table slice takes the person back to the Table.

**Hub to home (decided):** selecting the center of any context pie opens the global home pie. It takes a deliberate click, tap or press. Dragging out and back to the hub, then releasing, still cancels (Artbook p. 12, rule 1.4, and p. 18).

**Hit targets reach the screen edge (rule 1.12, Artbook p. 13).** A slice's click and touch target is not the drawn slice but its whole angular sector, from the edge of the hub out to the edge of the screen. The pointer only has to leave the hub in roughly the right direction; how far it travels does not matter, so on a mouse or touchpad an overshoot still lands on the slice, and a pie near a screen edge gains the edge itself as an unmissable stop. The engine therefore hit-tests every pie by angle alone outside the hub, the way a stick or gaze already aims, and the drawn slices only show where the sectors are. This is the "infinite wedge" of marking-menu research (see Scale independence, below). What follows from it:

- **Cancel is back to the hub, Esc, or the input's right-click (rule 1.12).** Outside the hub every point on the screen belongs to a slice, so a click or a lift there selects, and clicking outside no longer closes a pie. Instead a pie cancels when a stroke returns to the hub before release (rule 1.4), with Esc, or with the right-click action of the input in hand: a right-click on a mouse, a two-finger tap on a touchpad, B on a controller, and Back on a TV remote. The rule names each of these except the pen, and press and hold covers the watch too; the barrel button on a pen is an interpretation. Inside a submenu, a node chain or a child ring, Esc, B and the right-click action go back one level, and at the top level they close the pie (rule 1.12).
- **Destructive slices still need the pull.** A click in a destructive slice's sector aims it but does not run it; the pull past the rim to the notch is still required (rule 2.14; interpretation).
- **Node chains.** Only the newest pie's sectors extend to the edge; the parent nodes keep their drawn targets so that going back stays possible (guess).
- **Several screens and XR.** Sectors stop at the edge of the screen the pie is on (guess). In XR the sectors extend across the pie's plane, for a ray or gaze (guess).

### Scale independence: checked against marking-menu research

Kurtenbach, Fitzmaurice, Khan and Almeida's *Scale Independence in Marking Menus* (Alias; its latest reference is from 2004) is the research basis for direction-only selection. Its argument: a radial menu chooses by the direction of a movement, not by where it ends, so a movement of any size selects the same item and the hand can move ballistically, without watching how far it goes. For a single-level menu this needs nothing more than item areas shaped as "infinite size" wedges beyond a small no-selection zone at the center. Hierarchies are harder. A submenu that opens when the pointer crosses the menu's edge makes movement depend on size again, and a mark drawn larger or smaller selects a different item. A submenu that opens on a pause stays independent of size but slows the stroke. The paper's answer is a separate mark mode with a recognizer that splits the whole stroke at its corners ("articulation points") and reads one direction per level.

Its experiment, with 8 people drawing 6,400 practiced two-level marks with a pen and a mouse, found:

- **Small marks are faster.** With the pen, the smallest marks took 0.33 s and the largest 0.53 s. The difference was smaller than the distance suggests, because people worked harder on large marks.
- **People vary their mark size without meaning to**, and the variation grew with size, so a system should accept marks of any size.
- **There is a lower bound.** The smallest marks (60 pixels, 18 mm, across two segments) had the highest shape error rate (4.2% against about 2.8% for the rest), which the authors put down to digitizer and recognizer noise rather than the hand.
- **The pen beat the mouse** on time and errors. "V" shapes and upward strokes felt awkward with a mouse.

**Where Tick-Tock's rules follow it**

- **Hit targets reaching the screen edge** are the paper's infinite wedges, bounded by the screen. Selection depends only on direction once the pointer leaves the hub.
- **Pie zoom** (rule 1.15) changes size only, so with wedges it cannot change which slice a stroke selects.
- **Stable directions** (rules 2.30 and 2.31: slices keep their places and anchored verbs point the same way in every app) are what let a stroke learned once become a mark.
- **One-stroke selection** (press, drag and release, rule 2.17) and the open pie that waits after a click are the paper's mark mode and menu mode. The open pie is the rehearsal that teaches the stroke.
- **Late content never makes the pie wait** (rule 2.23), which keeps "mouse ahead" possible: a stroke can run ahead of what is drawn.
- **Sticks** aim by angle alone and ignore how far they are pushed past the dead zone, so they are scale independent by nature.

**Where it breaks down, with proposals**

| Rule | The problem | Proposal |
|---|---|---|
| Node chains open the next pie "Kando or Fly-Pie style" (rules 1.9 and 2.23) | Kando opens a submenu on a turn of at least 20 degrees or a 100 ms pause, but only after a stroke of at least 150 pixels, with a 50-pixel dead zone ([settings](https://github.com/kando-menu/kando/blob/main/src/common/settings-schemata/general-settings-v1.ts), [gesture detector](https://github.com/kando-menu/kando/blob/main/src/menu-renderer/input-methods/gesture-detector.ts)). Fixed pixel lengths set a floor on mark size that does not follow screen density or pie zoom, and the paper's whole two-level mark at its smallest was 60 pixels. | Detect corners and pauses as Kando does, but set every threshold in millimetres, scaled by pie zoom. On release, re-read the whole stroke with the paper's method (equal segments, one per level) when live detection found fewer corners than the stroke has levels. |
| Phone child rings: "flick past it onto its child ring" (matrix, as first written) | This was boundary crossing: the child ring was chosen by how far the finger travelled, which is the scale-dependent case the paper warns about, and it collided with sectors that reach the screen edge. | Decided 29 November, lift then tap: lifting on a slice with more inside opens its child ring and the pie waits; a second touch anywhere outside the hub chooses in that ring by direction, as a tap or a short stroke. Nested choices on a phone always take two touches, in exchange for reliability at any stroke size. |
| The hub as the no-selection zone (rules 1.3 and 1.4) | The hub is drawn large so a name and metadata can be read under a finger, so the smallest possible mark is the hub's radius, well above the paper's 18 mm marks. | Accepted as a compromise (decided 29 November): wedges start at the edge of the drawn hub, which stays the place to read names and the zone that cancels. |
| Hollow rings over thumbnails (rule 2.32) | The open viewport makes the center three quarters of the radius wide, so every stroke must reach the thin rim before it selects. | Accepted as a compromise (decided 29 November): keeping the content identifiable is worth the longer minimum stroke. |
| Missing items closed the ring per target (rule 2.30 as first written) | When one target lacked an item that another target of the same kind has, the remaining slices spread out and changed direction, so the same stroke selected a different item on different files. Marks depend on stable directions. | Decided 29 November: the ring closes up only between kinds of target, and an item a specific target cannot do stays dimmed in place (rules 2.28 and 2.30, plate on Artbook p. 52). |
| Pull past the rim (rule 2.14) | Deliberately scale dependent: a destructive slice needs a drag to the notch, so it can never be chosen by a quick mark. | Keep it, as a safety feature, and scale the notch distance with pie zoom. |
| The letterbox arc (rule 2.1) and narrow fans | The video arc chooses by position along a line, which is how a linear menu works, not by direction. Quarter fans in corners squeeze seven slices into 90 degrees, about 13 degrees each, much narrower than the 45 degrees of an eight-slice pie. | Accept both as trade-offs for content and placement. For marks, keep fans to five slices or fewer where possible, and let distance help: farther along a wedge, a small angle is easier to hit. |
| Menu depth (rule 2.23: a list below the third level) | The paper shows that straight-line marks become ambiguous beyond two levels, and cites limits on expert marks in deeper menus. | Keep frequent commands within two levels of the home pie and context pies, and treat the third level as menu-mode only. |
| Default motion (all timings doubled, bloom 280 ms) | The paper found it "visually irritating" to watch submenus flash past during fast strokes. A long bloom on every level of a fast stroke repeats that. | Never gate selection on an animation, and let a stroke that has already left the hub skip or shorten the bloom of the pies it passes through. |

The paper studied a pen and a mouse only, with eight right-handed men, and its effort measure is described by its authors as speculative. Touch, sticks, crowns and gaze are outside its experiment, so the rows above that concern them are reasoned from its argument rather than from its data.

### Zoom and the edge fan

**Pie zoom:** every open pie can be grown or shrunk with Ctrl and the scroll wheel, a pinch, Ctrl with plus or minus, or the triggers on a controller. Zoom changes only the size; slices keep their order, directions and actions (design rule 1.15, Artbook pp. 13 and 24). In XR 3D space, zoom is distance: the pie moves nearer to or farther from the camera with the stick, or by gripping the pie and pulling it (design rule 1.16, Artbook pp. 13 and 25). Because directions never change, a stroke learned at one size works at every size, which fits the single gesture vocabulary above.

**Engine consequence:** the menu model, the layout engine and the renderer stay separate. The layout engine owns node positions, avoiding screen edges, child rings and converting between the two modes. On every platform, a pie summoned too close to a screen edge opens as an edge fan so that no slice is cut off (design rule 1.6, Artbook pp. 12, 26 and 37). Kando and Fly-Pie instead clamp the whole menu inside the monitor ([Kando menu.ts](https://github.com/kando-menu/kando/blob/main/src/menu-renderer/menu.ts), [Fly-Pie Menu.js](https://github.com/Schneegans/Fly-Pie/blob/main/src/extension/Menu.js)), which moves the pie away from the pointer.

### Development cycle

- **Scope.** The menu and context model with its versioned data format, the layout engine (node chains, child rings, the edge fan, zoom), the pie's state machine, and the QML renderer with the default look.
- **Depends on.** Nothing. Every other component depends on it.
- **Builds on.** Qt Quick and the Qt Quick Shapes curve renderer for rims, arcs and ticks; Qt SCXML or a hand-written state machine; layer-shell-qt for the pie surface.
- **First prototype.** A pie that opens at the cursor on Meta in a nested `kwin_wayland` session, in both modes, with the edge fan and zoom. This is the first half of the roadmap's first test.
- **Done when.** Every slice can be hit anywhere in its sector out to the screen edge, a stroke gives the same result in a node chain and in child rings, at every zoom, and the state machine's tables for Back, hub-to-home and dismissing pass.
- **To check first.** Getting the pointer position at the moment Meta is pressed, before the pie surface exists.
- **Open points.** A setting to force one pie mode everywhere (proposed, in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)); whether parent nodes in a chain keep their own targets; where sectors stop on several screens.

## Input layer and the device matrix

The input layer turns every device's raw input into the engine's few intents and decides, from the device and input matrix, how each pie opens and behaves.

### First-class inputs

Design rule: **controllers, touch devices (screens and pads) and motion input are all first-class.** Keyboard and mouse aren't the default with the rest bolted on. Every input should be able to summon, aim, select and back out of Tick-Tock without help from another device.

**One intent model for every device.** The engine shouldn't know about devices at all. Each host turns raw input into a few intents:

- **Summon** at a place or in a context (home key, crown press, controller button, touchpad gesture, long-press).
- **Aim** by angle and strength. This can be *absolute* (stick angle, touch point, gaze, controller ray) or *relative* (mouse or touchpad movement, motion tilt).
- **Step** to the previous or next slice (crown, bezel, D-pad, scroll wheel, bumpers).
- **Select, back and home.**
- **Feedback** out to the device: a haptic "tick" as you cross each slice, on controllers, watches, phones and haptic touchpads. That's a good fit for the Tick-Tock name.

| Input | How it drives the pie | Platform notes |
| --- | --- | --- |
| **Controllers** (Xbox, PlayStation, Switch-style, Steam Controller, Steam Frame, TV remotes) | The analog stick is ideal: its angle *is* the slice, with no cursor needed. A trigger or face button selects, B goes back, bumpers step rings, and the D-pad steps around the full ring, one slice at a time. Holding Guide for 2 seconds opens the home pie. Where Guide is reserved (the Steam Frame, or a Steam Deck under Steam) or missing, holding View and Menu together for 2 seconds opens it instead; Guide stays the first choice wherever it is free (rule 1.2). | Linux: SDL3 for gamepads, including gyro ([SDL_SetGamepadSensorEnabled](https://wiki.libsdl.org/SDL3/SDL_SetGamepadSensorEnabled)) and rumble. Qt 6 has no official Gamepad module: Qt Gamepad was never ported, and only an unofficial port exists ([Arno Rehn, 2023](https://planet.kde.org/arno-rehn-2023-10-31-qtgamepad-ported-to-qt-6)). Android: `InputDevice` and `MotionEvent`. Steam devices: Steam Input sits in between. |
| **Touch screens** (phone, tablet, desktop touch, watch) | Tap a slice, or press and drag outward from where your finger is (marking mode). Long-press or an edge swipe summons. The pie opens under the finger, so it shouldn't be covered by the hand, and the aimed slice's name and metadata show in the hub, where a finger on the slice doesn't hide them. | Linux: libinput through KWin. Android: `MotionEvent`. Watches need fewer, larger slices. |
| **Touchpads** (laptop pads, external pads) | A multi-finger gesture such as a 3-finger press summons the pie at the cursor, and the swipe direction picks the slice. Movement is relative, not absolute. | KWin already uses four-finger swipes up and down for Overview and the desktop grid ([overvieweffect.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/overview/overvieweffect.cpp)), three- and four-finger swipes for virtual desktops ([virtualdesktops.cpp](https://github.com/KDE/kwin/blob/master/src/virtualdesktops.cpp)) and a three-finger pinch for zoom ([zoom.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/zoom/zoom.cpp)). The shell has to coordinate with or reassign those. A press is libinput's hold gesture, which KWin forwards only to the surface under the pointer ([pointergestures_v1.cpp](https://github.com/KDE/kwin/blob/master/src/wayland/pointergestures_v1.cpp)), so a global three-finger press needs a check. Haptic pads can tick. |
| **Motion** (controller gyro, phone or watch tilt, air mice and pointer remotes, XR controllers, head or eye tracking) | Tilt or point to aim, then a button or flick selects. Gyro aiming makes a precise, fast pie on a controller. Wrist tilt and twist can step slices on a watch. | SDL3 gyro on Linux. `SensorManager` on Android. OpenXR for XR controllers and eye gaze. Motion needs smoothing, a dead zone, and a recenter action. |
| **Keyboard and mouse** | Meta summons the home pie and right-click the context pie, the mouse flicks or clicks, typing searches, and combinations that start with Ctrl, Alt or Meta quick-select slices. | Still supported, just not privileged. |

**Requirements that follow:**

- **Several devices at once, with hot-plugging.** A user may hold a controller while touching the screen. The pie follows whichever device summoned it and can hand off mid-gesture.
- **Tuning per device:** dead zones, sensitivity, slice count and ring depth. A TV remote, a watch crown and a gyro need different defaults.
- **Device-aware layout:** the same menu can show 4 slices for a D-pad, 8 for a stick or mouse, and fewer, bigger slices for touch on a watch. The spec should describe menus abstractly and let the layout adapt.
- **No dead ends:** every device needs a way to go back, go home and escape. This matters most for motion and controllers, where there's no keyboard to fall back on.
- **Accessibility:** switch access and dwell-to-select (for gaze and motion) fit the same intent model almost for free.

**An open pie holds every input (decided).** Once a pie is summoned, every input goes to the pie until it is dismissed: no other open application receives keys, clicks, touches or buttons (design rule 1.11, Artbook p. 12). Input that isn't bound to a slice or an action of the pie is ignored until the pie closes. A shortcut pressed while a pie is open that matches one of its slices triggers that slice, and the slice's actions run as usual. Slices themselves may act on the content underneath, whatever it is; only hardware input is held. A pie may declare exceptions to this, such as a drawing tool pie that lets the pen keep drawing while the other hand holds the pie, but unless a pie specifies one, the general rule applies. In the engine this is a per-pie input pass-through list, empty by default. This is what lets a pie over a video carry its own playback controls without the player's controls reacting underneath. On KDE the pie surface can take exclusive keyboard focus through the layer-shell protocol (`keyboard_interactivity` set to exclusive, [protocol](https://github.com/KDE/layer-shell-qt/blob/master/src/wlr-layer-shell-unstable-v1.xml); [LayerShellQt](https://github.com/KDE/layer-shell-qt/blob/master/src/interfaces/window.h)) and cover the screen to catch pointer and touch input. Controllers are the hard case: games and some players read gamepads directly from the kernel or through SDL rather than through the compositor, so the shell must make sure those apps don't also see the buttons while a pie is open. How to do that is an open technical point.

### Pie modes by device and input

The matrix below (Artbook section 1.5, pp. 22 and 23) is approved and sets the pie mode, the home and context triggers, aiming, selecting and going back for every device and input. It is a starting point: user feedback and human testing may change it. The working copy is the [device and input matrix](https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm), which also lists the artbook pages still to update. Pointers that travel get node chains; on the desktop and on TV that covers every pointing device, including a pointer remote. Inputs that spring back to center or step get child rings, and so do small screens. The D-pad and arrow keys step around the full ring, one slice at a time; there is no four-way pie. The mode switches the moment the active input changes, for example when a controller is picked up at a desk.

| Device · input | Mode | Home pie | Context pie | Aim, then select | Back and out |
|---|---|---|---|---|---|
| Desktop · mouse | Node chain | Meta at the pointer, or click the clock | Right-click | Pointer direction, then release or click | Parent node; Esc or right-click back a level, then closes |
| Desktop · touchpad | Node chain | Meta, or tap the clock | Two-finger tap; three-finger press on a title bar for the window pie | Pointer direction, then release or tap | Parent node; Esc or a two-finger tap |
| Desktop · keyboard only | Child ring | Meta at the focused item | Menu key or Shift+F10 | Arrow keys step around the ring, then Enter or a Ctrl, Alt or Meta quick-select | Esc back a level, then closes |
| Desktop · pen | Node chain | The clock, or Meta | Barrel button | Pen direction, then lift | Parent node; barrel button |
| Desktop · touch screen | Node chain (guess, as on tablets) | Tap the clock, or press it and slide | Press and hold | Drag toward a slice, then lift | Parent node; press and hold; tap the hub for home |
| Desktop · controller | Child ring | Hold Guide 2 s | Hold Menu 2 s | Stick angle (D-pad steps), then A | B leaves a ring, then closes |
| PC handheld · controller | Child ring | Hold Guide 2 s (View and Menu together for 2 s under Steam), or tap the clock | Hold Menu 2 s on the focused item | Stick angle (D-pad steps), then A | B leaves a ring, then closes |
| PC handheld · touch screen | Child ring | Tap the clock | Press and hold | Slide onto a slice, then lift | Press and hold; tap the hub for home |
| PC handheld · trackpads | Child ring, like the sticks (decided 29 November; the one pointing device that does not use node chains) | Tap the clock, or hold Guide 2 s | Two-finger tap | Pointer direction, then release or click | Two-finger tap or B leaves a ring |
| Phone · touch | Child ring, at most six slices in a turned hexagon (slots at 1, 3, 5, 7, 9 and 11 o'clock) | Tap the clock above the gesture bar, or press it and slide | Press and hold | Drag toward a slice, then lift; a slice with more inside opens its child ring, and a second touch chooses in it by direction | Press and hold, or slide back to the hub and lift, to cancel; tap the hub for home |
| Tablet · touch | Node chain | Tap the clock on the side edge, or press it and slide | Press and hold | Drag toward a slice, then lift | Parent node; press and hold; hub for home |
| Tablet · pen | Node chain | Tap the clock | Barrel button | Pen direction, then lift | Parent node; barrel button |
| Tablet · folio touchpad and keys | Node chain | Meta | Two-finger tap, or the Menu key | Pointer direction, then release or a quick-select | Esc or a two-finger tap |
| TV · D-pad remote | Child ring | Home button | Long press OK | D-pad steps around the ring, then OK | Back leaves a ring, then closes |
| TV · pointer remote | Node chain | Home button | Hold OK with the pointer still | Pointer direction (tilt moves the pointer), then release OK | Parent node; Back a level, then closes; holding OK while moving drags |
| TV · mouse or touchpad | Node chain | Meta at the pointer, or the Home button | Right-click, or a two-finger tap | Pointer direction, then release or click | Parent node; Esc, right-click or a two-finger tap back a level, then closes |
| TV · controller | Child ring | Hold Guide 2 s | Hold Menu 2 s | Stick angle (D-pad steps), then A | B leaves a ring, then closes |
| XR · gaze and buttons | Child ring | Look at the clock and press A, or hold View and Menu together 2 s (Guide is reserved) | Hold Menu 2 s while looking at the item | Gaze, then A or dwell | B leaves a ring, then closes |
| XR · controller ray | Node chain | Hold View and Menu together 2 s (Guide is reserved), or point at the clock and press A | Hold Menu 2 s on the item | Ray direction, then A | Parent node; B |
| XR · controller stick | Child ring | Hold View and Menu together 2 s (Guide is reserved) | Hold Menu 2 s | Stick angle (hold the stick for the quick pie), then A or release | B leaves a ring, then closes |
| XR pinboard · gaze or controller | Child ring | The clock and A, or hold View and Menu together 2 s (Guide is reserved) | Hold Menu 2 s | Gaze or stick, then A | B leaves a ring |
| XR pinboard · keyboard and mouse | Node chain | Meta | Right-click | As on the desktop | As on the desktop |
| Watch · crown or bezel | Child ring | Press the crown, tap the dial's center, or pull from the center | Press and hold | Each detent or bezel click steps one slice, then press the crown | Selecting the hub opens home; press and hold on the face cancels |
| Watch · touch and wrist tilt | Child ring | Tap the dial's center, or pull from the center to choose in one stroke | Press and hold | Tilt toward a slice or drag, then tap | Swipe to the hub; press and hold cancels |

Open points in the matrix, each filled with a guess for now: what a short tap of Guide does (passed to the platform overlay); what a short press of Menu does (passed to the app or game); what each modifier quick-selects (Alt with the app's mnemonic, Ctrl with its shortcut, Meta with shell slices); landscape phones (child ring); and a paired mouse inside an XR pinboard (node chain inside that board).

**TV with and without a pointer remote.** Without a pointer remote, that is with a D-pad remote or a controller, the TV shell opens every app as a borderless fullscreen app, and the home pie and context pies open in the center of the screen (design rule 11.1, Artbook p. 176). A pie can state its own exception: the video pie keeps its letterbox arc below the picture, and a notification's pie keeps its fan on the pill. The plate on p. 181 shows a game library filling the screen, and holding Menu on the focused tile opens its pie in the center, with the hub naming the game, rather than at the tile. Because every app is fullscreen, the Timepiece stays behind it and comes in only with the home pie. With a pointer remote, the TV shell behaves more like a traditional desktop (design rule 11.2): apps open in windows that move and tile, pies open at the pointer as node chains, and holding OK while moving drags. The plate on p. 180 shows a game tile's pie opening at the tile as a hollow ring. A TV mouse or touchpad is assumed to count as a pointer remote here. When the pointer remote goes idle or disconnects, windows stay as they are until a D-pad remote or controller is used; then the shell switches to the no-pointer layout, with every app borderless fullscreen and pies centered (design rule 11.3). Moving the pointer again restores the windows (interpretation).

### Development cycle

- **Scope.** Intents from keyboard, mouse, touchpad, touch, pen and controllers; the matrix as data that picks the mode and bindings; hot-plugging and hand-off between devices; holding all input while a pie is open; dwell and switch access.
- **Depends on.** The pie engine.
- **Builds on.** libinput through KWin, KWin's gesture handlers for scripts, SDL3 for gamepads and gyro, layer-shell's exclusive keyboard focus; KWin's game controller plugin as a reference.
- **First prototype.** The desktop rows of the matrix (mouse, touchpad, keyboard, pen, controller) on one pie, switching mode the moment the active input changes.
- **Done when.** Every matrix row in scope summons, aims, selects, goes back and goes home with no other device, and a change to the matrix is an edit to data, not code.
- **To check first.** Keeping games and players that read gamepads directly from seeing buttons while a pie is open; a global three-finger press; reassigning KWin's own touchpad gestures.
- **Open points.** The guesses listed under the matrix.
## Home pie and search

The home pie is where every device starts (design rules 1.2 and 1.5, Artbook p. 12).

### The home slices

The home pie has eight slices, clockwise from the top: Apps, Windows, Context, Table, Power actions, Settings, Music and Favorites (the icon set, Artbook pp. 15 and 16). The Table slice takes the person back to the Table (the desktop or home screen) and replaces the earlier Files slice; Files moves inside Apps. Power actions, at 6 o'clock, holds lock, log out, the sleep modes, restart and shut down, and appears only on the home pie. Favorites is a ring of apps the person has favorited. The earlier Web and Messages slices are gone. Music controls whatever media is playing, like Plasma's media controller, through MPRIS; the Music pie it opens is a project after release 1 (decided 29 November), with its own cycle like the video pie's, and until then the slice keeps its place, dimmed (interpretation).

**On a phone, six slices.** Every pie on a phone has at most six slices, and a list of seven or more becomes the A to Z reel (decided 29 November). The phone's home pie is Apps, Windows, Context, Table, Settings and Music; Favorites becomes the first child of Apps, and Power actions moves inside Settings. Six-slice pies use the turned hexagon, with slots at 1, 3, 5, 7, 9 and 11 o'clock and Context at 3 o'clock, as on the eight-slice home pie (decided 29 November). Keeping the clockwise order, that puts Apps at 11, Windows at 1, Table at 5, Settings at 7 and Music at 9 (interpretation). The six-slice phone versions of the other pies, and their slice angles, are still to be drawn in the artbook. The Context slice sits at 3 o'clock, to the right, so it builds on the right-click habit people already have.

### Search: the search overlay on KRunner

Typing a letter or number into any open pie swaps that pie for the **search overlay** in the same place (design rules 2.44 to 2.49, Artbook p. 35, plates on pp. 58 to 62). The search field sits where the hub was, and the typed character starts the query. Combinations with Ctrl, Alt or Meta still select slices, so plain typing searches and modifiers stay quick-selects in every pie, context pies included (design rule 2.35).

- **Results grouped by source** (rule 2.45): open windows, apps, files, settings, slices of the shell's own pies, calculator and units, and the web last. An open window ranks above the app that owns it, so Enter switches to it.
- **Best match on top** in the accent color, with Up and Down, Tab, and Right and Left to move and to reach a result's actions (rule 2.46).
- **Answers in the field** (rule 2.47): arithmetic and unit conversions answer inline, and Enter copies the answer and closes.
- **From a context pie, the target comes first** (rule 2.48): the target's own actions list first, the target shows as a chip in the field, and Backspace past the first letter removes it.
- **Back to the pie** (rule 2.49): Backspace on an empty field, Esc or the field's hub button restores the same pie, and a second Esc closes.

**The overlay is a front end on KRunner** (rule 2.45). The KRunner window has no skin system, since its look is one QML file in plasma-workspace ([RunCommand.qml](https://github.com/KDE/plasma-workspace/blob/master/krunner/qml/RunCommand.qml)). Its search engine, though, is the KRunner framework, which hands results to any QML interface through `KRunner::ResultsModel` ([ResultsModel](https://api.kde.org/frameworks/krunner/html/classKRunner_1_1ResultsModel.html)). The overlay draws the results its own way and gets every KRunner runner with them: apps, files through Baloo, the calculator, unit conversion, and third-party D-Bus runners ([runners](https://github.com/KDE/plasma-workspace/tree/master/runners)). Other platforms will need their own search provider behind the platform interface, which waits until after the first, Linux-only release.

### Development cycle

- **Scope.** The eight home slices with the Power actions and Favorites rings (the Music slice stays dimmed until the Music pie, a project after release 1, arrives; interpretation), the search overlay with all five of its behaviors, and Ctrl, Alt and Meta quick-selects.
- **Depends on.** The pie engine and the input layer; the reel control for long lists (Controls); Themes and customization for editing Favorites.
- **Builds on.** The KRunner framework and its runners, the Baloo file index, and KDE's session and power services for the Power actions ring (to map).
- **First prototype.** Typing in the home pie swaps it for the search overlay with grouped KRunner results, and Enter launches the best match.
- **Done when.** Every home slice works from every input row in scope, and search returns the same results as KRunner.
- **To check first.** That KRunner's results model gives the grouping by source and the ranking the overlay needs (an open window above its app), and how a context pie's target is passed in as a filter.
- **Open points.** Whether Alt+Space keeps opening plain KRunner; tap versus hold versus double-tap on Meta.
## Controls inside the pie

Values are changed inside the pie itself, by seven generic controls that the shell uses and apps can summon.

### The seven controls

**Controls inside the pie:** values are changed inside the pie, in the same spot, and every control turns with the same inputs: scroll wheel, pointer, one finger, a two-finger twist, stick, crown, keys or gaze (design rule 2.7, Artbook p. 32, overview p. 38). Seven controls follow from that, drawn on eight plates (Artbook pp. 39 to 46, rules 2.9 to 2.16):

- **The dial:** one endless dial with no radial progress bar. The hub shows the value above a short amber bar, and a pointer drags that bar. The scroll wheel, a finger circling the rim or a two-finger twist turn the whole dial, shown as animation and haptic ticks. On a controller, rotating the left stick turns it, D-pad left and right step one tick. The bumpers do not jump the dial (rule 2.10). Volume and seeking are the same control and behave exactly the same way; only the binding changes, with its own units, step sizes and labels, such as chapter marks on the bar and a preview frame when the value is a playback position. The two plates show contexts the one dial is used in, not two controls (rules 2.9 and 2.10, plates on pp. 39 and 40, the second titled "The same dial, seeking a film").
- **Detent dial:** for stepped values such as a timer, a brush size or a zoom level. It clicks at each step.
- **Flip slices:** quick settings where each slice is a switch, and the pie stays open while settings change.
- **Color wheel:** hue around the ring, softer tints toward the hub, the chosen color in the hub.
- **Pull past the rim:** destructive actions are dragged past the rim to a notch. Releasing early cancels, so no confirmation dialog is needed. Where the device has haptics, the vibration quickens nearer the notch, a single strong click marks the lock, and it resumes if the slice is dragged back out (motion studies).
- **Reel:** long lists, such as contacts or recent files, spin along the rim, with letters on the inner ring to jump ahead.
- **Hub pad:** two linked values, such as brightness and warmth, share the hub as a pad, with presets as slices around it.

While a control is active it owns the hub, and every control has a small Back button orbiting just outside its rim that returns to the previous pie (design rule 2.7).

**What's different from the lineage:** In Gnome-Pie, Fly-Pie and Kando, choosing an item runs an action and closes the menu. Tick-Tock keeps the pie open as a control surface, which replaces the volume OSDs, sliders and confirmation dialogs a shell would otherwise need. The clock-faced pie suits rotary input, so a watch crown or bezel and a mouse wheel do the same job. For the engine, a control is a slice type with its own value and input mapping, not a separate popup.

### Generic controls that apps can summon

The controls above are not one-off widgets for volume or brightness. At their core each is a generic control type that can be bound to any number of values, and the examples in the artbook are only the shell's own uses of them. Applications that support it can summon the same controls, inside a pie, for their own values (design rule 2.8, Artbook p. 32, overview p. 38).

**The control model.** The engine separates a control's type from what it is bound to:

- **Control type:** dial, detent dial, flip slice, color wheel, pull past the rim, reel or hub pad. The type owns the look, the input mapping (wheel, pointer, finger, twist, stick, D-pad, crown, keys, gaze) and the haptic ticks.
- **Binding:** a value source with read, write and change notification, plus a description: range and step, detent positions, units and labels, a pair of values for the hub pad, a list provider for the reel, or the action a pull past the rim confirms.
- **Placement:** where the control opens, as a slice of an existing pie or as the content of a pie summoned for it.

Because input mapping lives in the type, a binding written once works with every input and every form factor: a timer bound to the detent dial turns with a mouse wheel on the desktop and with the crown on the watch.

**Built-in bindings.** Many values need no app changes at all. On Linux the shell binds controls to existing system interfaces: PipeWire for output volume, MPRIS for any media player's volume, position and seeking (the MPRIS player interface already exposes `Volume`, `Position`, `Seek` and `SetPosition`, [spec](https://specifications.freedesktop.org/mpris/latest/Player_Interface.html)), and PowerDevil's `org.kde.ScreenBrightness` D-Bus interface for screen brightness ([interface](https://github.com/KDE/powerdevil/blob/master/daemon/dbus/org.kde.ScreenBrightness.xml)). That is how the dial seeks in any MPRIS player from day one.

**The app-facing API.** Apps can summon a control with their own binding, and the shell sends the value back as it changes. The pattern builds on Kando's IPC, where a client asks for a menu with `show-custom-menu` and receives the result as `menu-interaction` events after `start-observing` ([ipc-server.ts](https://github.com/kando-menu/kando/blob/main/src/common/ipc/ipc-server.ts)). Tick-Tock extends it in three ways:

- **Controls, not only menus.** A request names a control type and a binding, and value changes stream back as events until the control closes, rather than a single selection.
- **Native transports per host.** On KDE it is a D-Bus service on the session bus, the usual way desktop apps talk to the shell. For sandboxed Flatpak apps the same calls go through an xdg-desktop-portal backend, as global shortcuts already do ([GlobalShortcuts portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.GlobalShortcuts.html)), so the shell knows which app is asking. On Android it is a bound service, and on Windows a named pipe. The message schema is part of the portable Tick-Tock spec, so an app integration is written once against one schema.
- **The shell stays in charge.** Apps describe a control; they never draw inside the shell. The shell renders it with the current theme, places it by the pie rules (edge fan, zoom, mode), and can refuse or rate-limit requests. Kando's WebSocket server listens on 127.0.0.1 and accepts any local client ([ipc-server.ts](https://github.com/kando-menu/kando/blob/main/src/common/ipc/ipc-server.ts)), which is acceptable for a launcher but not for a shell that can change system values, so Tick-Tock's API identifies the calling app and asks the person the first time an app summons a control.

The service and method names are not fixed yet. The schema, the permission prompt and the list of built-in bindings still need to be defined during planning.

### Development cycle

- **Scope.** The seven control types, the binding model, the built-in bindings (output volume, media position and volume, screen brightness), and the app-facing API. A proposed split: the shell's own bindings first, and the app-facing API in its own later cycle once its schema and permission prompt are defined.
- **Depends on.** The pie engine and the input layer.
- **Builds on.** PipeWire, MPRIS and PowerDevil's `org.kde.ScreenBrightness` interface; D-Bus and an xdg-desktop-portal backend for app requests.
- **First prototype.** The dial bound to output volume, turned with a wheel, a finger, a two-finger twist and a controller stick.
- **Done when.** One binding works unchanged with every input row in scope, and each control matches its artbook plate.
- **To check first.** The haptic tick on haptic touchpads and controllers.
- **Open points.** The service and method names, the schema, the permission prompt and the list of built-in bindings.
## Context pies

Right-click and context menus become context pies wherever the shell can read the menu. The design is part of chapter 2 of the artbook, The pie: its rules are on pp. 33 and 34 (summoning 2.17 to 2.19, translation 2.20 to 2.24, sections and states 2.25 to 2.29, stability 2.30 and 2.31, over thumbnails 2.32, keys and labels 2.33 to 2.35, other menus 2.36 to 2.40, with the widget pie at 2.39, the list 2.41 to 2.43, search 2.44 to 2.49), with eleven plates on pp. 47 to 57. The artbook's chapter 3, the context pie atlas (pp. 63 to 80), gives every planned context pie a page of its own with a diagram and a slice map: file, folder, text selection, link, image, app icon, game tile, window, Table, widget, notification, Tray, history, video and XR cluster, then the menus apps bring (folder background, tray app, menu bar). The atlas is the build list for this component.

**Summoning.** Right-click opens a context pie at the pointer instead of a list, and it is the same pie that the home pie's context slice opens for that thing. A quick click opens the pie and leaves it open; press, drag and release selects in one stroke, as in a marking menu. Every input has a way in: the Menu key or Shift+F10 (at the focused item or text caret), press and hold on touch, a two-finger tap on a touchpad, the pen's barrel button, holding the Menu button on a controller for 2 s and a long press of OK on a TV remote. The hub names the target, and selecting it still opens home.

**Translation into one menu model.** Every source is translated into one internal model: a stable id, label (mnemonic stripped), icon, kind (action, submenu or section), toggle and its state, enabled, visible, shortcut, role (default, destructive or standard verb) and priority. The pie and the list are two views of it.

- **Over a thumbnail, a hollow ring.** A context pie summoned over content that should stay visible enough to identify, such as a game tile, photo, video, album cover, file or folder icon, or a text selection, opens as a hollow ring around it (design rule 2.32). The ring is no bigger than a regular pie: the slices sit on a thin rim about a quarter of the radius deep, and the rest of the center is open as a viewport onto the content. In the default theme the aim hand is a thin line from the center that follows the pointer, ending in a small nub on the rim. The other tiles dim, and the dot in the middle still leads home. The plate is on Artbook p. 57, and the PC handheld and TV pointer-remote game tile plates use it too (pp. 156 and 180); without a pointer, a TV pie opens in the center instead (p. 181). The hollow ring is one of the placements the artbook's media study compared (Artbook pp. 205 to 210), and the rule follows the same aim as the video pie: hide as little of the content underneath as possible.
- **At most eight slices, six on a phone.** A menu of more than eight items becomes an A to Z reel (rule 2.15) instead of a pie, so every item stays one spin away (rules 2.21 and 2.22). On a phone the limit is six, so a list of seven or more becomes the reel (decided 29 November).
- **What stays up top** follows the app's own signals: the default action, anchored verbs, items marked important (`QAction::HighPriority`, Kirigami `KeepVisible`, service menus with `X-KDE-Priority=TopLevel`), then the app's order.
- **Submenus follow the pie modes**: a node chain with a pointer, a child ring with a stick, D-pad, crown, gaze or small screen. Late-filled content loads while the slice is aimed, and below the third level the rest opens as a list.
- **Long dynamic lists** such as Open with… and recent documents become a reel (rule 2.15).
- **Sections and states.** Separators become heavy ticks on the rim, and named sections get a short amber arc and a label. Check items are flip slices (rule 2.12). A radio group is one slice that opens a ring, and ordered numeric choices such as zoom levels use the detent dial (rule 2.11). Disabled items stay dimmed in their slot. Destructive items, including Quit in tray menus, sit at the bottom slot, or at the far end of a fan, and are pulled past the rim (rules 2.14 and 2.29).
- **Slices keep their places.** Positions come from every item a menu can show for that kind of target, remembered per app by stable ids, never reordered by frequency. The ring closes up only between kinds of target: an item no target of that kind can ever offer is left out, and the remaining slices keep their clockwise order and spread evenly, with no empty slot (rule 2.30, plate on Artbook p. 52). An item that other targets of the same kind offer but this one cannot, and an item that cannot run right now, stay dimmed in place (rules 2.28 and 2.30, so that a direction always means the same action on every file of one kind and strokes stay learnable as marks). **Anchored verbs** keep one direction in every app: the default action at the top, Copy on the left, Paste on the right, destructive at the bottom; when the ring closes, each takes the slice nearest its direction (rule 2.31).
- **Keys and labels.** Icons come first (rule 1.13), from the source icon or the shell's verb map. The aimed slice's shortcut shows in the hub so it can be learned, and a matching shortcut pressed while the pie is open triggers the slice (rule 1.11). Typing runs a system index search; opened from the keyboard, each slice shows its Ctrl, Alt or Meta quick-select outside the rim, arrows step, Enter selects, → opens a submenu and Esc goes back (rule 2.35).
- **Other menus.** Apps that export their menu bar get it as a pie, opened by tapping Alt alone. Tray apps' own menus become their pies. Widgets and the Table use their Plasma contextual actions directly, so the widget pie and the Table pie (rule 5.5) are context pies too. The widget pie (rule 2.39) opens with a right-click on a widget, on the Table or in the overlay, with eight slices clockwise from the top: Configure…, Resize, Lock in place, Other screen, Remove, Add widget, Widget actions and Overlay only; a widget small enough for the open center gets a hollow ring around it. KWin's title bar menu, and the window menu apps with client-side decorations ask for, open the window pie (rules 2.40 and 5.18), the same everywhere: Maximize, Keep on top, Tile right, Move to…, Close, Minimize, Tile left and New window, clockwise from the top. Move to… opens All desktops, Other screen, Next desktop, New desktop, Ungroup, Group with…, Previous desktop and Choose desktop….
- **The classic list stays.** Menus the shell cannot read stay the app's own, untouched. Readable menus can also show as a themed list, by holding Shift with a right-click, per app, or system-wide for screen-reader users. The list uses the pie's theme, takes all input while open, and holds items a pie can't, such as embedded sliders and text fields.

**What's different from the lineage.** Fly-Pie and Kando show menus their users build, and apps can ask them for a custom menu over D-Bus or IPC, but an app's existing right-click menu stays a list. Tick-Tock reads the menus apps already publish, so every app gets pies without changing.

**How each toolkit exposes its menus.** Whether a menu can become a pie depends on whether the shell can read it:

| Source | How the shell reads it | Becomes a pie? |
|---|---|---|
| Qt Widgets (QMenu, QAction) | Inside the app's process only, through a Tick-Tock Qt platform theme plugin, the way plasma-integration already loads into every Qt app on Plasma ([kdeplatformtheme.cpp](https://github.com/KDE/plasma-integration/blob/master/qt6/src/platformtheme/kdeplatformtheme.cpp)). Qt Widgets draws its own popup menus without asking the platform theme, so the plugin would have to catch them as they open | Yes, once the bridge is built (to prototype) |
| Qt Quick Controls and Kirigami | `popupType: Popup.Native` (Qt 6.8 and later) asks for a native menu. Qt names Windows and macOS as the native-menu platforms ([Qt blog](https://www.qt.io/blog/popups-and-menus-in-qt-quick-6.8)), so on Linux the same plugin would have to supply it; Kirigami adds display hints | Yes, through the same bridge (to prototype) |
| KXMLGUI | Menus declared in `.rc` XML with stable action names in a KActionCollection, the best source of slot ids; popups arrive as QMenus | Yes, through the Qt bridge |
| KFileItemActions and service menus | The shell is a KF6 program and calls KFileItemActions directly; service menus are `.desktop` files with MIME types, submenus and priority | Yes, natively |
| Plasma widgets and containments | `Plasmoid.contextualActions` and containment actions, native to a shell package | Yes, natively |
| DBusMenu | Tray apps (StatusNotifierItem) and global menus export a full tree over D-Bus, with labels, icons, toggles, shortcuts and dispositions; used by Qt, Electron and libappindicator tray icons | Yes, over D-Bus |
| Plasma global menu | `org_kde_kwin_appmenu` on Wayland points to each window's DBusMenu ([appmenu.xml](https://github.com/KDE/plasma-wayland-protocols/blob/master/src/protocols/appmenu.xml)); GTK apps export GMenuModel | Menu bars only |
| KWin's window menu | A QMenu inside KWin, also opened for apps with client-side decorations ([useractions.cpp](https://github.com/KDE/kwin/blob/master/src/useractions.cpp)); its actions are reachable through KWin scripting | Likely needs a small KWin hook (to check) |
| XDG portals | There is no context menu portal; Flatpak apps still reach the tray over the session bus | Tray menus only |
| GTK 4 | `GtkPopoverMenu` drawn inside the app, and GTK 4 removed `GTK_MODULES` ([gtk-devel-list, 2018](https://lists.gnome.org/archives/gtk-devel-list/2018-February/msg00038.html)) | No: stays the app's list |
| Electron and Chromium | `Menu.popup()` is drawn by the app; the Tray uses StatusNotifierItem and DBusMenu | Tray menus only |

On Wayland the compositor sees a popup only as a surface, never its items, which is why the readable sources matter.

**One conflict with the lineage advice.** The architecture recommends avoiding KWin C++ plugins, but opening the pie in place of KWin's own title bar menu likely needs a small KWin hook or a shell-supplied window decoration. That is the one known exception, and it should be kept as small as possible.

### Development cycle

- **Scope.** Translating every readable menu into one model; the rules for slice count, anchored verbs, sections and states; the classic list; the window pie and the menu-bar pie.
- **Depends on.** The pie engine, the input layer and the controls (flip slices, the reel, the detent dial, pull past the rim).
- **Builds on.** DBusMenu, KFileItemActions and service menus, Plasma's contextual actions, and the appmenu protocol.
- **First prototype.** Tray menus over DBusMenu and file actions from KFileItemActions as context pies, the two sources the shell reads natively.
- **Done when.** Every source marked Yes in the table opens as a pie, and slices keep their places across uses of the same app.
- **To check first.** The Qt platform theme bridge for Qt Widgets and Qt Quick menus, and the KWin title bar hook.
- **Open points.** where KWin's window-menu items that the window pie leaves out go (Fullscreen, No border, Shortcut, Window rules), for example the themed list.
## The Timepiece: clock, status and tray

The Timepiece is the shell's one status area: the clock that opens the home pie, the core with recall and the overview button, and the bands of status and tray icons. The artbook gives it chapter 4.

### The pie button: the clock

The pie button is the **system clock**. A clock face opens the home pie the way a Start button would, and the tray has no separate clock (design rules 4.1 to 4.5, Artbook p. 81). The artbook's Timepiece chapter (chapter 4) has its rules on pp. 81 and 82, an introduction on p. 83 and plates on pp. 84 to 102; the pie button's own plates are pp. 84 to 90.

- **Purpose.** It is a familiar way in for people used to a Start menu, not the main one, and it doesn't bring back a Start menu (rule 1.1). With a desktop or other pointer input, Meta opens the home pie at the pointer, never at the clock (rule 1.2).
- **Pressing it** opens the home pie, which works exactly like the summoned home pie: a click opens it and it stays open, and a press, drag and release picks a slice in one stroke (rule 4.2). It is a fan that radiates from the clock and rests on the inner edge of the Timepiece, the edge facing into the screen: a half circle on an edge and a quarter fan in a corner (plate, Artbook p. 90). The fan covers its own hub, so the aimed item's name and metadata sit on a small plate just past the fan's apex, outside the rim on its center line, in every placement. The amber minute hand is the pie's aim hand: on press and drag it swings to point at the slice being chosen. Near a screen edge the pie opens as an edge fan (rule 1.6).
- **Faces.** Several faces with different levels of detail, chosen in Settings: minimal (two hands), classic (hour ticks), detailed (minute ticks, numerals, second hand, date), digital (digits with an amber minute arc that folds into the aim pointer on press), and wide digital (time, day and date in a capsule). Every face keeps the amber aim hand or pointer.
- **Where it sits.** On desktop the clock is inline in the Timepiece, the status area described below, and bulges past it on both sides. When content needs its space, it gets out of the way with the rest of the Timepiece (below).
- **Other form factors.** Phone: above the gesture bar, movable to the thumb's corner. Tablet: on the side edge, in reach of the thumb. On both, it becomes a faded bead while an app is open, and a first tap wakes it. TV: shown only while a pointer remote moves; with a D-pad remote the Home key does the job. XR: a button low in the view, opened with gaze plus a button. Watch: the face itself is the button (tap the dial's center, pull from it to choose in one stroke, or press the crown; the pie grows out from the center of the dial), which is where Tick-Tock started (rule 12.1).

The clock fits the name: on every form factor it carries the watch-face idea, and its ticks match the clock ticks on the pie itself (Artbook p. 37).

**Open points** (tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)): the default face (classic is drawn); whether the wide digital face is offered on phones; the default placement (bottom center is drawn); the quarter fan from a clock in a corner; and the exact sizes.

### Status indicators and the system tray

The tray is extremely minimal by default (design rule 7.1, Artbook p. 146). The status area is named **the Timepiece**. It is one stack, approved with the pie button (design rules 4.6 to 4.11 under Layout and place, Artbook p. 81, with plates in the Timepiece chapter, pp. 83 to 102). Settled:

- **Shape.** The clock bulges past a **core**, which sits on a longer **band**. There are no gaps at the clock: the core runs as one unbroken pill behind the face.
- **The core** holds notification recall (the chat icon: clicking it shows recent, undismissed notifications) and the window overview button.
- **The bands** hold status indicators and system tray icons. They grow and shrink with what is present, disappear when there is nothing to show, and are configurable.
- **Placement.** The Timepiece can sit in any corner, centered on an edge, or along a side. When it is centered, the icons split evenly across both sides of the clock, at most one apart unless configured otherwise.
- **Theme.** The whole bar follows the active theme. In the default look that means smoked glass, hairline rims, clock-style ticks along the band, and amber only for live values and aim.

**Pies on the tray** (design rules 4.12 to 4.16, Artbook p. 81; plates for the status pie p. 91, tray apps p. 92 and the Tray pie p. 93). Every part of the Timepiece is pie-native.

- **Status glyphs** appear only when something is off (muted, offline, low battery), in use (microphone, VPN), or a tray app needs attention (its icon with an amber dot). People choose which icons always show.
- **Status pie** (rule 4.13). Clicking or right-clicking the band opens a fan of eight statuses with their live values. It radiates from the status band and rests on the inner edge of the Timepiece like the clock's fan, with the clock and core covering its base. Left to right: Wi-Fi, Bluetooth, Brightness, Volume, Do not disturb, Night light, Battery and Tray apps. Volume and Do not disturb hold the two top slots. Volume and Brightness open the dial in place, Do not disturb and Night light are flip slices, and Battery opens power profiles, never power actions.
- **Tray apps** are StatusNotifierItem apps. A click activates the app. A right-click or press and hold opens the app's own menu, read over DBusMenu (the item's `Menu` property, [StatusNotifierItem spec](https://specifications.freedesktop.org/status-notifier-item/0.1/status-notifier-item.html)), as a pie whose hub names the app and its status. Like the status and Tray pies, it is a fan that radiates from the tray icon and rests on the inner edge of the Timepiece: a half fan on an edge, a quarter fan in a corner, with Quit at the far end (rules 2.37 and 4.14, plates on Artbook pp. 56 and 92). This means replacing Plasma's System Tray widget ([systemtray](https://github.com/KDE/plasma-workspace/tree/master/applets/systemtray)) rather than reusing it.
- **Recall** brings back undismissed notifications as beads and pills without the timer, newest nearest the button, with Clear all and Do not disturb. The list opens away from the Timepiece's edge, and a right-click or press and hold on the button opens the history pie.
- **Configuration** (rule 4.15). The Timepiece can be dragged to any spot, or set from the Tray pie, opened by right-clicking the clock or the tray band. It radiates from whichever was clicked and rests on the inner edge, like the clock's fan. Its seven slices, left to right: Move, Size, Clock face, Always show (flip slices), Order, Notifications and Configure…. Notifications holds the hide delay, Do not disturb hours and per-app rules for the bead and pill. Configure… opens a settings window that lists every tray app and sets, app by app, whether it shows always, only when it needs attention or never, and when: per screen, on a schedule or in full screen. The in-full-screen option is a pinned exception to rule 4.20: that one tray app peeks over fullscreen apps while the rest of the Timepiece stays behind (rules 4.15 and 4.20).
- **Legacy XEmbed tray icons are not supported**, in line with favoring new technology. Plasma bridges them with `xembed-sni-proxy` ([source](https://github.com/KDE/plasma-workspace/tree/master/xembed-sni-proxy)), which Tick-Tock leaves out.

**Out of the way** (design rules 4.17 to 4.21, Artbook p. 82; plates for dodge p. 94, bead p. 95, sliver p. 96 and behind p. 97). When content needs the Timepiece's space, it mixes four behaviors:

- **Sliver:** when a single window is fully maximized (not fullscreen) and plays media, the Timepiece folds into a thin line on its edge, with amber marking the clock and anything that needs attention. A push into the edge or a swipe in from it brings it back.
- **Dodge first:** it moves to the nearest of the ten placements where it covers no window, and returns when the space clears. It turns a corner onto a side edge only when that placement is open (rule 4.17, plate on Artbook p. 94).
- **Clock bead when there is no room:** only when every placement would cover a window, the clock shrinks to a bead that stays faint until hovered. Clicking, holding and dragging moves the bead to any edge, where it stays until the Timepiece's usual spot is free again. A click on the bead opens the Timepiece to its default layout right where the bead sits, running along the side edge if the bead is on one (rule 4.18). If nothing else is done with it and still no placement is free, it folds back into the bead after a set delay (6 seconds is the current guess). Whenever the default spot frees up, the Timepiece goes back there on its own, from a dodge placement, from the opened bead or from the bead.
- **Behind fullscreen apps:** any app in fullscreen or borderless fullscreen mode, video players included, has that mode respected. The Timepiece, clock included, stays completely behind it until the app closes or switches to windowed mode. This replaces the pie button's earlier fullscreen sliver.

On input without a pointer, such as a keyboard, controller or remote, a hidden Timepiece comes back each time the home pie opens (rule 4.21). Meta always opens the home pie, even over fullscreen and borderless fullscreen apps and games. With a pointer the Timepiece stays behind them; without one it shows only while the home pie is open, then goes back behind the app (rules 4.20 and 4.21). On KDE, KWin reports each window's maximized and fullscreen state to the shell through the window-management protocol ([plasma-window-management.xml](https://github.com/KDE/plasma-wayland-protocols/blob/master/src/protocols/plasma-window-management.xml)), which is the likely basis for these rules (to prototype).

**Placement details.** Centered on the top or bottom edge, the clock is in the middle. Aligned to a corner, or along a side, the clock sits at the corner end and the order mirrors; on a side edge the Timepiece runs vertically.

**The tray on each form factor.** The tray appears on other form factors where it makes sense: phone, tablet, TV and XR carry the Timepiece (design rule 4.10), and on the watch status and tray apps sit in the battery window above the center of the face (design rule 4.11, Artbook p. 81). The plates are on pp. 98 (tablet), 99 (phone), 100 (TV), 101 (XR) and 102 (watch), and the bird's-eye view shows every part together on each device (pp. 5 to 10). The per-device layouts below were approved with the tray plates; only the platform facts marked as checks are still open.

- **Desktop:** the full Timepiece, bottom center by default and movable to any corner, edge or side. This is the reference layout.
- **Tablet:** the same Timepiece sized for a finger, running vertically on the right edge and bottom-aligned within reach of the thumb. Tapping the band opens the status pie as an edge fan from the side, with toggles as flip slices.
- **Phone:** a compact centered Timepiece above the gesture bar, carrying recall, the window overview, the status pie and tray apps. Its own indicators replace the system time and status bar, so there is no second clock or status row at the top.
- **Phones and tablets with an app open:** the Timepiece becomes a faded bead. A first tap on the bead wakes it and expands it to its full layout. There are no clock-only variants of the Timepiece on any form factor.
- **Platform check.** An Android launcher cannot remove the system status bar from other apps' screens, so replacing it everywhere needs Tick-Tock to run as the system shell, as Plasma Mobile does, or a custom Android build. As a plain launcher, the Timepiece can replace the status bar only on its own screens (unverified on current Android).
- **TV and HTPC:** nothing on screen during playback. The Timepiece comes in at the bottom center with the home pie and leaves with it, sized for viewing from the sofa, and Down on the D-pad moving into it is still to be confirmed. Warnings such as a low controller battery arrive as notifications.
- **XR, Steam Frame:** the Timepiece floats low in the view, below the work, where the pie button sits. Gaze plus a button opens the status pie, where Passthrough takes Night light's slot so the pie keeps eight slices; Recenter moves to the room's context pie (rule 4.13).
- **Watch:** no separate Timepiece, because the face is the clock. Status indicators and tray apps sit in the battery window just above the center of the face, where a classic watch shows its battery or date, on digital and analog faces alike; it holds only what is present, and amber marks what needs attention. Tapping it opens quick settings as flip slices with the battery in the hub; a swipe down or the crown may do the same, though Wear OS may keep its own swipe-down (a platform check). Notification recall is a complication centered low on the dial, and the watch has no window overview (rule 4.11, plate on p. 102).

**Open points** (tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)): the platform checks above (replacing Android's status bar outside the launcher, the Wear OS swipe-down, moving into the Timepiece with the TV D-pad); the order of items in the Timepiece (drawn: clock, notifications, window overview, status, tray apps) and which side takes the extra icon when the count is odd; whether a single status glyph opens the status pie aimed at it; whether SteamVR's own dashboard already covers status in streamed XR; and how long the opened bead waits before it folds back (guess: 6 seconds), and whether that delay is a setting.

### Development cycle

- **Scope.** The clock button and its faces, the core and bands, the status pie, tray app pies and the Tray pie, and the four ways of getting out of the way.
- **Depends on.** The pie engine, the controls (the dial and flip slices) and context pies (tray app menus). Recall and the overview button come alive as Notifications and Windows land.
- **Builds on.** libclock's aligned timer, the StatusNotifierWatcher and libdbusmenuqt, layer-shell, and the window-management protocol for maximized and fullscreen state.
- **First prototype.** The clock and one status band on a layer-shell surface, with the status pie opening from the band.
- **Done when.** Dodge, bead, sliver and behind-fullscreen all match their plates on a real multi-window desktop.
- **To check first.** That the window-management protocol reports enough to drive the dodge, sliver and behind-fullscreen rules.
- **Open points.** Listed above, under Status indicators and the system tray.
## Notifications: bead and pill

Notifications are design rules 6.1 to 6.9 (Artbook p. 131). The artbook's Notifications section opens with the lifecycle strip on p. 132, then anatomy (p. 133), the expanded pill (p. 134), kinds (p. 135), recall (p. 136), recall on a side edge (p. 137), the notification pie (p. 138), the history pie (p. 139), phone, TV, XR and watch (pp. 140 to 143), and recall on the watch (p. 144). One shape is used on every form factor, and it borrows the clock again.

- **Shape.** A notification is a round **bead** with the app's icon on the app's color, beside a **pill** with the title, one line of text and the time.
- **The countdown is a clock hand.** An amber arc around the bead runs down for as long as the notification stays. Hovering, aiming or an open pie pauses it.
- **Folding away.** When the arc runs out, the pill folds into the bead, and the bead docks on the recall button in the Timepiece and fades out there. The button's amber count shows how many notifications are still undismissed, and it wears an amber ring while any are waiting.
- **Expanding.** Hovering or aiming at a notification expands the pill downward: the full message, a preview when there is one, and up to three quick replies.
- **Notification pie** (rule 6.5). Every notification has its own pie: right-click it, or press and hold. It opens as a fan on the top edge of that notification's pill, so the pill stays readable and names the sender. One layout serves every app, left to right: Copy, Settings, App actions, Open, Reply, Snooze, Mute app and Dismiss, with Open and Reply on top. Reply and App actions come from the app; when it has none they stay in their places, dimmed, so each direction means the same on every notification, and Snooze opens 10 min, 1 hour, Tonight and Tomorrow.
- **Recall.** The recall button (the chat icon in the core of the Timepiece) brings back recent undismissed notifications as the same beads and pills, newest first and without a timer, with Clear all and Do not disturb beneath them. The list takes its alignment from the clock (design rule 6.6). With the Timepiece centered, the beads line up over the recall button on the clock's side and the pills run away from the clock. With the Timepiece on a side edge, the beads line up along that edge toward the clock, and the list grows away from it. The newest is always nearest the button.
- **History pie.** Right-clicking or pressing and holding the recall button opens the history pie, one slice per app.
- **Kinds share the one shape.** Reminders show the event time in place of "now". A download keeps the usual amber countdown and folds away like any other, while its progress fills the bead's background like glass filling with water (rule 6.8). Incoming calls have no countdown, a full pulsing ring, and Answer and Decline in the pill. Several notifications from one app share one bead with a count.

**What's different.** None of the three predecessors touched notifications; they left them to the desktop. In Tick-Tock the countdown, the dock on the recall button and the history pie make notifications part of the same clock-and-pie language as everything else, and the identical bead on a watch and a desktop keeps them recognizable across devices. On the watch the bead and pill fill the whole face, the amber rim runs down as the bead's arc, turning the crown opens the notification's pie, and when the arc runs out it fades into the recall complication (rules 6.1 and 6.3, plate on p. 143). Tapping that complication opens recall as a bead ring: one bead per waiting notification rises onto the rim, newest first, and the aimed bead's pill fills the center; the crown or a finger along the rim steps between beads, a tap on the center opens one and a swipe up dismisses it, and Clear all and Do not disturb sit in the gap at the bottom (rule 6.9, plate on p. 144).

**Building it on KDE.** Apps on Linux send notifications through the freedesktop.org Notifications D-Bus interface ([spec](https://specifications.freedesktop.org/notification/latest-single/)). Plasma's server for it lives in `libnotificationmanager` in plasma-workspace and advertises actions and KDE's own `inline-reply` capability ([server_p.cpp](https://github.com/KDE/plasma-workspace/blob/master/libnotificationmanager/server_p.cpp)). Inline reply is a KDE extension, proposed for the shared spec but not part of it ([xdg-specs MR 24](https://gitlab.freedesktop.org/xdg/xdg-specs/-/merge_requests/24)). The shell package reuses that library and draws its own popups and history, so apps keep sending notifications unchanged. Quick replies map to inline reply and to notification actions. Progress comes from the same library, which also serves the `org.kde.JobViewServer` interface that KDE apps use to report file transfers ([D-Bus interfaces](https://github.com/KDE/plasma-workspace/tree/master/libnotificationmanager/dbus)).

**Open points** (tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)): whether the countdown is always amber or the app's color; the default hide delay, which people can change (with an override per app), per kind or form factor; which kinds have no countdown beyond calls; where recall lives on TV and XR, which have no persistent status area (on the watch it is a complication low on the dial, rule 4.11); and the history pie's layout.

### Development cycle

- **Scope.** The bead and pill, the countdown, expanding, the notification pie, recall, the history pie, and every kind (reminders, downloads, calls, groups).
- **Depends on.** The pie engine and the Timepiece's recall button.
- **Builds on.** libnotificationmanager, including inline reply and the job view server for progress.
- **First prototype.** Bead and pill for real notifications from libnotificationmanager, with the countdown and the dock on the recall button.
- **Done when.** Apps send notifications unchanged and every kind matches its plate, with the hide delay set from the settings.
- **To check first.** Inline reply and actions mapping onto the quick replies.
## Windows: overview, window pie and tiling

With no taskbar, the shell itself takes over window switching and layout.

### The window overview

On form factors that use application windows and tiling, Tick-Tock has **no taskbar**. Window switching goes through the **window overview**, a custom version of the Exposé effect with window grouping (design rules 5.13 and 5.14, Artbook p. 104). The artbook's Window overview section is on pp. 123 to 130: an introduction on p. 123, then plates for the overview button on the Timepiece (p. 124), spreading a group with the window pie (p. 125), the Alt+Tab deck (p. 126), grouping (p. 127), the ways to open it (p. 128), TV (p. 129) and XR (p. 130).

**What it shows.** Opening the overview spreads every window across the screen, gathered into groups. Choosing a group fans out its windows; choosing a window switches to it. Four group modes are drawn (the set and the default, By app, are still open):

- **By app:** one group per application.
- **Tile sets:** windows tiled together (rule 5.12) stay together as one group. Picking a tile set restores its whole tiled layout at once.
- **Custom:** dragging a window onto another window or group joins them, and a drop zone starts a new group.
- **Ungrouped:** every window on its own, as in classic Exposé.

**How it opens.** Every input gets a way in, matching rule 1.8 (design rule 5.15):

- Alt+Tab on a keyboard.
- A button on the Timepiece (the status area), the leftmost item beside the clock and indicators, lit while the overview is open.
- A dedicated **Windows** slice on the home pie, with a three-windows icon. The home pie has eight slices, one of them Windows (see the Home pie and search chapter).
- Gestures: a four-finger swipe up on a touchpad, which is KWin's own Overview gesture today and would be reassigned to it, or swiping up from the bottom edge and holding on a touch screen, like the Android app switcher.
- The View button on a controller, or a Recents key on a TV remote.

**Alt+Tab flips through every window** (design rules 5.16 and 5.17). As on most platforms today, each press of Tab moves to the next window, most recent first, crossing between groups, and releasing Alt switches to it. While flipping, Q closes the raised window and Space opens its window pie. The overview makes that visible: each group is drawn as a stack of windows, like a deck of cards. The selected window's title bar rises out of its stack and lights up in amber, while staying behind the group's front window, which never moves. Each step looks like riffling through a deck, with one card rising as the previous one drops back.

**The window pie** (design rule 5.18). A pie summoned on a window in the overview is context-aware for that window, Clockwise from the top its slices are Maximize, Keep on top (a flip slice), Tile right, Move to…, Close (pulled past the rim), Minimize, Tile left and New window, and Move to… opens desktops, screens, Ungroup and Group with… (context pie atlas, Artbook p. 72). The tile slices follow the same directions as the screen edges. In XR, a window in the room (off any pinboard) gets a window pie that trades tiling for distance: Bring closer, Push away, Resize, Curve, Pin to wall, Follow me, Side by side and Close. A window on a pinboard keeps the standard window pie, because a pinboard is a flat virtual screen (rule 2.40).

**One way to switch.** The overview is the only way to move between open windows and apps. There is no separate switcher pie: Alt+Tab, the overview button, the Windows slice of the home pie and the switcher gesture all lead to the same overview.

**TV and XR.** On TV, groups line up in a single row that a pointer remote or a D-pad steps through. In XR, groups curve around the wearer and are aimed with the controller ray. In the headset's flat Plasma modes the overview shows the whole room, grouped by pinboard; only Alt+Tab is scoped to the focused pinboard (rules 5.16 and 13.9). On TV the overview opens from the Windows slice of the home pie, the controller View button or the remote's Recents key; in XR it opens from the same slice, the View button, or the overview button in the core of the Timepiece floating low in the view (rule 4.10).

**What's different from the lineage.** Gnome-Pie, Fly-Pie and Kando are launchers: they open apps and can focus windows, but leave window management to the desktop's own taskbar and switcher. Tick-Tock takes the switcher over and makes grouping a first-class idea, so the tiled layouts from rule 5.12 can be brought back as one unit.

**Building it on KDE.** KWin already ships an Overview effect ([overview](https://github.com/KDE/kwin/tree/master/src/plugins/overview)) and a Window View (Present Windows) effect ([windowview](https://github.com/KDE/kwin/tree/master/src/plugins/windowview)), both written in QML, and its Alt+Tab switcher ([TabBox](https://github.com/KDE/kwin/tree/master/src/tabbox)) loads QML layouts as packages, as the stock switchers in kdeplasma-addons do ([windowswitchers](https://github.com/KDE/kdeplasma-addons/tree/master/kwin/windowswitchers)). The plan is to build the overview as a custom QML layout on top of these instead of a new compositor effect, which keeps it inside KWin's supported extension points.

**Open points.** These are tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA):

- Exactly which form factors get the overview. Assumed: desktop, tablet in windowed mode, TV or HTPC with a pointer remote, and XR. Phone and watch keep a full-screen app switcher.
- Whether a quick Alt+Tab tap flips to the previous window without showing the overview, and Shift+Tab flipping backward.
- The card-flip timing. The motion studies use 60 ms to rise and 60 ms to drop, overlapping by about 40 ms, at authored speed; the default speed doubles every shell timing.
- Whether the tray button and the home pie slice share one icon.

### Screen-edge window tiling for pointer form factors

Where the input is a pointer on a screen, such as a mouse, touchpad or pointer remote, window layout relies heavily on screen-edge tiling (design rule 5.12, Artbook p. 104). The edge zones are drawn while the window is dragged, so the target is visible before release. The overview and zone diagram are on Artbook p. 120, with plates for a desktop mouse (p. 121) and a TV pointer remote (p. 122). XR has no view edge and uses window clusters and pinboards instead (XR host chapter). The proposed zone layout, still open in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA), follows KWin's: a left or right edge tiles to that half, a corner tiles to that quarter, and the top edge maximizes. This is new ground for the lineage: Gnome-Pie, Fly-Pie and Kando launch and switch windows but never lay them out.

**On KDE, KWin already does this.** Tick-Tock builds on it instead of reimplementing it. KWin's screen-edge settings ([kwinscreenedgesettings.kcfg](https://github.com/KDE/kwin/blob/master/src/kcms/screenedges/kwinscreenedgesettings.kcfg)) turn on tiling to the left or right edge (`ElectricBorderTiling`) and maximizing at the top edge (`ElectricBorderMaximize`) by default, and set the corner zones for quarter tiling to the outer 25 % of each edge (`ElectricBorderCornerRatio`, default 0.25). KWin also has custom tile layouts, added in Plasma 5.27 ([Marco Martin, 2022](https://planet.kde.org/marco-martin-2022-10-31-kwin-and-tiling); [src/tiles](https://github.com/KDE/kwin/tree/master/src/tiles)), which KWin scripts can reach through `workspace.tilingForScreen()` ([workspace_wrapper.h](https://github.com/KDE/kwin/blob/master/src/scripting/workspace_wrapper.h)). The Tick-Tock shell package ships those settings switched on and leaves KWin's hot-corner actions (`ElectricBorders`, all `None` by default) unused, so a pointer resting at an edge never fires an action by itself.

**One direction vocabulary (proposed).** The window pie's Snap slices would point the same way as the edges: the left slice tiles left, the upper-right slice tiles to the upper-right quarter, and so on. The desktop window pie plate already draws it this way (Artbook p. 150), but it is still an open point in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA). A drag to an edge and a stroke in the window pie are two ways to give the same command, which matches the rule that a direction means the same thing everywhere. Inputs without a free pointer, such as a stick, D-pad, gaze, touch on a phone or the watch, would reach tiling only through those slices.

**How it fits with the edge fan.** The two rules share the screen edge but never fire at once, because they start from different actions. Tiling zones respond only while a window is being dragged. The edge fan (design rule 1.6, Artbook pp. 12, 26 and 37) responds only when a pie is summoned near an edge with no window in hand.

**XR: no view edge.** In a headset there is no edge of the view to tile against, so XR uses window clusters and pinboards instead (XR host chapter). Where Plasma itself runs flat in the headset (modes A1 and B1, described in the XR host chapter), each pinboard is a flat Plasma virtual screen placed in the XR space. That screen has real edges, so KWin's edge tiling applies inside it as on a desktop, and Alt+Tab flips only through the windows on that pinboard's screen (design rules 13.9 and 5.16).

**Other hosts.** Windows has the same gestures built in: Snap, Snap Layouts, and since Windows 11 22H2 a drag to the top of the screen ([Windows 11 overview](https://learn.microsoft.com/windows/whats-new/windows-11-overview#customize-the-desktop-experience)). Android's desktop windowing has its own window management ([desktop windowing](https://developer.android.com/develop/adaptive-apps/guides/support-desktop-windowing)). The platform interface exposes a single "tile window to a direction" call, so the window pie works the same on every host while each host keeps its native drag behavior.

### Development cycle

- **Scope.** The window overview with its group modes, the Alt+Tab deck, the window pie, and screen-edge tiling on pointer form factors.
- **Depends on.** The pie engine, context pies (the window pie) and the Timepiece's overview button.
- **Builds on.** KWin's Overview and Window View effects and TabBox switcher packages, libtaskmanager's proxy models, and KWin's own edge tiling and tile layouts.
- **First prototype.** The Alt+Tab deck as a KWin window switcher package, and the shell package shipping KWin's edge tiling switched on with hot corners unused.
- **Done when.** Every way in opens the same overview, tile sets come back as one unit, and the window pie's Snap slices point the same way as the edges.
- **To check first.** The window pie in place of KWin's own title bar menu (a small KWin hook or a shell-supplied decoration).
- **Open points.** Edge-zone sizes for a TV pointer remote, what happens if a pie is summoned mid-drag, and the overview's open points above.
## The Table and Plasma widgets

The desktop, or home screen, is now called **the Table**. It is design rules 5.3 to 5.7, with desktops, screens and devices in rules 5.8 to 5.11 (Artbook p. 103). The artbook's Table section runs from p. 105 (introduction) through plates for the empty start (p. 106), the clock-dial wallpaper (p. 107), the Table pie (p. 108), the Table card (p. 109), the desktop ring (p. 110), screens (p. 111), summoning the overlay (p. 112), phone, tablet and watch (p. 113), and TV and XR (p. 114). It is empty by default and Plasma-widget friendly (design rule 7.1). Widgets and the widget overlay are covered later in this chapter (rules 5.1 and 5.2, Artbook pp. 117 to 119).

- **Empty by default.** No panel, no icons and no widgets, only the wallpaper and the Timepiece. A right-click or press and hold on the wallpaper opens the Table pie, which is also the context slice of the home pie when Meta is pressed over bare wallpaper.
- **The default wallpaper keeps time.** A quiet gradient with one oversized clock dial. Its faint amber hand follows the hour, and the tint warms by day and cools at night. Any image, slideshow or Plasma wallpaper plugin can replace it.
- **The Table pie** has eight slices, clockwise from the top: Add widget, Widgets (the overlay), Paste, New, Screens, Desktops, Settings and Wallpaper (rule 5.5). Paste keeps its anchored slot on the right. Wallpaper opens a ring of Next, Choose…, Dial and Slideshow. The hub names the screen and the desktop, and selecting it opens home, as on every pie.
- **Files live in a Table card, not on the wallpaper.** ~/Desktop shows as Plasma's own folder view widget. The first time a file is dropped on bare wallpaper, the card is added and the file lands in it. Because the card is a widget, it moves, resizes and rides the overlay like any other.
- **Virtual desktops form a ring.** The Desktops slice opens a ring of desktops plus New, with a strip of previews below. Widgets are shared by every desktop, and the wallpaper can differ per desktop.
- **Each screen keeps its own wallpaper and widgets.** The Screens slice offers Mirror, Extend, Arrange and Only this. The pie opens on the screen under the pointer; the overlay rises on that screen; a second summon closes it, and holding the summon covers all screens (rule 5.2).
- **Phone, tablet and watch.** On the phone the home screen is the Table: widgets in one column and no app grid. The tablet uses the desktop layout with larger targets, and a press and hold opens the pie under the finger. On the watch the face is the Table and its complications are the widgets, apart from the recall complication (rule 5.10).
- **TV and XR.** On TV the widget overlay is a row along the bottom third, moved with the D-pad, and it pauses playback as the pie does (rule 1.7). In XR the Table is the room: widgets pin to walls, and the overlay pulls them into an arc at arm's length, then puts them back.

**Building it on KDE.** Almost all of this is stock plasmashell behavior with different defaults. The Table card is Plasma's folder view, which is the stock desktop's own containment ([defaults](https://github.com/KDE/plasma-desktop/blob/master/desktoppackage/contents/defaults)); per-screen wallpapers and widgets are what plasmashell already saves for each screen's containment; per-desktop wallpaper and the wallpaper plugins are Plasma's own. The clock wallpaper is a Plasma wallpaper plugin written in QML. On Android, where Plasma widgets don't exist, the launcher host shows native app widgets in the same places.

**Checked in the current sources:** KWin and plasma-workspace bind no default Meta+Space shortcut, and KWin registers no four-finger pinch; its pinches are three-finger, for zoom and the magnifier ([zoom.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/zoom/zoom.cpp)). Shortcuts that other apps register still need a check on a real system. **Still to verify:** in-room XR widgets, which need the full OpenXR host (mode A3). Flat Plasma on the Steam Frame (B1) shows the normal desktop.

### Plasma widgets and the widget overlay

Plasma widgets are a key feature of the desktop host, not an extra. The Table starts empty (design rule 7.1), but any existing Plasma widget can be added to it: clocks, weather, system monitors, notes, media controls, or anything from the KDE Store (design rule 5.1, Artbook p. 103). A second layer, the **widget overlay**, brings widgets to the front of the screen over open windows on demand, much like Dashboard as it worked in Mac OS X Leopard (design rule 5.2, Artbook p. 103). Dashboard arrived in Mac OS X 10.4 Tiger and was removed in macOS 10.15 Catalina ([Wikipedia](https://en.wikipedia.org/wiki/Dashboard_(macOS))). The artbook's Table widgets section in chapter 5, The Table, shows the layers on p. 117, adding a widget on p. 118 and the overlay on p. 119.

#### Widgets on the Table

This is where the plasmashell shell package pays off. Plasma widgets (plasmoids) are QML packages loaded by plasmashell into a containment, and a shell package decides which containments exist and how they look. Tick-Tock's package keeps the standard desktop containment, so every existing widget installs, loads, saves its settings and updates exactly as it does on stock Plasma, with no compatibility layer. Only the defaults differ: the `layout.js` creates no panels and no widgets.

The pie replaces Plasma's edit mode as the way in. A context pie summoned on the empty Table offers "Add widget", which opens the widget panel (Artbook p. 118; Plasma's own browser, or a pie-native reel of installed widgets, rule 2.15). The widget pie (rule 2.39) offers Configure…, Resize, Lock in place, Other screen, Remove, Add widget, Widget actions and Overlay only, so a widget is managed the same way as any other object in the shell.

#### The widget overlay

The overlay is a full-screen layer above all windows that lifts widgets to the front. Summoning it again, Esc or a click on empty space returns to the windows (design rule 5.2), and holding the summon opens it on every screen at once (design rules 5.7 and 5.9). It is summoned three ways: the Widgets slice in the Table pie (every input), Meta+Space, and a four-finger pinch out on touchpads and touch screens. On a controller it is a hold of View, on a TV remote a long press of Home (rule 5.7), and on the watch a swipe up from the face. Where the summon is already a hold, holding 2 seconds longer spreads the overlay to every screen (rule 5.7). While it is open the windows behind dim and blur, the widgets are fully interactive, and nothing underneath moves or minimizes (Artbook p. 119).

**How it fits the shell package.** The overlay is a second containment, owned by Tick-Tock's shell package and shown on a layer-shell surface (LayerShellQt's overlay layer, [window.h](https://github.com/KDE/layer-shell-qt/blob/master/src/interfaces/window.h)) instead of the desktop layer. KWin's blur effect ([blur](https://github.com/KDE/kwin/tree/master/src/plugins/blur)) provides the backdrop. Because it is a normal containment, it hosts the same Plasma widgets as the Table, and its layout is saved per screen like any other.

**Why it is needed.** On Tick-Tock's empty desktop, widgets are covered by windows most of the time. Plasma today offers the Peek at Desktop widget ([showdesktop](https://github.com/KDE/plasma-desktop/tree/master/applets/showdesktop)), which moves every window aside to reveal the desktop and its widgets. The overlay keeps the windows where they are and brings the widgets forward, so a glance at a calendar or a system monitor doesn't disturb the window layout, including tiled windows (rule 5.12).

**What's different from Leopard.** Dashboard was a separate layer of widgets built with HTML, CSS and JavaScript, kept apart from the desktop; Leopard added Web Clips, widgets cut from any web page ([Wikipedia](https://en.wikipedia.org/wiki/Dashboard_(macOS))). In Tick-Tock the overlay and the Table host the same widgets, and a widget can be moved between them from its context pie. Pie rules carry over: a pie summoned inside the overlay is context-aware for the widget under it, and the edge fan and zoom work as everywhere else.

#### Widgets on other hosts

Plasma widgets exist only on KDE, so widgets stay a host feature, not part of the portable core. On Android the launcher host can show native app widgets (through Android's [`AppWidgetHost`](https://developer.android.com/reference/android/appwidget/AppWidgetHost)) on its home screen and in the same overlay. On Windows the overlay idea maps to pie-native cards. The overlay itself (summon, dim, dismiss, context pies) is defined once in the spec so it behaves the same everywhere.

The desktop approval closed the earlier open points. The overlay has its own layer, and a widget moves between the Table and the overlay from its context pie. The summon methods are listed above. On TV and in XR the overlay follows the Table's rules: a row along the bottom third that pauses playback on TV, and an arc at arm's length in XR.

### Development cycle

- **Scope.** The empty Table, the clock-dial wallpaper, the Table pie, the Table card, desktops and screens, Plasma widgets, the widget pie and the widget overlay.
- **Depends on.** The pie engine and context pies (the Table pie and the widget pie).
- **Builds on.** plasmashell's containments and layout scripts, Plasma's folder view, a QML wallpaper plugin, layer-shell's overlay layer and KWin's blur effect.
- **First prototype.** The shell package's `layout.js` creating an empty Table, with the Table pie on right-click and the overlay as a second containment.
- **Done when.** Any widget from the KDE Store installs and runs unchanged on the Table and in the overlay.
- **To check first.** Shortcuts that other apps register against Meta+Space, on a real system.
- **Open points.** In-room XR widgets wait for the full OpenXR host.
## The video pie: pies over media

None of the three predecessors handled summoning a menu over playing video or games. Tick-Tock does, because on TV, XR and phones that's the common case. The settled rule: playback keeps going under the pie on desktop and phone, and pauses on TV and in XR games (Artbook p. 12, rule 1.7). The video pie is the exception: on TV and in XR, playback keeps running under it too, while every other pie summoned over video still pauses it (rule 1.7).

**The video pie: a letterbox arc** (design rules 2.1 to 2.6, Artbook p. 32). The artbook's media study compared five placements: hollow ring, letterbox arc, corner fan, docked to the player controls, and ghost pie (Artbook pp. 205 to 210). A short, wide fan along the bottom edge and then the full round pie of edition 2.1 were each used for a while; the video pie is now the letterbox arc from that study (Artbook p. 207).

- **Shape and place.** Over a playing video the pie is a wide, shallow arc in the black bar below the picture, so the picture itself stays clear (rule 2.1).
- **Slices,** left to right: Exit, Info, Subtitles, Back 10 s, Play/Pause, Skip 10 s, Audio and Picture, as the plates draw them, so Play/Pause sits near the middle of the arc between the two jumps (decided 29 November; rule 2.1 is being updated to match).
- **The top bar takes the hub's job** (rule 2.2). At rest it names the video, with the time played, the time left and a progress line. While a slice is aimed it shows that slice and its state, such as Subtitles and Off, and its home button opens home, as the hub does on every pie.
- **No black bars.** A video that fills the screen gets the same arc along the bottom edge of the picture, with the top bar over the picture's top edge (rule 2.3).
- **Choices open as a shorter arc** just above their slice: subtitle languages and size, audio tracks and picture settings (rule 2.4).
- **All input goes to the pie** while it is open, and the player's own controls never react (rule 2.5, following rule 1.11).
- **Stepping along the arc** (rule 2.6). The context trigger opens the arc and it stays open: holding Menu for 2 seconds on a controller, or a long press of OK on a remote. Nothing has to be kept held. The stick tilted left or right, or the D-pad, moves one slice at a time, and A or OK selects. A pointer aims by its position along the arc.

As on every context pie, the arc's layout is fixed for videos as a kind: a feature this video does not offer, such as subtitles on a film without any, stays dimmed in its place rather than closing the arc up (decided 29 November). The TV plate (Artbook p. 179) shows the arc over a film with playback running, and the PC handheld chapter draws it too (Artbook p. 165).

**Building it.** MPRIS players already say whether they can pause and seek (`CanPause`, `CanSeek`, [spec](https://specifications.freedesktop.org/mpris/latest/Player_Interface.html)), which tells the pie when Play/Pause, Back 10 s and Skip 10 s have nothing to act on. Subtitle and audio tracks are not part of MPRIS, so those slices need another source or a Tick-Tock extension.

**Open points** (tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)): whether the player's scrub bar can be dragged to seek while the pie holds all input; how the shell learns a video's features beyond MPRIS; how the arc fits portrait video on a phone, where the bars are above and below a narrow picture; and how the shell learns where a player's letterbox bars are.

### Development cycle

- **Release.** A project after release 1 (decided 29 November), due before TV and HTPC in release 3 (guess).
- **Scope.** The letterbox arc, its top bar, choices as shorter arcs, and stepping along the arc on every input; the rules for other pies over playing media.
- **Depends on.** The pie engine, the input layer and context pies.
- **Builds on.** MPRIS and libkmpris for player state and capabilities.
- **First prototype.** The arc over an MPRIS player with Play/Pause, Back 10 s and Skip 10 s working.
- **Done when.** The arc matches its TV and handheld plates, and features a player lacks stay dimmed in place.
- **To check first.** How the shell finds a player's letterbox bars, and a source for subtitle and audio tracks beyond MPRIS.
## Themes and customization

The lineage proved that looks matter, from Gnome-Pie's themes to Kando's menu themes, each a `theme.json5` plus a `theme.css` ([default theme](https://github.com/kando-menu/kando/tree/main/assets/menu-themes/default)). Tick-Tock ships one default look (glass disc, clock ticks, hub, one accent; Artbook p. 37). Themes can change the pie's shape, colors, surface texture, animation and sound, but never slice order or how the pie behaves (Artbook p. 13, rules 1.18 and 1.19, and pp. 27 to 29; the Motion and sound page is p. 28). Slices show icons wherever one fits, with text as the fallback for things only the person can name, such as their own folders and contacts (rules 1.13 and 1.14, Artbook pp. 13 and 15; the full default icon set is on pp. 16 and 17). Whatever is aimed also shows its name and a short line of metadata in the hub, so a slice can still be read when a finger covers it (rule 1.3). When the aimed item is an app, on a slice or on a reel, the hub also previews the app's icon above its name. In Kando every item carries both a name and an icon ([menu schema](https://github.com/kando-menu/kando/blob/main/src/common/settings-schemata/menu-settings-v2.ts)), and the menu theme decides how they show. Tick-Tock makes the icon the default so the same pie reads at a glance on a watch and a TV. People can also rearrange, replace or add slices and pick or install theme packs (Artbook p. 30). Unlike Kando, the theme format is part of the portable spec, so one pack can work on desktop, TV and watch.

**Motion.** The [motion studies](https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj) are the timing reference for every settled behavior, per platform and input, with each timing marked as sourced or a guess. The default speed is the half-speed look: every shell timing is doubled, so the default Ember bloom out of the hub takes 280 ms (Artbook p. 28). Every animated effect has its own speed setting, plus an All effects master, and Off covers reduced motion. In the default look the aim hand follows the pointer smoothly; a theme may change that.

**Sound: feedback and ambiance (rule 1.18, Artbook pp. 13 and 28).** Audio is a key part of the experience, so every theme pack carries a sound layer beside its shape, colors, texture and motion. The same limit applies: a theme's sounds may change how the shell sounds, never slice order or behavior. A sound layer has two parts.

- **Feedback:** short sounds tied to the shell's own events. Summoning a pie, the aim crossing into a slice (the audible partner of the haptic tick, and the "tick" in the name), selecting, going back or cancelling, a child ring or node opening, each detent of a dial, the pull past the rim locking into its notch, a flip slice switching, a notification arriving and folding into its bead, and the Timepiece dodging or waking.
- **Ambiance:** a quiet bed that gives the shell a sense of place, such as the soft tick of the clock on the Table or a tone that warms by day and cools at night with the default wallpaper (rule 5.4). It sits on the Table and stays out of the way of apps.

Rules that follow from the principles (rule 1.18): no sound carries meaning on its own, so every sound has a visual partner and, where the device has one, a haptic one; feedback and ambiance each have a volume, every sound event has its own level beside an All sounds master (as motion has per-effect speeds), and Off is always available; the shell is silent behind fullscreen apps and games, honors Do not disturb, and ducks or mutes its feedback while media plays under a pie; in XR the sounds come from where the pie is. In the default theme, feedback and ambiance are both on out of the box (rule 1.18); their volumes are a guess, and the default theme's actual sounds are still open.

**Building on what exists.** Kando already ships sound themes: a `theme.json5` lists a sound file per event (opening and closing the menu and submenus, hovering), each with a volume and a pitch range, and the default is no sound ([Simple Clicks](https://github.com/kando-menu/kando/tree/main/assets/sound-themes/simple-clicks)). Tick-Tock's theme format can follow the same shape. On KDE, system event sounds follow the freedesktop sound theme specification, and Plasma 6 added a Sound Theme settings page ([kcm_soundtheme](https://github.com/KDE/plasma-workspace/tree/master/kcms/soundtheme)); the shell's notification sounds should come from the chosen system sound theme unless the Tick-Tock theme overrides them. Feedback sounds need low latency to feel attached to the hand; the playback path (Qt Multimedia's sound effects or PipeWire directly) is to be measured.

**Settings.** Everything people can change, with defaults and the rules that stay fixed, is collected in the [shell settings list](https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R). The lineage's lesson applies here most: Kando's editor is almost four times the size of its menu, so editing and customization get a large share of the effort and are done pie-native.

### Development cycle

- **Scope.** The theme format (part of the portable spec), the default look and default sounds, theme packs with their sound layers, rearranging and replacing slices, Favorites, and the settings for every component.
- **Depends on.** The pie engine's split between geometry and looks, and each component's own settings.
- **Builds on.** QML for theme rendering and KDE's configuration framework for settings storage (to choose).
- **First prototype.** A second theme that changes shape, color, texture, animation and sound while slice order and behavior stay the same.
- **Done when.** A theme pack works unchanged on every form factor in scope, and no theme can change slice order or behavior.
- **To check first.** How much of the settings editing can itself be pies rather than a settings window, and the delay from an event to its feedback sound on each host.
- **Open points.** Open settings are listed in the [shell settings list](https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R); the default theme's actual sounds and their default volumes.

## XR host: Steam Frame

Visual plates: a pause pie over a streamed game, a window pie in on-device Plasma, and a quick pie on the controller (Artbook pp. 187 to 191). Settled: gaze aims and a button confirms, with optional dwell (Artbook pp. 12 and 187, rules 1.10 and 13.1).

Valve's Steam Frame is the first XR target, with both a mode streamed from the desktop and an on-device mode.

### What the Frame is

- **Status:** launched Sept 2026 for $1,059 (256 GB) or $1,299 (1 TB). It ships in batches, and backorders run into 2027. ([Wikipedia](https://en.wikipedia.org/wiki/Steam_Frame), [specs](https://vr.org/steam-frame-specs))
- **Hardware:** Snapdragon 8 Gen 3 (ARM64), 16 GB RAM, 2160×2160 LCDs per eye at 72 to 144 Hz, eye tracking, and monochrome passthrough (color through a $149 add-on camera). Battery life is roughly 1 to 2 hours in reviews.
- **Input:** two controllers with ABXY, a D-pad, two thumbsticks, capacitive grip, and eye gaze through OpenXR (`XR_EXT_eye_gaze_interaction`). **There's no hand tracking.**
- **OS:** SteamOS 3 on ARM64 (Arch-based), with a **KDE Plasma desktop mode** like the Steam Deck's. It runs x86 apps through FEX and Android APKs through Lepton, Valve's Waydroid-based runtime. Developer mode adds SSH, ADB and RDP.
- **XR stack:** SteamVR and OpenXR. Valve says plain OpenXR APKs "just work." Non-VR apps appear on a virtual screen.
- **Streaming:** the main mode is wireless PC streaming over Steam Link with a bundled 6 GHz adapter. **Foveated streaming** uses eye tracking to spend bitrate where you look. The host can be a Windows or Linux PC. Sources say "your entire Steam library" streams. It isn't confirmed whether an arbitrary PC desktop can stream outside Steam apps.

**The big finding:** the Frame runs KDE Plasma on Linux. The first host (a Plasma shell package) is the platform it already uses, on ARM. That makes the Frame a much better first XR customer than Quest or Vision Pro.

### Mode A: streamed from the desktop

The pie shell runs on the user's KDE PC, and the headset is a display and input device.

- **A1, flat desktop on a virtual screen (cheapest).** Launch the PC desktop session or the Tick-Tock shell as a non-Steam app and let Steam Link show it on a virtual screen. It works with no XR code, but the pie stays 2D, and it's unclear whether Steam Link streams a whole desktop. This needs a test.
- **A2, SteamVR overlay (recommended for streamed).** A PC-side process uses the OpenVR overlay API to draw the pie, and optionally desktop windows, as floating panels in any SteamVR scene. It gets context from KWin and the desktop's windows through PipeWire screen capture. [WlxOverlay-S](https://github.com/galister/wlx-overlay-s) already shows a Wayland desktop in SteamVR on Linux and is a good reference. The pie could open over any VR game. Foveated streaming carries it for free, since it's just SteamVR content.
- **A3, a full OpenXR "desktop" app.** The shell as a 3D environment that captures windows from KWin and arranges them in space, with the pie as the navigator. This is the most ambitious version and is basically a VR desktop compositor. The draft KWin "VR Mode" ([MR 8671](https://invent.kde.org/plasma/kwin/-/merge_requests/8671)) is the closest existing work. It comes later.
- **Open-source fallback:** [Monado](https://www.collabora.com/news-and-blog/news-and-events/introducing-monado.html) and [WiVRn](https://github.com/WiVRn/WiVRn) stream OpenXR from Linux to standalone headsets without SteamVR. Whether they work on the Frame isn't confirmed.

### Mode B: on the device

The pie runs on the Frame itself.

- **B1, the Plasma shell package in desktop mode (recommended first).** The same shell package as the PC, built for ARM64, installed in the user's home directory (`~/.local/share/plasma/shells`). That matters because SteamOS's system files are read-only. This proves the KDE host on a second device with almost no new code. It's still flat: Plasma on a virtual screen.
- **B2, a native OpenXR pie, either as an Android APK through Lepton or as an ARM64 Linux app.** The APK route reuses the planned Android launcher build (Qt for Android + OpenXR), so one build covers Android XR and the Frame. Qt Quick 3D Xr is tested on standalone Quest (Android) and lists HTC Vive on Linux as second tier, but neither Android XR nor ARM64 Linux is listed ([supported platforms](https://doc.qt.io/qt-6/qt3dxr-supported-platforms.html)), so the Frame needs a test. This is where the pie becomes truly spatial: aim with gaze, confirm with a trigger or button.
- **Limit:** SteamOS's own home UI and Steam overlay belong to Valve. There's no shell-replacement API. On the Frame, Tick-Tock would be a desktop-mode shell or an app, not the headset's system home, unless Valve opens that up.

### What it means for the input design

- **Gaze + click is the Frame's natural pie input.** Look at a slice and press a button. It's fast and very well suited to radial menus. (Reviews put eye-tracking latency at 8 to 12 ms; this is unverified.)
- **Thumbsticks map directly to 8-way marking,** and the D-pad steps around the full ring one slice at a time, as on a TV remote. This is the same grammar as gamepad and remote, which is good for a unified input model.
- **No hand tracking yet,** so pinch and hand-ray stay on the list for other headsets.
- **A home key equivalent:** the Steam button is reserved by Valve on the Frame, so holding View and Menu together for 2 seconds opens the home pie there, and on a Steam Deck running under Steam (rule 1.2). Guide stays the first choice on controllers where it is free.

### XR window clusters and pinboards

Design rules 13.2 to 13.9 (Artbook p. 187), with an introduction on p. 192 and plates on pp. 193 to 204: snapping (p. 193), the cluster (p. 194), bending a hinge (p. 195), a hinge across rows (p. 196), resizing (p. 197), the rules (p. 198), moving a cluster (p. 199), breaking out (p. 200), the cluster pie (p. 201), the pinboard (p. 202), pinning (p. 203) and pinboards as desktops (p. 204). Settled:

- **No view edge.** In XR the only edges are the edges of each window.
- **Windows snap to each other's edges** when carried with the controller ray. Windows that snap together form a **cluster** with one large shared decoration, the **cluster bar**, which moves the whole cluster in 3D space.
- **Clusters start flat.** Each seam between windows is a hinge: gripping a seam and pushing it away or pulling it closer bends it, and the wearer sets each hinge's angle to taste.
- **Horizontal hinges** are allowed where a seam between rows runs all the way across the cluster.
- **Flexible resizing inside a cluster.** While a seam slides, it snaps to positions where it would line up into a hinge across the cluster.
- **Pinboards.** A pinboard is an XR-only element that windows attach to, bringing back desktop-style window handling for them. Each pinboard can work as a resizable viewport onto a virtual desktop. In the flat Plasma modes, a pinboard is a flat Plasma virtual screen in the XR space, and Alt+Tab affects only the screen inside that pinboard.
- **The room is its own desktop.** Windows off the pinboards belong to the room, which counts as a desktop of its own and is not tied to any pinboard's virtual desktop.

**Drawn on the plates (proposed).** Only windows and pinboards attract edges, never the floor, the walls or the edge of the view. A seam counts as a hinge only when its line runs across the whole cluster without cutting through a window. Pushing a seam makes a valley and pulling it makes a ridge; each hinge stays where it is let go, and Flatten on the cluster pie straightens them all. Gripping the cluster bar carries every window, hinges intact, and the stick sets distance as pie zoom does in XR (rule 1.16); a window's own title bar moves only that window and can pull it out of the cluster. On a pinboard, desktop rules return: edge and corner tiling, Maximize fills the board, the stick or D-pad steps focus, and Alt+Tab flips through the board's windows. One pinboard shows one virtual desktop, and resizing the board resizes that desktop.

**Open points** (tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA)): snap and resize distances; hinge range and detents; which side of a seam swings; where the cluster bar sits; how a window breaks out of a cluster; the cluster pie's slices; pinboard size and placement; how clusters appear inside their pinboard's group in the window overview; whether gaze alone can aim a snap; limits on cluster size and pinboard count; whether hinges can also be bent from a pie slice or the detent dial; and whether streamed and on-device modes behave the same.

**What's different.** The lineage never laid out windows at all, and on the desktop Tick-Tock follows KWin's edge tiling. In XR it drops the screen metaphor: windows lay themselves out against each other, and the pinboard keeps a familiar flat surface for those who want one. The cluster bar follows the shell's habits elsewhere: it opens its own pie, and its hub still leads home.

**Building it.** Clusters and pinboards need a host that places windows in 3D space: the SteamVR overlay host (A2), which draws desktop windows as panels like [WlxOverlay-S](https://github.com/galister/wlx-overlay-s), or the full OpenXR desktop (A3). The draft KWin "VR Mode" ([MR 8671](https://invent.kde.org/plasma/kwin/-/merge_requests/8671)) shows KWin itself placing windows in 3D with Qt Quick 3D Xr, the closest existing base. A pinboard showing a virtual desktop maps onto KWin's own virtual desktops, so each board would be a view of one KWin desktop (to prototype).

### Suggested Frame plan

1. Test A1 and B1 first. They're nearly free once the KDE shell package exists, and they answer whether Steam Link streams a full desktop.
2. Build A2, the SteamVR overlay pie on the PC, as the first true XR feature. It's the shortest path to a spatial pie that works over everything.
3. Build B2 alongside the Android launcher, so one OpenXR codebase serves the Frame on-device and Android XR.
4. Treat A3, the full spatial desktop, as a later goal.

Facts above come from secondary sources (Wikipedia, vrarwiki, vr.org, reviews); Valve's own developer documentation was not consulted. The desktop-streaming question and Qt Quick 3D Xr on the Frame's ARM64 Linux are the two things to verify first.

## Watch host: where Tick-Tock started

Visual plates: the watch face as the pie, a quick-reply pie and a workout pie (Artbook pp. 182 to 186). Settled: AsteroidOS first, because its launcher is Qt and QML on Wayland like the Linux host, then Wear OS after the Android launcher, with both a Tick-Tock watch face and a launcher that opens the pie over any face (Artbook p. 182, rule 12.1).

Smartwatches are the project's original inspiration, and they may be the purest fit. The face is a circle, many watches have a crown or rotating bezel that *is* a radial input, and there's no room for anything but one menu at a time. A Tick-Tock watch UI could be the cleanest expression of the concept, with the other form factors built up from it.

### Platforms

| Platform | Can Tick-Tock be the home screen? | Toolkit fit | Notes |
| --- | --- | --- | --- |
| **Wear OS** (Pixel Watch, Galaxy Watch; Wear OS 6 now) | **Yes, probably.** Wear OS is Android, and third-party launchers have existed. Needs testing on Wear OS 6. | Native is Kotlin + Compose for Wear OS. Qt for Android runs, but it's heavy for a watch. | Biggest audience. Rotary crown or bezel on most devices. Watch faces now use Google's declarative [Watch Face Format](https://developer.android.com/training/wearables/wff). Tiles and complications are the other hooks. |
| **[AsteroidOS](https://en.wikipedia.org/wiki/AsteroidOS)** (open-source Linux for old Wear OS watches) | **Yes.** Its home screen can be replaced. | **Qt/QML on Wayland.** The closest match to the KDE host. | Small community, older hardware. A good fit for a future-forward open prototype. |
| **PebbleOS** (Core Devices; fully open source since Nov 2025; [Pebble Round 2](https://www.gsmarena.com/pebble_round_2_is_official_with_epaper_touchscreen_twoweek_battery_life-news-70940.php) is round, e-paper and touch) | **Yes, technically.** The OS is open source, so the launcher can be forked. | C on a microcontroller. No Qt, no Android. | Buttons and touch only, low refresh. Shows the concept on minimal hardware. [Source](https://www.theregister.com/2025/11/25/pebble_eink_smartwatch_open_source/) |
| **watchOS** (Apple Watch) | **No.** Apple doesn't allow replacing the home screen. | SwiftUI only. | Only an app plus complications can ship. The Digital Crown suits a pie, but it's low priority. |
| **Garmin, Huawei and other proprietary OSes** | No | Proprietary SDKs | Out of scope for now. |

### What this changes in the architecture

**One renderer everywhere won't hold on watches.** Qt/QML is still right for KDE, Android, XR and AsteroidOS. But Wear OS really wants Compose, PebbleOS is C on a microcontroller, and watchOS is SwiftUI. This is why the architecture above separates the spec and engine (a small, portable library in C++ or Rust plus a documented data format) from the renderers per host. Keeping the *behavior* in the spec and engine means every device feels like the same Tick-Tock, even when the pixels are drawn differently.

### Watch input

- **Crown or rotating bezel:** turn to move between slices, press to select. This could be the defining Tick-Tock gesture, like moving a clock hand. It also maps directly to a mouse wheel on desktop and to scroll on TV remotes.
- **Opening the pie:** a tap at the center of the dial opens it and it stays open; a pull from the center outward opens it and chooses in one stroke, single-stroke selection in miniature. Either way the pie animates growing out from the center of the dial.
- **Touch:** once open, tap a slice. Watch screens are tiny, so fewer slices per ring (probably 4 to 6) and deeper nesting.
- **Buttons:** on Pebble and similar watches, up, down and select step around the ring.
- **Wrist gestures and voice:** Wear OS and Apple support some wrist gestures and voice. These are useful as "back" or "home" on a watch.
- **Home key equivalent:** the crown press or the main side button, which on Wear OS normally opens the launcher. That's exactly the slot a Tick-Tock launcher would fill.

### Watch-specific design questions for planning

- How many slices fit on a 1.2 to 1.5 inch round screen, and how deep can the menu nest before people get lost?
- What "context" means on a watch: the current app, a notification that just arrived, a workout in progress, time of day.
- Watch face vs launcher: is Tick-Tock the face, the app launcher, or both? On Wear OS these are different system slots.
- Battery: the pie has to be cheap to draw and animate, which is harder on e-paper and ambient (always-on) modes.
- Pairing with the phone: should the watch pie mirror the phone's Tick-Tock menus or have its own?

### Suggested watch plan

1. Build the **AsteroidOS** host first, with the Qt renderer, to prove that the shared engine and the Linux host's QML carry over to a watch (decided 29 November).
2. Then **Wear OS**, with Compose and the rotary input, once the Android launcher exists. It's the biggest audience, and the launcher slot is probably open; testing that slot on Wear OS 6 comes first.
3. Treat **PebbleOS** as a stretch goal and a test of how small the spec can go.

## Building it faster: languages, techniques, libraries and methods

Most of what Tick-Tock needs already exists as KDE, Qt or platform code. The quickest route is to write as little new code as possible, keep that new code in the portable engine, and use existing parts for everything a platform already does well. This section names the languages, the programming techniques, the libraries and components worth reusing, and the working methods that shorten the loop between an idea and a test on real hardware.

### Languages

- **C++ for the engine and the host glue.** Plasma itself is C++ on Qt 6: plasma-workspace builds as C++23, and plasma-desktop and layer-shell-qt as C++20, all against Qt 6.11 and KDE Frameworks 6.30 at the current minimums ([plasma-workspace](https://github.com/KDE/plasma-workspace/blob/master/CMakeLists.txt), [plasma-desktop](https://github.com/KDE/plasma-desktop/blob/master/CMakeLists.txt), [layer-shell-qt](https://github.com/KDE/layer-shell-qt/blob/master/CMakeLists.txt)). Matching those settings lets the engine link into plasmashell without adapters.
- **QML and JavaScript for every surface.** The pie, the Timepiece, the Table and the overview are all QML. Plasma shell packages are QML, and KWin installs scripts, effects, window switchers and decorations as packages too ([KWin package types](https://github.com/KDE/kwin/tree/master/src/plugins/kpackage)), so most of the visible shell can change without a compile.
- **Kotlin with Jetpack Compose, only on Wear OS.** The watch host is the one place a native renderer is planned (see Architecture). Compose already handles the crown and bezel: `Modifier.onRotaryScrollEvent` delivers rotary steps from a rotating side button or bezel ([rotary input](https://developer.android.com/training/wearables/compose/rotary-input)).
- **Rust, optionally, for the engine.** CXX-Qt generates two-way bindings so QObject classes written in Rust can be used from C++ and QML, built with CMake or Cargo ([CXX-Qt](https://github.com/KDAB/cxx-qt), MIT or Apache 2.0). It buys memory safety in the engine at the cost of a second toolchain on every host, so it is worth it only if the engine grows large.
- **JSON for menus and the matrix.** The versioned data format from the Architecture section carries menus, themes and the device and input matrix. Kando already keeps its menus in a hot-reloaded `menus.json`, which is a useful precedent for the format.

Electron and TypeScript, Kando's stack, are not on the list: Electron has no Android target and cannot run inside plasmashell.

### Programming techniques

- **Models apart from views.** The engine exposes plain Qt item models (menus, slices, windows, notifications) with no drawing code, so it can be tested without a screen and reused by every renderer. KDE's own shell works this way: the task manager is a stack of small proxy models over a window source ([libtaskmanager](https://github.com/KDE/plasma-workspace/tree/master/libtaskmanager)).
- **Proxy models for grouping.** The window overview's group modes can build on the same library's stacked proxy models, such as `TaskGroupingProxyModel` for grouping by app and `TaskFilterProxyModel` for filtering, so only the tile-set and custom groupings need new code.
- **An explicit state machine for the pie.** Summon, aim, open a child ring, enter a control, go back, go home and dismiss are a small set of states with clear transitions. Writing them as a state machine, by hand or with [Qt SCXML](https://doc.qt.io/qt-6/qtscxml-index.html), makes rule 1.11 (an open pie takes all input) and the Back rules testable as tables instead of through clicks.
- **An intent layer driven by the matrix.** Raw input becomes a few intents (summon, aim, step, select, back, home), and the approved device and input matrix becomes data that picks the pie mode and the bindings. Changes from user feedback and testing are then edits to a table, not to code.
- **Geometry in the engine, looks in the theme.** Slice angles, edge fans and child-ring radii are computed once in the engine. Themes only draw them, which keeps the rule that a theme never changes slice order or behavior true by construction.
- **Vector drawing on the GPU.** Qt Quick Shapes has a curve renderer, a tech preview since Qt 6.6, that draws true curves on the GPU with built-in antialiasing, so rims, arcs and ticks stay sharp at any pie zoom ([Qt blog](https://www.qt.io/blog/smooth-vector-graphics-in-qt-quick)). `svgtoqml` converts SVG drawings into QML ([QML tooling](https://doc.qt.io/qt-6/qtqml-tooling.html)), which is a quick way to carry the artbook's icons across.
- **A clock that ticks on the minute.** plasma-workspace's `libclock` has an `AlignedTimer` with shared minute and second timers aligned to the wall clock ([alignedtimer.h](https://github.com/KDE/plasma-workspace/blob/master/libclock/alignedtimer.h)), which is what the clock pie button and the clock-dial wallpaper need.
- **Compiled QML.** `qmlcachegen` and the QML type compiler compile QML ahead of time, which helps startup on phones and the watch ([QML tooling](https://doc.qt.io/qt-6/qtqml-tooling.html)).

### Libraries and components to reuse

| Need | Reuse | Where |
|---|---|---|
| The shell host, containments, widgets | libplasma and a plasmashell shell package | [libplasma](https://github.com/KDE/libplasma), [plasma-desktop shell package](https://github.com/KDE/plasma-desktop/tree/master/desktoppackage) |
| Pie and Timepiece layers on Wayland | layer-shell-qt | [layer-shell-qt](https://github.com/KDE/layer-shell-qt) |
| Window list, grouping and activation | libtaskmanager | [libtaskmanager](https://github.com/KDE/plasma-workspace/tree/master/libtaskmanager) |
| The window overview and Alt+Tab | KWin's QML Overview and Window View effects, and QML window switcher packages | [overview](https://github.com/KDE/kwin/tree/master/src/plugins/overview), [windowview](https://github.com/KDE/kwin/tree/master/src/plugins/windowview) |
| Touchpad and touch gestures | KWin scripting's `SwipeGestureHandler` and pinch handler, usable from a packaged script | [gesturehandler.h](https://github.com/KDE/kwin/blob/master/src/scripting/gesturehandler.h) |
| Typing to search | KRunner and its runners, the Baloo file index, and Milou's results view | [krunner](https://github.com/KDE/plasma-workspace/tree/master/krunner), [Baloo](https://github.com/KDE/baloo), [Milou](https://github.com/KDE/milou) |
| Notifications | libnotificationmanager | [libnotificationmanager](https://github.com/KDE/plasma-workspace/tree/master/libnotificationmanager) |
| Tray apps and their menus | the StatusNotifier watcher and libdbusmenuqt | [statusnotifierwatcher](https://github.com/KDE/plasma-workspace/tree/master/statusnotifierwatcher), [libdbusmenuqt](https://github.com/KDE/plasma-workspace/tree/master/libdbusmenuqt) |
| The video pie's player state | libkmpris (`Mpris2Model`) | [libkmpris](https://github.com/KDE/plasma-workspace/tree/master/libkmpris) |
| The clock | libclock | [libclock](https://github.com/KDE/plasma-workspace/tree/master/libclock) |
| Brightness and power | PowerDevil | [powerdevil](https://github.com/KDE/powerdevil) |
| Components that also run on Android | Kirigami, built for Plasma Mobile, desktop Linux, Android, macOS and Windows | [Kirigami](https://github.com/KDE/kirigami) |
| Gamepads | SDL3 in the shell; KWin's game controller plugin as a compositor-side reference | [SDL3](https://wiki.libsdl.org/SDL3/CategoryGamepad), [gamecontroller](https://github.com/KDE/kwin/tree/master/src/plugins/gamecontroller) |
| XR | Qt Quick 3D Xr on OpenXR, Monado as the open runtime | [supported platforms](https://doc.qt.io/qt-6/qt3dxr-supported-platforms.html), [Monado](https://monado.freedesktop.org/) |
| The watch | AsteroidOS's launcher, a Qt 6, QML and QtWayland compositor; Compose on Wear OS | [asteroid-launcher](https://github.com/AsteroidOS/asteroid-launcher) |
| The Windows shell variant | Shell Launcher on Enterprise, Education and IoT Enterprise editions; an ordinary app with a global hotkey elsewhere | [Shell Launcher](https://learn.microsoft.com/windows/configuration/shell-launcher/) |
| Pie-menu reference code | Kando, Fly-Pie and Gnome-Pie, all MIT licensed | [Kando](https://github.com/kando-menu/kando), [Fly-Pie](https://github.com/Schneegans/Fly-Pie), [Gnome-Pie](https://github.com/Schneegans/Gnome-Pie) |

Two notes on the table. KWin's game controller plugin, off by default, reads controllers through libevdev and turns them into keyboard and pointer input only while no app is using the controller ([gamecontroller.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/gamecontroller/gamecontroller.cpp)); that is a working example of the gamepad capture the KDE host still has to solve. And because the three pie-menu projects are MIT licensed, their layout and gesture code can be studied and adapted with attribution, which is faster than rederiving marking-menu details.

### Methods that speed up development

- **QML first, C++ when measured.** Build each component as QML in the shell package or as a KWin script or effect package, restart plasmashell with `--replace` ([main.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/main.cpp)), and move code into C++ only when profiling asks for it. `qml` and `qmlpreview` show a component live while it is edited ([QML tooling](https://doc.qt.io/qt-6/qtqml-tooling.html)).
- **A nested session for the shell.** `kwin_wayland` runs inside the current desktop as a window, with `--width`, `--height` and `--exit-with-session` to start the Tick-Tock shell in it, and `--virtual` to run with no display at all ([main_wayland.cpp](https://github.com/KDE/kwin/blob/master/src/main_wayland.cpp)). A crashing prototype then never takes down the working desktop, and CI can run the same session headless.
- **Widgets without the shell.** `plasmoidviewer` loads one widget or containment with a chosen form factor (planar, mediacenter, horizontal, vertical or application) and screen location ([plasmoidviewer](https://github.com/KDE/plasma-sdk/blob/master/plasmoidviewer/main.cpp)), which suits the Table, the Timepiece bands and the TV layouts.
- **Building Plasma from source.** kde-builder downloads, builds and installs KDE projects from source into a development prefix ([kde-builder](https://github.com/KDE/kde-builder)), so the shell can track Plasma's development branch. Craft builds Qt, KDE Frameworks and their dependencies for Windows, macOS and Android ([Craft](https://github.com/KDE/craft)), which covers the engine's other hosts from the same recipes.
- **Tests at three levels.** Unit tests for the engine's models, state machine and geometry; QML component tests; and end-to-end UI tests with selenium-webdriver-at-spi, which drives the UI through the AT-SPI accessibility API from Appium-style Python tests ([selenium-webdriver-at-spi](https://github.com/KDE/selenium-webdriver-at-spi)). plasma-workspace already tests its widgets this way ([appiumtests](https://github.com/KDE/plasma-workspace/tree/master/appiumtests)). Its runner starts a nested `kwin_wayland`, can record a video of each run, and ships a tool that synthesizes keyboard, pointer and touch input ([run.rb](https://github.com/KDE/selenium-webdriver-at-spi/blob/master/run.rb), [inputsynth](https://github.com/KDE/selenium-webdriver-at-spi/tree/master/inputsynth)). Testing through AT-SPI also means the pie has to expose its slices to screen readers, so accessibility comes with the tests.
- **The artbook as the reference image.** The artbook's plates are generated from scene data, so the same scenes can be rendered from the real QML and compared with the plates. Drift between the design and the build then shows up as a failed check instead of in review.
- **Trying menus before the renderer exists.** Kando can already show a custom menu sent over its local IPC on KDE Wayland and Windows, so menu contents such as the home pie, the context pies and the Table pie can be tried with real users early. Its IPC has no authentication, so this is for prototypes only.
- **XR without a headset.** Monado's qwerty driver simulates a headset and controllers with the keyboard and mouse (`QWERTY_ENABLE=1 XRT_DEBUG_GUI=1 monado-service`), which lets the OpenXR pie be built and tested on a desktop before time on a Steam Frame ([developing with Monado](https://monado.freedesktop.org/developing-with-monado.html)).
- **Editor and CI checks.** `qmllint`, `qmlformat` and the QML language server catch QML mistakes as they are typed, and `qmlprofiler` finds slow bindings ([QML tooling](https://doc.qt.io/qt-6/qtqml-tooling.html)). KDAB's GammaRay inspects a running Qt app's object tree and scene graph ([GammaRay](https://github.com/KDAB/GammaRay)).
- **Packaging that keeps its access.** KWin refuses its privileged protocols to Flatpak and Snap clients (see the Desktop host chapter), so the shell ships as a distribution package or installs into the user's home directory, not as a Flatpak. Apps the shell launches can still be Flatpaks.

## Open items

Each component's open points and technical checks now sit at the end of its chapter, under Development cycle. The design open points are tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA). What remains here crosses components or hosts:

- The release order in the Roadmap chapter is a recommendation still to be confirmed.
- Whether Steam Link can stream a full desktop, and whether Qt Quick 3D Xr runs on the Frame's ARM64 Linux, are unconfirmed (XR host).
- Whether a third-party launcher can take the home slot on Wear OS 6 needs a device test (Watch host).
- Changes to the device and input matrix from user feedback and testing are tracked in the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA).

## Sources

Code links point to the default branch of each repository as checked in November 2026; KDE repositories are cited through their GitHub mirrors of invent.kde.org.

- **KWin:** [wayland_server.cpp](https://github.com/KDE/kwin/blob/master/src/wayland_server.cpp) and [clientconnection.cpp](https://github.com/KDE/kwin/blob/master/src/wayland/clientconnection.cpp) (restricted protocols), [kwinscreenedgesettings.kcfg](https://github.com/KDE/kwin/blob/master/src/kcms/screenedges/kwinscreenedgesettings.kcfg) (edge tiling), [src/tiles](https://github.com/KDE/kwin/tree/master/src/tiles) and [workspace_wrapper.h](https://github.com/KDE/kwin/blob/master/src/scripting/workspace_wrapper.h) (tiles and scripting), [overvieweffect.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/overview/overvieweffect.cpp), [virtualdesktops.cpp](https://github.com/KDE/kwin/blob/master/src/virtualdesktops.cpp) and [zoom.cpp](https://github.com/KDE/kwin/blob/master/src/plugins/zoom/zoom.cpp) (gestures), [windowview](https://github.com/KDE/kwin/tree/master/src/plugins/windowview), [TabBox](https://github.com/KDE/kwin/tree/master/src/tabbox), [blur](https://github.com/KDE/kwin/tree/master/src/plugins/blur), [useractions.cpp](https://github.com/KDE/kwin/blob/master/src/useractions.cpp) (window menu), [draft VR Mode, MR 8671](https://invent.kde.org/plasma/kwin/-/merge_requests/8671)
- **plasma-workspace:** [shellcorona.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/shellcorona.cpp) (Meta shortcut, default shell, layout scripts), [main.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/main.cpp), [plasma-plasmashell.service.in](https://github.com/KDE/plasma-workspace/blob/master/shell/plasma-plasmashell.service.in), [panelview.cpp](https://github.com/KDE/plasma-workspace/blob/master/shell/panelview.cpp), [libnotificationmanager](https://github.com/KDE/plasma-workspace/blob/master/libnotificationmanager/server_p.cpp), [systemtray](https://github.com/KDE/plasma-workspace/tree/master/applets/systemtray), [xembed-sni-proxy](https://github.com/KDE/plasma-workspace/tree/master/xembed-sni-proxy)
- **Other KDE code:** [plasma-desktop shell package](https://github.com/KDE/plasma-desktop/tree/master/desktoppackage) and [Peek at Desktop](https://github.com/KDE/plasma-desktop/tree/master/applets/showdesktop); shell packages of [Plasma Mobile](https://github.com/KDE/plasma-mobile/tree/master/shell), [Bigscreen](https://github.com/KDE/plasma-bigscreen/tree/master/shell) and [Nano](https://github.com/KDE/plasma-nano/tree/master/shell); [LayerShellQt](https://github.com/KDE/layer-shell-qt/blob/master/src/interfaces/window.h) and its [layer-shell protocol](https://github.com/KDE/layer-shell-qt/blob/master/src/wlr-layer-shell-unstable-v1.xml); [PowerDevil ScreenBrightness](https://github.com/KDE/powerdevil/blob/master/daemon/dbus/org.kde.ScreenBrightness.xml); [appmenu protocol](https://github.com/KDE/plasma-wayland-protocols/blob/master/src/protocols/appmenu.xml); [plasma-integration platform theme](https://github.com/KDE/plasma-integration/blob/master/qt6/src/platformtheme/kdeplatformtheme.cpp); [window switchers in kdeplasma-addons](https://github.com/KDE/kdeplasma-addons/tree/master/kwin/windowswitchers)
- **KDE blogs, wiki and schedules:** [Going all in on a Wayland future (2025)](https://blogs.kde.org/2025/11/26/going-all-in-on-a-wayland-future/), [David Edmundson on the last X11 release (2026)](https://planet.kde.org/david-edmundson-2026-06-02-ex-11-prepping-for-plasmas-last-x11-supported-release/), [Marco Martin, KWin and tiling (2022)](https://planet.kde.org/marco-martin-2022-10-31-kwin-and-tiling), [Arno Rehn, QtGamepad ported to Qt 6 (2023)](https://planet.kde.org/arno-rehn-2023-10-31-qtgamepad-ported-to-qt-6), [Plasma 6 schedule](https://community.kde.org/Schedules/Plasma_6), [Plasma/shellPackage](https://community.kde.org/Plasma/shellPackage), [D22589](https://phabricator.kde.org/D22589?id=62852), [custom shells how-to](https://wackyideas.neocities.org/blogposts/2025/11/15/kde-custom-shells)
- **Specifications:** [Desktop Notifications](https://specifications.freedesktop.org/notification/latest-single/), [inline-reply proposal](https://gitlab.freedesktop.org/xdg/xdg-specs/-/merge_requests/24), [StatusNotifierItem](https://specifications.freedesktop.org/status-notifier-item/0.1/status-notifier-item.html), [MPRIS Player](https://specifications.freedesktop.org/mpris/latest/Player_Interface.html), [GlobalShortcuts portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.GlobalShortcuts.html)
- **Qt, GTK and SDL:** [Qt Quick 3D Xr supported platforms](https://doc.qt.io/qt-6/qt3dxr-supported-platforms.html), [Popups and menus in Qt Quick 6.8](https://www.qt.io/blog/popups-and-menus-in-qt-quick-6.8), [GTK_MODULES removal](https://lists.gnome.org/archives/gtk-devel-list/2018-February/msg00038.html), [SDL_SetGamepadSensorEnabled](https://wiki.libsdl.org/SDL3/SDL_SetGamepadSensorEnabled)
- **Android, Wear OS and Windows:** [Google Play accessibility policy](https://support.google.com/googleplay/android-developer/answer/10964491?hl=en), [AppWidgetHost](https://developer.android.com/reference/android/appwidget/AppWidgetHost), [desktop windowing](https://developer.android.com/develop/adaptive-apps/guides/support-desktop-windowing), [Watch Face Format](https://developer.android.com/training/wearables/wff), [Shell Launcher](https://learn.microsoft.com/windows/configuration/shell-launcher/), [CustomShell policy](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-admx-winlogon#customshell), [LowLevelKeyboardProc](https://learn.microsoft.com/windows/win32/winmsg/lowlevelkeyboardproc), [Windows 11 Snap Layouts](https://learn.microsoft.com/windows/whats-new/windows-11-overview#customize-the-desktop-experience)
- **The lineage:** [Kando](https://github.com/kando-menu/kando) ([KDE Wayland backend](https://github.com/kando-menu/kando/blob/main/src/main/backends/linux/kde/wayland/backend.ts), [Backend](https://github.com/kando-menu/kando/blob/main/src/main/backends/backend.ts), [Windows native code](https://github.com/kando-menu/kando/blob/main/src/main/backends/windows/native/Native.cpp), [IPC server](https://github.com/kando-menu/kando/blob/main/src/common/ipc/ipc-server.ts), [menu.ts](https://github.com/kando-menu/kando/blob/main/src/menu-renderer/menu.ts), [settings schemata](https://github.com/kando-menu/kando/tree/main/src/common/settings-schemata), [default theme](https://github.com/kando-menu/kando/tree/main/assets/menu-themes/default), [KWin integration](https://github.com/kando-menu/kwin-integration)), [Fly-Pie](https://github.com/Schneegans/Fly-Pie) ([Menu.js](https://github.com/Schneegans/Fly-Pie/blob/main/src/extension/Menu.js)), [Gnome-Pie](https://github.com/Schneegans/Gnome-Pie); issues and reviews as cited in *Pie menu lineage*
- **XR and watches:** [Steam Frame (Wikipedia)](https://en.wikipedia.org/wiki/Steam_Frame), [Steam Frame specs](https://vr.org/steam-frame-specs), [WlxOverlay-S](https://github.com/galister/wlx-overlay-s), [WiVRn](https://github.com/WiVRn/WiVRn), [Monado](https://www.collabora.com/news-and-blog/news-and-events/introducing-monado.html), [xrdesktop 0.14](https://www.collabora.com/news-and-blog/news-and-events/xrdesktop-014-with-openxr-support-released.html), [Stardust XR](https://github.com/StardustXR/server), [AsteroidOS](https://en.wikipedia.org/wiki/AsteroidOS), [PebbleOS open source (The Register)](https://www.theregister.com/2025/11/25/pebble_eink_smartwatch_open_source/), [Pebble Round 2](https://www.gsmarena.com/pebble_round_2_is_official_with_epaper_touchscreen_twoweek_battery_life-news-70940.php)
- **Building it:** [CXX-Qt](https://github.com/KDAB/cxx-qt), [Qt SCXML](https://doc.qt.io/qt-6/qtscxml-index.html), [Smooth vector graphics in Qt Quick](https://www.qt.io/blog/smooth-vector-graphics-in-qt-quick), [QML tooling](https://doc.qt.io/qt-6/qtqml-tooling.html), [libplasma](https://github.com/KDE/libplasma), [Kirigami](https://github.com/KDE/kirigami), [Baloo](https://github.com/KDE/baloo), [Milou](https://github.com/KDE/milou), [plasma-sdk](https://github.com/KDE/plasma-sdk), [kde-builder](https://github.com/KDE/kde-builder), [Craft](https://github.com/KDE/craft), [selenium-webdriver-at-spi](https://github.com/KDE/selenium-webdriver-at-spi), [KWin game controller plugin](https://github.com/KDE/kwin/tree/master/src/plugins/gamecontroller), [asteroid-launcher](https://github.com/AsteroidOS/asteroid-launcher), [Wear OS rotary input](https://developer.android.com/training/wearables/compose/rotary-input), [Developing with Monado](https://monado.freedesktop.org/developing-with-monado.html), [Shell Launcher](https://learn.microsoft.com/windows/configuration/shell-launcher/), [GammaRay](https://github.com/KDAB/GammaRay)
- **Research:** Kurtenbach, G., Fitzmaurice, G., Khan, A. and Almeida, D., *Scale Independence in Marking Menus*, Alias research paper (undated; latest reference 2004), 8 pages, supplied as a PDF.
- **Tick-Tock design sources:** the artbook, edition 5.10 (211 pages), the [motion studies](https://claude.ai/artifact/AuaAWDG4FR5HJo43JDDqjj), the [device and input matrix](https://claude.ai/artifact/QamQ25uMkbiiSM9uqEq9Rm), the [shell settings list](https://claude.ai/artifact/7RcVrGFzYwcGdJd44WeV9R) and the [decision log](https://claude.ai/artifact/LKgyaZbi9A2V47HgjvPSGA).
- **Other:** [Dashboard (macOS)](https://en.wikipedia.org/wiki/Dashboard_(macOS)), [Hacker News, Dec 2024](https://news.ycombinator.com/item?id=42525290), [Hacker News, Jan 2024](https://news.ycombinator.com/item?id=39206966)
