import 'dart:typed_data';

import 'package:ann_store_screenshots/src/capture/layer_capture.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

const _red = Color(0xFFFF0000);

void main() {
  late Map<String, dynamic> report;

  setUp(() => report = {});

  LayerCapture captureOf(WidgetTester tester) => LayerCapture(
    view: () => tester.binding.renderViews.first,
    report: () => report,
  );

  /// A screen of 96×54 logical and 192×108 physical pixels, all red.
  Future<void> pumpRedScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(192, 108);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ColoredBox(color: _red));
  }

  List<Map<String, Object>> screenshots() => [
    for (final entry in report['screenshots'] as List<dynamic>)
      entry as Map<String, Object>,
  ];

  group('REQ-CAPT-00060: capture on Apple TV', () {
    testWidgets('reports an opaque image of the physical size', (tester) async {
      await pumpRedScreen(tester);

      await tester.runAsync(() => captureOf(tester).take('home'));

      final screenshot = screenshots().single;
      expect(screenshot['screenshotName'], 'home');
      final image = img.decodePng(screenshot['bytes']! as Uint8List)!;
      expect((image.width, image.height), (192, 108));
      // The far corner is red only when the whole screen was drawn to scale.
      final corner = image.getPixel(191, 107);
      expect((corner.r, corner.g, corner.b, corner.a), (255, 0, 0, 255));
    });

    testWidgets('adds to the screenshots already reported', (tester) async {
      await pumpRedScreen(tester);
      final capture = captureOf(tester);

      await tester.runAsync(() async {
        await capture.take('home');
        await capture.take('list');
      });

      expect(screenshots().map((entry) => entry['screenshotName']), [
        'home',
        'list',
      ]);
    });

    testWidgets('needs no preparation', (tester) async {
      await captureOf(tester).prepare();

      expect(report, isEmpty);
    });

    testWidgets('fails, naming the screenshot, without a rendered layer', (
      tester,
    ) async {
      final capture = LayerCapture(
        view: () => RenderView(view: tester.view),
        report: () => report,
      );

      TestFailure? failure;
      try {
        await capture.take('no_layer');
      } on TestFailure catch (error) {
        failure = error;
      }

      expect(
        failure?.message,
        allOf(contains('no_layer'), contains('debug build')),
      );
      expect(report, isEmpty);
    });

    testWidgets('fails, naming the screenshot, when drawing fails', (
      tester,
    ) async {
      await pumpRedScreen(tester);
      tester.view.physicalSize = Size.zero;

      Object? failure;
      await tester.runAsync(() async {
        try {
          await captureOf(tester).take('empty_screen');
        } on TestFailure catch (error) {
          failure = error;
        }
      });

      expect(
        failure,
        isA<TestFailure>().having(
          (failure) => failure.message,
          'message',
          contains('empty_screen'),
        ),
      );
      expect(report, isEmpty);
    });
  });
}
