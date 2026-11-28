---
status: adr:accepted
---

# ADR-004: A push releases only when it changes pubspec.yaml

| | |
|---|---|
| **Status** | `adr:accepted` |
| **Date** | 2026-11-29 |

## Context

[ADR-003](003-publishing-workflow.md) published whenever `main` held a version that was not on
pub.dev, whatever the push changed. The developer wants every push tested, and a release only from a
change to `pubspec.yaml`.

## Decision

Testing and publishing are one workflow. It tests every push to `main`. The release follows the tests
only when the push changed `pubspec.yaml` and its version is not on pub.dev. A run started by hand on
`main` skips the comparison with the push, to retry a release. The rest of ADR-003 stands.

## Consequences

- A push that leaves `pubspec.yaml` alone never publishes.
- After a failed release, a fix that does not change `pubspec.yaml` needs a run started by hand.

## Alternatives considered

- **Publish whenever the version is missing on pub.dev:** retries by itself, but any later push can
  publish.
