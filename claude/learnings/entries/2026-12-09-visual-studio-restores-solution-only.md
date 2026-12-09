---
date: 2026-12-09
type: failure
scope: global
source: basecms, web
status: new
---
**Lesson:** Visual Studio restores only the projects listed in the solution; `dotnet build <sln>` follows project references. A project that is referenced (for example by a folder glob) but missing from the `.sln`/`.slnx` builds on the command line and fails in Visual Studio with NU1105. Every project that a solution project references must be listed in the solution, and a "no solution edit needed" design must be checked against Visual Studio, not only `dotnet build`.
**Evidence:** BaseCMS, 2026-12-09: the Clinic site template was referenced by `Templates/*/*.csproj` but left out of `BaseCMS.slnx` (ADR-065); Ahmed's Visual Studio build failed on Web and UnitTests while `dotnet build BaseCMS.slnx` passed. Fixed in BaseCMS #56 (ADR-071, guard test).
**Apply to:** `csharp-style` / `new-project` (solution layout); any drop-in or plugin project folder.
