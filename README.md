# dev-env

One environment for every project (BaseCMS, LawyerSecretary, BaseMicroservices, new ones), the same on the PC and in Claude Code on the web:

- **Tools & services:** .NET 10 SDK, SQL Server 2022, smtp4dev, Node + Playwright.
- **Claude Code defaults** (`claude/`): global `CLAUDE.md`, cost-aware agents, skills from the projects' conventions, safety hooks, settings. Installed into `~/.claude` by the same `claude/install.js` on both sides. See [claude/README.md](claude/README.md).

Change anything here, `git push`, and every new web session gets it; on the PC re-run `setup.ps1`.

| Service | Address |
|---|---|
| SQL Server | `Server=localhost,1433;User Id=sa;Password=Dev_Only_Pass123;TrustServerCertificate=True` (override with `SQL_SA_PASSWORD`) |
| smtp4dev | SMTP `127.0.0.1:2525`, `EnableSsl=false`; UI and API `http://localhost:5080` |

Dev-only password. Never use it on a real host.

## Web (Claude Code on the web / cloud sessions)

Each cloud session starts from a clean container, so the setup has to run at the start of each one. Making it automatic:

1. Open the environment you use for these sessions (Claude Code on the web → environment settings).
2. In its **setup script** field, paste:
   ```bash
   [ -d /tmp/dev-env ] || git clone --depth 1 https://github.com/3abdeen/dev-env /tmp/dev-env || cp -r "$PWD/dev-env" /tmp/dev-env; bash /tmp/dev-env/setup.sh
   ```
   dev-env is private: the clone works when the session can reach your private repos. If the setup log shows the clone failed, add `3abdeen/dev-env` as one of the session's repositories (the fallback then copies that checkout).
   This is the script of every environment, for every project: change `setup.sh` here, never an environment's script.
3. Network: the default package-registry allowlist is enough (apt, nuget.org, npm, `mcr.microsoft.com`, Docker Hub, GitHub).
   - With `builds.dotnet.microsoft.com` allowed, the SDK is Microsoft's build in `~/.dotnet`, linked as `/usr/local/bin/dotnet` (Claude's shells are non-interactive and never read `~/.bashrc`). Any SDK pinned by a repo's `global.json` is installed next to it before the restore step.
   - Without it, `setup.sh` falls back to Ubuntu's apt SDK. That build ships the IIS assemblies only as stubs (an app using `IISServerOptions` neither builds nor starts), so the script replaces them with Microsoft's from the same-version runtime pack on nuget.org.
4. Save. Every new session, for any repo, then starts with everything installed and running (about 2 minutes).

Each step (SDK + `dotnet-ef`, SDKs pinned by `global.json`, native C/C++ toolchain (CMake, Ninja, g++/clang, OpenSSL dev, Python `cryptography`), Docker, SQL Server + smtp4dev, Playwright, NuGet restore of every `.sln` / `.slnx` in the checked-out repos) runs on its own: one failing step no longer stops the others, and the script ends with `all steps OK` or `FAILED: <steps>`. The setup log is in the session's start-up output. A cloud container that already ships Playwright + Chromium is left as it is.

Docker stopped mid-session (the session's worker restarted)? Run `bash /tmp/dev-env/setup.sh` again: every step is safe to repeat, and the database volume keeps its data.

No setup-script field? Start each session with: "Run the dev-env setup first" (Claude clones this repo and runs `setup.sh`).

## Desktop (Claude Code on your Windows machine)

One file, safe to re-run (it also updates):

```powershell
git clone https://github.com/3abdeen/dev-env D:\Sources\dev-env
powershell -ExecutionPolicy Bypass -File D:\Sources\dev-env\setup.ps1
```

It asks before installing anything (winget: Git, Node LTS, .NET 10 SDK, Docker Desktop, VS Code; the official Claude Code installer; the official VS Code extension), checks that no API key would move you off your Pro plan, installs the Claude defaults into `%USERPROFILE%\.claude` (backup + merge), starts SQL Server + smtp4dev if Docker Desktop is running, installs Playwright, and tests the hooks through Git Bash. Report: `%USERPROFILE%\.claude\dev-env-report.md`.

Options: `-SkipInstall` (config + services only), `-Force` (replace same-named agents/skills you wrote yourself; backed up), `-Path` (where dev-env lives).

Docker Desktop: start it once and turn on "Start when you sign in"; the containers have `restart: unless-stopped`.

LocalDB keeps working for projects that default to `(localdb)\mssqllocaldb`; the container is for the same SQL Server the cloud sessions use.

## Per project

Point the app at these services with environment variables, not by editing `appsettings.json`. For example, for BaseCMS Admin:

```bash
ConnectionStrings__DefaultConnection='Server=localhost,1433;Database=BaseCMS;User Id=sa;Password=Dev_Only_Pass123;TrustServerCertificate=True;MultipleActiveResultSets=True'
EmailSettings__SmtpHost=127.0.0.1 EmailSettings__SmtpPort=2525 EmailSettings__EnableSsl=false
dotnet run --no-launch-profile --project src/Presentation/BaseCMS.Admin --urls http://localhost:5100
```

`--no-launch-profile` matters: `launchSettings.json` otherwise overrides the URL.
