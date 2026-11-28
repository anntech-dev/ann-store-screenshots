---
status: plan:complete
feature: Screenshots on Apple TV (tvOS)
---

# Planning: 002 — Apple TV screenshots

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md): REQ-CAPT-00060 (new) |
| **GitHub Issue** | [DEF-006](https://github.com/anntech-dev/ann-store-screenshots/issues/6) |
| **Last updated** | 2026-11-29 |

## Plan basis

[ADR-001](../../02-decisions/001-independent-repository.md) applies: no new dependency.

Facts checked by reading the sources of Flutter 3.50.1 and `flutter-tvos` v3.50.1-tvos.1.13.0:

- On tvOS `Platform.operatingSystem` is `tvos`, while `defaultTargetPlatform` is `iOS` and
  `Platform.isIOS` is true. Only the operating system name tells Apple TV from an iPhone.
- `takeScreenshot` adds a map with `screenshotName` and `bytes` to `reportData['screenshots']`. The
  driver reads that list, so a capture added there is saved without a driver change.
- The root layer's `toImage` takes bounds in physical pixels.
- `RenderObject.debugLayer` is null outside debug builds.
- At the end of a run `integration_test` calls its plugin once and only prints a warning when the
  plugin is missing.
- No `integration_test_tvos` package was found on pub.dev.

Reported in the issue and not yet repeated here: `takeScreenshot` throws `MissingPluginException` on
tvOS, and capturing the root layer gave an opaque 1920×1080 image saved by the driver.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00060 | Capture on Apple TV | widget tests: size, content, report entry, failure message, selection by operating system; real runs |
| REQ-CAPT-00040 | Runs without the driver | real run with `flutter-tvos test` |

## STEP-00 results (2026-11-28)

A temporary probe in the example app, on Apple TV 4K (3rd generation) simulators with tvOS 27.0.

| Question | 1080p | 4K |
|---|---|---|
| `Platform.operatingSystem` / `defaultTargetPlatform` | `tvos` / `iOS` | the same |
| Physical size, device pixel ratio | 1920×1080, 1 | 3840×2160, 2 |
| `takeScreenshot` | `MissingPluginException` | the same |
| Capture of the root layer, saved by the driver | 1920×1080, 8-bit RGB, no profile | 3840×2160, 8-bit RGB, no profile |
| Time to capture and encode | 0.4 to 0.6 s | 1.1 to 1.9 s |
| `tester.tap` on the example's button | works | works |
| `flutter-tvos drive` | passes | passes |
| `flutter-tvos test` | not run | passes |

- The debug banner is in the capture unless it is hidden, as `startApp` does.
- A tvOS build and booting the simulators used about 4 GB of disk space.

## STEP-04 and STEP-05 results (2026-11-28)

The example app with the new capture:

| Check | Apple TV 1080p | Apple TV 4K | iPhone | Android |
|---|---|---|---|---|
| `drive`: three 24-bit PNG files at the screen size | passes | passes | passes | passes |
| `test`, nothing saved | passes | passes | not run | passes |
| Home and list screenshots compared with 0.1.0 | — | — | identical files | identical files |

Android was run last, after disk space was freed.

The tvOS runner of the example is 1.6 MB, many times the size of the package, so it is left out of the
published package.

## STEP-06 results (2026-11-28)

REQ-CAPT-00060 and the issue's acceptance criteria were compared with the code, tests and runs.

- Criteria 1 to 3 and 6 are met by the runs above and the documents.
- Criterion 4, a clear failure, is covered by tests only: a build without a rendered layer was not
  run on a simulator.
- Criterion 5 is met: the Android and iOS screenshots are identical to those of 0.1.0.
- Criterion 7, publishing, is the developer's step.

No gap in the code was found. A publish dry run on the changed files lists no problem besides
uncommitted files, and a 46 KB archive.

## STEP-10 results (2026-11-29)

- [Pull request 7](https://github.com/anntech-dev/ann-store-screenshots/pull/7) was approved by a code
  owner and merged.
- 0.2.0 was published to [pub.dev](https://pub.dev/packages/ann_store_screenshots) by the workflow of
  [ADR-003](../../02-decisions/003-publishing-workflow.md), added after that merge, and tagged
  `v0.2.0` on commit `1219054`. This meets criterion 7 of the issue.

## Approach

A second `ScreenCapture`, chosen in `annIntegrationTests` when the operating system is `tvos`. It
renders the root layer of the first view to a PNG at the view's physical size and adds it to the
binding's report. Preparation does nothing. Everything else, including the 30 second limit and the
driver, is shared. Android and iOS keep `takeScreenshot`.

## Decisions (developer, 2026-11-28)

The developer approved the plan and the requirement with every default below.

| # | Question | Decision |
|---|---|---|
| OQ1 | How to detect Apple TV | `Platform.operatingSystem == 'tvos'`; no dependency on a tvOS package |
| OQ2 | Profile and release builds | not supported on Apple TV: fail with a message. The alternative reads a protected Flutter member |
| OQ3 | Example app | add a `tvos/` runner and run the existing test; if its files make the published package much larger, leave them out of the package |
| OQ4 | Version | 0.2.0, as it adds a platform |
| OQ5 | Devices | Apple TV 4K simulators at 1080p and 4K on tvOS 27; a real Apple TV is not tried |
| OQ6 | Automated check | no tvOS run; the GitHub workflow stays as it is |

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/src/capture/layer_capture.dart` (new), `lib/src/capture/entry.dart` |
| Driver | none |
| Tests | `test/capture/layer_capture_test.dart` (new), `test/capture/entry_test.dart` |
| Example | `example/tvos/` (new), `example/README.md` |
| Documents | requirement CAPT, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

The agreement with the Fastlane plugin (REQ-CONT) does not change: inputs and outputs are the same.

## Impacted tests

`test/capture/entry_test.dart` gains the choice of capture. No existing expectation changes.

## Implementation order

```
STEP-00  Probe on the 1080p and 4K simulators: image size, transparency and color profile, drive and test, taps in the example test, free disk space. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirement to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  Apple TV capture ✅ Implemented
STEP-04  Example app coverage: tvOS runner; run with flutter-tvos drive and flutter-tvos test at both sizes ✅ Implemented
STEP-05  Android and iOS unchanged: run the example and compare with the 0.1.0 screenshots ✅ Implemented
STEP-06  Gap check against the requirement and the issue's acceptance criteria ✅ Implemented
STEP-07  User guide review: installation, usage, platforms, native views, README ✅ Implemented
STEP-08  Version 0.2.0, changelog, README install snippet ✅ Implemented
STEP-09  make check ✅ Implemented
⏸ GATE   Developer reviews the Apple TV screenshots ✅ Approved (2026-11-28)
STEP-10  Pull request, approved by a code owner; v0.2.0 is then published by the workflow of ADR-003 ✅ Implemented
```

## Breaking changes

None expected: the public API does not change.

## Risks

- Capturing from the layer tree depends on Flutter internals that are meant for debugging, so a
  Flutter upgrade can break it.
- Video and other native views are missing from the image.
- If `integration_test` gains a tvOS part later, this capture should give way to it.
- Building for tvOS needs several gigabytes of free disk space.
- The test side now imports `dart:io` to read the operating system's name. The web was never a
  supported platform.
