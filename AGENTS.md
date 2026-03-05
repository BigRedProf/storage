# AGENTS.md – BigRedProf Dotnet Library

This repository is a BigRedProf .NET library.

This file defines expectations for AI agents and contributors.

---

## Authoritative Coding Standards

All formatting, organization, naming, nullability, and defensive programming
rules are defined in:

    CODING_GUIDELINES.md

That document is the authoritative source of truth.

If there is any conflict between this file and CODING_GUIDELINES.md,
follow CODING_GUIDELINES.md.

---

## Build Instructions

The root of the source code is the ./src directory.

Restore and build:

	dotnet restore ./src/<solution-name>.sln
	dotnet build -c Release ./src/<solution-name>.sln

Run tests (if present):

	dotnet test ./src/<solution-name>.sln

The SDK version is pinned in `global.json`.

If a GitHub Packages feed is required, the environment variable
`GITHUB_PAT_PACKAGE_REGISTRY` must be configured.

---

## Architectural Expectations

Architectural rules are defined by the specific repository.

Contributors must:

- Preserve backward compatibility of public APIs unless explicitly approved.
- Avoid implicit behavior and hidden side effects.
- Favor determinism and explicitness.
- Keep public contracts stable.
- Treat serialization and persistence boundaries as long-lived commitments.

Repository-specific architectural rules should be documented in the
repository README.

---

## Testing Expectations

- All behavior changes must include or update tests.
- Tests must be deterministic.
- Never use randomness in tests.
- Prefer fixed GUIDs, timestamps, and constants.
- Avoid environment-dependent tests unless explicitly marked as integration tests.

---

## What NOT To Do

- Do not change public APIs without explicit instruction.
- Do not introduce implicit behavior.
- Do not break backward compatibility without discussion.
- Do not modify serialization formats casually.

---

## When Unsure

Ask before:

- Changing schemas
- Modifying serialization
- Altering public contracts
- Introducing new architectural patterns
