import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// How scores travel to `POST /games/{gameId}/scores` and how the ranked rows
/// of `GET /games/{gameId}/leaderboard` come back (BR-003-10). Internal to
/// the network adapter.
abstract final class LeaderboardWire {
  /// The submission body. The time travels in whole milliseconds; the level
  /// only when the game was played on one.
  static Map<String, Object> scoreBody(ScoreEntry s) => {
    'score': s.score.value,
    'moves': s.moves,
    'elapsedMs': s.elapsed.inMilliseconds,
    if (s.levelId case Some(value: final level)) 'levelId': level.value,
  };

  /// Whether [body] is the stored score of the [sent] game. Anything else,
  /// such as a page in front of the API, must not mark the score as sent
  /// (D8).
  static bool isRecorded(Object? body, GameId sent) => switch (body) {
    {'gameId': final String gameId} => gameId == sent.value,
    _ => false,
  };

  /// The ranked players in [body], in the server's order, or [None] when the
  /// body is not a list or any row lacks a display name or a non-negative
  /// whole score. Rank, moves and times are not part of [LeaderboardEntry].
  static Optional<Leaderboard> fromResponse(Object? body) {
    if (body is! List<Object?>) {
      return const None();
    }
    final entries = <LeaderboardEntry>[];
    for (final row in body) {
      if (row
          case {
            'displayName': final String displayName,
            'score': final int score,
          }
          when score >= 0) {
        entries.add(
          LeaderboardEntry(displayName: displayName, score: Score(score)),
        );
      } else {
        return const None();
      }
    }
    return Some(Leaderboard(entries: entries));
  }
}
