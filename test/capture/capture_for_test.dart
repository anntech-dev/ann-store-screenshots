import 'package:ann_store_screenshots/src/capture/binding_capture.dart';
import 'package:ann_store_screenshots/src/capture/entry.dart';
import 'package:ann_store_screenshots/src/capture/layer_capture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// A file of its own: a test run has one binding, and this is the device one.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('REQ-CAPT-00060: choice of capture', () {
    test('Apple TV captures from the rendered layer', () {
      expect(captureFor('tvos', binding), isA<LayerCapture>());
    });

    for (final system in ['android', 'ios']) {
      test('$system captures through integration_test', () {
        expect(captureFor(system, binding), isA<BindingCapture>());
      });
    }

    test('the capture reports to the binding', () {
      final capture = captureFor('tvos', binding) as LayerCapture;

      capture.report()['marker'] = true;

      expect(binding.reportData, containsPair('marker', true));
    });
  });
}
