---
status: adr:accepted
---

# ADR-003: A workflow publishes new versions from main

| | |
|---|---|
| **Status** | `adr:accepted` |
| **Date** | 2026-11-29 |

## Context

Versions were published by hand. The developer wants a version that reaches `main` to be published
by GitHub, while the package stays on manual publishing on pub.dev. `main` accepts only pull
requests that a code owner approves.

## Decision

A workflow runs on every push to `main`. When the version in `pubspec.yaml` is not on pub.dev, it
runs the release checks, publishes with the sign-in stored in the repository secret
`PUB_CREDENTIALS`, and tags the commit `vX.Y.Z`.

Because the workflow creates the tag, creating `v*` tags is no longer limited to administrators.
Moving and deleting them still is.

Repository administrators can merge a pull request without a code owner's approval. The passing check,
the pull request itself and the protection against force pushes and deletion apply to them too.

## Consequences

- Merging a version change releases it, and a release cannot be deleted. The pull request review is
  the only approval, and an administrator can skip it, so one person can release alone.
- The secret can publish every package its owner can. Anyone with write access can use it in a
  workflow on any branch, without a review. Pull requests from forks cannot read it.
- The sign-in can expire or be revoked, and then has to be renewed.
- A release tag records a release and does not start one.

## Alternatives considered

- **pub.dev automated publishing from a tag:** stores no secret, but the package stays on manual
  publishing.
- **The secret in an environment limited to `main`:** keeps other branches from using it. The
  developer chose a repository secret.
- **Publishing by hand:** the earlier way.
