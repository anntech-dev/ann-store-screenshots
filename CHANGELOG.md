# Changelog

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
