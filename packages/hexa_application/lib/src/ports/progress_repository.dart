import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';
import '../use_cases/unit.dart';
import 'progress.dart';

/// Port to the device-local progress store per game variant (FR-012).
abstract interface class IProgressRepository {
  /// Loads stored progress for [game], or an empty [Progress] when none exists.
  Future<Result<Progress, AppFailure>> load(GameId game);

  /// Saves [p] locally.
  Future<Result<Unit, AppFailure>> save(Progress p);
}
