import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../presentation/game/game_service_facade.dart';
import '../presentation/game/game_view_model.dart';
import '../presentation/game/hexa_lines_module.dart';
import '../presentation/screens/game_screen.dart';
import 'network_composition.dart';

/// Builder contract used by `HomeScreen` to open level selection for a
/// level-based variant (`ProgressKind.levels`, FR-002).
typedef LevelSelectScreenBuilder = Widget Function(
  BuildContext context,
  AppProviders providers,
  GameId gameId,
);

/// Typed registration pairing a [GameModule] and its [IGameUiModule] with a
/// reified `TMove` parameter so `AppProviders` can instantiate [GameScreen]
/// without dynamic type erasure.
final class VariantRegistration<TMove> {
  const VariantRegistration({required this.module, required this.uiModule});

  final GameModule module;
  final IGameUiModule<TMove> uiModule;

  Widget buildScreen(
    AppProviders providers, {
    GameSetup? setup,
    VoidCallback? onNextLevel,
  }) => GameScreen<TMove>(
    uiModule: uiModule,
    createViewModel: () => providers.createViewModel<TMove>(uiModule),
    setup: setup,
    onNextLevel: onNextLevel,
  );
}

/// Composition root registering variants, wrapping every [UseCase] in the
/// [LoggingUseCase] aspect, sharing [AudioManager] mute state, and assembling
/// typed [GameViewModel] instances and route slots across the suite.
final class AppProviders {
  factory AppProviders({
    ISeedProvider? seeds,
    ILogger? logger,
    IProgressRepository? progressRepository,
    IScoreQueue? scoreQueue,
    ILevelSource? levelSource,
    ILevelSource Function(GameCatalog)? buildLevelSource,
    ILeaderboardGateway? leaderboardGateway,
    NetworkComposition? network,
    AudioManager? audio,
    IClock Function()? clockFactory,
    void Function(GameId)? onScoreQueued,
    List<GameModule>? extraModules,
    List<VariantRegistration<dynamic>>? variants,
    WidgetBuilder? settingsScreenBuilder,
    WidgetBuilder? authScreenBuilder,
    WidgetBuilder? leaderboardScreenBuilder,
    LevelSelectScreenBuilder? levelSelectScreenBuilder,
  }) {
    final resolvedLogger = logger ?? const DebugLogger();
    final resolvedSeeds = seeds ?? SecureSeedProvider();
    final resolvedProgress = progressRepository ?? InMemoryProgressRepository();
    final resolvedQueue = scoreQueue ?? InMemoryScoreQueue();
    final resolvedNetwork = network ?? NetworkComposition();
    final resolvedLeaderboard =
        leaderboardGateway ?? resolvedNetwork.leaderboard;
    final resolvedAudio = audio ?? AudioManager();
    final resolvedClockFactory = clockFactory ?? StopwatchClock.new;
    final linesModule = const HexaLinesModule();

    final catalog = GameCatalog()..register(linesModule);
    final uiModules = <GameId, IGameUiModule<dynamic>>{
      linesModule.id: linesModule,
    };
    final registrations = <GameId, VariantRegistration<dynamic>>{
      linesModule.id: VariantRegistration<PlacePiece>(
        module: linesModule,
        uiModule: linesModule,
      ),
    };
    resolvedAudio.registerSounds(linesModule.sounds);

    if (extraModules != null) {
      for (final module in extraModules) {
        catalog.register(module);
        if (module is IGameUiModule<dynamic>) {
          final uiModule = module as IGameUiModule<dynamic>;
          uiModules[module.id] = uiModule;
          resolvedAudio.registerSounds(uiModule.sounds);
        }
      }
    }
    if (variants != null) {
      for (final registration in variants) {
        catalog.register(registration.module);
        uiModules[registration.module.id] = registration.uiModule;
        registrations[registration.module.id] = registration;
        resolvedAudio.registerSounds(registration.uiModule.sounds);
      }
    }

    return AppProviders._(
      catalog: catalog,
      uiModules: Map<GameId, IGameUiModule<dynamic>>.unmodifiable(uiModules),
      registrations: Map<GameId, VariantRegistration<dynamic>>.unmodifiable(
        registrations,
      ),
      seeds: resolvedSeeds,
      logger: resolvedLogger,
      progressRepository: resolvedProgress,
      scoreQueue: resolvedQueue,
      network: resolvedNetwork,
      audio: resolvedAudio,
      clockFactory: resolvedClockFactory,
      onScoreQueued: onScoreQueued,
      loadLevelsUseCase: decorate(
        'LoadLevelsUseCase',
        LoadLevelsUseCase(
          levels:
              levelSource ??
              buildLevelSource?.call(catalog) ??
              const UnavailableLevelSource(),
        ),
        resolvedLogger,
      ),
      syncLeaderboardUseCase: decorate(
        'SyncLeaderboardUseCase',
        SyncLeaderboardUseCase(
          queue: resolvedQueue,
          gateway: resolvedLeaderboard,
        ),
        resolvedLogger,
      ),
      getLeaderboardUseCase: decorate(
        'GetLeaderboardUseCase',
        GetLeaderboardUseCase(gateway: resolvedLeaderboard),
        resolvedLogger,
      ),
      settingsScreenBuilder: settingsScreenBuilder,
      authScreenBuilder: authScreenBuilder,
      leaderboardScreenBuilder: leaderboardScreenBuilder,
      levelSelectScreenBuilder: levelSelectScreenBuilder,
    );
  }

  const AppProviders._({
    required this.catalog,
    required this.uiModules,
    required this._registrations,
    required this._seeds,
    required this._logger,
    required this.progressRepository,
    required this.scoreQueue,
    required this.network,
    required this.audio,
    required this._clockFactory,
    this._onScoreQueued,
    required this.loadLevelsUseCase,
    required this.syncLeaderboardUseCase,
    required this.getLeaderboardUseCase,
    this.settingsScreenBuilder,
    this.authScreenBuilder,
    this.leaderboardScreenBuilder,
    this.levelSelectScreenBuilder,
  });

  final GameCatalog catalog;
  final Map<GameId, IGameUiModule<dynamic>> uiModules;
  final Map<GameId, VariantRegistration<dynamic>> _registrations;
  final IProgressRepository progressRepository;
  final IScoreQueue scoreQueue;
  final NetworkComposition network;
  final AudioManager audio;
  final UseCase<GameId, List<GameSetup>> loadLevelsUseCase;
  final UseCase<GameId, Unit> syncLeaderboardUseCase;
  final UseCase<LeaderboardQuery, Leaderboard> getLeaderboardUseCase;
  final WidgetBuilder? settingsScreenBuilder;
  final WidgetBuilder? authScreenBuilder;
  final WidgetBuilder? leaderboardScreenBuilder;
  final LevelSelectScreenBuilder? levelSelectScreenBuilder;
  final ISeedProvider _seeds;
  final ILogger _logger;
  final IClock Function() _clockFactory;
  final void Function(GameId)? _onScoreQueued;

  /// Flushes one variant's outbox, or all variants after sign-in or app resume.
  Future<void> syncPendingScores([GameId? game]) async {
    if (await network.sessionStore.read() case Success(value: Some())) {
      final games = game == null
          ? catalog.all().map((module) => module.id)
          : [game];
      await Future.wait(games.map(syncLeaderboardUseCase.execute));
    }
  }

  bool get isMuted => audio.isMuted;

  void setMuted(bool muted) => audio.setMuted(muted);

  /// Wraps [inner] with [LoggingUseCase] so every application operation is
  /// intercepted uniformly (AOP, §3.5).
  static UseCase<I, O> decorate<I, O>(
    String name,
    UseCase<I, O> inner,
    ILogger logger,
  ) => LoggingUseCase<I, O>(name, inner, logger);

  /// Loads the persisted best score for an endless variant, defaulting to zero
  /// when no record exists yet or storage is unavailable.
  Future<Score> loadBestScore(GameId gameId) async {
    final GameModule module;
    switch (catalog.byId(gameId)) {
      case None():
        return const Score();
      case Some(value: final found):
        module = found;
    }

    switch (await progressRepository.load(gameId)) {
      case Failure():
        return const Score();
      case Success(value: final stored):
        if (stored.data.isEmpty) return const Score();
        final model = module.createProgressModel();
        try {
          model.restore(stored.data);
        } on FormatException {
          return const Score();
        }
        final best = model.toJson()['bestScore'];
        return best is int && best >= 0 ? Score(best) : const Score();
    }
  }

  /// Loads the count of completed levels for a level-based variant (`FR-002`,
  /// `FR-012`), defaulting to zero when none are stored yet.
  Future<int> loadCompletedLevelCount(GameId gameId) async {
    final GameModule module;
    switch (catalog.byId(gameId)) {
      case None():
        return 0;
      case Some(value: final found):
        module = found;
    }

    switch (await progressRepository.load(gameId)) {
      case Failure():
        return 0;
      case Success(value: final stored):
        if (stored.data.isEmpty) return 0;
        final model = module.createProgressModel();
        try {
          model.restore(stored.data);
        } on FormatException {
          return 0;
        }
        final completed = model.toJson()['completed'];
        return completed is List ? completed.length : 0;
    }
  }

  GameServiceFacade<TMove> createFacade<TMove>({
    Map<Type, String> sounds = const <Type, String>{},
  }) {
    audio.registerSounds(sounds);
    return GameServiceFacade<TMove>(
      startUseCase: decorate(
        'StartGameUseCase',
        StartGameUseCase(catalog: catalog, seeds: _seeds),
        _logger,
      ),
      moveUseCase: decorate(
        'ApplyMoveUseCase',
        ApplyMoveUseCase<TMove>(),
        _logger,
      ),
      undoUseCase: decorate(
        'UndoMoveUseCase',
        const UndoMoveUseCase(),
        _logger,
      ),
      redoUseCase: decorate(
        'RedoMoveUseCase',
        const RedoMoveUseCase(),
        _logger,
      ),
      finishUseCase: decorate(
        'SaveProgressUseCase',
        SaveProgressUseCase(
          repo: progressRepository,
          catalog: catalog,
          scores: scoreQueue,
        ),
        _logger,
      ),
      audio: audio,
      onScoreQueued: _onScoreQueued,
    );
  }

  GameViewModel<TMove> createViewModel<TMove>(IGameUiModule<TMove> uiModule) =>
      GameViewModel<TMove>(
        facade: createFacade<TMove>(sounds: uiModule.sounds),
        input: uiModule.createMoveInput(),
        gameId: uiModule.id,
        clock: _clockFactory(),
      );

  bool canBuildGameScreen(GameId gameId) =>
      _registrations.containsKey(gameId) ||
      uiModules[gameId] is TypedGameUiScreenMixin<dynamic>;

  /// Builds a shared [GameScreen] preserving the concrete `TMove` type of the
  /// registered [IGameUiModule] for [gameId], or `null` when unregistered.
  Widget? buildGameScreen(
    GameId gameId, {
    GameSetup? setup,
    VoidCallback? onNextLevel,
  }) {
    final registered = _registrations[gameId];
    if (registered != null) {
      return registered.buildScreen(
        this,
        setup: setup,
        onNextLevel: onNextLevel,
      );
    }
    final uiModule = uiModules[gameId];
    if (uiModule is TypedGameUiScreenMixin<dynamic>) {
      return uiModule.buildScreenWith(
        createViewModel: createViewModel,
        setup: setup,
        onNextLevel: onNextLevel,
      );
    }
    return null;
  }
}
