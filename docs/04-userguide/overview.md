# User guide

`ann_store_screenshots` helps an integration test take app store screenshots. The test opens screens
and names the screenshots; the driver saves each one as a PNG file.

## Requirements

- Flutter 3.32.0 or later. The package was tried with Flutter 3.50.1.
- Android, iOS, or Apple TV with [`flutter-tvos`](https://github.com/fluttertv/flutter-tvos). It was
  tried on Android 14 phone and tablet emulators, an iOS 27 iPhone simulator, and tvOS 27 Apple TV
  4K simulators at 1080p and 4K with `flutter-tvos` v3.50.1-tvos.1.13.0, all without a device window.
  Android TV, Android 15 or newer and real devices were not tried.

## Installation

Add the package to the app's `pubspec.yaml`:

```yaml
dev_dependencies:
  ann_store_screenshots: ^0.6.0
  flutter_test:
    sdk: flutter
```

To use the git tag instead of pub.dev:

```yaml
dev_dependencies:
  ann_store_screenshots:
    git:
      url: https://github.com/anntech-dev/ann-store-screenshots.git
      ref: v0.6.0
  flutter_test:
    sdk: flutter
```

The app does not need to list `integration_test`.

## Setup

A project needs two files.

### The driver

`test_driver/integration_test_driver.dart`:

```dart
import 'package:ann_store_screenshots/driver.dart';

Future<void> main() => annIntegrationDriver();
```

### The test

`integration_test/app_test.dart`, where `your_app` is the app's package name:

```dart
import 'package:ann_store_screenshots/ann_store_screenshots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:your_app/main.dart' as app;

void main() => annIntegrationTests({'free': storeScreenshots});

Future<void> storeScreenshots(AnnTestContext ann) async {
  await ann.startApp(app.main);
  await ann.shot('01_home');

  await ann.tester.tap(find.byKey(const Key('open-list')));
  await ann.tester.pumpUntilFound(find.text('Item 5'));
  await ann.shot('02_list');
}
```

The keys of the map are flavor names, and each has its own test function. Several flavors can share
one function. An app without flavors uses a single name of its choice.

## Running

Start an emulator or a simulator, then find its ID with `flutter devices`.

### Save screenshots

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

The screenshots are saved in `screenshots/`, with a list of them in `screenshots.json`. Set the `ANN_SCREENSHOT_DIR` environment variable to
use another folder:

```bash
ANN_SCREENSHOT_DIR=screenshots/phone flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

Run the command once for each device, with a different folder for each, because a file with the same
name is overwritten.

### Test without screenshots

```bash
flutter test integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

The same test runs and nothing is saved.

### Apple TV

Use the same two files, and run them with `flutter-tvos` in place of `flutter`:

```bash
flutter-tvos drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

`integration_test` cannot capture the screen on Apple TV, so the package draws what Flutter shows,
at the size of the screen: 1920×1080 or 3840×2160.

- **Native views, such as video, are missing from these screenshots.**
- A debug build is needed, which is what `flutter-tvos drive` builds unless told otherwise.

### Inputs

| Input | Kind | Meaning | When absent |
|---|---|---|---|
| `flavor` | `--dart-define` | selects the test function | the test fails |
| `testcase_name` | `--dart-define` | describes the test in the output | the flavor name is used |
| `test_platform` | `--dart-define` | `ann.platform`: `android` or `ios` | an empty string |
| `test_device` | `--dart-define` | `ann.device`: the device the run is for | an empty string |
| `test_stores` | `--dart-define` | `ann.stores`: store names separated by commas | an empty list |
| `test_locale` | `--dart-define` | `ann.locale`: the language of the run | an empty string |
| `phone_type` | `--dart-define` | `ann.phoneType`: the kind of device | an empty string |
| `test_values` | `--dart-define` | `ann.values`: private values, as a JSON object of strings | an empty map |
| `ANN_SCREENSHOT_DIR` | environment variable | folder for the screenshots | `screenshots/` |

The last six are passed by a tool that runs the test for several devices, such as the Ann Flavor
Fastlane plugin. A plain `flutter drive` does not need them.

`flavor` is separate from Flutter's `--flavor` option, which selects the native build. An app with
native flavors needs both:
`--flavor free --dart-define=flavor=free`.

## Writing a test

### Starting the app

Call `startApp` once, before the first screenshot, and pass it the app's start function. If `main`
waits for something before `runApp`, declare it as `Future<void> main() async`.

`startApp`:

- hides the debug banner;
- restores Flutter's error handler if the app replaces it while starting, so that test failures are
  still reported;
- waits up to 60 seconds for the screen to stop changing, and fails if it does not;
- on Android, hides the status and navigation bars until the test ends, so that every screenshot has
  the size of the screen.

#### A first screen that never stops animating

A loading indicator, a looping illustration or a live advertisement can keep the first screen
changing for ever. Pass `settle: false`, then wait for what the test needs:

```dart
await ann.startApp(app.main, settle: false);
await ann.tester.pumpUntilFound(find.text('Welcome'));
await ann.shot('01_home', settle: false);
```

`startApp` then draws frames for 2 seconds instead of waiting for the screen to stop changing. Wait
for a widget before each screenshot, or it may show a screen that is still loading. Every `shot` of an
animating screen needs `settle: false` too.

With `settle: false`, an app that replaces Flutter's error handler more than 2 seconds after it starts
is not covered: set the handler in the start function.

#### Android system bars

On Android the app is laid out without system bar padding while the bars are hidden. Check content
near the edges of the screen.

The bars stay hidden until the test ends. A request to change them, from the app or the test, through
`SystemChrome.setEnabledSystemUIMode`, then has no effect, even when the app makes it at every
rebuild. Native code that shows the bars is not covered. A test that sets the binary messenger's
`allMessagesHandler` after `startApp` has to pass messages on to the earlier handler, or the bars can
come back.

To keep the app's own system UI mode, and let those requests take effect, use:

```dart
await ann.startApp(app.main, fullScreen: false);
```

A screenshot then leaves out the area of a navigation bar that the app shows.

### Taking screenshots

`shot('01_home')` saves `01_home.png`.

- A name may contain letters, digits, `_` and `-`.
- A name is captured once in a test. Later calls with the same name do nothing.
- `shot` first waits up to 10 seconds for the screen to stop changing, and fails if it does not.
- For a screen that never stops animating, capture a single frame:

  ```dart
  await ann.shot('03_activity', settle: false);
  ```

- A capture that does not complete within 30 seconds fails the test.

### Run information

A test can choose or arrange its screenshots for the run it is in. The context gives what the tool
that runs the test passed:

```dart
if (ann.platform == 'android' && ann.stores.contains('google_play')) {
  await ann.shot('04_store_only');
}
```

`platform`, `device`, `locale` and `phoneType` are strings, and `stores` is a list. What was not
passed is empty. The package does not check the values: Apple TV runs report `ios` when the tool says
so.

### Private values

A test of an app with a sign-in screen needs a username and a password that are not committed. Pass
them in one dart-define, `test_values`, as a JSON object whose values are strings, and read them from
`ann.values`:

```dart
await ann.tester.enterText(
  find.byKey(const Key('username')),
  ann.values['test_username'] ?? '',
);
```

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free --dart-define=test_values='{"test_username":"demo","test_password":"not-a-real-password"}' -d DEVICE_ID
```

Without the define the map is empty. A define that is not a JSON object of strings fails the test,
also a test that does not read `values`, and the message does not show its content.

**These values are not protected. Use test accounts made for this, never a real one.**

- Flutter compiles dart-defines into the app and keeps them, only base64-encoded, in its build files.
  Anyone who has the app or the build folder can read them.
- A value typed into a visible field is visible in a screenshot.
- A test that prints a value, or fails an expectation on one, puts it in the output.
- A command line with the values may stay in the shell history or in the log of a build server.

The package itself puts no value in `screenshots.json`, in the response file, in a log line or in an
error message.

### The order of screenshots

Give a screenshot an `order` to say where it belongs among the others:

```dart
await ann.shot('report', order: 2);
```

The file name stays `report.png`. The order is recorded in `screenshots.json`, which the driver
writes in the folder after the run, and which lists the screenshots in the order the test took them:

```json
[
  {
    "name": "home",
    "order": 1
  },
  {
    "name": "report",
    "order": 2
  },
  {
    "name": "extra",
    "order": null
  }
]
```

`order` is `null` for a screenshot taken without one. The package neither sorts the list nor checks
the numbers: two screenshots may have the same number, and numbers may be mixed with none. How to
arrange them is up to what reads the file. The first call with a name decides its order.

The file is written also when the test fails, and lists the screenshots saved before the failure. It
replaces the one from an earlier run, so give each run its own folder. A run with `flutter test`
writes nothing.

### Waiting for a widget

Use `pumpUntilFound` when a screen appears after loading. It fails after 10 seconds unless another
limit is given:

```dart
await ann.tester.pumpUntilFound(
  find.text('Item 5'),
  timeout: const Duration(seconds: 30),
);
```

### Semantics

During a test, Flutter reports semantics as on, on every platform:
`WidgetsBinding.instance.platformDispatcher.semanticsEnabled` is true, also with no screen reader. An
app that behaves differently with semantics on does so in the test.

This keeps a test from failing when the platform turns semantics on while it runs, which an iOS or
Apple TV simulator does as the app appears, and Android does when UI automation connects.

## The saved files

- 24-bit PNG: 8 bits per channel, without transparency.
- The size of the capture; images are not scaled or cropped.
- An embedded color profile is kept and colors are not converted. iOS captures use Display P3; Apple
  TV captures have no profile.
- Files are written after the tests have finished. When a test fails, the screenshots taken before
  the failure are still written, with `screenshots.json`, and the run fails.
- After a failed run the integration test response file, `build/integration_response_data.json`, is
  written too, as it is after a passing run.
- The package deletes nothing. Empty the folder first if old screenshots must not remain.

The package does not check store rules for sizes or counts, and does not arrange files for upload.

## API

`package:ann_store_screenshots/ann_store_screenshots.dart`, for the test:

| Name | Purpose |
|---|---|
| `annIntegrationTests(tests)` | the body of `main`: runs the function for the `flavor` dart-define |
| `AnnTest` | the type of a test function: `Future<void> Function(AnnTestContext ann)` |
| `AnnTestContext.tester` | the `WidgetTester` |
| `AnnTestContext.flavor` | the flavor name |
| `AnnTestContext.platform`, `device`, `locale`, `phoneType` | what the tool that runs the test passed, or empty |
| `AnnTestContext.stores` | the stores that were passed, as a list, or empty |
| `AnnTestContext.values` | the private values that were passed, as a map, or empty |
| `AnnTestContext.startApp(start, {fullScreen = true, settle = true})` | starts the app and prepares capture |
| `AnnTestContext.shot(name, {settle = true, order})` | takes a screenshot, and records its `order` |
| `WidgetTester.pumpUntilFound(finder, {timeout})` | waits until the finder matches |

`package:ann_store_screenshots/driver.dart`, for the driver:

| Name | Purpose |
|---|---|
| `annIntegrationDriver()` | the body of the driver's `main`: runs the tests and saves the screenshots |

Do not import one of these libraries where the other belongs: the test runs on the device and the
driver on the computer.

## Problems

| Message or symptom | Cause and fix |
|---|---|
| `No flavor` or `Unknown flavor` | Pass `--dart-define=flavor=<name>` with a name from the map |
| `Call convertFlutterSurfaceToImage() before taking a screenshot` | Android: call `startApp` before `shot` |
| `the screen did not settle within 10 seconds` | Pass `settle: false` to that `shot` |
| `startApp: the app did not settle within 60 seconds` | Pass `settle: false` to `startApp`, and wait for what the test needs |
| `pumpAndSettle timed out` | The screen kept animating in the test's own `pumpAndSettle`; use `pumpUntilFound` |
| `Screenshot "..." did not complete within 30 seconds` | The device did not return the capture; run again |
| Android: a screenshot is smaller than the screen | `fullScreen: false` is set, or native code shows the system bars |
| `test_values is not a JSON object of strings` | Pass an object such as `{"name":"text"}`, quoted for your shell; numbers and nested objects are not allowed |
| `there is no rendered layer` | Apple TV: use a debug build, not profile or release |
| `A SemanticsHandle was active at the end of the test` | The app or the test calls `ensureSemantics` and does not dispose the handle. Before 0.4.1 it also appeared at random on simulators |
| A run prints nothing for a long time | This happened once on each platform and a repeat passed. In automated runs, set a time limit |

A complete app is in the
[example folder](https://github.com/anntech-dev/ann-store-screenshots/tree/main/example).
