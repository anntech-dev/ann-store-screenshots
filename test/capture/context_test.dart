import 'dart:async';
import 'dart:convert';

import 'package:ann_store_screenshots/src/capture/context.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCapture implements ScreenCapture {
  final events = <String>[];
  // Late, so that it belongs to the test's fake zone and not to that of setUp.
  late final started = Completer<void>();
  bool hang = false;
  void Function()? onTake;
  Future<void> Function()? onPrepare;

  @override
  Future<void> prepare() async {
    events.add('prepare');
    await onPrepare?.call();
  }

  @override
  Future<void> take(String name) {
    events.add('take $name');
    onTake?.call();
    if (!started.isCompleted) started.complete();
    return hang ? Completer<void>().future : Future<void>.value();
  }
}

class _Animation extends StatefulWidget {
  const _Animation({required this.endless, this.onDone});

  final bool endless;
  final VoidCallback? onDone;

  @override
  State<_Animation> createState() => _AnimationState();
}

class _AnimationState extends State<_Animation>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    if (widget.endless) {
      controller.repeat();
    } else {
      controller.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (_, _) => SizedBox(width: controller.value, height: 1),
  );
}

void main() {
  late _FakeCapture capture;
  late List<Object?> systemUiModes;
  late List<String> platformCalls;

  void handlePlatformCalls(Future<Object?> Function(MethodCall)? handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, handler);

  // Without a handler a platform call never returns in a widget test.
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    capture = _FakeCapture();
    systemUiModes = [];
    platformCalls = [];
    handlePlatformCalls((call) async {
      platformCalls.add(call.method);
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
        systemUiModes.add(call.arguments);
      }
      return null;
    });
  });

  tearDown(() => handlePlatformCalls(null));

  AnnTestContext contextFor(
    WidgetTester tester, {
    Map<String, dynamic> Function()? report,
  }) => AnnTestContext(
    tester: tester,
    flavor: 'free',
    capture: capture,
    report: report,
  );

  group('REQ-CAPT-00020: starting the app', () {
    testWidgets('runs the start function, then prepares capture', (
      tester,
    ) async {
      await contextFor(tester).startApp(() => capture.events.add('start'));

      expect(capture.events, ['start', 'prepare']);
    });

    // The handler is put back before expecting: a replaced one would swallow the
    // failure and leave the test hanging.
    testWidgets('restores FlutterError.onError', (tester) async {
      final before = FlutterError.onError;

      await contextFor(tester).startApp(() {
        FlutterError.onError = (_) {};
      });
      final after = FlutterError.onError;
      FlutterError.onError = before;

      expect(after, same(before));
    });

    testWidgets('restores a handler replaced while the app settles', (
      tester,
    ) async {
      final before = FlutterError.onError;

      await contextFor(tester).startApp(
        () => tester.pumpWidget(
          _Animation(
            endless: false,
            onDone: () => FlutterError.onError = (_) {},
          ),
        ),
      );
      final after = FlutterError.onError;
      FlutterError.onError = before;

      expect(after, same(before));
    });

    testWidgets('restores FlutterError.onError when the start fails', (
      tester,
    ) async {
      final before = FlutterError.onError;

      Object? failure;
      try {
        await contextFor(tester).startApp(() {
          FlutterError.onError = (_) {};
          throw StateError('no start');
        });
      } on StateError catch (error) {
        failure = error;
      }
      final after = FlutterError.onError;
      FlutterError.onError = before;

      expect(failure, isNotNull);
      expect(after, same(before));
    });

    testWidgets('waits for the app to settle', (tester) async {
      var done = false;

      await contextFor(tester).startApp(
        () => tester.pumpWidget(
          _Animation(endless: false, onDone: () => done = true),
        ),
      );

      expect(done, isTrue);
    });

    // Starts the app and returns the failure and how long it took. The handler
    // is put back before returning, so that expectations can be reported.
    Future<(TestFailure?, Duration, bool)> startOf(
      WidgetTester tester,
      Future<void> Function() start, {
      bool settle = true,
    }) async {
      final before = FlutterError.onError;
      final begin = tester.binding.clock.now();
      TestFailure? failure;
      try {
        await contextFor(tester).startApp(start, settle: settle);
      } on TestFailure catch (error) {
        failure = error;
      }
      final elapsed = tester.binding.clock.now().difference(begin);
      final restored = identical(FlutterError.onError, before);
      FlutterError.onError = before;
      return (failure, elapsed, restored);
    }

    final namesTheWayOut = isA<TestFailure>().having(
      (failure) => failure.message,
      'message',
      allOf(contains('startApp'), contains('settle: false')),
    );

    testWidgets('fails after 60 seconds on an app that never settles', (
      tester,
    ) async {
      final (failure, elapsed, restored) = await startOf(tester, () {
        FlutterError.onError = (_) {};
        return tester.pumpWidget(const _Animation(endless: true));
      });

      expect(failure, namesTheWayOut);
      expect(elapsed.inSeconds, inInclusiveRange(60, 61));
      expect(restored, isTrue);
      expect(capture.events, isEmpty);
    });

    testWidgets('limits the wait after preparing capture too', (tester) async {
      capture.onPrepare = () =>
          tester.pumpWidget(const _Animation(endless: true));

      final (failure, elapsed, restored) = await startOf(tester, () async {});

      expect(failure, namesTheWayOut);
      expect(elapsed.inSeconds, inInclusiveRange(60, 62));
      expect(restored, isTrue);
    });

    testWidgets('draws frames for 2 seconds when asked not to settle', (
      tester,
    ) async {
      final (failure, elapsed, restored) = await startOf(
        tester,
        () => tester.pumpWidget(const _Animation(endless: true)),
        settle: false,
      );

      expect(failure, isNull);
      expect(elapsed.inMilliseconds, inInclusiveRange(2000, 2400));
      expect(restored, isTrue);
      expect(capture.events, ['prepare']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('restores a handler replaced during those 2 seconds', (
      tester,
    ) async {
      var replaced = false;

      final (_, _, restored) = await startOf(
        tester,
        () => tester.pumpWidget(
          _Animation(
            endless: false,
            onDone: () {
              replaced = true;
              FlutterError.onError = (_) {};
            },
          ),
        ),
        settle: false,
      );

      expect(replaced, isTrue);
      expect(restored, isTrue);
    });

    testWidgets('hides the debug banner', (tester) async {
      try {
        await contextFor(tester).startApp(() {});

        expect(WidgetsApp.debugAllowBannerOverride, isFalse);
      } finally {
        WidgetsApp.debugAllowBannerOverride = true;
      }
    });

    testWidgets('on Android covers the whole screen', (tester) async {
      await contextFor(tester).startApp(() {});

      expect(systemUiModes, ['SystemUiMode.immersiveSticky']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('keeps the system UI mode when asked to', (tester) async {
      await contextFor(tester).startApp(() {}, fullScreen: false);

      expect(systemUiModes, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('leaves the system UI mode alone on iOS', (tester) async {
      await contextFor(tester).startApp(() {});

      expect(systemUiModes, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('REQ-CAPT-00020: keeping the system bars hidden', () {
    // Every way to ask for system bars, as an app or a test would.
    Future<void> askForSystemBars() async {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
      for (final mode in SystemUiMode.values) {
        if (mode == SystemUiMode.manual) continue;
        await SystemChrome.setEnabledSystemUIMode(mode);
      }
    }

    testWidgets('on Android ignores later requests', (tester) async {
      await contextFor(tester).startApp(() {});
      platformCalls.clear();

      await askForSystemBars();

      expect(platformCalls, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('ignores them already while preparing', (tester) async {
      capture.onPrepare = askForSystemBars;

      await contextFor(tester).startApp(() {});

      expect(systemUiModes, ['SystemUiMode.immersiveSticky']);
      expect(platformCalls, ['SystemChrome.setEnabledSystemUIMode']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('passes other platform requests on', (tester) async {
      const other = MethodChannel('ann/other');
      const unanswered = MethodChannel('ann/unanswered');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(other, (call) async => call.method);
      addTearDown(() => messenger.setMockMethodCallHandler(other, null));
      await contextFor(tester).startApp(() {});
      platformCalls.clear();

      await Clipboard.setData(const ClipboardData(text: 'text'));
      await SystemChrome.restoreSystemUIOverlays();

      expect(platformCalls, [
        'Clipboard.setData',
        'SystemChrome.restoreSystemUIOverlays',
      ]);
      expect(await other.invokeMethod<String>('ping'), 'ping');
      // Only the platform answers a channel without a mock, outside the fake
      // zone of a widget test.
      Object? answer;
      await tester.runAsync(() async {
        try {
          await unanswered.invokeMethod<void>('ping');
        } on MissingPluginException catch (error) {
          answer = error;
        }
      });
      expect(answer, isA<MissingPluginException>());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('keeps and restores a handler of all messages', (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      final seen = <String>[];
      Future<ByteData?>? earlier(
        String channel,
        MessageHandler? handler,
        ByteData? message,
      ) {
        seen.add(channel);
        return handler?.call(message);
      }

      messenger.allMessagesHandler = earlier;
      // Registered first, so it runs after what startApp registers.
      addTearDown(() {
        final left = messenger.allMessagesHandler;
        messenger.allMessagesHandler = null;
        expect(left, same(earlier));
      });
      await contextFor(tester).startApp(() {});
      seen.clear();

      await askForSystemBars();
      await Clipboard.setData(const ClipboardData(text: 'text'));

      expect(seen, [SystemChannels.platform.name]);
      expect(messenger.allMessagesHandler, isNot(same(earlier)));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('lets requests through with fullScreen: false', (tester) async {
      await contextFor(tester).startApp(() {}, fullScreen: false);

      await askForSystemBars();

      expect(platformCalls, hasLength(SystemUiMode.values.length));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('lets requests through on iOS', (tester) async {
      await contextFor(tester).startApp(() {});

      await askForSystemBars();

      expect(platformCalls, hasLength(SystemUiMode.values.length));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('REQ-CAPT-00030: taking a screenshot', () {
    testWidgets('captures under the name', (tester) async {
      await contextFor(tester).shot('01_home-screen');

      expect(capture.events, ['take 01_home-screen']);
    });

    testWidgets('renders a new frame first, also on an unchanged screen', (
      tester,
    ) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      var rendered = false;
      var renderedBeforeTake = false;
      tester.binding.addPostFrameCallback((_) => rendered = true);
      capture.onTake = () => renderedBeforeTake = rendered;

      await contextFor(tester).shot('home');

      expect(renderedBeforeTake, isTrue);
    });

    testWidgets('waits for the screen to settle', (tester) async {
      var done = false;
      var doneBeforeTake = false;
      await tester.pumpWidget(
        _Animation(endless: false, onDone: () => done = true),
      );
      capture.onTake = () => doneBeforeTake = done;

      await contextFor(tester).shot('home');

      expect(doneBeforeTake, isTrue);
    });

    testWidgets('can capture a screen that never stops animating', (
      tester,
    ) async {
      await tester.pumpWidget(const _Animation(endless: true));

      await contextFor(tester).shot('home', settle: false);

      expect(capture.events, ['take home']);
    });

    testWidgets('fails after 10 seconds on a screen that never settles', (
      tester,
    ) async {
      await tester.pumpWidget(const _Animation(endless: true));
      final start = tester.binding.clock.now();

      TestFailure? failure;
      try {
        await contextFor(tester).shot('busy_screen');
      } on TestFailure catch (error) {
        failure = error;
      }
      final waited = tester.binding.clock.now().difference(start);

      expect(
        failure?.message,
        allOf(contains('busy_screen'), contains('settle: false')),
      );
      expect(waited.inSeconds, inInclusiveRange(10, 11));
      expect(capture.events, isEmpty);
    });

    testWidgets('captures a name once per test', (tester) async {
      final ann = contextFor(tester);

      await ann.shot('home');
      await ann.shot('home');
      await ann.shot('list');

      expect(capture.events, ['take home', 'take list']);
    });

    for (final name in ['', 'two words', 'a/b', '../up', 'home.png']) {
      testWidgets('rejects the name "$name"', (tester) async {
        await expectLater(
          contextFor(tester).shot(name),
          throwsA(isA<TestFailure>()),
        );

        expect(capture.events, isEmpty);
      });
    }

    testWidgets('fails after 30 seconds, naming a capture that hangs', (
      tester,
    ) async {
      capture.hang = true;
      Object? failure;

      final result = contextFor(tester).shot('slow_screen').catchError((
        Object error,
      ) {
        failure = error;
      });
      await Future.any<void>([capture.started.future, result]);
      await tester.pump(const Duration(seconds: 29));
      expect(failure, isNull);
      await tester.pump(const Duration(seconds: 2));

      expect(
        failure,
        isA<TestFailure>().having(
          (failure) => failure.message,
          'message',
          contains('slow_screen'),
        ),
      );
    });
  });

  group('REQ-CAPT-00080: run information', () {
    testWidgets('gives what the plugin passed', (tester) async {
      final ann = AnnTestContext(
        tester: tester,
        flavor: 'free',
        capture: capture,
        platform: 'android',
        device: 'phone',
        stores: ['google_play', 'amazon'],
        locale: 'en-US',
        phoneType: 'tablet',
      );

      expect(ann.platform, 'android');
      expect(ann.device, 'phone');
      expect(ann.stores, ['google_play', 'amazon']);
      expect(ann.locale, 'en-US');
      expect(ann.phoneType, 'tablet');
      expect(ann.flavor, 'free');
    });

    testWidgets('gives empty values for what was not passed', (tester) async {
      final ann = contextFor(tester);

      expect(ann.platform, isEmpty);
      expect(ann.device, isEmpty);
      expect(ann.stores, isEmpty);
      expect(ann.locale, isEmpty);
      expect(ann.phoneType, isEmpty);
    });

    test('splits the stores at commas', () {
      expect(splitStores('google_play,amazon'), ['google_play', 'amazon']);
      expect(splitStores(' google_play , ,amazon,'), ['google_play', 'amazon']);
      expect(splitStores(''), isEmpty);
    });
  });

  group('REQ-CAPT-00090: order of screenshots', () {
    testWidgets('records the order with the name, null when not given', (
      tester,
    ) async {
      final report = <String, dynamic>{};
      final ann = contextFor(tester, report: () => report);

      await ann.shot('home', order: 2);
      await ann.shot('list');

      expect(report['ann_screenshots'], [
        {'name': 'home', 'order': 2},
        {'name': 'list', 'order': null},
      ]);
    });

    testWidgets('the first call with a name decides', (tester) async {
      final report = <String, dynamic>{};
      final ann = contextFor(tester, report: () => report);

      await ann.shot('home', order: 1);
      await ann.shot('home', order: 5);

      expect(report['ann_screenshots'], [
        {'name': 'home', 'order': 1},
      ]);
    });

    testWidgets('captures as without an order', (tester) async {
      await contextFor(tester).shot('home', order: 3);
      await contextFor(tester).shot('list');

      expect(capture.events, ['take home', 'take list']);
    });
  });

  group('REQ-CAPT-00100: private values', () {
    AnnTestContext contextWith(
      WidgetTester tester,
      Map<String, String> values, {
      Map<String, dynamic> Function()? report,
    }) => AnnTestContext(
      tester: tester,
      flavor: 'free',
      capture: capture,
      report: report,
      values: values,
    );

    testWidgets('gives them to the test, unchangeable', (tester) async {
      final ann = contextWith(tester, {'test_username': 'a'});

      expect(ann.values, {'test_username': 'a'});
      expect(() => ann.values['other'] = 'b', throwsUnsupportedError);
    });

    testWidgets('is empty when nothing was passed', (tester) async {
      expect(contextFor(tester).values, isEmpty);
    });

    testWidgets('puts no value in the data for the driver', (tester) async {
      final report = <String, dynamic>{};
      final ann = contextWith(tester, {
        'test_password': 'hunter2',
      }, report: () => report);

      await ann.shot('home');

      expect(jsonEncode(report), isNot(contains('hunter2')));
    });

    test('decodes a JSON object of strings', () {
      expect(decodeValues('{"test_username":"a","test_password":"b"}'), {
        'test_username': 'a',
        'test_password': 'b',
      });
      expect(decodeValues(''), isEmpty);
      expect(decodeValues('{}'), isEmpty);
    });

    test('keeps every character of a value', () {
      const values = {'name': 'a "b", {c} #d=e \'f\' \$g \\h пароль 密码\n '};

      expect(decodeValues(jsonEncode(values)), values);
    });

    for (final define in [
      '   ',
      'hunter2',
      '{"test_password":"hunter2"',
      '["hunter2"]',
      '"hunter2"',
      '{"hunter2":1}',
      '{"hunter2":null}',
      '{"a":"b","c":{"d":"hunter2"}}',
    ]) {
      test('fails on $define without showing it', () {
        expect(
          () => decodeValues(define),
          throwsA(
            isA<TestFailure>().having(
              (failure) => failure.message,
              'message',
              'test_values is not a JSON object of strings. '
                  'Its content is not shown.',
            ),
          ),
        );
      });
    }
  });
}
