#!/usr/bin/env bash
# One-command dev environment for cloud sessions (Linux). Safe to run again.
# Usage: bash setup.sh            (or paste as the environment's setup script)
# Each step runs on its own: a failed step is reported at the end and never stops the steps after it.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
DOTNET_CHANNEL=10.0
DOTNET_FEED=https://builds.dotnet.microsoft.com/dotnet   # ci.dot.net (the script's default lookup) is blocked in cloud sessions
FAILED=()
step() { local name="$1"; shift; echo "== $name"; "$@" || { echo "!! $name failed"; FAILED+=("$name"); }; }

# --- 1. .NET 10 SDK -------------------------------------------------------------------------------------------------
# a) Microsoft's build in ~/.dotnet (needs builds.dotnet.microsoft.com; the script itself comes from GitHub, not dot.net).
# b) Fallback when that host is blocked: Ubuntu's apt build. It ships the IIS assemblies only as stubs, so an ASP.NET Core
#    app that references IISServerOptions does not build or start; the real ones come from Microsoft's runtime pack on
#    nuget.org, same version.
sdk_ok() { command -v dotnet >/dev/null 2>&1 && dotnet --list-sdks 2>/dev/null | grep -q "^${DOTNET_CHANNEL%%.*}\."; }

get_install_script() {
  [ -s /tmp/dotnet-install.sh ] || curl -fsSL https://raw.githubusercontent.com/dotnet/install-scripts/main/src/dotnet-install.sh -o /tmp/dotnet-install.sh
}

install_sdk_microsoft() {
  get_install_script &&
  bash /tmp/dotnet-install.sh --channel "$DOTNET_CHANNEL" --azure-feed "$DOTNET_FEED" --install-dir "$HOME/.dotnet" >/tmp/dotnet-install.log 2>&1 &&
  "$HOME/.dotnet/dotnet" --list-sdks | grep -q "^${DOTNET_CHANNEL%%.*}\."
}

install_sdk_apt() {
  $SUDO apt-get update -qq >/dev/null 2>&1
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq "dotnet-sdk-$DOTNET_CHANNEL" >/tmp/dotnet-apt.log 2>&1
}

# Replaces the IIS stubs of an apt install with Microsoft's assemblies (ref pack + shared framework). No-op when real.
patch_aspnet_iis() {
  local root; root="$(dirname "$(readlink -f "$(command -v dotnet)")")"
  local fw; fw="$(ls -d "$root"/shared/Microsoft.AspNetCore.App/"$DOTNET_CHANNEL".* 2>/dev/null | sort -V | tail -1)"
  [ -n "$fw" ] || return 0
  local ver; ver="$(basename "$fw")"
  local iis="$fw/Microsoft.AspNetCore.Server.IIS.dll"
  if [ -f "$iis" ] && [ "$(stat -c %s "$iis")" -gt 100000 ]; then return 0; fi   # Microsoft's is ~650 KB, the stub ~17 KB
  echo "   patching IIS assemblies of ASP.NET Core $ver"
  local tmp; tmp="$(mktemp -d)"
  for pkg in microsoft.aspnetcore.app.ref microsoft.aspnetcore.app.runtime.linux-x64; do
    curl -fsSL -o "$tmp/$pkg.zip" "https://api.nuget.org/v3-flatcontainer/$pkg/$ver/$pkg.$ver.nupkg" || return 1
    mkdir -p "$tmp/$pkg" && (cd "$tmp/$pkg" && unzip -q -o "../$pkg.zip") || return 1
  done
  local refpack; refpack="$(ls -d "$root"/packs/Microsoft.AspNetCore.App.Ref/"$ver" 2>/dev/null)"
  if [ -n "$refpack" ]; then
    $SUDO cp -f "$tmp"/microsoft.aspnetcore.app.ref/ref/net*/* "$refpack"/ref/net*/ &&
    $SUDO cp -f "$tmp"/microsoft.aspnetcore.app.ref/data/* "$refpack"/data/ || return 1
  fi
  local lib; lib="$(ls -d "$tmp"/microsoft.aspnetcore.app.runtime.linux-x64/runtimes/linux-x64/lib/net*)"
  $SUDO cp -f "$lib"/Microsoft.AspNetCore.Server.IIS.dll "$lib"/Microsoft.AspNetCore.Server.IISIntegration.dll "$fw"/ || return 1
  # the shared framework loads only what its deps.json lists
  $SUDO python3 - "$fw" <<'PY' || return 1
import json, os, sys
fw = sys.argv[1]; path = os.path.join(fw, "Microsoft.AspNetCore.App.deps.json")
deps = json.load(open(path))
for target in deps["targets"].values():
    for name, lib in target.items():
        if "AspNetCore.App" in name:
            runtime = lib.setdefault("runtime", {})
            for dll in ("Microsoft.AspNetCore.Server.IIS.dll", "Microsoft.AspNetCore.Server.IISIntegration.dll"):
                runtime.setdefault(dll, {"assemblyVersion": "10.0.0.0", "fileVersion": "10.0.0.0"})
json.dump(deps, open(path, "w"), indent=2)
PY
  rm -rf "$tmp"
}

# SDKs pinned by a global.json in the session's repositories (one or two levels down, like restore_solutions), installed
# next to the default SDK. Without the exact band, `rollForward: latestPatch` makes restore fail with the newest SDK.
install_pinned_sdks() {
  local start="${DEVENV_REPOS_DIR:-$PWD}" gj ver rc=0
  while IFS= read -r gj; do
    ver="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1],encoding="utf-8-sig")).get("sdk",{}).get("version",""))' "$gj" 2>/dev/null)"
    [ -n "$ver" ] || continue
    dotnet --list-sdks 2>/dev/null | grep -q "^$ver " && continue
    echo "   $gj pins SDK $ver"
    if [ "$(readlink -f "$(command -v dotnet)")" != "$(readlink -f "$HOME/.dotnet/dotnet")" ]; then
      echo "   active dotnet is not ~/.dotnet (apt fallback): SDK $ver not installed"; rc=1; continue
    fi
    { get_install_script &&
      bash /tmp/dotnet-install.sh --version "$ver" --azure-feed "$DOTNET_FEED" --install-dir "$HOME/.dotnet" >>/tmp/dotnet-install.log 2>&1; } ||
      { echo "   could not install SDK $ver (see /tmp/dotnet-install.log)"; rc=1; }
  done < <(find "$start" -mindepth 2 -maxdepth 3 -name global.json -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | sort)
  return $rc
}

setup_dotnet() {
  if [ -x "$HOME/.dotnet/dotnet" ]; then export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH"; fi
  if ! sdk_ok; then
    if install_sdk_microsoft; then
      export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH"
      echo "   Microsoft SDK in ~/.dotnet"
    else
      echo "   builds.dotnet.microsoft.com not reachable: apt fallback"
      install_sdk_apt || return 1
    fi
  fi
  sdk_ok || return 1
  # Agent shells are non-interactive and never read ~/.bashrc, so also put dotnet on the default PATH.
  [ -x "$HOME/.dotnet/dotnet" ] && $SUDO ln -sf "$HOME/.dotnet/dotnet" /usr/local/bin/dotnet
  # only an apt install (dotnet outside ~/.dotnet) has the stubs
  case "$(readlink -f "$(command -v dotnet)")" in "$HOME/.dotnet/"*) ;; *) patch_aspnet_iis || return 1 ;; esac
  grep -q 'dev-env: dotnet' "$HOME/.bashrc" 2>/dev/null || cat >> "$HOME/.bashrc" <<'RC'
# dev-env: dotnet
[ -x "$HOME/.dotnet/dotnet" ] && export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH"
export PATH="$PATH:$HOME/.dotnet/tools" DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
export NODE_PATH="$(npm root -g 2>/dev/null)"
RC
  export PATH="$PATH:$HOME/.dotnet/tools" DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
  # EF Core CLI on the same major as the SDK (a plain install takes the newest major)
  dotnet tool list -g | grep -q '^dotnet-ef ' || dotnet tool install -g dotnet-ef --version "${DOTNET_CHANNEL%%.*}.*" >/dev/null
}

# --- 1b. Native C/C++ toolchain (CMake projects such as IssueTracker's AppShield native core) ---------------------------
# Most cloud images already ship these; only what is missing is installed.
setup_native_toolchain() {
  local need=()
  command -v cmake   >/dev/null 2>&1 || need+=(cmake)
  command -v ninja   >/dev/null 2>&1 || need+=(ninja-build)
  command -v g++     >/dev/null 2>&1 || need+=(g++)
  command -v clang++ >/dev/null 2>&1 || need+=(clang)
  [ -f /usr/include/openssl/evp.h ] || need+=(libssl-dev)
  python3 -c 'import cryptography' >/dev/null 2>&1 || need+=(python3-cryptography)
  [ ${#need[@]} -eq 0 ] && return 0
  echo "   installing ${need[*]}"
  $SUDO apt-get update -qq >/dev/null 2>&1
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq "${need[@]}" >/tmp/native-apt.log 2>&1
}

# --- 2. Docker daemon -----------------------------------------------------------------------------------------------
setup_docker() {
  $SUDO docker info >/dev/null 2>&1 && return 0
  ($SUDO dockerd >/tmp/dockerd.log 2>&1 &)
  for _ in $(seq 1 30); do $SUDO docker info >/dev/null 2>&1 && return 0; sleep 1; done
  return 1
}

# --- 3. SQL Server + smtp4dev ---------------------------------------------------------------------------------------
setup_services() {
  # A container of the same name not made by this compose file (an older run) is started as it is, not recreated.
  local svc name missing=()
  for svc in sql:devenv-sql smtp:devenv-smtp; do
    name="${svc#*:}"
    if $SUDO docker container inspect "$name" >/dev/null 2>&1; then $SUDO docker start "$name" >/dev/null || return 1
    else missing+=("${svc%%:*}"); fi
  done
  [ ${#missing[@]} -eq 0 ] || $SUDO docker compose -f "$HERE/docker-compose.yml" up -d "${missing[@]}" || return 1
  for _ in $(seq 1 60); do
    $SUDO docker exec devenv-sql /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "${SQL_SA_PASSWORD:-Dev_Only_Pass123}" \
      -Q "SELECT 1" >/dev/null 2>&1 && return 0
    sleep 2
  done
  return 1
}

# --- 4. Playwright (global, so any tools/ui-audit/*.js can require('playwright')) ------------------------------------
# Cloud containers that ship Chromium + Playwright already pass the first check; never install a second browser there.
setup_playwright() {
  NODE_PATH="$(npm root -g 2>/dev/null)" node -e "require('playwright')" >/dev/null 2>&1 && return 0
  npm i -g playwright >/dev/null && npx -y playwright install --with-deps chromium >/dev/null
}

# --- 5. NuGet restore of the session's repositories ------------------------------------------------------------------
# The cloud setup script starts in the folder that holds the checkouts: restore each solution found one or two levels
# down (any project: .sln or .slnx). EnableWindowsTargeting lets solutions with a Windows-only tool restore on Linux.
restore_solutions() {
  local start="${DEVENV_REPOS_DIR:-$PWD}" sln rc=0 found=0
  while IFS= read -r sln; do
    [[ "$sln" == *.sln && -f "${sln}x" ]] && continue   # the .slnx next to it is the same solution
    found=1; echo "   $sln"
    dotnet restore "$sln" -p:EnableWindowsTargeting=true >/tmp/dotnet-restore.log 2>&1 || { echo "   restore failed (see /tmp/dotnet-restore.log)"; rc=1; }
  done < <(find "$start" -mindepth 2 -maxdepth 3 \( -name '*.sln' -o -name '*.slnx' \) -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | sort)
  [ "$found" -eq 1 ] || echo "   no solution under $start"
  return $rc
}

# --- 0. Claude Code defaults (agents, skills, hooks, settings, global CLAUDE.md) from claude/ -----------------------
# Same installer as the Windows setup (node claude/install.js): merges into ~/.claude, backs up what it changes, self-tests.
setup_claude() {
  command -v node >/dev/null 2>&1 || { echo "   node not found"; return 1; }
  node "$HERE/claude/install.js"
}

step "Claude Code defaults" setup_claude
step ".NET $DOTNET_CHANNEL SDK" setup_dotnet
step ".NET SDKs pinned by global.json" install_pinned_sdks
step "Native C/C++ toolchain" setup_native_toolchain
step "Docker" setup_docker
step "SQL Server + smtp4dev" setup_services
step "Playwright" setup_playwright
step "NuGet restore" restore_solutions

echo "dev-env:"
dotnet --list-sdks 2>/dev/null
echo "SQL Server  Server=localhost,1433;User Id=sa;Password=${SQL_SA_PASSWORD:-Dev_Only_Pass123};TrustServerCertificate=True"
echo "smtp4dev    SMTP 127.0.0.1:2525 (EnableSsl=false), UI http://localhost:5080"
if [ ${#FAILED[@]} -gt 0 ]; then echo "FAILED: ${FAILED[*]} (see above)"; exit 1; fi
echo "all steps OK"
