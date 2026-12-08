#!/usr/bin/env node
// dev-env Claude Code installer — same code on Windows (setup.ps1) and Linux/web (setup.sh). Node only, no packages.
//
//   node claude/install.js            install / update into ~/.claude (or $CLAUDE_CONFIG_DIR)
//   node claude/install.js --check    validate only, change nothing
//   node claude/install.js --dry-run  show what would change
//   node claude/install.js --force    also replace same-named agents/skills/hooks that you wrote yourself (they are backed up)
//
// Safe to run repeatedly. Never deletes your own files:
// - CLAUDE.md: only the block between the dev-env markers is replaced; everything else you wrote stays.
// - settings.json: merged (your keys win, except dev-env's ask/deny rules and hooks, which are added).
// - agents/skills/hooks: dev-env files are tracked in .dev-env-manifest.json; a file you wrote with the same name is skipped unless --force.
// Every file that is changed is copied first to <target>/backups/dev-env-<timestamp>/.
'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');
const { execSync } = require('child_process');

const args = new Set(process.argv.slice(2));
const CHECK = args.has('--check');
const DRY = args.has('--dry-run');
const FORCE = args.has('--force');

const SRC = __dirname;
const TARGET = process.env.CLAUDE_CONFIG_DIR || path.join(os.homedir(), '.claude');
const MANIFEST = path.join(TARGET, '.dev-env-manifest.json');
const BEGIN = '<!-- dev-env:begin (managed by 3abdeen/dev-env — edit there; re-running setup replaces this block) -->';
const END = '<!-- dev-env:end -->';
const STAMP = new Date().toISOString().replace(/[:.]/g, '-');
const BACKUP = path.join(TARGET, 'backups', `dev-env-${STAMP}`);

const log = [];
const say = (s) => { log.push(s); console.log(s); };
let backedUp = 0;

function read(p) { return fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : null; }
function backup(abs) {
  if (!fs.existsSync(abs) || DRY) return;
  const rel = path.relative(TARGET, abs);
  const dst = path.join(BACKUP, rel);
  fs.mkdirSync(path.dirname(dst), { recursive: true });
  fs.copyFileSync(abs, dst);
  backedUp++;
}
function write(abs, content) {
  if (read(abs) === content) return false;
  if (DRY) return true;
  backup(abs);
  fs.mkdirSync(path.dirname(abs), { recursive: true });
  fs.writeFileSync(abs, content);
  return true;
}
function walk(dir) {
  const out = [];
  if (!fs.existsSync(dir)) return out;
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) out.push(...walk(p)); else out.push(p);
  }
  return out;
}
const toPosix = (p) => p.split(path.sep).join('/');

// ---------- CLAUDE.md: managed block ----------
function installClaudeMd() {
  const body = read(path.join(SRC, 'CLAUDE.md')).trim();
  const block = `${BEGIN}\n${body}\n${END}`;
  const dst = path.join(TARGET, 'CLAUDE.md');
  const cur = read(dst);
  let next;
  if (cur === null || cur.trim() === '') next = block + '\n';
  else if (cur.includes(BEGIN) && cur.includes(END)) {
    next = cur.slice(0, cur.indexOf(BEGIN)) + block + cur.slice(cur.indexOf(END) + END.length);
  } else {
    next = block + '\n\n' + cur; // your existing instructions are kept, below the managed block
    say('  CLAUDE.md: kept your existing instructions; added the dev-env block above them');
  }
  if (write(dst, next)) say(`  ${DRY ? 'would update' : 'updated'} CLAUDE.md`);
}

// ---------- settings.json: merge ----------
function union(a = [], b = []) { return [...new Set([...a, ...b])]; }
function installSettings() {
  const ours = JSON.parse(read(path.join(SRC, 'settings.json')));
  const dst = path.join(TARGET, 'settings.json');
  const curRaw = read(dst);
  let cur = {};
  if (curRaw && curRaw.trim()) {
    try { cur = JSON.parse(curRaw); } catch (e) { throw new Error(`~/.claude/settings.json is not valid JSON (${e.message}); fix or move it, then re-run`); }
  }
  const next = { ...ours, ...cur };              // your top-level keys (e.g. your own "model") win
  delete next.$schema; next.$schema = ours.$schema;
  next.permissions = { ...(ours.permissions || {}), ...(cur.permissions || {}) };
  for (const k of ['allow', 'ask', 'deny']) {
    const merged = union(cur.permissions && cur.permissions[k], ours.permissions && ours.permissions[k]);
    if (merged.length) next.permissions[k] = merged;
  }
  // hooks: drop previous dev-env entries (command mentions devenv-), keep yours, add ours
  const isOurs = (h) => /devenv-/.test(h.command || '');
  next.hooks = {};
  const events = union(Object.keys(cur.hooks || {}), Object.keys(ours.hooks || {}));
  for (const ev of events) {
    const mine = (cur.hooks && cur.hooks[ev] || [])
      .map((g) => ({ ...g, hooks: (g.hooks || []).filter((h) => !isOurs(h)) }))
      .filter((g) => g.hooks.length);
    next.hooks[ev] = [...mine, ...((ours.hooks && ours.hooks[ev]) || [])];
  }
  if (write(dst, JSON.stringify(next, null, 2) + '\n')) say(`  ${DRY ? 'would merge' : 'merged'} settings.json`);
}

// ---------- agents / skills / hooks: tracked files ----------
function installTree(manifest) {
  const installed = [];
  for (const sub of ['agents', 'skills', 'hooks']) {
    for (const abs of walk(path.join(SRC, sub))) {
      const rel = toPosix(path.relative(SRC, abs));
      const dst = path.join(TARGET, rel);
      const content = fs.readFileSync(abs, 'utf8');
      const cur = read(dst);
      const wasOurs = manifest.files.includes(rel);
      if (cur !== null && cur !== content && !wasOurs && !FORCE) {
        say(`  SKIPPED ${rel}: a file you wrote has the same name (re-run with --force to replace it; it will be backed up)`);
        continue;
      }
      if (write(dst, content)) say(`  ${DRY ? 'would ' : ''}${cur === null ? 'add' : 'update'} ${rel}`);
      installed.push(rel);
    }
  }
  // remove files dev-env installed before but no longer ships (only if unchanged since we wrote them is not tracked; back up first)
  for (const rel of manifest.files) {
    if (installed.includes(rel)) continue;
    const dst = path.join(TARGET, rel);
    if (fs.existsSync(dst) && !fs.existsSync(path.join(SRC, rel))) {
      if (DRY) { say(`  would remove ${rel} (no longer in dev-env)`); continue; }
      backup(dst); fs.unlinkSync(dst); say(`  removed ${rel} (no longer in dev-env; backed up)`);
    }
  }
  return installed;
}

function gitVersion() {
  try { return execSync('git rev-parse --short HEAD', { cwd: SRC, stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim(); }
  catch { return 'unknown'; }
}

function main() {
  console.log(`dev-env Claude setup → ${TARGET}${DRY ? ' (dry run)' : ''}${CHECK ? ' (check only)' : ''}`);
  if (!CHECK) {
    fs.mkdirSync(TARGET, { recursive: true });
    const manifest = JSON.parse(read(MANIFEST) || '{"files":[]}');
    installClaudeMd();
    installSettings();
    const files = installTree(manifest);
    if (!DRY) fs.writeFileSync(MANIFEST, JSON.stringify({ version: gitVersion(), source: toPosix(path.dirname(SRC)), installedAt: new Date().toISOString(), files }, null, 2) + '\n');
    if (backedUp) say(`  backup of changed files: ${BACKUP}`);
  }
  const { validate } = require('./tests/validate.js');
  // dry run validates the source; --check validates what is installed (or the source if nothing is installed yet)
  const installed = fs.existsSync(MANIFEST);
  const root = DRY || (CHECK && !installed) ? SRC : TARGET;
  const ok = validate({ root, src: SRC, report: root === TARGET ? path.join(TARGET, 'dev-env-report.md') : null });
  process.exit(ok ? 0 : 1);
}

try { main(); } catch (e) { console.error(`dev-env Claude setup FAILED: ${e.message}`); process.exit(1); }
