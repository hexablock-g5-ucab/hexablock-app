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
    List<GameModule>? extraModules,
  }) {
    final resolvedLogger = logger ?? const DebugLogger();
    final resolvedSeeds = seeds ?? SecureSeedProvider();
    final linesModule = const HexaLinesModule();

    final catalog = GameCatalog()..register(linesModule);
    extraModules?.forEach(catalog.register);

    final uiModules = <GameId, IGameUiModule<dynamic>>{
      linesModule.id: linesModule,
    };

    return AppProviders._(
      catalog: catalog,
      uiModules: Map<GameId, IGameUiModule<dynamic>>.unmodifiable(uiModules),
      seeds: resolvedSeeds,
      logger: resolvedLogger,
    );
  }

  const AppProviders._({
    required this.catalog,
    required this.uiModules,
    required this._seeds,
    required this._logger,
  });

  final GameCatalog catalog;
  final Map<GameId, IGameUiModule<dynamic>> uiModules;
  final ISeedProvider _seeds;
  final ILogger _logger;

  /// Wraps [inner] with [LoggingUseCase] so every application operation is
  /// intercepted uniformly (AOP, §3.5).
  static UseCase<I, O> decorate<I, O>(
    String name,
    UseCase<I, O> inner,
    ILogger logger,
  ) => LoggingUseCase<I, O>(name, inner, logger);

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
    audio: AudioManager(sounds: sounds),
  );

  GameViewModel<TMove> createViewModel<TMove>(IGameUiModule<TMove> uiModule) =>
      GameViewModel<TMove>(
        facade: createFacade<TMove>(sounds: uiModule.sounds),
        input: uiModule.createMoveInput(),
        gameId: uiModule.id,
      );
}
