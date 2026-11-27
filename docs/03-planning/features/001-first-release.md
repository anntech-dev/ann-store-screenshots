---
status: plan:drafting
feature: First release - the test helpers, the screenshot driver and an example app
---

# Planning: 001 — First release

| | |
|---|---|
| **Status** | `plan:drafting` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md), [DRIV](../../01-requirements/002-driver.md), [CONT](../../01-requirements/003-plugin-contract.md) |
| **GitHub Issue** | — (open one on approval) |
| **Last updated** | 2026-11-28 |

## Plan basis

[ADR-001](../../02-decisions/001-independent-repository.md) applies: no `ann_*` dependency, git tag
release.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00010 | Entry point by flavor | widget test |
| REQ-CAPT-00020 | Start the app | widget test, real run |
| REQ-CAPT-00030 | Named screenshots, once each | widget test with a fake capture, real run |
| REQ-CAPT-00040 | Runs without the driver | real run |
| REQ-CAPT-00050 | Wait for a widget, fail on time-out | widget test |
| REQ-DRIV-00010 → 00050 | Driver | unit tests with sample images, real run |
| REQ-CONT-00010 → 00030 | Inputs and outputs | unit tests, real run |

## Open questions (default shown)

| # | Question | Default |
|---|---|---|
| OQ1 | Public names | `annIntegrationTests`, `AnnTestContext`, `startApp`, `shot`, `pumpUntilFound`, `annIntegrationDriver` |
| OQ2 | How long `shot` waits before capture | pump until settled with a 200 ms step; a single 200 ms frame when asked |
| OQ3 | Lowest supported Flutter | the constraint in `pubspec.yaml`, confirmed in STEP-00 |
| OQ4 | Platforms | Android and iOS |

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/ann_flavor_test.dart`, `lib/src/` |
| Driver | `lib/driver.dart`, `lib/src/` |
| Tests | `test/` |
| Example | `example/` |
| Documents | requirements, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

## Impacted tests

Only `test/version_test.dart` exists; it stays.

## Implementation order

```
STEP-00  Probe on an Android emulator and an iOS simulator: takeScreenshot under flutter test and under flutter drive, captured size compared with the screen size, alpha channel, lowest Flutter version. Record the results here
STEP-01  Settle the open questions; requirements to req:review, then req:approved
STEP-02  Tests first (failing)
STEP-03  Test side
STEP-04  Driver
STEP-05  Example app coverage: create the app and its screenshot test; run it with flutter drive and flutter test on both platforms
STEP-06  Gap check against the requirements
STEP-07  User guide review: installation, usage, API, README
STEP-08  Version 0.1.0 and changelog
STEP-09  make check
⏸ GATE   Developer reviews the saved screenshots
STEP-10  Pull request; after merge, tag v0.1.0
```

## Breaking changes

None: first release.

## Risks

- A capture may not cover the whole screen, for example without the system bars. STEP-00 comes first
  because that changes what the requirements can promise.
- `image` decoding large tablet captures may be slow; measure in STEP-05.
