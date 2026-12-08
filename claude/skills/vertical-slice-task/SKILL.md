---
name: vertical-slice-task
description: Plan and deliver one feature as a complete vertical slice — backend (entity, CQRS, API), React or Blazor front end, permissions/feature gating, tests — in LawyerSecretary, BaseCMS or other BaseMVS-family apps. Use when the user asks for a feature or a task list of features.
---
<!-- dev-env -->
# Vertical-slice task

One slice = something a user can do end to end, built, tested and gated. Never split by layer ("all entities first").

## Plan (short, before coding)
Write it in `.agents/plans/` per `PLAN_CONVENTION.md` only if the repo uses that and the feature is multi-step; otherwise a 5–10 line plan in chat:
1. Domain/data: entities and migration (`ef-entity`).
2. Application: commands/queries (`cqrs-feature`, `paged-query`).
3. API: controller actions + permission constants + Swagger tags.
4. Front end: page/screen, API client, forms with the same validation rules, Arabic/English resources and RTL.
5. Gating: permission seed, feature/subscription flag when the app is subscription-based (LawyerSecretary reuses BaseMicroservices-style features and plans).
6. Tests: handler unit tests for rules, one integration/API test for the happy path + one auth failure.
7. Memory: decision/known-issue entries (`agents-memory`).

## Build order
Backend → `build-test-runner` green → front end → front-end build → full test run. Stop and report if a step fails twice.

## Done means
- Build and tests pass (show the summary line).
- Endpoint protected; UI hides actions the user lacks permission/feature for.
- No hard-coded UI strings (both languages present).
- Prototype parity: if the repo has a UI prototype (`prototype_app.html`), behaviour matches it or the difference is called out.

## LawyerSecretary specifics
Egyptian law is the reference for case types, POAs, deadlines and fees — flag anything legal you're unsure of instead of inventing it. Seat email belongs to one office only.
