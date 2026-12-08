#!/usr/bin/env node
// dev-env self-test. Validates an installed ~/.claude (or the dev-env/claude source) and writes a report.
//   node claude/tests/validate.js [root]     root defaults to ~/.claude
// Every check reports PASS / WARN / FAIL with the evidence. Exit code 1 if any FAIL.
'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');
const { spawnSync } = require('child_process');

const MODELS = new Set(['haiku', 'sonnet', 'opus', 'fable', 'inherit']);
const EXPECTED_ROUTING = { Explore: 'haiku', 'build-test-runner': 'haiku', 'code-reviewer': 'sonnet', architect: 'opus', 'security-reviewer': 'opus' };
const BILLING_VARS = ['ANTHROPIC_API_KEY', 'ANTHROPIC_AUTH_TOKEN', 'CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX', 'CLAUDE_CODE_USE_FOUNDRY'];

function frontmatter(text) {
  const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/.exec(text);
  if (!m) return null;
  const fm = {};
  for (const line of m[1].split(/\r?\n/)) {
    const kv = /^([A-Za-z][\w-]*):\s*(.*)$/.exec(line);
    if (kv) fm[kv[1]] = kv[2].trim().replace(/^["']|["']$/g, '');
  }
  return { fm, body: m[2] };
}

function validate({ root = path.join(os.homedir(), '.claude'), src = path.resolve(__dirname, '..'), report = null } = {}) {
  const results = [];
  const add = (status, area, msg) => results.push({ status, area, msg });
  const exists = (p) => fs.existsSync(p);
  const readJson = (p) => JSON.parse(fs.readFileSync(p, 'utf8'));

  // 1. CLAUDE.md
  const md = path.join(root, 'CLAUDE.md');
  if (!exists(md)) add('FAIL', 'CLAUDE.md', 'missing');
  else {
    const t = fs.readFileSync(md, 'utf8');
    const kb = (Buffer.byteLength(t) / 1024).toFixed(1);
    add(t.length > 12000 ? 'WARN' : 'PASS', 'CLAUDE.md', `${kb} KB (loaded every session; keep it small)`);
    if (root !== src) add(t.includes('dev-env:begin') && t.includes('dev-env:end') ? 'PASS' : 'FAIL', 'CLAUDE.md', 'dev-env managed block present');
  }

  // 2. settings.json
  const sp = path.join(root, 'settings.json');
  let settings = null;
  try { settings = readJson(sp); add('PASS', 'settings.json', 'valid JSON'); }
  catch (e) { add('FAIL', 'settings.json', `not readable/valid: ${e.message}`); }
  if (settings) {
    add(settings.model === 'sonnet' ? 'PASS' : 'WARN', 'routing', `default model = ${settings.model || '(unset: Claude Code default)'}${settings.model === 'sonnet' ? '' : ' (dev-env default is sonnet; yours was kept)'}`);
    const ask = (settings.permissions && settings.permissions.ask) || [];
    for (const rule of ['Bash(git push --force *)', 'Bash(git branch -D *)', 'Bash(dotnet ef database drop *)', 'Bash(dotnet nuget push *)'])
      add(ask.includes(rule) ? 'PASS' : 'FAIL', 'permissions', `ask rule ${rule}`);
    const env = settings.env || {};
    for (const v of BILLING_VARS) if (env[v]) add('FAIL', 'billing', `settings.json env sets ${v} (would bill the API)`);
    if (settings.apiKeyHelper) add('FAIL', 'billing', 'settings.json has apiKeyHelper (API-key billing)');
    // hook commands point at files that exist
    for (const [ev, groups] of Object.entries(settings.hooks || {})) {
      for (const g of groups) for (const h of g.hooks || []) {
        const m = /"\$HOME\/\.claude\/([^"]+)"/.exec(h.command || '');
        if (!m) continue;
        const f = path.join(root, m[1]);
        add(exists(f) ? 'PASS' : 'FAIL', 'hooks', `${ev} → ${m[1]} ${exists(f) ? 'exists' : 'MISSING'}`);
      }
    }
  }

  // 3. agents
  const agentsDir = path.join(root, 'agents');
  const seen = {};
  for (const f of exists(agentsDir) ? fs.readdirSync(agentsDir).filter((n) => n.endsWith('.md')) : []) {
    const parsed = frontmatter(fs.readFileSync(path.join(agentsDir, f), 'utf8'));
    if (!parsed) { add('FAIL', 'agents', `${f}: no frontmatter`); continue; }
    const { fm, body } = parsed;
    const problems = [];
    if (!fm.name) problems.push('name missing'); else if (fm.name.includes(':')) problems.push('name contains ":"');
    if (!fm.description) problems.push('description missing');
    if (fm.model && !MODELS.has(fm.model) && !/^claude-/.test(fm.model)) problems.push(`model "${fm.model}" not a known alias`);
    if (!body.trim()) problems.push('empty prompt');
    add(problems.length ? 'FAIL' : 'PASS', 'agents', `${f}${problems.length ? ': ' + problems.join(', ') : ` (model ${fm.model || 'default'})`}`);
    if (fm.name) seen[fm.name] = fm.model;
  }
  for (const [name, model] of Object.entries(EXPECTED_ROUTING))
    add(seen[name] === model ? 'PASS' : 'FAIL', 'routing', `${name} → ${model}${seen[name] === model ? '' : ` (found ${seen[name] || 'missing'})`}`);

  // 4. skills
  const skillsDir = path.join(root, 'skills');
  let skillCount = 0;
  for (const d of exists(skillsDir) ? fs.readdirSync(skillsDir, { withFileTypes: true }).filter((e) => e.isDirectory()) : []) {
    const f = path.join(skillsDir, d.name, 'SKILL.md');
    if (!exists(f)) continue; // a folder of yours without SKILL.md is not ours to judge
    const parsed = frontmatter(fs.readFileSync(f, 'utf8'));
    const problems = [];
    if (!parsed) problems.push('no frontmatter');
    else {
      const { fm, body } = parsed;
      if (fm.name && fm.name !== d.name) problems.push(`name "${fm.name}" ≠ folder "${d.name}"`);
      if (fm.name && !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(fm.name)) problems.push('name not kebab-case');
      if (!fm.description) problems.push('description missing');
      else if (fm.description.length > 1024) problems.push('description > 1024 chars');
      if (!body.trim()) problems.push('empty body');
    }
    skillCount++;
    add(problems.length ? 'FAIL' : 'PASS', 'skills', `${d.name}${problems.length ? ': ' + problems.join(', ') : ''}`);
  }
  if (!skillCount) add('FAIL', 'skills', 'no skills found');

  // 4b. learnings entries in the dev-env source (they are not installed; skills/CLAUDE.md are)
  const entriesDir = path.join(src, 'learnings', 'entries');
  if (exists(entriesDir)) {
    let bad = 0, n = 0;
    for (const f of fs.readdirSync(entriesDir).filter((x) => x.endsWith('.md'))) {
      n++;
      const parsed = frontmatter(fs.readFileSync(path.join(entriesDir, f), 'utf8'));
      const miss = parsed ? ['date', 'type', 'scope', 'status'].filter((k) => !parsed.fm[k]) : ['frontmatter'];
      if (!/^\d{4}-\d{2}-\d{2}-[a-z0-9-]+\.md$/.test(f)) miss.push('file name not YYYY-MM-DD-slug.md');
      if (miss.length) { bad++; add('FAIL', 'learnings', `${f}: missing ${miss.join(', ')}`); }
    }
    if (!bad) add('PASS', 'learnings', `${n} entries well-formed`);
  }

  // 5. hooks behave (run them for real)
  const guard = path.join(root, 'hooks', 'devenv-guard-bash.js');
  if (exists(guard)) {
    const cases = [
      ['git status', null], ['dotnet build BaseCMS.slnx', null], ['git push origin feature/x', null],
      ['git push --force origin main', 'ask'], ['git push origin main -f', 'ask'], ['git branch -D old', 'ask'],
      ['git reset --hard HEAD~1', 'ask'], ['dotnet ef database drop -f', 'ask'], ['cd src && dotnet ef database update', 'ask'],
      ['sqlcmd -Q "DROP TABLE Cases"', 'ask'], ['npm publish', 'ask'], ['rm -rf /', 'deny'], ['rm -rf ~', 'deny'],
      ['rm -rf bin obj', null],
    ];
    let bad = 0;
    for (const [cmd, want] of cases) {
      const r = spawnSync(process.execPath, [guard], { input: JSON.stringify({ tool_name: 'Bash', tool_input: { command: cmd } }), encoding: 'utf8' });
      let got = null;
      try { got = r.stdout.trim() ? JSON.parse(r.stdout).hookSpecificOutput.permissionDecision : null; } catch { got = 'invalid-output'; }
      if (got !== want || r.status !== 0) { bad++; add('FAIL', 'hooks', `guard "${cmd}" → ${got} (expected ${want || 'allow'}, exit ${r.status})`); }
    }
    if (!bad) add('PASS', 'hooks', `guard: ${cases.length}/${cases.length} cases (allow/ask/deny) correct`);
  } else add('FAIL', 'hooks', 'devenv-guard-bash.js missing');

  const check = path.join(root, 'hooks', 'devenv-session-check.js');
  if (exists(check)) {
    const cleanEnv = { ...process.env }; for (const v of BILLING_VARS) delete cleanEnv[v];
    const quiet = spawnSync(process.execPath, [check], { env: cleanEnv, encoding: 'utf8' });
    const loud = spawnSync(process.execPath, [check], { env: { ...cleanEnv, ANTHROPIC_API_KEY: 'test-not-real' }, encoding: 'utf8' });
    const ok = quiet.status === 0 && !quiet.stdout.trim() && loud.status === 0 && /ANTHROPIC_API_KEY is set/.test(loud.stdout);
    add(ok ? 'PASS' : 'FAIL', 'hooks', 'session billing check: silent when clean, warns when an API key is set');
  }

  // 6. this machine: billing + CLI
  const setVars = BILLING_VARS.filter((v) => process.env[v]);
  add(setVars.length ? 'FAIL' : 'PASS', 'billing', setVars.length ? `environment has ${setVars.join(', ')} — remove it to stay on Claude Pro` : 'no API-key / API-billing variables in this environment');
  const cli = spawnSync('claude', ['--version'], { encoding: 'utf8', shell: process.platform === 'win32' });
  add(cli.status === 0 ? 'PASS' : 'WARN', 'cli', cli.status === 0 ? `Claude Code ${cli.stdout.trim()}` : 'claude CLI not found on PATH (install: see dev-env README)');

  // report
  const fails = results.filter((r) => r.status === 'FAIL').length;
  const warns = results.filter((r) => r.status === 'WARN').length;
  const lines = [
    `# dev-env Claude setup report`, '',
    `- Checked: \`${root}\``, `- Time: ${new Date().toISOString()}`, `- Machine: ${os.platform()} ${os.release()}, node ${process.version}`,
    `- Result: **${fails ? 'FAILED' : 'OK'}** — ${results.length - fails - warns} pass, ${warns} warn, ${fails} fail`, '',
    '| Status | Area | Check |', '|---|---|---|',
    ...results.map((r) => `| ${r.status} | ${r.area} | ${r.msg.replace(/\|/g, '\\|')} |`), '',
  ];
  for (const r of results) if (r.status !== 'PASS') console.log(`  ${r.status} [${r.area}] ${r.msg}`);
  console.log(`  self-test: ${results.length - fails - warns} pass, ${warns} warn, ${fails} fail${report ? ` → ${report}` : ''}`);
  if (report) fs.writeFileSync(report, lines.join('\n'));
  return fails === 0;
}

module.exports = { validate };
if (require.main === module) {
  const root = process.argv[2] || path.join(os.homedir(), '.claude');
  process.exit(validate({ root, report: process.argv[3] || null }) ? 0 : 1);
}
