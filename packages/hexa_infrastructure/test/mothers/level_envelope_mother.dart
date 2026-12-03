import 'package:hexa_engine/hexa_engine.dart';

/// Level envelopes as `GET /games/{gameId}/levels` answers them
/// (schemas/level.schema.json), and the setups the gateway must hand back
/// for them (FR-018). Each is a separate literal.
class LevelEnvelopeMother {
  static GameId sortGame() => const GameId('hexa-sort');

  /// A game that is registered but plays no levels.
  static GameId linesGame() => const GameId('hexa-lines');

  /// Two published Sort levels in the server's order, as the API sends them:
  /// with `version`, and with `difficulty` only where the level has one.
  static List<Object> twoPublishedSortLevels() => [
    {
      'gameId': 'hexa-sort',
      'levelId': 'sort-001',
      'schemaVersion': 1,
      'version': 1,
      'order': 1,
      'difficulty': 'easy',
      'board': {'shape': 'hexagon', 'radius': 2},
      'spec': {
        'goal': {'type': 'score', 'target': 200},
        'colors': ['red', 'blue'],
        'seed': 1001,
      },
    },
    {
      'gameId': 'hexa-sort',
      'levelId': 'sort-002',
      'schemaVersion': 1,
      'version': 3,
      'order': 2,
      'board': {'shape': 'hexagon', 'radius': 3},
      'spec': {
        'goal': {'type': 'score', 'target': 300},
        'colors': ['red', 'blue', 'green'],
        'seed': 1002,
      },
    },
  ];

  /// What the test parser builds for [twoPublishedSortLevels], in order:
  /// level id, seed and board radius.
  static List<(LevelId, int, int)> twoSortSetups() => const [
    (LevelId('sort-001'), 1001, 2),
    (LevelId('sort-002'), 1002, 3),
  ];

  /// The level the parser is told to refuse in [twoPublishedSortLevels].
  static LevelId secondLevel() => const LevelId('sort-002');

  static List<Object> noLevels() => <Object>[];

  static Map<String, Object> levelsThatAreNotAList() => {'levels': <Object>[]};

  /// A valid level followed by one that breaks the identity part of the
  /// envelope, each with the condition that names its test (D3, D9).
  static List<(String, List<Object?>)> listsWithABrokenLevel() => [
    ('a_level_is_not_an_object', [_first(), 'sort-002']),
    (
      'a_level_has_a_newer_schema_version',
      [_first(), _second(schemaVersion: 2)],
    ),
    (
      'a_level_belongs_to_another_game',
      [_first(), _second(gameId: 'hexa-lines')],
    ),
    ('a_level_has_no_level_id', [_first(), _secondWithoutLevelId()]),
    ('a_level_id_is_blank', [_first(), _second(levelId: '  ')]),
    ('a_level_holds_a_null', [_first(), _secondWithANullDifficulty()]),
  ];

  static Map<String, Object> _first() => {
    'gameId': 'hexa-sort',
    'levelId': 'sort-001',
    'schemaVersion': 1,
    'version': 1,
    'order': 1,
    'board': {'shape': 'hexagon', 'radius': 2},
    'spec': {
      'goal': {'type': 'score', 'target': 200},
      'colors': ['red', 'blue'],
      'seed': 1001,
    },
  };

  static Map<String, Object> _second({
    String gameId = 'hexa-sort',
    String levelId = 'sort-002',
    int schemaVersion = 1,
  }) => {
    'gameId': gameId,
    'levelId': levelId,
    'schemaVersion': schemaVersion,
    'version': 1,
    'order': 2,
    'board': {'shape': 'hexagon', 'radius': 3},
    'spec': {
      'goal': {'type': 'score', 'target': 300},
      'colors': ['red', 'blue', 'green'],
      'seed': 1002,
    },
  };

  static Map<String, Object> _secondWithoutLevelId() => {
    'gameId': 'hexa-sort',
    'schemaVersion': 1,
    'version': 1,
    'order': 2,
    'board': {'shape': 'hexagon', 'radius': 3},
    'spec': {
      'goal': {'type': 'score', 'target': 300},
      'colors': ['red', 'blue', 'green'],
      'seed': 1002,
    },
  };

  static Map<String, Object?> _secondWithANullDifficulty() => {
    'gameId': 'hexa-sort',
    'levelId': 'sort-002',
    'schemaVersion': 1,
    'version': 1,
    'order': 2,
    'difficulty': null,
    'board': {'shape': 'hexagon', 'radius': 3},
    'spec': {
      'goal': {'type': 'score', 'target': 300},
      'colors': ['red', 'blue', 'green'],
      'seed': 1002,
    },
  };
}
