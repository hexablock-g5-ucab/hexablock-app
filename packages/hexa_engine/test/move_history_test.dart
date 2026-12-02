import 'package:test/test.dart';

import 'mothers/move_history_mother.dart';
import 'testing_api/move_history_testing_api.dart';

// The history behind FR-011 and the class model's Memento: undo moves an
// entry to the redo stack and a new move empties that stack.
void main() {
  group('FR-011 Move history', () {
    // FR-011 (boundary): an empty history has nothing to undo.
    test(
      'should_give_nothing_when_the_history_is_empty_and_a_move_is_undone',
      () {
        // Arrange
        final history = MoveHistoryTestApi().givenAHistoryOfOneMove();

        // Act
        history.whenTheLastMoveIsUndone();

        // Assert
        history.thenNothingIsGiven().thenUndoIsNotOffered();
      },
    );

    // FR-011: undo gives back the move recorded last.
    test('should_give_back_the_last_move_when_it_is_undone', () {
      // Arrange
      final history = MoveHistoryTestApi()
          .givenAHistoryOfOneMove()
          .givenTheFirstMoveWasRecorded();

      // Act
      history.whenTheLastMoveIsUndone();

      // Assert
      history.thenTheLastRecordedMoveIsGiven();
    });

    // FR-011, RULES.md §4: with capacity 1 only the last move is kept.
    test('should_keep_only_the_last_move_when_the_capacity_is_one', () {
      // Arrange
      final history = MoveHistoryTestApi()
          .givenAHistoryOfOneMove()
          .givenTheFirstMoveWasRecorded()
          .givenTheSecondMoveWasRecorded();

      // Act
      history.whenEveryKeptMoveIsUndone();

      // Assert
      history.thenOnlyTheLastMovesWereKept(1);
    });

    // FR-011 (boundary): a larger capacity keeps that many moves, latest
    // first.
    test(
      'should_keep_the_last_two_moves_latest_first_when_the_capacity_is_two',
      () {
        // Arrange
        final history = MoveHistoryTestApi()
            .givenAHistoryOfTwoMoves()
            .givenTheFirstMoveWasRecorded()
            .givenTheSecondMoveWasRecorded()
            .givenTheThirdMoveWasRecorded();

        // Act
        history.whenEveryKeptMoveIsUndone();

        // Assert
        history.thenOnlyTheLastMovesWereKept(2);
      },
    );

    // Class model: an undone move waits on the redo stack.
    test('should_offer_redo_and_not_undo_when_the_only_move_was_undone', () {
      // Arrange
      final history = MoveHistoryTestApi()
          .givenAHistoryOfOneMove()
          .givenTheFirstMoveWasRecorded();

      // Act
      history.whenTheLastMoveIsUndone();

      // Assert
      history.thenUndoIsNotOffered().thenRedoIsOffered();
    });

    // Class model: redo gives back the move that was undone and makes it
    // undoable again.
    test('should_give_back_the_undone_move_when_it_is_redone', () {
      // Arrange
      final history = MoveHistoryTestApi()
          .givenAHistoryOfOneMove()
          .givenTheFirstMoveWasRecorded()
          .givenTheLastMoveWasUndone();

      // Act
      history.whenTheUndoneMoveIsRedone();

      // Assert
      history
          .thenTheLastRecordedMoveIsGiven()
          .thenUndoIsOffered()
          .thenRedoIsNotOffered();
    });

    // Class model (boundary): with nothing undone there is nothing to redo.
    test(
      'should_give_nothing_when_no_move_was_undone_and_a_move_is_redone',
      () {
        // Arrange
        final history = MoveHistoryTestApi()
            .givenAHistoryOfOneMove()
            .givenTheFirstMoveWasRecorded();

        // Act
        history.whenTheUndoneMoveIsRedone();

        // Assert
        history.thenNothingIsGiven().thenUndoIsOffered();
      },
    );

    // Class model: a new move empties the redo stack.
    test('should_forget_the_undone_move_when_a_new_move_is_recorded', () {
      // Arrange
      final history = MoveHistoryTestApi()
          .givenAHistoryOfOneMove()
          .givenTheFirstMoveWasRecorded()
          .givenTheLastMoveWasUndone();

      // Act
      history.whenANewMoveIsRecorded();

      // Assert
      history.thenRedoIsNotOffered().thenUndoIsOffered();
    });

    // FR-011: a history must keep at least one move.
    for (final invalid in MoveHistoryMother.invalidCapacities().entries) {
      test('should_reject_the_history_when_the_capacity_is_${invalid.key}', () {
        // Arrange
        final history = MoveHistoryTestApi();

        // Act
        history.whenAHistoryIsCreatedWithCapacity(invalid.value);

        // Assert
        history.thenTheCapacityIsRejected();
      });
    }
  });
}
