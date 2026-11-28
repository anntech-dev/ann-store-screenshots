import 'dart:async';

import 'package:ann_store_screenshots/ann_store_screenshots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Late extends StatefulWidget {
  const _Late();

  @override
  State<_Late> createState() => _LateState();
}

class _LateState extends State<_Late> {
  bool shown = false;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(
      const Duration(seconds: 2),
      () => setState(() => shown = true),
    );
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text(shown ? 'ready' : 'loading', textDirection: TextDirection.ltr);
}

void main() {
  group('REQ-CAPT-00050: waiting for a widget', () {
    testWidgets('returns once the widget appears', (tester) async {
      await tester.pumpWidget(const _Late());

      await tester.pumpUntilFound(find.text('ready'));

      expect(find.text('ready'), findsOneWidget);
    });

    testWidgets('fails after the time limit, naming the finder', (
      tester,
    ) async {
      await tester.pumpWidget(const _Late());

      TestFailure? failure;
      try {
        await tester.pumpUntilFound(
          find.text('never'),
          timeout: const Duration(seconds: 1),
        );
      } on TestFailure catch (error) {
        failure = error;
      }

      expect(failure?.message, contains('never'));
    });
  });
}
