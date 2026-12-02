import 'package:hexa_engine/hexa_engine.dart';

/// Saved progress data of a variant, as `IProgressModel.toJson()` gives it.
class ProgressMother {
  static GameId linesGame() => const GameId('hexa-lines');

  /// A fresh map each call, so a test may change it.
  static Map<String, Object> linesData() => {'bestScore': 300};

  static String bestScoreKey() => 'bestScore';

  static int higherBestScore() => 900;
}
