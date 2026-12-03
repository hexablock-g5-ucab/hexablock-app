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

  static GameId endlessGame() => const GameId('hexa-merge');

  /// A game outside the level games whose data saves its own `levels` entry
  /// next to other game data (BR-003-3 as before this increment).
  static Progress endlessWithLevels() => Progress(
    gameId: const GameId('hexa-merge'),
    data: {
      'bestScore': 1200,
      'unlocked': 3,
      'levels': [
        {
          'levelId': 'merge-001',
          'bestScore': 1200,
          'completedAt': '2026-12-01T10:00:00.000Z',
        },
      ],
    },
  );

  static Map<String, Object> endlessWithLevelsBody() => {
    'bestScore': 1200,
    'data': {'unlocked': 3},
    'levels': [
      {
        'levelId': 'merge-001',
        'bestScore': 1200,
        'completedAt': '2026-12-01T10:00:00.000Z',
      },
    ],
  };

  static Map<String, Object> mergedEndlessWithLevelsData() => {
    'bestScore': 1500,
    'unlocked': 4,
    'levels': [
      {
        'levelId': 'merge-001',
        'bestScore': 1500,
        'completedAt': '2026-12-01T10:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  /// The instant the gateway's clock reads while syncing (D5).
  static DateTime syncInstant() => DateTime.utc(2026, 12, 3, 12);

  /// What `LevelProgress.toJson()` gives after `sort-001` on this device.
  static Progress sortCompletedFirstLevel() => Progress(
    gameId: const GameId('hexa-sort'),
    data: {
      'completed': ['sort-001'],
    },
  );

  /// The body for [sortCompletedFirstLevel], completed at [syncInstant]
  /// (BR-003-12).
  static Map<String, Object> sortCompletedFirstLevelBody() => {
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 0,
        'completedAt': '2026-12-03T12:00:00.000Z',
      },
    ],
  };

  /// A clock reading in the device's local time zone, not in UTC.
  static DateTime localSyncInstant() => DateTime(2026, 12, 3, 8);

  /// What a fresh install loads for Sort: nothing stored yet.
  static Progress sortFreshInstall() =>
      Progress(gameId: const GameId('hexa-sort'), data: <String, Object>{});

  /// The body for [sortFreshInstall]: no completed level, so no `levels`.
  static Map<String, Object> sortFreshInstallBody() => {
    'bestScore': 0,
    'data': <String, Object>{},
  };

  /// A completed list with a blank level id, which no level has.
  static Progress sortWithABlankCompletedLevel() => Progress(
    gameId: const GameId('hexa-sort'),
    data: {
      'completed': ['sort-001', '  '],
    },
  );

  /// Kept for `HttpReplyMother.mergedSortProgressFromTwoDevices()`.
  static Map<String, Object> mergedSortDataFromTwoDevices() => {
    'bestScore': 0,
    'completed': ['sort-001', 'sort-002'],
  };

  /// Kept for `HttpReplyMother.mergedSortProgressWithAnUncompletedLevel()`.
  static Map<String, Object> mergedSortDataWithOneCompletedLevel() => {
    'bestScore': 0,
    'completed': ['sort-001'],
  };

  /// Kept when a level game has completed nothing (BR-003-12).
  static Map<String, Object> mergedSortDataWithoutCompletedLevels() => {
    'bestScore': 0,
    'completed': <String>[],
  };

  static Set<LevelId> sortLevelsCompletedOnTwoDevices() => {
    const LevelId('sort-001'),
    const LevelId('sort-002'),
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
