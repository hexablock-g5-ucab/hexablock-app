import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'testing_api/suite_navigation_testing_api.dart';

void main() {
  group('FR-001 / FR-009 / FR-013–017 · Suite catalog, outcomes & composition', () {
    // NFR-006 / UC-003–005: AppProviders decorates level loading and shares AudioManager mute
    test(
      'should_log_decorated_level_loading_and_share_mute_state_when_composed',
      () async {
        // Arrange
        final api = SuiteNavigationTestApi()
            .givenThreeVariantsRegistered()
            .givenBundledSortLevels();

        // Act
        await api.whenExecutingDecoratedSuiteUseCases();

        // Assert
        api.thenDecoratedUseCasesSucceededAndLogged();
      },
    );

    // FR-001 / FR-012: Home renders registered catalog variants and progress summaries
    testWidgets(
      'should_render_three_catalog_variants_and_progress_summaries_when_registered',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi()
            .givenThreeVariantsRegistered()
            .givenStoredProgressForSortAndMerge();

        // Act
        await api.whenRenderingHome(tester);

        // Assert
        api.thenAllThreeCatalogCardsAndSummariesAreVisible();
      },
    );

    testWidgets('should_disable_sort_until_level_selection_is_registered', (
      tester,
    ) async {
      // Arrange
      final api = SuiteNavigationTestApi().givenThreeVariantsRegistered();

      // Act
      await api.whenRenderingHome(tester);

      // Assert
      api.thenSortCardIsDisabled();
    });

    // FR-013 / FR-015 / FR-017: Home header actions navigate to Settings, Auth and Leaderboard slots
    testWidgets(
      'should_navigate_to_settings_screen_when_settings_action_is_tapped',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi().givenFeatureRouteSlotsRegistered();
        await api.whenRenderingHome(tester);

        // Act
        await api.whenOpeningHeaderAction(tester, const Key('home-settings'));

        // Assert
        api.thenScreenIsVisible(const Key('stub-settings-screen'));
      },
    );

    testWidgets(
      'should_navigate_to_auth_screen_when_account_action_is_tapped',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi().givenFeatureRouteSlotsRegistered();
        await api.whenRenderingHome(tester);

        // Act
        await api.whenOpeningHeaderAction(tester, const Key('home-auth'));

        // Assert
        api.thenScreenIsVisible(const Key('stub-auth-screen'));
      },
    );

    testWidgets(
      'should_navigate_to_leaderboard_screen_when_leaderboard_action_is_tapped',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi().givenFeatureRouteSlotsRegistered();
        await api.whenRenderingHome(tester);

        // Act
        await api.whenOpeningHeaderAction(
          tester,
          const Key('home-leaderboard'),
        );

        // Assert
        api.thenScreenIsVisible(const Key('stub-leaderboard-screen'));
      },
    );

    // FR-003 / FR-005 / FR-009: Diagonal/vertical swipe inside GameScreen is not stolen by ListView and allows continuing after 2048
    testWidgets(
      'should_recognize_diagonal_swipe_inside_game_screen_and_continue_after_milestone',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi().givenThreeVariantsRegistered();

        // Act
        await api.whenOpeningMergeAndSwipingVerticallyOnBoard(tester);

        // Assert
        api.thenMergeRecognizedNorthEastSwipeAndEnteredMilestone();

        // Act (continue playing)
        await api.whenContinuingMergeAfterMilestone(tester);

        // Assert
        api.thenMergeReturnedToActivePlayWithUndoAvailable();
      },
    );

    testWidgets('should_keep_won_level_open_when_next_level_save_fails', (
      tester,
    ) async {
      // Arrange
      final api = SuiteNavigationTestApi()
          .givenThreeVariantsRegistered()
          .givenSortLevelRouteWithNextLevelProgression()
          .givenScoreQueueUnavailable();

      // Act
      await api.whenOpeningSortWinningFirstLevelAndAdvancing(tester);

      // Assert
      api.thenSortRemainsOnFirstLevelWithSaveFeedback();
    });

    // FR-002 / FR-009: Level-based variant advances to next level from Victory panel
    testWidgets(
      'should_advance_to_next_level_from_victory_banner_when_playing_sort_levels',
      (tester) async {
        // Arrange
        final api = SuiteNavigationTestApi()
            .givenThreeVariantsRegistered()
            .givenSortLevelRouteWithNextLevelProgression();

        // Act
        await api.whenOpeningSortWinningFirstLevelAndAdvancing(tester);

        // Assert
        api.thenSortAdvancedToSecondLevel();
      },
    );
  });
}
