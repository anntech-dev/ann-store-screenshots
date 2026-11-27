---
status: req:drafting
---

# Starting the app and capturing

| Field | Value |
|---|---|
| **Module** | `CAPT` |
| **Status** | `req:drafting` |
| **REQ range** | REQ-CAPT-00010 → REQ-CAPT-00050 |
| **Last updated** | 2026-11-28 |
| **Addressed by** | [Plan 001](../03-planning/features/001-first-release.md) |
| **GitHub issue** | — |

## Why

A test should only navigate the app and name its screenshots. It should not know about device types,
store folders or file numbering.

## REQ-CAPT-00010: Entry point

`annIntegrationTests` takes a map from flavor name to test function. It initialises the integration
test binding and runs the function named by the `flavor` dart-define. A missing or unknown flavor
fails with a message that lists the known flavors. The test is described by the `testcase_name`
dart-define, or by the flavor name when that is empty.

The test function receives a context that gives access to the `WidgetTester`, the flavor name, and
the operations below.

## REQ-CAPT-00020: Starting the app

`startApp` runs the app's own start function, restores `FlutterError.onError` to its value from
before the start, waits for the app to settle and prepares screenshot capture. On Android this
converts the Flutter surface to an image.

## REQ-CAPT-00030: Taking a screenshot

`shot(name)` waits briefly for the screen to settle, then captures it under `name`. A name is
captured once per test; later calls with it do nothing. A name with characters other than letters,
digits, `_` and `-` fails the test. A caller can ask for a single frame instead of settling, for a
screen that never stops animating.

## REQ-CAPT-00040: Runs without the driver

A test run with `flutter test`, where no driver can save files, does not fail because it calls
`shot`.

## REQ-CAPT-00050: Waiting for a widget

A helper waits until a finder matches. When the time limit passes first, the test fails with a
message naming the finder.

## Open questions

1. Does `takeScreenshot` fail under `flutter test` on Android or iOS? Plan 001 checks this before
   REQ-CAPT-00040 is approved.
2. Are the names `annIntegrationTests`, `AnnTestContext`, `startApp` and `shot` accepted?
