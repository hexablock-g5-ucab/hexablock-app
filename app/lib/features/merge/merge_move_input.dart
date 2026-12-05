import 'package:hexa_engine/hexa_engine.dart';

import '../../presentation/game/game_ui_models.dart';

/// Translates directional board swipes into Hexa Merge [Slide] moves.
final class MergeMoveInput implements IMoveInput<Slide> {
  const MergeMoveInput();

  @override
  Slide? toMove(BoardGesture gesture, UiState ui) {
    if (gesture.kind != GestureKind.swipe) return null;
    final direction = gesture.direction;
    return direction == null ? null : Slide(direction);
  }

  @override
  void reset() {}
}
