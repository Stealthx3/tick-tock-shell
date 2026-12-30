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
