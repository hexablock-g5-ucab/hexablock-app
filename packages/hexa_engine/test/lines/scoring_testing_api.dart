import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'lines_positions.dart';

final class ScoringTestApi {
  ScoringTestApi.given(LinesState state)
    : _engine = GameEngine(
        rules: HexaLinesRules(
          SeededRandomPieceSource(LinesPositions.catalog()),
        ),
        scoring: const LinesScoring(),
        initialState: state,
      ) {
    addTearDown(_engine.close);
  }

  final GameEngine<TileColor, PlacePiece, LinesState> _engine;
  late TurnResult<LinesState> _turn;

  void whenPlacingAt(HexCoord anchor) {
    _turn = _engine.play(PlacePiece(trayIndex: 0, anchor: anchor));
  }

  void thenAwards(int points, {required int clearedLines}) {
    final lines = _turn.events.whereType<LinesCleared>().expand(
      (event) => event.lines,
    );
    expect(lines, hasLength(clearedLines));
    expect(_turn.events.whereType<ScoreChanged>().single.score.value, points);
    expect(_engine.score.value, points);
  }
}
