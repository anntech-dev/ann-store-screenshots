---
status: plan:complete
feature: First release - the test helpers, the screenshot driver and an example app
---

# Planning: 001 — First release

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md), [DRIV](../../01-requirements/002-driver.md), [CONT](../../01-requirements/003-plugin-contract.md) |
| **GitHub Issue** | [DEF-001](https://github.com/anntech-dev/ann-store-screenshots/issues/1) |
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

## Decisions (developer, 2026-11-28)

The developer approved the plan and the requirements with every default below.

| # | Question | Decision |
|---|---|---|
| OQ1 | Public names | `annIntegrationTests`, `AnnTestContext`, `startApp`, `shot`, `pumpUntilFound`, `annIntegrationDriver` |
| OQ2 | How long `shot` waits before capture | pump until settled with a 200 ms step; a single 200 ms frame when asked |
| OQ3 | Lowest supported Flutter | the constraint in `pubspec.yaml`; no older version was tried |
| OQ4 | Platforms | Android and iOS |
| OQ5 | How to capture the whole Android screen | `startApp` switches to `immersiveSticky`, which hides the system bars and leaves no empty strips; a parameter turns this off |
| OQ6 | The debug banner | `startApp` always hides it |
| OQ7 | Colors of iOS captures (Display P3) | keep the embedded profile, no color conversion |

## STEP-00 results (2026-11-28)

Flutter 3.50.1, Xcode 27.2. Android: a Pixel 3a emulator (API 34, 1080×2220) without a window. iOS:
an iPhone 17 simulator (iOS 27.0, 1206×2622) booted with `simctl`, without the Simulator app.

| Question | Android | iOS |
|---|---|---|
| Capture without a device window | works | works |
| `takeScreenshot` under `flutter drive` | works | works |
| `takeScreenshot` under `flutter test` | works, nothing is saved | works, nothing is saved |
| Captured size, app unchanged | 1080×2154: the navigation bar is missing and the status bar area is empty | 1206×2622, the full screen |
| Captured size in `edgeToEdge` or `immersiveSticky` | 1080×2220 | 1206×2622 |
| Second capture without a new frame | **never completes**; one `pump()` is enough, and later captures work | works |
| Image | 8-bit RGBA, sRGB, no translucent pixel | **16-bit** RGBA, Display P3 profile, no translucent pixel |
| Debug banner | in the capture unless `WidgetsApp.debugAllowBannerOverride` is false | in the capture (switch tried on Android only) |
| Decoding / re-encoding one capture in the driver | up to 0.1 s / 0.15 s | up to 0.3 s / 1 s |

- Converting the Android surface again in a second test works.
- Converting to 8 bits without alpha with `image` 4.13.1 keeps the Display P3 profile and gives the
  expected values. Dropping only the alpha channel leaves the image at 16 bits per channel, which is
  not a 24-bit PNG.
- Flutter 3.50 reports `package:flutter/material.dart` as deprecated, so the package imports only
  non-material libraries.
- Not tried: tablets, TV, Android 15 or newer, real devices, an older Flutter, and how an app with
  content near the screen edges looks in each Android mode.

## STEP-05 results (2026-11-28)

The [example app](../../../example/README.md) run on the STEP-00 devices, without device windows,
with the package as its only added dependency besides `flutter_test` and `flutter_lints`.

| Check | Android | iOS |
|---|---|---|
| `flutter drive`: one file per `shot` | 3 files | 3 files |
| Saved image | 1080×2220, 8-bit RGB | 1206×2622, 8-bit RGB, Display P3 profile |
| System bars and debug banner | not in the capture | not in the capture |
| One unchanged screen captured four times | passes | passes |
| `fullScreen: false` | 1080×2154 | 1206×2622 |
| `shot` without `startApp` | fails at once: `integration_test` asks for the surface to be converted | works |
| `flutter test` | passes, nothing saved | passes, nothing saved |
| No or unknown `flavor` | fails, listing the flavors | not repeated |
| `ANN_SCREENSHOT_DIR` unset | saves to `screenshots/` | not repeated |
| `ANN_SCREENSHOT_DIR` is a file | run fails, naming the screenshot | not repeated |

- The 1 second wait after hiding the system bars was enough on this emulator: the first capture
  already had the full size.
- `integration_test` needs no entry in the app's `pubspec.yaml`; its plugin is registered through
  the package.
- Saving one 2064×2752 16-bit capture takes about 1.1 s, and a 1320×2868 one 0.8 s (generated
  images).
- Once on each platform a first run stalled and a repeat passed: on Android `flutter drive` could not
  connect to the started app right after the emulator booted; on iOS `flutter test` printed nothing
  after the build. A tool that runs these tests needs a time limit.
- The example uses the `bin` Gradle distribution, which is much smaller than `all`.
- Not tried: tablets, TV, Android 15 or newer, real devices.

## STEP-06 results (2026-11-28)

Each requirement was compared with the code and its tests.

| Finding | Requirement | Result |
|---|---|---|
| `shot` waited up to 10 minutes for a screen that never settles, and then did not name the screenshot | REQ-CAPT-00030 asks for a brief wait | fixed: a 10 second limit, with a message that names the screenshot and `settle: false` |
| `FlutterError.onError` stayed replaced when the start function or the wait after it failed | REQ-CAPT-00020 | fixed: restored on failure too |
| The lowest allowed `image` version had not been tried | REQ-DRIV-00030 | all tests pass with `image` 4.5.0 |

No other gap was found. The wiring in `annIntegrationTests` and the capture through the binding are
covered by real runs only.

Checked on the iPhone 17 simulator with `flutter drive`:

- a start function that replaces the error handler and throws fails the run with its error;
- `shot` on a screen that never settles fails the run, naming the screenshot;
- a screenshot taken before a test failure is saved, and the run fails.

Open points for the developer:

| # | Point | Today |
|---|---|---|
| 1 | `startApp` on a first screen that never stops animating | fails only after about 10 minutes (from the Flutter source, not run); changing it changes REQ-CAPT-00020 |
| 2 | The 10 second limit of `shot` | chosen during this step; no requirement names a number |

`startApp` works once per test on Android, where `integration_test` refuses a second conversion of
the surface (from its source, not run). The user guide says so.

## STEP-09 results (2026-11-28)

`make check` passes with 45 tests. A publish dry run on a copy of the files reports no warnings and a
44 KB archive. Nothing was published.

The example app was then run again on both STEP-00 devices with this code:

| Check | Android | iOS |
|---|---|---|
| `flutter drive`: three 24-bit PNG files at the screen size | passes | passes |
| Home and list screenshots compared with STEP-05 | identical files | identical files |
| `flutter test`, nothing saved | passes on the second run | passes |
| The three STEP-06 checks | pass | passed during STEP-06 |

The first plain test on Android stopped before any test ran: Flutter could not start its development
service and lost the connection to the emulator.

After the rename to `ann_store_screenshots`
([ADR-002](../../02-decisions/002-package-name.md)), `flutter drive` passed again on both devices
with the new example app identifiers, and the home and list screenshots were identical.

## STEP-10 results (2026-11-28)

- [Pull request 2](https://github.com/anntech-dev/ann-store-screenshots/pull/2) passed its check and
  was merged.
- The developer published 0.1.0 to [pub.dev](https://pub.dev/packages/ann_store_screenshots) and
  pushed the tag `v0.1.0` on commit `a10e79e`.
- `make publish` did not work: with Flutter 3.50.1, `flutter pub publish` did not receive the answer
  to its confirmation question. The developer ran `dart pub publish`. The target is fixed after this
  release.
- The two open points of STEP-06 stay as they are in 0.1.0.

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/ann_store_screenshots.dart`, `lib/src/` |
| Driver | `lib/driver.dart`, `lib/src/` |
| Tests | `test/` |
| Example | `example/` |
| Documents | requirements, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

## Impacted tests

Only `test/version_test.dart` exists; it stays.

## Implementation order

```
STEP-00  Probe on an Android emulator and an iOS simulator: takeScreenshot under flutter test and under flutter drive, captured size compared with the screen size, alpha channel, lowest Flutter version. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirements to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  Test side ✅ Implemented
STEP-04  Driver ✅ Implemented
STEP-05  Example app coverage: create the app and its screenshot test; run it with flutter drive and flutter test on both platforms ✅ Implemented
STEP-06  Gap check against the requirements ✅ Implemented
STEP-07  User guide review: installation, usage, API, README ✅ Implemented
STEP-08  Version 0.1.0, changelog, README install snippet, remove publish_to: none ✅ Implemented
STEP-09  make check ✅ Implemented
⏸ GATE   Developer reviews the saved screenshots ✅ Approved (2026-11-28)
STEP-10  Pull request; after merge, the developer publishes v0.1.0 as docs/releasing.md describes ✅ Implemented
```

## Breaking changes

None: first release.

## Risks

- An app that sets its own system UI mode after `startApp` would shrink the Android capture again.
