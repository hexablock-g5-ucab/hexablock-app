import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../mothers/progress_mother.dart';
import '../mothers/score_entry_mother.dart';

class InMemoryPersistenceTestApi {
  final _progress = InMemoryProgressRepository();
  final _queue = InMemoryScoreQueue();
  Object? _result;

  Future<InMemoryPersistenceTestApi> givenTwoVersionsOfTheLinesRecord() async {
    await _progress.save(ProgressMother.lines());
    await _progress.save(ProgressMother.linesRaised());
    await _progress.save(ProgressMother.sortCompletedLevels());
    return this;
  }

  Future<InMemoryPersistenceTestApi> givenScoresForTwoGames() async {
    await _queue.enqueue(ScoreEntryMother.linesFinished());
    await _queue.enqueue(ScoreEntryMother.sortLevelFinished());
    await _queue.enqueue(ScoreEntryMother.linesFinishedLater());
    return this;
  }

  Future<void> whenLoadingLines() async {
    _result = await _progress.load(ProgressMother.linesGame());
  }

  Future<void> whenListingLinesScores() async {
    _result = await _queue.pending(ScoreEntryMother.linesGame());
  }

  Future<void> whenAcknowledgingFirstLinesScore() async {
    final pending = _success<List<QueuedScore>>(
      await _queue.pending(ScoreEntryMother.linesGame()),
    );
    _result = await _queue.markSent([pending.first.id]);
  }

  void thenLinesProgressIsEmpty() {
    final stored = _success<Progress>(_result);
    expect(stored.gameId, ProgressMother.linesGame());
    expect(stored.data, isEmpty);
  }

  void thenLinesRecordIsTheLatest() {
    expect(_success<Progress>(_result).data, ProgressMother.linesRaisedData());
  }

  void thenOnlyLinesScoresAreListedInOrder() {
    final scores = _success<List<QueuedScore>>(_result);
    expect(scores.map((item) => item.entry.score.value), [1234, 800]);
    expect(scores.map((item) => item.id).toSet(), hasLength(2));
    expect(() => scores.clear(), throwsUnsupportedError);
  }

  Future<void> thenOnlyTheAcknowledgedScoreWasRemoved() async {
    expect(_success<Unit>(_result), Unit.value);
    final lines = _success<List<QueuedScore>>(
      await _queue.pending(ScoreEntryMother.linesGame()),
    );
    final sort = _success<List<QueuedScore>>(
      await _queue.pending(ScoreEntryMother.sortGame()),
    );
    expect(lines.single.entry.score.value, 800);
    expect(sort.single.entry.levelId, const Some(LevelId('sort-003')));
  }

  T _success<T extends Object>(Object? result) {
    expect(result, isA<Success<T, AppFailure>>());
    return (result as Success<T, AppFailure>).value;
  }
}
