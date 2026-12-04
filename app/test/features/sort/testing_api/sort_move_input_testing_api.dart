import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/features/sort/sort_move_input.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';

import '../mothers/sort_ui_mother.dart';

/// DSL encapsulating [SortMoveInput] setup, single-action drivers, and checks.
final class SortMoveInputTestingApi {
  SortMoveInputTestingApi();

  final List<FakeClock> createdClocks = <FakeClock>[];
  late SortMoveInput _input;
  PlaceStack? _lastMove;
  Object? _lastError;

  SortMoveInputTestingApi givenMoveInput({
    Duration initialElapsed = Duration.zero,
  }) {
    _input = SortMoveInput(
      clockFactory: () {
        final clock = FakeClock(initialElapsed);
        createdClocks.add(clock);
        return clock;
      },
    );
    return this;
  }

  SortMoveInputTestingApi givenSlotSelected(int index) {
    _input.selectSlot(index);
    return this;
  }

  SortMoveInputTestingApi givenClockAdvanced(Duration delta) {
    createdClocks.last.advance(delta);
    return this;
  }

  SortMoveInputTestingApi givenPlacedMoveIssued({
    HexCoord at = const HexCoord(0, 0),
  }) {
    _lastMove = _input.toMove(
      BoardGesture(kind: GestureKind.tap, to: at),
      const UiState(),
    );
    return this;
  }

  SortMoveInputTestingApi whenSelectingSlot(
    int index, {
    bool isFreshMatch = false,
  }) {
    _lastError = null;
    try {
      _input.selectSlot(index, isFreshMatch: isFreshMatch);
    } catch (error) {
      _lastError = error;
    }
    return this;
  }

  SortMoveInputTestingApi whenSendingGesture(BoardGesture gesture) {
    _lastMove = _input.toMove(gesture, const UiState());
    return this;
  }

  SortMoveInputTestingApi whenResetting() {
    _input.reset();
    return this;
  }

  SortMoveInputTestingApi thenMoveProduced({
    required int trayIndex,
    required HexCoord coord,
    required Duration elapsed,
  }) {
    expect(_lastMove, isNotNull);
    expect(_lastMove!.trayIndex, trayIndex);
    expect(_lastMove!.coord, coord);
    expect(_lastMove!.at, elapsed);
    return this;
  }

  SortMoveInputTestingApi thenMoveIsNull() {
    expect(_lastMove, isNull);
    return this;
  }

  SortMoveInputTestingApi thenSelectedSlotIs(int? expected) {
    expect(_input.selectedTrayIndex, expected);
    return this;
  }

  SortMoveInputTestingApi thenRangeErrorWasThrown() {
    expect(_lastError, isA<RangeError>());
    return this;
  }

  SortMoveInputTestingApi thenClocksCreated(int expectedCount) {
    expect(createdClocks.length, expectedCount);
    return this;
  }
}
