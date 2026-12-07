import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'mothers/sort_levels_mother.dart';
import 'testing_api/sort_levels_testing_api.dart';

void main() {
  group('FR-002 / FR-007 · SortLevelsScreen', () {
    testWidgets(
      'should_render_progress_summary_and_level_lock_states_when_levels_load',
      (WidgetTester tester) async {
        // Arrange
        final api = SortLevelsScreenTestingApi(tester);

        // Act
        await api.givenLevelsScreenLoaded(
          completed: const <String>['sort-001'],
        );

        // Assert
        api
            .thenProgressTextIs('1 of 3 completed')
            .thenLevelDoneBadgeVisible('sort-001')
            .thenLevelLockedBadgeVisible('sort-003');
      },
    );

    testWidgets('should_open_game_screen_when_tapping_unlocked_level', (
      WidgetTester tester,
    ) async {
      // Arrange
      final api = await SortLevelsScreenTestingApi(tester)
          .givenLevelsScreenLoaded();

      // Act
      await api.whenTappingLevel('sort-001');

      // Assert
      api.thenLaunchedLevelIs('sort-001');
    });

    testWidgets('should_not_navigate_when_tapping_locked_level', (
      WidgetTester tester,
    ) async {
      // Arrange
      final api = await SortLevelsScreenTestingApi(tester)
          .givenLevelsScreenLoaded();

      // Act
      await api.whenTappingLevel('sort-002');

      // Assert
      api.thenStayedOnLevelsScreen();
    });

    testWidgets(
      'should_advance_to_next_level_when_on_next_level_callback_is_invoked',
      (WidgetTester tester) async {
        // Arrange
        final api = await SortLevelsScreenTestingApi(tester)
            .givenLevelsScreenLoaded();
        await api.givenOpenedUnlockedLevel('sort-001');

        // Act
        await api.whenTappingNextLevelOnGameScreen();

        // Assert
        api.thenLaunchedLevelIs('sort-002');
      },
    );

    testWidgets(
      'should_refresh_level_completion_state_when_returning_from_game_screen',
      (WidgetTester tester) async {
        // Arrange
        final api = await SortLevelsScreenTestingApi(tester)
            .givenLevelsScreenLoaded();
        await api.givenOpenedUnlockedLevel('sort-001');

        // Act
        await api.whenReturningWithCompletedLevel();

        // Assert
        api
            .thenProgressTextIs('1 of 3 completed')
            .thenLevelDoneBadgeVisible('sort-001');
      },
    );

    testWidgets('should_refresh_progress_after_returning_from_the_next_level', (
      tester,
    ) async {
      // Arrange
      final api = await SortLevelsScreenTestingApi(tester)
          .givenLevelsScreenLoaded(completed: const ['sort-001']);
      await api.givenOpenedUnlockedLevel('sort-001');
      await api.whenTappingNextLevelOnGameScreen();

      // Act
      await api.whenReturningWithCompletedLevel();

      // Assert
      api.thenLevelDoneBadgeVisible('sort-002');
    });

    testWidgets(
      'should_show_error_and_reload_levels_when_retry_button_is_tapped',
      (WidgetTester tester) async {
        // Arrange
        final api = await SortLevelsScreenTestingApi(tester)
            .givenLevelsScreenLoaded(
              responses: <Result<List<GameSetup>, AppFailure>>[
                const Failure(AppFailure(FailureKind.unavailable)),
                Success<List<GameSetup>, AppFailure>(
                  SortLevelsMother.sampleSetups(),
                ),
              ],
            );
        api.thenErrorVisible();

        // Act
        await api.whenTappingRetry();

        // Assert
        api.thenProgressTextIs('0 of 3 completed').thenReloadedCountIs(2);
      },
    );
  });
}
