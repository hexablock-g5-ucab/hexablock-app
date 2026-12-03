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

### 4. Synchronise leaderboard outbox (`SyncLeaderboardUseCase`)
1. Validates non-blank `GameId` and reads `IScoreQueue.pending(game)`.
2. If the queue has no pending entries for `game`, returns `Success(Unit.value)` immediately without calling `ILeaderboardGateway`.
3. Submits each `QueuedScore.entry` in order through `ILeaderboardGateway.submit`.
4. Marks every successfully submitted `QueueId` via `IScoreQueue.markSent(sentIds)` before returning `Success(Unit.value)` (or before propagating a mid-batch gateway failure so already-accepted entries are never duplicated).

### 5. Query leaderboard (`GetLeaderboardUseCase`)
1. Validates non-blank `LeaderboardQuery.gameId` (and non-blank `levelId` when `Some`).
2. Delegates to `ILeaderboardGateway.top(query)` and returns `Result<Leaderboard, AppFailure>`.

## Alternative flows and business rules

- **BR-005-1 — Failed sign-in or storage write:** If `IAuthGateway.login` fails (e.g. `401` → `unauthorized`), `ISessionStore.save` is never called. If `ISessionStore.save` fails (`unavailable`), `LoginUseCase` returns that `Failure`.
- **BR-005-2 — Input guards:** Empty passwords (`LoginRequest`, `RegisterRequest`) or blank `displayName` (`RegisterRequest`) return `Failure(FailureKind.invalidInput)` before any network call. Blank `GameId` (or blank `LevelId` inside `Some`) in `SyncProgressUseCase`, `SyncLeaderboardUseCase` or `GetLeaderboardUseCase` returns `Failure(FailureKind.invalidInput)` before calling ports.
- **BR-005-3 — Local progress safety on sync failure:** If `IProgressGateway.sync` fails (`unauthorized`, `unavailable`, etc.), `IProgressRepository.save` is not called and local progress remains intact.
- **BR-005-4 — Partial batch acknowledgment (`SyncLeaderboardUseCase`):** If entry 1 succeeds and entry 2 fails with `unavailable`, `IScoreQueue.markSent([id1])` is called before returning `Failure(unavailable)`, leaving only `[id2, ...]` pending for the next retry.
