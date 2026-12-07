import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// What capturing needs from the device. Tests replace it.
abstract interface class ScreenCapture {
  Future<void> prepare();

  Future<void> take(String name);
}

/// The stores of the `test_stores` dart-define: its comma-separated parts.
List<String> splitStores(String stores) => [
  for (final store in stores.split(','))
    if (store.trim().isNotEmpty) store.trim(),
];

/// The values of the `test_values` dart-define: a JSON object of strings.
Map<String, String> decodeValues(String define) {
  if (define.isEmpty) return const {};
  Object? decoded;
  try {
    decoded = jsonDecode(define);
  } on FormatException {
    // Its message quotes the text, which is private.
  }
  if (decoded is Map<String, dynamic> &&
      decoded.values.every((value) => value is String)) {
    return decoded.cast<String, String>();
  }
  fail(
    'test_values is not a JSON object of strings. Its content is not shown.',
  );
}

/// What a test function gets: the tester, the flavor, what the plugin says
/// about the run and the screenshot calls.
class AnnTestContext {
  AnnTestContext({
    required this.tester,
    required this.flavor,
    required this.capture,
    this.report,
    this.platform = const String.fromEnvironment('test_platform'),
    this.device = const String.fromEnvironment('test_device'),
    this.locale = const String.fromEnvironment('test_locale'),
    this.phoneType = const String.fromEnvironment('phone_type'),
    List<String>? stores,
    Map<String, String>? values,
  }) : stores =
           stores ?? splitStores(const String.fromEnvironment('test_stores')),
       values = Map.unmodifiable(
         values ?? decodeValues(const String.fromEnvironment('test_values')),
       );

  static final _validName = RegExp(r'^[A-Za-z0-9_-]+$');
  static const _systemBarRequests = {
    'SystemChrome.setEnabledSystemUIMode',
    // What SystemUiMode.manual is sent as.
    'SystemChrome.setEnabledSystemUIOverlays',
  };
  static const _frame = Duration(milliseconds: 200);
  static const _systemBarsAnimation = Duration(seconds: 1);
  static const _startSettleLimit = Duration(seconds: 60);
  static const _unsettledStart = Duration(seconds: 2);
  static const _step = Duration(milliseconds: 100);
  static const _settleLimit = Duration(seconds: 10);
  static const _captureLimit = Duration(seconds: 30);

  final WidgetTester tester;
  final String flavor;
  final ScreenCapture capture;

  /// The data that the driver receives after the test.
  final Map<String, dynamic> Function()? report;

  /// The `test_platform` dart-define, or empty.
  final String platform;

  /// The `test_device` dart-define, or empty.
  final String device;

  /// The `test_locale` dart-define, or empty.
  final String locale;

  /// The `phone_type` dart-define, or empty.
  final String phoneType;

  /// The `test_stores` dart-define as a list, or empty.
  final List<String> stores;

  /// The private values of the `test_values` dart-define, or empty.
  final Map<String, String> values;

  final _taken = <String>{};
  final _recorded = <Map<String, Object?>>[];

  /// Starts the app and makes it ready for [shot].
  ///
  /// On Android the system bars are hidden so that a screenshot has the size of
  /// the screen, and later requests to change them are ignored until the test
  /// ends. Pass `fullScreen: false` to keep the app's system UI mode.
  ///
  /// The app has 60 seconds to settle. Pass `settle: false` for a first screen
  /// that never stops animating: frames are then drawn for 2 seconds, and the
  /// test waits for what it needs.
  Future<void> startApp(
    FutureOr<void> Function() start, {
    bool fullScreen = true,
    bool settle = true,
  }) async {
    final onError = FlutterError.onError;
    WidgetsApp.debugAllowBannerOverride = false;
    // Restored also after a failure: the app's handler would swallow it and
    // leave the test hanging.
    try {
      await start();
      // Restored here and at the end: an app may also replace the handler while
      // it starts to draw.
      FlutterError.onError = onError;
      await _waitForStart(settle, _unsettledStart);
      FlutterError.onError = onError;

      // After the start, which may set a system UI mode of its own.
      if (fullScreen && defaultTargetPlatform == TargetPlatform.android) {
        final hidden = SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.immersiveSticky,
        );
        // Once that request is sent, and before the app can send another.
        _ignoreSystemBarRequests();
        await hidden;
        await tester.pump(_systemBarsAnimation);
      }
      await capture.prepare();
      await _waitForStart(settle, _frame);
    } finally {
      FlutterError.onError = onError;
    }
  }

  /// Takes the screenshot [name], once per test.
  ///
  /// The screen has 10 seconds to settle. Pass `settle: false` for a screen that
  /// never stops animating.
  ///
  /// [order] is recorded with the name in the manifest the driver writes. It
  /// changes nothing else.
  Future<void> shot(String name, {bool settle = true, int? order}) async {
    if (!_validName.hasMatch(name)) {
      fail(
        '"$name" is not a screenshot name: use only letters, digits, _ and -',
      );
    }
    if (!_taken.add(name)) return;

    if (settle) await _settle(name);
    // Android never completes a capture when no frame was drawn since the last.
    tester.binding.scheduleFrame();
    await tester.pump(_frame);

    await capture
        .take(name)
        .timeout(
          _captureLimit,
          onTimeout: () => fail(
            'Screenshot "$name" did not complete within '
            '${_captureLimit.inSeconds} seconds',
          ),
        );

    _recorded.add({'name': name, 'order': order});
    // The key is also in the driver, which cannot import this library.
    report?.call()['ann_screenshots'] = List.of(_recorded);
  }

  /// Answers requests to change the system bars without passing them on, until
  /// the test ends.
  void _ignoreSystemBarRequests() {
    final messenger = tester.binding.defaultBinaryMessenger;
    final earlier = messenger.allMessagesHandler;
    const platform = SystemChannels.platform;
    // Sees every message, so that a mock a test set for a channel stays in use.
    messenger.allMessagesHandler = (channel, mock, message) {
      if (channel == platform.name &&
          _systemBarRequests.contains(
            platform.codec.decodeMethodCall(message).method,
          )) {
        return Future.value(platform.codec.encodeSuccessEnvelope(null));
      }
      if (earlier != null) return earlier(channel, mock, message);
      if (mock != null) return mock(message);
      return messenger.delegate.send(channel, message);
    };
    addTearDown(() => messenger.allMessagesHandler = earlier);
  }

  /// Waits until the app settles, or else draws frames for [unsettled].
  Future<void> _waitForStart(bool settle, Duration unsettled) async {
    if (!settle) {
      final end = tester.binding.clock.now().add(unsettled);
      do {
        await tester.pump(_step);
      } while (tester.binding.clock.now().isBefore(end));
      return;
    }
    try {
      await tester.pumpAndSettle(
        _frame,
        EnginePhase.sendSemanticsUpdate,
        _startSettleLimit,
      );
    } on FlutterError {
      fail(
        'startApp: the app did not settle within '
        '${_startSettleLimit.inSeconds} seconds. Pass settle: false for a first '
        'screen that never stops animating, and wait for what the test needs.',
      );
    }
  }

  Future<void> _settle(String name) async {
    try {
      await tester.pumpAndSettle(
        _frame,
        EnginePhase.sendSemanticsUpdate,
        _settleLimit,
      );
    } on FlutterError {
      fail(
        'Screenshot "$name": the screen did not settle within '
        '${_settleLimit.inSeconds} seconds. Pass settle: false for a screen '
        'that never stops animating.',
      );
    }
  }
}
