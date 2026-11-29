# KDE foundations: what to fork, and how to live beside Plasma

Nov 29, 2026

## Summary

Tick-Tock's first host is a KDE Plasma shell package on KWin, with search on KRunner. This document reads the history of the KDE projects that host depends on and answers two questions: should any of them be forked, and how should Tick-Tock's repositories be managed so that it keeps working when a different version of KDE is installed on the same system.

**Fork nothing large.** The history is consistent. KWin, plasma-workspace and libplasma move fast, on a fixed schedule, with a few thousand commits a year from a core of very active maintainers. Every project that forked or bolted onto them from outside has either stalled or broken: KWinFT and its successor Theseus' Ship stopped in 2024, Latte Dock never left Qt 5, Nitrux's NX Desktop was discontinued in 2025, and out-of-tree KWin effects break on every Plasma release. The two shells that have lasted, Plasma Mobile and Plasma Bigscreen, are KDE projects released in lockstep with Plasma, and even Bigscreen fell out of the release for all of Plasma 6.0 to 6.6.

**Copy small pieces, upstream the rest.** A few leaf pieces are worth copying as a starting point rather than forking: the QML of KWin's Overview effect for the window overview, Plasma Mobile's session and settings-overlay pattern, and Milou's result list as a reference for the search overlay. Anything Tick-Tock needs changed inside KWin or plasmashell goes upstream as a merge request, with at most a short-lived patch queue while it is reviewed.

**Split the code by how stable its dependencies are.** The pie engine and renderer depend only on Qt and KDE Frameworks, which keep binary compatibility for a whole major version. A thin Plasma host holds everything that touches Plasma's own libraries and KWin, mostly as QML, versioned and branched to match Plasma releases. Nothing ships as a compiled KWin plugin.

**Run beside the installed Plasma, not instead of it.** Tick-Tock installs as its own login session on the system's Plasma, the way Plasma Mobile and Bigscreen do: the same KWin and plasmashell binaries, a different shell package and a separate settings overlay. It supports a stated range of Plasma versions and refuses to start outside it. A private Plasma in its own prefix is for development only. On devices, Tick-Tock ships as a tested image with Plasma, which is where an image-based system such as KDE Linux and systemd system extensions fit.

**Aim to become a KDE project.** In the long run, joining the Plasma release set, as Plasma Mobile and Bigscreen have, is the only arrangement in which Tick-Tock and Plasma are built, tested and shipped together by every distribution.

## The KDE projects Tick-Tock builds on

Commit counts below are from the GitHub mirrors of each repository, read on 29 November 2026, counting from 1 January 2025 and leaving out the automated translation commits.

| Project | Role for Tick-Tock | First commit | Commits since Jan 2025 | Authors since Jan 2025 | Release set |
|---|---|---|---|---|---|
| KWin | Compositor and window manager; the window overview, tiling, input routing | 1999 | 3,304 | 224 | Plasma |
| plasma-workspace | plasmashell, which loads the Tick-Tock shell package; session startup; notifications and task libraries | 2013 (split from kde-workspace) | 2,126 | 199 | Plasma |
| libplasma | Plasma's QML components, containments and applets, which the Table and widgets use | 2005 | 385 | 50 | Plasma (in Frameworks until 6.0) |
| KRunner | The search engine and runners behind the search overlay | 2014 | 117 | 13 | Frameworks |
| Plasma Mobile | A second shell package on the same plasmashell; the model for a Tick-Tock session | 2014 | 363 | 39 | Plasma |
| Plasma Bigscreen | The TV shell on the same stack; the model for the ten-foot release | 2019 | 274 | 29 | Plasma (again from 6.7) |
| plasma-wayland-protocols | The private Wayland protocols between KWin and the shell | 2014 | not counted | not counted | Separate, versioned |

Three things stand out.

- **The pace is high and steady.** KWin has taken about 2,000 commits a year since 2021, and plasma-workspace about 1,500 to 2,200. A fork would have to absorb that much change to stay current.
- **The work is concentrated.** Since January 2025, two people wrote about 70% of KWin's commits (Vlad Zahorodnii with 1,186 and Xaver Hugl with 1,125). Plasma Mobile and Bigscreen are each led by one main developer, Devin Lin (159 and 162 commits). These are the people whose review a Tick-Tock merge request would need.
- **Plasma releases on a fixed clock.** Plasma 6.0 shipped on 28 February 2024, and feature releases have followed every four months since: 6.1 in June 2024 through 6.8 on 14 October 2026, with 6.9 due on 23 February 2027. Each release gets six bugfix updates. Plasma 6.6 is a long-term release supported until about February 2029 through a commercial partnership, after KDE itself stopped making LTS releases in 2025.

## What the history shows

### Stability lives in Frameworks, not in Plasma

KDE Frameworks keep binary compatibility for their whole lifetime, and the rule is lifted only at a major version change. Plasma's own libraries make no such promise, and KDE has moved libraries out of Frameworks precisely to escape it.

In 2020 a KWin developer described how KWayland, then a Framework, had wrapped unstable Wayland protocols: when the protocol changed, "we can't fix the broken design" because of the API and ABI promises. Among the options offered was moving KWayland into KWin or Plasma. For Plasma 6.0 that is what happened: KWayland, plasma-activities (formerly KActivities) and libplasma (formerly plasma-framework) moved from Frameworks to Plasma and now follow Plasma's version numbers. KRunner stayed a Framework.

For Tick-Tock this draws a clear line. Code that uses only Qt and Frameworks, including KRunner, KConfig, KGlobalAccel and Kirigami, can be built once and keep working across Plasma releases. Code that uses libplasma, libtaskmanager, libnotificationmanager, KWayland or KWin has to follow Plasma.

### KWin's plugin interface breaks on every release

KWin loads effects in two ways. Built-in and third-party C++ effects link against KWin's internal effect classes, which change freely: in November 2023 alone, ahead of Plasma 6, the effects library was merged into KWin's core and its screen and virtual-desktop types were replaced. Third-party C++ effects pay for this on every release:

- **Better Blur** (kwin-effects-forceblur) told users that if it "stops working after a system upgrade," they must rebuild it. It supported one Plasma version at a time and was archived on 20 November 2025.
- **Burn My Windows** animations stopped working with Plasma 6.7.0 in June 2026. A KDE contributor's answer on the forum was that this "is expected like with every major release" and that all plugins should at least be recompiled.
- **Plasma Mobile** avoids the problem only because it is released with Plasma: its build asks for KWin at the same Plasma version it is released with (6.7.90 on the current development branch), because its task switcher has a C++ part.

The second way is the QML and JavaScript scripting interface. Since February 2023 KWin can load a QML scene effect from a package with no compiled code, and KWin scripts, window switchers and decorations load the same way. These packages use a smaller, script-facing API that changes far less often, and a break shows up as a QML error that can be fixed without rebuilding.

KWin also gained a game controller plugin in January 2026, which turns controller input into keyboard and mouse events while no other program uses the device. It was switched off by default in June 2026. Tick-Tock's controller path (the 2-second Guide and Menu holds, and keeping games from seeing buttons while a pie is open) overlaps with it and should be designed with its maintainers rather than around them.

### Shells on plasmashell: Plasma Mobile and Bigscreen

Plasma Mobile and Plasma Bigscreen are the two existing proofs that a different shell can sit on the same KWin and plasmashell. They work the same way, and Tick-Tock can follow them closely:

- **Their own login session.** Plasma Mobile's session script sets a few environment variables, sets `PLASMA_DEFAULT_SHELL=org.kde.plasma.mobileshell`, and runs the ordinary `startplasma-wayland`. Bigscreen has a matching session and can also swap a running desktop session over to the TV shell and back by restarting plasmashell with its environment.
- **Their own settings overlay.** Plasma Mobile adds `~/.config/plasma-mobile` to the front of `XDG_CONFIG_DIRS` and writes its own kwinrc, kdeglobals and ksmserverrc there, so a phone session's KWin settings never overwrite the desktop's. Its environment manager says so in its source: it now writes only to the plasma-mobile copy of kwinrc.
- **Their own KWin pieces, as packages where possible.** Plasma Mobile's task switcher is a KWin effect package with a QML interface and a small C++ part, and its convergent-window behavior is a KWin script.

Bigscreen also shows the risk of falling behind. It was released with Plasma 5.26 and 5.27, then dropped from the Plasma release schedule for Plasma 6 "because it was not ported to Qt 6 in time." It returned only with Plasma 6.7 in June 2026, more than two years later. A shell that cannot keep up with a major transition simply misses releases.

### Forks and out-of-tree shells

| Project | What it did | What happened |
|---|---|---|
| KWinFT, later Theseus' Ship | Forked KWin in April 2020 to move faster on Wayland, "with the hopes of merging it back one day." Renamed Theseus' Ship in February 2024. | It released 6.0, 6.1 and 6.2 in 2024, the 6.1 release absorbing four months of KWin patches at once. Its commits fell from 1,805 in 2022 to 67 in 2024, and the mirror shows no commit after 9 October 2024. KWin is now at 6.8. |
| Trinity Desktop | Forked the whole of KDE 3.5 in 2010 and had to fork Qt 3 as well (TQt). | Still releasing (R14.1.4 in 2025), but only by maintaining an entire desktop and toolkit of its own for fifteen years. |
| NX Desktop (Nitrux) | A desktop built on Plasma's components. | Discontinued on 10 June 2025, citing "an ever-changing landscape" and stretched effort. Nitrux moved to Hyprland, and its login theme broke because it was built from Plasma components. |
| Latte Dock | A KDE-hosted dock that replaced Plasma's panels, built against Plasma's libraries. | Its last real changes, in November 2023, adapted to libplasma, KActivities and KWayland moving from Frameworks to Plasma. It was never ported to Qt 6, stopped working with Plasma 6, and distributions dropped it. Since 2024 it has had only CI and typo commits. |

The pattern is the same each time: whatever sits outside Plasma's release, and depends on the parts of Plasma that carry no stability promise, falls further behind with each release until a major transition ends it.

## Should any KDE project be forked?

| Project | Fork it? | What to do instead |
|---|---|---|
| KWin | No | Use QML scene effects, KWin scripts and the window-switcher package for the window overview and Alt+Tab. Send any compositor changes Tick-Tock needs (input grabs while a pie is open, controller handling) upstream. |
| plasma-workspace (plasmashell) | No | Ship a shell package and a login session, as Plasma Mobile does. |
| libplasma | No | Use its QML components from the shell package; keep compiled code off its C++ API where QML will do. |
| KRunner | No | Use the Framework's `RunnerManager` and `ResultsModel` for the search overlay, and add Tick-Tock's own sources as runners, including out-of-process D-Bus runners on the `org.kde.krunner1` interface. |
| Milou (KRunner's result list) | No, read it | Use its QML as a reference for grouping and keyboard handling; the overlay's look is Tick-Tock's own. |
| KWin's Overview effect | Copy its QML only | Start the window overview from a copy of the Overview effect's QML inside a Tick-Tock QML scene effect, keeping its license and attribution, and leave the C++ effect upstream. |
| Plasma Mobile session and environment manager | Copy the pattern | Reuse the session script and settings-overlay design; the code is small and GPL. |
| Plasma Bigscreen input handler | Study, then contribute | Release 3 (TV) needs the same remote and controller handling; working in Bigscreen's repository may serve both. |

Copied code keeps its original SPDX license headers. The Overview effect's QML, like most of KWin and Plasma Mobile, is GPL-2.0-or-later, so the Plasma host that copies it must be under a GPL-compatible license; the core and renderer, which copy nothing, could have used a more permissive one, but the whole project is GPL-2.0-or-later (decided 29 November). KDE's licensing policy accepts GPL-2.0-or-later and GPL-3.0 for application code and LGPL, MIT and BSD licenses for libraries, so any license Tick-Tock chooses for its own code should be one of these if it is to join KDE later.

## Repository strategy

### Three layers by stability

| Layer | Depends on | Stability of those dependencies | How it ships |
|---|---|---|---|
| **Core**: the menu model, input intents, layout rules and theme format | The C++ standard library, optionally Qt Core | Tick-Tock's own | A library with its own version number, used by every host |
| **Renderer**: the QML pie, controls, Timepiece and overlays | Qt 6, Kirigami and other KDE Frameworks | Binary compatible for all of KF6 | A QML module, built once per Frameworks major version |
| **Plasma host**: the shell package, Table containment, KWin scene effects and scripts, session files, settings overlay | libplasma, plasma-activities, libtaskmanager, libnotificationmanager, KWin's scripting API, plasma-wayland-protocols | Follows Plasma, with no promise between releases | Versioned and branched with Plasma |

The rule that keeps this working is direction: the host may use the renderer and core, the renderer may use the core, and nothing points the other way. CI enforces it by building the core and renderer without any Plasma packages installed.

### Repositories and branches

- **One repository while the project is small**, with `core/`, `renderer/` and `hosts/plasma/` as separate CMake projects, so that the layers can later become separate repositories (for example when the Plasma host joins KDE) without rewriting history.
- **The Plasma host's version follows Plasma's.** Tick-Tock's Plasma host 6.8.x targets Plasma 6.8, as Plasma Mobile and Bigscreen do. Its `master` branch builds against Plasma's development branch, and there is one stable branch per supported Plasma release.
- **The supported range is stated and small:** the current Plasma release, the previous one while distributions catch up, and the long-term release (6.6 until about February 2029). Anything else is unsupported, and the session says so at start.
- **The core and renderer keep their own versions,** with a stable data format for menus and themes, so the Android launcher and later hosts can depend on them without caring about Plasma.

### CI against Plasma as it changes

The surest protection is to notice a break within days of it landing in Plasma, not at release. CI builds and runs the Plasma host nightly against Plasma's development branch, built with kde-builder or taken from KDE Linux's nightly image, and on every change against each supported release. Breakages found on the development branch become bug reports or merge requests upstream while the change is still fresh.

### Patches go upstream

When Tick-Tock needs something changed in KWin, plasmashell or KRunner, the change is written as an upstream merge request first. While it is in review, the host may carry it in a small `patches/` directory, each patch linked to its merge request and dropped when it merges or is refused. A patch that cannot be merged is a sign to redesign the feature, not to start a fork.

## Living beside another version of KDE

### The default: a Tick-Tock session on the installed Plasma

Tick-Tock installs a login session, for example `tick-tock.desktop` in the Wayland sessions folder, next to the normal Plasma session. The session script:

1. adds `~/.config/tick-tock` to the front of `XDG_CONFIG_DIRS`, so Tick-Tock's kwinrc, kdeglobals and shell settings are kept apart from the desktop's;
2. checks the installed KWin and plasmashell versions against the supported range, and stops with a clear message, returning to the login screen, if they fall outside it;
3. sets `PLASMA_DEFAULT_SHELL` to the Tick-Tock shell package and runs the ordinary `startplasma-wayland`.

The person can then pick Plasma or Tick-Tock at login, and both use the same installed KDE. A swap without logging out, as Bigscreen offers, can follow later. Because Tick-Tock brings no copy of KWin or plasmashell, there is nothing to clash with the system's versions, and a distribution builds it against the Plasma it already ships.

### When the installed Plasma is outside the range

This is the case the session check exists for. An older or newer Plasma than Tick-Tock supports is refused at start rather than half working. The person keeps their normal Plasma session, and an update to either Tick-Tock or Plasma brings them back into range. Because the host is mostly QML, a release for a new Plasma version is usually a QML fix and a version bump rather than a rebuild against new binaries.

### A private Plasma in its own prefix: development only

KDE already does this for its own developers: plasma-workspace installs a development session that runs a Plasma built into a separate prefix, copying that build's systemd user units into the runtime directory for the length of the session. Tick-Tock's developers can use the same route to run a newer Plasma than the system has.

It is not a route for users. Only one Plasma session can run per user at a time. The private build shares the user's D-Bus session names, systemd user units, `~/.config` and caches (such as the QML and service caches) with the system Plasma unless each is redirected. System-level parts still come from the system: the login manager, polkit helpers, PAM and KWallet integration, and KWin's process capabilities. Each of these is a place for two KDE versions to disagree.

### Devices: a tested image

For PC handhelds, TVs and phones, which are releases 2 to 4 on the roadmap, Tick-Tock should ship as a tested image together with the Plasma it was built for, rather than as a package dropped onto any Plasma. KDE Linux shows the model: `/usr` is a read-only image updated as a whole, with several images kept for rollback, apps come from Flathub, and `/usr` can be extended with systemd system extensions. A Tick-Tock system extension is matched to the host by the `ID` and `SYSEXT_LEVEL` (or `VERSION_ID`) fields of its release file, so it loads only on the image it was built for, which is the same version rule as the session check, enforced by the system.

### What does not work

- **Flatpak.** A shell cannot run sandboxed, and KWin refuses its privileged protocols (window management, fake input, screen capture) to Flatpak and Snap clients.
- **Plasma 5 beside Plasma 6.** KDE Frameworks 5 and 6 can be installed together, and so can the two plasma-framework versions, but the two Plasma versions cannot. Tick-Tock targets Plasma 6 only.

## Joining KDE

The arrangement that has kept shells alive on this stack is membership: Plasma Mobile and Bigscreen are released with Plasma, translated by KDE's teams, built on KDE's CI, and packaged by distributions alongside the Plasma they were tested with. For Tick-Tock that would mean entering the KDE Incubator, passing KDE Review, choosing a license from KDE's accepted list with REUSE-style SPDX headers on every file, and moving the Plasma host to KDE's GitLab. The core and renderer can stay portable libraries that the Android and later hosts use.

Decided on 29 November: Tick-Tock builds independently, with its component repositories private, until release 1 is complete, then applies to the KDE Incubator. This replaces an earlier plan to apply once the first desktop prototype worked. Joining early brings review from the maintainers who own the code Tick-Tock depends on. Joining later leaves room to change direction quickly. Bigscreen's gap is the warning on either path: once in the release set, Tick-Tock would have to keep pace with Plasma's major transitions or drop out of releases until it caught up.

## Decisions

The plan in this report was approved on 29 November: no forks of the large projects, Tick-Tock as its own login session on the installed Plasma, and the supported range of current, previous and 6.6 long-term releases. Every part of Tick-Tock, the Plasma host, the core and the renderers, is GPL-2.0-or-later, so KDE code can be copied in and changes to the core stay open on every host. Tick-Tock applies to the KDE Incubator once release 1 is complete, and its component repositories stay private until then.

## Open points

- How Tick-Tock's controller handling and KWin's new game controller plugin divide the work.
- Whether the supported range covers the 6.6 long-term release from the start, which matters most for distributions that ship it.
- Whether a live swap between Plasma and Tick-Tock, as Bigscreen offers, is worth building before release 3.

## Sources

Repository history is from the GitHub mirrors of invent.kde.org, cloned on 29 November 2026: [KWin](https://github.com/KDE/kwin), [plasma-workspace](https://github.com/KDE/plasma-workspace), [libplasma](https://github.com/KDE/libplasma), [KRunner](https://github.com/KDE/krunner), [Plasma Mobile](https://github.com/KDE/plasma-mobile), [Plasma Bigscreen](https://github.com/KDE/plasma-bigscreen), [Latte Dock](https://github.com/KDE/latte-dock) and [Theseus' Ship](https://github.com/winft/theseus-ship).

- **Code read:** Plasma Mobile's [session script](https://github.com/KDE/plasma-mobile/blob/master/bin/startplasmamobile.in), [environment manager](https://github.com/KDE/plasma-mobile/blob/master/envmanager/settings.cpp), [task switcher effect](https://github.com/KDE/plasma-mobile/tree/master/kwin/mobiletaskswitcher) and [build file](https://github.com/KDE/plasma-mobile/blob/master/CMakeLists.txt); Bigscreen's [session swap](https://github.com/KDE/plasma-bigscreen/blob/master/bin/plasma-bigscreen-swap-session); plasma-workspace's [development session](https://github.com/KDE/plasma-workspace/tree/master/login-sessions); KWin's [Overview effect](https://github.com/KDE/kwin/tree/master/src/plugins/overview), [QML scene effects](https://github.com/KDE/kwin/blob/master/src/scripting/scriptedquicksceneeffect.cpp), [package loaders](https://github.com/KDE/kwin/tree/master/src/plugins/kpackage) and [game controller plugin](https://github.com/KDE/kwin/tree/master/src/plugins/gamecontroller); KRunner's [D-Bus runner interface](https://github.com/KDE/krunner/blob/master/src/data/org.kde.krunner1.xml).
- **KDE policy and schedules:** [Frameworks policies](https://community.kde.org/Frameworks/Policies), [Plasma 6 schedule](https://community.kde.org/Schedules/Plasma_6), [Plasma 6.0 release notes](https://community.kde.org/Plasma/Plasma_6.0_Release_notes), [Plasma LTS plans, 2025 sprint](https://community.kde.org/Sprints/Plasma/2025/Topics/Plasma_LTS_plans), [KDE licensing policy](https://community.kde.org/Policies/Licensing_Policy), [KDE Incubator](https://community.kde.org/Incubator), [KRunner API](https://api.kde.org/krunner-index.html).
- **Mailing lists:** [Problems in KWayland caused by API and ABI compatibility promises (2020)](https://mail.kde.org/pipermail/plasma-devel/2020-March/112429.html), [Moving plasma-framework and KRunner to the Plasma release set (2021)](https://mail.kde.org/pipermail/plasma-devel/2021-April/119835.html), [Proposal to unify release schedules (2024)](https://mail.kde.org/pipermail/kde-devel/2024-April/002651.html), [Releasing Plasma Bigscreen as part of Plasma 6.7 (2026)](https://mail.kde.org/pipermail/plasma-devel/2026-February/123920.html).
- **Forks and add-ons:** [KWinFT becomes Theseus' Ship (2024)](https://subdiff.pages.dev/blog/2024/kwinft-becomes-theseus-ship), [Theseus Ship 6.1 (Phoronix)](https://www.phoronix.com/news/Theseus-Ship-6.1), [Trinity Desktop Environment](https://en.wikipedia.org/wiki/Trinity_Desktop_Environment), [Trinity 14.1.4 (The Register, 2025)](https://www.theregister.com/2025/05/01/trinity_desktop_14_1_4/), [Farewell NX Desktop and Plasma (Nitrux, 2025)](https://nxos.org/news/news-farewell-nx-desktop-and-plasma/), [Latte Dock after Plasma 6 (KDE bug 485122)](https://bugs.kde.org/show_bug.cgi?id=485122), [Solus deprecating Latte Dock](https://discuss.kde.org/t/solus-os-deprecating-latte-dock/12418), [Better Blur](https://github.com/taj-ny/kwin-effects-forceblur), [Desktop effects after Plasma 6.7.0 (KDE Discuss)](https://discuss.kde.org/t/desktop-effects-no-longer-compatible-after-version-6-7-0/47820).
- **Images and extensions:** [KDE Linux background](https://linux.kde.org/docs/background/), [systemd-sysext](https://www.freedesktop.org/software/systemd/man/latest/systemd-sysext.html).
