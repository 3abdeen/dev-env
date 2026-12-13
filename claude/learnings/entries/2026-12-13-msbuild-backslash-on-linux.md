---
date: 2026-12-13
type: failure
scope: global
source: BodyComposition, web
status: new
---
**Lesson:** Do not edit file text with MSBuild property functions (`$([System.Text.RegularExpressions.Regex]::Replace(...))`, `.Replace`) when a cloud/Linux build may run them: MSBuild turns `\` into `/` in those arguments on non-Windows hosts. Use an inline `RoslynCodeTaskFactory` task for the edit. Also, `CallTarget` does not see properties the calling target just set; call the target with the `MSBuild` task and `Properties="X=$(X)"`.
**Evidence:** BodyComposition 13.5c hash stamp turned `"BCKEYV3\u0000"` into `/u0000` on Linux; the inline task fixed it. `CallTarget` ran with an empty `_StampDir`.
**Apply to:** any csproj/targets that rewrites JSON or text during build or publish.
