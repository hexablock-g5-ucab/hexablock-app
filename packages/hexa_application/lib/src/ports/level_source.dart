import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';

/// Port supplying playable [GameSetup] definitions for level-based modes
/// (FR-007, FR-018).
abstract interface class ILevelSource {
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game);
}
