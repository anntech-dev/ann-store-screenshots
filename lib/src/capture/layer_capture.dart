import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'context.dart';

/// Captures what Flutter draws, for Apple TV, where `integration_test` cannot
/// capture the screen. Native views are not part of the image.
class LayerCapture implements ScreenCapture {
  LayerCapture({required this.view, required this.report});

  final RenderView Function() view;

  /// The data that the integration test driver receives after the tests.
  final Map<String, dynamic> Function() report;

  @override
  Future<void> prepare() async {}

  @override
  Future<void> take(String name) async {
    final renderView = view();
    // Flutter exposes the layer of the whole screen in debug builds only.
    final layer = renderView.debugLayer;
    if (layer is! OffsetLayer) {
      _fail(name, 'there is no rendered layer. Apple TV needs a debug build.');
    }

    final ByteData? data;
    try {
      // The root layer's coordinates are physical pixels.
      final image = await layer.toImage(
        Offset.zero & renderView.flutterView.physicalSize,
      );
      try {
        data = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
    } catch (error) {
      _fail(name, '$error');
    }
    if (data == null) _fail(name, 'the image could not be encoded as PNG.');

    // The driver saves this list, which `takeScreenshot` fills elsewhere.
    final screenshots =
        report().putIfAbsent('screenshots', () => <dynamic>[]) as List<dynamic>;
    screenshots.add(<String, Object>{
      'screenshotName': name,
      'bytes': data.buffer.asUint8List(),
    });
  }

  Never _fail(String name, String reason) =>
      fail('Screenshot "$name" could not be captured: $reason');
}
