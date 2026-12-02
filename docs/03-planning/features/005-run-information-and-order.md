---
status: plan:complete
feature: Run information for tests, and the order of screenshots
---

# Planning: 005 — Run information and the order of screenshots

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md): REQ-CAPT-00080, REQ-CAPT-00090 (new); [DRIV](../../01-requirements/002-driver.md): REQ-DRIV-00050 (changed), REQ-DRIV-00060 (new); [CONT](../../01-requirements/003-plugin-contract.md): REQ-CONT-00010, 00020, 00030 (changed), REQ-CONT-00040 (new) |
| **GitHub Issue** | [DEF-020](https://github.com/anntech-dev/ann-store-screenshots/issues/20) |
| **Last updated** | 2026-12-02 |

## Plan basis

[ADR-004](../../02-decisions/004-release-on-pubspec-change.md) applies: merging the version change
releases it. A change to REQ-CONT needs the developer's confirmation that the plugin side is handled; OQ8
records it.

Facts from the package and the Flutter 3.50.1 sources:

- The context takes `flavor` from a dart-define today. The plugin already passes `testcase_name`,
  `test_locale` and `phone_type` too, which the package does not read.
- On the test side `takeScreenshot(name, args)` exists, but on Android and iOS it asserts that `args`
  is null, and the driver passes no `args` to `onScreenshot` for screenshots delivered after the test.
  So the order cannot travel with the screenshot.
- The driver receives the test's `reportData` after the run, and `integrationDriver` hands it to
  `responseDataCallback`, on a failed run only with `writeResponseOnFailure: true`. Apple TV already
  adds its screenshots to `reportData`.
- `integrationDriver` ends the process with `exit`, so the manifest has to be written inside one of its
  callbacks.
- `onScreenshot` is called in the order the test took the screenshots.
- A screenshot name has only letters, digits, `_` and `-`, so `screenshots.json` cannot clash with a
  screenshot.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00080 | The context gives platform, device, stores, locale and phone type | widget tests: values given, absent values empty, stores split; a real run with the defines |
| REQ-CAPT-00090 | `shot(name, order: n)` is recorded; without it nothing changes | widget tests: order recorded, first call decides, other tests unchanged |
| REQ-DRIV-00060 | The driver writes `screenshots.json` | unit tests of the writer; real runs: passing and failing |
| REQ-CONT-00010, 00020, 00030, 00040 | Inputs, output, boundary and manifest format | unit tests; real runs |

## Decisions (developer, 2026-12-02)

The developer approved the plan and the requirements with every default below, and settled OQ8 to OQ10
as recorded there.

## STEP-00 results (2026-12-02)

A temporary test and driver with `flutter drive`: the test put a list in `reportData` under its own
key, and the driver used `responseDataCallback` with `writeResponseOnFailure: true`. A passing flavor
and a failing flavor ran on each platform:

| Check | Android phone (API 34) | iPhone 17 simulator (iOS 27.0) | Apple TV simulator (tvOS 27.0, 1080p) |
|---|---|---|---|
| The callback receives the test's list after a passing run | yes | yes | yes |
| The same after a failing run | yes | yes | yes |
| `onScreenshot` is called in the order the test took them | yes | yes | yes |
| The data shows whether the run failed | no | no | no |

The data does not show a failure, so the callback cannot call the default `writeResponseData` only
after a passing run. It calls it every time, and a failed run now also writes
`integration_response_data.json`, as `writeResponseOnFailure` does. This departs from OQ6, which
meant to keep the earlier behavior; it adds a file to the build output and nothing else.

## STEP-06 and STEP-07 results (2026-12-02)

Example app with `flutter drive`, each platform against a copy of the released 0.4.1:

| Check | Android phone (API 34) | iPhone 17 simulator (iOS 27.0) | Apple TV simulator (tvOS 27.0, 1080p) |
|---|---|---|---|
| Flavor `free`: home and list identical to 0.4.1 (bytes) | passes | passes | passes |
| Flavor `free`: `screenshots.json` lists the three screenshots, all `order` null | passes | passes | passes |
| Flavor `ordered`: `home` 2, `list` 1, `list_again` null, in that taking order | passes | passes | passes |
| An unknown flavor fails, and `screenshots.json` is an empty list | passes | passes | passes |
| Flavor `info` with the five dart-defines, `flutter test` | passes | passes | not run |

The iPhone simulator stopped launching apps part way through the work. Restarting the simulator
service fixed it, and the runs above used a second iPhone 17 simulator of the same iOS version.

Gap check: the requirements are covered by tests and the runs above. Issue criteria 1 and 2: widget
tests and the `info` runs. Criterion 3: the manifests of `free` and `ordered`. Criterion 4: the
unit tests and the user guide. Criterion 5: the home and list screenshots are identical to 0.4.1; the
folder gains `screenshots.json`, and a failed run writes the response file (see STEP-00 results). A
failing test that has taken screenshots was covered by the STEP-00 probe and not by the example,
which has no such flavor. No gap in the code was found.

## Open questions (default shown)

| # | Question | Default |
|---|---|---|
| OQ1 | Types and absent values | Strings; an absent define gives `''`, and `stores` gives `[]` (a `List<String>`, split at commas, empty parts dropped) |
| OQ2 | Names on the context | `platform`, `device`, `stores`, `flavor`, `locale`, `phoneType` |
| OQ3 | Manifest name and shape | `screenshots.json` in the screenshot folder; a list of `{"name", "order"}` in taking order; `order` is `null` when the test gave none; always written, `[]` when nothing was saved; replaced each run |
| OQ4 | Two screenshots with the same `order`, or a mix with none | Recorded as given. Nothing fails, nothing is sorted. The user guide says so and says that arranging them is for the plugin |
| OQ5 | Check the value of `order` | None: any whole number |
| OQ6 | How the order reaches the driver | The test side adds a list to `reportData` under its own key; the driver reads it in `responseDataCallback` with `writeResponseOnFailure: true`, and still calls the default `writeResponseData` where it was called before. STEP-00 confirms this on a device before any code |
| OQ7 | Version | 0.5.0: a new API and a new file in the folder |
| OQ8 | The plugin side | Settled (developer, 2026-12-02, [comment](https://github.com/anntech-dev/ann-store-screenshots/issues/20#issuecomment-7347143071)): the plugin collects only `.png` files, so `screenshots.json` is ignored; nothing is needed there before this package writes it. The manifest contract states that names are the file names without `.png` and that each has its file |
| OQ9 | Value of `platform` on Apple TV | Settled (developer): passed through as given. The plugin sets it from the platform of the lane, so it is `android` or `ios` and Apple TV is `ios`. A fourth define for the device class is not part of this plan |
| OQ10 | Issue 20 | Settled (developer): renamed `DEF-020: ...`, with the file and REQ IDs added to it |
| OQ11 | Devices | Android phone emulator, iPhone simulator and Apple TV simulator, as in earlier plans |

## STEP-11 results (2026-12-02)

- [Pull request 21](https://github.com/anntech-dev/ann-store-screenshots/pull/21) was merged by an
  administrator.
- The [publish workflow](../../releasing.md) published 0.5.0 to
  [pub.dev](https://pub.dev/packages/ann_store_screenshots) and tagged `v0.5.0` on commit `e461be5`.

## Approach

- `AnnTestContext` gets the five values as constructor parameters whose defaults are
  `String.fromEnvironment` of the defines. Tests pass values directly; a real run proves the defines.
- `shot` takes `int? order`, and after a capture completes records `{name, order}` in a list that the
  context writes into the report data under one key. `ScreenCapture` does not change.
- The driver gets a small function that turns that list and the saved names into the manifest JSON and
  writes it. It is called from `responseDataCallback`; the saved names come from `onScreenshot`, so
  the manifest lists only what was saved.
- Alternatives not chosen: passing `order` in `args` (not available on Android and iOS), and putting
  the order in the screenshot name (it would change file names, which stay `<name>.png`).

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/src/capture/context.dart`, `lib/src/capture/entry.dart` |
| Driver | `lib/src/driver/screenshot_saver.dart` |
| Tests | `test/capture/context_test.dart`, `test/capture/entry_test.dart`, `test/driver/screenshot_saver_test.dart` |
| Example | `example/integration_test/app_test.dart`, `example/README.md`: a flavor with explicit orders and one that checks the run information |
| Documents | requirements CAPT, DRIV, CONT, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

## Impacted tests

Tests are added; the expectations of the existing ones stay. `entry_test.dart` and
`screenshot_saver_test.dart` change only where they construct the context or call the driver.

## Implementation order

```
STEP-00  Probe on the three platforms: the order reaches the driver through reportData, also on a failed run. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirements to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  Context: run information and order ✅ Implemented
STEP-04  Driver: the manifest ✅ Implemented
STEP-05  Example app coverage: a flavor with explicit orders, one that checks the run information ✅ Implemented
STEP-06  Real runs: flutter drive and flutter test on all three platforms; earlier screenshots unchanged ✅ Implemented
STEP-07  Gap check against the requirements and the issue's acceptance criteria ✅ Implemented
STEP-08  User guide review: run information, order, the manifest, the problems table, README ✅ Implemented
STEP-09  Version 0.5.0, changelog, README and user guide install snippets ✅ Implemented
STEP-10  make check ✅ Implemented
⏸ GATE   Developer reviews the screenshots and the manifest ✅ Approved (2026-12-02)
STEP-11  Pull request; merging it publishes 0.5.0, so it is merged only when the developer asks for the release ✅ Implemented
```

## Breaking changes

None for a test that uses none of the new parts. Every run now leaves a `screenshots.json` in the
folder, which the plugin ignores (OQ8).

## Risks

- `integrationDriver`'s callbacks change how a failed run ends: `writeResponseOnFailure: true` makes
  it call the callback, which STEP-00 checks does not change what is written today.
- Two runs into one folder leave the manifest of the later run only; the user guide says to use one
  folder for each run, as it does for screenshots.
- The plugin side is not in this repository. The developer states that it ignores files other than `.png`, and that a name in the manifest without a file, or a file without an entry, is handled on its side.
