import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Leaderboard queries, the bodies a submitted score must travel as, the
/// ranked rows the API answers with and the entries the gateway must hand
/// back (FR-017). Each is a separate literal.
class LeaderboardMother {
  static LeaderboardQuery linesQuery() =>
      const LeaderboardQuery(gameId: GameId('hexa-lines'));

  static LeaderboardQuery sortLevelQuery() => const LeaderboardQuery(
    gameId: GameId('hexa-sort'),
    levelId: Some(LevelId('sort-003')),
  );

  /// The body for `ScoreEntryMother.linesFinished()`: 3 min 7 s and 250 µs
  /// travel as whole milliseconds.
  static Map<String, Object> linesScoreBody() => {
    'score': 1234,
    'moves': 57,
    'elapsedMs': 187000,
  };

  /// The body for `ScoreEntryMother.sortLevelFinished()`.
  static Map<String, Object> sortLevelScoreBody() => {
    'score': 450,
    'moves': 22,
    'elapsedMs': 95000,
    'levelId': 'sort-003',
  };

  /// The largest limit the API accepts (BR-102-9).
  static int largestLimit() => 100;

  /// The smallest limit the API accepts (BR-102-9).
  static int smallestLimit() => 1;

  /// What the gateway must hand back for
  /// `HttpReplyMother.leaderboardWithAZeroScore()`.
  static List<(String, int)> zeroScoreEntry() => const [('Ana', 0)];

  /// Limits the API refuses, each with the condition that names its test.
  static List<(String, int)> refusedLimits() => const [
    ('is_zero', 0),
    ('is_above_one_hundred', 101),
  ];

  /// What the gateway must hand back for `HttpReplyMother.rankedLinesPlayers()`,
  /// best first.
  static List<(String, int)> rankedLinesEntries() => const [
    ('Ana', 4500),
    ('Daniel', 3000),
  ];
}
