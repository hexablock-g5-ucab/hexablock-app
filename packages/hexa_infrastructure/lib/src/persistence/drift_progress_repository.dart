import 'dart:convert';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'app_database.dart';

/// Keeps each game's progress on the device as one JSON row (UC-004,
/// FR-012, ADR-0006).
///
/// A storage [Exception] becomes `unavailable` (BR-004-6). Stored text that
/// is not a JSON object becomes `invalidInput` (BR-004-5) and the row is
/// left as it is. An [Error] is a defect and propagates.
final class DriftProgressRepository implements IProgressRepository {
  const DriftProgressRepository(this._db);

  static const Failure<Never, AppFailure> _unavailable = Failure(
    AppFailure(FailureKind.unavailable),
  );

  static const Failure<Never, AppFailure> _corrupt = Failure(
    AppFailure(FailureKind.invalidInput),
  );

  final AppDatabase _db;

  /// Returns `Progress(game, {})` when nothing is stored for [game] (A4).
  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async {
    final StoredProgress? row;
    try {
      row = await (_db.select(
        _db.gameProgress,
      )..where((t) => t.gameId.equals(game.value))).getSingleOrNull();
    } on Exception {
      return _unavailable;
    }

    if (row == null) {
      return Success(Progress(gameId: game, data: const <String, Object>{}));
    }
    final data = _decode(row.data);
    if (data == null) return _corrupt;
    return Success(Progress(gameId: game, data: data));
  }

  /// Replaces the stored progress of `p.gameId`.
  @override
  Future<Result<Unit, AppFailure>> save(Progress p) async {
    final row = GameProgressCompanion.insert(
      gameId: p.gameId.value,
      data: jsonEncode(p.data),
    );
    try {
      await _db.into(_db.gameProgress).insertOnConflictUpdate(row);
      return const Success(Unit.value);
    } on Exception {
      return _unavailable;
    }
  }

  /// The stored JSON object, or `null` when [text] is not one.
  static Map<String, Object>? _decode(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, Object?>) return null;

    final data = <String, Object>{};
    for (final MapEntry(:key, :value) in decoded.entries) {
      if (value == null) return null;
      data[key] = value;
    }
    return data;
  }
}
