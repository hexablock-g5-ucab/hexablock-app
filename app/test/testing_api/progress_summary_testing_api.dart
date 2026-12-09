import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/features/sort/hexa_sort_module.dart';
import 'package:hexablock/l10n/app_localizations.dart';
import 'package:hexablock/main.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/progress_summary_mother.dart';
import '../presentation/mothers/view_model_mother.dart';
import '../presentation/testing_api/game_view_model_testing_api.dart';

/// Scenarios for Home's records (UC-004 Flow C): Lines shows its best score
/// and Sort its completed levels, read from the store through the decorated
/// `LoadProgressUseCase`.
final class ProgressSummaryTestApi {
  ProgressSummaryTestApi(this._tester);

  final WidgetTester _tester;
  final TestProgressRepository _repo = TestProgressRepository();
  final RecordingLogger _logger = ViewModelMother.recordingLogger();
  late AppProviders _providers;

  static const _linesBest = Key('lines-best-score');
  static const _sortProgress = Key('progress-summary-hexa-sort');

  // Given

  ProgressSummaryTestApi givenSavedProgressInEveryGame() {
    _repo
      ..seed(ProgressSummaryMother.linesBest())
      ..seed(ProgressSummaryMother.sortCompleted());
    return this;
  }

  ProgressSummaryTestApi givenCorruptedProgressInEveryGame() {
    _repo
      ..seed(ProgressSummaryMother.linesCorrupted())
      ..seed(ProgressSummaryMother.sortCorrupted());
    return this;
  }

  ProgressSummaryTestApi givenTheStoreIsUnavailable() {
    givenSavedProgressInEveryGame();
    _repo.loadFailure = const AppFailure(FailureKind.unavailable);
    return this;
  }

  // When

  Future<ProgressSummaryTestApi> whenHomeOpens() async {
    _providers = AppProviders(
      progressRepository: _repo,
      logger: _logger,
      audio: AudioManager(),
      variants: const [
        VariantRegistration<PlaceStack>(
          module: HexaSortModule(
            clockFactory: StopwatchClock.new,
            levelParser: SortLevelParser(),
          ),
          uiModule: HexaSortModule(
            clockFactory: StopwatchClock.new,
            levelParser: SortLevelParser(),
          ),
        ),
      ],
    );
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(900, 1000);
    addTearDown(_tester.view.resetPhysicalSize);
    addTearDown(_tester.view.resetDevicePixelRatio);
    await _tester.pumpWidget(MyApp(providers: _providers));
    await _tester.pumpAndSettle();
    return this;
  }

  // Then

  ProgressSummaryTestApi thenHomeShowsTheStoredRecords() {
    final text = _text();
    expect(
      _textOf(_linesBest),
      text.common_bestScore(ProgressSummaryMother.storedLinesBest()),
    );
    expect(
      _textOf(_sortProgress),
      text.common_levelsProgress(
        ProgressSummaryMother.storedSortLevels().length,
      ),
    );
    return this;
  }

  /// The fresh-install defaults: a best of 0 and no completed level.
  ProgressSummaryTestApi thenHomeShowsTheDefaults() {
    final text = _text();
    expect(_textOf(_linesBest), text.common_bestScore(0));
    expect(_textOf(_sortProgress), text.common_levelsProgress(0));
    return this;
  }

  /// One logged read per game in the catalogue.
  ProgressSummaryTestApi thenEveryReadWasLogged() {
    expect(
      _logger.entries.where(
        (line) => line.startsWith('LoadProgressUseCase succeeded in '),
      ),
      hasLength(_providers.catalog.all().length),
    );
    return this;
  }

  // Helpers

  AppLocalizations _text() =>
      AppLocalizations.of(_tester.element(find.byKey(_linesBest)))!;

  String? _textOf(Key key) => (_tester.widget(find.byKey(key)) as Text).data;
}
