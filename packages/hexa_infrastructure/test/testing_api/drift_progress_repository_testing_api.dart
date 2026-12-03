import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/in_memory_device_database.dart';
import '../mothers/progress_mother.dart';

/// Scenarios for the progress kept on the device (FR-012). Every `given*`
/// and `when*` opens the app database again on the same device, as the app
/// does after a restart.
class DriftProgressRepositoryTestApi {
  final InMemoryDeviceDatabase _device = InMemoryDeviceDatabase();
  bool _defective = false;
  Result<Object, AppFailure>? _result;
  StateError? _defect;

  DriftProgressRepositoryTestApi givenNothingIsStored() => this;

  Future<DriftProgressRepositoryTestApi>
  givenAPreviousRunSavedTheLinesRecord() async {
    await _device.run(
      (db) => DriftProgressRepository(db).save(ProgressMother.lines()),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi>
  givenALaterRunRaisedTheLinesRecord() async {
    await _device.run(
      (db) => DriftProgressRepository(db).save(ProgressMother.linesRaised()),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi>
  givenAPreviousRunSavedTheCompletedSortLevels() async {
    await _device.run(
      (db) =>
          DriftProgressRepository(db)
              .save(ProgressMother.sortCompletedLevels()),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi>
  givenTheStoredLinesProgressIsNotJson() async {
    await _device.install();
    _device.storeRawProgress(
      ProgressMother.linesGame().value,
      ProgressMother.textThatIsNotJson(),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi>
  givenTheStoredLinesProgressIsAJsonList() async {
    await _device.install();
    _device.storeRawProgress(
      ProgressMother.linesGame().value,
      ProgressMother.jsonListInsteadOfObject(),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi>
  givenTheStoredLinesProgressHoldsANull() async {
    await _device.install();
    _device.storeRawProgress(
      ProgressMother.linesGame().value,
      ProgressMother.jsonObjectWithANull(),
    );
    return this;
  }

  Future<DriftProgressRepositoryTestApi> givenTheDeviceStorageFails() async {
    await _device.install();
    _device.breakTable('game_progress');
    return this;
  }

  DriftProgressRepositoryTestApi givenTheDatabaseAdapterHasADefect() {
    _defective = true;
    return this;
  }

  Future<DriftProgressRepositoryTestApi> whenTheLinesProgressIsLoaded() async {
    _result = await _run((repo) => repo.load(ProgressMother.linesGame()));
    return this;
  }

  Future<DriftProgressRepositoryTestApi> whenTheSortProgressIsLoaded() async {
    _result = await _run((repo) => repo.load(ProgressMother.sortGame()));
    return this;
  }

  Future<DriftProgressRepositoryTestApi> whenTheLinesRecordIsSaved() async {
    _result = await _run((repo) => repo.save(ProgressMother.lines()));
    return this;
  }

  /// Keeps a [StateError] for the `then*` methods.
  Future<DriftProgressRepositoryTestApi>
  whenTheLinesProgressIsLoadedDespiteTheDefect() async {
    try {
      _result = await _run((repo) => repo.load(ProgressMother.linesGame()));
    } on StateError catch (error) {
      _defect = error;
    }
    return this;
  }

  DriftProgressRepositoryTestApi thenTheLinesRecordIsFound() =>
      _thenTheLinesDataIs(ProgressMother.linesData());

  DriftProgressRepositoryTestApi thenTheRaisedLinesRecordIsFound() =>
      _thenTheLinesDataIs(ProgressMother.linesRaisedData());

  DriftProgressRepositoryTestApi thenTheProgressIsEmptyFor(GameId game) {
    final found = _success<Progress>();
    expect(found.gameId, game);
    expect(found.data, isEmpty);
    return this;
  }

  /// The levels come back in a form the engine's [LevelProgress] restores.
  DriftProgressRepositoryTestApi thenTheCompletedSortLevelsCanBeRestored() {
    final found = _success<Progress>();
    final levels = LevelProgress()..restore(found.data);
    expect(levels.completed, ProgressMother.sortCompletedLevelIds());
    return this;
  }

  DriftProgressRepositoryTestApi thenItIsConfirmed() {
    expect(_success<Unit>(), same(Unit.value));
    return this;
  }

  DriftProgressRepositoryTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<Object, AppFailure>>());
    expect((result! as Failure<Object, AppFailure>).error.kind, kind);
    return this;
  }

  DriftProgressRepositoryTestApi thenTheDefectPropagates() {
    expect(_defect, isA<StateError>());
    expect(_result, isNull);
    return this;
  }

  DriftProgressRepositoryTestApi _thenTheLinesDataIs(
    Map<String, Object> expected,
  ) {
    final found = _success<Progress>();
    expect(found.gameId, ProgressMother.linesGame());
    expect(found.data, expected);
    return this;
  }

  Future<T> _run<T>(Future<T> Function(DriftProgressRepository repo) action) {
    if (_defective) {
      return action(DriftProgressRepository(AppDatabase(defectiveExecutor())));
    }
    return _device.run((db) => action(DriftProgressRepository(db)));
  }

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }
}
