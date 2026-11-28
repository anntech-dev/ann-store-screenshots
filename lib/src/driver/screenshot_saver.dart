import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test_driver_extended.dart';

/// The whole body of a project's driver file: runs the integration test driver
/// and saves each screenshot the test requests.
///
/// Files go to the folder named by the `ANN_SCREENSHOT_DIR` environment
/// variable, or to `screenshots/`.
Future<void> annIntegrationDriver() async {
  final directory = screenshotDirectory(Platform.environment);
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      await saveScreenshot(
        name,
        bytes,
        directory: directory,
        log: stdout.writeln,
      );
      return true;
    },
  );
}

Directory screenshotDirectory(Map<String, String> environment) {
  final path = environment['ANN_SCREENSHOT_DIR'] ?? '';
  return Directory(path.isEmpty ? 'screenshots' : path);
}

/// Writes the captured PNG [bytes] as `<name>.png` with 8 bits per channel and
/// no alpha. An embedded color profile stays, and colors are not converted.
Future<File> saveScreenshot(
  String name,
  List<int> bytes, {
  required Directory directory,
  void Function(String line)? log,
}) async {
  if (name.isEmpty || name.contains('/') || name.contains(r'\')) {
    throw ArgumentError.value(name, 'name', 'must be a file name, not a path');
  }

  final img.Image? captured;
  try {
    captured = img.decodePng(Uint8List.fromList(bytes));
  } catch (error) {
    throw StateError('Screenshot "$name" could not be decoded: $error');
  }
  if (captured == null) {
    throw StateError('Screenshot "$name" is not a PNG image');
  }
  final png = img.encodePng(
    captured.convert(format: img.Format.uint8, numChannels: 3),
  );

  final file = File('${directory.path}/$name.png');
  try {
    await directory.create(recursive: true);
    await file.writeAsBytes(png, flush: true);
  } on FileSystemException catch (error) {
    throw StateError(
      'Screenshot "$name" could not be written to ${file.path}: '
      '${error.message}',
    );
  }
  log?.call('Saved screenshot ${file.path}');
  return file;
}
