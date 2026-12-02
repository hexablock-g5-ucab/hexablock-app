import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The platform keystore when it cannot be used: every read, write and
/// delete fails with the [PlatformException] the plugin raises on a device.
final class FailingSecureStorage implements FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw _keystoreError();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw _keystoreError();

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw _keystoreError();

  /// The adapter uses only read, write and delete.
  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Not used by the session storage');

  PlatformException _keystoreError() => PlatformException(
    code: 'KeystoreUnavailable',
    message: 'The Android keystore is not available',
  );
}
