# Example app

A small app whose integration test takes three screenshots with `ann_store_screenshots`. Run these
from this folder with an Android emulator or an iOS simulator already started; `flutter devices`
lists their IDs.

Save the screenshots to `screenshots/`:

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

Set `ANN_SCREENSHOT_DIR` to save them somewhere else. With `--dart-define=flavor=busy` the app
starts on a screen that never stops animating, and the test takes one screenshot of it. With
`--dart-define=flavor=bars` the app asks for the Android system bars whenever it builds a screen,
and the screenshots still have the size of the screen. With `--dart-define=flavor=ordered` the test
gives two screenshots an order, and `screenshots.json` lists the three in the order they were taken.

On an Apple TV simulator, use [`flutter-tvos`](https://github.com/fluttertv/flutter-tvos). The
`tvos/` folder is in the repository and not in the published package.

```bash
flutter-tvos drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

The flavor `info` checks the run information that a plugin passes as dart-defines:

```bash
flutter test integration_test/app_test.dart -d DEVICE_ID --dart-define=flavor=info --dart-define=test_platform=android --dart-define=test_device=phone --dart-define=test_stores=google_play,amazon --dart-define=test_locale=en-US --dart-define=phone_type=phone
```

The flavor `values` checks the private values that a plugin passes in one dart-define. These are made
up:

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart -d DEVICE_ID --dart-define=flavor=values --dart-define=test_values='{"test_username":"demo","test_password":"not-a-real-password"}'
```

Run the same test without saving anything:

```bash
flutter test integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```
