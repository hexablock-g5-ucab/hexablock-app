import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

import '../presentation/game/game_service_facade.dart';
import '../presentation/game/game_view_model.dart';
import '../presentation/game/hexa_lines_module.dart';

/// Composition root registering variants, wrapping every [UseCase] in the
/// [LoggingUseCase] aspect, and assembling typed [GameViewModel] instances.
final class AppProviders {
  factory AppProviders({
    ISeedProvider? seeds,
    ILogger? logger,
    IProgressRepository? progressRepository,
    IScoreQueue? scoreQueue,
    IClock Function()? clockFactory,
    List<GameModule>? extraModules,
  }) {
    final resolvedLogger = logger ?? const DebugLogger();
    final resolvedSeeds = seeds ?? SecureSeedProvider();
    final resolvedProgress = progressRepository ?? InMemoryProgressRepository();
    final resolvedQueue = scoreQueue ?? InMemoryScoreQueue();
    final resolvedClockFactory = clockFactory ?? StopwatchClock.new;
    final linesModule = const HexaLinesModule();

    final catalog = GameCatalog()..register(linesModule);
    final uiModules = <GameId, IGameUiModule<dynamic>>{
      linesModule.id: linesModule,
    };
    if (extraModules != null) {
      for (final module in extraModules) {
        catalog.register(module);
        if (module is IGameUiModule<dynamic>) {
          uiModules[module.id] = module as IGameUiModule<dynamic>;
        }
      }
    }

    return AppProviders._(
      catalog: catalog,
      uiModules: Map<GameId, IGameUiModule<dynamic>>.unmodifiable(uiModules),
      seeds: resolvedSeeds,
      logger: resolvedLogger,
      progressRepository: resolvedProgress,
      scoreQueue: resolvedQueue,
      clockFactory: resolvedClockFactory,
    );
  }

  const AppProviders._({
    required this.catalog,
    required this.uiModules,
    required this._seeds,
    required this._logger,
    required this.progressRepository,
    required this.scoreQueue,
    required this._clockFactory,
  });

  final GameCatalog catalog;
  final Map<GameId, IGameUiModule<dynamic>> uiModules;
  final IProgressRepository progressRepository;
  final IScoreQueue scoreQueue;
  final ISeedProvider _seeds;
  final ILogger _logger;
  final IClock Function() _clockFactory;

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

  GameServiceFacade<TMove> createFacade<TMove>({
    Map<Type, String> sounds = const <Type, String>{},
  }) => GameServiceFacade<TMove>(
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
    undoUseCase: decorate('UndoMoveUseCase', const UndoMoveUseCase(), _logger),
    redoUseCase: decorate('RedoMoveUseCase', const RedoMoveUseCase(), _logger),
    finishUseCase: decorate(
      'SaveProgressUseCase',
      SaveProgressUseCase(
        repo: progressRepository,
        catalog: catalog,
        scores: scoreQueue,
      ),
      _logger,
    ),
    audio: AudioManager(sounds: sounds),
  );

  GameViewModel<TMove> createViewModel<TMove>(IGameUiModule<TMove> uiModule) =>
      GameViewModel<TMove>(
        facade: createFacade<TMove>(sounds: uiModule.sounds),
        input: uiModule.createMoveInput(),
        gameId: uiModule.id,
        clock: _clockFactory(),
      );
}
