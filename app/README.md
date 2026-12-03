# HexaBlock Flutter app

From the repository root, run `flutter pub get`. Then run `flutter run` and `flutter test`
from `app/`.

- [AppProviders](lib/composition/app_providers.dart) registers Lines and decorates the gameplay use cases.
- [GameScreen](lib/presentation/screens/game_screen.dart) hosts the shared gameplay screen.
- [HexBoardView](lib/presentation/game/hex_board_view.dart) renders the shared board.
- [Localization](lib/l10n/) contains the English and Spanish catalogs.

Lines is playable offline. Persistent records and account and leaderboard screens are pending
integration.

## API address

The network adapter for the HexaBlock API is `NetworkComposition` (`lib/composition/network_composition.dart`, UC-003). It builds one `Dio` (connect 10 s, send 10 s, receive 15 s), the `DioApiGateway` and the `LocalSessionStore`, which keeps the token in the device keystore through `KeystoreSecretStorage` (`lib/platform/keystore_secret_storage.dart`, [ADR-0005](../docs/adr/0005-flutter-secure-storage.md)).

The address is fixed at build time. Without a define, the app uses the deployed API, `https://hexablock-api-production.up.railway.app`. To point it at another server:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.test/v1
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.test/v1
```

A path prefix such as `/v1` is kept in every request. An address that is not an absolute `http` or `https` URL, an empty one included, causes `NetworkComposition` to throw an `ArgumentError` when constructed. Plain `http` is accepted for a local API on desktop or web runs; Android blocks cleartext traffic by default, so use `https` on a device.

Create `NetworkComposition` once in the composition root and hand its `sessionStore`, `auth` and `progress` ports to the use cases. Tests pass `transport:` (a fake `HttpClientAdapter`) so no request leaves the machine, and `storage:` (an in-memory `ISecretStorage`) or `FlutterSecureStorage.setMockInitialValues` instead of the keystore.

## Local database

`PersistenceComposition` (`lib/composition/persistence_composition.dart`, UC-004, UC-005) builds one SQLite `AppDatabase` with the progress store (`progress`, FR-012) and the pending score queue (`scores`, FR-017) on it ([ADR-0006](../docs/adr/0006-drift-local-database.md)). The file is `hexablock.sqlite` in the app's documents directory, opened by `openAppDatabaseFile()` (`lib/platform/app_database_executor.dart`) on the first query. Create it once in the composition root and give the same `progress` to `SaveProgressUseCase` and `SyncProgressUseCase`. Tests pass `executor: NativeDatabase.memory()`.

`integration_test/persistence_restart_test.dart` checks on a phone that the record and a pending score survive a restart. With airplane mode on, from `app/`:

```bash
flutter test integration_test/persistence_restart_test.dart -d <device-id> --dart-define=PERSISTENCE_PHASE=write
adb shell am force-stop com.ucab.hexablock
flutter test integration_test/persistence_restart_test.dart -d <device-id> --dart-define=PERSISTENCE_PHASE=read
```

Without `PERSISTENCE_PHASE` its tests are skipped.

## Sign-in and registration

`AuthComposition` (`lib/composition/auth_composition.dart`, UC-003, FR-015) builds the view models of `SignInScreen` and `RegisterScreen` (`lib/presentation/screens/`), which reach the API only through `LoginUseCase`, `RegisterUseCase` and `SyncProgressUseCase`. Create it once with `AuthComposition.from(network, persistence, games:, logger:)`, passing the same `NetworkComposition` and `PersistenceComposition` instances the rest of the app uses, so the sync after sign-in and the match saves share one progress store. Open `SignInScreen` with `createSignInViewModel` and `createRegisterViewModel`; it opens registration itself and calls `onSignedIn` once the session is stored and every game in `games` has been synced. Pass `notice: AuthNotice.sessionExpired` when the API answers `401`. Tests build it from the ports with the `AuthComposition` constructor.
