import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

/// The database file's name in the app's documents directory. On Android it
/// is `/data/data/com.ucab.hexablock/app_flutter/hexablock.sqlite`.
const String appDatabaseFileName = 'hexablock.sqlite';

/// Opens the app database file in the documents directory, with SQLite
/// running in a background isolate (ADR-0006). The file is opened on the
/// first query, so building the composition does no I/O.
QueryExecutor openAppDatabaseFile() => LazyDatabase(() async {
  final directory = await getApplicationDocumentsDirectory();
  return NativeDatabase.createInBackground(
    File('${directory.path}${Platform.pathSeparator}$appDatabaseFileName'),
  );
});
