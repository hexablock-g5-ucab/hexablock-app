import 'package:drift/drift.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

import '../platform/app_database_executor.dart';

/// Builds the local persistence of UC-004 and UC-005 for the composition
/// root: one `AppDatabase` with the progress store and the pending score
/// queue on it (FR-012, FR-017, ADR-0006).
///
/// Create it once per app. Match saves and progress sync must share
/// [progress], because `serializeGameOperation` orders the operations of one
/// store instance; two instances could leave the lower record.
final class PersistenceComposition {
  /// [executor] replaces the database file in the documents directory;
  /// `null` keeps it.
  factory PersistenceComposition({QueryExecutor? executor}) {
    final database = AppDatabase(executor ?? openAppDatabaseFile());
    return PersistenceComposition._(
      database,
      DriftProgressRepository(database),
      DriftScoreQueue(database),
    );
  }

  const PersistenceComposition._(this._database, this.progress, this.scores);

  final AppDatabase _database;

  final IProgressRepository progress;

  final IScoreQueue scores;

  /// Closes the database, for example when the app stops.
  Future<void> close() => _database.close();
}
