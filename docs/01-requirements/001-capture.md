---
status: req:approved
---

# Starting the app and capturing

| Field | Value |
|---|---|
| **Module** | `CAPT` |
| **Status** | `req:approved` |
| **REQ range** | REQ-CAPT-00010 → REQ-CAPT-00100 |
| **Last updated** | 2026-12-07 |
| **Addressed by** | [Plan 001](../03-planning/features/001-first-release.md), [Plan 002](../03-planning/features/002-apple-tv.md), [Plan 003](../03-planning/features/003-startapp-without-settling.md), [Plan 004](../03-planning/features/004-keep-system-bars-hidden.md), [Plan 005](../03-planning/features/005-run-information-and-order.md), [Plan 006](../03-planning/features/006-private-values.md) |
| **GitHub issue** | [DEF-001](https://github.com/anntech-dev/ann-store-screenshots/issues/1), [DEF-006](https://github.com/anntech-dev/ann-store-screenshots/issues/6), [DEF-011](https://github.com/anntech-dev/ann-store-screenshots/issues/11), [DEF-012](https://github.com/anntech-dev/ann-store-screenshots/issues/12), [DEF-016](https://github.com/anntech-dev/ann-store-screenshots/issues/16), [DEF-020](https://github.com/anntech-dev/ann-store-screenshots/issues/20), [DEF-023](https://github.com/anntech-dev/ann-store-screenshots/issues/23) |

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
before the start, waits for the app to settle and prepares screenshot capture:

- the debug banner is hidden;
- on Android the Flutter surface is converted to an image, and the app covers the whole screen, so a
  capture has the screen's size. A parameter keeps the app's system UI mode instead.

On Android the app covers the whole screen from `startApp` until the test ends: later requests from
the app or the test to change which system bars are shown have no effect. Other requests to the
platform behave as before, also those a test answers itself, and nothing the package replaces stays
replaced after the test. With the parameter that keeps the app's system UI mode, the requests take
effect. Changes made by native code are not covered.

Each time `startApp` waits for the app to settle, it waits at most 60 seconds. When the app has not
settled by then, the test fails with a message that says so and names the parameter below. A caller
can ask `startApp` not to wait for the app to settle, for a first screen that never stops animating.
It then draws frames for 2 seconds instead, and the test waits for what it needs. In both cases
`FlutterError.onError` has its value from before the start when `startApp` returns or fails.

## REQ-CAPT-00030: Taking a screenshot

`shot(name)` waits briefly for the screen to settle, then captures it under `name`. It always renders
at least one new frame first, even when the screen has not changed. A capture that does not complete
within 30 seconds fails the test with a message naming the screenshot. A name is captured once per
test; later calls with it do nothing. A name with characters other than letters, digits, `_` and `-`
fails the test. A caller can ask for a single frame instead of settling, for a screen that never
stops animating.

## REQ-CAPT-00040: Runs without the driver

A test run with `flutter test`, where no driver can save files, does not fail because it calls
`shot`.

## REQ-CAPT-00050: Waiting for a widget

A helper waits until a finder matches. When the time limit passes first, the test fails with a
message naming the finder.

## REQ-CAPT-00060: Apple TV

On Apple TV (tvOS), where `integration_test` cannot capture the screen, `shot` captures what Flutter
draws, at the screen's physical size, and hands it to the driver like any other screenshot. Native
views are not part of the image. When the screen cannot be captured, the test fails with a message
that names the screenshot and says why. Capture on Android and iOS does not change.

## REQ-CAPT-00070: Semantics turned on during a test

A test started with `annIntegrationTests` does not fail because the platform turns semantics on after
the test has started, as an Apple simulator does while the app appears. For this, Flutter reports
semantics as on from before the test, on every platform, to the app too:
`WidgetsBinding.instance.platformDispatcher.semanticsEnabled` is true. A semantics handle that the
app or the test takes and does not dispose still fails the test.

## REQ-CAPT-00080: Run information

Besides `flavor`, the context gives what the plugin that runs the test says about the run, each as it
was passed with a dart-define (REQ-CONT-00010): `platform`, `device`, `stores`, `locale` and
`phoneType`. `stores` is a list: the define is split at commas. A value that was not passed is an
empty string, and `stores` is then an empty list. The package does not check these values and does
not use them itself.

## REQ-CAPT-00090: Order of screenshots

`shot` takes an optional whole number `order`. The package records it with the screenshot's name for
the manifest (REQ-DRIV-00060). It changes nothing about when or how the screenshot is captured, or
about its file name. `shot` without `order` behaves as before. As a name is captured once per test,
the first call with a name also decides its `order`.

## REQ-CAPT-00100: Private values

The context gives `values`, a map from names to strings, taken from the `test_values` dart-define
(REQ-CONT-00010): one JSON object whose values are strings. Without the define, or with an empty one,
the map is empty. Every value comes back character for character. A define that holds anything else
fails the test, before the test function runs, with a message that shows none of its content.

The package puts no value in `screenshots.json`, in the response data, in a log line or in an error
message. This does not cover what Flutter's build, the app or the test itself writes or shows.
