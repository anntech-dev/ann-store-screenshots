import 'package:flutter/foundation.dart';
import 'package:integration_test/integration_test.dart';

import 'context.dart';

/// Captures through the integration test binding of a running device.
class BindingCapture implements ScreenCapture {
  BindingCapture(this.binding);

  final IntegrationTestWidgetsFlutterBinding binding;

  @override
  Future<void> prepare() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await binding.convertFlutterSurfaceToImage();
    }
  }

  @override
  Future<void> take(String name) => binding.takeScreenshot(name);
}
