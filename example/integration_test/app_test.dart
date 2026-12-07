import 'package:ann_store_screenshots/ann_store_screenshots.dart';
import 'package:ann_store_screenshots_example/main.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// One entry per flavor, chosen with --dart-define=flavor=<name>.
void main() => annIntegrationTests({
  'free': storeScreenshots,
  'paid': storeScreenshots,
  'busy': busyScreenshots,
  'bars': storeScreenshots,
  'ordered': orderedScreenshots,
  'info': runInformation,
  'values': privateValues,
});

Future<void> storeScreenshots(AnnTestContext ann) async {
  await ann.startApp(app.main);
  await ann.shot('01_home');

  await ann.tester.tap(find.byKey(const Key('open-list')));
  await ann.tester.pumpUntilFound(find.text('Item 5'));
  await ann.shot('02_list');

  await ann.tester.tap(find.byKey(const Key('open-busy')));
  await ann.tester.pumpUntilFound(find.byKey(const Key('busy')));
  // The screen never settles, so capture a single frame.
  await ann.shot('03_activity', settle: false);
}

/// For a first screen that never stops animating.
Future<void> busyScreenshots(AnnTestContext ann) async {
  await ann.startApp(app.main, settle: false);
  await ann.tester.pumpUntilFound(find.byKey(const Key('busy')));
  await ann.shot('01_busy', settle: false);
}

/// Takes the pictures out of order, and one without an order.
Future<void> orderedScreenshots(AnnTestContext ann) async {
  await ann.startApp(app.main);
  await ann.shot('home', order: 2);

  await ann.tester.tap(find.byKey(const Key('open-list')));
  await ann.tester.pumpUntilFound(find.text('Item 5'));
  await ann.shot('list', order: 1);
  await ann.shot('list_again');
}

/// Checks what the plugin passes, which the README gives as dart-defines.
Future<void> runInformation(AnnTestContext ann) async {
  expect(ann.platform, 'android');
  expect(ann.device, 'phone');
  expect(ann.stores, ['google_play', 'amazon']);
  expect(ann.locale, 'en-US');
  expect(ann.phoneType, 'phone');
  expect(ann.flavor, 'info');
}

/// Checks the private values, which the README gives as a dart-define. They are
/// made up: a real test would type them into its sign-in screen.
Future<void> privateValues(AnnTestContext ann) async {
  await ann.startApp(app.main);
  expect(ann.values, {
    'test_username': 'demo',
    'test_password': 'not-a-real-password',
  });
  await ann.shot('01_home');
}
