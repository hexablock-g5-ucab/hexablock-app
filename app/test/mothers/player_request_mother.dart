import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// What the player asks the app to send.
class PlayerRequestMother {
  static LoginRequest signIn() => LoginRequest(
    email: EmailAddress('player@example.com'),
    password: 'correct-horse-9',
  );

  /// What `HighScoreProgress.toJson()` gives for a best of 300.
  static Progress linesProgress() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': 300});

  static LeaderboardQuery linesLeaderboard() =>
      const LeaderboardQuery(gameId: GameId('hexa-lines'));
}
