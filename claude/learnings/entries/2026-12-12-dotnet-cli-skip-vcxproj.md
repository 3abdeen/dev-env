---
date: 2026-12-12
type: fix
scope: global
source: issuetracker, web
status: new
---
**Lesson:** To keep a C++ `.vcxproj` in a `.slnx` (so Visual Studio shows and builds it) without breaking `dotnet build` (MSB4278), give the three `Microsoft.Cpp.*` imports `Condition="'$(MSBuildRuntimeType)' != 'Core'"` and add `Build`/`Clean`/`Rebuild` stub targets with `Condition="'$(MSBuildRuntimeType)' == 'Core'"` **before** the `Microsoft.Cpp.targets` import, so the real targets override them in full MSBuild. Build the DLL with `msbuild` in a separate CI step.
**Evidence:** IssueTracker `libs/AppShield/native/asrt.vcxproj`: `dotnet build IssueTracker.slnx` went from 1 error to 0, tests 84/84 and 107/107 (PR #1).
**Apply to:** any repo mixing native and managed projects in one solution.
