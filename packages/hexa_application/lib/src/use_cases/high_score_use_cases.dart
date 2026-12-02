import 'package:hexa_engine/hexa_engine.dart';

import '../ports/high_score_store.dart';
import 'result.dart';
import 'use_case.dart';

final class LoadHighScoreUseCase implements UseCase<GameId, Score> {
  const LoadHighScoreUseCase(this._store);

  final IHighScoreStore _store;

  @override
  Future<Result<Score, AppFailure>> execute(GameId input) => _store.read(input);
}

final class SaveHighScoreUseCase implements UseCase<GameResult, Score> {
  const SaveHighScoreUseCase(this._store);

  final IHighScoreStore _store;

  @override
  Future<Result<Score, AppFailure>> execute(GameResult input) async {
    if (input.outcome == GameOutcome.ongoing || input.score.value < 0) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    return _store.keepBest(input.gameId, input.score);
  }
}
