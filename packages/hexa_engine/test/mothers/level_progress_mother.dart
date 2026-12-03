import 'package:hexa_engine/hexa_engine.dart';

/// Test data for [LevelProgress] scenarios and persistence validation.
class LevelProgressMother {
  static const String completedKey = 'completed';

  static const GameId sortGameId = GameId('hexa-sort');
  static const LevelId sortOne = LevelId('sort-001');
  static const LevelId sortTwo = LevelId('sort-002');
  static const LevelId sortThree = LevelId('sort-003');
  static const LevelId sortNine = LevelId('sort-009');
  static const LevelId sortTen = LevelId('sort-010');
  static const LevelId sortEleven = LevelId('sort-011');
  static const LevelId unpaddedSortOne = LevelId('sort-1');

  static const LevelId levelOne = LevelId('level-1');
  static const LevelId levelNine = LevelId('level-9');
  static const LevelId levelTen = LevelId('level-10');

  static const LevelId zeroIndexLevel = LevelId('sort-000');
  static const LevelId namedBonusLevel = LevelId('bonus-a');

  static const LevelId introLevel = LevelId('intro');
  static const LevelId bridgeLevel = LevelId('bridge');
  static const LevelId bossLevel = LevelId('boss');
  static const LevelId unknownLevel = LevelId('unknown');

  static List<LevelId> customOrder() => const [
    introLevel,
    bridgeLevel,
    bossLevel,
  ];

  static GameResult wonLevel(LevelId levelId, {int points = 450}) => GameResult(
    gameId: sortGameId,
    score: Score(points),
    outcome: GameOutcome.victory,
    levelId: Some(levelId),
    moves: 14,
    elapsed: const Duration(seconds: 55),
  );

  static GameResult lostLevel(LevelId levelId) => GameResult(
    gameId: sortGameId,
    score: const Score(120),
    outcome: GameOutcome.defeat,
    levelId: Some(levelId),
    moves: 18,
    elapsed: const Duration(seconds: 70),
  );

  static GameResult ongoingLevel(LevelId levelId) => GameResult(
    gameId: sortGameId,
    score: const Score(90),
    outcome: GameOutcome.ongoing,
    levelId: Some(levelId),
    moves: 5,
    elapsed: const Duration(seconds: 20),
  );

  static GameResult wonWithoutLevel() => GameResult(
    gameId: sortGameId,
    score: const Score(300),
    outcome: GameOutcome.victory,
    moves: 10,
    elapsed: const Duration(seconds: 40),
  );

  static Map<String, Object> emptySavedData() => const {
    completedKey: <String>[],
  };

  static Map<String, Object> savedSortOneAndTwoWithEnvelope() => const {
    'bestScore': 1200,
    completedKey: ['sort-002', 'sort-001'],
  };

  /// Malformed saved payloads keyed by failure case.
  static Map<String, Map<String, Object>> malformed() => {
    'missing_key': const <String, Object>{},
    'non_list': const {completedKey: 'sort-001'},
    'non_string_element': const {
      completedKey: ['sort-001', 42],
    },
    'empty_string_element': const {
      completedKey: [''],
    },
    'whitespace_element': const {
      completedKey: ['   '],
    },
    'mixed_valid_and_blank': const {
      completedKey: ['sort-001', ' '],
    },
  };
}
