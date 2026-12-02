import 'package:hexa_engine/hexa_engine.dart';

/// Text values kept in the device's protected storage (ADR-0004). `app/`
/// implements it with the platform keystore, so this package stays pure
/// Dart. Each method throws an [Exception] when the storage fails.
abstract interface class ISecretStorage {
  /// The value under [key], or [None] when nothing is stored.
  Future<Optional<String>> read(String key);

  Future<void> write(String key, String value);

  /// Removes the value under [key]. Removing a missing key is not an error.
  Future<void> delete(String key);
}
