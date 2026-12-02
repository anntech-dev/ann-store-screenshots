import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'binding_capture.dart';
import 'context.dart';
import 'layer_capture.dart';

typedef AnnTest = Future<void> Function(AnnTestContext ann);

/// The whole body of a test's `main`: runs the test that [tests] holds for the
/// `flavor` dart-define.
///
/// The test is described by the `testcase_name` dart-define, or by the flavor.
void annIntegrationTests(Map<String, AnnTest> tests) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // A test fails when it ends with more semantics handles than it started with,
  // and Flutter takes one when the platform turns semantics on. An Apple
  // simulator does so as the app appears, which can be after the test has
  // started, so semantics is held on from before the test.
  binding.platformDispatcher.semanticsEnabledTestValue = true;
  const flavor = String.fromEnvironment('flavor');
  const testCaseName = String.fromEnvironment('testcase_name');

  testWidgets(describeTest(flavor: flavor, testCaseName: testCaseName), (
    tester,
  ) async {
    final test = selectTest(tests, flavor);
    await test(
      AnnTestContext(
        tester: tester,
        flavor: flavor,
        capture: captureFor(Platform.operatingSystem, binding),
        report: () => binding.reportData ??= <String, dynamic>{},
      ),
    );
  });
}

/// How screenshots are taken on [operatingSystem]. Apple TV reports itself as
/// iOS to Flutter, so only the system's name tells the two apart.
ScreenCapture captureFor(
  String operatingSystem,
  IntegrationTestWidgetsFlutterBinding binding,
) => operatingSystem == 'tvos'
    ? LayerCapture(
        view: () => binding.renderViews.first,
        report: () => binding.reportData ??= <String, dynamic>{},
      )
    : BindingCapture(binding);

AnnTest selectTest(Map<String, AnnTest> tests, String flavor) {
  final known = tests.keys.join(', ');
  return tests[flavor] ??
      fail(
        flavor.isEmpty
            ? 'No flavor: pass --dart-define=flavor=<name>. '
                  'Known flavors: $known'
            : 'Unknown flavor "$flavor". Known flavors: $known',
      );
}

String describeTest({required String flavor, required String testCaseName}) {
  if (testCaseName.isNotEmpty) return testCaseName;
  return flavor.isNotEmpty ? flavor : 'no flavor';
}
