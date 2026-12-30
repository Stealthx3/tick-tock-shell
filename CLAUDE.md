# tick-tock-shell

Tick-Tock shell (integration): The Plasma host and the integration project: the Tick-Tock shell package (started from `org.kde.plasma.desktop`), the `tick-tock.desktop` login session and its script (config overlay in `~/.config/tick-tock`, Plasma version check, `PLASMA_DEFAULT_SHELL`, `startplasma-wayland`), CI against the supported Plasma versions, the pinned versions of every component project, and the release itself.

Scope, dependencies, prototype and done check are in `README.md`. Design sources: KDE foundations pp. 10 to 14; case study pp. 18 to 21; plan sections 4, 6 and 8.

## Standing rules (every Tick-Tock repository)

- **Design comes from the design documents, not from code sessions.** The artbook (edition 5.9 or later), the motion studies, the device and input matrix and the shell settings list are the source of truth; copies and their index are in `docs/design/` and `docs/design-sources.md` of `tick-tock-shell`. A question they do not answer is raised to the project and routed to the owning document, never settled in code. Use a clearly marked placeholder while waiting.
- **Layers and direction.** Core code depends only on the C++ standard library and optionally Qt Core; renderer code on Qt 6 and KDE Frameworks; Plasma host code on Plasma's libraries and KWin scripting. Dependencies point host to renderer to core, never back (KDE foundations, p. 10).
- **No forks** of KWin, plasma-workspace, libplasma or KRunner, and **no compiled KWin plugins**. Changes needed upstream go as KDE merge requests first; a temporary patch sits in `patches/`, linked to its request (KDE foundations, pp. 9 and 11). The one known exception is the hook that opens the window pie in place of KWin's title bar menu (case study, p. 44).
- **Wayland only**, Plasma 6; supported range is the current and previous Plasma releases plus 6.6 LTS (KDE foundations, p. 12). No XEmbed (artbook rule 4.16). Never packaged as a Flatpak (KDE foundations, p. 13).
- **License GPL-2.0-or-later** for every file, with REUSE-style SPDX headers; copied KDE code keeps its own headers (KDE foundations, pp. 14 and 15).
- **QML first, C++ when measured.** Test in a nested `kwin_wayland` session (`--virtual` headless in CI); unit tests, QML tests and selenium-webdriver-at-spi end-to-end tests (case study, pp. 73 and 74).
- **Shared interfaces** (menu model and data format, theme format, matrix data) change only through a pull request reviewed by `tick-tock-shell`, the integration project.
- **Every Tick-Tock repository is public on GitHub** until Stealthx3 says otherwise. Never change a repository's visibility without Stealthx3's instruction. Never commit secrets: no tokens, keys, passwords, personal paths or account details; CI secrets live only in GitHub's secret store.
- Work on a branch, open a pull request, keep this repository's `docs/status.md` current (status, open points, interface needs).
- **Pull requests go through the integration session.** Never merge your own pull request. When one is open, message the integration session (`tick-tock-shell`) with its link and a short summary; it reviews it, sets it to merge once the required checks on `main` pass, and tells you to continue. No human review is needed.
- **Stay in your own checkout.** Never `git checkout`, `git pull` or write files in another project's working tree: another session may be working there. Read other projects with `git fetch` and `git show origin/<branch>:<path>`, or `gh`.
- The full plan: `docs/design/r1-development-plan.md` in `tick-tock-shell` (approved 29 Nov 2026).

## Start of every session

1. Read `README.md` and `docs/status.md` of this project.
2. Read this component's subsection of section 5 of the plan, and the artbook rules it cites (`artbook-rules.md`).
3. Check `docs/status.md` of the projects this one depends on for interface changes.
4. Before ending, update `docs/status.md`: what was done, what is next, open points, interface needs.

## Build and test

Set at milestone M0 (plan sections 4, 7 and 8). One build covers the whole shell: `CMakeLists.txt` pulls every component project with CMake `FetchContent` at the commit pinned in `version-pins.txt` (only this project moves pins), then builds this project's Plasma host (the session in `session/`, the shell package in `shell/`).

Requirements: CMake 3.24, ECM and KDE Frameworks 6.13 (Package), Qt 6.8 (Core, Qml, Quick); for the host also Plasma 6 (KWin, plasma-workspace, plasma-desktop, libplasma, layer-shell-qt, plasma-wayland-protocols). `ci/install-deps.sh <arch|ubuntu|debian> <plasma-free|plasma>` installs them.

```sh
cmake -S . -B build -G Ninja -DBUILD_TESTING=ON        # add -DTICKTOCK_BUILD_HOST=OFF for the Plasma-free build
cmake --build build
ctest --test-dir build --output-on-failure             # -LE e2e skips the nested-session test
# Against local checkouts instead of the pins (folder holding tick-tock-pie-engine, ...):
cmake -S . -B build -G Ninja -DBUILD_TESTING=ON -DTICKTOCK_LOCAL_SOURCES=..
# Run the shell in a nested KWin (a window on the running desktop; never the desktop itself):
scripts/nested-session.sh --data build/share            # --virtual for headless; --help for options
# The session's version check alone, against the installed Plasma:
build/session/tick-tock-session --check
```

- Tests: every component's placeholder test; `tick-tock-shell.integration.cores` (all ten cores linked into one binary); `...integration.qml-modules` (every QML module loads); `...session.version-check` (the script's range check with stand-in binaries); `...session.installed-plasma` (the check against this machine's real KWin and plasmashell; with `TICKTOCK_EXPECT_PLASMA=in-range|out-of-range` it must match); `...e2e.nested-shell-package` (in `kwin_wayland --virtual`, plasmashell loads `org.ticktock.desktop` with no panels).
- In the lab (workstation): `scripts/lab.sh run 'scripts/in-container.sh <arch-plasma-free|arch-plasma|ubuntu-plasma> tick-tock-shell sh -c "cmake -S . -B build-lab/<name> -G Ninja -DBUILD_TESTING=ON -DTICKTOCK_LOCAL_SOURCES=/src && cmake --build build-lab/<name> && ctest --test-dir build-lab/<name>"'` after `scripts/lab.sh push` in each component project. Debian's own Plasma 6.3 in the guest is the out-of-range Plasma.
- CI (`.github/workflows/ci.yml`): `plasma-free` (every core and renderer with no Plasma installed, then every exported package found after install) and `plasma` on Arch Linux (current release), Ubuntu 26.04 (6.6 LTS) and Debian 13 (Plasma 6.3, which the check must refuse). `nightly.yml` is a documented stub for Plasma's development branch. `reuse.yml` runs REUSE lint.
- Install: `cmake --install build` puts `tick-tock-session` in the bin folder, `tick-tock.desktop` in `share/wayland-sessions`, the range file in `share/tick-tock/supported-plasma.conf` and the shell package in `share/plasma/shells/org.ticktock.desktop`. Installing into `/usr` and logging in is a test for the Linux machine (`docs/status.md`, checklist).

## Workstation standards

The masters are in `tick-tock-shell/docs/standards/`; their scripts are copied verbatim into `scripts/` and are never edited per project.

- **Testing (Dell first; VM-LAB-STANDARD as fallback):** test on the Dell (`SSH_AUTH_SOCK= ssh ticktock-dell`, outside the sandbox) whenever it is reachable (the maintainer, 2026-12-04): build in `~/tt-work/<project>` with `CMAKE_BUILD_PARALLEL_LEVEL=2`, in nested or headless KWin only, and never touch its `/usr` install or the maintainer's session (only the integration session rebuilds it). When the Dell is unreachable, use the lab guest through `scripts/lab.sh` (see `tick-tock-shell/docs/LAB.md`). Cloud sessions run the build commands directly.
- **PII (PII-REDACTION-STANDARD):** nothing may identify the maintainer or their machines. Commit as the public identity in `.pii-redaction.json`; after a fresh clone run `node scripts/pii-scan.mjs install-hooks`. Scan with `node scripts/pii-scan.mjs scan` before every push or publish.
- **Phone alerts (PHONE-ALERTS-STANDARD):** hooks are installed in `.claude/settings.json`; check with `node scripts/phone-alerts.mjs check`.
- **Usage (TOKEN-USAGE-OPTIMIZATION-STANDARD):** read `docs/USAGE-PLAN.md` (routing, agents in `.claude/agents/`, tools, pacing, latest handoff) at the start of every session; brief every thread and agent with its usage block; log slides and new tools there.
- **Threads (MAESTRO-THREAD-STANDARD):** this integration session is the maestro; `node scripts/maestro.mjs status` shows the board. Read `docs/maestro/MAESTRO.md` first: it lists where this project's own rules win. Ultracode is off unless a thread's brief names a step (§5.1). Thread sessions follow their kickoff prompt and §7.
- **Progress (PROGRESS-BAR-STANDARD):** the release 1 progress page is generated from `docs/PLAN.md`: tick the box in the same commit as the work, run `node scripts/progress.mjs`, and republish `docs/progress/index.html` to the same artifact, https://claude.ai/artifact/5N1SCSjwtEqZfAdQx8hkxm (stored in `progress.config.json`; private to the owner). Only this integration session ticks it.
