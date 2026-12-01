import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'fakes/counter_game.dart';
import 'mothers/counter_game_mother.dart';
import 'testing_api/game_engine_testing_api.dart';

void main() {
  group('UC-002 A1 A rejected move changes nothing', () {
    // UC-002 A1: board, score, generator position and turn count stay.
    test('should_leave_the_game_as_it_was_when_the_move_is_rejected', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameWithAnOccupiedCentre();

      // Act
      await game.whenThePlayerPutsAValueOnTheOccupiedCentre();

      // Assert
      game.thenTheGameIsAsItWas().thenTheResultHoldsTheStateBeforeTheMove();
    });

    // UC-002 A1: the player only learns that the move was rejected.
    test('should_publish_only_a_rejection_when_the_move_is_rejected', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameWithAnOccupiedCentre();

      // Act
      await game.whenThePlayerPutsAValueOnTheOccupiedCentre();

      // Assert
      game.thenOnlyARejectionIsPublished(MoveRejected.invalidMoveReason);
    });

    // UC-002 A1: the engine guarantees it even for rules that do not use the
    // turn template and return other events or a changed state.
    test('should_publish_only_the_rejection_and_keep_the_game_when_any_rules_reject_the_move', () async {
      // Arrange
      final game = GameEngineTestApi()
          .givenAGameWhoseRulesRejectWithOtherEventsAndAChangedState();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game
          .thenOnlyARejectionIsPublished(MoveRejected.invalidMoveReason)
          .thenTheGameIsAsItWas();
    });

    // UC-002 A1: a rejection is numbered with the turn the player attempted.
    test('should_number_the_rejection_with_the_attempted_turn_when_the_move_is_rejected', () async {
      // Arrange
      final game = await GameEngineTestApi().givenAGameThatHasPlayedOneTurn();

      // Act
      await game.whenThePlayerRepeatsTheSameMove();

      // Assert
      game.thenTheRejectionCarriesTheAttemptedTurn().thenTheTurnCountIs(1);
    });

    // UC-002 A1: a move is validated once per turn.
    test('should_validate_the_move_once_when_it_is_played', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game.thenTheMoveWasValidatedOnce();
    });
  });

  group('BR-001-2 The state before a turn stays restorable', () {
    // BR-001-2: an accepted turn never changes the state it started from,
    // including the position of its generator.
    test('should_leave_the_state_before_the_turn_untouched_when_the_move_is_accepted', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game
          .thenTheStateBeforeTheTurnIsUntouched()
          .thenTheNewStateHasDrawnFromItsGenerator();
    });

    // BR-001-2, NFR-008: replaying the move from the snapshot spawns the same
    // tile on the same cell.
    test('should_spawn_the_same_tile_on_the_same_cell_when_the_move_is_replayed_from_the_snapshot', () async {
      // Arrange
      final game = await GameEngineTestApi().givenAGameThatHasPlayedOneTurn();

      // Act
      await game.whenTheSameMoveIsReplayedFromTheSnapshot();

      // Assert
      game.thenTheSameTileSpawnsOnTheSameCell();
    });

    // BR-001-2: a variant that draws from the state's own generator is
    // stopped, because undo could not restore the generator.
    test('should_fail_the_turn_when_the_rules_draw_from_the_generator_of_the_state', () {
      // Arrange
      final game = GameEngineTestApi()
          .givenAGameWhoseRulesDrawFromTheStateGenerator();

      // Act
      game.whenTheTurnIsPlayedWithTheCarelessRules();

      // Assert
      game.thenTheTurnFailsWithAStateError();
    });

    // BR-001-2: restoring a snapshot brings back its state, score, turn
    // count and outcome.
    test('should_return_to_the_snapshot_when_the_engine_is_restored', () async {
      // Arrange
      final game = await GameEngineTestApi().givenAGameWonOnItsFirstTurn();

      // Act
      game.whenTheEngineIsRestoredToTheSnapshot();

      // Assert
      game.thenTheGameIsBackAtTheSnapshot().thenTheOutcomeIs(
        GameOutcome.ongoing,
      );
    });
  });

  group('FR-003 Events of an accepted turn', () {
    // FR-003, FR-008: rule events come first, then the new total.
    test(
      'should_publish_the_rule_events_then_the_new_total_when_the_move_scores',
      () async {
        // Arrange
        final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

        // Act
        await game.whenThePlayerPutsAValueOnAFreeCell();

        // Assert
        game
            .thenThePublishedEventsAre([
              ValuePlaced,
              TileSpawned,
              TurnFinished,
              ScoreChanged,
            ])
            .thenTheScoreChangeCarriesTheNewTotal(
              CounterGameMother.scoreAfterPuttingFive(),
            );
      },
    );

    // FR-008: the score grows by the points of the turn.
    test('should_add_the_points_to_the_score_when_the_move_scores', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game
          .thenTheScoreIs(CounterGameMother.scoreAfterPuttingFive())
          .thenTheTurnCountIs(1);
    });

    // FR-008 (boundary): a turn worth no points publishes no score change.
    test(
      'should_not_publish_a_score_change_when_the_move_scores_nothing',
      () async {
        // Arrange
        final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

        // Act
        await game.whenThePlayerPutsZeroOnAFreeCell();

        // Assert
        game.thenNoScoreChangeIsPublished().thenTheScoreIs(
          CounterGameMother.startingScore(),
        );
      },
    );

    // FR-009: the end of the game is published once, after everything else.
    test(
      'should_publish_the_end_once_and_last_when_the_move_wins_the_game',
      () async {
        // Arrange
        final game = GameEngineTestApi().givenAGameOneCellFromVictory();

        // Act
        await game.whenThePlayerFillsTheLastCell();

        // Assert
        game
            .thenThePublishedEventsAre([
              ValuePlaced,
              TurnFinished,
              ScoreChanged,
              GameEnded,
            ])
            .thenTheGameEndedOnceWith(GameOutcome.victory)
            .thenTheOutcomeIs(GameOutcome.victory);
      },
    );

    // FR-009: a defeat is published the same way.
    test('should_publish_a_defeat_when_the_move_loses_the_game', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsZeroOnAFreeCell();

      // Assert
      game
          .thenTheGameEndedOnceWith(GameOutcome.defeat)
          .thenTheOutcomeIs(GameOutcome.defeat);
    });

    // FR-003: every event of a turn carries that turn's number.
    test(
      'should_number_every_event_with_its_turn_when_the_move_is_accepted',
      () async {
        // Arrange
        final game = await GameEngineTestApi().givenAGameThatHasPlayedOneTurn();

        // Act
        await game.whenThePlayerPlaysAnotherTurn();

        // Assert
        game.thenEveryPublishedEventCarriesTurn(2).thenTheTurnCountIs(2);
      },
    );

    // FR-003: a published event keeps its turn when later turns are played.
    test(
      'should_keep_the_turn_of_earlier_events_when_later_turns_are_played',
      () async {
        // Arrange
        final game = await GameEngineTestApi().givenAGameThatHasPlayedOneTurn();

        // Act
        await game.whenThePlayerPlaysAnotherTurn();

        // Assert
        game.thenTheFirstTurnEventsStillCarryTurn(1);
      },
    );

    // FR-003: the turn of a published event cannot be changed.
    test(
      'should_refuse_to_renumber_an_event_when_it_was_already_published',
      () async {
        // Arrange
        final game = await GameEngineTestApi().givenAGameThatHasPlayedOneTurn();

        // Act
        game.whenAPublishedEventIsNumberedAgain();

        // Assert
        game
            .thenTheTurnFailsWithAStateError()
            .thenTheFirstTurnEventsStillCarryTurn(1);
      },
    );

    // FR-003: playing a move returns the new state and what was published.
    test('should_return_the_new_state_and_the_published_events_when_the_move_is_accepted', () async {
      // Arrange
      final game = GameEngineTestApi().givenAGameOneCellFromVictory();

      // Act
      await game.whenThePlayerFillsTheLastCell();

      // Assert
      game.thenThePlayReturnsThePublishedEvents();
    });
  });

  group('FR-009 A finished game', () {
    // FR-009: once the game has ended, no move is accepted.
    test('should_reject_the_move_when_the_game_has_ended', () async {
      // Arrange
      final game = GameEngineTestApi().givenALostGame();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game.thenOnlyARejectionIsPublished(MoveRejected.gameEndedReason);
    });

    // FR-009: a move after the end changes nothing.
    test(
      'should_leave_the_game_as_it_was_when_a_move_is_played_after_the_end',
      () async {
        // Arrange
        final game = GameEngineTestApi().givenALostGame();

        // Act
        await game.whenThePlayerPutsAValueOnAFreeCell();

        // Assert
        game.thenTheGameIsAsItWas().thenTheOutcomeIs(GameOutcome.defeat);
      },
    );
  });
}
