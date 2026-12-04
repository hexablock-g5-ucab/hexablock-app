import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../testing_api/sort_levels_loader_testing_api.dart';

void main() {
  final primarySetup = GameSetup(
    seed: 1001,
    boardRadius: 2,
    levelId: const Some(LevelId('sort-001')),
  );
  final fallbackSetup = GameSetup(
    seed: 1002,
    boardRadius: 2,
    levelId: const Some(LevelId('sort-002')),
  );

  group('FR-018 FallbackLevelSource', () {
    test('should_return_primary_levels_without_calling_fallback_when_primary_succeeds', () async {
      // Arrange
      final api = FallbackLevelSourceTestApi()
        ..givenPrimary(Success([primarySetup]))
        ..givenFallback(Success([fallbackSetup]));

      // Act
      await api.whenLoadingLevels(const GameId('hexa-sort'));

      // Assert
      api.thenReturnedLevelIds(const ['sort-001']).thenFallbackWasNotCalled();
    });

    test(
      'should_use_fallback_levels_when_primary_fails_with_unavailable',
      () async {
        // Arrange
        final api = FallbackLevelSourceTestApi()
          ..givenPrimary(const Failure(AppFailure(FailureKind.unavailable)))
          ..givenFallback(Success([fallbackSetup]));

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenReturnedLevelIds(const [
          'sort-002',
        ]).thenFallbackWasCalledOnce();
      },
    );

    test(
      'should_use_fallback_levels_when_primary_returns_empty_list',
      () async {
        // Arrange
        final api = FallbackLevelSourceTestApi()
          ..givenPrimary(const Success(<GameSetup>[]))
          ..givenFallback(Success([fallbackSetup]));

        // Act
        await api.whenLoadingLevels(const GameId('hexa-sort'));

        // Assert
        api.thenReturnedLevelIds(const [
          'sort-002',
        ]).thenFallbackWasCalledOnce();
      },
    );

    test('should_propagate_unsupported_without_calling_fallback_when_game_has_no_levels', () async {
      // Arrange
      final api = FallbackLevelSourceTestApi()
        ..givenPrimary(const Failure(AppFailure(FailureKind.unsupported)))
        ..givenFallback(Success([fallbackSetup]));

      // Act
      await api.whenLoadingLevels(const GameId('hexa-lines'));

      // Assert
      api.thenFailedWith(FailureKind.unsupported).thenFallbackWasNotCalled();
    });

    test('should_return_fallback_failure_when_both_sources_fail', () async {
      // Arrange
      final api = FallbackLevelSourceTestApi()
        ..givenPrimary(const Failure(AppFailure(FailureKind.unavailable)))
        ..givenFallback(const Failure(AppFailure(FailureKind.invalidInput)));

      // Act
      await api.whenLoadingLevels(const GameId('hexa-sort'));

      // Assert
      api.thenFailedWith(FailureKind.invalidInput).thenFallbackWasCalledOnce();
    });
  });
}
