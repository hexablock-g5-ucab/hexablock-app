import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Pure-Dart scripted fake for [ILevelAssetLoader].
final class FakeLevelAssetLoader implements ILevelAssetLoader {
  FakeLevelAssetLoader({this.payloads = const [], this.errorToThrow});

  final List<String> payloads;
  final Object? errorToThrow;
  int callCount = 0;
  GameId? lastGameId;

  @override
  Future<List<String>> loadLevelJsonStrings(GameId game) async {
    callCount++;
    lastGameId = game;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return payloads;
  }
}

/// Minimal [GameModule] fake exposing optional [ILevelParser] for catalog tests.
final class FakeCatalogModule implements GameModule {
  const FakeCatalogModule({
    required this.id,
    required this.levelParser,
    this.progressKind = ProgressKind.levels,
  });

  @override
  final GameId id;

  @override
  String get name => id.value;

  @override
  final ProgressKind progressKind;

  @override
  int get defaultBoardRadius => 2;

  @override
  final Optional<ILevelParser> levelParser;

  @override
  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  ) => throw UnimplementedError();

  @override
  IProgressModel createProgressModel() => throw UnimplementedError();
}

/// Scripted fake for [ILevelSource] used to verify [FallbackLevelSource].
final class FakeLevelSource implements ILevelSource {
  FakeLevelSource(this._result);

  final Result<List<GameSetup>, AppFailure> _result;
  int callCount = 0;

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async {
    callCount++;
    return _result;
  }
}
