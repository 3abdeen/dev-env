# dev-env - the one file to run on a Windows PC. Safe to run again any time (it also updates).
#
#   Right-click > Run with PowerShell, or in PowerShell:
#     powershell -ExecutionPolicy Bypass -File D:\Sources\dev-env\setup.ps1
#   Options:
#     -Path D:\Sources\dev-env   where dev-env lives (cloned there if this file runs from somewhere else)
#     -SkipInstall               don't install software, only update Claude config + services
#     -Force                     replace same-named agents/skills you wrote yourself (they are backed up first)
#
# What it does (each step runs on its own; failures are listed at the end):
#   1. Installs what's missing with winget: Git, Node LTS, .NET 10 SDK, Docker Desktop, VS Code (asks first for each)
#   2. Gets / updates this repo (private: Git Credential Manager asks you to sign in to GitHub once)
#   3. Installs Claude Code (official installer) if missing
#   4. Billing guard: warns if ANTHROPIC_API_KEY or similar is set (that would bill the API instead of your Pro plan)
#   5. Installs the shared Claude defaults into %USERPROFILE%\.claude (backup + merge, never deletes your own files)
#   6. VS Code: official Claude Code extension
#   7. Starts SQL Server + smtp4dev containers (if Docker is running)
#   8. Playwright + Chromium
#   9. Self-test, including running the hooks through Git Bash the way Claude Code does
# Report: %USERPROFILE%\.claude\dev-env-report.md
param(
  [string]$Path = 'D:\Sources\dev-env',
  [switch]$SkipInstall,
  [switch]$Force
)
$ErrorActionPreference = 'Continue'
$Failed = New-Object System.Collections.Generic.List[string]
$RepoUrl = 'https://github.com/3abdeen/dev-env'

function Step([string]$Name, [scriptblock]$Body) {
  Write-Host ""
  Write-Host "== $Name" -ForegroundColor Cyan
  try {
    & $Body | Out-Host
  } catch {
    Write-Host "!! $Name failed: $($_.Exception.Message)" -ForegroundColor Red
    $Failed.Add($Name)
  }
}
function Has([string]$Cmd) { [bool](Get-Command $Cmd -ErrorAction SilentlyContinue) }
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  $local = Join-Path $env:USERPROFILE '.local\bin'
  if ((Test-Path $local) -and ($env:Path -notlike "*$local*")) { $env:Path = "$local;$env:Path" }
}
function Ask([string]$Question) {
  $a = Read-Host "$Question [Y/n]"
  return ($a -eq '' -or $a -match '^(y|yes)$')
}
function Winget-Install([string]$Id, [string]$Label) {
  if (-not (Has 'winget')) { throw "winget not available - install '$Label' manually" }
  if (-not (Ask "Install $Label ($Id) with winget?")) { Write-Host "   skipped $Label"; return }
  winget install --id $Id -e --accept-source-agreements --accept-package-agreements
  if ($LASTEXITCODE -ne 0) { throw "winget install $Id exited $LASTEXITCODE" }
  Refresh-Path
}
function Find-GitBash {
  foreach ($p in @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")) {
    if ($p -and (Test-Path $p)) { return $p }
  }
  return $null
}

Refresh-Path

# --- 1. Software -----------------------------------------------------------------------------------------------------
if (-not $SkipInstall) {
  Step 'Software (winget)' {
    if (-not (Has 'git'))  { Winget-Install 'Git.Git' 'Git for Windows (includes Git Bash)' }
    if (-not (Has 'node')) { Winget-Install 'OpenJS.NodeJS.LTS' 'Node.js LTS' }
    $sdk = $false
    if (Has 'dotnet') { $sdk = [bool]((dotnet --list-sdks) -match '^10\.') }
    if (-not $sdk) { Winget-Install 'Microsoft.DotNet.SDK.10' '.NET 10 SDK' }
    if (-not (Has 'docker')) { Winget-Install 'Docker.DockerDesktop' 'Docker Desktop (needs admin; then start it once and enable "Start when you sign in")' }
    if (-not (Has 'code')) { Winget-Install 'Microsoft.VisualStudioCode' 'VS Code' }
    foreach ($c in 'git', 'node') { if (-not (Has $c)) { throw "$c is still missing (open a new PowerShell window after installing, then re-run)" } }
    Write-Host "   git, node$(if (Has 'dotnet') {', dotnet'})$(if (Has 'docker') {', docker'})$(if (Has 'code') {', code'}) present"
  }
}

# --- 2. This repo ----------------------------------------------------------------------------------------------------
$Here = $PSScriptRoot
if (-not (Test-Path (Join-Path $Here 'claude\install.js'))) { $Here = $Path }
Step 'dev-env repository' {
  if (-not (Test-Path (Join-Path $Here '.git'))) {
    New-Item -ItemType Directory -Force -Path (Split-Path $Here) | Out-Null
    git clone $RepoUrl $Here
    if ($LASTEXITCODE -ne 0) { throw "clone failed (private repo: sign in to GitHub when Git asks)" }
  } else {
    $dirty = git -C $Here status --porcelain
    if ($dirty) { Write-Host "   local changes in $Here - not pulling (commit or stash them to get updates)" -ForegroundColor Yellow }
    else {
      git -C $Here pull --ff-only --quiet
      if ($LASTEXITCODE -ne 0) { Write-Host "   pull failed - continuing with the local copy" -ForegroundColor Yellow }
    }
  }
  Write-Host "   $Here @ $(git -C $Here rev-parse --short HEAD)"
}

# --- 3. Claude Code --------------------------------------------------------------------------------------------------
Step 'Claude Code CLI' {
  if (-not (Has 'claude')) {
    if ($SkipInstall) { throw 'claude not found (run without -SkipInstall to install it)' }
    if (-not (Ask 'Install Claude Code with the official installer (irm https://claude.ai/install.ps1 | iex)?')) { throw 'Claude Code not installed' }
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    Refresh-Path
  }
  if (-not (Has 'claude')) { throw 'claude still not on PATH - open a new terminal and re-run' }
  Write-Host "   $(claude --version)"
  Write-Host '   Sign in with your Claude Pro account: run "claude", then /login (choose the Claude account, not an API key).'
}

# --- 4. Billing guard ------------------------------------------------------------------------------------------------
Step 'Billing guard (stay on Claude Pro)' {
  $vars = 'ANTHROPIC_API_KEY', 'ANTHROPIC_AUTH_TOKEN', 'CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX', 'CLAUDE_CODE_USE_FOUNDRY'
  $found = $false
  foreach ($v in $vars) {
    foreach ($scope in 'User', 'Machine', 'Process') {
      if ([Environment]::GetEnvironmentVariable($v, $scope)) {
        $found = $true
        Write-Host "   $v is set ($scope) - Claude Code could bill the API instead of your Pro plan" -ForegroundColor Yellow
        if ($scope -eq 'User' -and (Ask "   Remove $v from your user environment?")) {
          [Environment]::SetEnvironmentVariable($v, $null, 'User'); Remove-Item "Env:$v" -ErrorAction SilentlyContinue
          Write-Host "   removed $v (User)"
        } elseif ($scope -eq 'Machine') { Write-Host "   remove it in System Properties > Environment Variables (needs admin)" }
        elseif ($scope -eq 'Process') { Remove-Item "Env:$v" -ErrorAction SilentlyContinue }
      }
    }
  }
  if (-not $found) { Write-Host '   OK - no API-key or API-billing variables' }
}

# --- 5. Claude defaults ----------------------------------------------------------------------------------------------
Step 'Claude Code defaults (agents, skills, hooks, settings, CLAUDE.md)' {
  $nodeArgs = @((Join-Path $Here 'claude\install.js'))
  if ($Force) { $nodeArgs += '--force' }
  node @nodeArgs
  if ($LASTEXITCODE -ne 0) { throw "install.js exited $LASTEXITCODE (see report)" }
}

# --- 6. VS Code extension --------------------------------------------------------------------------------------------
Step 'VS Code extension' {
  if (-not (Has 'code')) { Write-Host '   VS Code not found - skipped'; return }
  $ext = code --list-extensions 2>$null
  if ($ext -contains 'anthropic.claude-code') { Write-Host '   anthropic.claude-code already installed'; return }
  code --install-extension anthropic.claude-code
  if ($LASTEXITCODE -ne 0) { throw 'extension install failed' }
}
Write-Host ''
Write-Host 'Visual Studio: there is no official Claude extension - use View > Terminal and run "claude" there.' -ForegroundColor DarkGray

# --- 7. Services -----------------------------------------------------------------------------------------------------
Step 'SQL Server + smtp4dev (Docker)' {
  if (-not (Has 'docker')) { Write-Host '   Docker not installed - skipped'; return }
  docker info *> $null
  if ($LASTEXITCODE -ne 0) { Write-Host '   Docker Desktop is not running - start it and re-run (containers then restart with Docker)' -ForegroundColor Yellow; return }
  docker compose -f (Join-Path $Here 'docker-compose.yml') up -d
  if ($LASTEXITCODE -ne 0) { throw 'docker compose up failed' }
}

# --- 8. Playwright ---------------------------------------------------------------------------------------------------
if (-not $SkipInstall) {
  Step 'Playwright + Chromium' {
    $root = (npm root -g).Trim()
    if (-not (Test-Path (Join-Path $root 'playwright'))) {
      npm i -g playwright | Out-Null
      if ($LASTEXITCODE -ne 0) { throw 'npm i -g playwright failed' }
    }
    npx -y playwright install chromium | Out-Null
    if ([Environment]::GetEnvironmentVariable('NODE_PATH', 'User') -ne $root) { [Environment]::SetEnvironmentVariable('NODE_PATH', $root, 'User') }
    Write-Host "   playwright in $root"
  }
}

# --- 9. Git Bash check (Claude Code runs hooks in Git Bash on Windows) ------------------------------------------------
Step 'Hooks under Git Bash' {
  $bash = Find-GitBash
  if (-not $bash) { throw 'Git Bash not found - Claude Code on Windows needs Git for Windows' }
  $probe = 'echo ''{"tool_input":{"command":"git push --force origin main"}}'' | node "$HOME/.claude/hooks/devenv-guard-bash.js"'
  $out = & $bash -lc $probe
  if ($out -notmatch '"permissionDecision":"ask"') { throw "guard hook did not answer through Git Bash (got: $out)" }
  $out2 = & $bash -lc 'echo ''{"tool_input":{"command":"git status"}}'' | node "$HOME/.claude/hooks/devenv-guard-bash.js"; echo "exit=$?"'
  if ($out2 -notmatch 'exit=0' -or $out2 -match 'permissionDecision') { throw "guard hook blocked a safe command (got: $out2)" }
  Write-Host "   OK via $bash"
}

# --- Summary ---------------------------------------------------------------------------------------------------------
$report = Join-Path $env:USERPROFILE '.claude\dev-env-report.md'
Write-Host ''
if ($Failed.Count -gt 0) {
  Write-Host "FAILED: $($Failed -join ', ')" -ForegroundColor Red
} else {
  Write-Host 'all steps OK' -ForegroundColor Green
}
if (Test-Path $report) { Write-Host "Report: $report" }
Write-Host 'Next: open a project folder, run "claude", then /agents and /skills to see the shared setup. Re-run this file to update.'
if ($Failed.Count -gt 0) { exit 1 }
