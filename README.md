# ann_store_screenshots

Integration test and store screenshot helpers for Flutter apps, on Android, iOS and Apple TV.

- A test only opens screens and names its screenshots.
- Screenshots are saved as 24-bit PNG files without transparency, at the captured size.
- A test can tell which device and stores it runs for, and order its screenshots in `screenshots.json`.
- A test can take sign-in details for a test account from outside the code.
- The same test runs with or without saving screenshots.
- It works with a plain `flutter drive`.

## Installation

```yaml
dev_dependencies:
  ann_store_screenshots: ^0.6.0
  flutter_test:
    sdk: flutter
```

## Usage

The driver, `test_driver/integration_test_driver.dart`:

```dart
import 'package:ann_store_screenshots/driver.dart';

Future<void> main() => annIntegrationDriver();
```

The test, `integration_test/app_test.dart`, where `your_app` is the app's package name:

```dart
import 'package:ann_store_screenshots/ann_store_screenshots.dart';
import 'package:your_app/main.dart' as app;

void main() => annIntegrationTests({'free': storeScreenshots});

Future<void> storeScreenshots(AnnTestContext ann) async {
  await ann.startApp(app.main);
  await ann.shot('01_home');
}
```

Save the screenshots to `screenshots/`:

```bash
flutter drive --driver=test_driver/integration_test_driver.dart --target=integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

Run the same test without saving them:

```bash
flutter test integration_test/app_test.dart --dart-define=flavor=free -d DEVICE_ID
```

On Apple TV, run the same commands with
[`flutter-tvos`](https://github.com/fluttertv/flutter-tvos) in place of `flutter`. Native views are
not part of Apple TV screenshots.

The [user guide](https://github.com/anntech-dev/ann-store-screenshots/blob/main/docs/04-userguide/overview.md)
covers the folder setting, run information, private values, the order of screenshots, waiting for screens, endless
animations, Android system bars, Apple TV and common problems.
The [example app](https://github.com/anntech-dev/ann-store-screenshots/tree/main/example) is a complete
project.

## Contributing

Fixes and suggestions are welcome. See the
[contributing guide](https://github.com/anntech-dev/ann-store-screenshots/blob/main/CONTRIBUTING.md).

## Development

```bash
make setup
```

```bash
make check
```

Documentation: [docs/](https://github.com/anntech-dev/ann-store-screenshots/tree/main/docs).

## License

[MIT](LICENSE)
