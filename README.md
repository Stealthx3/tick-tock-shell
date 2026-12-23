<div align="center">

# Tick-Tock

**One interaction, every screen.**<br>
A pie-driven shell for KDE Plasma: summon, aim, release.

[![License: GPL-2.0-or-later](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](LICENSES/GPL-2.0-or-later.txt)
![Plasma 6.6 · 6.7 · 6.8](https://img.shields.io/badge/KDE%20Plasma-6.6%20·%206.7%20·%206.8-1d99f3)
![Wayland only](https://img.shields.io/badge/Wayland-only-ffb000)
[![Release 1 candidate](https://img.shields.io/badge/release%201-candidate-orange)](https://github.com/Stealthx3/tick-tock-shell/releases/tag/v0.1.0-rc.20261212)

<img src="docs/readme/be-desktop.jpg" alt="The whole Tick-Tock desktop: the home pie at the pointer, the Timepiece clock at the bottom, a notification above it, widgets behind the windows, and no taskbar." width="100%">

<sub>Design art from the Tick-Tock artbook. Screenshots of the release 1 candidate are below.</sub>

</div>

---

## Release 1 candidate, as it runs today

Screenshots from the release 1 candidate on a 2016 laptop (KDE Plasma 6.6, 1366 × 768, the Ember theme). The [`.deb` for Ubuntu 26.04](https://github.com/Stealthx3/tick-tock-shell/releases/tag/v0.1.0-rc.20261212) is on the releases page.

<table>
<tr>
<td colspan="2"><img src="docs/readme/shot-desktop.jpg" alt="The empty Table: the wallpaper and the Timepiece at the bottom edge, with no panel or taskbar."></td>
</tr>
<tr>
<td colspan="2"><sub><b>The Table.</b> Only the wallpaper and the Timepiece: a clock between status and tray bands.</sub></td>
</tr>
<tr>
<td width="50%"><img src="docs/readme/shot-home-pie.jpg" alt="The home pie open in the middle of the screen."></td>
<td width="50%"><img src="docs/readme/shot-search.jpg" alt="The search overlay with Konsole as the best match."></td>
</tr>
<tr>
<td><sub><b>The home pie.</b> Meta opens it at the pointer.</sub></td>
<td><sub><b>Search.</b> Typing in the home pie searches apps, files and more through KRunner.</sub></td>
</tr>
<tr>
<td><img src="docs/readme/shot-timepiece-pie.jpg" alt="The Timepiece pie fanned out from the clock, with a notification beside it."></td>
<td><img src="docs/readme/shot-overview.jpg" alt="The window overview with Dolphin and Konsole."></td>
</tr>
<tr>
<td><sub><b>The Timepiece pie and a notification.</b></sub></td>
<td><sub><b>The window overview,</b> the only window switcher.</sub></td>
</tr>
</table>

## Why Tick-Tock?

The established interfaces for each form factor look more and more alike, and every attempt to stretch one layout across phones, desktops and televisions has had to compromise somewhere: a taskbar makes little sense on a TV, a grid of large tiles wastes a monitor, and a phone's gestures mean nothing to a game controller.

Tick-Tock starts from a different premise. Instead of one *layout*, it carries one *interaction*: **the pie**, which is small enough to fit any screen and simple enough to work with any input. There is no taskbar, no app grid and no Start menu. The Meta key opens the home pie; each device's context trigger (right-click, press and hold, the Menu or options button) opens a pie for whatever it was opened on. Everything else is built around it.

<table>
<tr>
<td width="50%"><img src="docs/readme/desktop-1.jpg" alt="The home pie on an empty Table."></td>
<td width="50%"><img src="docs/readme/hub-home.jpg" alt="Selecting the hub of any context pie opens the home pie in the same spot."></td>
</tr>
<tr>
<td><sub><b>The home pie on an empty Table.</b> Apps, Windows, Context, Table, Web, Messages, Music and Settings, each in its own direction.</sub></td>
<td><sub><b>Every pie leads home.</b> Select the hub of any context pie, and the home pie opens in the same spot.</sub></td>
</tr>
</table>

## Five principles

| | |
|---|---|
| **Elegance** | The interface gets out of the way. The Table starts empty, with only the wallpaper and the Timepiece. Pies are summoned, not resident: they appear where they are called, do their job, and close. |
| **Function** | Direction is memory. A slice keeps its place, so a stroke learned once becomes muscle memory: the default action up, Copy left, Paste right, destructive actions down. Volume, seeking and colors change *inside* the pie. |
| **Flexibility** | Every input is first-class: mouse, touchpad, keyboard, pen, touch, controllers, TV remotes and gaze can each summon, aim, select and back out on their own. Themes change shape, color, motion and sound, but never slice order or behavior. |
| **Portability** | A portable core (the menu model, input intents and layout rules) with thin hosts per platform. What carries from one device to the next isn't a layout but a gesture. |
| **FOSS** | Built on KDE Plasma, KWin, Qt and KDE Frameworks, extending them rather than forking them. GPL-2.0-or-later throughout. |

## How a pie works

There are two ways through a pie, and movement alone never chooses anything:

1. **Click path:** summon → move to a slice → activate (left click, tap, Enter or a controller's A).
2. **Hold path:** summon → hold activate → move to a slice → release.

A free pointer opens submenus as **node chains**; a stick, D-pad or small screen gets **child rings**. A stroke means the same thing in both.

<table>
<tr>
<td width="50%"><img src="docs/readme/mode-node.jpg" alt="Node chain: each submenu opens where the stroke ended."></td>
<td width="50%"><img src="docs/readme/mode-ring.jpg" alt="Child rings: the same path in place."></td>
</tr>
<tr>
<td><sub><b>Node chains</b> for mouse, touchpad, pen and large touch screens.</sub></td>
<td><sub><b>Child rings</b> for TV remotes, controllers, the watch's crown and XR.</sub></td>
</tr>
</table>

### Controls inside the pie

Values change in place, not in separate sliders and pop-ups: a dial for volume and seeking, a reel for long lists, a color wheel, a hub pad, flip slices, and a pull past the rim that replaces the confirmation dialog for destructive actions.

<table>
<tr>
<td width="50%"><img src="docs/readme/ctl-reel.jpg" alt="Spinning through contacts on the reel."></td>
<td width="50%"><img src="docs/readme/ctl-seek.jpg" alt="The dial as a seek ring over a playing video."></td>
</tr>
</table>

## The rest of the shell

<table>
<tr>
<td width="50%"><img src="docs/readme/ct-anatomy.jpg" alt="Anatomy of the Timepiece: clock, core and band."></td>
<td width="50%"><img src="docs/readme/nt-recall.jpg" alt="Notifications as beads and pills, recalled from the clock."></td>
</tr>
<tr>
<td><sub><b>The Timepiece.</b> The clock is the pie button, the core holds notifications and the window overview, and the band holds only what is present. It dodges windows, folds into a bead, thins to a sliver beside a maximized player, and stays behind fullscreen apps.</sub></td>
<td><sub><b>Notifications.</b> A bead with a countdown, a pill with the message, and a recall list that follows the clock.</sub></td>
</tr>
<tr>
<td><img src="docs/readme/wov-spread.jpg" alt="The window overview: a group spreads into its windows, each window a pie."></td>
<td><img src="docs/readme/wov-alttab.jpg" alt="Alt+Tab flips through every window like a deck of cards."></td>
</tr>
<tr>
<td><sub><b>The window overview.</b> Windows gather in groups; click a group to spread it, and right-click any window for its pie.</sub></td>
<td><sub><b>Alt+Tab</b> flips through the windows like a deck of cards, inside the overview.</sub></td>
</tr>
<tr>
<td><img src="docs/readme/cp-thumb.jpg" alt="Over a thumbnail, the context pie is a hollow ring that keeps the item visible."></td>
<td><img src="docs/readme/dk-summon.jpg" alt="Three ways to summon the widget overlay on the Table."></td>
</tr>
<tr>
<td><sub><b>Context pies</b> read the app's own menu. Over a thumbnail, a file icon or a text selection, the pie is a hollow ring that keeps the item visible.</sub></td>
<td><sub><b>The Table</b> is the desktop: empty by default, with Plasma widgets in an overlay summoned from a pie, a key or a gesture.</sub></td>
</tr>
</table>

<p align="center">
<img src="docs/readme/zoom-desk.jpg" alt="Grow or shrink any pie while it is open." width="70%"><br>
<sub><b>Every pie zooms</b> with Ctrl and the wheel, a pinch or a controller's triggers, and remembers its own size.</sub>
</p>

## Every form factor, one gesture

Release 1 is the desktop and laptop on KDE Plasma, touch screens included. Later releases add PC handhelds, then TV, then tablets, phones and XR, one form factor at a time, on the same engine.

<table>
<tr>
<td width="33%"><img src="docs/readme/be-phone.jpg" alt="Phone: the same parts, thumb-sized."></td>
<td width="33%"><img src="docs/readme/be-tv.jpg" alt="TV: one part at a time, from the sofa."></td>
<td width="33%"><img src="docs/readme/be-xr.jpg" alt="XR: the room is the Table."></td>
</tr>
<tr>
<td align="center"><sub>Phone</sub></td>
<td align="center"><sub>TV</sub></td>
<td align="center"><sub>XR</sub></td>
</tr>
</table>

## Roadmap

Tick-Tock grows one form factor at a time, on the same pie engine. Every release keeps the earlier ones working.

| Release | What it adds | First hardware |
|---|---|---|
| **Release 1** (release candidate now) | The desktop and laptop shell on KDE Plasma 6 (Wayland): the home pie and search, controls inside the pie, context pies, the Timepiece, notifications, the window overview, the Table and widgets, and themes. Mouse, touchpad, keyboard, pen and touch screen. Shipped as a `.deb` for Ubuntu 26.04 and an RPM for Fedora 45. | A Linux desktop and a 2016 laptop as the low-end floor |
| **Release 1.5** | Gestures and game controllers on the desktop: shared hold timings, a gesture vocabulary in the input layer, and SDL3 controllers working alongside KWin. | The same machines, plus a desktop controller |
| **Release 2** | PC handhelds: a 10-foot-friendly layout driven by the controls and the touch screen. | Steam Deck |
| **Release 3** | The living room: TV and remote, with a game mode. | A home theater PC |
| **Release 4** | Tablets. | A Linux tablet |
| **Later** | Phones, watches and XR, on thin hosts around the same portable core. | |

Alongside the releases, **Timespace OS** is planned: a distribution with Tick-Tock as its default session, based on Fedora, with a long-term-support edition on Ubuntu to follow.

## Architecture

Tick-Tock is eleven projects: ten components and this one, which ties them together.

```mermaid
flowchart TB
    engine["<b>tick-tock-pie-engine</b><br>menu model · layout · state machine · renderer"]
    input["<b>tick-tock-input</b><br>intents · device and input matrix"]
    themes["<b>tick-tock-themes</b><br>theme format · Ember · Plasma theme"]
    controls["<b>tick-tock-controls</b><br>dial · reel · color wheel · pull"]
    home["<b>tick-tock-home-search</b><br>home pie · search overlay"]
    context["<b>tick-tock-context-pies</b><br>app menus as pies"]
    timepiece["<b>tick-tock-timepiece</b><br>clock · status · tray"]
    notif["<b>tick-tock-notifications</b><br>bead · pill · recall"]
    windows["<b>tick-tock-windows</b><br>overview · Alt+Tab · tiling"]
    table["<b>tick-tock-table</b><br>the Table · widgets"]
    shell["<b>tick-tock-shell</b> (this project)<br>session · shell package · version pins · CI"]

    engine --> input & themes
    input --> controls & home
    controls --> context
    context --> timepiece & windows & table
    timepiece --> notif
    home & context & timepiece & notif & windows & table & themes --> shell
```

| Project | What it covers |
|---|---|
| [tick-tock-pie-engine](https://github.com/Stealthx3/tick-tock-pie-engine) | The menu model and format, layout, node chains and child rings, zoom, the state machine and the renderer. |
| [tick-tock-input](https://github.com/Stealthx3/tick-tock-input) | Input intents and the device and input matrix: how every input summons, aims, selects and backs out. |
| [tick-tock-home-search](https://github.com/Stealthx3/tick-tock-home-search) | The eight home slices, the search overlay and quick-selects. |
| [tick-tock-controls](https://github.com/Stealthx3/tick-tock-controls) | The controls inside the pie and their bindings: volume, brightness, media, color. |
| [tick-tock-context-pies](https://github.com/Stealthx3/tick-tock-context-pies) | Reading app menus (DBusMenu, Qt, KFileItemActions) into pies: the file, text, link and window pies. |
| [tick-tock-timepiece](https://github.com/Stealthx3/tick-tock-timepiece) | The clock button, status, tray, and getting out of the way. |
| [tick-tock-notifications](https://github.com/Stealthx3/tick-tock-notifications) | Bead and pill, the countdown, recall and the history pie. |
| [tick-tock-windows](https://github.com/Stealthx3/tick-tock-windows) | The window overview, Alt+Tab, the window pie and screen-edge tiling. |
| [tick-tock-table](https://github.com/Stealthx3/tick-tock-table) | The empty Table, the Table pie, Plasma widgets and the widget overlay. |
| [tick-tock-themes](https://github.com/Stealthx3/tick-tock-themes) | The theme format, the Ember theme, and Ember as a Plasma global theme. |
| **tick-tock-shell** | This project: the Tick-Tock session and shell package, the pinned version of every component, CI across the supported Plasma releases, and the release. |

## This project

`tick-tock-shell` is the Plasma host and the integration project:

- **`session/`** — the `tick-tock.desktop` Wayland session and its script: a settings overlay in `~/.config/tick-tock`, a check that Plasma is in the supported range, `PLASMA_DEFAULT_SHELL`, first-login defaults, and `startplasma-wayland`.
- **`shell/org.ticktock.desktop`** — the shell package, started from `org.kde.plasma.desktop`.
- **`version-pins.txt`** — every component at a pinned commit, fetched by the integration build.
- **`ci/` and `.github/workflows/`** — CI without Plasma, and against Plasma's current release, the 6.6 LTS, and an out-of-range release that the session must refuse.
- **`docs/`** — the plan, status, design sources and lab notes.

| | |
|---|---|
| Depends on | Every component project. |
| Builds on | plasmashell shell packages, `startplasma-wayland`, Plasma Mobile's session and settings-overlay pattern (copied, GPL-2.0-or-later), kde-builder for Plasma's development branch. |
| Done when | The release 1 session runs day to day on all supported Plasma versions, every component's done check passes, and CI runs nightly against Plasma's development branch. |
| Check first | Crash recovery through `plasma-plasmashell.service` and KCrash; escape hatches (Alt+Tab, recovery). |
| Design sources | KDE foundations pp. 10 to 14; case study pp. 18 to 21; plan sections 4, 6 and 8. |

## Trying it

> [!WARNING]
> This is a release candidate. Run it on a spare machine or a test account: it replaces the Plasma shell for the session you log into, and your normal Plasma session stays as it was.

### From the package (Ubuntu 26.04)

Download `tick-tock_0.1.0.20261212_amd64.deb` from the [release 1 candidate](https://github.com/Stealthx3/tick-tock-shell/releases/tag/v0.1.0-rc.20261212), then:

```bash
sudo apt install ./tick-tock_0.1.0.20261212_amd64.deb
```

Log out and pick **Tick-Tock** at the login screen. To go back, pick **Plasma** there; `sudo apt remove tick-tock` removes it.

### From source

Requirements: KDE Plasma **6.6, 6.7 or 6.8** on Wayland, Qt 6.8 or later, KDE Frameworks 6.13 or later, CMake 3.24 or later.

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build
sudo cmake --install build
```

To try it inside your running desktop instead, `scripts/nested-session.sh` starts the shell in a nested `kwin_wayland` window. To build against local checkouts of the components, pass `-DTICKTOCK_LOCAL_SOURCES=<folder holding the tick-tock-* checkouts>`.

## Lineage and thanks

Tick-Tock learns openly from three generations of pie menus by Simon Schneegans: [Gnome-Pie](https://github.com/Schneegans/Gnome-Pie), [Fly-Pie](https://github.com/Schneegans/Fly-Pie) and [Kando](https://github.com/kando-menu/kando). Each kept what people loved about the last (speed, direction-based selection and a strong visual identity) and was rebuilt when its platform shifted underneath it. Tick-Tock separates a portable core from thin hosts so that it doesn't have to be. It stands on [KDE Plasma](https://kde.org/plasma-desktop/), [KWin](https://invent.kde.org/plasma/kwin), [Qt](https://www.qt.io/) and [KDE Frameworks](https://develop.kde.org/products/frameworks/).

## License

GPL-2.0-or-later. Every file carries an SPDX header or a `REUSE.toml` annotation, and CI checks [REUSE](https://reuse.software/) compliance. The illustrations are plates from the Tick-Tock artbook, under the same license.

<sub>Progress: the release 1 progress page is generated from `docs/PLAN.md` with `node scripts/progress.mjs`.</sub>
