import 'package:ann_store_screenshots/src/capture/context.dart';
import 'package:ann_store_screenshots/src/capture/entry.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _first(AnnTestContext ann) async {}

Future<void> _second(AnnTestContext ann) async {}

final _tests = <String, AnnTest>{'free': _first, 'paid': _second};

Matcher _failureNaming(List<String> parts) => throwsA(
  isA<TestFailure>().having(
    (failure) => failure.message,
    'message',
    allOf([for (final part in parts) contains(part)]),
  ),
);

void main() {
  group('REQ-CAPT-00010: entry point', () {
    test('selects the test of the flavor', () {
      expect(selectTest(_tests, 'paid'), same(_second));
    });

    test('a missing flavor fails and lists the known flavors', () {
      expect(
        () => selectTest(_tests, ''),
        _failureNaming(['flavor', 'free', 'paid']),
      );
    });

    test('an unknown flavor fails, naming it and the known flavors', () {
      expect(
        () => selectTest(_tests, 'gold'),
        _failureNaming(['gold', 'free', 'paid']),
      );
    });

    test('the test is described by testcase_name', () {
      expect(
        describeTest(flavor: 'free', testCaseName: 'Store pictures'),
        'Store pictures',
      );
    });

    test('the flavor describes the test when testcase_name is empty', () {
      expect(describeTest(flavor: 'free', testCaseName: ''), 'free');
    });
  });
}
