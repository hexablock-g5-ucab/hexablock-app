import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';

/// The games the leaderboard screen offers and what the server answers
/// (UC-005 flow 5, FR-017). The level ids stand for whatever the builder of
/// the composition passes in; they are never read from the app's assets.
final class LeaderboardMother {
  const LeaderboardMother._();

  // Games and levels

  static GameId lines() => const GameId('hexa-lines');

  static GameId sort() => const GameId('hexa-sort');

  static List<LevelId> sortLevels() => const [
    LevelId('sort-001'),
    LevelId('sort-002'),
    LevelId('sort-003'),
  ];

  static LevelId firstSortLevel() => const LevelId('sort-001');

  static LevelId secondSortLevel() => const LevelId('sort-002');

  static LevelId thirdSortLevel() => const LevelId('sort-003');

  /// A game played without levels: its board is game-wide.
  static LeaderboardGame linesGame() =>
      LeaderboardGame.endless(id: lines(), title: (text) => text.lines_title);

  /// A game played in levels: one board per level.
  static LeaderboardGame sortGame() => LeaderboardGame.levels(
    id: sort(),
    title: (text) => text.sort_title,
    levels: sortLevels(),
  );

  static List<LeaderboardGame> linesThenSort() => [linesGame(), sortGame()];

  static List<LeaderboardGame> sortThenLines() => [sortGame(), linesGame()];

  // Server answers

  /// Three players in the server's order. The scores are not in descending
  /// order on purpose: the ranking strategy belongs to the server.
  static Result<Leaderboard, AppFailure> threeRankedPlayers() => Success(
    Leaderboard(
      entries: const [
        LeaderboardEntry(displayName: 'Ana', score: Score(120)),
        LeaderboardEntry(displayName: 'Luis', score: Score(340)),
        LeaderboardEntry(displayName: 'Marta', score: Score(90)),
      ],
    ),
  );

  static Result<Leaderboard, AppFailure> linesBoard() => Success(
    Leaderboard(
      entries: const [
        LeaderboardEntry(displayName: 'Lucas', score: Score(999)),
      ],
    ),
  );

  static Result<Leaderboard, AppFailure> sortLevelBoard() => Success(
    Leaderboard(
      entries: const [
        LeaderboardEntry(displayName: 'Sofía', score: Score(5000)),
        LeaderboardEntry(displayName: 'Pablo', score: Score(4200)),
      ],
    ),
  );

  static Result<Leaderboard, AppFailure> nobodyScored() =>
      Success(Leaderboard(entries: const []));

  /// 50 characters, the API's longest display name, in a wide letter.
  static String fiftyCharacterName() => 'W' * 50;

  static Result<Leaderboard, AppFailure> playerWithAFiftyCharacterName() =>
      Success(
        Leaderboard(
          entries: [
            LeaderboardEntry(
              displayName: fiftyCharacterName(),
              score: const Score(1234567),
            ),
          ],
        ),
      );

  static Result<Leaderboard, AppFailure> failure(FailureKind kind) =>
      Failure(AppFailure(kind));

  /// Every failure the screen shows as the generic error.
  static List<FailureKind> failuresOtherThanUnavailable() => [
    for (final kind in FailureKind.values)
      if (kind != FailureKind.unavailable) kind,
  ];

  /// A defect inside the use case, not a business failure.
  static Object defect() => StateError('leaderboard defect');

  // Expected rows: (rank, display name, score)

  static List<(int, String, int)> threeRankedRows() => const [
    (1, 'Ana', 120),
    (2, 'Luis', 340),
    (3, 'Marta', 90),
  ];

  static List<(int, String, int)> sortLevelRows() => const [
    (1, 'Sofía', 5000),
    (2, 'Pablo', 4200),
  ];
}
