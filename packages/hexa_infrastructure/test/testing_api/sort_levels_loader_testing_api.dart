import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/fake_level_asset_loader.dart';
import '../mothers/sort_level_json_mother.dart';

/// Testing API for [SortLevelParser].
class SortLevelParserTestApi {
  final SortLevelParser _parser = const SortLevelParser();
  Result<GameSetup, AppFailure>? _result;
  List<Result<GameSetup, AppFailure>>? _batchResults;

  SortLevelParserTestApi whenParsing(Map<String, Object> json) {
    _result = _parser.parse(json);
    return this;
  }

  SortLevelParserTestApi whenParsingAllBundledLevels() {
    final files = SortLevelJsonMother.loadAllBundledSortLevelFiles();
    _batchResults = [for (final json in files) _parser.parse(json)];
    return this;
  }

  SortLevelParserTestApi thenParsedSetupMatches({
    required LevelId levelId,
    required int seed,
    required int boardRadius,
    required bool expectsColorsGoal,
  }) {
    final setup = (_result as Success<GameSetup, AppFailure>).value;
    expect(setup.levelId, Some(levelId));
    expect(setup.seed, seed);
    expect(setup.boardRadius, boardRadius);
    final goal = setup.spec['goal'];
    expect(
      goal,
      expectsColorsGoal ? isA<ColorsClearedGoal>() : isA<ScoreGoal>(),
    );
    return this;
  }

  SortLevelParserTestApi thenFailedWith(FailureKind kind) {
    final failure = _result as Failure<GameSetup, AppFailure>;
    expect(failure.error.kind, kind);
    return this;
  }

  SortLevelParserTestApi thenAllTenBundledLevelsBuildInitialState() {
    const factory = HexaSortFactory();
    final batch = _batchResults!;
    expect(batch, hasLength(10));
    for (final item in batch) {
      final setup = (item as Success<GameSetup, AppFailure>).value;
      final state = factory.createInitialState(setup);
      expect(state.board.shape.cells, hasLength(19));
      expect(state.tray.whereType<ColorStack>(), hasLength(3));
    }
    return this;
  }
}

/// Testing API for [AssetLevelSource].
class AssetLevelSourceTestApi {
  final GameCatalog _catalog = GameCatalog();
  FakeLevelAssetLoader _loader = FakeLevelAssetLoader();
  Result<List<GameSetup>, AppFailure>? _result;

  AssetLevelSourceTestApi givenCatalogWithSort() {
    _catalog.register(
      const FakeCatalogModule(
        id: GameId('hexa-sort'),
        levelParser: Some(SortLevelParser()),
      ),
    );
    return this;
  }

  AssetLevelSourceTestApi givenCatalogWithoutParser() {
    _catalog.register(
      const FakeCatalogModule(
        id: GameId('hexa-lines'),
        levelParser: None(),
        progressKind: ProgressKind.highScore,
      ),
    );
    return this;
  }

  AssetLevelSourceTestApi givenLoaderReturning(List<String> payloads) {
    _loader = FakeLevelAssetLoader(payloads: payloads);
    return this;
  }

  AssetLevelSourceTestApi givenLoaderThrowing() {
    _loader = FakeLevelAssetLoader(errorToThrow: StateError('bundle missing'));
    return this;
  }

  Future<AssetLevelSourceTestApi> whenLoadingLevels(GameId game) async {
    final source = AssetLevelSource(catalog: _catalog, loader: _loader);
    _result = await source.levels(game);
    return this;
  }

  AssetLevelSourceTestApi thenLoadedLevelIdsInOrder(List<String> expectedIds) {
    final setups = (_result as Success<List<GameSetup>, AppFailure>).value;
    final actualIds = [
      for (final setup in setups) (setup.levelId as Some<LevelId>).value.value,
    ];
    expect(actualIds, expectedIds);
    return this;
  }

  AssetLevelSourceTestApi thenFailedWith(FailureKind kind) {
    final failure = _result as Failure<List<GameSetup>, AppFailure>;
    expect(failure.error.kind, kind);
    return this;
  }

  AssetLevelSourceTestApi thenLoaderWasNotCalled() {
    expect(_loader.callCount, 0);
    return this;
  }
}

/// Testing API for [FallbackLevelSource].
class FallbackLevelSourceTestApi {
  late FakeLevelSource _primary;
  late FakeLevelSource _fallback;
  Result<List<GameSetup>, AppFailure>? _result;

  FallbackLevelSourceTestApi givenPrimary(
    Result<List<GameSetup>, AppFailure> result,
  ) {
    _primary = FakeLevelSource(result);
    return this;
  }

  FallbackLevelSourceTestApi givenFallback(
    Result<List<GameSetup>, AppFailure> result,
  ) {
    _fallback = FakeLevelSource(result);
    return this;
  }

  Future<FallbackLevelSourceTestApi> whenLoadingLevels(GameId game) async {
    final source = FallbackLevelSource(primary: _primary, fallback: _fallback);
    _result = await source.levels(game);
    return this;
  }

  FallbackLevelSourceTestApi thenReturnedLevelIds(List<String> expectedIds) {
    final setups = (_result as Success<List<GameSetup>, AppFailure>).value;
    final actualIds = [
      for (final setup in setups) (setup.levelId as Some<LevelId>).value.value,
    ];
    expect(actualIds, expectedIds);
    return this;
  }

  FallbackLevelSourceTestApi thenFailedWith(FailureKind kind) {
    final failure = _result as Failure<List<GameSetup>, AppFailure>;
    expect(failure.error.kind, kind);
    return this;
  }

  FallbackLevelSourceTestApi thenFallbackWasNotCalled() {
    expect(_fallback.callCount, 0);
    return this;
  }

  FallbackLevelSourceTestApi thenFallbackWasCalledOnce() {
    expect(_fallback.callCount, 1);
    return this;
  }
}
