import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Deterministic [AssetBundle] fake returning configured string assets by key.
final class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle(this.entries);

  final Map<String, String> entries;

  @override
  Future<ByteData> load(String key) async {
    final value = entries[key];
    if (value == null) {
      throw FlutterError('Asset not found in FakeAssetBundle: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }
}

/// Controllable [IProgressRepository] fake for [SortLevelsViewModel] tests.
final class FakeProgressRepository implements IProgressRepository {
  FakeProgressRepository({Progress? stored, this.loadFailure})
    : _stored =
          stored ??
          Progress(
            gameId: HexaSortFactory.gameId,
            data: const <String, Object>{},
          );

  Progress _stored;
  AppFailure? loadFailure;

  void setCompleted(List<String> levelIds) {
    _stored = Progress(
      gameId: HexaSortFactory.gameId,
      data: <String, Object>{'completed': levelIds},
    );
  }

  void setCorrupted() {
    _stored = Progress(
      gameId: HexaSortFactory.gameId,
      data: const <String, Object>{'completed': 42},
    );
  }

  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async {
    final failure = loadFailure;
    if (failure != null) {
      return Failure(failure);
    }
    return Success(_stored);
  }

  @override
  Future<Result<Unit, AppFailure>> save(Progress p) async {
    _stored = p;
    return const Success(Unit.value);
  }
}

/// Controllable [UseCase] returning queued [LoadLevelsUseCase] outcomes.
final class FakeLoadLevelsUseCase implements UseCase<GameId, List<GameSetup>> {
  FakeLoadLevelsUseCase(List<Result<List<GameSetup>, AppFailure>> responses)
    : _responses = List<Result<List<GameSetup>, AppFailure>>.of(responses);

  final List<Result<List<GameSetup>, AppFailure>> _responses;
  int callCount = 0;

  @override
  Future<Result<List<GameSetup>, AppFailure>> execute(GameId input) async {
    callCount++;
    if (_responses.length > 1) {
      return _responses.removeAt(0);
    }
    return _responses.single;
  }
}

/// Deterministic Sort [GameSetup] fixtures for level loader and UI tests.
abstract final class SortLevelsMother {
  static List<GameSetup> sampleSetups({int count = 3}) {
    final builders = <GameSetup>[
      SortLevelBuilder()
          .withLevelId(const LevelId('sort-001'))
          .withBoardRadius(1)
          .withGoal(ScoreGoal(100))
          .withColors(const <TileColor>[TileColor.red, TileColor.blue])
          .withSeed(24)
          .build(),
      SortLevelBuilder()
          .withLevelId(const LevelId('sort-002'))
          .withBoardRadius(2)
          .withGoal(
            ColorsClearedGoal(const <TileColor, int>{TileColor.red: 10}),
          )
          .withColors(const <TileColor>[TileColor.red, TileColor.blue])
          .withSeed(11)
          .build(),
      SortLevelBuilder()
          .withLevelId(const LevelId('sort-003'))
          .withBoardRadius(2)
          .withGoal(ScoreGoal(300))
          .withColors(const <TileColor>[
            TileColor.red,
            TileColor.blue,
            TileColor.green,
          ])
          .withSeed(19)
          .build(),
    ];
    return List<GameSetup>.unmodifiable(builders.take(count));
  }

  static Progress completedProgress(List<String> levelIds) => Progress(
    gameId: HexaSortFactory.gameId,
    data: <String, Object>{'completed': levelIds},
  );
}
