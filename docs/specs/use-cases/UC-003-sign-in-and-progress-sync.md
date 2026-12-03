# UC-003 — Sign in and synchronise progress

| Field | Value |
| --- | --- |
| Primary actor | Player |
| Secondary actor | HexaBlock API (`hexablock-api`) |
| Goal | The player's account keeps their progress on the server and on every device they sign in from |
| Status | Approved |
| Linked requirements | FR-015, FR-016, NFR-005, NFR-007 |
| Entities | Session, LoginRequest, RegisterRequest, EmailAddress, Progress, AppFailure |

## Scope of this increment

This increment delivers the ports and adapters that the use cases call. The ports are `IAuthGateway`, `ISessionStore` and `IProgressGateway` in `hexa_application`. The adapters are `DioApiGateway`, `ProblemJsonMapper` and `LocalSessionStore` in `hexa_infrastructure`. `LoginUseCase`, `RegisterUseCase`, `SyncProgressUseCase` and the screens are a separate increment with a different owner. The steps below say which side does what.

## API endpoints

| Operation | Request | Success |
| --- | --- | --- |
| Register | `POST /auth/register` `{email, password, displayName}` | `201` with the profile; the client keeps nothing from it |
| Log in | `POST /auth/login` `{email, password}` | `200` `{accessToken}` |
| Synchronise | `PUT /progress/{gameId}` with `Authorization: Bearer <token>` and `{bestScore, data?, levels?}` | `200` `{gameId, bestScore, data, levels}`, the merged progress |

The server merges progress monotonically: the best score takes the maximum and completed levels take the union. Every error is `application/problem+json` (RFC 9457) with `type`, `title`, `status`, `detail` and `instance`. The server rejects unknown body keys.

## Preconditions

- The app was composed with the API base URL and an HTTP client. Neither is hardcoded in the gateway.
- For synchronisation, the variant has progress data produced by its `IProgressModel.toJson()`.

## Main success scenario

1. The player enters an email address and a password and asks to sign in.
2. The system sends the credentials to `POST /auth/login`.
3. The API accepts them and returns an access token.
4. The system stores the session (the access token) on the device.
5. The player finishes a game. The variant's progress model records it.
6. The system sends that game's progress to `PUT /progress/{gameId}` with the stored token.
7. The API merges it with the stored progress and returns the merged result.
8. The system hands the merged progress back to the variant's progress model, so a better score from another device now shows here.

## Alternative flows

- **A1 (before step 1), register:** the player enters an email address, a password and a display name. The system sends them to `POST /auth/register`. On `201` the account exists and the player signs in through the main scenario; registering stores no session. On `409` the email is already registered: `conflict`.
- **A2 (step 3), wrong credentials:** the API answers `401`. The result is `unauthorized` and no session is stored.
- **A3 (step 2 or 6), invalid input:** the API answers `400` (for example a password over 72 bytes or an unknown `gameId`). The result is `invalidInput`.
- **A4 (step 1), app restart:** the system reads the stored session. If one is stored, the player stays signed in. If none is stored, the player is signed out.
- **A5 (step 6), signed out:** no session is stored. Synchronisation fails with `unauthorized` and nothing is sent.
- **A6 (step 6), token rejected:** the token is expired or invalid and the API answers `401`. The result is `unauthorized`.
- **A7 (steps 2–7), server or network not reachable:** a timeout, no connection, a `5xx` or a `429` gives `unavailable`. The local progress is unchanged and can be sent later.
- **A8 (steps 3 or 7), unexpected answer:** a success status with a body of the wrong shape (for example a captive-portal page) gives `unavailable`.
- **A9 (step 6), endpoint not offered:** a server without the endpoint answers `404`, `405` or `501`. The result is `unsupported`.
- **A10 (step 4 or A4), device storage fails:** reading, writing or clearing the session fails. The result is `unavailable`.
- **A11 (step 6), sign out:** the player signs out. The system clears the stored session; the next synchronisation follows A5.

## Postconditions

- Success: a stored session after sign-in; after synchronisation, the server and the device both hold the merged progress.
- Failure: a typed `AppFailure` with its `FailureKind`; no session is stored by a failed sign-in, and local progress is never lost by a failed synchronisation.

## Business rules

- **BR-003-1 — Session kept.** A successful sign-in stores the access token. Reading the store returns it until it is cleared. An empty store, or an empty stored value, reads as no session (`None`).
- **BR-003-2 — Token only where needed.** Synchronisation sends `Authorization: Bearer <token>` from the session store. Register and sign-in send no `Authorization` header.
- **BR-003-3 — Progress to the API.** `Progress.data` holds exactly what `IProgressModel.toJson()` produced. `bestScore` moves to the top-level `bestScore`. When `bestScore` is absent, the system sends `0`, which is safe because the server keeps the maximum. When it is not an integer or is negative, the result is `invalidInput` and nothing is sent. A `levels` entry is sent as the top-level `levels`. Every other key goes in `data`.
- **BR-003-4 — Progress from the API.** The merged response becomes `Progress(gameId, {...data, bestScore, levels})`. It includes `levels` only when the list is not empty. For Lines and Merge this gives `{bestScore: N}`, which `HighScoreProgress.restore` reads. A response whose `gameId` differs from the one sent is an unexpected answer (A8).
- **BR-003-5 — Failure kinds.** The HTTP status decides the kind; the body never changes it, whether it is problem+json, another format or empty.

  | Case | Kind |
  | --- | --- |
  | `400`, `413`, `415`, `422`, any other `4xx` not listed | `invalidInput` |
  | `401`, `403` | `unauthorized` |
  | `409` | `conflict` |
  | `404`, `405`, `501` | `unsupported` |
  | `408`, `429`, any `5xx`, a `3xx` | `unavailable` |
  | Connection, send or receive timeout | `unavailable` |
  | No connection, bad certificate, cancelled or unknown transport error | `unavailable` |
  | Success status with a body of the wrong shape | `unavailable` |

- **BR-003-6 — No credentials in diagnostics.** The text form of a sign-in or register request never shows the password. The access token never appears in the text form of a `Session`, like the password in the requests. The problem `detail` is not carried in `AppFailure`, because it can repeat what the player sent.
- **BR-003-7 — Email address.** An email address is rejected when it is blank, contains whitespace, does not have exactly one `@` with text on both sides, or is longer than 254 characters.
- **BR-003-8 — Server address.** The base URL is injected. A path prefix in it (for example `/v1`) is kept in every request.
- **BR-003-9 — Unexpected errors propagate.** Only HTTP-client errors become an `AppFailure`. Any other exception is a defect and propagates to the logging aspect.

## Acceptance checks

Automated tests with a fake HTTP client adapter and in-memory storage, with no real network:

- Main flow: sign-in returns the session from `200`; synchronisation sends the token, the mapped body and the path `/progress/{gameId}`, and returns the mapped merged progress.
- Boundaries: a base URL with a path prefix; absent and invalid `bestScore`; empty and non-empty `levels`; an empty stored token.
- Failures: one test per row of the BR-003-5 table, plus A5 and A10 with no request sent.
- Architecture: `hexa_infrastructure/lib` imports no Flutter; `hexa_application/lib` imports only `hexa_engine` and `meta`.

## Differences from the v6.3 class model

The diagram is not edited in this increment.

1. `DioApiGateway` also takes the base URL and a `ProblemJsonMapper`. It implements `IAuthGateway` and `IProgressGateway`; `submit` and `top` (`ILeaderboardGateway`) come in a later increment.
2. `LocalSessionStore` stores the token through `ISecretStorage`, an infrastructure interface not in the model. `hexa_infrastructure` stays pure Dart, and `app/` will implement it with platform secure storage.
3. `LoginRequest` and `RegisterRequest` hide the password in their text form, and `EmailAddress` validates its value (BR-003-6, BR-003-7).

## Resolved design decisions (application layer)

- **401 on synchronisation (`A5`/`A6`):** Neither the gateway nor `SyncProgressUseCase` clears the stored session automatically; `SyncProgressUseCase` propagates `Failure(FailureKind.unauthorized)` so the presentation layer decides when to prompt re-authentication.
- **When synchronisation runs:** Triggered after a finished match (following `SaveProgressUseCase`) and when the player signs in; local progress stays intact offline and merges monotonically when connectivity returns.
- **`LevelProgress` wire shape:** Passed through `Progress.data` untouched by `SyncProgressUseCase` and validated by `ProgressWire` / server schema.
- **Registration (`A1`):** `RegisterUseCase` delegates to `IAuthGateway.register` and returns `Result<Unit, AppFailure>` without storing a session.
