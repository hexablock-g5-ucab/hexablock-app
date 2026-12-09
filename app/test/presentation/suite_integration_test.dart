import 'package:flutter_test/flutter_test.dart';

import 'testing_api/suite_integration_testing_api.dart';

void main() {
  testWidgets('should_start_background_music_when_the_suite_starts', (
    tester,
  ) async {
    final api = SuiteIntegrationTestingApi(tester).givenTheSuiteIsConfigured();

    await api.whenStartingTheSuite();

    api.thenMusicStartsWithTheSuite();
  });

  testWidgets('should_open_the_bundled_sort_level_when_the_api_has_no_levels', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenTheSuiteIsOpen();

    await api.whenOpeningTheFirstSortLevel();

    api.thenSortIsPlayableFromTheBundledLevel();
  });

  testWidgets(
    'should_open_playable_merge_when_the_player_selects_it_from_home',
    (tester) async {
      final api = await SuiteIntegrationTestingApi(tester)
          .givenTheSuiteIsOpen();

      await api.whenOpeningMerge();

      api.thenMergeIsPlayable();
    },
  );

  testWidgets('should_use_spanish_when_the_player_selects_it_in_settings', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenSettingsIsOpen();

    await api.whenChoosingSpanish();

    api.thenTheAppUsesSpanish();
  });

  testWidgets('should_mute_game_audio_when_the_player_mutes_it_in_settings', (
    tester,
  ) async {
    final api = await SuiteIntegrationTestingApi(tester).givenSettingsIsOpen();

    await api.whenMutingAudio();

    api.thenGameAudioIsMuted();
  });

  testWidgets(
    'should_show_the_bundled_sort_level_when_the_player_selects_sort_ranking',
    (tester) async {
      final api = await SuiteIntegrationTestingApi(tester).givenRankingIsOpen();

      await api.whenChoosingSortRanking();

      api.thenTheSortBoardUsesTheBundledLevel();
    },
  );
}
