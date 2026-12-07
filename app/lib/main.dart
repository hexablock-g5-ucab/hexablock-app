import 'dart:async';
import 'dart:math' as math;

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'composition/app_providers.dart';
import 'composition/network_composition.dart';
import 'composition/persistence_composition.dart';
import 'composition/suite_composition.dart';
import 'features/settings/settings_controller.dart';
import 'l10n/l10n.dart';
import 'presentation/game/hexa_lines_module.dart';
import 'presentation/screens/game_screen.dart';

part 'presentation/screens/home.dart';
part 'presentation/screens/lines.dart';

const _paper = Color(0xfff7f4e9);
const _ink = Color(0xff1e2928);
const _mint = Color(0xffd9f599);
const _field = Color(0xff123e3d);
const _orange = Color(0xfff29369);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final persistence = PersistenceComposition();
  final suite = SuiteComposition(
    network: NetworkComposition(),
    progress: persistence.progress,
    scores: persistence.scores,
  );
  runApp(
    MyApp(
      providers: suite.providers,
      settings: suite.settings,
      syncPendingScores: suite.providers.syncPendingScores,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.providers,
    this.settings,
    this.syncPendingScores,
  });

  final AppProviders? providers;
  final SettingsController? settings;
  final Future<void> Function()? syncPendingScores;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppProviders _fallbackProviders = AppProviders();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _retryPendingScores);
    _retryPendingScores();
  }

  void _retryPendingScores() {
    final sync = widget.syncPendingScores;
    if (sync != null) unawaited(sync());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedProviders = widget.providers ?? _fallbackProviders;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.settings]),
      builder: (context, child) => MaterialApp(
        locale: widget.settings?.locale,
        onGenerateTitle: (context) => context.l10n.common_appTitle,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: _field),
          scaffoldBackgroundColor: _paper,
        ),
        home: child,
      ),
      child: _Home(providers: resolvedProviders),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
          children: children,
        ),
      ),
    ),
  );
}

/// Decorative axial-grid print. The raised tiles trace a complete row.
class _BoardPrint extends StatelessWidget {
  const _BoardPrint();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 155, child: CustomPaint(painter: _TilePrint()));
}

class _TilePrint extends CustomPainter {
  const _TilePrint();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.height / 8.6, size.width / 12);
    final origin = Offset(size.width / 2, size.height / 2);
    final fill = Paint();
    for (var r = -2; r <= 2; r++) {
      for (var q = -2; q <= 2; q++) {
        if ((q + r).abs() > 2) continue;
        final center =
            origin +
            Offset(math.sqrt(3) * radius * (q + r / 2), 1.5 * radius * r);
        final tile = Path();
        for (var i = 0; i < 6; i++) {
          final angle = math.pi * (i / 3 - 1 / 6);
          final x = center.dx + (radius - 1.5) * math.cos(angle);
          final y = center.dy + (radius - 1.5) * math.sin(angle);
          if (i == 0) {
            tile.moveTo(x, y);
          } else {
            tile.lineTo(x, y);
          }
        }
        tile.close();
        canvas.drawPath(
          tile.shift(const Offset(0, 4)),
          fill..color = const Color(0xff092b2b),
        );
        fill.color = r == 0
            ? (q == 2 ? _orange : _mint)
            : const Color(0xff336360);
        canvas.drawPath(tile, fill);
      }
    }
  }

  @override
  bool shouldRepaint(_TilePrint oldDelegate) => false;
}
