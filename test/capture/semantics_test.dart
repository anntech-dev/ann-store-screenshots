import 'package:ann_store_screenshots/src/capture/entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _flavor = String.fromEnvironment('flavor');
const _leak = 'A SemanticsHandle was active at the end of the test';

// A file of its own: a test run has one binding, and this is the device one.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('REQ-CAPT-00070: the platform turns semantics on during a test', () {
    annIntegrationTests({
      _flavor: (ann) async {
        // How a widget test makes the platform turn semantics on.
        ann.tester.platformDispatcher.semanticsEnabledTestValue = true;
      },
    });
  });

  group('REQ-CAPT-00070: a handle the test does not dispose', () {
    final failures = <String>[];
    late TestExceptionReporter report;

    // Collects the failure that the test below is meant to have.
    setUpAll(() {
      report = reportTestException;
      reportTestException = (details, _) =>
          failures.add(details.exceptionAsString());
    });
    tearDownAll(() => reportTestException = report);
    tearDown(() => expect(failures, [contains(_leak)]));

    annIntegrationTests({
      _flavor: (ann) async {
        ann.tester.ensureSemantics();
      },
    });
  });
}
