import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'secret_storage.dart';

/// Keeps the session in the device's protected storage (UC-003, BR-003-1).
///
/// A storage [Exception] becomes `unavailable` (A10). An [Error] is a defect
/// and propagates (BR-003-9).
final class LocalSessionStore implements ISessionStore {
  const LocalSessionStore(this._storage);

  static const String _tokenKey = 'hexablock.session.accessToken';

  static const Failure<Never, AppFailure> _unavailable = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final ISecretStorage _storage;

  @override
  Future<Result<Optional<Session>, AppFailure>> read() async {
    try {
      final stored = await _storage.read(_tokenKey);
      return Success(switch (stored) {
        Some(:final value) when value.isNotEmpty => Some(Session(value)),
        _ => const None(),
      });
    } on Exception {
      return _unavailable;
    }
  }

  @override
  Future<Result<Unit, AppFailure>> save(Session s) async {
    try {
      await _storage.write(_tokenKey, s.accessToken);
      return const Success(Unit.value);
    } on Exception {
      return _unavailable;
    }
  }

  @override
  Future<Result<Unit, AppFailure>> clear() async {
    try {
      await _storage.delete(_tokenKey);
      return const Success(Unit.value);
    } on Exception {
      return _unavailable;
    }
  }
}
