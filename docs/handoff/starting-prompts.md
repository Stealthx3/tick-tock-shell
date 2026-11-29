# Starting prompts for Claude Code

Two prompts start development. Use the first one now; it also creates the GitHub repositories. Use the second once the M0 pull requests are merged.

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
