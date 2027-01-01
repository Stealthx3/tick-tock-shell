# Usage Plan — Tick-Tock (all eleven projects)
_Standard: TOKEN-USAGE-OPTIMIZATION-STANDARD v1.3 (`docs/standards/`) · Created 2026-12-03_
_Plan: Claude Max · weekly reset Wednesday 9pm America/Los_Angeles · project share of weekly limit ≈80%_

One plan for the whole project: the integration session (`tick-tock-shell`) owns it, and every component
thread reads it at session start (each component's `CLAUDE.md` points here). Threads don't edit it; they
report slides, escalations and tool candidates to the integration session, which logs them.

## Routing (A)
Project default effort (`.claude/settings.json` → `effortLevel` in every repository): medium
| Task type | Tier | Effort | Why |
|---|---|---|---|
| Integration: routing decisions, PR review, interface calls | opus | high | cross-project calls are expensive to reverse |
| Design questions for the maintainer, plan revisions | opus | high | planning and evaluation |
| Component feature work to an agreed design or decision | sonnet | medium | executing the plan |
| Shared-interface changes (menu format, matrix, theme format, D-Bus APIs) | opus | high | every consumer depends on them |
| Hard debugging (CI-only failures, Qt/KWin version differences, crashes) | opus | high | root cause analysis |
| Tests and docs for built work, status updates | sonnet | medium | routine |
| Rebases, conflict merges in docs/status.md, kcfg installs, pin bumps | haiku | low | mechanical |
| Lab runs and CI-log triage (failures only) | haiku | low | run and report |
| PII scan, PR queueing, pin refresh, open-PR survey | script | — | see Tools |

## Agents (B)
Defined in `.claude/agents/` of every repository, with the usage block's standing lines in each body.
| Agent | Model | Effort | Tools | Used for |
|---|---|---|---|---|
| scout | haiku | low | Read, Grep, Glob | find where something is defined or used; conclusion only |
| runner | haiku | low | Bash | run a lab build or test, return failures only |
| implementer | sonnet | medium | Read, Edit, Write, Bash | scoped edits to named files |
| reviewer | opus | high | Read, Grep, Glob | unanchored review of a diff against its stated requirements |

Component threads are sessions, not agents (one per job, see Working rules): their model and effort follow the routing table
(feature work: sonnet/medium; a thread doing interface or debugging work slides per §3.1). The integration
session sets them when it starts or resumes a thread, and passes the §4.1 usage block in every brief.

## Tools (C)
| Tool | Path | Scope | Replaces |
|---|---|---|---|
| pii-scan | scripts/pii-scan.mjs | shared (PII standard) | reading diffs for personal data |
| progress | scripts/progress.mjs | shared (progress standard) | hand-editing the progress page |
| lab | scripts/lab.sh, scripts/in-container.sh | shared (VM lab standard) | ad-hoc VM and container commands |
| maestro | scripts/maestro.mjs | shared (maestro/thread standard) | keeping track of component threads by hand |
| queue-pr | scripts/queue-pr.sh | project | scanning a PR's diff for personal data and queuing its auto-merge (done 100+ times on 2026-12-01/02) |
| open-prs | scripts/open-prs.sh | project | listing every repository's open PRs and their state |
| pins-refresh | scripts/pins-refresh.py | project | moving every pin in version-pins.txt to its repository's main |
| dell-test | scripts/dell-test.sh | project | syncing a branch to the Dell, building it against the live build and reporting ctest counts and failures |
| merge-main | scripts/merge-main.sh | project | merging origin/main into a feature branch and union-merging docs/status.md |
| watch-checks | scripts/watch-checks.sh | project | waiting for PRs to merge or pass; stops at the first failed check and prints its failure lines |
| trial | scripts/trial.sh | project | the daily trial of every component's main through the full CI |
Candidates to watch: Dell rebuild-and-report (`ssh ticktock-dell ~/ticktock-lab/rebuild-live.sh` plus the commit list); CI failure triage across a shell run's jobs (failed tests and their FAIL lines only).

## Pacing (D)
One session per 5-hour window (§6.1); checkpoint at about 80% of the window (handoff note below, PRs pushed);
no back-to-back L sessions; Heavy and high-effort sessions early in the week (after the Wednesday reset).
Every thread draws on the same plan limits: the integration session counts active threads when sizing a
window, and keeps at most four component threads working at once.
| Session | Covers | Size | Checkpoint |
|---|---|---|---|
| 1 | Merge the open PRs; answer the Table launcher and overview accessibility questions | M | PRs queued, decisions recorded |
| 2 | Settings modules (6.3/6.4) and home-pie edit mode | L (sonnet) | 6.4 check run |
| 3 | Shell hardening 7.2–7.4 (crash recovery, CI 6.7/nightly, packaging) | L | plan ticked |
| 4 | Accessibility follow-ups (7.1), plate comparison (7.5) | M | plan ticked |
| 5 | Release 1 exit check (7.6) on the Dell | M (opus) | done-when checks recorded |

## Working rules (from 2026-12-16)
Agreed with the maintainer after an audit of the threads. About three quarters of the usage since 12-13 was
threads rereading their own history, at almost half a million tokens a step on average.
1. **A fresh thread for a new job.** Component threads are no longer kept forever: a thread is archived when
   its job is done, and the next job in that repository starts a new one from a short brief, `CLAUDE.md` and
   `docs/status.md`. Long threads are replaced when a package is out. What the next one needs to know belongs
   in the repository's docs, not in a thread's memory.
2. **Stop at the first failed check.** Whoever waits for a PR uses `scripts/watch-checks.sh`.
3. **A trial of everything every day** with `scripts/trial.sh`, not only before a package. Skipped while a
   round's own pins PR is in CI.
4. **The Dell only for what needs it:** the GPU, latency, smoothness, real input and Ubuntu 26.10. Builds and
   tests without graphics run in a local podman image on the workstation, as
   `nice -n 19 ionice -c3 podman run --cpus=8 ...`, so that the maintainer doesn't notice. Nothing visible or
   audible in the workstation's session, and no sudo.
5. **Small packages.** A round's contents are fixed when it starts; later work goes into the next round. Only
   a fix for a fault in the round itself may join.
6. **One message per finished piece.** To the integration session: "ready to queue" with the link, a question,
   or a blocker. No progress reports, and nothing twice; details go into the PR or the notes folder.

## Context (E)
- Never read by default: `build*/`, `_deps/`, `out/`, `*.png`/`*.jpg`/PDFs (look at a contact sheet instead), `docs/design/artbook-ed*.txt` whole (search it), lockfiles, CI logs whole (grep FAIL/error lines).
- On-demand docs: `docs/design/*` (search first), `docs/standards/*`, each component's `docs/status.md` sections.
- CLAUDE.md line budget: 60. Components were 62–65 lines on 2026-12-03; each thread trims its own at its next session.
- Briefs to threads carry only the files and facts the task needs, plus the usage block.

## Log
- 2026-12-03 — plan created. Weekly reset taken from Settings > Usage (Wednesday 9pm Pacific). This supersedes the 2026-12-01 instruction to ignore the weekly limit; pace to ≈80% of it.
- 2026-12-03 — threads had run on opus/high throughout; feature work re-routed to sonnet/medium from the next resume.
- 2026-12-03 — new tools: queue-pr.sh, open-prs.sh, pins-refresh.py (repeated integration steps).
- 2026-12-16 — working rules added after the thread audit; controls, pie-engine, windows, input, progress-page and upstream-filings threads archived.
- 2026-12-30 — Maestro-Thread Standard v1.1 added (the maintainer). The limit stays at four component threads. An ultracode run counts as one L session, one at a time, at most 5 agents unless a reason is logged here.

## Handoff
Development paused 2026-12-03. 15 open PRs to scan and queue (`scripts/open-prs.sh`). Waiting on the
maintainer: right-click on a Table launcher (three options), the overview's screen-reader proposal
(windows thread), trusting tick-tock-shell for the hardening thread, and invent.kde.org mirroring.
Weekly limit was exhausted on 2026-12-02 by two threads; resume after the Wednesday reset.
