import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// One row per game: the JSON that the game's `IProgressModel.toJson()`
/// produced (FR-012). Level progress lives inside it, so there is no
/// separate level table (ADR-0006).
@DataClassName('StoredProgress')
class GameProgress extends Table {
  TextColumn get gameId => text()();

  /// A JSON object.
  TextColumn get data => text()();

  @override
  Set<Column<Object>> get primaryKey => {gameId};
}

/// Finished games waiting to be sent to the leaderboard (FR-017).
///
/// `id` is `AUTOINCREMENT`, so an id is never given again after its score
/// was sent and removed.
@DataClassName('PendingScore')
@TableIndex(name: 'pending_scores_by_game', columns: {#gameId})
class PendingScores extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get gameId => text()();

  TextColumn get levelId => text().nullable()();

  IntColumn get score => integer()();

  IntColumn get moves => integer()();

  /// The game's duration in microseconds, so a [Duration] comes back exact.
  IntColumn get elapsedUs => integer()();
}

/// The app's local SQLite database (ADR-0006). The executor is injected:
/// the app passes the platform file, tests an in-memory database.
@DriftDatabase(tables: [GameProgress, PendingScores])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Raise it with every schema change and add the step to [migration];
  /// `drift_schemas/` keeps each version for the migration tests.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
