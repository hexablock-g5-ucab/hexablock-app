import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/game_result_mother.dart';
import '../mothers/progress_data_mother.dart';

/// Scenarios for the best-score progress of the endless modes.
class HighScoreProgressTestApi {
  HighScoreProgress _progress = HighScoreProgress();
  ProgressDelta? _delta;
  Map<String, Object>? _saved;
  FormatException? _rejection;

  HighScoreProgressTestApi givenANewProgress() {
    _progress = HighScoreProgress();
    return this;
  }

  /// The best is the score of a lost Lines game.
  HighScoreProgressTestApi givenABestFromALostLinesGame() {
    givenANewProgress();
    _progress.record(GameResultMother.lostLinesGame());
    return this;
  }

  /// The best is the one saved in an earlier session.
  HighScoreProgressTestApi givenTheSavedBestWasRestored() {
    givenANewProgress();
    _progress.restore(ProgressDataMother.savedBestOf300());
    return this;
  }

  HighScoreProgressTestApi whenALostLinesGameIsRecorded() =>
      _record(GameResultMother.lostLinesGame());

  HighScoreProgressTestApi whenAGameWithTheSameScoreIsRecorded() =>
      _record(GameResultMother.lostLinesGameWithTheSameScore());

  HighScoreProgressTestApi whenAGameWithALowerScoreIsRecorded() =>
      _record(GameResultMother.lostLinesGameWithALowerScore());

  HighScoreProgressTestApi whenAWonLevelWithAHigherScoreIsRecorded() =>
      _record(GameResultMother.wonSortLevelWithAHigherScore());

  HighScoreProgressTestApi whenTheProgressIsSaved() {
    _saved = _progress.toJson();
    return this;
  }

  /// Saves the progress and loads it into a new one, as on the next start.
  HighScoreProgressTestApi whenTheProgressIsSavedAndLoadedAgain() {
    final saved = _progress.toJson();
    _progress = HighScoreProgress()..restore(saved);
    return this;
  }

  HighScoreProgressTestApi whenALowerSavedBestIsRestored() {
    _progress.restore(ProgressDataMother.savedBestOf50());
    return this;
  }

  HighScoreProgressTestApi whenMalformedDataIsRestored(
    Map<String, Object> data,
  ) {
    try {
      _progress.restore(data);
    } on FormatException catch (error) {
      _rejection = error;
    }
    return this;
  }

  HighScoreProgressTestApi thenTheBestIsRaisedTo(int best) {
    expect(_delta?.changed, isTrue);
    expect(_delta?.changes, {ProgressDataMother.bestScoreKey(): best});
    return this;
  }

  HighScoreProgressTestApi thenTheBestIsNotChanged() {
    expect(_delta?.changed, isFalse);
    expect(_delta?.changes, isEmpty);
    return this;
  }

  /// The progress now saves exactly this best.
  HighScoreProgressTestApi thenTheBestIs(int best) {
    expect(_progress.toJson(), {ProgressDataMother.bestScoreKey(): best});
    return this;
  }

  /// The best the progress shows to the player, read without saving it.
  HighScoreProgressTestApi thenTheShownBestIs(int best) {
    expect(_progress.best, Score(best));
    return this;
  }

  HighScoreProgressTestApi thenTheSavedDataHoldsABestOf(int best) {
    expect(_saved, {ProgressDataMother.bestScoreKey(): best});
    return this;
  }

  HighScoreProgressTestApi thenTheDataIsRejected() {
    expect(_rejection, isA<FormatException>());
    return this;
  }

  HighScoreProgressTestApi _record(GameResult result) {
    _delta = _progress.record(result);
    return this;
  }
}
