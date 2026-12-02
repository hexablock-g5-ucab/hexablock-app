# ADR-0004 — dio as the HTTP client of the infrastructure layer

- Status: Proposed
- Date: 2026-12-02
- Deciders: Daniel (Role D, proposer and dependency approval); team review in the pull request

## Context

FR-015 (registration and sign-in with JWT) and FR-016 (progress synchronisation) need an HTTP client in `hexa_infrastructure`. The v6.3 class model names `DioApiGateway` with a `-dio: Dio` field and `ProblemJsonMapper.toFailure(error: DioException)`. The constraints are:

- `hexa_infrastructure` must stay pure Dart, because CI runs `dart test` in every package and Flutter is used only in `app/` ([ADR-0002](0002-layers-as-packages.md)).
- Unit tests never touch the real network (`harness/rules/testing.md`), so the client needs a seam to replace the transport in tests.
- The API answers every error with `application/problem+json` (RFC 9457), and the client must turn timeouts, lost connections and error statuses into typed `AppFailure` values.
- The session token must survive an app restart, but platform secure storage is a Flutter plugin.

## Decision

1. Add `dio: ^5.11.1` to the `dependencies` of `packages/hexa_infrastructure`. It is pure Dart (SDK `>=2.18.0 <4.0.0`), published 2026-09-04. Its transitive packages are `meta`, `mime`, `path`, `async`, `collection`, `http_parser` and `dio_web_adapter`, all pure Dart.
2. The composition root (`app/`) creates the `Dio` instance, sets its timeouts and passes it, with the API base URL, to `DioApiGateway`. The gateway hardcodes neither.
3. Tests replace the transport with a hand-written `HttpClientAdapter` fake that records each request and replies from a script. No mock library is added.
4. `LocalSessionStore` saves the token through `ISecretStorage`, a small interface in `hexa_infrastructure`. A later `app/` change implements it with `flutter_secure_storage`. That package is not added by this ADR and needs its own approval when it is.
   - Follow-up: [ADR-0005](0005-flutter-secure-storage.md) adds `flutter_secure_storage` to `app/` for that adapter.

No other dependency is added.

## Alternatives considered

- **`package:http`.** It is smaller and maintained by the Dart team. It has no typed error kinds for timeouts, so the mapper would rebuild them. Its `MockClient` would also work for tests. It was rejected because the class model is written against `Dio` and `DioException`.
- **`dart:io` `HttpClient`.** It adds no dependency, but it does not run on the web and has no injectable transport, so tests would need a local server.
- **`http_mock_adapter` or `mocktail` for tests.** Each is one more dev dependency. A fake adapter in a few dozen lines covers the cases and keeps the scripted responses visible in the Testing API.
- **Keep `LocalSessionStore` in `app/` with `flutter_secure_storage` directly.** This would move an adapter the model places in infrastructure into the presentation package. Its tests would also need `flutter test`.

## Consequences

- `pubspec.lock` gains `dio` and its transitive packages.
- `DioException` stays inside `hexa_infrastructure`. The application layer sees only `Result<…, AppFailure>`.
- Request timeouts are a composition-root setting. They are not hidden defaults in the gateway.
- Upgrading to dio 6 will need a review of `DioExceptionType` in `ProblemJsonMapper`, and the mapper tests will catch a renamed or new kind.
- The session store works in pure-Dart tests with an in-memory `ISecretStorage`. The token is only protected on a device once the `app/` adapter exists.
