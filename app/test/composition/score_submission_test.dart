import 'package:flutter_test/flutter_test.dart';

import '../testing_api/score_submission_testing_api.dart';

void main() {
  test(
    'should_submit_the_valid_score_when_a_previous_score_is_rejected',
    () async {
      final api = await ScoreSubmissionTestingApi()
          .givenAnInvalidThenValidScore();

      await api.whenSyncingTheOutbox();

      await api.thenBothScoresWereAttemptedAndTheQueueIsEmpty();
    },
  );

  test(
    'should_keep_the_score_pending_when_the_server_is_temporarily_unavailable',
    () async {
      final api = await ScoreSubmissionTestingApi().givenATemporaryFailure();

      await api.whenSyncingTheOutbox();

      await api.thenTheScoreRemainsPending();
    },
  );

  test(
    'should_submit_the_same_score_when_sync_retries_after_a_temporary_failure',
    () async {
      final api = await ScoreSubmissionTestingApi().givenAScoreToRetry();

      await api.whenSyncingTheOutbox();

      await api.thenTheSameScoreWasRetriedAndTheQueueIsEmpty();
    },
  );

  test('should_keep_the_score_pending_when_the_player_is_signed_out', () async {
    final api = await ScoreSubmissionTestingApi().givenASignedOutPendingScore();

    await api.whenSyncingTheOutbox();

    await api.thenTheScoreRemainsPendingWithoutARequest();
  });

  test(
    'should_submit_the_new_score_when_a_signed_in_player_finishes_a_match',
    () async {
      final api = await ScoreSubmissionTestingApi().givenASignedInPlayer();

      await api.whenFinishingAMatch();

      await api.thenTheNewScoreWasSubmitted();
    },
  );
}
