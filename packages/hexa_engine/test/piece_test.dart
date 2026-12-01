import 'package:test/test.dart';

import 'mothers/piece_mother.dart';
import 'testing_api/piece_testing_api.dart';

void main() {
  group('FR-003 Pieces of the shared engine', () {
    // FR-003: a piece covers the anchor plus each of its offsets.
    test(
      'should_cover_the_anchor_plus_each_offset_when_placed_at_an_anchor',
      () {
        // Arrange
        final piece = PieceTestApi().givenABar();

        // Act
        piece.whenPlacedAtTheAnchor();

        // Assert
        piece.thenItCovers(PieceMother.barAtAnchor());
      },
    );

    // FR-003, UC-002 step 1: one step turns every cell 60 degrees and keeps
    // the colour of each cell.
    test('should_turn_every_cell_sixty_degrees_when_turned_one_step', () {
      // Arrange
      final piece = PieceTestApi().givenABar();

      // Act
      piece.whenTurned(1);

      // Assert
      piece.thenTheTurnedPieceCovers(PieceMother.barTurnedOneStep());
    });

    // UC-002 step 1: six steps (or any multiple, including zero and
    // negatives) give the original piece back.
    for (final steps in PieceMother.wholeTurns()) {
      test('should_equal_the_original_when_turned_${steps}_steps', () {
        // Arrange
        final piece = PieceTestApi().givenABar();

        // Act
        piece.whenTurned(steps);

        // Assert
        piece.thenTheTurnedPieceEqualsTheOriginal();
      });
    }

    // UC-002 step 1 (boundary): any step count is reduced to one of the six
    // orientations.
    for (final steps in PieceMother.sameAsOneStep()) {
      test('should_match_one_step_when_turned_${steps}_steps', () {
        // Arrange
        final piece = PieceTestApi().givenABar();

        // Act
        piece.whenTurned(steps);

        // Assert
        piece.thenTheTurnedPieceCovers(PieceMother.barTurnedOneStep());
      });
    }

    // UC-002 step 1 (boundary): negative steps turn the other way.
    for (final steps in PieceMother.sameAsOneStepBack()) {
      test('should_match_one_step_back_when_turned_${steps}_steps', () {
        // Arrange
        final piece = PieceTestApi().givenABar();

        // Act
        piece.whenTurned(steps);

        // Assert
        piece.thenTheTurnedPieceCovers(PieceMother.barTurnedOneStepBack());
      });
    }

    // UC-002 step 1: two pieces are equal only when every cell has the same
    // colour.
    test('should_differ_when_the_same_cells_hold_other_colours', () {
      // Arrange
      final piece = PieceTestApi().givenABar();

      // Act
      piece.whenComparedWithTheSameCellsInOtherColours();

      // Assert
      piece.thenTheyDiffer();
    });

    // FR-003: the size is the number of cells.
    test('should_report_its_cell_count_when_its_size_is_asked', () {
      // Arrange
      final piece = PieceTestApi().givenABar();

      // Act
      piece.whenItsSizeIsAsked();

      // Assert
      piece.thenTheSizeIs(PieceMother.barSize());
    });

    // BR-001-2: a piece is immutable, so a snapshot that holds it stays valid.
    test(
      'should_keep_its_cells_when_the_caller_changes_the_map_it_came_from',
      () {
        // Arrange
        final piece = PieceTestApi().givenABarBuiltFromAMapTheCallerKeeps();

        // Act
        piece.whenTheCallerChangesItsMap();

        // Assert
        piece.thenItsCellsAreUnchanged();
      },
    );

    // BR-001-2: the cells a piece covers cannot be changed from outside.
    test(
      'should_refuse_the_change_when_a_cell_is_added_to_the_placed_cells',
      () {
        // Arrange
        final piece = PieceTestApi().givenABarPlacedAtTheOrigin();

        // Act
        piece.whenACellIsAddedToThePlacedCells();

        // Assert
        piece.thenTheChangeIsRefused();
      },
    );

    // FR-003: a piece covers at least one cell.
    test('should_reject_the_piece_when_it_has_no_cells', () {
      // Arrange
      final piece = PieceTestApi();

      // Act
      piece.whenCreatedWithNoCells();

      // Assert
      piece.thenThePieceIsRejected();
    });
  });
}
