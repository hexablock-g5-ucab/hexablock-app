import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verifies that `GameScreen` and screen files never construct `GameEngine`
/// or variant rule classes directly, enforcing the Clean Architecture flow:
/// GameScreen -> GameViewModel -> GameServiceFacade -> UseCase -> GameSession.
void main() {
  group('Architecture · presentation layer boundaries', () {
    test(
      'should_never_construct_game_engine_or_variant_rules_inside_screens',
      () {
        // Arrange
        final forbidden = RegExp(
          r'\b(GameEngine|UndoableGameEngine|HexaLinesRules|LinesComboScoring|LinesStreakBonus|SeededRandomPieceSource|SeededRandom)\s*\(',
        );
        final screens = Directory('lib/presentation/screens')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'));

        // Act
        final offenders = [
          for (final f in screens)
            if (forbidden.hasMatch(f.readAsStringSync())) f.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason:
              'Presentation screens must go through GameViewModel and UseCases',
        );
      },
    );

    test(
      'should_keep_shared_game_screen_and_view_model_free_of_variant_types',
      () {
        // Arrange
        final variantSpecific = RegExp(
          r'\b(HexaLinesFactory|HexaLinesRules|LinesState|LinesCleared|LinesComboScoring|LinesStreakBonus)\b',
        );
        final sharedFiles = [
          File('lib/presentation/screens/game_screen.dart'),
          File('lib/presentation/game/game_view_model.dart'),
          File('lib/presentation/game/game_ui_models.dart'),
          File('lib/presentation/game/game_service_facade.dart'),
          File('lib/presentation/game/hex_board_view.dart'),
        ];

        // Act
        final offenders = [
          for (final file in sharedFiles)
            if (variantSpecific.hasMatch(file.readAsStringSync())) file.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason: 'Shared presentation classes must remain variant-agnostic',
        );
      },
    );

    // UC-003 / FR-015: the auth screens reach the API only through use cases
    test(
      'should_keep_auth_view_models_and_screens_free_of_gateways_and_http',
      () {
        // Arrange
        final forbidden = RegExp(
          r'''(package:hexa_infrastructure/|package:dio/|\bIAuthGateway\b|\bISessionStore\b|\bIProgressGateway\b|\bIProgressRepository\b)''',
        );
        final authFiles = [
          ...Directory('lib/presentation/auth')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')),
          File('lib/presentation/screens/sign_in_screen.dart'),
          File('lib/presentation/screens/register_screen.dart'),
          File('lib/presentation/screens/account_screen.dart'),
        ];

        // Act
        final offenders = [
          for (final file in authFiles)
            if (forbidden.hasMatch(file.readAsStringSync())) file.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason:
              'Auth presentation must go through LoginUseCase, '
              'RegisterUseCase, SyncProgressUseCase, HasSessionUseCase '
              'and SignOutUseCase',
        );
      },
    );

    test(
      'should_keep_feature_modules_and_screens_free_of_infrastructure_imports',
      () {
        // Arrange
        final featuresDir = Directory('lib/features');
        final forbidden = RegExp(r'package:hexa_infrastructure/');
        final featureFiles = featuresDir.existsSync()
            ? featuresDir
                  .listSync(recursive: true)
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.dart'))
            : const Iterable<File>.empty();

        // Act
        final offenders = [
          for (final file in featureFiles)
            if (forbidden.hasMatch(file.readAsStringSync())) file.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason:
              'Feature presentation layer must depend on composition injection '
              'rather than hexa_infrastructure',
        );
      },
    );

    test('should_never_construct_game_engine_or_variant_rules_inside_feature_screens', () {
      // Arrange
      final featuresDir = Directory('lib/features');
      final forbidden = RegExp(
        r'\b(GameEngine|UndoableGameEngine|HexaLinesRules|HexaSortRules|HexaMergeRules|SeededRandom)\s*\(',
      );
      final featureScreens = featuresDir.existsSync()
          ? featuresDir
                .listSync(recursive: true)
                .whereType<File>()
                .where(
                  (f) =>
                      f.path.endsWith('_screen.dart') ||
                      f.path.endsWith('_view_model.dart'),
                )
          : const Iterable<File>.empty();

      // Act
      final offenders = [
        for (final file in featureScreens)
          if (forbidden.hasMatch(file.readAsStringSync())) file.path,
      ];

      // Assert
      expect(
        offenders,
        isEmpty,
        reason:
            'Feature screens and ViewModels must delegate engine creation '
            'to use cases and modules',
      );
    });

    // AGENTS.md, UC-003 difference 6 (resolved in P11-d), UC-004 Flow C: the
    // presentation reaches the stores and gateways only through use cases
    // decorated with LoggingUseCase, never through a port or an AppProviders
    // accessor that hands one out
    test(
      'should_keep_presentation_and_features_free_of_store_and_gateway_ports',
      () {
        // Arrange
        final forbidden = RegExp(
          r'\b(IProgressRepository|IScoreQueue|ISessionStore|IAuthGateway|IProgressGateway|ILeaderboardGateway'
          r'|progressRepository|scoreQueue|sessionStore|loadBestScore|loadCompletedLevelCount)\b',
        );
        final files = [
          for (final dir in ['lib/presentation', 'lib/features'])
            ...Directory(dir)
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart')),
        ];

        // Act
        final offenders = [
          for (final file in files)
            if (forbidden.hasMatch(file.readAsStringSync())) file.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason:
              'Presentation and features must read and write the stores '
              'through LoggingUseCase-decorated use cases, not ports',
        );
      },
    );

    // UC-005 / FR-017: the leaderboard reaches the API only through
    // GetLeaderboardUseCase, and never sends pending scores (D8)
    test(
      'should_keep_leaderboard_view_model_and_screen_free_of_gateways_and_http',
      () {
        // Arrange
        final forbidden = RegExp(
          r'''(package:hexa_infrastructure/|package:dio/|\bILeaderboardGateway\b|\bIScoreQueue\b|\bSyncLeaderboardUseCase\b)''',
        );
        final leaderboardFiles = [
          ...Directory('lib/presentation/leaderboard')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')),
          File('lib/presentation/screens/leaderboard_screen.dart'),
        ];

        // Act
        final offenders = [
          for (final file in leaderboardFiles)
            if (forbidden.hasMatch(file.readAsStringSync())) file.path,
        ];

        // Assert
        expect(
          offenders,
          isEmpty,
          reason:
              'Leaderboard presentation must go through GetLeaderboardUseCase',
        );
      },
    );
  });
}
