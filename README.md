# ann_flavor_test

Integration test and store screenshot helpers for Flutter apps.

> **Status: in development.** The package has no functionality yet. See the
> [first release plan](https://github.com/anntech-dev/ann-flavor-test/blob/main/docs/03-planning/features/001-first-release.md).

## Planned usage

The driver, `test_driver/integration_test_driver.dart`:

```dart
import 'package:ann_flavor_test/driver.dart';

Future<void> main() => annIntegrationDriver();
```

The test entry, `integration_test/app_test.dart`:

```dart
import 'package:ann_flavor_test/ann_flavor_test.dart';

void main() => annIntegrationTests({
      'production': productionTest,
    });

Future<void> productionTest(AnnTestContext ann) async {
  await ann.startApp(() => app.main());
  await ann.shot('home');
}
```

Names and signatures may change until the requirements are approved.

## Installation (from the first release)

```yaml
dev_dependencies:
  ann_flavor_test:
    git:
      url: https://github.com/anntech-dev/ann-flavor-test.git
      ref: v0.1.0
```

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
