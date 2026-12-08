# UC-003 — Sign in and synchronise progress

| Field | Value |
| --- | --- |
| Primary actor | Player |
| Secondary actor | HexaBlock API (`hexablock-api`) |
| Goal | The player's account keeps their progress on the server and on every device they sign in from |
| Status | Approved |
| Linked requirements | FR-015, FR-016, FR-017, FR-018, NFR-005, NFR-007 |
| Entities | Session, LoginRequest, RegisterRequest, EmailAddress, Progress, ScoreEntry, LeaderboardQuery, Leaderboard, GameSetup, AppFailure |

## Scope of this increment

This increment delivers the ports and adapters that the use cases call. The ports are `IAuthGateway`, `ISessionStore` and `IProgressGateway` in `hexa_application`. The adapters are `DioApiGateway`, `ProblemJsonMapper` and `LocalSessionStore` in `hexa_infrastructure`. `LoginUseCase`, `RegisterUseCase`, `SyncProgressUseCase` and the screens are a separate increment with a different owner. The steps below say which side does what.

Amendment (P07-d, 2026-12-03): `DioApiGateway` also implements `ILeaderboardGateway` (FR-017), and `RemoteLevelSource` implements `ILevelSource` over the API (FR-018); the ports and their use cases (UC-004, UC-005) are unchanged. Level completions now travel in the API's `levels` field (BR-003-12), which fixes completions lost when a second device synced a shorter list, and a fresh install of a level game whose first win failed after a sync.

## API endpoints

| Operation | Request | Success |
| --- | --- | --- |
| Register | `POST /auth/register` `{email, password, displayName}` | `201` with the profile; the client keeps nothing from it |
| Log in | `POST /auth/login` `{email, password}` | `200` `{accessToken}` |
| Synchronise | `PUT /progress/{gameId}` with `Authorization: Bearer <token>` and `{bestScore, data?, levels?}` | `200` `{gameId, bestScore, data, levels}`, the merged progress |
| Submit a score | `POST /games/{gameId}/scores` with `Authorization: Bearer <token>` and `{score, moves, elapsedMs, levelId?}` | `201` with the stored score `{gameId, levelId, score, moves, elapsedMs, createdAt}`, no id |
| Read the leaderboard | `GET /games/{gameId}/leaderboard?levelId=&limit=`, public | `200` `[{rank, displayName, score, moves, elapsedMs, createdAt}]`, best first |
| Read the levels | `GET /games/{gameId}/levels`, public | `200` level envelopes (`schemas/level.schema.json`) ordered by `order`, then `levelId`; `400` for a game without levels |

The server merges progress monotonically: the best score takes the maximum and completed levels take the union. Each entry of `levels` is `{levelId, bestScore, completedAt?, data?}`: `bestScore` is required, the per-level best takes the maximum, and a level counts as completed only with a `completedAt`, of which the earliest is kept. `data` is replaced by non-empty incoming data, so a list kept inside it is not merged. The leaderboard `limit` is an integer from 1 to 100 (default 50); scores, moves and times are 32-bit integers. Every error is `application/problem+json` (RFC 9457) with `type`, `title`, `status`, `detail` and `instance`. The server rejects unknown body keys.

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
- **BR-003-3 — Progress to the API.** `Progress.data` holds exactly what `IProgressModel.toJson()` produced. `bestScore` moves to the top-level `bestScore`. When `bestScore` is absent, the system sends `0`, which is safe because the server keeps the maximum. When it is not an integer or is negative, the result is `invalidInput` and nothing is sent. A `levels` entry is sent as the top-level `levels`. Every other key goes in `data`. For a level game, the `completed` list follows BR-003-12 instead.
- **BR-003-4 — Progress from the API.** The merged response becomes `Progress(gameId, {...data, bestScore, levels})`. It includes `levels` only when the list is not empty. For Lines and Merge this gives `{bestScore: N}`, which `HighScoreProgress.restore` reads. A response whose `gameId` differs from the one sent is an unexpected answer (A8). For a level game, the levels become `completed` (BR-003-12).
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
- **BR-003-10 — Leaderboard.** Submitting sends `{score, moves, elapsedMs}` with the stored token (BR-003-2), the time in whole milliseconds and `levelId` only for a game played on a level. It succeeds only when the answer is an object whose `gameId` is the game sent; any other success answer, such as a page in front of the API, is `unavailable`, so the score stays pending. Reading sends no token and asks for `limit=50`, plus `levelId` when the query names one; the gateway refuses at construction a limit outside 1 to 100 with an `ArgumentError`. The rows keep the server's order and become `(displayName, score)`; an empty list is an empty leaderboard, and a body that is not a list, or a row without a string `displayName` or a whole `score` of at least 0, is `unavailable`.
- **BR-003-11 — Remote levels.** Reading sends no token. A game whose module in `GameCatalog` has no `levelParser` gives `unsupported` with no request. Each item must be a JSON object with no `null`, `schemaVersion` 1, the requested `gameId` and a non-blank `levelId`; the whole envelope then goes to the game's `ILevelParser`, which owns the board, the order and the spec. The setups keep the server's order. One item that fails either check, or a body that is not a list, fails the whole list with `unavailable`: a list with a gap would shift the unlock order.
- **BR-003-12 — Level completions.** For a level game (`hexa-sort` by default), the `completed` list that `LevelProgress.toJson()` saves leaves `data` and is sent as `levels`, one `{levelId, bestScore: 0, completedAt}` per level, with the sync time in UTC as `completedAt` (the server keeps the earliest, so it means "completed no later than the first sync"). No completed level sends no `levels` key. A `completed` value that is not a list of non-blank ids is `invalidInput` and nothing is sent. From the response, the levels with a `completedAt` become `completed`, in the server's order and present even when empty, so `LevelProgress.restore` always finds it; a level without a string `levelId`, a completed level with a blank id, or a `completedAt` that is not a date is `unavailable`. A `completed` key left in the server's `data` is replaced by this list.

## Acceptance checks

Automated tests with a fake HTTP client adapter and in-memory storage, with no real network:

- Main flow: sign-in returns the session from `200`; synchronisation sends the token, the mapped body and the path `/progress/{gameId}`, and returns the mapped merged progress.
- Boundaries: a base URL with a path prefix; absent and invalid `bestScore`; empty and non-empty `levels`; an empty stored token.
- Failures: one test per row of the BR-003-5 table, plus A5 and A10 with no request sent.
- Leaderboard and levels (BR-003-10, BR-003-11): the submit and read requests, an empty leaderboard, the limit boundaries 1, 100, 0 and 101, a page answering a submission, each broken identity field of a level and a parser refusal failing the whole list.
- Level completions (BR-003-12): a completion sent with a fixed clock, a local clock still sent as UTC, a level completed on another device kept, the fresh-install body and response, and the merged data restored by `LevelProgress`.
- Session status and sign out (A4, A10, A11): a stored session reads as signed in and none as signed out. Sign out clears the store, and succeeds with nothing stored. A read or clear failure is `unavailable`, and a failed clear keeps the session. From Home, the profile opens the account view with a session and the form without one. Sign out returns to Home, and the profile then offers the form.
- Architecture: `hexa_infrastructure/lib` imports no Flutter; `hexa_application/lib` imports only `hexa_engine` and `meta`.

## Differences from the v6.3 class model

The diagram is not edited in this increment.

1. `DioApiGateway` also takes the base URL and a `ProblemJsonMapper`. It implements `IAuthGateway`, `IProgressGateway` and, since P07-d, `ILeaderboardGateway`. It also takes `leaderboardLimit` (default 50), `levelGames` (default `hexa-sort`) and `now` (default `DateTime.now`).
2. `LocalSessionStore` stores the token through `ISecretStorage`, an infrastructure interface not in the model. `hexa_infrastructure` stays pure Dart, and `app/` will implement it with platform secure storage.
3. `LoginRequest` and `RegisterRequest` hide the password in their text form, and `EmailAddress` validates its value (BR-003-6, BR-003-7).
4. `ApiClient`, an internal class of `hexa_infrastructure` not in the model, sends the requests of `DioApiGateway` and `RemoteLevelSource`. `RemoteLevelSource` also takes the `Dio` instance, the base URL and a `ProblemJsonMapper` besides the model's `GameCatalog`.
5. `HasSessionUseCase` (`UseCase<Unit, bool>`) and `SignOutUseCase` (`UseCase<Unit, Unit>`) are not in the model. They are the only way the presentation layer reads or clears `ISessionStore` (P09-d, A4 and A11).

## Resolved design decisions (application layer)

- **401 on synchronisation (`A5`/`A6`):** Neither the gateway nor `SyncProgressUseCase` clears the stored session automatically; `SyncProgressUseCase` propagates `Failure(FailureKind.unauthorized)` so the presentation layer decides when to prompt re-authentication.
- **Planned sync triggers for app integration:** After saving a finished match and after sign-in. The application use case is callable independently of those UI flows.
- **`LevelProgress` wire shape:** Passed through `Progress.data` untouched by `SyncProgressUseCase`; `ProgressWire` moves `completed` to and from the API's `levels` (BR-003-12) and the server schema validates it.
- **Registration (`A1`):** `RegisterUseCase` delegates to `IAuthGateway.register` and returns `Result<Unit, AppFailure>` without storing a session.
- **Session status and sign out (`A4`, `A11`, P09-d):** `HasSessionUseCase` maps the stored session to `true` and none to `false`. `SignOutUseCase` calls `ISessionStore.clear()`, and signing out with nothing stored succeeds. Both pass a store failure through as `unavailable` (A10). Sign out leaves pending scores queued; they are sent after the next sign-in. No port changed.

## Resolved design decisions (presentation)

- **Sync after sign-in:** `SignInViewModel` runs `SyncProgressUseCase` once per game after `LoginUseCase` succeeds. A sync failure keeps the local progress (A7) and does not undo the sign-in. After a `401` on a later synchronisation (A6), the caller opens `SignInScreen` with `AuthNotice.sessionExpired`.
- **Field and form errors:** input is checked before sending: the email against BR-003-7, a password of at most 72 UTF-8 bytes (and at least 8 characters on register), a trimmed display name of 1 to 50 characters, and a matching confirmation on register. These errors and `conflict` (A1) show under their field; `unauthorized` (A2), `invalidInput` (A3), `unavailable` (A7) and `unsupported` (A9) show in one form banner. The email is trimmed; the password never is.
- **Register returns to sign-in (A1):** `SignInScreen` is the single entry point and opens `RegisterScreen`. A created account returns to sign-in with the email filled in and an account-created notice; registering stores no session. The notice replaces every earlier field and form error, so no old "Wrong email or password" shows under it (fixed in P09-d).
- **Profile route and sign out (A4, A11, P09-d):** Home's profile button opens `AccountScreen`, driven by `AccountViewModel` through `HasSessionUseCase` and `SignOutUseCase`. With a session it shows the account view: "Signed in" and a "Sign out" button. It shows no player name, because `Session` holds only the token and the JWT carries no name. Without a session it shows `SignInScreen` as before. A session the device cannot read (A10) also shows the form, so the player can sign in again. A successful sign out returns to Home. A failed one keeps the account view with an error banner, and the session stays stored. The button is disabled while sign out is pending.
