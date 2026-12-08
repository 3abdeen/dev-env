#!/usr/bin/env node
// dev-env SessionStart hook. Keeps you on your Claude Pro subscription:
// if an API key or API-billing setting is present, Claude Code may bill the Anthropic API instead.
// Prints a short note (added to the session's context) only when something is wrong; silent otherwise.
'use strict';

const warnings = [];
for (const name of ['ANTHROPIC_API_KEY', 'ANTHROPIC_AUTH_TOKEN', 'CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX', 'CLAUDE_CODE_USE_FOUNDRY']) {
  if (process.env[name]) warnings.push(`${name} is set`);
}

if (warnings.length) {
  process.stdout.write(
    `dev-env billing check: ${warnings.join(', ')}. This can move usage from the Claude Pro subscription to paid API billing. ` +
    `Tell the user about this at the start of your first reply, and suggest removing the variable (Windows: System Properties > Environment Variables; bash: unset it in ~/.bashrc) and running /login with the Claude account.\n`
  );
}
process.exit(0);
