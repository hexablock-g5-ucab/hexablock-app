import 'dart:async';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../features/levels/sort_levels_screen.dart';
import '../features/levels/sort_levels_view_model.dart';
import '../features/merge/hexa_merge_module.dart';
import '../features/settings/settings_controller.dart';
import '../features/settings/settings_screen.dart';
import '../features/sort/hexa_sort_module.dart';
import '../platform/flutter_level_asset_loader.dart';
import '../platform/flutter_sound_player.dart';
import '../presentation/leaderboard/leaderboard_ui_models.dart';
import '../presentation/screens/sign_in_screen.dart';
import 'app_providers.dart';
import 'auth_composition.dart';
import 'leaderboard_composition.dart';
import 'network_composition.dart';

/// Wires the playable suite with one session, progress store and settings state.
final class SuiteComposition {
  factory SuiteComposition({
    required NetworkComposition network,
    required IProgressRepository progress,
    required IScoreQueue scores,
    AudioManager? audio,
    ILevelAssetLoader levelAssets = const FlutterLevelAssetLoader(),
  }) {
    const sort = HexaSortModule(
      clockFactory: StopwatchClock.new,
      levelParser: SortLevelParser(),
    );
    const merge = HexaMergeModule();
    late final AppProviders providers;
    late final auth = AuthComposition(
      auth: network.auth,
      session: network.sessionStore,
      progress: progress,
      progressGateway: network.progress,
      scores: scores,
      leaderboard: network.leaderboard,
      games: providers.catalog.all().map((module) => module.id).toList(),
    );
    final sharedAudio =
        audio ??
        AudioManager(
          player: FlutterSoundPlayer(),
          defaultSound: AudioManager.defaultEventSound,
        );
    final settings = SettingsController(
      initialMuted: sharedAudio.isMuted,
      onMutedChanged: (muted) => providers.setMuted(muted),
    );

    providers = AppProviders(
      network: network,
      progressRepository: progress,
      scoreQueue: scores,
      onScoreQueued: (game) => unawaited(providers.syncPendingScores(game)),
      audio: sharedAudio,
      variants: const [
        VariantRegistration<PlaceStack>(module: sort, uiModule: sort),
        VariantRegistration<Slide>(module: merge, uiModule: merge),
      ],
      buildLevelSource: (catalog) => FallbackLevelSource(
        primary: network.remoteLevelSource(catalog),
        fallback: AssetLevelSource(catalog: catalog, loader: levelAssets),
      ),
      levelSelectScreenBuilder: (_, providers, gameId) => SortLevelsScreen(
        createViewModel: () => SortLevelsViewModel(
          loadLevels: providers.loadLevelsUseCase,
          loadProgress: providers.loadProgressUseCase,
          gameId: gameId,
        ),
        buildGameScreen: (setup, onNextLevel) => providers.buildGameScreen(
          gameId,
          setup: setup,
          onNextLevel: onNextLevel,
        )!,
      ),
      settingsScreenBuilder: (_) => SettingsScreen(controller: settings),
      authScreenBuilder: (context) => AccountScreen(
        settingsBuilder: (_) => SettingsScreen(controller: settings),
        createViewModel: auth.createAccountViewModel,
        createSignInViewModel: auth.createSignInViewModel,
        createRegisterViewModel: auth.createRegisterViewModel,
        onSignedIn: () {
          unawaited(providers.syncPendingScores());
          Navigator.of(context).pop();
        },
        onSignedOut: () => Navigator.of(context).pop(),
      ),
      leaderboardScreenBuilder: (_) => _SuiteLeaderboard(providers: providers),
    );
    sharedAudio.startMusic();
    return SuiteComposition._(providers, settings);
  }

  const SuiteComposition._(this.providers, this.settings);

  final AppProviders providers;
  final SettingsController settings;
}

/// Resolves Sort's board IDs from the same validated catalog as the picker.
class _SuiteLeaderboard extends StatefulWidget {
  const _SuiteLeaderboard({required this.providers});

  final AppProviders providers;

  @override
  State<_SuiteLeaderboard> createState() => _SuiteLeaderboardState();
}

class _SuiteLeaderboardState extends State<_SuiteLeaderboard> {
  late final Future<List<LevelId>> _sortLevels = _loadSortLevels();

  Future<List<LevelId>> _loadSortLevels() async {
    final result = await widget.providers.loadLevelsUseCase.execute(
      HexaSortFactory.gameId,
    );
    return switch (result) {
      Success(:final value) => [
        for (final setup in value)
          if (setup.levelId case Some(value: final levelId)) levelId,
      ],
      Failure() => const <LevelId>[],
    };
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<LevelId>>(
    future: _sortLevels,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      final levels = snapshot.data ?? const <LevelId>[];
      return LeaderboardComposition(
        gateway: widget.providers.network.leaderboard,
        games: [
          LeaderboardGame.endless(
            id: HexaLinesFactory.gameId,
            title: (text) => text.lines_title,
          ),
          if (levels.isNotEmpty)
            LeaderboardGame.levels(
              id: HexaSortFactory.gameId,
              title: (text) => text.sort_title,
              levels: levels,
            ),
          LeaderboardGame.endless(
            id: HexaMergeFactory.gameId,
            title: (text) => text.merge_title,
          ),
        ],
      ).buildScreen(context);
    },
  );
}
