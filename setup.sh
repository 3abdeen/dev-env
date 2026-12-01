#!/usr/bin/env bash
# One-command dev environment for cloud sessions (Linux). Safe to run again.
# Usage: bash setup.sh            (or paste as the environment's setup script)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

# 1. .NET 10 SDK (user-level, no apt)
if ! "$HOME/.dotnet/dotnet" --list-sdks 2>/dev/null | grep -q '^10\.'; then
  curl -sSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
  bash /tmp/dotnet-install.sh --channel 10.0 --install-dir "$HOME/.dotnet"
fi
grep -q 'DOTNET_ROOT' "$HOME/.bashrc" 2>/dev/null || cat >> "$HOME/.bashrc" <<'RC'
export DOTNET_ROOT="$HOME/.dotnet"; export PATH="$HOME/.dotnet:$HOME/.dotnet/tools:$PATH"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
export NODE_PATH="$(npm root -g 2>/dev/null)"
RC
export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH" DOTNET_CLI_TELEMETRY_OPTOUT=1

# 2. Docker daemon
if ! $SUDO docker info >/dev/null 2>&1; then
  ($SUDO dockerd >/tmp/dockerd.log 2>&1 &)
  for i in $(seq 1 30); do $SUDO docker info >/dev/null 2>&1 && break; sleep 1; done
fi

# 3. SQL Server + smtp4dev
$SUDO docker compose -f "$HERE/docker-compose.yml" up -d
for i in $(seq 1 60); do
  $SUDO docker exec devenv-sql /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "${SQL_SA_PASSWORD:-Dev_Only_Pass123}" -Q "SELECT 1" >/dev/null 2>&1 && break; sleep 2
done

# 4. Playwright (global, so any tools/ui-audit/*.js can require('playwright'))
if ! npm ls -g playwright >/dev/null 2>&1; then npm i -g playwright >/dev/null; fi
npx -y playwright install --with-deps chromium >/dev/null

echo "dev-env ready:"
dotnet --list-sdks | tail -1
echo "SQL Server  Server=localhost,1433;User Id=sa;Password=${SQL_SA_PASSWORD:-Dev_Only_Pass123};TrustServerCertificate=True"
echo "smtp4dev    SMTP 127.0.0.1:2525 (EnableSsl=false), UI http://localhost:5080"
