import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';

/// Stores device-local records for endless modes, keyed by game ID.
abstract interface class IHighScoreStore {
  /// Loads the record, returning zero when there is no entry.
  Future<Result<Score, AppFailure>> read(GameId gameId);

  /// Atomically keeps the higher score and returns the persisted record.
  Future<Result<Score, AppFailure>> keepBest(GameId gameId, Score candidate);
}
