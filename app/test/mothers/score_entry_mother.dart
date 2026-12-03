import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// A finished Lines game waiting to be sent (FR-017).
class ScoreEntryMother {
  static ScoreEntry linesFinished() => ScoreEntry(
    gameId: const GameId('hexa-lines'),
    score: const Score(1234),
    moves: 57,
    elapsed: const Duration(minutes: 3, seconds: 7),
  );

  static Score linesFinishedScore() => const Score(1234);
}
