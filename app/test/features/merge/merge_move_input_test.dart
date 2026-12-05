import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/features/merge/merge_move_input.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';

void main() {
  group('Hexa Merge · MergeMoveInput', () {
    for (final direction in HexDirection.values) {
      test(
        'should_return_slide_${direction.name}_when_swipe_direction_is_${direction.name}',
        () {
          // Arrange
          const input = MergeMoveInput();
          final gesture = BoardGesture(
            kind: GestureKind.swipe,
            direction: direction,
          );

          // Act
          final move = input.toMove(gesture, const UiState());

          // Assert
          expect(move, Slide(direction));
        },
      );
    }

    test('should_return_null_when_gesture_is_tap', () {
      // Arrange
      const input = MergeMoveInput();
      const gesture = BoardGesture(kind: GestureKind.tap, to: HexCoord(0, 0));

      // Act
      final move = input.toMove(gesture, const UiState());

      // Assert
      expect(move, isNull);
    });

    test('should_return_null_when_gesture_is_drag', () {
      // Arrange
      const input = MergeMoveInput();
      const gesture = BoardGesture(
        kind: GestureKind.drag,
        to: HexCoord(0, 0),
        trayIndex: 0,
        direction: HexDirection.east,
      );

      // Act
      final move = input.toMove(gesture, const UiState());

      // Assert
      expect(move, isNull);
    });

    test('should_return_null_when_swipe_has_no_direction', () {
      // Arrange
      const input = MergeMoveInput();
      const gesture = BoardGesture(kind: GestureKind.swipe);

      // Act
      final move = input.toMove(gesture, const UiState());

      // Assert
      expect(move, isNull);
    });
  });
}
