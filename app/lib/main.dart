import 'dart:async';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'composition/app_providers.dart';
import 'composition/network_composition.dart';
import 'composition/persistence_composition.dart';
import 'composition/suite_composition.dart';
import 'features/settings/settings_controller.dart';
import 'l10n/l10n.dart';

part 'presentation/screens/home.dart';

const _paper = Color(0xfff7f4e9);
const _ink = Color(0xff1e2928);
const _mint = Color(0xffd9f599);
const _field = Color(0xff123e3d);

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
