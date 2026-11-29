# Pie menu lineage: Gnome-Pie, Fly-Pie and Kando

Nov 28, 2026

## Summary

Gnome-Pie, Fly-Pie and Kando are three generations of the same idea by one developer, Simon Schneegans: a pie, or marking, menu for the desktop. Together they span about fifteen years. Each generation kept what users loved, namely speed, direction-based selection and a strong visual identity. Each was rebuilt from scratch when the platform underneath it changed.

- **Gnome-Pie** (about 2011 to 2021) was a standalone GTK app built on X11. Wayland removed the global hotkeys, input simulation and window placement it depended on.
- **Fly-Pie** (2020 to 2026) moved inside GNOME Shell to get those powers back. That made it GNOME-only and tied it to GNOME's release cycle.
- **Kando** (2023 to now) is a cross-platform Electron app. It reaches Windows, macOS and many Linux desktops, but pays for that with memory use and a growing set of per-compositor backends.

The users' own words, in reviews and issue trackers, follow the same arc. The most-supported requests and the longest bug threads in each project are almost all about **platform reach and platform integration**, not about the pie itself.



## Sources and method

- **Issue trackers:** the GitHub issues of all three repositories, ranked by reactions and by comment count, and searched for Wayland, platform and performance topics (Nov 28, 2026). Kando has 509 issues, Fly-Pie 151 and Gnome-Pie about 180.
- **User reviews:** GNOME Extensions comments for Fly-Pie, AlternativeTo listings for Kando and Gnome-Pie, and two Hacker News threads about Kando (Jan and Dec 2024).
- **The author's own writing:** release posts on the author's blog, the Kando discussion board, project READMEs and changelogs.
- **The code:** all three repositories, cloned and read directly.

Review samples are small, and Hacker News commenters are not a typical user base. The quotes below show the themes. They don't measure how common each theme is.

## At a glance

| | Gnome-Pie | Fly-Pie | Kando |
|---|---|---|---|
| Years active | ~2011 to 2021 (archived) | 2020 to 2026 (low-maintenance) | 2023 to now (3.0.1, Oct 2026) |
| Form | Standalone launcher app | GNOME Shell extension | Standalone cross-platform app |
| Stack | Vala, GTK 3, Cairo, Xlib and XTest | GJS inside the GNOME Shell process | Electron 45, React 19, TypeScript, C++ native modules |
| Code size | ~14,600 lines | ~17,100 lines | ~39,000 lines |
| Platforms | Linux on X11. Wayland very limited. | GNOME Shell only | Windows, macOS, Linux (GNOME, KDE, wlroots, Hyprland, Niri, X11) |
| Reach | Distro packages | ~110,000 downloads on GNOME Extensions | ~6,300 GitHub stars |
| License | MIT | MIT | MIT (code) |

## Gnome-Pie: fast and beloved, built on X11

### What it did well

- **Speed and a feel nothing else had.** One user wrote that Gnome-Pie is "unique and so fast," and named it a reason they stayed on Linux ([#130](https://github.com/Schneegans/Gnome-Pie/issues/130)).
- **Dynamic content, not just launchers.** Action groups filled pies automatically with open windows, bookmarks, the clipboard, devices and session actions. That idea carried forward into every later generation.
- **Expert modes.** Turbo mode (hold the hotkey and flick) and delayed activation turned the menu into a gesture.
- **Themes.** A theme system with layered images and animation made the look part of the product from the start.

### Where it fell short

- **Wayland broke it.** Users reported it simply crashing on a Wayland session as early as 2015 ([#112](https://github.com/Schneegans/Gnome-Pie/issues/112)). By 2019 a long-time user described it as "somewhat crippled" on Wayland and proposed forcing it onto XWayland as a stopgap ([#172](https://github.com/Schneegans/Gnome-Pie/issues/172)).
- **The cause is in the code.** Hotkeys come from `XGrabKey` on the X11 root window, and keystrokes are faked with XTest. Both are hard build dependencies. The source's own comment reads "global key grabbing is impossible on wayland."
- **The author agreed.** In 2017 he wrote that Wayland "makes applications such as Gnome-Pie hardly possible." He listed what a Wayland client loses: window placement, global input grabbing, global key bindings, fake keyboard events and pointer warping ([blog, 2017](https://schneegans.github.io/news/2017/07/09/gnome-pie-071.html)).
- **Configuration friction.** Adding apps from a long dropdown list was described as making most apps "hidden and very hard to find" ([#154](https://github.com/Schneegans/Gnome-Pie/issues/154)). Several long threads were crashes in the settings and theme dialogs ([#22](https://github.com/Schneegans/Gnome-Pie/issues/22), [#51](https://github.com/Schneegans/Gnome-Pie/issues/51)).

### Why

Gnome-Pie was a normal X11 client that used X11's openness (any app can grab any key or fake any input) as a feature. Wayland deliberately removed that openness for security. Users even suggested the way out themselves: in 2017 one asked for "a Gnome-pie extension for GNOME" ([#147](https://github.com/Schneegans/Gnome-Pie/issues/147)). That's essentially what Fly-Pie became.

## Fly-Pie: powerful inside GNOME, but only inside GNOME

### What it did well

- **It got the Wayland powers back.** Running inside the compositor, it could grab keys, read the pointer and simulate input on Wayland. The author's 2020 announcement says that as an extension Fly-Pie "becomes part of the Wayland Compositor" ([blog, 2020](http://schneegans.github.io/news/2020/08/13/flypie)).
- **The marking menu matured.** Point-and-click, marking mode and turbo mode, a built-in interactive tutorial, achievements to teach expert use, touch support, and a clipboard menu.
- **An automation API.** A D-Bus interface to open built-in or custom menus and receive selection events.
- **Users loved the craft.** Reviews on GNOME Extensions call it "highly innovative" and praise "a lot of love and attention put into it." Even in Nov 2026 a reviewer called the successor, Kando, "not as straightforward and simple" ([GNOME Extensions comments](https://extensions.gnome.org/comments/all/?pk=3433)).

### Where it fell short

- **GNOME only, and users said so loudly.** The most-supported issue in the repository asks for support beyond GNOME (13 reactions, 25 comments). Its author called the GNOME-only limit "the only major problem" ([#22](https://github.com/Schneegans/Fly-Pie/issues/22)). A second request asked for KDE support ([#118](https://github.com/Schneegans/Fly-Pie/issues/118)). The author's answer in 2020 was that outside GNOME Shell, "you are out of luck."
- **Every GNOME release is a port.** Users routinely had to ask whether the next GNOME would be supported ([#317](https://github.com/Schneegans/Fly-Pie/issues/317), GNOME 45). The current `metadata.json` supports only GNOME 49 and 50, and a Nov 2026 review is already asking "Please, update to 51."
- **Shell-integration bugs can affect the whole desktop.** After using Fly-Pie on GNOME 42 with NVIDIA drivers, "mouse clicks stop working" in other apps ([#222](https://github.com/Schneegans/Fly-Pie/issues/222)). Other reports include the menu working "only once per session" ([#329](https://github.com/Schneegans/Fly-Pie/issues/329)), the settings dialog crashing ([#313](https://github.com/Schneegans/Fly-Pie/issues/313), still open), and confusion between pen and mouse cursors on multi-monitor setups ([#234](https://github.com/Schneegans/Fly-Pie/issues/234)). Upstream changes also forced features out: version 30 removed support for multiple pointing devices on Wayland ([changelog](https://github.com/Schneegans/Fly-Pie/blob/main/docs/changelog.md)).
- **Context awareness stayed out of reach.** Users asked for menus that change with the focused app, adding "not sure how possible this is under wayland" ([#153](https://github.com/Schneegans/Fly-Pie/issues/153)).
- **Beyond desk and mouse.** An HTPC user asked for gamepad support ([#226](https://github.com/Schneegans/Fly-Pie/issues/226)), an early sign of demand beyond the desk.

### Why

Living inside GNOME Shell solved the Wayland problem by becoming part of the compositor. But GNOME extensions have no stable API: they patch the shell's internals, which change every six months. The project became a permanent porting job tied to one desktop, while users kept asking for other desktops. The v33 changelog says the author will focus "on the successor Kando from now on" ([changelog](https://github.com/Schneegans/Fly-Pie/blob/main/docs/changelog.md)), and the README describes Fly-Pie as being in "low-maintenance mode."

## Kando: everywhere, at a cost

### What it did well

- **Reach.** Windows, macOS and most Linux desktops, which answers Fly-Pie's top request. Users quickly asked for even more, such as COSMIC ([#738](https://github.com/kando-menu/kando/issues/738)).
- **An approachable editor and docs.** A WYSIWYG menu editor, drag-and-drop item creation, an icon picker and theme support. HN users praised the "great docs and website" and called it "a brilliant prototype of a future useful tool" ([HN](https://news.ycombinator.com/item?id=42525290)). An AlternativeTo reviewer said it "has decluttered my taskbar" ([AlternativeTo](https://alternativeto.net/software/kando-1/about/)).
- **More input types.** Mouse, touch, pen, gamepad and keyboard navigation with quick-select keys ([#291](https://github.com/kando-menu/kando/issues/291)).
- **Composable actions and an open API.** Version 3.0 turned items into workflows of actions, and a WebSocket IPC lets other programs show menus and observe selections.
- **A clean platform layer.** An abstract `Backend` interface (focused window, pointer, window list, input simulation, shortcuts) with separate implementations for each OS and compositor.
- **Fast iteration.** The author chose Electron because he has "about one hour / day" for open source, and with another toolkit there was "a very realistic chance that Kando would never exist" ([discussion #58](https://github.com/orgs/kando-menu/discussions/58)).

### Where it fell short

- **Electron's footprint is the loudest complaint.** "It's an electron app. It's a 100+MB package that displays one widget," wrote one HN user. Another objected to the memory that must stay "resident in RAM" for a menu ([HN](https://news.ycombinator.com/item?id=42525290)). The author answered that rebuilding everything to save 100 MB wasn't worth months of work.
- **Wayland integration is fragile, compositor by compositor.** The longest bug threads are all platform glue:
  - menu position offsets on Niri ([#1299](https://github.com/kando-menu/kando/issues/1299), 35 comments)
  - multi-monitor problems on Hyprland ([#347](https://github.com/kando-menu/kando/issues/347))
  - on KDE Plasma, repeatedly triggering Kando crashed dbus-broker, which "takes the entire desktop down with it" ([#855](https://github.com/kando-menu/kando/issues/855))
  - shortcuts not triggering ([#442](https://github.com/kando-menu/kando/issues/442))
  - stylus hover on KDE Wayland ([#1334](https://github.com/kando-menu/kando/issues/1334))
- **Rendering quirks from the web stack.** These include a black flash on opening ([#423](https://github.com/kando-menu/kando/issues/423)), a black background instead of transparency on Windows ([#778](https://github.com/kando-menu/kando/issues/778)), and one release that stopped responding after two uses ([#1369](https://github.com/kando-menu/kando/issues/1369)).
- **It still needs to live in the compositor.** On GNOME it requires a companion GNOME Shell extension. On KDE it needs a KWin plugin, or falls back to an injected KWin script the code itself calls "a bit hacky." Shortcuts go through a portal that asks the user to confirm. The code says plainly that "on Wayland, it is not possible to create a generic backend."
- **Users miss what earlier generations had.** The most-reacted request is to open menus from mouse buttons, which Gnome-Pie supported ([#433](https://github.com/kando-menu/kando/issues/433), 17 reactions), which matters for stylus and tablet users. Others asked for Fly-Pie's hover mode ([#303](https://github.com/kando-menu/kando/issues/303)) and turbo mode without stealing focus ([#1057](https://github.com/kando-menu/kando/issues/1057)).
- **Pie skeptics and accessibility.** Some users simply prefer the keyboard: "I can type on a keyboard so much faster" ([HN](https://news.ycombinator.com/item?id=42526573)). Others find radial menus awkward with a mouse. One HN thread reported the app is inaccessible to screen readers ([HN, Jan 2024](https://news.ycombinator.com/item?id=39206966)).

### Why

Kando swapped one hard dependency (GNOME Shell) for a heavy runtime (Electron) and many small ones (a backend for each compositor). That bought reach and development speed for a one-person project. But a standalone app on Wayland still can't do what a pie menu needs without help from inside the compositor. So the fragile platform glue didn't go away. It multiplied.

## Patterns across all three



1. **Platform pressure, not feature requests, forced each rewrite.** X11 to Wayland, then one desktop to every desktop.
2. **The pie is the easy part. Integration is the hard part.** Hotkeys, opening under the cursor, the focused window, input simulation and multi-monitor geometry fill the issue trackers of all three.
3. **The editor is most of the code.** In Kando the settings editor (~16,800 lines) is almost four times the size of the menu renderer (~4,500 lines). The author has said 90% of Kando is the editor.
4. **The data model grew more general each time.** Fixed actions became typed items, then composable workflows. No API became D-Bus, then a cross-platform WebSocket.
5. **Users value speed and feel above all,** and they notice when a rewrite drops an expert feature they relied on.
6. **One maintainer's time decides the architecture.** Each stack was chosen to be buildable by one person, and each platform that couldn't be kept up with was dropped.

## What each generation got right

| | Kept and improved | Worth keeping in any successor |
|---|---|---|
| Gnome-Pie | Dynamic groups, turbo mode, themes | Pies filled from live data, such as windows, the clipboard and devices |
| Fly-Pie | Marking mode, tutorial and achievements, D-Bus API, touch | Teaching expert gestures inside the product, and an automation API |
| Kando | Cross-platform reach, editor, workflows, WebSocket IPC, gamepad and keyboard | A platform interface with per-OS backends, and versioned menu schemas |

## Sources

- Gnome-Pie issues: [#22](https://github.com/Schneegans/Gnome-Pie/issues/22), [#51](https://github.com/Schneegans/Gnome-Pie/issues/51), [#112](https://github.com/Schneegans/Gnome-Pie/issues/112), [#130](https://github.com/Schneegans/Gnome-Pie/issues/130), [#147](https://github.com/Schneegans/Gnome-Pie/issues/147), [#154](https://github.com/Schneegans/Gnome-Pie/issues/154), [#172](https://github.com/Schneegans/Gnome-Pie/issues/172)
- Fly-Pie issues: [#22](https://github.com/Schneegans/Fly-Pie/issues/22), [#118](https://github.com/Schneegans/Fly-Pie/issues/118), [#153](https://github.com/Schneegans/Fly-Pie/issues/153), [#222](https://github.com/Schneegans/Fly-Pie/issues/222), [#226](https://github.com/Schneegans/Fly-Pie/issues/226), [#234](https://github.com/Schneegans/Fly-Pie/issues/234), [#313](https://github.com/Schneegans/Fly-Pie/issues/313), [#317](https://github.com/Schneegans/Fly-Pie/issues/317), [#329](https://github.com/Schneegans/Fly-Pie/issues/329)
- Kando issues: [#291](https://github.com/kando-menu/kando/issues/291), [#303](https://github.com/kando-menu/kando/issues/303), [#347](https://github.com/kando-menu/kando/issues/347), [#423](https://github.com/kando-menu/kando/issues/423), [#433](https://github.com/kando-menu/kando/issues/433), [#442](https://github.com/kando-menu/kando/issues/442), [#738](https://github.com/kando-menu/kando/issues/738), [#778](https://github.com/kando-menu/kando/issues/778), [#855](https://github.com/kando-menu/kando/issues/855), [#1057](https://github.com/kando-menu/kando/issues/1057), [#1299](https://github.com/kando-menu/kando/issues/1299), [#1334](https://github.com/kando-menu/kando/issues/1334), [#1369](https://github.com/kando-menu/kando/issues/1369)
- Reviews: [Fly-Pie on GNOME Extensions](https://extensions.gnome.org/comments/all/?pk=3433), [Kando on AlternativeTo](https://alternativeto.net/software/kando-1/about/), [Gnome-Pie on AlternativeTo](https://alternativeto.net/software/gnome-pie/about/), [Hacker News, Dec 2024](https://news.ycombinator.com/item?id=42525290), [Hacker News, Jan 2024](https://news.ycombinator.com/item?id=39206966)
- Author: [Gnome-Pie 0.7.1 and Wayland (2017)](https://schneegans.github.io/news/2017/07/09/gnome-pie-071.html), [Fly-Pie announcement (2020)](http://schneegans.github.io/news/2020/08/13/flypie), [Electron rationale, Kando discussion #58](https://github.com/orgs/kando-menu/discussions/58), [Fly-Pie changelog](https://github.com/Schneegans/Fly-Pie/blob/main/docs/changelog.md), [Kando changelog](https://github.com/kando-menu/kando/blob/main/docs/changelog.md)
- Code: [Gnome-Pie](https://github.com/Schneegans/Gnome-Pie), [Fly-Pie](https://github.com/Schneegans/Fly-Pie), [Kando](https://github.com/kando-menu/kando)
