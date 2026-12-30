# Maestro
_Standard: MAESTRO-THREAD-STANDARD v1.1 · maestro-owned; threads never edit this file_

## How this project differs from the standard
Rules the maintainer already agreed win over the standard:
- **Maestro:** the integration session. **Threads:** the component sessions, one job each, archived when the job is done (`docs/USAGE-PLAN.md`, Working rules).
- **Merging:** each component is its own repository. A thread opens a pull request there; the maestro reviews it and queues it (`scripts/queue-pr.sh`). This replaces the local merge in §9. Threads use the repository's own branch names, not `claude/…`.
- **Running at once:** at most four component threads, not three.
- **Reports:** only on starting, a question, a blocker, "ready to queue" and stopping. Details go in the pull request. Each component's `docs/status.md` stays its own record.
- **Writing across checkouts:** a thread may write one file here, its own `REPORT.md`. Everything else in this checkout stays off limits to it.
- **Testing:** the Dell first, then the lab guest, as in `CLAUDE.md`.
- **Public:** this repository is public, so every brief and report is too.
- **Thread sessions** find the standard in this repository's `docs/standards/`.

## Goal
Finish release 1's open exit checks (`docs/PLAN.md`), then the steps between release 1 and release 2.

## Thread map
**Approved by the maintainer, 30 December 2026.** The maestro creates each thread with `node scripts/maestro.mjs new` and writes its brief before launching it.

| Thread | Owns | Starts when | Model, effort |
|---|---|---|---|
| gestures-controllers | `tick-tock-input`: gestures and game controllers (release 1.5) | now | sonnet, medium; matrix changes opus, high |
| builtin-themes | `tick-tock-themes`: the other built-in themes from their artbooks, one at a time | now (work is under way) | sonnet, medium |
| on-screen-keyboard | the on-screen keyboard; its repository is still to be chosen | gestures-controllers is merged | sonnet, medium |
| icetheme-receiver | IceTheme's receiver in `tick-tock-themes`, after builtin-themes so the two never share paths | IceTheme's receiver is ready | sonnet, medium |

Sessions already running keep their current job. Each gets a row and a brief with its next one.

## Contracts
The menu format (`tick-tock-pie-engine/docs/menu-model.md`), the matrix data (`tick-tock-input/docs/matrix-data.md`), the theme format (`tick-tock-themes/docs/theme-format.md`) and the D-Bus interfaces. They change only through a pull request the maestro reviews.

## Integration order
Component pull requests first, then the pins (`scripts/pins-refresh.py`), then the full CI here.

## Open questions
None.

## Log
- 2026-12-30 — set up the maestro/thread format
- 2026-12-30 — the maintainer approved the thread map

## Handoff
See `docs/USAGE-PLAN.md`. Next: check the map against the open sessions, then write the first briefs.
