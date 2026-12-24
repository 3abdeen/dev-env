---
date: 2026-12-24
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** In EF Core 10 give every global query filter a name (tenant, soft delete), so one can be ignored and the other kept with `IgnoreQueryFilters([name])`. Never mix a named and an unnamed `HasQueryFilter` on one entity: building the model throws. When a value comes from the token, do not make it a positional non-nullable `string` on the request: MVC treats it as required and answers 400 before any pipeline behaviour runs. Use an init property with `[JsonIgnore]` and `= string.Empty`.
**Evidence:** BaseMicroservices #174: two Support configurations with unnamed filters broke the model ("Both anonymous and named query filters cannot be applied simultaneously"), and one of them compared `TenantId` with itself, so it isolated nothing. GAP-CHAT-01: "The TenantId field is required" for a client that left it out.
**Apply to:** shared DbContext bases, tenant isolation gates (check the generated SQL, not that some filter exists), requests with caller identity.
