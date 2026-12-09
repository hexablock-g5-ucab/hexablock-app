import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Object Mother encapsulating aggregate roots, value objects and inputs for
/// account, progress sync and leaderboard use cases (UC-003, UC-005).
final class AccountSyncMother {
  const AccountSyncMother._();

  static const GameId linesId = GameId('hexa-lines');
  static const GameId mergeId = GameId('hexa-merge');
  static const GameId sortId = GameId('hexa-sort');
  static const GameId blankId = GameId('  ');

  /// The three games of the catalogue, in the order the suite registers them.
  static List<GameId> everyGame() => const <GameId>[linesId, sortId, mergeId];

  /// Player A's progress on the device: a best in each endless game and two
  /// completed Sort levels (UC-003 A11).
  static List<Progress> playerAProgressInEveryGame() => <Progress>[
    Progress(gameId: linesId, data: <String, Object>{'bestScore': 300}),
    Progress(
      gameId: sortId,
      data: <String, Object>{
        'completed': <String>['sort-001', 'sort-002'],
      },
    ),
    Progress(gameId: mergeId, data: <String, Object>{'bestScore': 512}),
  ];

  /// Player A's finished games still waiting to be submitted.
  static List<ScoreEntry> playerAPendingScores() => <ScoreEntry>[
    linesScoreOf(300),
    mergeScoreOf(512),
  ];

  static LoginRequest validLogin() => LoginRequest(
    email: EmailAddress('player@ucab.edu.ve'),
    password: 'StrongPassword!123',
  );

  static LoginRequest emptyPasswordLogin() =>
      LoginRequest(email: EmailAddress('player@ucab.edu.ve'), password: '');

  static RegisterRequest validRegister() => RegisterRequest(
    email: EmailAddress('new.player@ucab.edu.ve'),
    password: 'StrongPassword!123',
    displayName: 'Sebastián',
  );

  static RegisterRequest blankDisplayNameRegister() => RegisterRequest(
    email: EmailAddress('new.player@ucab.edu.ve'),
    password: 'StrongPassword!123',
    displayName: '   ',
  );

  static Session issuedSession() => const Session('jwt.access.token.v1');

  static Session previousSession() => const Session('older.jwt.token');

  static Progress localLinesProgress(int best) =>
      Progress(gameId: linesId, data: <String, Object>{'bestScore': best});

  static Progress serverMergedLinesProgress(int best) =>
      Progress(gameId: linesId, data: <String, Object>{'bestScore': best});

  static ScoreEntry linesScoreOf(int points) => ScoreEntry(
    gameId: linesId,
    score: Score(points),
    moves: 14,
    elapsed: const Duration(seconds: 75),
  );

  static ScoreEntry mergeScoreOf(int points) => ScoreEntry(
    gameId: mergeId,
    score: Score(points),
    moves: 30,
    elapsed: const Duration(seconds: 120),
  );

  static LeaderboardQuery validLinesLeaderboardQuery() =>
      const LeaderboardQuery(gameId: linesId);

  static LeaderboardQuery blankLevelLeaderboardQuery() =>
      const LeaderboardQuery(gameId: linesId, levelId: Some(LevelId('   ')));

  static Leaderboard sampleLeaderboard() => Leaderboard(
    entries: const <LeaderboardEntry>[
      LeaderboardEntry(displayName: 'Sebastián', score: Score(1250)),
      LeaderboardEntry(displayName: 'Daniel', score: Score(980)),
    ],
  );
}
