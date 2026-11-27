---
status: plan:active
feature: First release - the test helpers, the screenshot driver and an example app
---

# Planning: 001 — First release

| | |
|---|---|
| **Status** | `plan:active` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md), [DRIV](../../01-requirements/002-driver.md), [CONT](../../01-requirements/003-plugin-contract.md) |
| **GitHub Issue** | [DEF-001](https://github.com/anntech-dev/ann-flavor-test/issues/1) |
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
STEP-00  Probe on an Android emulator and an iOS simulator: takeScreenshot under flutter test and under flutter drive, captured size compared with the screen size, alpha channel, lowest Flutter version. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirements to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  Test side ✅ Implemented
STEP-04  Driver ✅ Implemented
STEP-05  Example app coverage: create the app and its screenshot test; run it with flutter drive and flutter test on both platforms
STEP-06  Gap check against the requirements
STEP-07  User guide review: installation, usage, API, README
STEP-08  Version 0.1.0, changelog, README install snippet, remove publish_to: none
STEP-09  make check
⏸ GATE   Developer reviews the saved screenshots
STEP-10  Pull request; after merge, the developer publishes v0.1.0 as docs/releasing.md describes
```

## Breaking changes

None: first release.

## Risks

- An app that sets its own system UI mode after `startApp` would shrink the Android capture again.
- `image` decoding large tablet captures may be slow; measure in STEP-05.
