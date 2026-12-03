import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';
import '../use_cases/unit.dart';
import 'score_queue.dart';

/// Query parameters for [ILeaderboardGateway.top] and `GetLeaderboardUseCase`.
final class LeaderboardQuery {
  const LeaderboardQuery({required this.gameId, this.levelId = const None()});

  final GameId gameId;
  final Optional<LevelId> levelId;
}

/// One ranked player entry in a [Leaderboard].
final class LeaderboardEntry {
  const LeaderboardEntry({required this.displayName, required this.score});

  final String displayName;
  final Score score;
}

/// Ranked leaderboard snapshot returned by [ILeaderboardGateway.top].
final class Leaderboard {
  Leaderboard({required List<LeaderboardEntry> entries})
    : entries = List<LeaderboardEntry>.unmodifiable(entries);

  final List<LeaderboardEntry> entries;
}

/// Port to the remote leaderboard endpoints of the HexaBlock API (FR-017).
abstract interface class ILeaderboardGateway {
  Future<Result<Unit, AppFailure>> submit(ScoreEntry s);

  Future<Result<Leaderboard, AppFailure>> top(LeaderboardQuery q);
}
