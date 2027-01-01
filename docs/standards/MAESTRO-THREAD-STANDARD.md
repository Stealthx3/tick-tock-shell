# Maestro-Thread Standard (v1.1)

> **Instruction to Claude:** If this file is in a project, organize the work in the **maestro/thread
> format**. One **maestro** session plans, dispatches, answers questions and integrates. **Threads** do
> scoped work in parallel and report back to the maestro. If you were started with a thread kickoff
> prompt (it names a thread ID such as `T02` and its `BRIEF.md`), you are a **thread**: follow §7 and
> nothing in §6. Otherwise you are the **maestro**. If `docs/maestro/THREADS.md` doesn't exist yet, run
> the setup in §3. If it does, run the maestro loop in §6 every session. Nobody has to ask again.

---

## 1. What it is

A hub-and-spoke way to run a project across several Claude sessions and agents at once without them
colliding. The maestro holds the whole picture and talks to the user. Each thread owns one bounded piece
of work, sees only what it needs, and reports in a fixed format. Threads never talk to each other.
Everything between them goes through the maestro.

| Piece | Path (from the maestro root) | Owner | Role |
|---|---|---|---|
| Tool | `scripts/maestro.mjs` | — | Copied **verbatim** from §11. Creates the files, keeps the board, prints status and kickoff prompts. |
| Master file | `docs/maestro/MAESTRO.md` | maestro | Goal, thread map, contracts, integration order, open questions, log. |
| Board | `docs/maestro/THREADS.md` | maestro (via the tool only) | One row per thread: kind, status, dependencies, branch, last update, what it waits on, report entries read. |
| Brief | `docs/maestro/threads/<ID>-<slug>/BRIEF.md` | maestro | What the thread does, its scope, contracts, done-when, standards, usage block, answers. |
| Report | `docs/maestro/threads/<ID>-<slug>/REPORT.md` | that thread | Append-only progress, questions and results. |
| Master plan | `docs/PLAN.md` | maestro | The project plan (Progress Bar Standard §2 format when that standard is present). |

The **maestro root** is the folder the maestro session runs in: the repo root for a single-repo project,
or the workspace folder that holds the repos for a multi-repo project.

Each file has exactly one writer. That rule is what lets several sessions work at the same time without
overwriting each other.

## 2. When to use it

Use threads when the work splits into **two or more workstreams that can progress at the same time**:
several repos or components, a library and its consumers built against an agreed interface, or
independent features in separate parts of a codebase.

Split along these lines:
- **By ownership of files.** No two running threads may change the same paths. If they would, it's
  one thread, or a contract is missing (§4).
- **Along contracts.** Where one thread's output is another's input, write the interface into
  `MAESTRO.md` → *Contracts* first, so both can build against it in parallel.
- **By size.** A session thread is about one to three sessions of work (Token Usage Standard §6 sizes).
  Bigger: split it. Smaller than one session, or a single mechanical step: make it an agent thread (§5)
  or let the maestro do it.

If the whole project is one workstream, tell the user in one line, record it in `MAESTRO.md`, and run it
as a single thread. Never create threads for their own sake.

## 3. Setup (maestro, once per project)

Planning work: run it at high effort (Token Usage Standard §3).

1. **Read what exists:** the brief, `CLAUDE.md`, `docs/PLAN.md` and any per-repo plans.
2. **Draft the thread map:** the threads, what each owns (paths), dependencies, contracts between
   them, integration order, and kind (session or agent, §5).
3. **Get the user's approval of the map** in one `AskUserQuestion` prompt. It decides how the whole
   project runs. Log the decision in `docs/DECISIONS.md` (Repo Structure Standard §6).
4. Copy §11 to `scripts/maestro.mjs` verbatim and run `node scripts/maestro.mjs init` from the maestro
   root. It only creates missing files. If it warns that the maestro root isn't a git repository, tell
   the user. Don't run `git init` there without their OK.
5. Fill `MAESTRO.md` from the approved map.
6. For each thread, run `node scripts/maestro.mjs new <slug> --kind <session|agent> --deps <IDs>`, then
   fill its `BRIEF.md` completely: Workspace, Goal, Scope, Contracts used, Done when, Standards in force,
   Usage block, using the Token Usage Standard §4 usage block and the `Ultracode:` line (§5.1). Then `node scripts/maestro.mjs set <ID> briefed`.
7. Tag master-plan tasks with their thread ID after the task id (`- [ ] **2.3** [T02] Shell renders`),
   so the plan shows who owns what.
8. If `docs/USAGE-PLAN.md` exists, record the concurrency limit (§5), the model and effort for each
   thread kind, and the expected parallel load per 5-hour window.
9. Add one line to `CLAUDE.md`: `Work runs in the maestro/thread format (docs/standards/MAESTRO-THREAD-STANDARD.md). Thread sessions: follow your kickoff prompt and §7.`
10. Commit as `docs(maestro): set up maestro/thread format`. Then launch the threads that are ready
    (§6, step 5).

## 4. Files and ownership

```text
<maestro root>/
├── scripts/maestro.mjs
└── docs/
    ├── PLAN.md  USAGE-PLAN.md  DECISIONS.md      (from other standards; maestro-owned)
    └── maestro/
        ├── MAESTRO.md
        ├── THREADS.md
        └── threads/
            ├── T01-framework-core/
            │   ├── BRIEF.md
            │   └── REPORT.md
            └── T02-frontpage-shell/ …
```

Rules:
- **One writer per file** (table in §1). Threads write only their own `REPORT.md`, and only by
  appending. The maestro changes `THREADS.md` only through `scripts/maestro.mjs`, never by hand.
- **`docs/maestro/` lives only in the maestro's checkout.** Threads working in a worktree or another
  repo read and append there by relative path. Their branches never contain changes under
  `docs/maestro/`. The maestro commits `docs/maestro/` at its checkpoints.
- **Contracts** (APIs, file formats, shared types, ports, component interfaces) live in `MAESTRO.md` →
  *Contracts*. Only the maestro changes them. A thread asks for a change in its report.
- **Briefs are frozen while a thread runs.** The maestro adds to a running thread's brief only in
  *Answers*, dated, newest last. Bigger changes: park the thread, rewrite the brief, re-launch.
- **No machine details in any of these files.** Use paths relative to the maestro root, never
  absolute paths, usernames or host names (PII Redaction Standard §5).

## 5. Threads: IDs, kinds, branches, workspaces

- **ID:** `T01`, `T02`, … in creation order, never reused. **Slug:** kebab-case name of what it owns.
- **Branch:** `claude/t02-<slug>` (a tool branch under Repo Structure Standard §3). Every thread that
  changes files works on its own branch. Only the maestro merges into `main`.
- **Lab role:** the lowercase ID (`t02`). Thread builds and tests go through the lab script with that
  role (`run -r t02 '<command>'`), so parallel threads never share a guest (VM Lab Standard §6).

**Kinds:**

| Kind | What it is | Use for | Workspace |
|---|---|---|---|
| `session` | A separate Claude Code session started with a kickoff prompt | Multi-step work that runs one or more sessions | Its own git worktree, or its own repo when it is the only thread there |
| `agent` | A subagent the maestro spawns and waits on | Bounded, well-specified work that finishes within one maestro session | Its own worktree if it edits files while anything else edits |

A lookup or one-off read isn't a thread. Use an ordinary agent per the Token Usage Standard §4 and give
it no ID.

**Statuses** (set with `node scripts/maestro.mjs set`):

| Status | Meaning |
|---|---|
| `planned` | On the board; brief not complete |
| `briefed` | Brief complete; launch when its dependencies allow |
| `running` | A session or agent is working on it |
| `waiting` | Needs an answer to a question (`--wait` says which); may still work on other in-scope items |
| `blocked` | Can't proceed for another reason: environment, missing dependency, pending contract change |
| `review` | Thread reports done; the maestro is reviewing and integrating (§9) |
| `merged` | Integrated into `main` |
| `parked` | Paused on purpose (reprioritized, or the user said so) |
| `closed` | Ended without a merge (superseded or abandoned); reason in `MAESTRO.md` → *Log* |

**Concurrency:** at most **3 session threads `running` at once** by default. That matches the VM Lab
Standard §8 guest limit, and every thread draws on the same Max plan pool (Token Usage Standard §6).
Going higher needs the user's OK, recorded in `docs/USAGE-PLAN.md`. Size each 5-hour window by counting
all running threads together.

A thread may start before its dependencies merge if it builds only against their contracts. The board's
*ready* list shows threads whose dependencies have all merged.

### 5.1 Ultracode: one step of one thread

Ultracode makes Claude Code write a dynamic workflow, a script that runs many subagents. That is a second
orchestrator beside the maestro, so it is **off everywhere by default**. Use it only for **one step of one
session thread**. (Behavior checked 2026-12-30 against code.claude.com/docs/en/workflows; re-check it when
Claude Code changes.)

**Never** for the maestro, for an agent thread, or for a whole session. Don't use `/effort ultracode`,
`claude --effort ultracode` or `"ultracode": true` in settings: they plan a workflow for every substantive
task and lift the large-run warning and the concurrent subagent limit. If a session has it on, ask the user
to run `/effort ultracode off`.

**Use it when all of these hold:**
- The step is too big for one conversation, or repeats over many items: a codebase-wide audit, a large
  migration, a refactor across many files.
- Its scope and *Done when* are settled. A run can't stop to ask the user anything.
- Ordinary agents (Token Usage Standard §4) or splitting the thread wouldn't do.
- The 5-hour window has room. Count a run as one **L** session (Token Usage Standard §6).

**How it runs:**
1. **The maestro decides.** Every session thread's brief has an `Ultracode:` line in its *Usage block*:
   `off`, or one run with the step, the model tier per stage and the most agents it may use. A thread that
   meets such a step while running asks for it in its report (§8). It never starts one by itself.
2. **The maestro writes the prompt**: one ready-to-paste prompt that starts with `ultracode:` and gives the
   step, the paths in scope, the branch, the lab role, the model tier per stage, the agent limit and what to
   return. Stages with no model named run on the session's model, so name one for each, from the routing
   table. Pin effort with agents defined in `.claude/agents/` (`effort:`).
3. **The user types or pastes it** into that thread's session. The keyword works only in a prompt the user
   enters, in the terminal, an IDE panel or Remote Control. It does nothing in a brief, a scheduled task,
   `claude -p` or a prompt that Claude sends to a session. Batch this ask with the others (§8).
4. **The thread checks the result** against its *Done when*, reports it (`ultracode: <step>, <N> agents` on
   the usage line), and carries on as normal. The keyword covers that one prompt only.

**Limits:**
- **One run at a time** across the whole project.
- **At most 5 agents** unless `docs/USAGE-PLAN.md` gives the reason for more. If the size is unknown, try a
  small slice first, such as one directory.
- **Same boundaries as the thread:** its scope, branch and lab guest. Agents that edit in parallel work in
  isolated copies, and the thread brings their changes together on its branch.
- **Prefer a local terminal session, early in a 5-hour window.** At a usage limit, a run there can wait for
  the reset. In a background or Remote Control session its agents fail, and the run has to be relaunched.
- **It doesn't replace review.** The maestro still does the unanchored review and the lab test (§9).
- **Keep the keyword out of every other prompt**, kickoff prompts included, or put it in backticks. Typed
  plainly, it starts a run.

## 6. The maestro loop (every maestro session)

1. **Orient:** run `node scripts/maestro.mjs status`. Read the handoff note, then the unread entries of
   every report the tool lists.
2. **Answer:** handle the questions in those reports per §8. Batch the user's share into one prompt.
3. **Update the board:** `set` each thread whose report you read to the status its latest entry gives,
   even if unchanged. `set` also marks those entries read. `waiting` and `blocked` need
   `--wait "<what>"`.
4. **Review and integrate** every thread in `review` (§9). Integration review is high effort.
5. **Dispatch:** for each `briefed` thread that can start, within the concurrency limit (§5):
   - **Session thread:** create its workspace (`git worktree add <path> -b <branch>`, or the repo it
     owns). Print the kickoff with `node scripts/maestro.mjs brief <ID> --from <workspace>`. If the
     surface can start a background session or agent in that workspace, launch it there with the model
     and effort from the routing table. Otherwise, ask the user (batched with any other asks) to open
     a Claude Code session in that folder and paste the kickoff.
   - **Agent thread:** spawn it with the kickoff as its brief, the model and effort set on the spawn,
     and a worktree when it edits files in parallel with anything else.
   - Then `set <ID> running`.
   - **Ultracode step due** (§5.1): give the user the prompt for that thread, batched with any other asks.
6. **Work while waiting:** when a decision is pending, move to other planned work (a contract,
   another review, the next brief) and come back to the waiting step when the answer lands. Never do a
   running thread's work yourself (Token Usage Standard §4: don't duplicate).
7. **Checkpoint** (Token Usage Standard §6): tick merged master-plan tasks, refresh the progress page if
   the Progress Bar Standard is present, add journal lines (§10), write the handoff note, and commit
   `docs/maestro/` with the plan.

The maestro is the only session that talks to the user about the project. It also owns
`docs/PLAN.md`, `docs/USAGE-PLAN.md` and `docs/DECISIONS.md`.

## 7. Thread rules (every thread session)

1. **Start:** read your `BRIEF.md`, the standards it lists, and `docs/USAGE-PLAN.md` in the maestro root
   if it exists. Don't read other threads' folders unless your brief says to.
2. **First report:** append an entry with status `running` and your plan for this session, a few lines.
3. **Stay in scope:** change only the paths in *Scope*, only on your branch. Never merge into `main`,
   never push to a remote unless the brief says so, and never edit anything under `docs/maestro/` except
   appending to your own `REPORT.md`. Never edit `docs/PLAN.md`, `docs/USAGE-PLAN.md` or
   `docs/DECISIONS.md`. Report what should change there; the maestro writes it.
4. **Build against contracts.** If a contract is wrong or missing something, put a *contract request*
   in your report. If you can't continue without it, report `blocked`.
5. **Questions:** per §8. Don't ask the user directly; questions go in your report so the maestro can
   batch them. Permission prompts your surface raises on its own are the only exception.
6. **Report** (append to `REPORT.md`, using the entry format at the top of that file):
   - at every checkpoint (Token Usage Standard §6);
   - whenever you have a question or a contract request;
   - when you stop for any reason (limit reached, blocked, out of work);
   - when done.
   Check your brief's *Answers* section each time you report.
7. **Commit** with Conventional Commits on your branch. Run builds and tests only through your lab role
   (§5).
8. **Done** means every *Done when* condition is met, tests pass in your lab guest, and your branch is up
   to date with `main` (rebase or merge `main` in, following the repo's convention). Then report status
   `review` with the evidence: commands run, results, commits.
9. **Out of work while waiting:** end the session with one line naming the question and saying the answer
   will appear in your brief's *Answers*. The maestro or the user resumes the session after that.
10. **Agent threads** return their report as the agent result in the same entry format. The maestro
    appends it to `REPORT.md`.

## 8. Questions and decisions

**In the thread:**
1. Look for the answer first in the brief, the contracts, `docs/DECISIONS.md` and the standards in force.
2. A small, reversible choice inside your scope: decide with a sensible default, record it in the report
   as `questions: … default if unanswered: …`, and carry on (Phone Alerts Standard §5).
3. Anything else (the user's call, irreversible, cross-thread, or a contract change): report it as a
   question with options and your recommended default. Set your report status to `waiting`, keep working
   on anything else unblocked in scope, and come back to it when the answer lands.

**In the maestro:**
1. Answer from the plan, contracts and decisions when you can. Write the answer, dated, into the thread's
   brief → *Answers*. Message a running agent thread directly as well.
2. Questions that belong to the user: collect them from every thread and ask them in **one**
   `AskUserQuestion` prompt (Phone Alerts Standard §5). Also list them under *Open questions* in
   `MAESTRO.md` until answered.
3. Log every user decision in `docs/DECISIONS.md` (Repo Structure Standard §6), then answer each affected
   thread.
4. **Contract changes:** decide, update *Contracts*, log the change in `MAESTRO.md` → *Log*, and add an
   *Answers* entry to every thread that uses that contract.
5. Set each answered thread back to `running`.

## 9. Integration

1. **Check the report:** every *Done when* condition is backed by evidence.
2. **Unanchored review:** spawn a `reviewer` agent with the brief, the contracts and the diff
   (`git diff main...<branch>`), not the thread's own conclusions (Token Usage Standard §4). Findings go
   back as *Answers*, and the thread returns to `running`.
3. **Merge in integration order** (`MAESTRO.md` → *Integration order*), dependencies first, with
   `git merge --no-ff <branch>`. Use a Conventional Commit message ending in the thread ID, e.g.
   `feat(frontpage): render shell from framework components (T02)`.
4. **Test the integrated result** in the lab's main guest. If it fails, revert the merge commit, report
   the failure in the thread's *Answers*, and set it back to `running`.
5. **After a good merge:** `set <ID> merged`. Tick its master-plan tasks. Tell each dependent thread in
   its *Answers* that the dependency merged and to update from `main`. Then clean up:
   - Remove the thread's worktree (`git worktree remove`, which refuses if it has uncommitted changes).
   - Shut down its lab guest (the lab script's `down <role>`).
   - Deleting the branch or destroying the guest needs the user's OK, asked together with other
     questions (VM Lab Standard §8).

## 10. With the other standards

| Standard | In the maestro/thread format |
|---|---|
| Token Usage | The maestro owns `docs/USAGE-PLAN.md`. Every brief carries the Token Usage Standard §4 usage block, filled in for that thread. Session threads are separate sessions, so they read the plan at start. The maestro logs the usage line from each report. Concurrency counts against the same Max plan pool (§5). An ultracode run counts as one L session, and is the only case where the brief lets a session thread run a workflow (§5.1). |
| Repo Structure | Thread branches are `claude/…` tool branches. `docs/maestro/` sits under `docs/`. Only the maestro logs to `docs/DECISIONS.md`, because only the maestro talks to the user. |
| Progress Bar | `docs/PLAN.md` stays the single source. Tasks carry thread tags. A task is ticked when its work is **merged**, by the maestro only. For multi-repo projects, the same rule applies to each repo's plan. |
| Post-Mortem | The maestro adds one journal line (Post-Mortem Standard §3) per thread session from its report, surface `claude-code`, with the thread ID first in `did:` (`did: T02 shell renders`). It adds its own line too. `REPORT.md` files are evidence. |
| VM Lab | One lab role per thread (§5). The 3-guest limit caps concurrency. `destroy` asks first. |
| Phone Alerts | The maestro is the one who asks the user, batched. Threads raise only the permission prompts their surface raises by itself. |
| PII Redaction | The board, briefs and reports are committed files: relative paths only, placeholders from the start. Kickoff prompts may hold a local path; never paste one into a committed file. |

## 11. `scripts/maestro.mjs` (copy verbatim)

```js
#!/usr/bin/env node
// maestro.mjs — Maestro-Thread Standard v1.1. Node >=18, no dependencies. Copy verbatim; run from the maestro root.
// Usage:
//   node scripts/maestro.mjs init                                        create docs/maestro/ (never overwrites)
//   node scripts/maestro.mjs new <slug> [--kind session|agent] [--deps T01,T02] [--title "…"]
//   node scripts/maestro.mjs set <ID> <status> [--wait "what it waits on"]   also marks its report entries read
//   node scripts/maestro.mjs status [--stale DAYS] [--json]              board summary, unread reports, ready threads
//   node scripts/maestro.mjs check                                       exit 1 on structural errors
//   node scripts/maestro.mjs brief <ID> [--from <thread workspace>]      print the kickoff prompt
import fs from 'node:fs';
import path from 'node:path';

const VERSION = '1.1';
const ROOT = process.cwd();
const DIR = path.join(ROOT, 'docs', 'maestro');
const BOARD = path.join(DIR, 'THREADS.md');
const TDIR = path.join(DIR, 'threads');
const STATUSES = ['planned', 'briefed', 'running', 'waiting', 'blocked', 'review', 'merged', 'parked', 'closed'];
const DONE = new Set(['merged', 'closed']);
const ACTIVE = new Set(['running', 'waiting', 'blocked', 'review']);
const KINDS = ['session', 'agent'];
const COLS = ['ID', 'Thread', 'Kind', 'Status', 'Depends on', 'Branch', 'Updated', 'Waiting on', 'Read'];
const MAX_SESSIONS = 3;

const argv = process.argv.slice(2);
const cmd = argv[0];
const flags = {};
const pos = [];
for (let i = 1; i < argv.length; i++) {
  const a = argv[i];
  if (a.startsWith('--')) flags[a.slice(2)] = argv[i + 1] !== undefined && !argv[i + 1].startsWith('--') ? argv[++i] : true;
  else pos.push(a);
}
const flag = (k) => (typeof flags[k] === 'string' ? flags[k] : '');
const die = (msg, code = 2) => { console.error(`maestro: ${msg}`); process.exit(code); };
const rel = (p) => path.relative(ROOT, p) || '.';
const ymd = (d) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
const today = () => ymd(new Date());
const dash = (v) => (v && v !== '—' ? v : '—');
const depsOf = (r) => String(r['Depends on'] || '').split(/[,\s]+/).filter((d) => /^T\d+$/.test(d));
const folder = (r) => path.join(TDIR, `${r.ID}-${r.Thread}`);
const entries = (r) => { const p = path.join(folder(r), 'REPORT.md'); return fs.existsSync(p) ? (fs.readFileSync(p, 'utf8').match(/^## \d{4}-\d{2}-\d{2}/gm) || []).length : 0; };

function readBoard() {
  if (!fs.existsSync(BOARD)) die('no docs/maestro/THREADS.md here; run "node scripts/maestro.mjs init" from the maestro root');
  const rows = [];
  for (const l of fs.readFileSync(BOARD, 'utf8').split('\n')) {
    if (!/^\|\s*T\d+\s*\|/.test(l)) continue;
    const c = l.split('|').slice(1, -1).map((s) => s.trim());
    rows.push(Object.fromEntries(COLS.map((k, i) => [k, c[i] ?? ''])));
  }
  return rows;
}

function writeBoard(rows) {
  const head = `# Threads\n\n_Standard: MAESTRO-THREAD-STANDARD v${VERSION} · written by scripts/maestro.mjs; don't edit by hand_\n\n`;
  const cell = (v) => dash(String(v ?? '').replace(/\|/g, '/').replace(/\s+/g, ' ').trim());
  const table = [`| ${COLS.join(' | ')} |`, `|${COLS.map(() => '---').join('|')}|`, ...rows.map((r) => `| ${COLS.map((k) => cell(r[k])).join(' | ')} |`)];
  fs.mkdirSync(DIR, { recursive: true });
  fs.writeFileSync(BOARD, head + table.join('\n') + '\n');
}

const maestroTemplate = () => `# Maestro
_Standard: MAESTRO-THREAD-STANDARD v${VERSION} · maestro-owned; threads never edit this file_

## Goal
<what done looks like for the whole project; the task list is docs/PLAN.md>

## Thread map
<one line per thread: ID, what it owns (paths or repo), why it is separate. Live status: THREADS.md>

## Contracts
<interfaces between threads: APIs, file formats, shared types, ports, component props. Only the maestro changes these.>

## Integration order
<merge order, dependencies first, and what is tested at each merge>

## Open questions
<questions waiting on the user, batched; remove when answered and logged in docs/DECISIONS.md>

## Log
- ${today()} — set up the maestro/thread format

## Handoff
<if docs/USAGE-PLAN.md exists, the handoff note goes there (Token Usage Standard §6); otherwise the latest 3–5 lines: running threads, waiting questions, next merges>
`;

const briefTemplate = (r, title) => `# ${r.ID} — ${title}
_Standard: MAESTRO-THREAD-STANDARD v${VERSION} · brief, maestro-owned · the thread appends to REPORT.md beside this file_

| Field | Value |
|---|---|
| Kind | ${r.Kind} |
| Branch | ${r.Branch} |
| Workspace | <worktree or repo, relative to the maestro root> |
| Maestro root | <the maestro root, relative to the workspace> |
| Lab role | ${r.ID.toLowerCase()} |
| Depends on | ${dash(r['Depends on'])} |

## Goal
<one paragraph>

## Scope
Change only: <paths>. Never touch: <paths>.

## Contracts used
<the parts of MAESTRO.md → Contracts this thread relies on, quoted>

## Done when
- <testable condition, checked in the lab guest>

## Standards in force
<the standards in docs/standards/ that apply to this thread>

## Usage block
<the Token Usage Standard §4 usage block, filled in for this thread>
Ultracode: off <or: one run for <step> · models: <stage → tier> · at most <N> agents (§5.1)>

## Answers
<dated answers from the maestro, newest last; the thread checks this at every report>
`;

const reportTemplate = (r) => `# ${r.ID} report
_Standard: MAESTRO-THREAD-STANDARD v${VERSION} · thread-owned, append-only, newest entry last_

<!-- Entry format (copy for each report):
## YYYY-MM-DD HH:MM · <running | waiting | blocked | review | parked>
- did: <what changed since the last entry>
- commits: <short shas> on ${r.Branch} | none
- plan: <master-plan task ids now done on the branch> | none
- questions: Q1 <question> · options: <a / b> · default if unanswered: <a> | none
- contract requests: <change and why> | none
- evidence: <commands run in the lab and results; required for review> | none
- next: <next step>
- usage: <model>/<effort> · slides: <none | what and why> · tool candidates: <none | …>
-->
`;

function writeIfMissing(p, text, made) {
  if (fs.existsSync(p)) return;
  fs.mkdirSync(path.dirname(p), { recursive: true });
  fs.writeFileSync(p, text);
  made.push(rel(p));
}

function cmd_init() {
  const made = [];
  fs.mkdirSync(TDIR, { recursive: true });
  writeIfMissing(path.join(DIR, 'MAESTRO.md'), maestroTemplate(), made);
  if (!fs.existsSync(BOARD)) { writeBoard([]); made.push(rel(BOARD)); }
  console.log(made.length ? `init: created ${made.join(', ')}` : 'init: nothing to do; every file exists');
  if (!fs.existsSync(path.join(ROOT, '.git'))) console.log('init: warn: the maestro root is not a git repository; tell the user, and run git init only with their OK');
}

function cmd_new() {
  const slug = pos[0];
  if (!slug || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(slug)) die('new: give a kebab-case slug, e.g. new frontpage-shell');
  const kind = flag('kind') || 'session';
  if (!KINDS.includes(kind)) die(`new: --kind must be ${KINDS.join(' or ')}`);
  const rows = readBoard();
  if (rows.some((r) => r.Thread === slug)) die(`new: a thread named ${slug} already exists`);
  const deps = flag('deps').split(/[,\s]+/).filter(Boolean).map((d) => d.toUpperCase());
  for (const d of deps) if (!rows.some((r) => r.ID === d)) die(`new: unknown dependency ${d}`);
  const n = rows.reduce((m, r) => Math.max(m, parseInt(r.ID.slice(1), 10) || 0), 0) + 1;
  const id = `T${String(n).padStart(2, '0')}`;
  const row = { ID: id, Thread: slug, Kind: kind, Status: 'planned', 'Depends on': deps.join(', '), Branch: `claude/${id.toLowerCase()}-${slug}`, Updated: today(), 'Waiting on': '', Read: '0' };
  const made = [];
  writeIfMissing(path.join(folder(row), 'BRIEF.md'), briefTemplate(row, flag('title') || slug), made);
  writeIfMissing(path.join(folder(row), 'REPORT.md'), reportTemplate(row), made);
  rows.push(row);
  writeBoard(rows);
  console.log(`new: ${id} ${slug} (${kind}, ${row.Branch})${made.length ? ` · created ${made.join(', ')}` : ''}`);
  console.log(`new: fill in the brief, then: node scripts/maestro.mjs set ${id} briefed`);
}

function cmd_set() {
  const id = String(pos[0] || '').toUpperCase();
  const st = pos[1];
  if (!STATUSES.includes(st)) die(`set: status must be one of ${STATUSES.join(', ')}`);
  const rows = readBoard();
  const r = rows.find((x) => x.ID === id);
  if (!r) die(`set: no thread ${id || '(missing ID)'}`);
  if ((st === 'waiting' || st === 'blocked') && !flag('wait')) die(`set: ${st} needs --wait "<what it waits on>"`);
  if (st === 'running') {
    const open = depsOf(r).filter((d) => !DONE.has(rows.find((x) => x.ID === d)?.Status));
    if (open.length) console.log(`set: note: ${id} depends on unmerged ${open.join(', ')}; it must build only against their contracts`);
    const sessions = rows.filter((x) => x.Kind === 'session' && x.Status === 'running' && x.ID !== id).length + (r.Kind === 'session' ? 1 : 0);
    if (sessions > MAX_SESSIONS) console.log(`set: warn: ${sessions} session threads running; more than ${MAX_SESSIONS} needs the user's OK (§5)`);
  }
  const was = r.Status;
  r.Status = st;
  r.Updated = today();
  r['Waiting on'] = st === 'waiting' || st === 'blocked' ? flag('wait') : '';
  r.Read = String(entries(r));
  writeBoard(rows);
  console.log(`set: ${id} ${was} → ${st} · ${r.Read} report entries marked read`);
}

function analyze(rows, staleDays) {
  const errors = [], warns = [], ready = [], fresh = [], open = [];
  const byId = {};
  for (const r of rows) {
    if (byId[r.ID]) errors.push(`duplicate ID ${r.ID}`);
    byId[r.ID] = r;
    if (!STATUSES.includes(r.Status)) errors.push(`${r.ID}: unknown status "${r.Status}"`);
    if (!KINDS.includes(r.Kind)) errors.push(`${r.ID}: kind must be ${KINDS.join(' or ')}`);
    for (const f of ['BRIEF.md', 'REPORT.md']) if (!fs.existsSync(path.join(folder(r), f))) errors.push(`${r.ID}: missing ${rel(path.join(folder(r), f))}`);
    if ((r.Status === 'waiting' || r.Status === 'blocked') && dash(r['Waiting on']) === '—') warns.push(`${r.ID}: ${r.Status} but "Waiting on" is empty`);
  }
  for (const r of rows) for (const d of depsOf(r)) if (!byId[d]) errors.push(`${r.ID}: depends on unknown ${d}`);
  const mark = {};
  const visit = (id, trail) => {
    if (mark[id] === 2) return;
    if (mark[id] === 1) { errors.push(`dependency cycle: ${[...trail.slice(trail.indexOf(id)), id].join(' → ')}`); return; }
    mark[id] = 1;
    for (const d of depsOf(byId[id])) if (byId[d]) visit(d, [...trail, id]);
    mark[id] = 2;
  };
  for (const r of rows) visit(r.ID, []);
  if (fs.existsSync(TDIR)) for (const name of fs.readdirSync(TDIR)) {
    if (fs.statSync(path.join(TDIR, name)).isDirectory() && !rows.some((r) => `${r.ID}-${r.Thread}` === name)) warns.push(`threads/${name} has no row on the board`);
  }
  const now = Date.now();
  for (const r of rows) {
    const updated = Date.parse(`${r.Updated}T00:00:00`);
    if (ACTIVE.has(r.Status) && Number.isFinite(updated) && (now - updated) / 864e5 > staleDays) warns.push(`${r.ID}: ${r.Status} with no board update since ${r.Updated}`);
    if ((r.Status === 'planned' || r.Status === 'briefed') && depsOf(r).every((d) => DONE.has(byId[d]?.Status))) ready.push(r);
    if (r.Status === 'running') { const o = depsOf(r).filter((d) => !DONE.has(byId[d]?.Status)); if (o.length) open.push(`${r.ID} runs ahead of ${o.join(', ')} (contracts only)`); }
    const unread = entries(r) - (parseInt(r.Read, 10) || 0);
    if (unread > 0) fresh.push({ id: r.ID, unread });
  }
  const sessions = rows.filter((r) => r.Kind === 'session' && r.Status === 'running').length;
  if (sessions > MAX_SESSIONS) warns.push(`${sessions} session threads running; more than ${MAX_SESSIONS} needs the user's OK (§5)`);
  return { errors, warns, ready, fresh, open };
}

function cmd_status() {
  const rows = readBoard();
  const a = analyze(rows, parseFloat(flag('stale')) || 3);
  if (flags.json) { console.log(JSON.stringify({ version: VERSION, threads: rows, ...a, ready: a.ready.map((r) => r.ID) }, null, 2)); return a; }
  const counts = STATUSES.map((s) => [s, rows.filter((r) => r.Status === s).length]).filter(([, n]) => n);
  console.log(`maestro: ${rows.length} threads${counts.length ? ' · ' + counts.map(([s, n]) => `${s} ${n}`).join(' · ') : ''}`);
  for (const r of rows.filter((x) => x.Status === 'waiting' || x.Status === 'blocked')) console.log(`  ${r.Status.padEnd(8)} ${r.ID} ${r.Thread}: ${r['Waiting on']} (since ${r.Updated})`);
  for (const r of rows.filter((x) => x.Status === 'review')) console.log(`  review   ${r.ID} ${r.Thread}: integrate per §9`);
  for (const f of a.fresh) console.log(`  report   ${f.id} has ${f.unread} unread report entr${f.unread === 1 ? 'y' : 'ies'}; read, then set its status`);
  for (const r of a.ready) console.log(`  ready    ${r.ID} ${r.Thread} (${r.Status}; dependencies merged)`);
  for (const o of a.open) console.log(`  note     ${o}`);
  for (const w of a.warns) console.log(`  warn     ${w}`);
  for (const e of a.errors) console.log(`  ERROR    ${e}`);
  return a;
}

function cmd_check() {
  const a = analyze(readBoard(), parseFloat(flag('stale')) || 3);
  for (const w of a.warns) console.log(`warn  ${w}`);
  for (const e of a.errors) console.log(`ERROR ${e}`);
  console.log(a.errors.length ? `check: ${a.errors.length} errors` : 'check: OK');
  process.exit(a.errors.length ? 1 : 0);
}

function cmd_brief() {
  const id = String(pos[0] || '').toUpperCase();
  const r = readBoard().find((x) => x.ID === id);
  if (!r) die(`brief: no thread ${id || '(missing ID)'}`);
  const from = flag('from');
  const root = from ? path.relative(path.resolve(from), ROOT) || '.' : ROOT;
  const dir = path.join(root, 'docs', 'maestro', 'threads', `${r.ID}-${r.Thread}`);
  const lines = [
    `You are thread ${r.ID} (${r.Thread}) in a maestro/thread project (MAESTRO-THREAD-STANDARD v${VERSION}).`,
    `Maestro root: ${root}`,
    `1. Read ${path.join(dir, 'BRIEF.md')}, then §7 of docs/standards/MAESTRO-THREAD-STANDARD.md, then the standards your brief lists.`,
    `2. Work only on branch ${r.Branch}, only inside your brief's scope. Run builds and tests through lab role ${r.ID.toLowerCase()}.`,
    `3. Report by appending to ${path.join(dir, 'REPORT.md')} (entry format at the top of that file): now, at every checkpoint, on any question, when you stop and when done.`,
    '4. Never edit anything else under docs/maestro/, or docs/PLAN.md, docs/USAGE-PLAN.md or docs/DECISIONS.md.',
    "5. Check your brief's Answers section every time you report. Questions go in your report, not to the user.",
    '6. Start now: append your first report entry (status running) with your plan for this session.',
  ];
  console.log(lines.join('\n'));
  if (!from) console.error('brief: note: without --from the maestro root is an absolute local path; never paste it into a committed file');
}

const commands = { init: cmd_init, new: cmd_new, set: cmd_set, status: cmd_status, check: cmd_check, brief: cmd_brief };
if (!commands[cmd]) die(`usage: maestro.mjs ${Object.keys(commands).join('|')} … (v${VERSION})`);
commands[cmd]();
```

## 12. Anti-patterns (never)

- Two running threads changing the same paths, or a thread changing paths outside its *Scope*.
- Threads talking to each other or reading each other's reports instead of going through the maestro.
- A thread editing the board, `MAESTRO.md`, another thread's files, `docs/PLAN.md`,
  `docs/USAGE-PLAN.md` or `docs/DECISIONS.md`. A thread committing anything under `docs/maestro/`.
- Hand-editing `THREADS.md`, or a status on the board that no report or maestro action backs.
- Launching a thread without a complete brief: no *Done when*, no *Scope*, or no usage block.
- The maestro doing a running thread's work itself.
- Merging without an unanchored review and a passing test of the integrated result in the lab.
- Ticking master-plan tasks before their work is merged.
- More than 3 session threads running without the user's OK.
- Asking the user one question per thread instead of one batched prompt; a thread asking the user
  directly.
- Stopping all work while one answer is pending when other planned work is unblocked.
- Absolute paths, usernames or machine names in the board, briefs or reports.
- Deleting thread branches or destroying lab guests without the user's OK.
- Creating threads for work that fits in one session.
- Turning ultracode on for a whole session, using it in the maestro or an agent thread, or starting a run the
  brief doesn't name (§5.1).
