import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/features/sort/hexa_sort_module.dart';
import 'package:hexablock/features/sort/sort_cell_renderer.dart';
import 'package:material_ui/material_ui.dart';

import 'mothers/sort_ui_mother.dart';
import 'testing_api/hexa_sort_module_testing_api.dart';

void main() {
  group('Hexa Sort · HexaSortModule & SortCellRenderer', () {
    test('should_expose_sort_catalog_metadata_and_level_parser_when_module_is_inspected', () {
      // Arrange
      final module = HexaSortModule(
        clockFactory: FakeClock.new,
        levelParser: const SortLevelParser(),
      );

      // Act
      final parser = module.levelParser;

      // Assert
      expect(module.id, const GameId('hexa-sort'));
      expect(module.progressKind, ProgressKind.levels);
      expect(module.defaultBoardRadius, 2);
      expect(module.scoreKey, const Key('sort-score'));
      expect(parser, isA<Some<ILevelParser>>());
      expect((parser as Some<ILevelParser>).value, isA<SortLevelParser>());
    });

    test('should_expose_none_level_parser_when_no_parser_is_injected', () {
      // Arrange
      final module = HexaSortModule(clockFactory: FakeClock.new);

      // Act
      final parser = module.levelParser;

      // Assert
      expect(parser, isA<None<ILevelParser>>());
    });

    testWidgets(
      'should_render_score_goal_board_and_three_tray_slots_when_score_level_starts',
      (WidgetTester tester) async {
        // Arrange
        final api = HexaSortModuleTestingApi(tester);

        // Act
        await api.givenStartedGame(setup: SortUiMother.scoreLevel());

        // Assert
        api
            .thenScoreGoalRendered('Goal: 0/100 pts')
            .thenAllThreeTraySlotsRendered()
            .thenFeedbackShows('Choose a stack, then tap an empty cell.');
      },
    );

    testWidgets(
      'should_render_color_goal_progress_when_colors_cleared_level_starts',
      (WidgetTester tester) async {
        // Arrange
        final api = HexaSortModuleTestingApi(tester);

        // Act
        await api.givenStartedGame(setup: SortUiMother.colorsGoalLevel());

        // Assert
        api.thenColorGoalChipsRendered(const <TileColor>[
          TileColor.red,
          TileColor.blue,
        ]).thenAllThreeTraySlotsRendered();
      },
    );

    testWidgets(
      'should_place_selected_stack_on_empty_cell_and_clear_slot_when_tapped',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester)
            .givenStartedGame(setup: SortUiMother.scoreLevel());
        await api.givenSlotSelected(0);

        // Act
        await api.whenTappingCell(const HexCoord(0, 0));

        // Assert
        api.thenTraySlotCleared(0);
      },
    );

    testWidgets(
      'should_place_stack_on_empty_cell_when_dragged_from_tray_slot',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester)
            .givenStartedGame(setup: SortUiMother.scoreLevel());

        // Act
        await api.whenDraggingSlotToCell(0, const HexCoord(0, 0));

        // Assert
        api.thenTraySlotCleared(0);
      },
    );

    testWidgets(
      'should_show_choose_stack_hint_when_tapping_board_without_selection',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester)
            .givenStartedGame(setup: SortUiMother.scoreLevel());

        // Act
        await api.whenTappingCell(const HexCoord(0, 0));

        // Assert
        api.thenFeedbackShows('Choose a stack first.');
      },
    );

    testWidgets(
      'should_show_invalid_placement_feedback_when_tapping_occupied_cell',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester)
            .givenStartedGame(setup: SortUiMother.scoreLevel());
        await api.givenStackPlacedAt(0, const HexCoord(0, 0));
        await api.givenSlotSelected(1);

        // Act
        await api.whenTappingCell(const HexCoord(0, 0));

        // Assert
        api.thenFeedbackShows(
          'That cell is already occupied. Choose an empty cell.',
        );
      },
    );

    testWidgets('should_show_victory_panel_when_level_goal_is_met', (
      WidgetTester tester,
    ) async {
      // Arrange
      final api = await HexaSortModuleTestingApi(tester)
          .givenStartedGame(setup: SortUiMother.victoryInTwoMovesSetup());
      await api.givenStackPlacedAt(0, const HexCoord(0, 0));
      await api.givenSlotSelected(1);

      // Act
      await api.whenTappingCell(const HexCoord(1, 0));

      // Assert
      api.thenVictoryPanelVisible();
    });

    testWidgets('should_disable_board_gestures_when_game_reaches_victory', (
      WidgetTester tester,
    ) async {
      // Arrange
      final api = await HexaSortModuleTestingApi(tester)
          .givenStartedGame(setup: SortUiMother.victoryInTwoMovesSetup());
      await api.givenStackPlacedAt(0, const HexCoord(0, 0));
      await api.givenSlotSelected(1);

      // Act
      await api.whenTappingCell(const HexCoord(1, 0));

      // Assert
      api.thenBoardGesturesDisabled();
    });

    testWidgets(
      'should_show_stacks_cleared_feedback_when_stack_clears_before_goal_is_met',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester).givenStartedGame(
          setup: SortUiMother.victoryInTwoMovesSetup(target: 250),
        );
        await api.givenStackPlacedAt(0, const HexCoord(0, 0));
        await api.givenSlotSelected(1);

        // Act
        await api.whenTappingCell(const HexCoord(1, 0));

        // Assert
        api.thenFeedbackShows('1 stack cleared');
      },
    );

    testWidgets(
      'should_show_defeat_panel_when_board_fills_without_meeting_goal',
      (WidgetTester tester) async {
        // Arrange
        final api = await HexaSortModuleTestingApi(tester)
            .givenStartedGame(setup: SortUiMother.defeatInSevenMovesSetup());
        await api.givenSixCellsFilledForDefeat();
        await api.givenSlotSelected(0);

        // Act
        await api.whenTappingCell(SortUiMother.radius1Order[6]);

        // Assert
        api.thenDefeatPanelVisible();
      },
    );

    testWidgets(
      'should_paint_layered_chips_and_count_badge_without_error_when_renderer_paints_stack',
      (WidgetTester tester) async {
        // Arrange
        final api = HexaSortModuleTestingApi(tester);

        // Act
        final bytes = await tester.runAsync(() async {
          final picture = api.whenPaintingCellWithRenderer(
            stack: SortUiMother.multiColorStack(),
          );
          final image = await picture.toImage(64, 72);
          final data = await image.toByteData();
          image.dispose();
          picture.dispose();
          return data;
        });

        // Assert
        expect(bytes, isNotNull);
        expect(bytes!.lengthInBytes, greaterThan(0));
        expect(bytes.buffer.asUint8List().any((b) => b != 0), isTrue);
      },
    );

    test('should_display_top_color_run_instead_of_total_length_on_mixed_sort_stack', () {
      // Arrange: bottom blue chip + 9 top red chips (length 10, topRun 9)
      final mixedStack = ColorStack(<TileColor>[
        TileColor.blue,
        ...List<TileColor>.filled(9, TileColor.red),
      ]);

      // Act
      final badgeCount = SortCellRenderer.badgeCountFor(mixedStack);

      // Assert
      expect(mixedStack.length, 10);
      expect(badgeCount, 9);
    });

    test('should_map_victory_and_end_events_in_sort_sounds', () {
      // Arrange
      final module = HexaSortModule(clockFactory: FakeClock.new);

      // Act
      final sounds = module.sounds;

      // Assert
      expect(sounds[GameEnded], 'audio/sort_end.wav');
      expect(sounds[GoalReached], 'audio/sort_end.wav');
    });
  });
}
