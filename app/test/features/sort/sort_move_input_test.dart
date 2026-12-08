import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';

import 'testing_api/sort_move_input_testing_api.dart';

void main() {
  group('Hexa Sort · SortMoveInput', () {
    test('should_produce_place_stack_with_clock_elapsed_when_slot_selected_and_cell_tapped', () {
      // Arrange
      final api = SortMoveInputTestingApi()
          .givenMoveInput(initialElapsed: const Duration(seconds: 12))
          .givenSlotSelected(1)
          .givenClockAdvanced(const Duration(seconds: 3));

      // Act
      api.whenSendingGesture(
        const BoardGesture(kind: GestureKind.tap, to: HexCoord(1, -1)),
      );

      // Assert
      api.thenMoveProduced(
        trayIndex: 1,
        coord: const HexCoord(1, -1),
        elapsed: const Duration(seconds: 15),
      );
    });

    test('should_use_gesture_tray_index_when_no_slot_was_preselected', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput(
        initialElapsed: const Duration(seconds: 5),
      );

      // Act
      api.whenSendingGesture(
        const BoardGesture(
          kind: GestureKind.tap,
          to: HexCoord(0, 0),
          trayIndex: 2,
        ),
      );

      // Assert
      api.thenMoveProduced(
        trayIndex: 2,
        coord: const HexCoord(0, 0),
        elapsed: const Duration(seconds: 5),
      );
    });

    test('should_return_null_when_no_slot_is_selected_and_gesture_has_no_tray_index', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput();

      // Act
      api.whenSendingGesture(
        const BoardGesture(kind: GestureKind.tap, to: HexCoord(0, 0)),
      );

      // Assert
      api.thenMoveIsNull();
    });

    test('should_return_null_when_gesture_is_swipe', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput().givenSlotSelected(
        0,
      );

      // Act
      api.whenSendingGesture(
        const BoardGesture(
          kind: GestureKind.swipe,
          to: HexCoord(0, 0),
          direction: HexDirection.east,
        ),
      );

      // Assert
      api.thenMoveIsNull();
    });

    test('should_return_null_when_tap_gesture_has_no_target_coord', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput().givenSlotSelected(
        0,
      );

      // Act
      api.whenSendingGesture(const BoardGesture(kind: GestureKind.tap));

      // Assert
      api.thenMoveIsNull();
    });

    test('should_return_null_when_gesture_tray_index_is_out_of_range', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput();

      // Act
      api.whenSendingGesture(
        const BoardGesture(
          kind: GestureKind.tap,
          to: HexCoord(0, 0),
          trayIndex: 3,
        ),
      );

      // Assert
      api.thenMoveIsNull();
    });

    test('should_produce_place_stack_from_drag_gesture_using_dragged_slot', () {
      // Arrange
      final api = SortMoveInputTestingApi()
          .givenMoveInput(initialElapsed: const Duration(seconds: 4))
          .givenSlotSelected(0)
          .givenClockAdvanced(const Duration(seconds: 2));

      // Act
      api.whenSendingGesture(
        const BoardGesture(
          kind: GestureKind.drag,
          to: HexCoord(1, -1),
          trayIndex: 2,
        ),
      );

      // Assert
      api.thenMoveProduced(
        trayIndex: 2,
        coord: const HexCoord(1, -1),
        elapsed: const Duration(seconds: 6),
      );
    });

    test('should_return_null_when_drag_gesture_tray_index_is_out_of_range', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput();

      // Act
      api.whenSendingGesture(
        const BoardGesture(
          kind: GestureKind.drag,
          to: HexCoord(0, 0),
          trayIndex: 3,
        ),
      );

      // Assert
      api.thenMoveIsNull();
    });

    test('should_throw_range_error_when_selecting_negative_slot', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput();

      // Act
      api.whenSelectingSlot(-1);

      // Assert
      api.thenRangeErrorWasThrown().thenSelectedSlotIs(null);
    });

    test('should_throw_range_error_when_selecting_slot_above_two', () {
      // Arrange
      final api = SortMoveInputTestingApi().givenMoveInput();

      // Act
      api.whenSelectingSlot(3);

      // Assert
      api.thenRangeErrorWasThrown().thenSelectedSlotIs(null);
    });

    test('should_clear_selected_slot_without_restarting_clock_when_reset_is_called', () {
      // Arrange
      final api = SortMoveInputTestingApi()
          .givenMoveInput()
          .givenSlotSelected(1)
          .givenClockAdvanced(const Duration(seconds: 7))
          .givenPlacedMoveIssued();

      // Act
      api.whenResetting();

      // Assert
      api.thenSelectedSlotIs(null).thenClocksCreated(1);
    });

    test('should_restart_clock_when_selecting_slot_on_fresh_match_after_prior_move', () {
      // Arrange
      final api = SortMoveInputTestingApi()
          .givenMoveInput()
          .givenSlotSelected(0)
          .givenClockAdvanced(const Duration(seconds: 20))
          .givenPlacedMoveIssued();

      // Act
      api.whenSelectingSlot(2, isFreshMatch: true);

      // Assert
      api.thenClocksCreated(2).thenSelectedSlotIs(2);
    });
  });
}
