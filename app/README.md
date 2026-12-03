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
