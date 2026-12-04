import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'leaderboard_ui_models.dart';

/// Leaderboard state for `LeaderboardScreen` (UC-005 flow 5, FR-017). It
/// reaches the API only through `GetLeaderboardUseCase` and never sends
/// pending scores (D8).
class LeaderboardViewModel extends ChangeNotifier {
  /// Opens on the first game and, for a game played in levels, its first
  /// level. Throws an [ArgumentError] when [games] is empty.
  LeaderboardViewModel({
    required this._getLeaderboard,
    required List<LeaderboardGame> games,
  }) : games = List<LeaderboardGame>.unmodifiable(games) {
    if (games.isEmpty) {
      throw ArgumentError.value(games, 'games', 'must not be empty');
    }
    _state = LeaderboardState(gameIndex: 0, level: _firstLevelOf(0));
  }

  final UseCase<LeaderboardQuery, Leaderboard> _getLeaderboard;

  /// The games in tab order.
  final List<LeaderboardGame> games;

  late LeaderboardState _state;

  /// The board whose answer is awaited; a second request for it is ignored.
  (int, LevelId?)? _loading;

  /// Grows with every request, so an answer for a board that is no longer
  /// selected can be recognised and discarded.
  int _latest = 0;

  bool _disposed = false;

  LeaderboardState get state => _state;

  LeaderboardGame get selectedGame => games[_state.gameIndex];

  /// Asks for the selected board. Ignored while that board is loading. A
  /// defect inside the use case shows the generic error and propagates.
  Future<void> load() async {
    final board = (_state.gameIndex, _state.level);
    if (_loading == board) return;
    _loading = board;
    final request = ++_latest;
    _emit(LeaderboardState(gameIndex: board.$1, level: board.$2));

    final level = board.$2;
    final Result<Leaderboard, AppFailure> result;
    try {
      result = await _getLeaderboard.execute(
        LeaderboardQuery(
          gameId: games[board.$1].id,
          levelId: level == null ? const None() : Some(level),
        ),
      );
    } catch (_) {
      if (request == _latest) {
        _loading = null;
        _emit(_failed(board, LeaderboardError.unexpected));
      }
      rethrow;
    }
    if (request != _latest) return;
    _loading = null;

    switch (result) {
      case Failure(:final error):
        _emit(_failed(board, _errorFor(error.kind)));
      case Success(value: final leaderboard):
        final rows = [
          for (final (index, entry) in leaderboard.entries.indexed)
            LeaderboardRow(
              rank: index + 1,
              displayName: entry.displayName,
              score: entry.score.value,
            ),
        ];
        _emit(
          LeaderboardState(
            gameIndex: board.$1,
            level: board.$2,
            status: rows.isEmpty
                ? LeaderboardStatus.empty
                : LeaderboardStatus.loaded,
            rows: List<LeaderboardRow>.unmodifiable(rows),
          ),
        );
    }
  }

  /// Opens the game at [index] on its first level (D3).
  Future<void> selectGame(int index) async {
    if (index == _state.gameIndex) return;
    _state = LeaderboardState(gameIndex: index, level: _firstLevelOf(index));
    await load();
  }

  /// Opens [level], one of the selected game's levels. Picking the level
  /// already shown asks nothing.
  Future<void> selectLevel(LevelId level) async {
    if (level == _state.level) return;
    _state = LeaderboardState(gameIndex: _state.gameIndex, level: level);
    await load();
  }

  /// Asks again for the selected board (D5).
  Future<void> retry() => load();

  LevelId? _firstLevelOf(int index) {
    final levels = games[index].levels;
    return levels.isEmpty ? null : levels.first;
  }

  static LeaderboardState _failed(
    (int, LevelId?) board,
    LeaderboardError error,
  ) => LeaderboardState(
    gameIndex: board.$1,
    level: board.$2,
    status: LeaderboardStatus.failed,
    error: error,
  );

  static LeaderboardError _errorFor(FailureKind kind) => switch (kind) {
    FailureKind.unavailable => LeaderboardError.noConnection,
    FailureKind.invalidInput ||
    FailureKind.unauthorized ||
    FailureKind.conflict ||
    FailureKind.unsupported ||
    FailureKind.historyEmpty => LeaderboardError.unexpected,
  };

  void _emit(LeaderboardState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
