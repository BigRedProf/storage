# Foundation Scripts (DO NOT EDIT casually)

This directory contains **shared, universal** scripts used across BigRedProf repositories.

These scripts are intended to be stable, boring, and reusable.
Most repo-specific behavior must live in `.codex/setenv.sh` (per-repo),
and per-repo wrappers in `.codex/*.sh`.

## What this directory is

- A **shared foundation** for Codex setup/maintenance/build/test workflows.
- A place to centralize common logic:
  - pretty logging
  - .NET installation (SDK + optional runtimes)
  - NuGet cache + GitHub Packages registration
  - small `dotnet` wrappers used by build/test scripts

## What NOT to do

- **Do not add repo-specific paths** (solutions, projects, test targets) here.
- **Do not hardcode Digihouse-specific behavior** here.
- **Do not change install behavior** unless you are intentionally updating the shared standard.
- Avoid introducing new dependencies or “clever” logic.

If you think you need to change foundation behavior, prefer:
1. Add configuration knobs (environment variables) that can be set in `.codex/setenv.sh`
2. Keep defaults safe and predictable

## How repos configure behavior

Each repository may provide:

- `.codex/setenv.sh` (optional)
  - Defines environment variables consumed by foundation scripts.

Common variables:

- `BRP_DOTNET_ROOT` (default: `$HOME/.dotnet`)
- `BRP_DOTNET_RUNTIMES` (example: `7.0`, `7.0 8.0`)
- `BRP_BUILD_CONFIGURATION` (default: `Release`)
- `BRP_SOLUTIONS` (space-delimited list of solution paths for builds)
- `BRP_TEST_TARGETS` (space-delimited list of solution/project paths for tests)

Repos should also provide thin wrappers:

- `.codex/setup.sh` -> calls `foundation/setup.sh`
- `.codex/maintenance.sh` -> calls `foundation/maintenance.sh`
- `.codex/build.sh` -> calls `foundation/build.sh`
- `.codex/test.sh` -> calls `foundation/test.sh`

## Script responsibilities

- `setup.sh` / `maintenance.sh`:
  - Prepare the environment only (SDK, runtimes, NuGet, tools).
  - **Do not restore/build/test.**

- `build.sh`:
  - Restore + build the targets specified by `BRP_SOLUTIONS`.

- `test.sh`:
  - Restore + test the targets specified by `BRP_TEST_TARGETS`.

## If you need to customize

Do it in this order:

1. `.codex/setenv.sh` (preferred)
2. Repo `.codex/build.sh` / `.codex/test.sh` wrappers (if truly project-specific behavior is needed)
3. Foundation changes only when you are intentionally updating the shared standard

---
**Rule of thumb:** foundation is a toolkit; repo wrappers decide what to run.
