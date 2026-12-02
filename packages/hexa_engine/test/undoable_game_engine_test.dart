import 'package:test/test.dart';

import 'testing_api/undoable_game_engine_testing_api.dart';

// Undo is specified by FR-011, UC-001 (postcondition and BR-001-2) and
// docs/RULES.md §1 and §4 (PR #22). UC-001 is still Draft.
void main() {
  group('FR-011 Undo the last accepted move', () {
    // FR-011, BR-001-2: undo brings back board, score, generator position
    // and turn count of the game before the move.
    test(
      'should_return_to_the_game_before_the_move_when_the_player_undoes_it',
      () async {
        // Arrange
        final game = await UndoableGameEngineTestApi()
            .givenAGameThatHasPlayedOneTurn();

        // Act
        await game.whenThePlayerUndoes();

        // Assert
        game.thenTheUndoSucceeds().thenTheGameIsAsBeforeTheUndoneMove();
      },
    );

    // FR-011: only the last move is undone, not the one before it.
    test('should_undo_only_the_last_move_when_two_moves_were_played', () async {
      // Arrange
      final game = await UndoableGameEngineTestApi()
          .givenAGameThatHasPlayedTwoTurns();

      // Act
      await game.whenThePlayerUndoes();

      // Assert
      game.thenTheUndoSucceeds().thenTheGameIsAsBeforeTheUndoneMove();
    });

    // FR-011, RULES.md §4: the history holds one move, so two consecutive
    // undos are not allowed.
    test(
      'should_refuse_a_second_undo_when_the_last_move_was_already_undone',
      () async {
        // Arrange
        final game = await UndoableGameEngineTestApi()
            .givenTheLastOfTwoTurnsWasUndone();

        // Act
        await game.whenThePlayerUndoes();

        // Assert
        game
            .thenTheUndoIsRefused()
            .thenTheGameIsUnchanged()
            .thenUndoIsNotOffered();
      },
    );

    // FR-011 (boundary): with nothing to undo, undo changes nothing.
    test('should_change_nothing_when_there_is_nothing_to_undo', () async {
      // Arrange
      final game = UndoableGameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerUndoes();

      // Assert
      game
          .thenTheUndoIsRefused()
          .thenUndoIsNotOffered()
          .thenNothingIsPublished();
    });

    // FR-011: an accepted move can be undone.
    test('should_offer_undo_when_a_move_is_accepted', () async {
      // Arrange
      final game = UndoableGameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game.thenUndoIsOffered();
    });

    // RULES.md §1: a rejected move is not recorded in the history.
    test('should_not_offer_undo_when_the_only_move_was_rejected', () async {
      // Arrange
      final game = UndoableGameEngineTestApi().givenAGameWithAnOccupiedCentre();

      // Act
      await game.whenThePlayerPutsAValueOnTheOccupiedCentre();

      // Assert
      game.thenUndoIsNotOffered();
    });

    // RULES.md §1: a rejected move leaves the history as it was.
    test(
      'should_still_undo_the_accepted_move_when_a_later_move_was_rejected',
      () async {
        // Arrange
        final game = await UndoableGameEngineTestApi()
            .givenALaterMoveWasRejected();

        // Act
        await game.whenThePlayerUndoes();

        // Assert
        game.thenTheUndoSucceeds().thenTheGameIsAsBeforeTheUndoneMove();
      },
    );

    // FR-011: a new accepted move after an undo can be undone again.
    test(
      'should_offer_undo_again_when_a_new_move_is_accepted_after_an_undo',
      () async {
        // Arrange
        final game = await UndoableGameEngineTestApi()
            .givenTheOnlyTurnWasUndone();

        // Act
        await game.whenThePlayerPlaysAnotherTurn();

        // Assert
        game.thenUndoIsOffered();
      },
    );

    // FR-009, decision Q1: once the game has ended, undo is refused and
    // changes nothing.
    test('should_refuse_the_undo_when_the_game_has_ended', () async {
      // Arrange
      final game = await UndoableGameEngineTestApi()
          .givenAGameWonOnItsLastMove();

      // Act
      await game.whenThePlayerUndoes();

      // Assert
      game
          .thenTheUndoIsRefused()
          .thenTheGameIsUnchanged()
          .thenUndoIsNotOffered();
    });

    // Decision Q2: undo publishes no event; the caller reads the game.
    test('should_publish_nothing_when_the_player_undoes', () async {
      // Arrange
      final game = await UndoableGameEngineTestApi()
          .givenAGameThatHasPlayedOneTurn();

      // Act
      await game.whenThePlayerUndoes();

      // Assert
      game.thenNothingIsPublished();
    });

    // Class model: MoveCommand runs the base turn a single time.
    test('should_validate_and_apply_the_move_once_when_it_is_played', () async {
      // Arrange
      final game = UndoableGameEngineTestApi().givenAGameOnAnEmptyBoard();

      // Act
      await game.whenThePlayerPutsAValueOnAFreeCell();

      // Assert
      game.thenTheMoveWasValidatedAndAppliedOnce();
    });

    // RULES.md §1 and §4: the Merge limits (3 undos per game, from the 5th
    // accepted move) live outside the core, so the generic engine allows an
    // undo after every move.
    test(
      'should_allow_more_undos_than_merge_does_when_the_engine_is_generic',
      () async {
        // Arrange
        final game = await UndoableGameEngineTestApi()
            .givenMoreUndosThanMergeAllowsWithAFinalMove();

        // Act
        await game.whenThePlayerUndoes();

        // Assert
        game.thenTheUndoSucceeds().thenTheGameIsAsBeforeTheUndoneMove();
      },
    );
  });

  group('BR-001-2 Undo then the same move gives the same result', () {
    // BR-001-2, NFR-008: the generator position is part of the snapshot, so
    // the replayed move spawns the same tile on the same cell.
    test('should_spawn_the_same_tile_on_the_same_cell_when_the_undone_move_is_played_again', () async {
      // Arrange
      final game = await UndoableGameEngineTestApi()
          .givenTheOnlyTurnWasUndone();

      // Act
      await game.whenThePlayerPlaysTheUndoneMoveAgain();

      // Assert
      game.thenTheSameTileSpawnsOnTheSameCell();
    });

    // BR-001-2, FR-003: the turn count is restored, so the replayed move is
    // numbered as the move it replaces.
    test('should_number_the_replayed_move_as_the_undone_one_when_it_is_played_again', () async {
      // Arrange
      final game = await UndoableGameEngineTestApi()
          .givenTheOnlyTurnWasUndone();

      // Act
      await game.whenThePlayerPlaysTheUndoneMoveAgain();

      // Assert
      game.thenEveryPublishedEventCarriesTurn(1);
    });
  });
}
