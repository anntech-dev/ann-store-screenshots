import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the changelog has an entry for the pubspec version', () {
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);

    expect(File('CHANGELOG.md').readAsLinesSync(), contains('## $version'));
  });
}
