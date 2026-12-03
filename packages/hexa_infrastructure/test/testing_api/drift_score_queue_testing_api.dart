import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/in_memory_device_database.dart';
import '../mothers/score_entry_mother.dart';

/// Scenarios for the scores waiting on the device to be sent (FR-017).
/// Every `given*` and `when*` opens the app database again on the same
/// device, as the app does after a restart.
class DriftScoreQueueTestApi {
  final InMemoryDeviceDatabase _device = InMemoryDeviceDatabase();
  bool _defective = false;
  QueueId? _sentId;
  Result<Object, AppFailure>? _result;
  StateError? _defect;

  DriftScoreQueueTestApi givenNothingIsQueued() => this;

  Future<DriftScoreQueueTestApi> givenAPreviousRunQueuedALinesScore() =>
      _given(ScoreEntryMother.linesFinished());

  Future<DriftScoreQueueTestApi> givenALaterLinesScoreWasQueued() =>
      _given(ScoreEntryMother.linesFinishedLater());

  Future<DriftScoreQueueTestApi> givenAPreviousRunQueuedASortLevelScore() =>
      _given(ScoreEntryMother.sortLevelFinished());

  /// Sends the oldest pending Lines score and remembers its id.
  Future<DriftScoreQueueTestApi> givenTheFirstLinesScoreWasSent() async {
    await _device.run((db) async {
      final queue = DriftScoreQueue(db);
      final pending = await queue.pending(ScoreEntryMother.linesGame());
      final sentId =
          (pending as Success<List<QueuedScore>, AppFailure>).value.first.id;
      await queue.markSent([sentId]);
      _sentId = sentId;
    });
    return this;
  }

  /// A retry acknowledges the score sent earlier once more.
  Future<DriftScoreQueueTestApi> givenTheSentScoreIsAcknowledgedAgain() async {
    await _device.run((db) => DriftScoreQueue(db).markSent([_sentId!]));
    return this;
  }

  Future<DriftScoreQueueTestApi> givenTheDeviceStorageFails() async {
    await _device.install();
    _device.breakTable('pending_scores');
    return this;
  }

  DriftScoreQueueTestApi givenTheDatabaseAdapterHasADefect() {
    _defective = true;
    return this;
  }

  Future<DriftScoreQueueTestApi> whenALinesScoreIsQueued() async {
    _result = await _run(
      (queue) => queue.enqueue(ScoreEntryMother.linesFinished()),
    );
    return this;
  }

  Future<DriftScoreQueueTestApi> whenThePendingLinesScoresAreListed() async {
    _result = await _run(
      (queue) => queue.pending(ScoreEntryMother.linesGame()),
    );
    return this;
  }

  Future<DriftScoreQueueTestApi> whenThePendingSortScoresAreListed() async {
    _result = await _run((queue) => queue.pending(ScoreEntryMother.sortGame()));
    return this;
  }

  Future<DriftScoreQueueTestApi> whenAScoreIsMarkedSent() async {
    _result = await _run(
      (queue) => queue.markSent([ScoreEntryMother.unknownId()]),
    );
    return this;
  }

  Future<DriftScoreQueueTestApi> whenNoScoreIsMarkedSent() async {
    _result = await _run((queue) => queue.markSent(const <QueueId>[]));
    return this;
  }

  /// Keeps a [StateError] for the `then*` methods.
  Future<DriftScoreQueueTestApi>
  whenThePendingLinesScoresAreListedDespiteTheDefect() async {
    try {
      _result = await _run(
        (queue) => queue.pending(ScoreEntryMother.linesGame()),
      );
    } on StateError catch (error) {
      _defect = error;
    }
    return this;
  }

  DriftScoreQueueTestApi thenTheLinesScoreIsPendingWithEveryDetail() {
    final pending = _pending();
    expect(pending, hasLength(1));
    _expectSameEntry(pending.single.entry, ScoreEntryMother.linesFinished());
    return this;
  }

  DriftScoreQueueTestApi thenTheSortScoreIsPendingWithItsLevel() {
    final pending = _pending();
    expect(pending, hasLength(1));
    _expectSameEntry(
      pending.single.entry,
      ScoreEntryMother.sortLevelFinished(),
    );
    return this;
  }

  DriftScoreQueueTestApi thenTheLinesScoresArePendingInTheOrderTheyFinished() {
    final pending = _pending();
    expect(pending, hasLength(2));
    _expectSameEntry(pending[0].entry, ScoreEntryMother.linesFinished());
    _expectSameEntry(pending[1].entry, ScoreEntryMother.linesFinishedLater());
    return this;
  }

  DriftScoreQueueTestApi thenOnlyTheLaterLinesScoreIsPending() {
    final pending = _pending();
    expect(pending, hasLength(1));
    _expectSameEntry(
      pending.single.entry,
      ScoreEntryMother.linesFinishedLater(),
    );
    return this;
  }

  DriftScoreQueueTestApi thenNoScoreIsPending() {
    expect(_pending(), isEmpty);
    return this;
  }

  DriftScoreQueueTestApi thenItIsConfirmed() {
    final result = _result;
    expect(result, isA<Success<Unit, AppFailure>>());
    expect((result! as Success<Unit, AppFailure>).value, same(Unit.value));
    return this;
  }

  DriftScoreQueueTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<Object, AppFailure>>());
    expect((result! as Failure<Object, AppFailure>).error.kind, kind);
    return this;
  }

  DriftScoreQueueTestApi thenTheDefectPropagates() {
    expect(_defect, isA<StateError>());
    expect(_result, isNull);
    return this;
  }

  Future<DriftScoreQueueTestApi> _given(ScoreEntry entry) async {
    await _device.run((db) => DriftScoreQueue(db).enqueue(entry));
    return this;
  }

  Future<T> _run<T>(Future<T> Function(DriftScoreQueue queue) action) {
    if (_defective) {
      return action(DriftScoreQueue(AppDatabase(defectiveExecutor())));
    }
    return _device.run((db) => action(DriftScoreQueue(db)));
  }

  List<QueuedScore> _pending() {
    final result = _result;
    expect(result, isA<Success<List<QueuedScore>, AppFailure>>());
    return (result! as Success<List<QueuedScore>, AppFailure>).value;
  }

  void _expectSameEntry(ScoreEntry found, ScoreEntry expected) {
    expect(found.gameId, expected.gameId);
    expect(found.levelId, expected.levelId);
    expect(found.score, expected.score);
    expect(found.moves, expected.moves);
    expect(found.elapsed, expected.elapsed);
  }
}
