import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// A session store held in memory, used by the gateway tests. It can be set
/// to fail every read, as a broken device storage would.
final class InMemorySessionStore implements ISessionStore {
  Optional<Session> _session = const None();
  bool _failing = false;

  void hold(Session session) => _session = Some(session);

  void failEveryRead() => _failing = true;

  @override
  Future<Result<Optional<Session>, AppFailure>> read() async => _failing
      ? const Failure(AppFailure(FailureKind.unavailable))
      : Success(_session);

  @override
  Future<Result<Unit, AppFailure>> save(Session s) async {
    _session = Some(s);
    return const Success(Unit.value);
  }

  @override
  Future<Result<Unit, AppFailure>> clear() async {
    _session = const None();
    return const Success(Unit.value);
  }
}
