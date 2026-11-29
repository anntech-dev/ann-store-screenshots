import 'dart:async';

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

  void handlePlatformCalls(Future<Object?> Function(MethodCall)? handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, handler);

  // Without a handler a platform call never returns in a widget test.
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    capture = _FakeCapture();
    systemUiModes = [];
    handlePlatformCalls((call) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
        systemUiModes.add(call.arguments);
      }
      return null;
    });
  });

  tearDown(() => handlePlatformCalls(null));

  AnnTestContext contextFor(WidgetTester tester) =>
      AnnTestContext(tester: tester, flavor: 'free', capture: capture);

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
}
