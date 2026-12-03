import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/composition/persistence_composition.dart';

import '../mothers/progress_mother.dart';
import '../mothers/score_entry_mother.dart';

/// Scenarios for the persistence the composition root builds. The database
/// runs in memory, so no file is written; one composition is one run of the
/// app.
class PersistenceCompositionTestApi {
  PersistenceCompositionTestApi() {
    addTearDown(_app.close);
  }

  final PersistenceComposition _app = PersistenceComposition(
    executor: NativeDatabase.memory(),
  );
  Result<Object, AppFailure>? _result;
  bool? _sameProgressStore;

  PersistenceCompositionTestApi givenAFreshInstall() => this;

  Future<PersistenceCompositionTestApi> givenTheLinesRecordWasSaved() async {
    await _app.progress.save(ProgressMother.linesRecord());
    return this;
  }

  Future<PersistenceCompositionTestApi> givenALinesScoreWasQueued() async {
    await _app.scores.enqueue(ScoreEntryMother.linesFinished());
    return this;
  }

  Future<PersistenceCompositionTestApi> whenTheLinesProgressIsLoaded() async {
    _result = await _app.progress.load(ProgressMother.linesGame());
    return this;
  }

  Future<PersistenceCompositionTestApi>
  whenThePendingLinesScoresAreListed() async {
    _result = await _app.scores.pending(ProgressMother.linesGame());
    return this;
  }

  /// Match saves and progress sync must share one store, so the per-game
  /// ordering of `serializeGameOperation` covers both (D2).
  PersistenceCompositionTestApi whenTwoUseCasesAskForTheProgressStore() {
    _sameProgressStore = identical(_app.progress, _app.progress);
    return this;
  }

  PersistenceCompositionTestApi thenTheProgressIsEmpty() {
    expect(_success<Progress>().data, isEmpty);
    return this;
  }

  PersistenceCompositionTestApi thenTheLinesRecordIsFound() {
    expect(_success<Progress>().data, ProgressMother.linesRecordData());
    return this;
  }

  PersistenceCompositionTestApi thenTheLinesScoreIsPending() {
    final pending = _success<List<QueuedScore>>();
    expect(pending, hasLength(1));
    expect(pending.single.entry.score, ScoreEntryMother.linesFinishedScore());
    return this;
  }

  PersistenceCompositionTestApi thenBothGetTheSameStore() {
    expect(_sameProgressStore, isTrue);
    return this;
  }

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }
}
