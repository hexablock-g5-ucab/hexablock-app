import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// How [Progress] travels to and from `PUT /progress/{gameId}`
/// (BR-003-3, BR-003-4, BR-003-12). Internal to the network adapter.
abstract final class ProgressWire {
  static const String _bestScore = 'bestScore';
  static const String _data = 'data';
  static const String _levels = 'levels';
  static const String _gameId = 'gameId';
  static const String _completed = 'completed';
  static const String _levelId = 'levelId';
  static const String _completedAt = 'completedAt';

  /// The request body for the saved [data], or `null` when its best score is
  /// not a non-negative integer, or when a level game's completed levels are
  /// not a list of non-blank level ids. A missing best score is sent as 0,
  /// which is safe because the server keeps the maximum.
  ///
  /// For a level game, the `completed` list of `LevelProgress` leaves `data`,
  /// which the server replaces, and travels as `levels`, which it joins: each
  /// level with a best of 0 and completed at [now] in UTC. The server keeps
  /// the maximum best and the earliest completion. Other games send a saved
  /// `levels` entry as it is.
  static Map<String, Object>? requestBody(
    Map<String, Object> data, {
    required bool levelGame,
    required DateTime Function() now,
  }) {
    final bestScore = data[_bestScore] ?? 0;
    if (bestScore is! int || bestScore < 0) {
      return null;
    }
    final Object? levels;
    if (levelGame) {
      final completed = data[_completed] ?? const <Object>[];
      if (completed is! List<Object?> || !completed.every(_isLevelId)) {
        return null;
      }
      final completedAt = now().toUtc().toIso8601String();
      levels = completed.isEmpty
          ? null
          : [
              for (final levelId in completed)
                {_levelId: levelId!, _bestScore: 0, _completedAt: completedAt},
            ];
    } else {
      levels = data[_levels];
    }
    return {
      _bestScore: bestScore,
      _data: <String, Object>{
        for (final entry in data.entries)
          if (!_isEnvelopeKey(entry.key) &&
              !(levelGame && entry.key == _completed))
            entry.key: entry.value,
      },
      _levels: ?levels,
    };
  }

  /// The merged progress in [body], or [None] when the body does not have
  /// the expected shape or belongs to another game.
  ///
  /// For a level game, the levels with a completion date become the
  /// `completed` list that `LevelProgress.restore` reads, in the server's
  /// order and empty when there are none; a `completed` key left in the
  /// server's game data is ignored (D7).
  static Optional<Progress> fromResponse(
    Object? body,
    GameId sent, {
    required bool levelGame,
  }) {
    if (body
        case {
          _gameId: final String gameId,
          _bestScore: final int bestScore,
          _data: final Map<String, dynamic> data,
          _levels: final List<dynamic> levels,
        }
        when gameId == sent.value) {
      final Object? merged;
      if (levelGame) {
        final completed = _completedIn(levels);
        if (completed == null) {
          return const None();
        }
        merged = completed;
      } else {
        merged = levels.isEmpty ? null : levels;
      }
      return Some(
        Progress(
          gameId: sent,
          data: {
            for (final entry in data.entries)
              if (!_isEnvelopeKey(entry.key) && entry.value != null)
                entry.key: entry.value as Object,
            _bestScore: bestScore,
            // For a level game, this `completed` entry, written from the
            // server's levels, replaces any stale one copied from its game
            // data above: a later key wins in a map literal (D7).
            (levelGame ? _completed : _levels): ?merged,
          },
        ),
      );
    }
    return const None();
  }

  /// The ids of the completed [levels], or `null` when a level has no id, a
  /// completed level has a blank id, or a completion is not a date.
  static List<String>? _completedIn(List<dynamic> levels) {
    final completed = <String>[];
    for (final level in levels) {
      switch (level) {
        case {_levelId: final String levelId, _completedAt: final String at}
            when levelId.trim().isNotEmpty && DateTime.tryParse(at) != null:
          completed.add(levelId);
        case {_levelId: String()} when level[_completedAt] == null:
          break;
        default:
          return null;
      }
    }
    return completed;
  }

  static bool _isLevelId(Object? id) => id is String && id.trim().isNotEmpty;

  static bool _isEnvelopeKey(String key) => key == _bestScore || key == _levels;
}
