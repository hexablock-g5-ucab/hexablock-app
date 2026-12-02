import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// The session's protected storage on the device (ADR-0005): the Android
/// Keystore, or the iOS Keychain, through `flutter_secure_storage` with its
/// default options.
///
/// Failures pass through unchanged. The plugin raises a `PlatformException`,
/// which is an [Exception], so `LocalSessionStore` reports `unavailable`
/// (UC-003, A10). An [Error] is a defect and propagates (BR-003-9).
final class KeystoreSecretStorage implements ISecretStorage {
  const KeystoreSecretStorage([this._keystore = const FlutterSecureStorage()]);

  final FlutterSecureStorage _keystore;

  @override
  Future<Optional<String>> read(String key) async {
    final value = await _keystore.read(key: key);
    return value == null ? const None() : Some(value);
  }

  @override
  Future<void> write(String key, String value) =>
      _keystore.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _keystore.delete(key: key);
}
