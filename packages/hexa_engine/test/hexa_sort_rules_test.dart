import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'mothers/sort_mother.dart';
import 'testing_api/sort_testing_api.dart';

// RULES.md §2 & §5: Hexa Sort color stacks, clockwise cascade, partial transfer,
// stack clearing at 10, < 10s streak, TimeTiers, goals, and builder/factory.
void main() {
  group('Group 1 · ColorStack and PlaceStack invariants', () {
    test('should_reject_color_stack_when_chips_list_is_empty', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenConstructingStack(const <TileColor>[]);

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_expose_top_color_and_top_run_when_stack_has_bands', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenConstructingStack(const [
        TileColor.green,
        TileColor.red,
        TileColor.red,
        TileColor.red,
      ]);

      // Assert
      api.thenTopIs(TileColor.red, 3);
    });

    test('should_remove_requested_chips_and_preserve_remainder_when_taking_partial_run', () {
      // Arrange
      final api = SortTestApi().givenStack(
        SortMother.mixedStack(const [
          TileColor.green,
          TileColor.red,
          TileColor.red,
          TileColor.red,
        ]),
      );

      // Act
      api.whenTakingTopRun(maxCount: 2);

      // Assert
      api.thenTakenAndRemainingAre(
        taken: const [TileColor.red, TileColor.red],
        remaining: SortMother.mixedStack(const [
          TileColor.green,
          TileColor.red,
        ]),
      );
    });

    test(
      'should_return_null_remainder_when_taking_entire_monochrome_stack',
      () {
        // Arrange
        final api = SortTestApi().givenStack(
          SortMother.stackOf(TileColor.blue, 3),
        );

        // Act
        api.whenTakingTopRun();

        // Assert
        api.thenTakenAndRemainingAre(
          taken: const [TileColor.blue, TileColor.blue, TileColor.blue],
          remaining: null,
        );
      },
    );

    test('should_reject_take_top_run_when_max_count_is_zero', () {
      // Arrange
      final api = SortTestApi().givenStack(
        SortMother.stackOf(TileColor.red, 3),
      );

      // Act
      api.whenTakingTopRun(maxCount: 0);

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_reject_take_top_run_when_max_count_exceeds_top_run', () {
      // Arrange
      final api = SortTestApi().givenStack(
        SortMother.stackOf(TileColor.red, 3),
      );

      // Act
      api.whenTakingTopRun(maxCount: 4);

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_append_chips_on_top_when_pushing_non_empty_chips', () {
      // Arrange
      final api = SortTestApi().givenStack(
        SortMother.stackOf(TileColor.green, 2),
      );

      // Act
      api.whenPushingChips(const [TileColor.red, TileColor.red]);

      // Assert
      api.thenTopIs(TileColor.red, 2);
    });

    test('should_reject_push_when_incoming_chips_are_empty', () {
      // Arrange
      final api = SortTestApi().givenStack(
        SortMother.stackOf(TileColor.green, 2),
      );

      // Act
      api.whenPushingChips(const <TileColor>[]);

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_reject_place_stack_when_elapsed_time_is_negative', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenConstructingMove(at: const Duration(seconds: -1));

      // Assert
      api.thenArgumentWasRejected();
    });
  });

  group('Group 2 · Transfer direction and ExistingToPlacedPolicy', () {
    test('should_transfer_smaller_top_run_into_larger_neighbor_stack', () {
      // Arrange
      final api = SortTestApi().givenEngineWithState(
        SortMother.smallerMeetsLarger(),
      );

      // Act
      api.whenPlacingStack();

      // Assert
      api
          .thenStackTransferredEmitted(
            from: SortMother.center,
            to: SortMother.east,
            color: TileColor.red,
          )
          .thenBoardCellIsEmpty(SortMother.center)
          .thenBoardCellEquals(
            SortMother.east,
            SortMother.stackOf(TileColor.red, 8),
          );
    });

    test(
      'should_transfer_existing_stack_into_placed_stack_when_top_runs_tie',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(
          SortMother.tieWithExisting(),
        );

        // Act
        api.whenPlacingStack();

        // Assert
        api
            .thenStackTransferredEmitted(
              from: SortMother.east,
              to: SortMother.center,
              color: TileColor.blue,
            )
            .thenBoardCellIsEmpty(SortMother.east)
            .thenBoardCellEquals(
              SortMother.center,
              SortMother.stackOf(TileColor.blue, 6),
            );
      },
    );

    test('should_transfer_clockwise_neighbor_into_scanned_stack_on_later_cascade_tie', () {
      // Arrange
      final api = SortTestApi().givenEngineWithState(SortMother.laterStepTie());

      // Act
      api.whenPlacingStack();

      // Assert
      api
          .thenStackTransferredEmitted(
            from: SortMother.east,
            to: SortMother.northEast,
            color: TileColor.blue,
          )
          .thenBoardCellIsEmpty(SortMother.east)
          .thenBoardCellEquals(
            SortMother.northEast,
            SortMother.stackOf(TileColor.blue, 6),
          );
    });
  });

  group('Group 3 · Partial transfer and complete 10 clearing', () {
    test(
      'should_transfer_only_needed_chips_to_reach_ten_and_leave_surplus',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(
          SortMother.partialTransferToTen(),
        );

        // Act
        api.whenPlacingStack();

        // Assert
        api
            .thenStackCompletedEmitted(TileColor.red)
            .thenBoardCellIsEmpty(SortMother.east)
            .thenBoardCellEquals(
              SortMother.center,
              SortMother.stackOf(TileColor.red, 2),
            )
            .thenClearedEquals({TileColor.red: 10})
            .thenPointsEqual(100);
      },
    );

    test('should_remove_entire_stack_including_underlying_colors_when_reaching_ten', () {
      // Arrange
      final api = SortTestApi().givenEngineWithState(
        SortMother.mixedStackCompletingTen(),
      );

      // Act
      api.whenPlacingStack();

      // Assert
      api
          .thenBoardCellIsEmpty(SortMother.east)
          .thenBoardCellIsEmpty(SortMother.center)
          .thenClearedEquals({TileColor.red: 10, TileColor.green: 2})
          .thenPointsEqual(120);
    });
  });

  group('Group 4 · Clockwise scan order and FIFO chain cascade', () {
    test(
      'should_scan_northEast_before_east_following_strict_clockwise_order',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(
          SortMother.clockwiseTieBetweenNorthEastAndEast(),
        );

        // Act
        api.whenPlacingStack();

        // Assert
        api
            .thenStackTransferredEmitted(
              from: SortMother.center,
              to: SortMother.northEast,
              color: TileColor.red,
            )
            .thenBoardCellIsEmpty(SortMother.northEast)
            .thenBoardCellEquals(
              SortMother.east,
              SortMother.stackOf(TileColor.red, 6),
            );
      },
    );

    test('should_continue_cascade_when_cleared_top_exposes_matching_underlying_color', () {
      // Arrange
      final api = SortTestApi().givenEngineWithState(
        SortMother.multiStepChainCascade(),
      );

      // Act
      api.whenPlacingStack(at: const Duration(seconds: 5));

      // Assert
      api
          .thenStackCompletedEmitted(TileColor.red)
          .thenStackCompletedEmitted(TileColor.blue)
          .thenBoardCellIsEmpty(SortMother.center)
          .thenBoardCellIsEmpty(SortMother.northEast)
          .thenBoardCellIsEmpty(SortMother.east)
          .thenClearedEquals({TileColor.red: 10, TileColor.blue: 10})
          .thenPointsEqual(300);
    });
  });

  group('Group 5 · Tray refill and rejected placements', () {
    test('should_reject_move_without_side_effects_when_cell_is_occupied', () {
      // Arrange
      final api = SortTestApi().givenEngineWithState(
        SortMother.smallerMeetsLarger(),
      );

      // Act
      api.whenPlacingStack(coord: SortMother.east);

      // Assert
      api.thenMoveWasRejectedWithoutSideEffects();
    });

    test('should_reject_move_without_side_effects_when_tray_slot_is_empty', () {
      // Arrange
      final api = SortTestApi()
          .givenEngineWithState(SortMother.emptyState())
          .givenMovePlayed(trayIndex: 0, coord: SortMother.west);

      // Act
      api.whenPlacingStack(trayIndex: 0, coord: SortMother.center);

      // Assert
      api.thenMoveWasRejectedWithoutSideEffects();
    });

    test(
      'should_reject_move_without_side_effects_when_coord_is_outside_board',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(SortMother.emptyState());

        // Act
        api.whenPlacingStack(coord: SortMother.outsideBoard);

        // Assert
        api.thenMoveWasRejectedWithoutSideEffects();
      },
    );

    test('should_reject_move_when_elapsed_time_moves_backwards', () {
      // Arrange
      final api = SortTestApi()
          .givenEngineWithState(SortMother.emptyState())
          .givenMovePlayed(
            trayIndex: 0,
            coord: SortMother.west,
            at: const Duration(seconds: 10),
          );

      // Act
      api.whenPlacingStack(
        trayIndex: 1,
        coord: SortMother.center,
        at: const Duration(seconds: 9),
      );

      // Assert
      api.thenMoveWasRejectedWithoutSideEffects();
    });

    test('should_not_refill_tray_when_two_of_three_stacks_are_placed', () {
      // Arrange
      final api = SortTestApi()
          .givenEngineWithState(SortMother.emptyState())
          .givenMovePlayed(trayIndex: 0, coord: SortMother.west);

      // Act
      api.whenPlacingStack(trayIndex: 1, coord: SortMother.east);

      // Assert
      api.thenTrayNullCountIs(2);
    });

    test('should_refill_all_three_tray_slots_deterministically_when_third_stack_is_placed', () {
      // Arrange
      final api = SortTestApi()
          .givenEngineWithState(SortMother.emptyState())
          .givenMovePlayed(trayIndex: 0, coord: SortMother.west)
          .givenMovePlayed(trayIndex: 1, coord: SortMother.east);

      // Act
      api.whenPlacingStack(trayIndex: 2, coord: SortMother.center);

      // Assert
      api
          .thenTrayNullCountIs(0)
          .thenTrayRefilledDeterministicallyFromSameSeed();
    });
  });

  group('Group 6 · Streak scoring and TimeTiers bonus', () {
    test('should_double_points_when_second_clear_occurs_under_ten_seconds', () {
      // Arrange
      final api = SortTestApi()
          .givenEngineWithState(SortMother.twoClearsAcrossTurns())
          .givenMovePlayed(
            trayIndex: 0,
            coord: SortMother.center,
            at: const Duration(seconds: 5),
          );

      // Act
      api.whenPlacingStack(
        trayIndex: 1,
        coord: SortMother.west,
        at: const Duration(seconds: 14),
      );

      // Assert
      api.thenPointsEqual(300).thenEngineScoreEquals(300);
    });

    test(
      'should_award_base_points_when_second_clear_occurs_at_ten_seconds',
      () {
        // Arrange
        final api = SortTestApi()
            .givenEngineWithState(SortMother.twoClearsAcrossTurns())
            .givenMovePlayed(
              trayIndex: 0,
              coord: SortMother.center,
              at: const Duration(seconds: 5),
            );

        // Act
        api.whenPlacingStack(
          trayIndex: 1,
          coord: SortMother.west,
          at: const Duration(seconds: 15),
        );

        // Assert
        api.thenPointsEqual(200).thenEngineScoreEquals(200);
      },
    );

    for (final tier in const <(String, Duration, int)>[
      ('up_to_one_minute', Duration(seconds: 60), 100),
      ('up_to_two_and_a_half_minutes', Duration(seconds: 150), 50),
      ('up_to_five_minutes', Duration(seconds: 300), 10),
      ('over_five_minutes', Duration(seconds: 301), 0),
    ]) {
      test('should_award_${tier.$3}_bonus_when_elapsed_is_${tier.$1}', () {
        // Arrange
        final api = SortTestApi();

        // Act
        api.whenEvaluatingTimeBonus(tier.$2);

        // Assert
        api.thenTimeBonusIs(tier.$3);
      });
    }

    test('should_reject_time_tiers_when_elapsed_is_negative', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenEvaluatingTimeBonus(const Duration(seconds: -1));

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_add_time_bonus_only_on_the_turn_that_meets_the_goal', () {
      // Arrange
      final api = SortTestApi();
      final before = SortMother.emptyState(
        goal: ScoreGoal(100),
        points: 0,
        elapsed: const Duration(seconds: 30),
      );
      final after = SortMother.emptyState(
        goal: ScoreGoal(100),
        points: 100,
        elapsed: const Duration(seconds: 45),
      );

      // Act
      api.whenScoringTransition(before: before, after: after);

      // Assert
      api.thenScoringDeltaIs(200);
    });

    test('should_not_add_time_bonus_again_when_goal_was_already_met', () {
      // Arrange
      final api = SortTestApi();
      final before = SortMother.emptyState(
        goal: ScoreGoal(100),
        points: 100,
        elapsed: const Duration(seconds: 45),
      );
      final after = SortMother.emptyState(
        goal: ScoreGoal(100),
        points: 200,
        elapsed: const Duration(seconds: 50),
      );

      // Act
      api.whenScoringTransition(before: before, after: after);

      // Assert
      api.thenScoringDeltaIs(100);
    });
  });

  group('Group 7 · Level goals, victory/defeat priority, builder and factory', () {
    test('should_reject_score_goal_when_target_is_less_than_one', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenConstructingScoreGoal(0);

      // Assert
      api.thenArgumentWasRejected();
    });

    test('should_reject_colors_cleared_goal_when_required_map_is_empty', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenConstructingColorsGoal(const <TileColor, int>{});

      // Assert
      api.thenArgumentWasRejected();
    });

    test(
      'should_reject_colors_cleared_goal_when_required_count_is_less_than_one',
      () {
        // Arrange
        final api = SortTestApi();

        // Act
        api.whenConstructingColorsGoal(const {TileColor.red: 0});

        // Assert
        api.thenArgumentWasRejected();
      },
    );

    test('should_compute_progress_and_completion_for_colors_cleared_goal', () {
      // Arrange
      final api = SortTestApi();
      final goal = ColorsClearedGoal(const {
        TileColor.red: 10,
        TileColor.green: 10,
      });
      final state = SortMother.emptyState(
        goal: goal,
        cleared: const {TileColor.red: 15, TileColor.green: 5},
      );

      // Act
      api.whenEvaluatingGoal(goal, state);

      // Assert (capped per-color contribution: 10 + 5 of 20 = 0.75, not met)
      api.thenGoalMetAndProgress(isMet: false, progress: 0.75);
    });

    test(
      'should_evaluate_victory_before_defeat_when_last_free_cell_meets_goal',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(
          SortMother.lastCellVictoryOverDefeat(),
        );

        // Act
        api.whenPlacingStack(at: const Duration(seconds: 30));

        // Assert
        api.thenOutcomeIs(GameOutcome.victory).thenEngineScoreEquals(200);
      },
    );

    test('should_evaluate_victory_before_defeat_when_board_is_full_and_goal_is_met', () {
      // Arrange
      final api = SortTestApi();
      final state = SortMother.fullBoardWithMetGoal();

      // Act
      api.whenEvaluatingRulesOutcome(state);

      // Assert
      api.thenEvaluatedOutcomeIs(GameOutcome.victory);
    });

    test(
      'should_evaluate_defeat_when_board_is_full_and_tray_still_has_stacks',
      () {
        // Arrange
        final api = SortTestApi().givenEngineWithState(
          SortMother.fullBoardDefeat(),
        );

        // Act
        api.whenPlacingStack();

        // Assert
        api.thenOutcomeIs(GameOutcome.defeat);
      },
    );

    test('should_build_setup_when_sort_level_builder_has_valid_inputs', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenBuildingLevel(
        levelId: const LevelId('sort-008'),
        boardRadius: 2,
        goal: ColorsClearedGoal(const {TileColor.red: 30, TileColor.blue: 30}),
        colors: const [TileColor.red, TileColor.blue, TileColor.green],
        seed: 1008,
      );

      // Assert
      api.thenSetupBuiltSuccessfully(
        levelId: const LevelId('sort-008'),
        seed: 1008,
        boardRadius: 2,
      );
    });

    test('should_reject_level_builder_when_required_goal_is_missing', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenBuildingLevel(omitGoal: true);

      // Assert
      api.thenStateErrorWasThrown();
    });

    test(
      'should_reject_level_builder_when_fewer_than_two_unique_colors_given',
      () {
        // Arrange
        final api = SortTestApi();

        // Act
        api.whenBuildingLevel(colors: const [TileColor.red, TileColor.red]);

        // Assert
        api.thenArgumentWasRejected();
      },
    );

    test(
      'should_reject_level_builder_when_goal_color_is_missing_from_palette',
      () {
        // Arrange
        final api = SortTestApi();

        // Act
        api.whenBuildingLevel(
          goal: ColorsClearedGoal(const {TileColor.purple: 10}),
          colors: const [TileColor.red, TileColor.blue],
        );

        // Assert
        api.thenArgumentWasRejected();
      },
    );

    test('should_reject_level_builder_when_board_radius_is_zero', () {
      // Arrange
      final api = SortTestApi();

      // Act
      api.whenBuildingLevel(boardRadius: 0);

      // Assert
      api.thenArgumentWasRejected();
    });

    test(
      'should_create_empty_board_and_three_seeded_stacks_via_hexa_sort_factory',
      () {
        // Arrange & Act
        final api = SortTestApi().givenInitialStateFromFactory(
          goal: ScoreGoal(200),
        );

        // Assert
        api.thenFactoryCreatesEmptyBoardAndThreeStacks();
      },
    );
  });
}
