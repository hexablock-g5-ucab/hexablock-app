import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// How [Progress] travels to and from `PUT /progress/{gameId}`
/// (BR-003-3, BR-003-4). Internal to the network adapter.
abstract final class ProgressWire {
  static const String _bestScore = 'bestScore';
  static const String _data = 'data';
  static const String _levels = 'levels';
  static const String _gameId = 'gameId';

  /// The request body for the saved [data], or `null` when its best score is
  /// not a non-negative integer. A missing best score is sent as 0, which is
  /// safe because the server keeps the maximum.
  static Map<String, Object>? requestBody(Map<String, Object> data) {
    final bestScore = data[_bestScore] ?? 0;
    if (bestScore is! int || bestScore < 0) {
      return null;
    }
    return {
      _bestScore: bestScore,
      _data: <String, Object>{
        for (final entry in data.entries)
          if (!_isEnvelopeKey(entry.key)) entry.key: entry.value,
      },
      _levels: ?data[_levels],
    };
  }

  /// The merged progress in [body], or [None] when the body does not have
  /// the expected shape or belongs to another game.
  static Optional<Progress> fromResponse(Object? body, GameId sent) {
    if (body
        case {
          _gameId: final String gameId,
          _bestScore: final int bestScore,
          _data: final Map<String, dynamic> data,
          _levels: final List<dynamic> levels,
        }
        when gameId == sent.value) {
      return Some(
        Progress(
          gameId: sent,
          data: {
            for (final entry in data.entries)
              if (!_isEnvelopeKey(entry.key) && entry.value != null)
                entry.key: entry.value as Object,
            _bestScore: bestScore,
            if (levels.isNotEmpty) _levels: levels,
          },
        ),
      );
    }
    return const None();
  }

  static bool _isEnvelopeKey(String key) => key == _bestScore || key == _levels;
}
