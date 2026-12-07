# UC-005 — Account, progress synchronisation and leaderboard use cases

| Field | Value |
| --- | --- |
| Primary actor | Player |
| Secondary actor | `IAuthGateway`, `ISessionStore`, `IProgressRepository`, `IProgressGateway`, `IScoreQueue`, `ILeaderboardGateway` |
| Goal | Authenticate players, synchronise monotonic local/server progress, flush pending offline scores to the global leaderboard, and query top scores |
| Status | Approved |
| Linked requirements | FR-015, FR-016, FR-017, NFR-005, NFR-006, NFR-007 |
| Entities | LoginRequest, RegisterRequest, Session, Progress, QueuedScore, ScoreEntry, QueueId, LeaderboardQuery, Leaderboard |

## Scope of this increment

Delivers the five application use cases of PR C-4 in `packages/hexa_application`:
- `LoginUseCase(IAuthGateway auth, ISessionStore session)`
- `RegisterUseCase(IAuthGateway auth)`
- `SyncProgressUseCase(IProgressRepository repo, IProgressGateway gateway)`
- `SyncLeaderboardUseCase(IScoreQueue queue, ILeaderboardGateway gateway)`
- `GetLeaderboardUseCase(ILeaderboardGateway gateway)`

## Main success scenarios

### 1. Sign in (`LoginUseCase`)
1. Validates non-empty password, calls `IAuthGateway.login(request)`.
2. Persists the returned `Session` in `ISessionStore.save(session)`.
3. Returns `Success(session)`.

### 2. Register (`RegisterUseCase`)
1. Validates non-empty password and non-blank `displayName`.
2. Calls `IAuthGateway.register(request)` and returns `Success(Unit.value)` without touching `ISessionStore`.

### 3. Synchronise progress (`SyncProgressUseCase`)
1. Validates non-blank `GameId`.
2. Loads local `Progress` from `IProgressRepository.load(game)`.
3. Sends it to `IProgressGateway.sync(local)` (`PUT /progress/{gameId}`).
4. Writes the server's merged `Progress` back to `IProgressRepository.save(merged)` and returns `Success(merged)`.
5. For each game, the app shares a repository instance across match saves and sync. The use cases serialize operations on that instance so a match finishing during sync records its result against the merged progress.

### 4. Synchronise leaderboard outbox (`SyncLeaderboardUseCase`)
1. Validates non-blank `GameId` and reads `IScoreQueue.pending(game)`.
2. If the queue has no pending entries for `game`, returns `Success(Unit.value)` immediately without calling `ILeaderboardGateway`.
3. Submits each `QueuedScore.entry` in order and removes its ID through `IScoreQueue.markSent` after acceptance or a permanent invalid-input rejection.
4. Returns `Success(Unit.value)` once the batch is drained. A failed local acknowledgement stops the batch.

The app retries pending scores on startup and resume, and after a successful sign-in or local match save. Match completion and sign-in do not wait for leaderboard upload.

### 5. Query leaderboard (`GetLeaderboardUseCase`)
1. Validates non-blank `LeaderboardQuery.gameId` (and non-blank `levelId` when `Some`).
2. Delegates to `ILeaderboardGateway.top(query)` and returns `Result<Leaderboard, AppFailure>`.

## Alternative flows and business rules

- **BR-005-1 — Failed sign-in or storage write:** If `IAuthGateway.login` fails (e.g. `401` → `unauthorized`), `ISessionStore.save` is never called. If `ISessionStore.save` fails (`unavailable`), `LoginUseCase` returns that `Failure`.
- **BR-005-2 — Input guards:** Empty passwords (`LoginRequest`, `RegisterRequest`) or blank `displayName` (`RegisterRequest`) return `Failure(FailureKind.invalidInput)` before any network call. Blank `GameId` (or blank `LevelId` inside `Some`) in `SyncProgressUseCase`, `SyncLeaderboardUseCase` or `GetLeaderboardUseCase` returns `Failure(FailureKind.invalidInput)` before calling ports.
- **BR-005-3 — Local progress safety on sync failure:** If `IProgressGateway.sync` fails (`unauthorized`, `unavailable`, etc.), `IProgressRepository.save` is not called and local progress remains intact.
- **BR-005-4 - Partial batch acknowledgement:** A score rejected as invalid input is removed locally and the batch continues. Other gateway failures leave that entry and subsequent entries pending. A local acknowledgement failure stops the batch and is returned to the caller. The server may already have accepted that entry. Safe automatic retries after ambiguous delivery or acknowledgement failures require server-side idempotency, which is pending.

## Resolved design decisions (presentation)

- **Leaderboard composition:** `LeaderboardComposition` sits beside `AppProviders` and takes an `ILeaderboardGateway`, the games to show and an `ILogger`. It builds its own `GetLeaderboardUseCase`, which is stateless, wrapped in `LoggingUseCase`. Its `buildScreen` fits `AppProviders.leaderboardScreenBuilder`.
- **Games and levels (flow 5):** the screen shows one tab per game, in the order the composition gives, and opens on the first. A game played in levels shows a level picker. Its first level is selected when the game opens and again after every game switch. The level ids come from whoever builds the composition; the screen and the view model hold none. Only a game with levels sends `levelId`. If the server still rejects a level (`400`, BR-102-10 of the API), the screen shows the generic error.
- **Rows:** in the server's order, with rank = position + 1. This holds because API ranks start at 1, no two rows share a rank and the list is cut from the top. At most 50 rows, the gateway's fixed `limit`.
- **States:** loading, loaded, empty (nobody has scored on that board) and failed. `unavailable` shows a no-connection message; every other `FailureKind` shows a generic one. Retry asks for the same board again. While a board is loading, a second request for it is ignored. An answer for a board that is no longer selected is discarded. A defect inside the use case leaves the loading state as the generic error and propagates.
- **Not done:** the signed-in player's row is not highlighted, because neither `Session` nor the rows carry a player identity. The screen never sends pending scores; flushing stays with the sync triggers (BR-005-4).
- **Texts (FR-014):** the leaderboard keys use the `common_leaderboard*` prefix that the l10n catalog rules allow. The title reuses `common_leaderboardTitle` with the same English and Spanish texts as the Home leaderboard button, so both changes add the same ARB line.
- **Follow-up:** take the level ids from `ILevelSource` (`LoadLevelsUseCase`, `RemoteLevelSource`) once one is wired.
