# ann_flavor_test

Integration test and store screenshot helpers for Flutter apps, on Android and iOS.

- A test only opens screens and names its screenshots.
- Screenshots are saved as 24-bit PNG files without transparency, at the captured size.
- The same test runs with or without saving screenshots.
- It works with a plain `flutter drive`.

> **Status: in development.** Version 0.1.0 is not released yet.

## Installation (from the first release)

```yaml
dev_dependencies:
  ann_flavor_test: ^0.1.0
  flutter_test:
    sdk: flutter
```

## Usage

The driver, `test_driver/integration_test_driver.dart`:

```dart
import 'package:ann_flavor_test/driver.dart';

Future<void> main() => annIntegrationDriver();
```

The test, `integration_test/app_test.dart`, where `your_app` is the app's package name:

```dart
import 'package:ann_flavor_test/ann_flavor_test.dart';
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

The [user guide](https://github.com/anntech-dev/ann-flavor-test/blob/main/docs/04-userguide/overview.md)
covers the folder setting, waiting for screens, animations, Android system bars and common problems.
The [example app](https://github.com/anntech-dev/ann-flavor-test/tree/main/example) is a complete
project.

## Development

```bash
make setup
```

```bash
make check
```

Documentation: [docs/](https://github.com/anntech-dev/ann-flavor-test/tree/main/docs).

## License

[MIT](LICENSE)
