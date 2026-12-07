import 'package:flutter_test/flutter_test.dart';

import 'testing_api/suite_integration_testing_api.dart';

void main() {
  testWidgets('the suite starts background music on startup', (tester) async {
    final api = await SuiteIntegrationTestingApi(tester).givenTheSuiteIsOpen();

    api.thenMusicStartsWithTheSuite();
  });

  testWidgets('Sort opens a bundled level when the API has no levels', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenTheSuiteIsOpen();

    await api.whenOpeningTheFirstSortLevel();

    api.thenSortIsPlayableFromTheBundledLevel();
  });

  testWidgets('Merge opens the registered playable variant from Home', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenTheSuiteIsOpen();

    await api.whenOpeningMerge();

    api.thenMergeIsPlayable();
  });

  testWidgets('changing the language in Settings updates the whole app', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenSettingsIsOpen();

    await api.whenChoosingSpanish();

    api.thenTheAppUsesSpanish();
  });

  testWidgets('muting in Settings updates the shared game audio', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenSettingsIsOpen();

    await api.whenMutingAudio();

    api.thenGameAudioIsMuted();
  });

  testWidgets('Ranking offers all variants and uses the Sort level catalog', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenRankingIsOpen();

    await api.whenChoosingSortRanking();

    api.thenTheSortBoardUsesTheBundledLevel();
  });
}
