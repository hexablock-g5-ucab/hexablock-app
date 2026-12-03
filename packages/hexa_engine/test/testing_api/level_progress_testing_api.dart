import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/level_progress_mother.dart';

/// Fluent Testing API for [LevelProgress] domain and serialization rules.
class LevelProgressTestApi {
  LevelProgress _progress = LevelProgress();
  ProgressDelta? _delta;
  Map<String, Object>? _saved;
  FormatException? _rejection;
  bool _immutabilityRejected = false;

  LevelProgressTestApi givenANewProgress({
    LevelId firstLevelId = LevelProgressMother.sortOne,
    List<LevelId>? levelOrder,
    Iterable<LevelId> completed = const <LevelId>[],
  }) {
    _progress = LevelProgress(
      completed: completed,
      firstLevelId: firstLevelId,
      levelOrder: levelOrder,
    );
    _delta = null;
    _saved = null;
    _rejection = null;
    _immutabilityRejected = false;
    return this;
  }

  LevelProgressTestApi givenCompletedSortOne() {
    givenANewProgress();
    _progress.record(LevelProgressMother.wonLevel(LevelProgressMother.sortOne));
    return this;
  }

  LevelProgressTestApi whenResultIsRecorded(GameResult result) {
    _delta = _progress.record(result);
    return this;
  }

  LevelProgressTestApi whenSaved() {
    _saved = _progress.toJson();
    return this;
  }

  LevelProgressTestApi whenSavedAndRestoredIntoFreshProgress() {
    final snapshot = _progress.toJson();
    _progress = LevelProgress()..restore(snapshot);
    return this;
  }

  LevelProgressTestApi whenRestored(Map<String, Object> data) {
    _progress.restore(data);
    return this;
  }

  LevelProgressTestApi whenMalformedDataIsRestored(Map<String, Object> data) {
    try {
      _progress.restore(data);
    } on FormatException catch (error) {
      _rejection = error;
    }
    return this;
  }

  LevelProgressTestApi whenTryingToMutateCompletedSet() {
    try {
      _progress.completed.add(LevelProgressMother.sortTwo);
    } on UnsupportedError {
      _immutabilityRejected = true;
    }
    return this;
  }

  LevelProgressTestApi whenTryingToMutateSavedList() {
    try {
      final list =
          _progress.toJson()[LevelProgressMother.completedKey]! as List<String>;
      list.add('tampered');
    } on UnsupportedError {
      _immutabilityRejected = true;
    }
    return this;
  }

  LevelProgressTestApi whenTryingToMutateDeltaChangesList() {
    final delta = _delta;
    if (delta == null) {
      fail('Expected a ProgressDelta from record()');
    }
    try {
      final list =
          delta.changes[LevelProgressMother.completedKey]! as List<String>;
      list.add('tampered');
    } on UnsupportedError {
      _immutabilityRejected = true;
    }
    return this;
  }

  LevelProgressTestApi thenDeltaChangedWithCompleted(List<String> expectedIds) {
    expect(_delta?.changed, isTrue);
    expect(_delta?.changes, {LevelProgressMother.completedKey: expectedIds});
    return this;
  }

  LevelProgressTestApi thenDeltaDidNotChange() {
    expect(_delta?.changed, isFalse);
    expect(_delta?.changes, isEmpty);
    return this;
  }

  LevelProgressTestApi thenLevelIsUnlocked(LevelId levelId) {
    expect(_progress.isUnlocked(levelId), isTrue);
    return this;
  }

  LevelProgressTestApi thenLevelIsLocked(LevelId levelId) {
    expect(_progress.isUnlocked(levelId), isFalse);
    return this;
  }

  LevelProgressTestApi thenCompletedEquals(Iterable<LevelId> expected) {
    expect(_progress.completed, expected.toSet());
    return this;
  }

  LevelProgressTestApi thenSavedDataEquals(List<String> expectedIds) {
    expect(_saved, {LevelProgressMother.completedKey: expectedIds});
    expect(_progress.toJson(), {LevelProgressMother.completedKey: expectedIds});
    return this;
  }

  LevelProgressTestApi thenToJsonEquals(List<String> expectedIds) {
    expect(_progress.toJson(), {LevelProgressMother.completedKey: expectedIds});
    return this;
  }

  LevelProgressTestApi thenMutationWasRejected() {
    expect(_immutabilityRejected, isTrue);
    return this;
  }

  LevelProgressTestApi thenDataWasRejected() {
    expect(_rejection, isA<FormatException>());
    return this;
  }
}
