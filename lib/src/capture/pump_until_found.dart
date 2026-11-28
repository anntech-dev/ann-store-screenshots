import 'package:flutter_test/flutter_test.dart';

extension AnnPumpUntilFound on WidgetTester {
  /// Pumps until [finder] matches, and fails the test after [timeout].
  Future<void> pumpUntilFound(
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    // The binding's clock is simulated in widget tests and real on a device.
    final deadline = binding.clock.now().add(timeout);
    while (!any(finder)) {
      if (!binding.clock.now().isBefore(deadline)) {
        fail('Not found within $timeout: $finder');
      }
      await pump(const Duration(milliseconds: 100));
    }
  }
}
