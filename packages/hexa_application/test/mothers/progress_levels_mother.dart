import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Object Mother encapsulating aggregate roots, value objects and inputs for
/// [SaveProgressUseCase], [LoadProgressUseCase] and [LoadLevelsUseCase]
/// (UC-004).
final class ProgressLevelsMother {
  const ProgressLevelsMother._();

  static const GameId linesId = GameId('hexa-lines');
  static const GameId sortId = GameId('hexa-sort');
  static const GameId unregisteredId = GameId('hexa-unknown');
  static const GameId blankId = GameId('   ');

  static Progress storedLinesBestOf(int points) =>
      Progress(gameId: linesId, data: <String, Object>{'bestScore': points});

  static Progress storedSortCompleted(List<String> levelIds) =>
      Progress(gameId: sortId, data: <String, Object>{'completed': levelIds});

  static List<String> firstTwoSortLevels() => const <String>[
    'sort-001',
    'sort-002',
  ];

  static Progress corruptedLinesProgress() =>
      Progress(gameId: linesId, data: const <String, Object>{'bestScore': -99});

  static GameResult finishedLinesWithScore(int points) => GameResult(
    gameId: linesId,
    score: Score(points),
    outcome: GameOutcome.defeat,
    moves: 12,
    elapsed: const Duration(seconds: 95),
  );

  static GameResult ongoingLinesResult() => GameResult(
    gameId: linesId,
    score: const Score(180),
    outcome: GameOutcome.ongoing,
    moves: 5,
    elapsed: const Duration(seconds: 30),
  );

  static GameResult finishedUnregisteredGame() => GameResult(
    gameId: unregisteredId,
    score: const Score(250),
    outcome: GameOutcome.defeat,
    moves: 8,
    elapsed: const Duration(seconds: 40),
  );

  static List<GameSetup> bundledSortLevels() => <GameSetup>[
    GameSetup(
      seed: 101,
      boardRadius: 2,
      levelId: const Some(LevelId('sort-001')),
    ),
    GameSetup(
      seed: 202,
      boardRadius: 2,
      levelId: const Some(LevelId('sort-002')),
    ),
  ];

  static LeaderboardQuery linesGlobalLeaderboardQuery() =>
      const LeaderboardQuery(gameId: linesId);

  static List<LeaderboardEntry> topEntries() => const <LeaderboardEntry>[
    LeaderboardEntry(displayName: 'Ana', score: Score(920)),
    LeaderboardEntry(displayName: 'Luis', score: Score(640)),
  ];
}

/// Sort registered only for its progress model: these tests never play it.
final class SortProgressModule implements GameModule {
  const SortProgressModule();

  static const HexaSortFactory _factory = HexaSortFactory();

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Sort';

  @override
  ProgressKind get progressKind => ProgressKind.levels;

  @override
  int get defaultBoardRadius => 2;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  ) => throw UnsupportedError('Progress fixture does not play a game');
}

final class LinesProgressModule implements GameModule {
  const LinesProgressModule();

  static const HexaLinesFactory _factory = HexaLinesFactory();

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Lines';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 4;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) => GameSession<TileColor, PlacePiece, LinesState>(
    GameEngine<TileColor, PlacePiece, LinesState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    ),
  );
}
