import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Progress sent to the server, the bodies the API expects for it, and the
/// progress the gateway must hand back. Each is a separate literal.
class ProgressMother {
  static GameId linesGame() => const GameId('hexa-lines');

  static GameId sortGame() => const GameId('hexa-sort');

  /// What `HighScoreProgress.toJson()` gives for a best of 300.
  static Progress lines() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': 300});

  static Map<String, Object> linesBody() => {
    'bestScore': 300,
    'data': <String, Object>{},
  };

  static Map<String, Object> mergedLinesData() => {'bestScore': 500};

  /// A level-based progress with game data and one completed level.
  static Progress sortWithLevels() => Progress(
    gameId: const GameId('hexa-sort'),
    data: {
      'bestScore': 1200,
      'unlocked': 3,
      'levels': [
        {
          'levelId': 'sort-001',
          'bestScore': 1200,
          'completedAt': '2026-12-01T10:00:00.000Z',
        },
      ],
    },
  );

  static Map<String, Object> sortWithLevelsBody() => {
    'bestScore': 1200,
    'data': {'unlocked': 3},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 1200,
        'completedAt': '2026-12-01T10:00:00.000Z',
      },
    ],
  };

  static Map<String, Object> mergedSortData() => {
    'bestScore': 1500,
    'unlocked': 4,
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 1500,
        'completedAt': '2026-12-01T10:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  /// A progress whose model saved no best score yet.
  static Progress mergeWithoutBestScore() =>
      Progress(gameId: const GameId('hexa-merge'), data: <String, Object>{});

  static Map<String, Object> zeroBestScoreBody() => {
    'bestScore': 0,
    'data': <String, Object>{},
  };

  static Progress linesWithNegativeBestScore() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': -1});

  static Progress linesWithTextBestScore() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': '300'});
}
