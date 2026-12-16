#!/usr/bin/env bash
# dev-env — copy the BaseMVS template (v3) into a new app and rename it.
#
#   bash new-project.sh <template-clone> <target-dir> <AppName> [ref]
#
# <template-clone>  a git clone of 3abdeen/BaseMVS (any branch checked out; only committed files of <ref> are copied)
# <target-dir>      new folder for the app (must not exist, or be empty)
# <AppName>         PascalCase, letters and digits, e.g. Acme or ClinicHub
# [ref]             template branch, tag or commit to copy; default Development (v3 lives there until it is merged into master)
#
# What it does:
#   1. exports <ref> with `git archive` (tracked files only: no .git, bin, obj, local config)
#   2. removes template-only files: Docs/archive, Docs/Knowledge, the template v3 plan and its build scripts
#   3. renames BaseMVS / basemvs / BASEMVS to AppName / appname / APPNAME in file contents and paths
#      (solution, test projects, analyzers, test env var, test container, database names, JWT issuer/audience, docs);
#      project names and namespaces Domain / Application / Infrastructure / API / Shared stay as they are;
#      the decision log keeps the template's history as written
#   4. starts the app's own memory: new STATE.md and roadmap, known issues without the template's resolved archive,
#      a decision-log entry naming the template commit
#   5. checks that no BaseMVS name is left (before step 4), and lists the lines that still describe the template, for you to rewrite
# It does not run git init, build, or touch any secret. Works in Linux, macOS bash 4+ and Git Bash on Windows.
set -euo pipefail

die() { echo "new-project: $*" >&2; exit 1; }

[ $# -ge 3 ] || die "usage: bash new-project.sh <template-clone> <target-dir> <AppName> [ref]"
template=$1 target=$2 app=$3 ref=${4:-Development}

[[ $app =~ ^[A-Z][A-Za-z0-9]*$ ]] || die "AppName must start with a capital letter and use only letters and digits (got '$app')"
case "$app" in BaseMVS|Domain|Application|Infrastructure|API|Shared|Kernel) die "'$app' is a template or project name, pick another" ;; esac
git -C "$template" rev-parse --verify -q "$ref^{commit}" >/dev/null || die "'$ref' is not a branch, tag or commit in $template (fetch it first)"
git -C "$template" cat-file -e "$ref:BaseMVS.slnx" 2>/dev/null || die "$template at '$ref' has no BaseMVS.slnx: not the BaseMVS v3 template"
if [ -e "$target" ] && [ -n "$(ls -A "$target")" ]; then die "$target exists and is not empty"; fi

sha=$(git -C "$template" rev-parse --short "$ref")
today=$(date +%Y-%m-%d)
lower=$(printf '%s' "$app" | tr '[:upper:]' '[:lower:]')
upper=$(printf '%s' "$app" | tr '[:lower:]' '[:upper:]')

# 1. export
mkdir -p "$target"
git -C "$template" archive "$ref" | tar -x -C "$target"
cd "$target"

# 2. template-only files
rm -rf Docs/archive Docs/Knowledge .agents/plans/template-v3
rm -f .agents/plans/BaseMVS_Template_v3_Plan.md

# 3. rename: contents (text files only), then paths (deepest first)
decision_log=.agents/memory/11-decision-log.md
grep -rlIZ -e BaseMVS -e basemvs -e BASEMVS . | while IFS= read -r -d '' f; do
  [ "$f" = "./$decision_log" ] && continue
  sed -i -e "s/BaseMVS/$app/g" -e "s/basemvs/$lower/g" -e "s/BASEMVS/$upper/g" "$f"
done
find . -depth \( -name '*BaseMVS*' -o -name '*basemvs*' -o -name '*BASEMVS*' \) -print0 | while IFS= read -r -d '' p; do
  name=$(basename "$p" | sed -e "s/BaseMVS/$app/g" -e "s/basemvs/$lower/g" -e "s/BASEMVS/$upper/g")
  mv "$p" "$(dirname "$p")/$name"
done

# check the rename before writing the app's memory (which names the template on purpose)
left=$(grep -rnIi basemvs . --exclude=11-decision-log.md || true)
[ -z "$left" ] || { echo "$left" >&2; die "BaseMVS names are left in the files above"; }
left=$(find . -iname '*basemvs*' || true)
[ -z "$left" ] || { echo "$left" >&2; die "BaseMVS names are left in the paths above"; }

# 4. the app's own memory
if [ -f .agents/STATE.md ]; then
  cat > .agents/STATE.md <<EOF
# STATE — $app

## Current Block

$app was created on $today from the BaseMVS template (\`$ref\` at \`$sha\`) with the dev-env \`new-project\` skill. Nothing app-specific is built yet.

Next:
1. Choose modules: Billing stays; remove Wallet, Payments or Support as \`Docs/modules.md\` says (run \`scripts/remove_module_check.sh\` first, then add the drop migration).
2. Set plans and prices: the seeded Starter/Pro plans are inactive placeholders. Set names in each language, prices, seats and features, then activate them. Activate the payment methods the app uses (Paymob stays inactive until its keys are set).
3. Keys: \`JWT:Key\`, \`Encryption:Key\`, \`ConnectionStrings:DefaultConnection\` and \`AuditConnection\` go in user secrets or the host's environment, never in the repo. Outside Development the two platform account passwords are required (\`Docs/configuration.md\`).
4. Write the app's plan in \`.agents/plans/\` (\`PLAN_CONVENTION.md\`) and its first rows in \`memory/10-roadmap.md\`.

## Session History
EOF
fi
if [ -f .agents/memory/10-roadmap.md ]; then
  cat > .agents/memory/10-roadmap.md <<EOF
# 10 — Roadmap: $app

Every change is one branch off \`Development\` and one PR into \`Development\`; nothing merges without the owner's yes.

| Step | What | Status |
| :--- | :--- | :--- |

## Status updates
- $today: created from the BaseMVS template (\`$ref\` at \`$sha\`).
EOF
fi
if [ -f .agents/memory/09-known-issues.md ]; then
  # keep the open items (they are still true of the copied code); the template's resolved archive is its own history
  sed -i '/^## Resolved Archive/,$d' .agents/memory/09-known-issues.md
  printf '## Resolved Archive\n' >> .agents/memory/09-known-issues.md
fi
if [ -f "$decision_log" ]; then
  cat >> "$decision_log" <<EOF

## $today — $app created from BaseMVS
Created from the BaseMVS template, \`$ref\` at \`$sha\`, with the dev-env \`new-project\` skill. The entries above are the template's own decisions, kept as written: "BaseMVS" in them means the template, which is this code base before the rename.
EOF
fi
if [ -f .agents/memory/00-INDEX.md ]; then
  sed -i "s/Template v3 PRs (PR0–PR6) and their status/$app's plan steps and their status/" .agents/memory/00-INDEX.md
fi

# 5. report

echo "Created $app in $target from BaseMVS $ref ($sha)."
echo "Solution: $app.slnx"
echo
echo "Lines that still describe the template (rewrite them for $app):"
grep -rnIi -e 'starter template' -e 'template v3' -e 'Template_v3' -e 'new-project' -e 'carve' -e 'LawyerSecretary' \
  README.md AGENTS.md CLAUDE.md .agents/AGENTS.md .agents/memory/00-INDEX.md .agents/memory/01-architecture.md 2>/dev/null || echo "  (none)"
