import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import '../../presentation/game/game_ui_models.dart';

/// Stateful input adapter for `hexa-sort`, keeping track of the chosen tray
/// slot and injected match elapsed clock without leaking state into [UiState].
final class SortMoveInput implements IMoveInput<PlaceStack> {
  SortMoveInput({required this._clockFactory}) {
    _clock = _clockFactory();
  }

  final IClock Function() _clockFactory;
  late IClock _clock;
  int? _selectedTrayIndex;
  bool _moveIssued = false;

  int? get selectedTrayIndex => _selectedTrayIndex;

  /// Selects tray slot [index] (`0..2`), restarting the clock only when starting
  /// a fresh match (e.g., after tapping Retry) so elapsed timestamps stay
  /// monotonic within one match.
  void selectSlot(int index, {bool isFreshMatch = false}) {
    RangeError.checkValueInInterval(index, 0, 2, 'index');
    if (isFreshMatch && _moveIssued) {
      restartClock();
    }
    _selectedTrayIndex = index;
  }

  void restartClock() {
    _clock = _clockFactory();
    _moveIssued = false;
  }

  @override
  void reset() {
    _selectedTrayIndex = null;
  }

  @override
  PlaceStack? toMove(BoardGesture gesture, UiState ui) {
    final slot = switch (gesture.kind) {
      GestureKind.drag => gesture.trayIndex,
      GestureKind.tap => _selectedTrayIndex ?? gesture.trayIndex,
      GestureKind.swipe => null,
    };
    final coord = gesture.to;
    if (coord == null || slot == null || slot < 0 || slot > 2) {
      return null;
    }
    _moveIssued = true;
    return PlaceStack(trayIndex: slot, coord: coord, at: _clock.elapsed());
  }
}
