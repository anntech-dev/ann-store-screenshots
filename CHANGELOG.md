# Changelog

## 0.6.0

- `ann.values` gives the private values passed in the `test_values` dart-define, a JSON object of
  strings, and is empty without it. Use it for test accounts only: Flutter keeps dart-defines readably
  in the app and the build files.
- A `test_values` define that is not a JSON object of strings fails the test, without showing its
  content.

## 0.5.0

- The context gives what the tool that runs the test passed as dart-defines: `ann.platform`,
  `ann.device`, `ann.stores`, `ann.locale` and `ann.phoneType`, each empty when it was not passed.
- `ann.shot(name, order: n)` records an order for a screenshot.
- The driver writes `screenshots.json` in the screenshot folder, listing the screenshots in the order
  the test took them, with their `order`.
- **Behaviour change:** every run leaves a `screenshots.json` in the folder, and a failed run now also
  writes `build/integration_response_data.json`, as a passing run does.

## 0.4.1

- A test no longer fails at random with `A SemanticsHandle was active at the end of the test`. It
  happened on iOS and Apple TV simulators, and on Android when UI automation connected during a test.
- **Behaviour change:** during a test, semantics is reported as on, on every platform:
  `WidgetsBinding.instance.platformDispatcher.semanticsEnabled` is true.

## 0.4.0

- On Android the system bars stay hidden until the test ends, so that every screenshot has the size
  of the screen, also when the app asks for the bars again.
- **Behaviour change:** after `startApp`, requests to change the system bars, from the app or the
  test, have no effect. Pass `fullScreen: false` to let them take effect.

## 0.3.0

- `startApp` takes `settle: false` for a first screen that never stops animating.
- **Behaviour change:** `startApp` now fails after 60 seconds when the app does not settle, instead
  of after 10 minutes.

## 0.2.0

- Screenshots on Apple TV, with `flutter-tvos`. Native views are not part of these screenshots, and a
  debug build is needed.
- Android and iOS capture screenshots as before.

## 0.1.0

First release, for Android and iOS.

- `annIntegrationTests` runs the test function selected by the `flavor` dart-define.
- `startApp` starts the app and prepares it for screenshots: no debug banner, and on Android no
  system bars.
- `shot` takes a named screenshot, and `pumpUntilFound` waits for a widget.
- `annIntegrationDriver` saves each screenshot as a 24-bit PNG without transparency, in
  `ANN_SCREENSHOT_DIR` or `screenshots/`.
