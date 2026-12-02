import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'lines_positions.dart';

final class PlacementTestApi {
  PlacementTestApi.given(this._before) {
    _engine = GameEngine(
      rules: HexaLinesRules(_source),
      scoring: const _ScorePlacedCells(),
      initialState: _before,
    );
    addTearDown(_engine.close);
  }

  factory PlacementTestApi.givenSeededRefill() =>
      PlacementTestApi.given(LinesPositions.lastTrayPiece());

  final LinesState _before;
  final _source = SeededRandomPieceSource(LinesPositions.catalog());
  late final GameEngine<TileColor, PlacePiece, LinesState> _engine;
  late TurnResult<LinesState> _turn;

  void whenPlaced({int slot = 0, HexCoord anchor = center, int rotation = 0}) {
    _turn = _engine.play(
      PlacePiece(trayIndex: slot, anchor: anchor, rotation: rotation),
    );
  }

  void thenCanContinue(bool expected) {
    expect(_turn.events.whereType<PiecePlaced>().single.cells, 1);
    expect(_turn.events.whereType<LinesCleared>(), isEmpty);
    expect(
      _engine.outcome,
      expected ? GameOutcome.ongoing : GameOutcome.defeat,
    );
    expect(
      _turn.events.whereType<GameEnded>().map((e) => e.outcome),
      expected ? isEmpty : equals([GameOutcome.defeat]),
    );
    expect(_turn.state.random.cursor, 0);
    expect(_before.random.cursor, 0);
  }

  void thenRotatedDominoRemainsAndStreakResets() {
    expect(_turn.events.whereType<PiecePlaced>().single.cells, 2);
    expect(_turn.events.whereType<LinesCleared>(), isEmpty);
    expect(_engine.score.value, 2);
    expect(_turn.state.board.cells, {
      const HexCoord(1, -1): TileColor.red,
      const HexCoord(1, 0): TileColor.blue,
    });
    expect(_turn.state.streak, 0);
    expect(_turn.state.tray, [null, _before.tray[1], null]);
    expect(_turn.state.random.cursor, 0);
    expect(_before.random.cursor, 0);
    expect(_before.board.cells, isEmpty);
    expect(_before.tray.first, isNotNull);
  }

  void thenBothLinesClearInOneStreakStep() {
    expect(_turn.events.map((event) => event.runtimeType), [
      PiecePlaced,
      LinesCleared,
      ScoreChanged,
    ]);
    expect(_turn.events.whereType<PiecePlaced>().single.cells, 1);
    expect(
      _turn.events.whereType<LinesCleared>().single.lines,
      unorderedEquals([
        (axis: HexAxis.q, value: 0),
        (axis: HexAxis.r, value: 0),
      ]),
    );
    expect(_turn.state.board.cells, {const HexCoord(1, -1): TileColor.yellow});
    expect(_turn.state.streak, 4);
    expect(_turn.state.random.cursor, 0);
    expect(_before.random.cursor, 0);
  }

  void thenRejectionPreservesStateAndSource() {
    expect(_turn.events.single, isA<MoveRejected>());
    expect(_turn.state, same(_before));
    expect(_engine.score.value, 0);
    expect(_before.random.cursor, 0);
  }

  void thenTrayContainsThreeNewDraws() {
    expect(_turn.events.whereType<PiecePlaced>().single.cells, 1);
    expect(_turn.state.board.cells, {center: TileColor.red});
    expect(_turn.state.streak, 0);
    expect(_turn.state.tray, hasLength(3));
    expect(_turn.state.tray, everyElement(isA<Piece<TileColor>>()));
    expect(_turn.state.random.cursor, 3);
    expect(_before.random.cursor, 0);
    expect(_before.tray[0], isNull);
    expect(_before.tray[1], isNotNull);
    expect(_before.tray[2], isNull);
  }

  void thenRefillMatchesSeededSequence() {
    expect(_before.random.cursor, 0);
    final replay = _before.random.copy();
    final expected = List.generate(3, (_) => _source.next(replay));
    expect(_turn.state.tray, orderedEquals(expected));
    expect(_turn.state.random.cursor, replay.cursor);
  }
}

/// Deliberately simple scoring probe for the generic engine's event contract.
final class _ScorePlacedCells implements IScoringPolicy<LinesState> {
  const _ScorePlacedCells();

  @override
  int pointsFor(LinesState before, LinesState after, List<GameEvent> events) =>
      events.whereType<PiecePlaced>().single.cells;
}
