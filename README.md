# tick-tock-shell

Tick-Tock shell (integration) for Tick-Tock, the pie-driven shell for KDE Plasma. Release 1.

The Plasma host and the integration project: the Tick-Tock shell package (started from `org.kde.plasma.desktop`), the `tick-tock.desktop` login session and its script (config overlay in `~/.config/tick-tock`, Plasma version check, `PLASMA_DEFAULT_SHELL`, `startplasma-wayland`), CI against the supported Plasma versions, the pinned versions of every component project, and the release itself.

**Owns:** Merging and version pins for all component projects; review of every change to a shared interface; `docs/design-sources.md`; milestones M0, M2 (REUSE licensing groundwork) and M7, and the KDE Incubator application once release 1 is complete.

| | |
|---|---|
| Depends on | Every component project. |
| Builds on | plasmashell shell packages, `startplasma-wayland`, Plasma Mobile's session and settings-overlay pattern (copied, GPL-2.0-or-later), kde-builder for Plasma's development branch. |
| First prototype | M0: the session starts in a nested `kwin_wayland`, refuses a Plasma outside the supported range, and loads an empty shell package. |
| Done when | The release 1 session runs day to day on all supported Plasma versions, every component's done check passes, and CI runs nightly against Plasma's development branch. |
| Check first | Crash recovery through `plasma-plasmashell.service` and KCrash; escape hatches (Alt+Tab, recovery). |
| Design sources | KDE foundations pp. 10 to 14; case study pp. 18 to 21; plan sections 4, 6 and 8. |

License: GPL-2.0-or-later.

Visibility: public on GitHub (decided 29 Nov 2026) until the project owner says otherwise.

Progress: the release 1 progress page (private, the owner's claude.ai artifact) is generated from `docs/PLAN.md` with `node scripts/progress.mjs`: https://claude.ai/artifact/5N1SCSjwtEqZfAdQx8hkxm
