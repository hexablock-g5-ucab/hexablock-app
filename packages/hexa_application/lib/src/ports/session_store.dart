import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';
import '../use_cases/unit.dart';
import 'session.dart';

/// Port to the session kept on the device between runs.
abstract interface class ISessionStore {
  /// The stored session, or [None] when the player is signed out.
  Future<Result<Optional<Session>, AppFailure>> read();

  Future<Result<Unit, AppFailure>> save(Session s);

  Future<Result<Unit, AppFailure>> clear();
}
