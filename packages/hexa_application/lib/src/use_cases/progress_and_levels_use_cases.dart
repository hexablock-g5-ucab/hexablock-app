import 'package:hexa_engine/hexa_engine.dart';

import '../ports/level_source.dart';
import '../ports/progress.dart';
import '../ports/progress_repository.dart';
import '../ports/score_queue.dart';
import '../session/game_catalog.dart';
import 'result.dart';
import 'serialize_game_operation.dart';
import 'unit.dart';
import 'use_case.dart';

/// Records a finished [GameResult] in the variant's [IProgressModel], persists
/// updated [Progress] through [IProgressRepository], and queues a [ScoreEntry]
/// in [IScoreQueue] (UC-004, FR-012, FR-017).
final class SaveProgressUseCase implements UseCase<GameResult, Unit> {
  const SaveProgressUseCase({
    required this._repo,
    required this._catalog,
    required this._scores,
  });

  final IProgressRepository _repo;
  final GameCatalog _catalog;
  final IScoreQueue _scores;

  @override
  Future<Result<Unit, AppFailure>> execute(GameResult r) async {
    if (r.outcome == GameOutcome.ongoing) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }

    final GameModule module;
    switch (_catalog.byId(r.gameId)) {
      case None():
        return const Failure(AppFailure(FailureKind.invalidInput));
      case Some(value: final found):
        module = found;
    }

    return serializeGameOperation(_repo, r.gameId, () => _save(r, module));
  }

  Future<Result<Unit, AppFailure>> _save(
    GameResult r,
    GameModule module,
  ) async {
    final IProgressModel model;
    switch (await _loadStoredModel(_repo, module)) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final restored):
        model = restored;
    }

    final delta = model.record(r);
    if (delta.changed) {
      final saved = await _repo.save(
        Progress(gameId: r.gameId, data: model.toJson()),
      );
      if (saved case Failure(:final error)) {
        return Failure(error);
      }
    }

    return _scores.enqueue(
      ScoreEntry(
        gameId: r.gameId,
        levelId: r.levelId,
        score: r.score,
        moves: r.moves,
        elapsed: r.elapsed,
      ),
    );
  }
}

/// Reads a variant's stored [Progress] into the variant's own [IProgressModel]
/// (UC-004 Flow C, FR-002, FR-012).
final class LoadProgressUseCase implements UseCase<GameId, IProgressModel> {
  const LoadProgressUseCase({required this._repo, required this._catalog});

  final IProgressRepository _repo;
  final GameCatalog _catalog;

  @override
  Future<Result<IProgressModel, AppFailure>> execute(GameId game) async =>
      switch (_catalog.byId(game)) {
        None() => const Failure(AppFailure(FailureKind.invalidInput)),
        Some(value: final module) => _loadStoredModel(_repo, module),
      };
}

/// Restores the stored [Progress] of [module]'s game into a fresh model from
/// `createProgressModel()` (UC-004 Flow A steps 2-3, Flow C). Empty data, the
/// fresh-install state, keeps the fresh model; data the model cannot read is
/// `invalidInput`; a storage failure passes through.
Future<Result<IProgressModel, AppFailure>> _loadStoredModel(
  IProgressRepository repo,
  GameModule module,
) async {
  final Progress stored;
  switch (await repo.load(module.id)) {
    case Failure(:final error):
      return Failure(error);
    case Success(value: final loaded):
      stored = loaded;
  }

  final model = module.createProgressModel();
  if (stored.data.isNotEmpty) {
    try {
      model.restore(stored.data);
    } on FormatException {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
  }
  return Success(model);
}

/// Loads playable [GameSetup] definitions for a level-based variant from
/// [ILevelSource] (UC-004, FR-002, FR-007, FR-018).
final class LoadLevelsUseCase implements UseCase<GameId, List<GameSetup>> {
  const LoadLevelsUseCase({required this._levels});

  final ILevelSource _levels;

  @override
  Future<Result<List<GameSetup>, AppFailure>> execute(GameId game) async {
    if (game.value.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    return switch (await _levels.levels(game)) {
      Failure(:final error) => Failure(error),
      Success(value: final setups) => Success(
        List<GameSetup>.unmodifiable(setups),
      ),
    };
  }
}
