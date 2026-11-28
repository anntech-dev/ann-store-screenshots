# Example app

A small app whose integration test takes three screenshots with `ann_store_screenshots`. Run these
from this folder with an Android emulator or an iOS simulator already started; `flutter devices`
lists their IDs.

Save the screenshots to `screenshots/`:

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

Set `ANN_SCREENSHOT_DIR` to save them somewhere else.

Run the same test without saving anything:

```bash
flutter test integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```
