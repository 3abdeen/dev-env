#!/usr/bin/env node
// dev-env PreToolUse hook (Bash). Second line of defence behind settings.json "ask" rules:
// catches dangerous commands in any form (flags in other positions, chained with && or ;).
// deny = never run; ask = the user must approve. Anything else passes through untouched.
'use strict';

const RULES = [
  // [decision, regex, reason]
  ['deny', /\brm\s+-[a-z]*r[a-z]*f?[a-z]*\s+(\/|~|\$HOME|\/c\/?|[a-z]:[\\/]?)(\s|$)/i, 'recursive delete of a root or home directory'],
  ['deny', /\bformat\s+[a-z]:/i, 'disk format'],
  ['ask', /\bgit\s+push\b[^|;&]*\s(--force(-with-lease)?|-f)\b/, 'force push rewrites remote history'],
  ['ask', /\bgit\s+push\b[^|;&]*\s(--delete|-d)\s/, 'deletes a remote branch'],
  ['ask', /\bgit\s+push\b[^|;&]*\s:[^\s]+/, 'deletes a remote branch'],
  ['ask', /\bgit\s+branch\s+(-D|--delete|-d)\b/, 'deletes a branch'],
  ['ask', /\bgit\s+reset\s+--hard\b/, 'discards uncommitted work'],
  ['ask', /\bgit\s+clean\s+-[a-z]*f/, 'deletes untracked files'],
  ['ask', /\bgit\s+(checkout|restore)\s+(--\s+)?\.(\s|$)/, 'discards all local changes'],
  ['ask', /\bdotnet\s+ef\s+database\s+drop\b/, 'drops a database'],
  ['ask', /\bdotnet\s+ef\s+database\s+update\b/, 'applies migrations to a database'],
  ['ask', /\bdotnet\s+ef\s+migrations\s+remove\b/, 'removes a migration'],
  ['ask', /\b(DROP\s+(DATABASE|TABLE|SCHEMA)|TRUNCATE\s+TABLE)\b/i, 'destructive SQL'],
  ['ask', /\bDELETE\s+FROM\s+\S+\s*(;|$|")/i, 'DELETE without WHERE'],
  ['ask', /\b(dotnet\s+nuget\s+push|npm\s+publish|docker\s+push)\b/, 'publishes a package or image'],
  ['ask', /\bdocker\s+(volume\s+rm|system\s+prune|compose\s+down\s+[^|;&]*-v)\b/, 'deletes Docker data volumes'],
  ['ask', /\b(kubectl|helm)\s+(delete|uninstall)\b/, 'deletes cluster resources'],
  ['ask', /(prod|production)[^\s]*\s*(deploy|release)|\b(deploy|release)\b[^|;&]*\b(prod|production)\b/i, 'production deployment'],
];

function decide(command) {
  for (const [decision, re, reason] of RULES) if (re.test(command)) return { decision, reason };
  return null;
}

function main(raw) {
  let input = {};
  try { input = JSON.parse(raw || '{}'); } catch { return 0; } // never break the session on bad input
  const command = String((input.tool_input && input.tool_input.command) || '');
  const hit = decide(command);
  if (!hit) return 0;
  process.stdout.write(JSON.stringify({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: hit.decision,
      permissionDecisionReason: `dev-env guard: ${hit.reason}. ${hit.decision === 'deny' ? 'Blocked.' : 'Needs explicit user approval.'}`,
    },
  }));
  return 0;
}

if (require.main === module) {
  let data = '';
  process.stdin.setEncoding('utf8');
  process.stdin.on('data', (c) => (data += c));
  process.stdin.on('end', () => process.exit(main(data)));
} else {
  module.exports = { decide };
}
