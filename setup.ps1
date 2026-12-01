# One-time setup on a Windows machine (Claude Code desktop). Run in an elevated PowerShell.
# Installs once; afterwards only "docker compose up -d" is needed (services restart with Docker Desktop).
$ErrorActionPreference = 'Stop'
winget install --id Microsoft.DotNet.SDK.10 -e --accept-source-agreements --accept-package-agreements
winget install --id Docker.DockerDesktop -e --accept-source-agreements --accept-package-agreements
winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
Write-Host "Start Docker Desktop once (and enable 'Start when you sign in'), then:"
Write-Host "  docker compose -f $PSScriptRoot\docker-compose.yml up -d"
Write-Host "  npm i -g playwright; npx playwright install chromium"
Write-Host "  setx NODE_PATH (npm root -g)"
