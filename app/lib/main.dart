import 'dart:math' as math;

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'composition/app_providers.dart';
import 'composition/auth_composition.dart';
import 'composition/network_composition.dart';
import 'composition/persistence_composition.dart';
import 'l10n/l10n.dart';
import 'presentation/game/hexa_lines_module.dart';
import 'presentation/screens/game_screen.dart';
import 'presentation/screens/sign_in_screen.dart';

part 'presentation/screens/home.dart';
part 'presentation/screens/lines.dart';

const _paper = Color(0xfff7f4e9);
const _ink = Color(0xff1e2928);
const _mint = Color(0xffd9f599);
const _field = Color(0xff123e3d);
const _orange = Color(0xfff29369);

void main() {
  final persistence = PersistenceComposition();
  final network = NetworkComposition();
  late final AppProviders providers;
  late final auth = AuthComposition.from(
    network,
    persistence,
    games: providers.catalog.all().map((module) => module.id).toList(),
  );
  providers = AppProviders(
    network: network,
    progressRepository: persistence.progress,
    scoreQueue: persistence.scores,
    authScreenBuilder: (context) => SignInScreen(
      createViewModel: auth.createSignInViewModel,
      createRegisterViewModel: auth.createRegisterViewModel,
      onSignedIn: () => Navigator.of(context).pop(),
    ),
  );
  runApp(MyApp(providers: providers));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.providers});

  final AppProviders? providers;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppProviders _fallbackProviders = AppProviders();

  @override
  Widget build(BuildContext context) {
    final resolvedProviders = widget.providers ?? _fallbackProviders;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.common_appTitle,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _field),
        scaffoldBackgroundColor: _paper,
      ),
      home: _Home(providers: resolvedProviders),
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
