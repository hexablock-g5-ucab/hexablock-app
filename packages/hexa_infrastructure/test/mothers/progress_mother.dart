import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Progress sent to the server, the bodies the API expects for it, the
/// progress the gateway must hand back, and the progress kept on the device.
/// Each is a separate literal.
class ProgressMother {
  static GameId linesGame() => const GameId('hexa-lines');

  static GameId sortGame() => const GameId('hexa-sort');

  /// What `HighScoreProgress.toJson()` gives after the best rose to 500.
  static Progress linesRaised() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': 500});

  /// The data kept for [lines].
  static Map<String, Object> linesData() => {'bestScore': 300};

  /// The data kept for [linesRaised].
  static Map<String, Object> linesRaisedData() => {'bestScore': 500};

  /// What `LevelProgress.toJson()` gives after two completed levels.
  static Progress sortCompletedLevels() => Progress(
    gameId: const GameId('hexa-sort'),
    data: {
      'completed': ['sort-001', 'sort-002'],
    },
  );

  static Set<LevelId> sortCompletedLevelIds() => {
    const LevelId('sort-001'),
    const LevelId('sort-002'),
  };

  /// A stored row whose text is not JSON at all.
  static String textThatIsNotJson() => 'best score: 300';

  /// A stored row that is JSON, but a list instead of an object.
  static String jsonListInsteadOfObject() => '["bestScore", 300]';

  /// A JSON object with a missing value, which `Progress.data` cannot hold.
  static String jsonObjectWithANull() => '{"bestScore": null}';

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
