import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:sqlite3/sqlite3.dart';

/// The device's SQLite file, held in memory. It outlives every
/// [AppDatabase] opened on it, so each [run] behaves like a new start of
/// the app on the same device.
final class InMemoryDeviceDatabase {
  final Database _device = sqlite3.openInMemory();

  /// Opens the app database on the device, runs [operation] and closes it
  /// again, as one run of the app does.
  Future<T> run<T>(Future<T> Function(AppDatabase database) operation) async {
    final database = AppDatabase(
      NativeDatabase.opened(_device, closeUnderlyingOnClose: false),
    );
    try {
      return await operation(database);
    } finally {
      await database.close();
    }
  }

  /// Opens the app once, so its tables exist on the device.
  Future<void> install() =>
      run((database) => database.customSelect('SELECT 1').get());

  /// Writes a progress row as another program, or a damaged file, would.
  void storeRawProgress(String gameId, String data) => _device.execute(
    'INSERT INTO game_progress (game_id, data) VALUES (?, ?)',
    [gameId, data],
  );

  /// Removes [table], so every later statement on it fails in SQLite with
  /// a `SqliteException`, as a damaged or unreadable file does.
  void breakTable(String table) => _device.execute('DROP TABLE $table');
}

/// An executor whose opening breaks with an [Error]: a defect in the
/// adapter, not a failure of the device.
QueryExecutor defectiveExecutor() => LazyDatabase(
  () async => throw StateError('defect in the database adapter'),
);
