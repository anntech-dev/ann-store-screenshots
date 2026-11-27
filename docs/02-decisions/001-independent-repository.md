---
status: adr:accepted
---

# ADR-001: An independent public repository

| | |
|---|---|
| **Status** | `adr:accepted` |
| **Date** | 2026-11-28 |

## Context

Apps need shared helpers for integration tests and store screenshots. The Ann Flavor tools run tests
on devices and upload results, but the test helpers are useful without them.

## Decision

`ann_flavor_test` lives in its own public repository, with its own requirements, plans, tests and
versions. It does not depend on `ann_flutter_flavor` or any other `ann_*` package, and it is not a
mirror or a submodule of another repository. The only link to the Fastlane plugin is
[REQ-CONT](../01-requirements/003-plugin-contract.md).

It is consumed as a git dependency pinned to a tag. Publishing to pub.dev can follow later.

## Consequences

- Releases do not wait for other tools.
- A change to the shared agreement must be coordinated across two repositories.
- Projects update the tag in their `pubspec.yaml` to upgrade.

## Alternatives considered

- **Inside the tools repository, mirrored to a public one:** shared releases and rules, which this
  package does not need.
- **A git submodule:** the parent's rules would apply inside it, and each release would need a second
  commit in the parent.
