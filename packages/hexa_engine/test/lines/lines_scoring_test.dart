import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'lines_positions.dart';
import 'scoring_positions.dart';
import 'scoring_testing_api.dart';

void main() {
  group('UC-002 · Lines turn scoring', () {
    test('should_award_twenty_placement_points_when_domino_clears_no_line', () {
      final game = ScoringTestApi.given(LinesPositions.withDomino());

      game.whenPlacingAt(ScoringPositions.center);

      game.thenAwards(20, clearedLines: 0);
    });

    for (final (scenario, anchor, expected) in [
      ('border', ScoringPositions.edge, 60), // 1 placed + 5 cleared
      ('center', ScoringPositions.center, 100), // 1 placed + 9 cleared
    ]) {
      test(
        'should_score_every_unique_cell_when_clearing_one_${scenario}_line',
        () {
          final game = ScoringTestApi.given(
            ScoringPositions.almostComplete(gap: anchor, axes: [HexAxis.q]),
          );

          game.whenPlacingAt(anchor);

          game.thenAwards(expected, clearedLines: 1);
        },
      );
    }

    // Two central lines clear 17 distinct cells. The combo affects only the
    // clear bonus: 10 + 17 × 10 × 1.5 = 265 before the streak multiplier.
    for (final (streakBeforeTurn, expected) in [
      (2, 265),
      (3, 530),
      (4, 1060),
      (5, 1325),
      (6, 1325),
    ]) {
      test(
        'should_apply_combo_then_whole_turn_streak_on_clear_${streakBeforeTurn + 1}',
        () {
          final game = ScoringTestApi.given(
            ScoringPositions.almostComplete(
              gap: ScoringPositions.center,
              axes: [HexAxis.q, HexAxis.r],
              streak: streakBeforeTurn,
            ),
          );

          game.whenPlacingAt(ScoringPositions.center);

          game.thenAwards(expected, clearedLines: 2);
        },
      );
    }

    for (final (streakBeforeTurn, expected) in [(0, 573), (3, 1145)]) {
      test(
        'should_round_once_after_three_line_combo_on_streak_${streakBeforeTurn + 1}',
        () {
          final game = ScoringTestApi.given(
            ScoringPositions.almostComplete(
              gap: ScoringPositions.center,
              axes: HexAxis.values,
              streak: streakBeforeTurn,
            ),
          );

          game.whenPlacingAt(ScoringPositions.center);

          // 25 distinct cells. The unrounded subtotal is 10 + 250 × 2.25.
          game.thenAwards(expected, clearedLines: 3);
        },
      );
    }
  });
}
