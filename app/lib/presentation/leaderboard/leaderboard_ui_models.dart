import 'package:hexa_engine/hexa_engine.dart';

import '../../l10n/l10n.dart';

/// The localized name of a game on its leaderboard tab, for example
/// `(text) => text.lines_title`.
typedef LeaderboardGameTitle = String Function(AppLocalizations text);

/// A game the leaderboard offers (FR-017). An endless game has one
/// game-wide board; a game played in levels has one board per level, and
/// only it sends a `levelId` (D3, D6).
final class LeaderboardGame {
  /// A game without levels, such as Hexa Lines or Hexa Merge.
  const LeaderboardGame.endless({required this.id, required this.title})
    : levels = const <LevelId>[];

  /// A game played in levels, such as Hexa Sort. [levels] come from
  /// whoever builds the composition, in the order the picker shows them.
  ///
  /// Throws an [ArgumentError] when [levels] is empty.
  LeaderboardGame.levels({
    required this.id,
    required this.title,
    required List<LevelId> levels,
  }) : levels = List<LevelId>.unmodifiable(levels) {
    if (levels.isEmpty) {
      throw ArgumentError.value(
        levels,
        'levels',
        'a game played in levels needs at least one level id',
      );
    }
  }

  final GameId id;
  final LeaderboardGameTitle title;
  final List<LevelId> levels;

  bool get hasLevels => levels.isNotEmpty;
}

/// What the board shows (D4).
enum LeaderboardStatus { loading, loaded, empty, failed }

/// Why the board could not be shown (D4).
enum LeaderboardError { noConnection, unexpected }

/// One ranked player as the screen shows it.
final class LeaderboardRow {
  const LeaderboardRow({
    required this.rank,
    required this.displayName,
    required this.score,
  });

  /// Starts at 1, in the server's order.
  final int rank;
  final String displayName;
  final int score;
}

/// Immutable snapshot of the leaderboard screen.
final class LeaderboardState {
  const LeaderboardState({
    required this.gameIndex,
    this.level,
    this.status = LeaderboardStatus.loading,
    this.rows = const <LeaderboardRow>[],
    this.error,
  });

  /// Position of the selected game in the composition's list.
  final int gameIndex;

  /// The selected level, or `null` for a game without levels.
  final LevelId? level;

  final LeaderboardStatus status;

  final List<LeaderboardRow> rows;

  final LeaderboardError? error;
}
