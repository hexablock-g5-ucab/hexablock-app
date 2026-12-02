import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Device storage held in memory. It outlives the stores built on it, so a
/// new store on the same storage behaves like the app after a restart.
final class InMemorySecretStorage implements ISecretStorage {
  final Map<String, String> _values = {};

  @override
  Future<Optional<String>> read(String key) async {
    final value = _values[key];
    return value == null ? const None() : Some(value);
  }

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

/// Device storage that fails every call with an [Exception], as a platform
/// plugin does when the keystore is not available.
final class FailingSecretStorage implements ISecretStorage {
  @override
  Future<Optional<String>> read(String key) async => throw _failure();

  @override
  Future<void> write(String key, String value) async => throw _failure();

  @override
  Future<void> delete(String key) async => throw _failure();

  Exception _failure() => Exception('device storage is not available');
}

/// Device storage that breaks with an [Error]: a defect, not a failure of
/// the device (BR-003-9).
final class DefectiveSecretStorage implements ISecretStorage {
  @override
  Future<Optional<String>> read(String key) async =>
      throw StateError('defect in the storage adapter');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('defect in the storage adapter');

  @override
  Future<void> delete(String key) async =>
      throw StateError('defect in the storage adapter');
}
