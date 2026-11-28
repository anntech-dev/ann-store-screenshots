---
status: adr:accepted
---

# ADR-002: The package is named ann_store_screenshots

| | |
|---|---|
| **Status** | `adr:accepted` |
| **Date** | 2026-11-28 |

## Context

The package was developed as `ann_flavor_test`. That name suggests testing flavors and does not
mention screenshots, which are the purpose of the package. A flavor only selects the test function.
The name also suggests a dependency on `ann_flutter_flavor`, which the package does not have. A
published package cannot be renamed, and it had not been published.

## Decision

The package is `ann_store_screenshots`, in the repository `anntech-dev/ann-store-screenshots`. Where
[ADR-001](001-independent-repository.md) says `ann_flavor_test`, it means this package; the rest of
that decision stands. Public function and type names do not change.

## Consequences

- People can find the package by what it does.
- The name does not say that the same tests also run without saving screenshots.
- Links to the old repository name are redirected by GitHub.

## Alternatives considered

- **`ann_flavor_test`:** matches the `ann_` flavor packages, with the problems above.
- **`ann_screenshot_test`:** "screenshot test" often means visual regression testing.
- **`ann_store_shots`:** shorter and less clear.
