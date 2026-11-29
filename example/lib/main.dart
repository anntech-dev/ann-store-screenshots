import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _flavor = String.fromEnvironment('flavor', defaultValue: 'free');
const _blue = Color(0xFF1565C0);
const _white = Color(0xFFFFFFFF);

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: _blue,
    textStyle: const TextStyle(color: Color(0xFF202020), fontSize: 20),
    builder: (_, _) => const _Screens(),
  );
}

enum _Screen { home, list, busy }

class _Screens extends StatefulWidget {
  const _Screens();

  @override
  State<_Screens> createState() => _ScreensState();
}

class _ScreensState extends State<_Screens> {
  // The busy flavor stands for an app whose first screen never stops animating.
  _Screen screen = _flavor == 'busy' ? _Screen.busy : _Screen.home;

  void open(_Screen next) => setState(() => screen = next);

  @override
  Widget build(BuildContext context) {
    // The bars flavor stands for an app that asks for the system bars whenever
    // it builds a screen.
    if (_flavor == 'bars') {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
    return ColoredBox(
      color: _white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Bar(
            top: true,
            child: Text('Example: $_flavor', style: _onBlue),
          ),
          Expanded(
            child: Center(
              child: switch (screen) {
                _Screen.home => const Text('Home'),
                _Screen.list => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [for (var i = 1; i <= 5; i++) Text('Item $i')],
                ),
                _Screen.busy => const _Spinner(key: Key('busy')),
              },
            ),
          ),
          _Bar(
            top: false,
            child: screen == _Screen.home
                ? _Button('open-list', 'Show list', () => open(_Screen.list))
                : _Button(
                    'open-busy',
                    'Show activity',
                    () => open(_Screen.busy),
                  ),
          ),
        ],
      ),
    );
  }
}

const _onBlue = TextStyle(color: _white);

class _Bar extends StatelessWidget {
  const _Bar({required this.top, required this.child});

  final bool top;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _blue,
    child: SafeArea(
      top: top,
      bottom: !top,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(heightFactor: 1, child: child),
      ),
    ),
  );
}

class _Button extends StatelessWidget {
  _Button(String id, this.label, this.onTap) : super(key: Key(id));

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Text(label, style: _onBlue),
  );
}

/// Never stops animating, like a loading indicator.
class _Spinner extends StatefulWidget {
  const _Spinner({super.key});

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: controller,
    child: const SizedBox.square(
      dimension: 80,
      child: ColoredBox(color: _blue),
    ),
  );
}
