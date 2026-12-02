import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'mothers/high_score_mother.dart';
import 'testing_api/high_score_testing_api.dart';

void main() {
  group('UC-002 · Lines local high score', () {
    test('should_load_zero_when_lines_has_no_record', () async {
      // Arrange
      final app = HighScoreTestApi.given(mergeBest: 450);

      // Act
      await app.whenLoadingLines();

      // Assert
      app.thenLoads(0);
    });

    test('should_load_record_for_requested_game', () async {
      // Arrange
      final app = HighScoreTestApi.given(linesBest: 120, mergeBest: 450);

      // Act
      await app.whenLoadingLines();

      // Assert
      app.thenLoads(120);
    });

    for (final (candidate, best) in [(50, 120), (120, 120), (240, 240)]) {
      test(
        'should_keep_highest_lines_score_when_finishing_with_$candidate',
        () async {
          // Arrange
          final app = HighScoreTestApi.given(linesBest: 120, mergeBest: 450);
          final game = HighScoreMother.linesResult(candidate);

          // Act
          await app.whenSaving(game);

          // Assert
          app.thenKeepsLinesBest(candidate: candidate, best: best);
          app.thenMergeStillHas(450);
        },
      );
    }

    for (final (scenario, score, outcome) in [
      ('ongoing', 120, GameOutcome.ongoing),
      ('negative_score', -1, GameOutcome.defeat),
    ]) {
      test(
        'should_reject_before_touching_store_when_result_is_$scenario',
        () async {
          // Arrange
          final app = HighScoreTestApi.given();
          final game = HighScoreMother.linesResult(score, outcome: outcome);

          // Act
          await app.whenSaving(game);

          // Assert
          app.thenRejectsWithoutContactingStore();
        },
      );
    }

    test('should_propagate_failure_when_read_is_unavailable', () async {
      // Arrange
      final app = HighScoreTestApi.given(unavailable: true);

      // Act
      await app.whenLoadingLines();

      // Assert
      app.thenReportsUnavailable();
    });

    test('should_propagate_failure_when_write_is_unavailable', () async {
      // Arrange
      final app = HighScoreTestApi.given(unavailable: true);
      final game = HighScoreMother.linesResult(180);

      // Act
      await app.whenSaving(game);

      // Assert
      app.thenReportsUnavailable();
    });
  });
}
