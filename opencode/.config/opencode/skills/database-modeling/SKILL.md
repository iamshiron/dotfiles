---
name: database-modeling
description: Design, implement, modify or review database schemas, persistent domain models, value mappings, constraints, relationships, queries and migrations, especially PostgreSQL and EF Core.
---

# Database design

Model the domain faithfully. Normalize to prevent inconsistencies, not to maximize table count.

## Semantic atomicity

- Values must be atomic at the domain level. A value may contain multiple components if they collectively represent one concept, have no independent identity or lifecycle, and are compared or replaced as a whole.
- Use cohesive value objects for such concepts: `Color32(R, G, B, A)`, `Resolution(Width, Height)`, `Position3f(X, Y, Z)`, `Money(Amount, Currency)`, `TimeRange(Start, End)`. Prefer immutable `readonly record struct` for small values. Enforce meaningful invariants across construction paths.
- Never flatten cohesive domain values into unrelated entity properties or create tables and synthetic IDs for values without independent identity. Model independently identifiable or related objects as entities.
- Prefer one physical column per atomic value when a lossless, appropriate representation supports required queries and constraints. Use multiple mapped columns or a native structured type when component-level access warrants it. The domain type must remain intact regardless of storage representation.
- Never pack independent entities, relationships or unrelated facts into a string, integer, array or JSON merely to obtain a single column.

## Relational modeling and integrity

- Start from a normalized relational model. Each fact must have one authoritative representation; avoid update, insertion and deletion anomalies. Denormalize deliberately for justified access patterns, caching or historical snapshots, with clear consistency semantics.
- Use meaningful names, correct cardinality, explicit ownership and deletion behavior. Use join tables for many-to-many relationships rather than serialized foreign key lists.
- Choose types, nullability, precision, units, time semantics and defaults according to actual domain requirements. Never use strings in place of suitable native types without justification. Never silently truncate or lose precision.
- Follow the canonical unit conventions in `AGENTS.md`. Each quantity must be persisted once in its canonical metric unit, subject to the exceptions in `AGENTS.md`; never add columns or stored derived values solely for alternative display units.
- Invariants must be enforced in the database wherever practical: primary keys, foreign keys, `NOT NULL`, uniqueness and check constraints. Application validation complements database constraints; it does not replace them.
- Indivisible multi-step changes must use transactions; competing updates must use appropriate concurrency control. Keep transaction scope intentional. Never depend on check-then-insert logic alone for uniqueness.
- Add indexes for actual query, join, filtering and ordering patterns. Avoid indiscriminate indexing, unnecessary materialization, N+1 queries and unbounded result sets. Measure significant query/performance claims.

## Identity and primary keys

- Generated identifiers must use UUIDv7 (`Guid.CreateVersion7()` in .NET). Never generate an ID for a record that already has a suitable natural identity.
- Use a natural primary key, including a composite key, whenever existing domain values or foreign keys uniquely, stably and unambiguously identify a record throughout its lifecycle. Use the smallest sufficient set of non-null key components; uniqueness must be guaranteed by the domain, not merely observed in current data.
- Key suitability must be evaluated for every table, regardless of its purpose. Account for precision, canonical representation, equality semantics, possible collisions and future changes to key values. If a natural key is unsuitable, use UUIDv7 and separately enforce any domain uniqueness constraints.
- Never add a surrogate ID merely to give every table an `Id` property, satisfy a generic base class or simplify ORM conventions. Configure natural and composite keys explicitly in the persistence mapping.

## EF Core conventions

- PostgreSQL via Npgsql, EF Core 10, code-first migrations. Follow the identity and primary key rules above. Primary constructor DbContext; mandatory entity properties use `required`, collections initialize with `[]`.
- Keep Fluent API configuration inline in `OnModelCreating`; never create separate `IEntityTypeConfiguration<T>` classes. Use `ConfigureConventions` for reusable value conversions and type-wide conventions.
- Prefer normal classes for identity-based tracked entities. Use a shared `BaseEntity` with `Guid Id` initialized by `Guid.CreateVersion7()` only for entities requiring generated IDs. Never inherit it for naturally keyed records. Add `DateTime CreatedAt` and `UpdatedAt` initialized by `DateTime.UtcNow` where needed; ensure update timestamps actually update when required.
- Domain values must have reusable EF Core adapters where mapping is required. Keep converters, comparers and mapping infrastructure in the persistence layer, not the domain. Never scatter manual conversion code or duplicate persistence-only properties across entities.
- Avoid generic repositories or wrappers that merely forward EF Core calls. Add an abstraction only for a meaningful application responsibility.

### Mapping selection

| Representation | Use when |
|---|---|
| Native provider type | The provider offers suitable semantics, precision and query support |
| `ValueConverter` | One atomic value has a lossless scalar representation |
| `ComplexProperty` | A structured value needs mapped/queryable components |
| Structured JSON mapping | Cohesive data genuinely benefits from document storage; query and integrity needs are supported |
| Owned entity | A dependent object requires entity semantics |
| Separate entity/table | Independent identity, relationships or lifecycle |

Prefer reusable converters registered by type. Verify translation, indexing, change tracking and query support for the chosen mapping; never assume arbitrary converted members are queryable. Use a `ValueComparer` where default equality or snapshot behavior is insufficient.

```csharp
public readonly record struct Color32(byte R, byte G, byte B, byte A = 255);

public sealed class Color32Converter()
    : ValueConverter<Color32, int>(
        color => (color.R << 24) | (color.G << 16) | (color.B << 8) | color.A,
        value => new Color32(
            (byte)((value >> 24) & 0xFF),
            (byte)((value >> 16) & 0xFF),
            (byte)((value >> 8) & 0xFF),
            (byte)(value & 0xFF))) { }
```

Register with `configurationBuilder.Properties<Color32>().HaveConversion<Color32Converter>()` in `ConfigureConventions`. A signed PostgreSQL `integer` preserves all 32 RGBA bits, including negative packed values. An entity exposes `Color32 Color`, not four independently mutable channels. Use another mapping if channel-level queries warrant it.

## Migrations and verification

- Review generated migrations and SQL for data loss, unintended renames, destructive changes, locks and incompatible defaults. Preserve existing data; use explicit rename/backfill and staged constraint changes where necessary. Never reset a database to hide migration problems.
- Follow the project's startup migration convention; consider concurrent startup, rollout and production safety before deployment. Never execute destructive operations without explicit authorization.
- Custom mappings must be tested for round-trip equality, boundary values, nullability, precision and change tracking as applicable. Test constraints, relationships, concurrency and relevant query translation against the actual provider using integration tests where needed.
- Validate schema creation and upgrades from relevant existing versions when practical. Report untested migrations, assumptions and known limitations.
