# Coding Conventions
Follow these conventions unless the user explicitly instructs otherwise.

## C# / .NET

### Naming

| Element | Convention |
|---|---|
| Class | `PascalCase` |
| Abstract class | `PascalCase`, `Abstract` prefix or descriptive (not `Base` unless that's the actual name) |
| Interface | `IPascalCase` |
| Sealed class | `PascalCase` + `sealed` for concrete types not designed for inheritance |
| Struct | `PascalCase`, prefer `readonly` |
| Record struct | `readonly record struct` |
| Record class | `record class` |
| Sealed record (DTOs) | `sealed record` |
| Enum + members | `PascalCase` |
| Type parameter | `TPascalCase` |
| Exception | `Exception` suffix |
| Public property | `PascalCase` |
| Private field | `_camelCase` |
| Constant | `PascalCase` |
| Parameter / local | `camelCase` |
| Async method | `Async` suffix (only on genuinely async methods) |
| Boolean method | `Try`/`Is`/`Has`/`Should` prefix |
| DbSet | `PascalCase` plural |
| Delegate | Prefer `Func`/`Action` over custom `delegate` |
| Generic constraint | `where T :`, prefer explicit constraints (e.g. `where T : notnull`) |

### Constraints

- Avoid boxing in runtime and hot paths; one-time startup boxing is acceptable. Analyze frequency and prefer generics, `Span<T>`, `stackalloc` and zero-allocation alternatives.
- Prefer immutability, local state and pure functions. Encapsulate necessary shared mutable state.
- Prefer arrays for fixed-size data; use `List<T>` only when elements must be added or removed.
- Prefer LINQ > `foreach` > `for`. In hot paths, prefer indexed `for (var i = 0; ...)` to avoid enumerator allocations.
- Use enums for fixed value sets and named constants instead of magic numbers/strings.
- Fix workarounds and awkward designs rather than justifying them with paragraph-long comments. A hack is not a solution.

### Language Features (.NET 10 / C# 12+)

- Always use file-scoped namespaces and primary constructors by default. Constructors only initialize fields/properties; no heavy initialization, threads or subsystem setup.
- Prefer guard clauses and early returns; use pattern matching and switch expressions extensively.
- Use `with` for record copies, `required` for mandatory properties, collection expressions, `in` for readonly struct references and `out` for contextual returns.
- Use `InternalsVisibleTo` for test access.

```csharp
public sealed class Renderer(string format) {
    private readonly string _normalized = format.ToUpperInvariant();
}

public void Process(Order? order) {
    if (order is null) throw new ArgumentNullException(nameof(order));
    if (order.Items.Count == 0) return;
    if (!order.IsPaid) {
        NotifyUnpaid(order);
        return;
    }
    Ship(order);
}

return status switch {
    true when success => State.Done,
    true => State.Failed,
    false => State.Skipped
};
```

## Project Structure

Always use `.slnx`, never `.sln`.

### Layout and Namespaces

```text
src/<Module>/                 # Production source
test/<Module>/                # Tests (never tests/)
samples/<Module>/             # Stand-alone samples (optional)
benchmarks/<Module>/          # Benchmarks (optional)
src/<Module>.Ext.<Feature>/   # Extension libraries
backend/src/<Domain>.API/     # Web API host
backend/src/<Domain>.DB/      # Database layer
backend/src/<Domain>.CLI/     # Optional CLI
backend/test/<Domain>.Tests/  # Backend tests
```

Namespaces mirror the folder hierarchy: `<Root>.<Domain>.<Layer>[.<SubFolder>]` (e.g. `<Root>.<Domain>.API.Services.Impl`, `<Root>.<Domain>.DB.Schema`, `<Root>.<Module>.Ext.<Feature>`). C# subfolders use `PascalCase`.

### File Naming

| Artifact | Convention | Do | Don't |
|---|---|---|---|
| C# file | Matches type name exactly | `RingBuffer.cs` → `class RingBuffer` | `ring_buffer.cs` |
| One type per file | File name = type name | `IPort.cs` → `interface IPort` | multiple types in one file |
| DTO file | `<Domain>DTOs.cs` (grouped) | `AuthDTOs.cs` | `AuthResponse.cs` (for a single small DTO) |
| Endpoint file | `<Name>Endpoints.cs` | `AuthEndpoints.cs` | `Auth.cs` |
| Service interface | `I<Name>Service.cs` or `I<Name>.cs` | `IStorageService.cs` | `StorageServiceInterface.cs` |
| Service impl | `<Name>Service.cs` or `<Name>.cs` | `MinioStorageService.cs` | `MinioStorageServiceImpl.cs` |
| DbContext | `<Domain>DbContext.cs` | `AppDbContext.cs` | `DbContext.cs` |
| Options | `<Name>Options.cs` | `StorageOptions.cs` | `StorageConfig.cs` |
| Test file | `<ClassName>Tests.cs` | `RingBufferTests.cs` | `RingBufferTest.cs` |
| CLI command | `<Name>Command.cs` | `RecordCommand.cs` | `Record.cs` |

### Directory.Build.props

Use nested `Directory.Build.props` files at the root and in `src/`, `test/`, `samples/` and `benchmarks/` as applicable.

- Each nested file explicitly imports its parent first (`<Import Project="../Directory.Build.props" />` for a direct parent); MSBuild does not merge ancestor props automatically.
- Define settings at the highest applicable scope; keep category defaults in their own directory. Never duplicate inherited settings.
- Shared defaults: `TargetFramework=net10.0`, `ImplicitUsings=enable`, `Nullable=enable`. Enable `TreatWarningsAsErrors` for production and test projects; other scopes follow their own defaults.
- Set `AssemblyPrefix` at the root (e.g. `Shiron`); derive assembly names and namespaces in shared props:

```xml
<AssemblyName>$(AssemblyPrefix).$(MSBuildProjectName)</AssemblyName>
<RootNamespace>$(AssemblyName)</RootNamespace>
```

Test defaults and shared dependencies in `test/Directory.Build.props`:

```xml
<Project>
  <Import Project="../Directory.Build.props" />
  <PropertyGroup>
    <IsTestProject>true</IsTestProject>
    <IsPackable>false</IsPackable>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" />
    <PackageReference Include="xunit.v3" />
    <PackageReference Include="xunit.runner.visualstudio" PrivateAssets="all" />
    <Using Include="Xunit" />
  </ItemGroup>
</Project>
```

### .csproj Conventions

- Use `Microsoft.NET.Sdk` for libraries, tests, samples, benchmarks and CLIs; `Microsoft.NET.Sdk.Web` for web hosts. API libraries may use `Microsoft.NET.Sdk` with a `Microsoft.AspNetCore.App` framework reference.
- Executable samples, benchmarks and CLIs use `OutputType=Exe` unless inherited.
- Include only project-specific properties, references, resources and build items. Override inherited settings only when necessary. Use relative project references and central package versions (see Package Management).

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <ItemGroup>
    <ProjectReference Include="../Elara.Core/Elara.Core.csproj" />
    <PackageReference Include="Microsoft.AspNetCore.OpenApi" />
  </ItemGroup>
</Project>
```

## Backend / Web API

### Minimal APIs

No controllers. Endpoints are `public static` classes with extension methods.

```csharp
namespace My.API.Endpoints;

public static class AuthEndpoints {
    public static void MapAuthEndpoints(this IEndpointRouteBuilder app) {
        var group = app.MapGroup("/api/auth").WithTags("Authentication");
        group.MapGet("/discord", (IAuthService authService) => {
            // handler
        });
    }
}
```

### Program.cs Order

1. Environment loading → `WebApplication.CreateBuilder(args)`
2. `AddDbContext` → `Configure<TOptions>` → service registration → auth setup
3. `AddOpenApi` → JSON options → CORS → `builder.Build()`
4. OpenAPI UI (dev only) → `UseCors` → `UseAuthentication` → `UseAuthorization`
5. Endpoint mapping → DB migration on startup → `app.Run()`

### Data Layer (EF Core)

- PostgreSQL via Npgsql; EF Core 10.0, code-first, migrations.
- `Guid.CreateVersion7()` for IDs; Fluent API inline in `OnModelCreating`, never separate `IEntityTypeConfiguration<T>`.
- Primary constructor DbContext; mandatory entity properties use `required`, collections use `[]`.

```csharp
public abstract class BaseEntity {
    public Guid Id { get; set; } = Guid.CreateVersion7();
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
```

### Services and DTOs

- Interfaces in `Services/`, implementations in `Services/Impl/`. Register via `AddScoped<IService, Service>()`; hosted services via `AddHostedService<T>()`.
- DTOs are positional `sealed record` types grouped by domain in `<Domain>DTOs.cs`.

```csharp
public sealed record AuthResponse(string AccessToken, string RefreshToken, int ExpiresIn, UserDto User);
public sealed record UserDto(Guid Id, string Username, string? AvatarUrl);
```

### Plugin System

```csharp
public abstract class Plugin(string group, string name, string version) {
    public abstract void Initialize();
    public abstract void Dispose();
}
```

### API Docs

OpenAPI + Scalar UI (dev only), with API title and `ScalarTheme.Purple`.

## Frontend (TypeScript / React)

### Constraints

- **ALWAYS use `pnpm`** (and `pnpx` / `pnpm dlx`) for all JS/TS operations — never `npm` or `yarn` unless explicitly instructed.
- **NEVER write JavaScript.** Always write fully typed TypeScript with strict types. If you hit a circular or unresolvable type situation where `any` seems necessary, **stop and ask the user** before using it.

### TS Config (base)

Strict mode. All TS projects extend `tsconfig.base.json` — see that file for the exact compiler flags.

### App Structure

```
apps/<domain>-web/
├── src/
│   ├── api/          # Generated API client (Orval)
│   ├── components/   # React components
│   ├── hooks/        # Custom hooks
│   ├── lib/          # Utilities
│   ├── routes/       # TanStack Router files
│   ├── styles/       # CSS
│   ├── types/        # TypeScript types
│   └── main.tsx
├── biome.json
├── components.json   # shadcn/ui
├── orval.config.ts
├── vite.config.ts
└── tsconfig.json
```

### Tech Stack

React 19, Vite, TypeScript 5.7+, TanStack Router + Query, Orval + native fetch, Tailwind CSS v4, shadcn/ui + Radix UI, Biome, pnpm, Nx.

### Package Scope

`@<scope>/<name>`, referenced via `"workspace:*"` for internal packages.

App folders: `kebab-case`. Source subfolders: `lowercase`.

## Testing

### Testing Order (All Projects)

1. Unit tests. If not feasible, improve the architecture and write unit tests.
2. Integration tests for real boundaries and behavior not proven in isolation.
3. End-to-end tests, primarily for UI behavior.

Keep services and granular components independently unit-testable. Prefer fast, focused unit tests. Do not require browser infrastructure to prove service correctness, add redundant integration tests for simple stitching, or test framework guarantees and trivial wrappers. Test application-specific logic first.

### Framework and Structure

- xUnit v3 + `[Fact]`; regular xUnit assertions only, never FluentAssertions. Use `coverlet` for coverage and Testcontainers for integration.
- One test class per source class in `test/<Module>/`; use `<Module>.Tests.csproj` and `<Class>Tests.cs`. Keep mocks/fixtures in private nested classes.
- Test data in `Data/`, copied to output:

```xml
<None Update="Data\**\*">
    <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
</None>
```

| Element | Convention | Do | Don't |
|---|---|---|---|
| Test class | `<ClassName>Tests` | `RingBufferTests` | `RingBufferTest`, `Tests` |
| Test method | `Method_Scenario_Expected` | `ParseCollection_Valid_ReturnsItems` | `TestParse` |

## Performance (.NET Library)

| Pattern | Use When | Example |
|---|---|---|
| `AggressiveInlining` | Hot paths | `[MethodImpl(MethodImplOptions.AggressiveInlining)]` |
| `ArrayPool<T>` | Temp arrays | `ArrayPool<double>.Shared.Rent(count)` + `Return` in `finally` |
| `Span<T>` / `stackalloc` | Small buffers | `Span<byte> buf = stackalloc byte[16];` |
| Volatile snapshot arrays | Lock-free reads | `volatile T[] _snapshot` + `lock` for writes, iterate snapshot for reads |
| `ISpanFormattable` | Allocation-free formatting | Implement `TryFormat` on structs |
| `string.Create` | Allocation-free string building | `string.Create(length, state, static (span, s) => ...)` |
| `ConcurrentDictionary`/`ConcurrentBag` | Thread-safe collections | Instead of `lock` + `Dictionary` |
| `AsyncLocal<T>` | Flow-aware context | Across async boundaries |
| `ValueTask<bool>` | Sync+async hybrid | Avoid `Task` allocation on sync completions |

## Benchmarks

- **BenchmarkDotNet**, console apps
- One project per module in `benchmarks/<Module>/`
- `benchmarks/All/` aggregates all by referencing them
- Results in `BENCHMARKS.md`

## Documentation

- XML doc comments (`///`) on all public APIs; use `<inheritdoc/>` on interface implementations. Single-line summaries are fine: `/// <summary>Short description.</summary>`. Document parameters and return values where applicable.
- DocFX for API docs (`docs/docfx.json`); `README.md` for project overview. REST API docs and benchmark results follow their respective sections.

## Package Management

- Resolve current versions via `dotnet add package <PackageName>` or `pnpm add <package-name>`; never hardcode versions manually.
- NuGet CPM: `<PackageVersion>` in `Directory.Packages.props`, bare `<PackageReference Include="..."/>` in `.csproj`; never inline `Version` or use `packages.config`.
- pnpm workspace in `pnpm-workspace.yaml`; use the frontend package scope conventions.
- NEVER delete or modify lock files (`pnpm-lock.yaml`, `packages.lock.json`) without asking the user first.

## Infrastructure

### Docker Compose

In `docker/`. Services typically include PostgreSQL, object storage (MinIO), admin UI.

Bucket policies: public read for assets, private for user data.

### Environment Variables

Pattern: `<DOMAIN>_<CONCERN>_<SETTING>`

```
MUTILS_MINIO_ENDPOINT
MUTILS_JWT_SECRET
POSTGRES_DB
```

`.env` (gitignored) + `.env.example` as template. Loaded via `DotNetEnv`.

## Git, Build & CI

| Branch | Purpose |
|---|---|
| `main` | Stable |
| `dev` | Temporary changes; usually mirrors main |
| `feat/<scope>-<detail>` | Features (e.g. `feat/pipeline-di`) |
| `<scope>-types` | Exploration (e.g. `pipeline-types`) |

SDK in `global.json` with `rollForward` and `allowPrerelease`. Always build and test locally in Release before pushing:

```bash
dotnet restore
dotnet build --configuration Release
dotnet test --configuration Release --verbosity minimal
```

- GitHub Actions: build+test (`restore` → `build Release` → `test Release`), cross-platform on main; separate quality gate (`build /p:TreatWarningsAsErrors=true`, no tests).
- Ignore `bin/`, `obj/`, IDE dirs, `BenchmarkDotNet.Artifacts/`, logs. LF via `.gitattributes` and `.editorconfig`.
- Root scripts: `lint`, `format`, `build`, `dev`, `migrate`, `clean`, all via `nx run-many`.

## Tooling

- `.editorconfig` for C# and general formatting; Biome (`biome.json`) for JS/TS; `mise.toml` for tool versions; local infrastructure in `docker/docker-compose.yml`.
- Use Nx for monorepos. Always include a root `nx.json`; prefer inferred/Crystal targets from native tool configs. Avoid per-project `project.json` unless a target cannot be inferred.

Baseline `nx.json` (retain the cache inputs and plugin settings):

```json
{
    "$schema": "./node_modules/nx/schemas/nx-schema.json",
    "namedInputs": {
        "default": ["{projectRoot}/src/**/*", "{projectRoot}/apps/**/*", "sharedGlobals"],
        "production": [
            "default",
            "!{projectRoot}/**/*.Tests/**/*",
            "!{projectRoot}/**/{bin,obj}/**/*",
            "!{projectRoot}/**/?(*.)+(spec|test).[jt]s?(x)?(.snap)",
            "!{projectRoot}/tsconfig.spec.json",
            "!{projectRoot}/src/test-setup.[jt]s"
        ],
        "sharedGlobals": []
    },
    "plugins": [
        {
            "plugin": "@nx/js/typescript",
            "options": {
                "typecheck": { "targetName": "typecheck" },
                "build": { "targetName": "build", "configName": "tsconfig.lib.json" }
            }
        },
        { "plugin": "@nx/dotnet" },
        { "plugin": "@nx/vite/plugin" }
    ],
    "neverConnectToCloud": true,
    "analytics": false,
    "parallel": 8
}
```

---

# Commit Conventions

Follow these steps in order when asked to commit. Step 1 may be skipped when committing work you just performed. Commit regularly in user-requested autonomous mode.

1. **Sanity check:** inspect `git status` and diff for unwanted or sensitive files (`node_modules/`, `bin/`, `obj/`, `.env`; `.env.example` is safe). If found, stop and ask whether to proceed or add them to `.gitignore`. Wait for explicit approval.
2. **Draft:** analyze approved changes and prepare the commit message using the schema below.
3. **Format:** run `pnpm format` for JS/TS and `dotnet format` for C#; wait for completion.
4. **Commit:** stage using `git add -A` unless explicitly instructed otherwise. Commit with the drafted message, verify success and output the commit log.

Format: `<type>[optional scope]: <description>` with an optional body.

- Use conventional types (`feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `build`).
- Capitalize the first word of the description and use past tense.
- Keep descriptions concise and in proper English. Include a body only when the header cannot adequately explain complex changes.

```text
feat(client): Added routing
fix: Fixed docker builds
refactor(api): Extracted authentication logic
```

**NEVER push without explicit user permission.**

---

# Wiki Knowledge Base

`Wiki/` is a shared, human-curated Obsidian notebook for knowledge costly to rediscover and documentation for substantial personal projects, not a task log.

## Access

- Always use `/home/shiron/documentation/Wiki` as the absolute Wiki root, regardless of the current project or worktree. All Wiki paths below are relative to this root.
- Read and modify vault content only within this Wiki. Never access the underlying vault directly, traverse outside the Wiki, follow symlinks outside it or modify Obsidian configuration or vault Git metadata.
- If the Wiki is unavailable, report it; never create a substitute in a project or worktree.

## Structure and Naming

```text
Wiki/
├── Wiki.md
├── Software Engineering/
│   ├── Software Engineering.md
│   ├── Architecture/
│   ├── Algorithms/
│   ├── Languages/
│   └── Frameworks/
├── Infrastructure/
│   ├── Infrastructure.md
│   ├── Networking/
│   └── Containers/
├── Projects/
│   ├── Projects.md
│   └── <Project>/
│       └── <Project>.md
└── Gaming/
    └── Gaming.md
```

- Extend by domain and subject; general knowledge belongs in its domain, project-specific knowledge under `Projects/`. Each populated folder has a same-named hub; `Wiki.md` is the root.
- English sentence case for filenames and headings; preserve proper nouns and acronyms. Distinguishable filenames describe subjects, not tasks; no dates, version suffixes, numbering or statuses. The filename is the title; no duplicate H1.
- Preserve existing domain layouts until explicitly migrating them. No unrelated moves, empty folders or placeholders.

| DO | DON'T |
|---|---|
| `Podman DNS conflicts.md` | `Investigation 2026-11-30.md` |
| `Tunnel clearance validation.md` | `Elara Fix Part 2.md` |
| `PostgreSQL connection pooling.md` | `Database Notes.md` |

## Frontmatter

Every note uses these exact keys, order and value types (including empty lists):

```yaml
---
type: solution
status: unreviewed
confidence: verified
created: 2026-11-30
updated: 2026-11-30
tags: []
aliases: []
projects: []
---
```

- `type`: `hub`, `concept`, `solution`, `decision`, `investigation`, `pitfall`, `reference`, `documentation`.
- `status`: `unreviewed`, `recommended`, `required`, `discouraged`, `avoid`, `superseded`.
- `confidence`: `verified`, `inferred`, `speculative`, `not-applicable` (e.g. hubs).
- Dates are ISO 8601 dates; preserve `created`, update `updated` on substantive changes.
- `tags`: lowercase kebab-case without `#`; `aliases`: genuine alternative names; `projects`: quoted wiki links to existing project hubs.
- Reuse existing tags and aliases where applicable. Do not invent properties or enum values. Use actual dates and confidence supported by evidence.

## What Belongs in the Wiki

| DO retain | DON'T retain |
|---|---|
| Findings from source digging, debugging and experiments | Information readily available in official documentation |
| Knowledge synthesized from multiple or obscure sources | Generic tutorials, API references and copied documentation |
| Undocumented behavior, limitations and edge cases | Routine changes and straightforward fixes |
| Difficult solutions, failed approaches and why they failed | Task logs, progress reports and conversation summaries |
| Non-obvious project constraints, decisions and rationale | Duplicates of existing project documentation |
| Workarounds, hacks, consequences and technical debt | Raw research, unsupported speculation and filler |

Preserve meaningful details: causes, reasoning, alternatives, measurements, applicable versions, verification and source links. Distinguish observations from assumptions. Documenting a workaround does not authorize using it.

## Project Documentation

- Document substantial personal projects under `Wiki/Projects/<Project>/` as user-facing products, even for personal use. Use `type: documentation`, topic-based pages and project hubs. This is an exception to the retention criteria.
- Cover purpose, setup, usage, configuration, features, limitations and custom API entry points, patterns and non-obvious contracts. Provide small working examples so agents can consume projects without reverse-engineering source.
- No duplicated documentation, generated API docs, exhaustive member listings, source dumps, internals, development history or unimplemented features. Verify against implementation and update when public behavior changes.
- Small stand-alone libraries are exempt from Wiki documentation; retain qualifying technical findings and keep usage documentation in the repository.

## Style and Links

- Write concise, natural notebook prose without losing technical detail. Use meaningful headings, short paragraphs, lists, tables and code as appropriate; no rigid report template, generic introductions/conclusions, redundant summaries, excessive bold/italic or AI filler.
- Embed `[[Wiki Links]]` naturally where they provide context. Use aliases for readability and path-qualified links for ambiguity. Link existing explanations instead of duplicating them.
- Hubs introduce their subject and organize contextual links. Every note must be reachable from the root; preserve incoming/outgoing links when restructuring. No `See Also` / `Related Pages` dumps, forced relationships, redundant reciprocal links, dangling links or link quotas.

## Governance and Workflow

New notes default to `unreviewed` (evaluate before adopting). All other statuses are user-controlled:

| Status | Meaning |
|---|---|
| `recommended` | Prefer the approach |
| `required` | Follow within its scope |
| `discouraged` | Prefer alternatives |
| `avoid` | Do not use the approach |
| `superseded` | Consult the linked replacement |

- Preserve user annotations and statuses. Report conflicting directives; never silently bypass them.
- Before investigating, consult relevant hubs, notes and backlinks; use targeted searches, never read the whole Wiki indiscriminately.
- Before finishing non-trivial work, retain qualifying findings. Search for overlaps, refine existing notes, preserve useful history/rejected approaches/rationale and link replacements in context. Update hubs, verify metadata and links, and report created/updated notes.
