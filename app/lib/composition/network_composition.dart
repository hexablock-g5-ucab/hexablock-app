import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

import '../platform/keystore_secret_storage.dart';

/// The deployed HexaBlock API, used when the build gives no `API_BASE_URL`.
const String defaultApiBaseUrl =
    'https://hexablock-api-production.up.railway.app';

/// The API address chosen at build time with
/// `--dart-define=API_BASE_URL=<address>`, or [defaultApiBaseUrl].
const String configuredApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: defaultApiBaseUrl,
);

/// Builds the network side of UC-003 for the composition root: one `Dio`
/// with the timeouts below, the API gateway and the session store, which
/// the gateway reads the token from.
///
/// It holds no state-management code: `AppProviders` creates it once and
/// hands its ports to the use cases.
final class NetworkComposition {
  /// Throws an [ArgumentError] when [baseUrl] is not an absolute `http` or
  /// `https` address, so a bad `API_BASE_URL` stops the app at start-up.
  ///
  /// [transport] replaces Dio's platform transport; `null` keeps it.
  factory NetworkComposition({
    String baseUrl = configuredApiBaseUrl,
    ISecretStorage storage = const KeystoreSecretStorage(),
    HttpClientAdapter? transport,
  }) {
    final address = _apiAddress(baseUrl);
    final dio = Dio(
      BaseOptions(
        connectTimeout: connectTimeout,
        sendTimeout: sendTimeout,
        receiveTimeout: receiveTimeout,
      ),
    );
    if (transport != null) dio.httpClientAdapter = transport;
    final sessionStore = LocalSessionStore(storage);
    final gateway = DioApiGateway(
      dio: dio,
      baseUrl: address,
      session: sessionStore,
    );
    return NetworkComposition._(
      sessionStore,
      gateway,
      gateway,
      gateway,
      dio,
      address,
    );
  }

  const NetworkComposition._(
    this.sessionStore,
    this.auth,
    this.progress,
    this.leaderboard,
    this._dio,
    this._address,
  );

  /// Time allowed to open the connection.
  static const Duration connectTimeout = Duration(seconds: 10);

  /// Time allowed to send the request body.
  static const Duration sendTimeout = Duration(seconds: 10);

  /// Time allowed between bytes of the answer.
  static const Duration receiveTimeout = Duration(seconds: 15);

  final ISessionStore sessionStore;

  final IAuthGateway auth;

  final IProgressGateway progress;

  final ILeaderboardGateway leaderboard;

  final Dio _dio;
  final Uri _address;

  ILevelSource remoteLevelSource(GameCatalog catalog) =>
      RemoteLevelSource(dio: _dio, baseUrl: _address, catalog: catalog);

  static Uri _apiAddress(String configured) {
    final address = Uri.tryParse(configured);
    if (address == null ||
        !(address.isScheme('http') || address.isScheme('https')) ||
        address.host.isEmpty) {
      throw ArgumentError.value(
        configured,
        'API_BASE_URL',
        'must be an absolute http or https address',
      );
    }
    return address;
  }
}
