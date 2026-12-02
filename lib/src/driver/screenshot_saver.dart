import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test_driver_extended.dart';

/// The whole body of a project's driver file: runs the integration test driver
/// and saves each screenshot the test requests.
///
/// Files go to the folder named by the `ANN_SCREENSHOT_DIR` environment
/// variable, or to `screenshots/`, with a manifest of them in `screenshots.json`.
Future<void> annIntegrationDriver() async {
  final directory = screenshotDirectory(Platform.environment);
  final saved = <String>[];
  await integrationDriver(
    // The manifest is written with the response data, also after a failure.
    writeResponseOnFailure: true,
    onScreenshot: (name, bytes, [args]) async {
      await saveScreenshot(
        name,
        bytes,
        directory: directory,
        log: stdout.writeln,
      );
      saved.add(name);
      return true;
    },
    responseDataCallback: (data) async {
      final entries = manifestEntries(
        saved: saved,
        // The key is also in the test side, which this library cannot import.
        recorded: data?['ann_screenshots'],
      );
      await writeManifest(entries, directory: directory, log: stdout.writeln);
      await writeResponseData(data);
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

/// The manifest entries: the [saved] names in the order they were taken, each
/// with the order the test [recorded] for it, or null.
List<Map<String, Object?>> manifestEntries({
  required List<String> saved,
  required Object? recorded,
}) {
  final orders = <String, int>{};
  if (recorded is List) {
    for (final entry in recorded) {
      if (entry is Map && entry['name'] is String && entry['order'] is int) {
        orders[entry['name'] as String] = entry['order'] as int;
      }
    }
  }
  return [
    for (final name in saved) {'name': name, 'order': orders[name]},
  ];
}

/// Writes [entries] as `screenshots.json` in [directory], replacing the file of
/// an earlier run.
Future<File> writeManifest(
  List<Map<String, Object?>> entries, {
  required Directory directory,
  void Function(String line)? log,
}) async {
  final file = File('${directory.path}/screenshots.json');
  try {
    await directory.create(recursive: true);
    await file.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert(entries)}\n',
      flush: true,
    );
  } on FileSystemException catch (error) {
    throw StateError(
      'The manifest could not be written to ${file.path}: ${error.message}',
    );
  }
  log?.call('Saved manifest ${file.path}');
  return file;
}
