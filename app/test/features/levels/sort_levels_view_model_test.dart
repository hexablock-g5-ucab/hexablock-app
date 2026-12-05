import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'mothers/sort_levels_mother.dart';
import 'testing_api/sort_levels_testing_api.dart';

void main() {
  group('FR-002 / FR-012 · SortLevelsViewModel', () {
    test(
      'should_unlock_only_first_level_when_stored_progress_is_empty',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel();

        // Act
        await api.whenLoading();

        // Assert
        api
            .thenLoadingFinishedWithoutError()
            .thenCompletedCountIs(0)
            .thenItemStatesMatch(const [
              (id: 'sort-001', unlocked: true, completed: false),
              (id: 'sort-002', unlocked: false, completed: false),
              (id: 'sort-003', unlocked: false, completed: false),
            ]);
      },
    );

    test(
      'should_mark_completed_levels_and_unlock_next_level_when_progress_exists',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel(
          storedProgress: SortLevelsMother.completedProgress(const <String>[
            'sort-001',
          ]),
        );

        // Act
        await api.whenLoading();

        // Assert
        api
            .thenLoadingFinishedWithoutError()
            .thenCompletedCountIs(1)
            .thenItemStatesMatch(const [
              (id: 'sort-001', unlocked: true, completed: true),
              (id: 'sort-002', unlocked: true, completed: false),
              (id: 'sort-003', unlocked: false, completed: false),
            ]);
      },
    );

    test('should_fallback_to_first_level_unlocked_when_stored_progress_is_corrupted', () async {
      // Arrange
      final api = SortLevelsViewModelTestingApi().givenViewModel(
        storedProgress: Progress(
          gameId: HexaSortFactory.gameId,
          data: const <String, Object>{'completed': 'not-a-list'},
        ),
      );

      // Act
      await api.whenLoading();

      // Assert
      api
          .thenLoadingFinishedWithoutError()
          .thenCompletedCountIs(0)
          .thenItemStatesMatch(const [
            (id: 'sort-001', unlocked: true, completed: false),
            (id: 'sort-002', unlocked: false, completed: false),
            (id: 'sort-003', unlocked: false, completed: false),
          ]);
    });

    test(
      'should_fallback_to_first_level_unlocked_when_progress_repository_fails',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel(
          progressFailure: const AppFailure(FailureKind.unavailable),
        );

        // Act
        await api.whenLoading();

        // Assert
        api
            .thenLoadingFinishedWithoutError()
            .thenCompletedCountIs(0)
            .thenItemStatesMatch(const [
              (id: 'sort-001', unlocked: true, completed: false),
              (id: 'sort-002', unlocked: false, completed: false),
              (id: 'sort-003', unlocked: false, completed: false),
            ]);
      },
    );

    test(
      'should_expose_failure_and_empty_items_when_load_levels_fails',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel(
          responses: const <Result<List<GameSetup>, AppFailure>>[
            Failure(AppFailure(FailureKind.unavailable)),
          ],
        );

        // Act
        await api.whenLoading();

        // Assert
        api.thenFailureIs(FailureKind.unavailable);
      },
    );

    test(
      'should_return_next_level_setup_when_current_level_is_not_last',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel();
        await api.whenLoading();

        // Act
        api.whenQueryingNextLevel(const LevelId('sort-001'));

        // Assert
        api.thenNextLevelIdIs('sort-002');
      },
    );

    test(
      'should_return_null_when_asking_next_level_after_last_level',
      () async {
        // Arrange
        final api = SortLevelsViewModelTestingApi().givenViewModel();
        await api.whenLoading();

        // Act
        api.whenQueryingNextLevel(const LevelId('sort-003'));

        // Assert
        api.thenNextLevelIdIs(null);
      },
    );
  });
}
