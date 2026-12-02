import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Device storage held in memory, injected in place of the keystore, as the
/// login screen tests will do.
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
