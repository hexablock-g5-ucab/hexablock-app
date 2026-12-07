import 'package:flutter_test/flutter_test.dart';

import '../testing_api/score_submission_testing_api.dart';

void main() {
  test('a rejected score does not block a valid score behind it', () async {
    final api = await ScoreSubmissionTestingApi()
        .givenAnInvalidThenValidScore();

    await api.whenSyncingTheOutbox();

    await api.thenBothScoresWereAttemptedAndTheQueueIsEmpty();
  });

  test(
    'a temporary server failure preserves the score for a later retry',
    () async {
      final api = await ScoreSubmissionTestingApi().givenATemporaryFailure();

      await api.whenSyncingTheOutbox();

      await api.thenTheScoreRemainsPending();
    },
  );

  test('the next sync retries a score after a temporary failure', () async {
    final api = await ScoreSubmissionTestingApi().givenAScoreToRetry();

    await api.whenSyncingTheOutbox();

    await api.thenTheSameScoreWasRetriedAndTheQueueIsEmpty();
  });

  test('a signed-out player keeps the score without submitting it', () async {
    final api = await ScoreSubmissionTestingApi().givenASignedOutPendingScore();

    await api.whenSyncingTheOutbox();

    await api.thenTheScoreRemainsPendingWithoutARequest();
  });

  test('finishing a match submits the score from the shared queue', () async {
    final api = await ScoreSubmissionTestingApi().givenASignedInPlayer();

    await api.whenFinishingAMatch();

    await api.thenTheNewScoreWasSubmitted();
  });
}
