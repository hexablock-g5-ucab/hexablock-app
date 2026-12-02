# ADR-0005 — flutter_secure_storage for the session on the device

- Status: Proposed
- Date: 2026-12-02
- Deciders: Daniel (Role D, proposer and dependency approval); team review in the pull request

## Context

UC-003 keeps the access token on the device so the player stays signed in after a restart (A4, BR-003-1). [ADR-0004](0004-dio-http-client.md) placed `LocalSessionStore` in `hexa_infrastructure` behind `ISecretStorage`, so that package stays pure Dart, and left the platform adapter to `app/` with its own approval. The constraints are:

- The token must not sit in plain shared preferences or a file. It needs the Android Keystore or the iOS Keychain.
- `flutter test` runs on CI (Ubuntu) and on Windows with no device and no keystore.
- The release APK must still build with the app's current Android settings (`minSdk = flutter.minSdkVersion`, which is 24 on Flutter 3.50).
- A storage failure must reach `LocalSessionStore` as an `Exception` so it becomes `unavailable` (A10), while an `Error` still propagates (BR-003-9).

## Decision

1. Add `flutter_secure_storage: ^11.2.0` (published 2026-09-16) to the `dependencies` of `app/`. Its own minimum is Android API 24, the same as Flutter's default, so `app/android/app/build.gradle.kts` does not change. Since 11.1 it builds against Flutter's `compileSdkVersion`.
2. `KeystoreSecretStorage` in `app/lib/platform/` implements `ISecretStorage` with `const FlutterSecureStorage()` and the default `AndroidOptions()`: AES-GCM data encryption with an RSA-OAEP wrapped key, no biometrics, no namespace, `resetOnError: true`. A missing key reads as `None`.
3. The adapter does not catch anything. The plugin raises `PlatformException`, which is an `Exception`, so `LocalSessionStore` maps it to `unavailable`.
4. `android:allowBackup` stays at its default. If a restored backup has data whose keystore key did not travel with it, `resetOnError` clears the storage and the player is only signed out. The future SQLite progress can still be backed up.
5. Add `dio: ^5.11.1` to `app/` as a direct dependency too, because the composition root builds the `Dio` instance ([ADR-0004](0004-dio-http-client.md), decision 2). It is already locked, so it adds no package.
6. Tests use the plugin's `FlutterSecureStorage.setMockInitialValues`, an in-memory test platform, and a hand-written `FailingSecureStorage` that throws `PlatformException`. No mock library is added.

## Alternatives considered

- **`shared_preferences`.** The token would be stored in plain text on the device.
- **A platform channel of our own to the Keystore and Keychain.** It would mean Kotlin and Swift code for one value, with no gain over a maintained plugin.
- **flutter_secure_storage 10.x.** It still supports the deprecated algorithms that 11.0 removed. The app has no stored data to migrate, so it can start on 11.
- **`AndroidOptions.biometric()`.** A prompt on every read of the session is out of proportion for a game account token.
- **Disable backup (`android:allowBackup="false"`).** It is the plugin's README advice against `InvalidKeyException` after a restore. `resetOnError` already handles that case, and disabling backup would also drop the progress backup.

## Consequences

- `pubspec.lock` gains 25 entries (`flutter pub get`: "Changed 25 dependencies"): the federated implementations (`flutter_secure_storage_darwin`, `_linux`, `_platform_interface`, `_web`, `_windows`), and through the Windows implementation `path_provider` with its platform packages, `ffi`, `win32`, `jni`, `objective_c` and the native-asset `hooks` packages.
- The first release build on a machine may download extra SDK parts. On Daniel's machine it installed Android SDK Platform 35 and CMake 3.22.1.
- The token is protected on Android and iOS. On web, the plugin's README calls its implementation experimental (WebCrypto, values in local storage) and it works only on HTTPS or `localhost`. The web build is not a delivery target.
- A keystore reset (backup restore, a changed device lock) signs the player out; it never leaves a corrupt session.
- A major upgrade of the plugin needs a review of its migration notes, because stored data can become unreadable across majors.
