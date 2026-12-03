import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// The Lines game the first run finishes, and what the device must keep.
class FinishedGameMother {
  static GameId linesGame() => const GameId('hexa-lines');

  static GameResult linesLost() => GameResult(
    gameId: const GameId('hexa-lines'),
    score: const Score(1234),
    outcome: GameOutcome.defeat,
    moves: 57,
    elapsed: const Duration(minutes: 3, seconds: 7),
  );

  /// Lines progress as a clean install has it.
  static Progress linesWithoutRecord() =>
      Progress(gameId: const GameId('hexa-lines'), data: <String, Object>{});

  /// What `HighScoreProgress.toJson()` keeps after [linesLost].
  static Map<String, Object> linesRecordData() => {'bestScore': 1234};

  static Score linesScore() => const Score(1234);

  static int linesMoves() => 57;

  static Duration linesElapsed() => const Duration(minutes: 3, seconds: 7);
}
