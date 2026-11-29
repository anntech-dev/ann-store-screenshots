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
