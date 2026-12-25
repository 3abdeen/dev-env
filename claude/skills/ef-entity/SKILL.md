---
name: ef-entity
description: Add or change an EF Core Code First entity — domain class on the repo's base types, IEntityTypeConfiguration, DbSet, migration — in BaseMVS-family apps or a BaseMicroservices service.
---
<!-- dev-env -->
# EF Core entity (Code First)

Read the repo's `.agents/memory/03-persistence-ef.md` (or the service's equivalent) first if it exists.

## 1. Domain class — reuse the repo's base types, never re-declare audit fields
| Repo | Base types |
|---|---|
| BaseMVS family | `AuditBase<TId>` / `ModelBase<TId>` (CreatedDate, ModifiedDate, CreatedBy/CreatedById, ModifiedBy/ModifiedById, LastModifiedAction); `HasDomainEventsBase` for events |
| BaseMicroservices | `Entity<TId>` (protected `Id` setter — set in ctor/factory), `AuditableEntity<TId>`, `AggregateRoot<TId>`; `ISoftDeletable`, `IMultiTenant` (`string? TenantId`) |

- Behaviour lives on the entity (factory method + intent-named methods), not in handlers setting properties one by one, where the repo already does this.
- Translatable content: parent + `Translations` child entity (BaseCMS Faq pattern) when the repo uses it.
- `DateTime` vs `DateTimeOffset`: match the base type in use.

## 2. Configuration — one `IEntityTypeConfiguration<T>` per entity, in the configurations folder the repo uses
- Explicit max lengths, required flags, precision for money (`HasPrecision(18,2)`), indexes for filter/sort columns, unique constraints.
- Relationships with explicit `OnDelete` (default to `Restrict` for anything with history).
- Enum or lookup: an enum only when code has a rule for every value (status, contract kind). A list a customer may extend or rename (jobs, document types, reasons) is a per-tenant lookup entity: fixed `Code`, translations, `DisplayOrder`, `IsActive`, seeded starters, never deleted. Pattern: Baraem `StaffListItem`.
- Enums: follow the repo (string conversion vs int).
- Never put configuration attributes on domain classes.

## 3. Wire up
- `DbSet<T>` on the context (and its interface, e.g. `IBaseCmsDbContext`), or register the repository the service uses.
- Seed data via the repo's seeding mechanism, not migrations with hard-coded IDs unless the repo already does that.

## 4. Migration
- `dotnet ef migrations add <Name> --project <Infrastructure> --startup-project <Api>` — name describes the change.
- Use `--no-build` only after a build that succeeded: after a failed one it writes an empty migration from the old DLLs, without a word.
- Read the generated migration: no unexpected drops/renames (a rename that shows as drop+add loses data → fix with `RenameColumn`).
- Applying it (`dotnet ef database update`) needs the user's approval (the guard will ask).

## 5. Verify
`build-test-runner` → build + tests. Report the migration name and any data-affecting operations it contains.
