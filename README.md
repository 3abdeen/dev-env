# dev-env

One environment for every project (BaseCMS, LawyerSecretary, BaseMicroservices, new ones): .NET 10 SDK, SQL Server 2022, smtp4dev, Node + Playwright.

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
   [ -d /tmp/dev-env ] || git clone --depth 1 https://github.com/3abdeen/dev-env /tmp/dev-env; bash /tmp/dev-env/setup.sh
   ```
   This is the script of every environment, for every project: change `setup.sh` here, never an environment's script.
3. Network: the default package-registry allowlist is enough (apt, nuget.org, npm, `mcr.microsoft.com`, Docker Hub, GitHub).
   - With `builds.dotnet.microsoft.com` allowed, the SDK is Microsoft's build in `~/.dotnet`.
   - Without it, `setup.sh` falls back to Ubuntu's apt SDK. That build ships the IIS assemblies only as stubs (an app using `IISServerOptions` neither builds nor starts), so the script replaces them with Microsoft's from the same-version runtime pack on nuget.org.
4. Save. Every new session, for any repo, then starts with everything installed and running (about 2 minutes).

Each step (SDK + `dotnet-ef`, Docker, SQL Server + smtp4dev, Playwright, NuGet restore of every `.sln` / `.slnx` in the checked-out repos) runs on its own: one failing step no longer stops the others, and the script ends with `all steps OK` or `FAILED: <steps>`. The setup log is in the session's start-up output. A cloud container that already ships Playwright + Chromium is left as it is.

Docker stopped mid-session (the session's worker restarted)? Run `bash /tmp/dev-env/setup.sh` again: every step is safe to repeat, and the database volume keeps its data.

No setup-script field? Start each session with: "Run the dev-env setup first" (Claude clones this repo and runs `setup.sh`).

## Desktop (Claude Code on your Windows machine)

Installed once and kept:

1. Clone: `git clone https://github.com/3abdeen/dev-env D:\Sources\dev-env`
2. Elevated PowerShell: `D:\Sources\dev-env\setup.ps1` (installs .NET 10 SDK, Docker Desktop, Node LTS with winget).
3. Start Docker Desktop and turn on "Start when you sign in".
4. `docker compose -f D:\Sources\dev-env\docker-compose.yml up -d`. The containers have `restart: unless-stopped`, so they come back with Docker.
5. `npm i -g playwright`, `npx playwright install chromium`, `setx NODE_PATH (npm root -g)`.

LocalDB keeps working for projects that default to `(localdb)\mssqllocaldb`; the container is for the same SQL Server the cloud sessions use.

## Per project

Point the app at these services with environment variables, not by editing `appsettings.json`. For example, for BaseCMS Admin:

```bash
ConnectionStrings__DefaultConnection='Server=localhost,1433;Database=BaseCMS;User Id=sa;Password=Dev_Only_Pass123;TrustServerCertificate=True;MultipleActiveResultSets=True'
EmailSettings__SmtpHost=127.0.0.1 EmailSettings__SmtpPort=2525 EmailSettings__EnableSsl=false
dotnet run --no-launch-profile --project src/Presentation/BaseCMS.Admin --urls http://localhost:5100
```

`--no-launch-profile` matters: `launchSettings.json` otherwise overrides the URL.
