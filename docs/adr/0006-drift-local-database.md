# ADR-0006 — drift and SQLite for local progress and the pending score queue

- Status: Proposed
- Date: 2026-12-03
- Deciders: Daniel (Role D, proposer and dependency approval); team review in the pull request

## Context

FR-012 keeps each game's record on the device and FR-017 keeps finished scores until they reach the leaderboard. Both must survive an app restart with no network. The application layer already defines the ports: `IProgressRepository` (`load`, `save`) and `IScoreQueue` (`enqueue`, `pending`, `markSent`), used by `SaveProgressUseCase`, `SyncProgressUseCase` and `SyncLeaderboardUseCase` (UC-004, UC-005). The v6.3 class model places `DriftProgressRepository`, `DriftScoreQueue` and `AppDatabase` in `hexa_infrastructure`. The constraints are:

- `hexa_infrastructure` stays pure Dart: CI runs `dart test` there and its architecture test rejects Flutter imports ([ADR-0004](0004-dio-http-client.md)).
- Tests need a database without a device, on Windows and on the Ubuntu CI runner.
- A storage `Exception` must become `AppFailure(unavailable)` while an `Error` propagates, as in `LocalSessionStore` ([ADR-0005](0005-flutter-secure-storage.md)).
- Progress data is opaque JSON produced by each game's `IProgressModel.toJson()`, so a new game must not need a schema change.

## Decision

1. Dependencies:

   | Package | Where | Version |
   | --- | --- | --- |
   | `drift` | `hexa_infrastructure` dependencies | `^2.35.4` |
   | `drift_dev` | `hexa_infrastructure` dev dependencies | `^2.35.3` |
   | `build_runner` | `hexa_infrastructure` dev dependencies | `^2.17.1` |
   | `sqlite3` | `hexa_infrastructure` dev dependencies | `^3.9.2` (already a dependency of drift; the tests use it to keep one in-memory database across a simulated restart) |
   | `drift` | `app/` dependencies | `^2.35.4` (the composition takes a `QueryExecutor`) |
   | `path_provider` | `app/` dependencies | `^2.1.6` (already locked through `flutter_secure_storage`) |
   | `integration_test` (Flutter SDK) | `app/` dev dependencies | SDK (the two-phase restart check on a phone) |

2. SQLite itself comes from `sqlite3` 3.x's build hook, which downloads a prebuilt library from the package's GitHub release and checks its SHA-256. The same mechanism serves `dart test`, `flutter test` and the Android build; no system library and no `sqlite3_flutter_libs` are needed. The release APK carries `libsqlite3.so` for arm64-v8a, armeabi-v7a and x86_64.
3. `AppDatabase` (`hexa_infrastructure/lib/src/persistence/app_database.dart`) takes an injected `QueryExecutor`. Schema version 1 has two tables:
   - `game_progress (game_id TEXT PRIMARY KEY, data TEXT NOT NULL)`: one JSON object per game.
   - `pending_scores (id INTEGER PRIMARY KEY AUTOINCREMENT, game_id, level_id NULL, score, moves, elapsed_us)` with an index on `game_id`. `AUTOINCREMENT` keeps an id from being given to a newer score after its own was sent; the duration is kept in microseconds so it comes back exact.
4. No `level_progress` table, although the class model's `AppDatabase` note lists one. `LevelProgress.toJson()` already puts the completed levels in the game's JSON, so the table would stay empty. The diagram mismatch is flagged to its owner, Sebastián; the diagram is not edited here.
5. `DriftProgressRepository.load` returns `Progress(game, {})` when nothing is stored. Stored text that is not a JSON object, or an object holding a `null`, returns `AppFailure(invalidInput)` (the kind BR-004-5 uses for corrupt progress) and the row is left as it is. `save` replaces the game's row.
6. `DriftScoreQueue.pending` lists a game's scores in the order they finished. `markSent` deletes the given rows; ids that are no longer queued, and an empty list, are accepted.
7. Every adapter method catches only `Exception` (for example `SqliteException`) and returns `unavailable`. An `Error` propagates.
8. In `app/`, `openAppDatabaseFile()` (`lib/platform/app_database_executor.dart`) opens `hexablock.sqlite` in the documents directory with `NativeDatabase.createInBackground`, lazily on the first query. `PersistenceComposition` (`lib/composition/persistence_composition.dart`) builds one `AppDatabase` and one instance of each adapter.
9. The generated `app_database.g.dart` and the schema snapshot `drift_schemas/drift_schema_v1.json` are committed. CI runs no code generation. After a schema change, run `dart run build_runner build` and `dart format` in `hexa_infrastructure`, raise `schemaVersion`, add the step to `migration`, and dump the new version with `dart run drift_dev schema dump lib/src/persistence/app_database.dart drift_schemas/drift_schema_vN.json`, so drift can generate migration tests between versions. A change inside a game's JSON needs no migration: each `IProgressModel.restore` owns its format.

## Limits with the current ports

- **Record saved, score not queued.** `SaveProgressUseCase` saves the progress and then enqueues the score through two ports. Each write is one SQL statement and therefore atomic, and both adapters share one connection, but no adapter can join the two writes in one transaction. If the enqueue fails after the save, the record is correct and one leaderboard entry is lost. Fixing it needs a port change owned by Sebastián, for example an `IUnitOfWork` port in `hexa_application` that drift implements with `db.transaction`. It is a follow-up, not part of this decision.
- **Two saves at once.** The read-modify-write happens in the use case and the JSON is opaque to the adapter, so the adapter cannot keep the higher record by itself. `serializeGameOperation` orders the operations of one store instance per game in one isolate. The app must therefore create one `PersistenceComposition` and give the same `progress` to `SaveProgressUseCase` and `SyncProgressUseCase`. A compare-and-set save would need a version in `Progress`, which is a port change.

## Alternatives considered

- **`drift_flutter`** for the executor. It does the same in a few lines but adds two empty end-of-life packages (`sqlite3_flutter_libs 0.6.0+eol`, `sqlcipher_flutter_libs 0.7.0+eol`); the hand-written executor needs only `path_provider`, which was already locked.
- **`sqlite3` without drift.** No code generation, but hand-written SQL, row mapping and migrations; the class model names drift.
- **`shared_preferences` or a JSON file.** No transactions and no queue semantics; a crash during a write can leave a broken file.
- **Generating drift code in CI.** It would add a `build_runner` step and its time to every run and hide the schema from review.
- **A `level_progress` table.** It would duplicate data the JSON column already holds.

## Consequences

- `pubspec.lock` gains 28 entries: 23 for drift and its code generation (`build`, `build_runner`, `build_daemon`, `dart_style`, `drift`, `drift_dev`, `native_toolchain_c`, `source_gen`, `sqlite3`, `sqlparser` and their dependencies) and 5 from `integration_test` (`integration_test`, `flutter_driver`, `fuchsia_remote_debug_protocol`, `sync_http`, `webdriver`).
- The first `dart test`, `flutter test` or build on a machine downloads the SQLite binary, so CI needs access to github.com.
- The infrastructure tests run against real in-memory SQLite. [The testing rules](../../harness/rules/testing.md#test-doubles-and-isolation) list adapter tests on SQLite as an exception still to be confirmed with the professor.
- The database file can be included in Android backups (`allowBackup` stays at its default, [ADR-0005](0005-flutter-secure-storage.md) decision 4).
- A drift major upgrade needs its migration notes reviewed and the generated code regenerated.
