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
              'RegisterUseCase and SyncProgressUseCase',
        );
      },
    );
  });
}
