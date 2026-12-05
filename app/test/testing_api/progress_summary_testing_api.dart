import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';

import '../mothers/progress_summary_mother.dart';
import '../presentation/testing_api/game_view_model_testing_api.dart';

class ProgressSummaryTestApi {
  final _repo = TestProgressRepository();
  final _modules = <GameModule>[];
  GameId _game = ProgressSummaryMother.lines;
  int? _summary;

  ProgressSummaryTestApi givenUnknownGame() {
    _game = ProgressSummaryMother.unknown;
    return this;
  }

  ProgressSummaryTestApi givenStorageUnavailable() {
    _repo.loadFailure = const AppFailure(FailureKind.unavailable);
    return this;
  }

  ProgressSummaryTestApi givenStoredValue(String key, Object value) {
    _repo.seed(ProgressSummaryMother.stored(_game, key, value));
    return this;
  }

  ProgressSummaryTestApi givenModelSummary(String key, Object value) {
    givenStoredValue(key, value);
    _modules.removeWhere((module) => module.id == _game);
    _modules.add(_SummaryModule(_game, _RawSummaryModel({key: value})));
    return this;
  }

  AppProviders _providers() =>
      AppProviders(progressRepository: _repo, extraModules: _modules);

  Future<ProgressSummaryTestApi> whenReadingBestScore() async {
    _summary = (await _providers().loadBestScore(_game)).value;
    return this;
  }

  ProgressSummaryTestApi givenSortModule() {
    _game = ProgressSummaryMother.sort;
    _modules.add(_SummaryModule(_game, LevelProgress()));
    return this;
  }

  Future<ProgressSummaryTestApi> whenReadingCompletedLevelCount() async {
    _summary = await _providers().loadCompletedLevelCount(_game);
    return this;
  }

  void thenTheSummaryIs(int value) => expect(_summary, value);
}

class _SummaryModule implements GameModule {
  const _SummaryModule(this.id, this._model);

  @override
  final GameId id;
  final IProgressModel _model;

  @override
  String get name => id.value;

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 4;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  IProgressModel createProgressModel() => _model;

  @override
  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  ) => throw UnsupportedError('Summary fixture does not play a game');
}

class _RawSummaryModel extends HighScoreProgress {
  _RawSummaryModel(this._data);

  final Map<String, Object> _data;

  @override
  void restore(Map<String, Object> data) {}

  @override
  Map<String, Object> toJson() => _data;
}
