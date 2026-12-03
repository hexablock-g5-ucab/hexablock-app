import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/composition/persistence_composition.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';

import '../mothers/finished_game_mother.dart';

/// Scenarios on the phone's real database file. Each test is one run of the
/// app: it composes the persistence on the platform executor and closes it
/// at the end, as the app does when it stops.
class PersistenceRestartTestApi {
  PersistenceRestartTestApi() {
    addTearDown(_app.close);
  }

  final PersistenceComposition _app = PersistenceComposition();
  Result<Object, AppFailure>? _result;

  /// Clears what earlier checks left, so the record and the queue hold only
  /// what this check writes.
  Future<PersistenceRestartTestApi> givenTheDeviceHoldsNoLinesProgress() async {
    await _app.progress.save(FinishedGameMother.linesWithoutRecord());
    final pending = await _app.scores.pending(FinishedGameMother.linesGame());
    if (pending case Success(value: final queued) when queued.isNotEmpty) {
      await _app.scores.markSent([for (final q in queued) q.id]);
    }
    return this;
  }

  /// Runs the save a finished game triggers (UC-004 Flow A).
  Future<PersistenceRestartTestApi> whenTheLinesGameFinishes() async {
    final save = SaveProgressUseCase(
      repo: _app.progress,
      catalog: GameCatalog()..register(const HexaLinesModule()),
      scores: _app.scores,
    );
    _result = await save.execute(FinishedGameMother.linesLost());
    return this;
  }

  Future<PersistenceRestartTestApi> whenTheLinesProgressIsLoaded() async {
    _result = await _app.progress.load(FinishedGameMother.linesGame());
    return this;
  }

  Future<PersistenceRestartTestApi> whenThePendingLinesScoresAreListed() async {
    _result = await _app.scores.pending(FinishedGameMother.linesGame());
    return this;
  }

  PersistenceRestartTestApi thenItIsConfirmed() {
    expect(_success<Unit>(), same(Unit.value));
    return this;
  }

  PersistenceRestartTestApi thenTheLinesRecordIsFound() {
    expect(_success<Progress>().data, FinishedGameMother.linesRecordData());
    return this;
  }

  PersistenceRestartTestApi thenOnlyTheFinishedGameIsPending() {
    final pending = _success<List<QueuedScore>>();
    expect(pending, hasLength(1));
    final entry = pending.single.entry;
    expect(entry.score, FinishedGameMother.linesScore());
    expect(entry.moves, FinishedGameMother.linesMoves());
    expect(entry.elapsed, FinishedGameMother.linesElapsed());
    return this;
  }

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }
}
