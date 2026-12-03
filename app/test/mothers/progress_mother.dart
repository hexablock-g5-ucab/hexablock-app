import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Lines progress kept on the device.
class ProgressMother {
  static GameId linesGame() => const GameId('hexa-lines');

  /// What `HighScoreProgress.toJson()` gives for a best of 1234.
  static Progress linesRecord() =>
      Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': 1234});

  /// The data kept for [linesRecord].
  static Map<String, Object> linesRecordData() => {'bestScore': 1234};
}
