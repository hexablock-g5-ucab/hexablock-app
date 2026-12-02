import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/progress_mother.dart';

/// Scenarios for the progress exchanged with the server.
class ProgressTestApi {
  Map<String, Object> _source = {};
  Progress? _progress;
  UnsupportedError? _refusal;

  /// The progress was built from [_source], which its caller still holds.
  ProgressTestApi givenTheLinesProgressFromAMapTheCallerKeeps() {
    _source = ProgressMother.linesData();
    _progress = Progress(gameId: ProgressMother.linesGame(), data: _source);
    return this;
  }

  ProgressTestApi whenTheCallerChangesItsMap() {
    _source[ProgressMother.bestScoreKey()] = ProgressMother.higherBestScore();
    return this;
  }

  /// Keeps an [UnsupportedError] for the `then*` methods.
  ProgressTestApi whenSomeoneEditsTheProgressData() {
    try {
      _progress!.data[ProgressMother.bestScoreKey()] =
          ProgressMother.higherBestScore();
    } on UnsupportedError catch (error) {
      _refusal = error;
    }
    return this;
  }

  ProgressTestApi thenTheProgressStillHoldsTheOriginalData() {
    expect(_progress!.data, ProgressMother.linesData());
    return this;
  }

  ProgressTestApi thenTheEditIsRefused() {
    expect(_refusal, isA<UnsupportedError>());
    return this;
  }
}
