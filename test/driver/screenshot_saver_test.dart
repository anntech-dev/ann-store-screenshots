import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ann_store_screenshots/src/driver/screenshot_saver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// An 8-bit RGBA capture, as Android sends it.
Uint8List _androidCapture() {
  final image = img.Image(width: 3, height: 2, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(33, 150, 243, 255));
  return img.encodePng(image);
}

/// A 16-bit RGBA capture with a color profile, as iOS sends it. Each value is
/// a multiple of 257, so it has an exact 8-bit equivalent.
Uint8List _iosCapture() {
  final image = img.Image(
    width: 3,
    height: 2,
    numChannels: 4,
    format: img.Format.uint16,
  );
  for (final pixel in image) {
    pixel.setRgba(73 * 257, 148 * 257, 236 * 257, 65535);
  }
  image.iccProfile = img.IccProfile(
    'Test profile',
    img.IccProfileCompression.none,
    Uint8List.fromList(List.generate(64, (i) => i)),
  );
  return img.encodePng(image);
}

Matcher _errorNaming(String name) => throwsA(
  predicate((Object error) => '$error'.contains(name), 'names $name'),
);

void main() {
  late Directory root;
  late Directory output;

  setUp(() {
    root = Directory.systemTemp.createTempSync('ann_store_screenshots');
    output = Directory('${root.path}/shots/phone');
  });

  tearDown(() => root.deleteSync(recursive: true));

  img.Image read(File file) => img.decodePng(file.readAsBytesSync())!;

  group('REQ-DRIV-00020: folder', () {
    test('comes from ANN_SCREENSHOT_DIR', () {
      expect(
        screenshotDirectory({'ANN_SCREENSHOT_DIR': 'build/shots'}).path,
        'build/shots',
      );
    });

    test('is screenshots/ when the variable is not set or empty', () {
      expect(screenshotDirectory({}).path, 'screenshots');
      expect(
        screenshotDirectory({'ANN_SCREENSHOT_DIR': ''}).path,
        'screenshots',
      );
    });

    test('is created when missing', () async {
      await saveScreenshot('home', _androidCapture(), directory: output);

      expect(File('${output.path}/home.png').existsSync(), isTrue);
    });
  });

  group('REQ-DRIV-00030: image format', () {
    for (final entry in {
      '8-bit RGBA': _androidCapture,
      '16-bit RGBA': _iosCapture,
    }.entries) {
      test('${entry.key} becomes a 24-bit PNG of the same size', () async {
        final file = await saveScreenshot(
          'home',
          entry.value(),
          directory: output,
        );

        final image = read(file);
        expect(image.numChannels, 3);
        expect(image.bitsPerChannel, 8);
        expect((image.width, image.height), (3, 2));
      });
    }

    test('keeps the color values', () async {
      final file = await saveScreenshot(
        'home',
        _androidCapture(),
        directory: output,
      );

      final pixel = read(file).getPixel(2, 1);
      expect((pixel.r, pixel.g, pixel.b), (33, 150, 243));
    });

    test('reduces 16-bit values to 8 bits without converting colors', () async {
      final file = await saveScreenshot(
        'home',
        _iosCapture(),
        directory: output,
      );

      final pixel = read(file).getPixel(0, 0);
      expect((pixel.r, pixel.g, pixel.b), (73, 148, 236));
    });

    test('keeps the embedded color profile', () async {
      final file = await saveScreenshot(
        'home',
        _iosCapture(),
        directory: output,
      );

      final profile = read(file).iccProfile!;
      expect(profile.name, 'Test profile');
      expect(profile.decompressed(), List.generate(64, (i) => i));
    });
  });

  group('REQ-DRIV-00040: failures', () {
    test('bytes that are not an image fail, naming the screenshot', () async {
      await expectLater(
        saveScreenshot('broken_one', [1, 2, 3], directory: output),
        _errorNaming('broken_one'),
      );
    });

    test(
      'a file that cannot be written fails, naming the screenshot',
      () async {
        final blocked = File('${root.path}/blocked')..writeAsStringSync('x');

        await expectLater(
          saveScreenshot(
            'unwritten_one',
            _androidCapture(),
            directory: Directory(blocked.path),
          ),
          _errorNaming('unwritten_one'),
        );
      },
    );
  });

  group('REQ-DRIV-00050: output', () {
    test('prints one line per saved file, with its path', () async {
      final lines = <String>[];

      final file = await saveScreenshot(
        'home',
        _androidCapture(),
        directory: output,
        log: lines.add,
      );

      expect(lines, hasLength(1));
      expect(lines.single, contains(file.path));
    });
  });

  group('REQ-CONT-00020: output', () {
    test('overwrites a file of the same name and deletes no other', () async {
      output.createSync(recursive: true);
      File('${output.path}/home.png').writeAsStringSync('old');
      File('${output.path}/other.png').writeAsStringSync('keep');

      final file = await saveScreenshot(
        'home',
        _androidCapture(),
        directory: output,
      );

      expect(read(file).width, 3);
      expect(File('${output.path}/other.png').readAsStringSync(), 'keep');
    });

    for (final name in ['', 'a/b', '../up', r'a\b']) {
      test('writes only directly in the folder, so rejects "$name"', () async {
        await expectLater(
          saveScreenshot(name, _androidCapture(), directory: output),
          throwsA(isA<ArgumentError>()),
        );

        expect(root.listSync(recursive: true).whereType<File>(), isEmpty);
      });
    }
  });

  group('REQ-DRIV-00060: manifest', () {
    test('lists the saved screenshots in the order they were taken', () {
      final entries = manifestEntries(
        saved: ['report', 'home'],
        recorded: [
          {'name': 'home', 'order': 1},
          {'name': 'report', 'order': 2},
        ],
      );

      expect(entries, [
        {'name': 'report', 'order': 2},
        {'name': 'home', 'order': 1},
      ]);
    });

    test('has no order for a screenshot the test did not record', () {
      expect(manifestEntries(saved: ['home'], recorded: null), [
        {'name': 'home', 'order': null},
      ]);
    });

    test('leaves out a recorded screenshot that was not saved', () {
      expect(
        manifestEntries(
          saved: ['home'],
          recorded: [
            {'name': 'home', 'order': 1},
            {'name': 'list', 'order': 2},
          ],
        ),
        [
          {'name': 'home', 'order': 1},
        ],
      );
    });

    test('is an empty list when nothing was saved', () {
      expect(manifestEntries(saved: [], recorded: null), isEmpty);
    });

    test('is written as screenshots.json in the folder', () async {
      final file = await writeManifest([
        {'name': 'home', 'order': 1},
        {'name': 'list', 'order': null},
      ], directory: output);

      expect(file.path, '${output.path}/screenshots.json');
      expect(jsonDecode(file.readAsStringSync()), [
        {'name': 'home', 'order': 1},
        {'name': 'list', 'order': null},
      ]);
    });

    test('replaces the file of an earlier run', () async {
      await writeManifest([
        {'name': 'old', 'order': 1},
      ], directory: output);
      final file = await writeManifest([], directory: output);

      expect(jsonDecode(file.readAsStringSync()), isEmpty);
    });

    test('prints the path of the file it writes', () async {
      final lines = <String>[];
      await writeManifest([], directory: output, log: lines.add);

      expect(lines, ['Saved manifest ${output.path}/screenshots.json']);
    });
  });

  group('REQ-CONT-00040: manifest', () {
    test('keeps the same order twice and a mix with none, unsorted', () {
      final recorded = [
        {'name': 'c', 'order': 2},
        {'name': 'a', 'order': 2},
        {'name': 'b', 'order': null},
        {'name': 'd', 'order': 1},
      ];

      expect(manifestEntries(saved: ['c', 'a', 'b', 'd'], recorded: recorded), [
        {'name': 'c', 'order': 2},
        {'name': 'a', 'order': 2},
        {'name': 'b', 'order': null},
        {'name': 'd', 'order': 1},
      ]);
    });
  });
}
