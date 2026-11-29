---
status: plan:complete
feature: Start an app whose first screen never stops animating
---

# Planning: 003 — Starting without settling

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md): REQ-CAPT-00020 (changed) |
| **GitHub Issue** | [DEF-011](https://github.com/anntech-dev/ann-store-screenshots/issues/11) |
| **Last updated** | 2026-11-29 |

## Plan basis

[ADR-004](../../02-decisions/004-release-on-pubspec-change.md) applies: merging the version change
releases it.

Facts from the package and the Flutter 3.50.1 sources:

- `startApp` waits for the app to settle twice: after the start function, and after preparing the
  capture.
- Each wait uses the default limit of `pumpAndSettle`, 10 minutes. The integration test binding sets
  no shorter test timeout.
- An app whose first screen has an endless animation, such as a loading indicator, a looping
  illustration or a live advertisement, therefore cannot take screenshots, and fails only after that
  limit.
- `shot` already has `settle: false` and a 10 second limit.

The 10 minute failure was then measured, as STEP-00 records.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00020 | Start the app, with or without settling | widget tests: time limit and message, start on an endless animation, error handler restored; real runs |

## STEP-00 results (2026-11-29)

A temporary probe with `flutter drive` on an iPhone 17 simulator (iOS 27.0), on a screen with an
endless animation:

| Check | Result |
|---|---|
| Today's `startApp` | failed after 10:00 with `pumpAndSettle timed out` |
| Frames for 2 seconds | 14 frames in 2.06 s (a 100 ms pump takes longer on a device) |
| Capture after that wait | saved, 1206×2622, 1 s later |

## STEP-05 and STEP-06 results (2026-11-29)

| Check | iPhone 17 simulator (iOS 27.0) | Android emulator (API 34, 1080×2220) | Apple TV simulator (tvOS 27.0, 1080p) |
|---|---|---|---|
| `drive`, flavor `free`: home and list identical to earlier releases | passes | passes | passes |
| `drive`, flavor `busy`: one screenshot of the endless first screen | passes | passes | passes |
| `test`, flavor `busy`: passes, nothing saved | passes | passes | passes |
| `startApp` without `settle: false` on that screen | fails after 60.3 s, naming `startApp` and `settle: false` | fails after 60.2 s, with the same message | not run |

Apple TV ran with `flutter-tvos` in place of `flutter`. The third `free` screenshot shows an
animation; on Android it differed from the earlier one only in the animated square.

Gap check: the requirement is covered by tests and by the runs above. The issue's criteria 1 to 5
are met, and 6 follows the merge. No gap in the code was found.

## STEP-10 results (2026-11-29)

- [Pull request 13](https://github.com/anntech-dev/ann-store-screenshots/pull/13) was merged by an
  administrator.
- The [publish workflow](../../releasing.md) published 0.3.0 to
  [pub.dev](https://pub.dev/packages/ann_store_screenshots) and tagged `v0.3.0` on commit `045bb9e`.
  This meets criterion 6 of the issue.

## Approach

`startApp` gains `settle`, true by default, like `shot`. Both of its waits follow it:

| `settle` | Each wait |
|---|---|
| true | until the app settles, at most 60 seconds, then fail naming `startApp` and `settle: false` |
| false | frames for 2 seconds in all, whatever the app draws |

The system bar handling on Android and the capture do not change. A test passes `settle: false` to
`startApp` and to each `shot` of an animating screen, and uses `pumpUntilFound` to wait.

Alternatives not chosen: detecting an endless animation and carrying on would give screenshots of a
screen that is still loading without saying so; a time limit parameter alone would still need the app
to settle.

## Decisions (developer, 2026-11-29)

The developer approved the plan and the requirement with every default below.

| # | Question | Decision |
|---|---|---|
| OQ1 | Name of the parameter | `settle`, as in `shot` |
| OQ2 | Time limit when settling | 60 seconds, fixed; longer than the 10 of `shot` because an app also starts up |
| OQ3 | Wait when not settling | 2 seconds, fixed |
| OQ4 | An app that replaces the error handler after that wait | not handled; the user guide says to set it in the start function |
| OQ5 | Version | 0.3.0, as an app needing more than 60 seconds to settle now fails |
| OQ6 | Devices | Android emulator and iPhone simulator; Apple TV if disk space allows |

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/src/capture/context.dart` |
| Driver | none |
| Tests | `test/capture/context_test.dart` |
| Example | `example/lib/main.dart`, `example/integration_test/app_test.dart`, `example/README.md` |
| Documents | requirement CAPT, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

The agreement with the Fastlane plugin (REQ-CONT) does not change.

## Impacted tests

`test/capture/context_test.dart`: tests are added; the expectations of the existing ones stay.

## Implementation order

```
STEP-00  Probe on a device: time the current failure on an endless first screen, and try the 2 second wait. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirement to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  startApp ✅ Implemented
STEP-04  Example app coverage: a flavor whose first screen never stops animating ✅ Implemented
STEP-05  Real runs: flutter drive and flutter test; earlier screenshots unchanged ✅ Implemented
STEP-06  Gap check against the requirement and the issue's acceptance criteria ✅ Implemented
STEP-07  User guide review: starting, animations, problems, API, README ✅ Implemented
STEP-08  Version 0.3.0, changelog, README and user guide install snippets ✅ Implemented
STEP-09  make check ✅ Implemented
⏸ GATE   Developer reviews the screenshots ✅ Approved (2026-11-29)
STEP-10  Pull request; merging it publishes 0.3.0, so it is merged only when the developer asks for the release ✅ Implemented
```

## Breaking changes

An app that needs more than 60 seconds to settle, and today passes because the limit is 10 minutes,
fails after this change.

## Risks

- A slow emulator could need more than 60 seconds for a first start.
- With `settle: false`, a screenshot taken too early shows a loading screen. The test has to wait for
  what it needs.
