# UC-004 — Save finished game progress and load variant levels

| Field | Value |
| --- | --- |
| Primary actor | Player |
| Secondary actor | Local progress store (`IProgressRepository`), pending score queue (`IScoreQueue`), level source (`ILevelSource`) |
| Goal | Persist monotonic variant progress and queue completed scores locally offline, and load playable level setups for level-based modes |
| Status | Approved |
| Linked requirements | FR-002, FR-004, FR-005, FR-007, FR-012, FR-017, FR-018, NFR-005, NFR-007 |
| Entities | GameResult, Progress, QueueId, ScoreEntry, QueuedScore, LeaderboardQuery, LeaderboardEntry, Leaderboard, GameSetup |

## Scope of this increment

Delivers the pure-Dart application ports, value types and use cases in `packages/hexa_application`:
- **Ports & DTOs:** `IProgressRepository`, `ILevelSource`, `IScoreQueue` (`QueueId`, `ScoreEntry`, `QueuedScore`), and `ILeaderboardGateway` (`LeaderboardQuery`, `LeaderboardEntry`, `Leaderboard`).
- **Use cases:** `SaveProgressUseCase` and `LoadLevelsUseCase`.
- Concrete adapters (`DriftProgressRepository`, `DriftScoreQueue`, `DioApiGateway` leaderboard endpoints, `AssetLevelSource`, `RemoteLevelSource`, `FallbackLevelSource`) belong to `hexa_infrastructure` in sibling increments.

## Preconditions

- Every playable variant is registered in `GameCatalog` with its `IProgressModel` factory (`createProgressModel()`).
- A game session has reached a terminal or recordable `GameOutcome` (`victory` or `defeat`) before `SaveProgressUseCase` is called.

## Main success scenarios

### Flow A — Save finished game progress (`SaveProgressUseCase`)
1. The player finishes a game, producing a `GameResult(gameId, score, outcome, levelId, moves, elapsed)`.
2. `SaveProgressUseCase` looks up the variant's `GameModule` in `GameCatalog` and obtains a fresh `IProgressModel`.
3. The use case loads any previously stored `Progress` for `gameId` from `IProgressRepository` and restores it into the `IProgressModel` when non-empty.
4. The use case records the `GameResult` on the `IProgressModel`.
5. When the model reports `changed == true` (for example a higher `bestScore` in Lines/Merge or a newly completed level in Sort), the use case saves `Progress(gameId, model.toJson())` to `IProgressRepository`.
6. The use case enqueues `ScoreEntry(gameId, levelId, score, moves, elapsed)` into `IScoreQueue` so offline and signed-in games alike can be submitted later by `SyncLeaderboardUseCase`.
7. The use case returns `Success(Unit.value)`.

### Flow B — Load variant levels (`LoadLevelsUseCase`)
1. The player opens level selection for a level-based variant (`GameId('hexa-sort')`).
2. `LoadLevelsUseCase` requests `levels(gameId)` from `ILevelSource`.
3. The use case returns an unmodifiable list of validated `GameSetup` instances.

## Alternative flows and business rules

- **A1 — Ongoing game rejected (`BR-004-1`):** If `GameResult.outcome == GameOutcome.ongoing`, `SaveProgressUseCase` returns `Failure(FailureKind.invalidInput)` without writing to `IProgressRepository` or `IScoreQueue`.
- **A2 — Unregistered game rejected (`BR-004-2`):** If `GameCatalog.byId(result.gameId)` returns `None`, `SaveProgressUseCase` returns `Failure(FailureKind.invalidInput)` without calling `IProgressRepository` or `IScoreQueue`.
- **A3 — Lower or equal score preserves record (`BR-004-3`):** When `model.record(result).changed` is `false`, `IProgressRepository.save` is skipped (preserving the stored record without redundant writes), while `IScoreQueue.enqueue` still records the finished match entry.
- **A4 — First finished game on clean install (`BR-004-4`):** When `IProgressRepository.load` returns `Progress(gameId, {})` (no prior record stored), `SaveProgressUseCase` skips `model.restore` on empty data, records the first result against the default `IProgressModel`, and saves when `changed == true`.
- **A5 — Corrupted stored progress (`BR-004-5`):** If `model.restore(stored.data)` throws `FormatException`, `SaveProgressUseCase` returns `Failure(FailureKind.invalidInput)` without overwriting storage or queueing the score.
- **A6 — Repository or queue failure (`BR-004-6`):** If `IProgressRepository.load`, `IProgressRepository.save`, or `IScoreQueue.enqueue` returns `Failure(error)`, `SaveProgressUseCase` propagates that `Failure` immediately.
- **A7 — Blank game id or unavailable level source (`BR-004-7`):** `LoadLevelsUseCase` rejects an empty/blank `GameId` with `Failure(FailureKind.invalidInput)` before querying `ILevelSource`, and propagates any `Failure` returned by `ILevelSource.levels`.
- **BR-004-8 — Value invariants:** `ScoreEntry` rejects negative `moves` or negative `elapsed` with `ArgumentError`, matching `GameResult`. `Leaderboard` copies `entries` into an unmodifiable list.
