import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/features/merge/hexa_merge_module.dart';
import 'package:hexablock/presentation/screens/game_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'mothers/merge_ui_mother.dart';
import 'testing_api/hexa_merge_module_testing_api.dart';

void main() {
  group('Hexa Merge · HexaMergeModule & MergeCellRenderer', () {
    testWidgets(
      'should_render_board_target_best_tile_and_six_directions_when_locale_is_en',
      (tester) async {
        // Arrange
        final api = HexaMergeModuleTestingApi(tester);

        // Act
        await api.givenStartedGame(
          setup: MergeUiMother.standardSetup(),
          locale: const Locale('en'),
        );

        // Assert
        api.thenInitialScreenRendered(
          expectedTitle: 'Hexa Merge',
          expectedTargetText: 'Target: 2048',
          expectedHint: 'Swipe in 6 directions or tap an arrow to merge tiles.',
        );
      },
    );

    testWidgets('should_render_spanish_labels_and_hint_when_locale_is_es', (
      tester,
    ) async {
      // Arrange
      final api = HexaMergeModuleTestingApi(tester);

      // Act
      await api.givenStartedGame(
        setup: MergeUiMother.standardSetup(),
        locale: const Locale('es'),
      );

      // Assert
      api.thenInitialScreenRendered(
        expectedTitle: 'Hexa Merge',
        expectedTargetText: 'Meta: 2048',
        expectedHint:
            'Desliza en 6 direcciones o toca una flecha para combinar fichas.',
      );
    });

    testWidgets(
      'should_award_points_and_show_merge_feedback_when_tiles_merge',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester).givenStartedGame(
          setup: MergeUiMother.quickTargetSetup(target: 8),
          factory: MergeUiMother.constantTwosFactory(),
        );

        // Act
        await api.whenSlidingUntilFirstMerge();

        // Assert
        api.thenPointsAwardedAndMergeFeedbackShown(4);
      },
    );

    testWidgets('should_apply_slide_when_flinging_across_swipe_enabled_board', (
      tester,
    ) async {
      // Arrange
      final api = await HexaMergeModuleTestingApi(tester)
          .givenStartedGame(setup: MergeUiMother.standardSetup());

      // Act
      await api.whenSwipingBoardAnyValidAxis();

      // Assert
      api.thenBoardChangedOnSwipe();
    });

    testWidgets(
      'should_show_invalid_slide_feedback_and_keep_score_when_slide_is_noop',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester)
            .givenStartedGame(setup: MergeUiMother.standardSetup());

        // Act
        await api.whenRepeatingLastDirectionAsNoOp();

        // Assert
        api.thenInvalidSlideFeedbackShown(
          'No tiles can move in that direction.',
        );
      },
    );

    testWidgets(
      'should_show_undo_button_and_ready_chip_when_fifth_move_completes',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester)
            .givenStartedGame(setup: MergeUiMother.standardSetup());
        await api.givenAcceptedDirectionTapsPlayed(4);

        // Act
        await api.whenPlayingOneMoreAcceptedSlide();

        // Assert
        api.thenUndoControlsVisible();
      },
    );

    testWidgets(
      'should_restore_previous_board_and_score_when_undo_is_tapped_after_fifth_move',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester)
            .givenStartedGame(setup: MergeUiMother.standardSetup());
        await api.givenAcceptedDirectionTapsPlayed(5);

        // Act
        await api.whenTappingUndoButton();

        // Assert
        api.thenUndoRestoredBoardAndScore();
      },
    );

    testWidgets('should_hide_undo_permanently_after_three_undos_are_consumed', (
      tester,
    ) async {
      // Arrange
      final api = await HexaMergeModuleTestingApi(tester)
          .givenStartedGame(setup: MergeUiMother.standardSetup());
      await api.givenThreeUndosConsumedInUi();

      // Act
      await api.whenPlayingOneMoreAcceptedSlide();

      // Assert
      api.thenUndoControlsPermanentlyHidden();
    });

    testWidgets(
      'should_show_victory_banner_and_lock_board_when_target_is_reached',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester).givenStartedGame(
          setup: MergeUiMother.quickTargetSetup(target: 4),
          factory: MergeUiMother.constantTwosFactory(),
        );

        // Act
        await api.whenSlidingUntilTargetReached();

        // Assert
        api.thenVictoryBannerShownAndBoardLocked();
      },
    );

    testWidgets(
      'should_resume_endless_play_when_tapping_continue_after_reaching_target',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester).givenStartedGame(
          setup: MergeUiMother.quickTargetSetup(target: 4),
          factory: MergeUiMother.constantTwosFactory(),
        );
        await api.givenMergedUntilTargetReached();

        // Act
        await api.whenTappingContinueAfterVictory();

        // Assert
        api.thenPlayResumedEndlessAfterVictory();
      },
    );

    testWidgets(
      'should_show_defeat_panel_and_lock_board_when_radius_one_fills_without_merges',
      (tester) async {
        // Arrange
        final api = await HexaMergeModuleTestingApi(tester).givenStartedGame(
          setup: MergeUiMother.distinctDefeatSetup(),
          factory: MergeUiMother.distinctTilesFactory(),
        );

        // Act
        await api.whenFillingDistinctRadiusOneBoard();

        // Assert
        api.thenDefeatPanelShownAndBoardLocked();
      },
    );

    testWidgets('should_paint_low_mid_target_and_super_tiles_without_error', (
      tester,
    ) async {
      // Arrange
      final api = HexaMergeModuleTestingApi(tester);

      // Act
      await api.whenPaintingTileValues(const [2, 64, 2048, 4096]);

      // Assert
      api.thenTilesRenderedWithoutError();
    });

    test(
      'should_expose_highscore_catalog_metadata_and_typed_screen_builder',
      () {
        // Arrange
        const module = HexaMergeModule();
        final providers = AppProviders(extraModules: const [module]);

        // Act
        final screen = module.buildScreenWith(
          createViewModel: providers.createViewModel,
          setup: MergeUiMother.standardSetup(),
        );

        // Assert
        expect(module.id, HexaMergeFactory.gameId);
        expect(module.name, 'Hexa Merge');
        expect(module.progressKind, ProgressKind.highScore);
        expect(module.defaultBoardRadius, HexaMergeFactory.defaultBoardRadius);
        expect(module.levelParser, const None<ILevelParser>());
        expect(screen, isA<GameScreen<Slide>>());
      },
    );
  });
}
