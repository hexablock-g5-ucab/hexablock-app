import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../testing_api/drift_score_queue_testing_api.dart';

void main() {
  group('UC-004 · UC-005 · FR-017 Pending scores kept on the device', () {
    // UC-004 Flow A step 6, FR-017
    test('should_find_the_pending_score_when_the_app_restarts', () async {
      // Arrange
      final device = await DriftScoreQueueTestApi()
          .givenAPreviousRunQueuedALinesScore();

      // Act
      await device.whenThePendingLinesScoresAreListed();

      // Assert
      device.thenTheLinesScoreIsPendingWithEveryDetail();
    });

    // UC-004 Flow A step 6: the level travels with the score
    test('should_keep_the_level_when_a_level_score_is_queued', () async {
      // Arrange
      final device = await DriftScoreQueueTestApi()
          .givenAPreviousRunQueuedASortLevelScore();

      // Act
      await device.whenThePendingSortScoresAreListed();

      // Assert
      device.thenTheSortScoreIsPendingWithItsLevel();
    });

    // UC-004 Flow A step 6
    test('should_confirm_the_score_when_the_device_queues_it', () async {
      // Arrange
      final device = DriftScoreQueueTestApi().givenNothingIsQueued();

      // Act
      await device.whenALinesScoreIsQueued();

      // Assert
      device.thenItIsConfirmed();
    });

    // UC-005 FR-017: scores are sent in the order the games finished
    test(
      'should_list_pending_scores_in_the_order_the_games_finished',
      () async {
        // Arrange
        final first = await DriftScoreQueueTestApi()
            .givenAPreviousRunQueuedALinesScore();
        final device = await first.givenALaterLinesScoreWasQueued();

        // Act
        await device.whenThePendingLinesScoresAreListed();

        // Assert
        device.thenTheLinesScoresArePendingInTheOrderTheyFinished();
      },
    );

    // UC-005 FR-017, boundary: the queue is read per game
    test('should_list_only_the_scores_of_the_requested_game', () async {
      // Arrange
      final first = await DriftScoreQueueTestApi()
          .givenAPreviousRunQueuedALinesScore();
      final device = await first.givenAPreviousRunQueuedASortLevelScore();

      // Act
      await device.whenThePendingSortScoresAreListed();

      // Assert
      device.thenTheSortScoreIsPendingWithItsLevel();
    });

    // UC-005 FR-017
    test('should_find_no_pending_score_when_nothing_was_queued', () async {
      // Arrange
      final device = DriftScoreQueueTestApi().givenNothingIsQueued();

      // Act
      await device.whenThePendingLinesScoresAreListed();

      // Assert
      device.thenNoScoreIsPending();
    });

    // UC-005 FR-017: a sent score leaves the queue, the others stay
    test(
      'should_keep_only_the_unsent_score_when_another_score_was_sent',
      () async {
        // Arrange
        final first = await DriftScoreQueueTestApi()
            .givenAPreviousRunQueuedALinesScore();
        final second = await first.givenALaterLinesScoreWasQueued();
        final device = await second.givenTheFirstLinesScoreWasSent();

        // Act
        await device.whenThePendingLinesScoresAreListed();

        // Assert
        device.thenOnlyTheLaterLinesScoreIsPending();
      },
    );

    // UC-005 FR-017, boundary: an id is never given to a newer score
    test(
      'should_keep_a_newer_score_when_a_sent_score_is_acknowledged_again',
      () async {
        // Arrange
        final first = await DriftScoreQueueTestApi()
            .givenAPreviousRunQueuedALinesScore();
        final sent = await first.givenTheFirstLinesScoreWasSent();
        final later = await sent.givenALaterLinesScoreWasQueued();
        final device = await later.givenTheSentScoreIsAcknowledgedAgain();

        // Act
        await device.whenThePendingLinesScoresAreListed();

        // Assert
        device.thenOnlyTheLaterLinesScoreIsPending();
      },
    );

    // UC-005 FR-017: acknowledging an unknown score is harmless
    test(
      'should_confirm_when_a_score_that_is_no_longer_queued_is_marked_sent',
      () async {
        // Arrange
        final device = DriftScoreQueueTestApi().givenNothingIsQueued();

        // Act
        await device.whenAScoreIsMarkedSent();

        // Assert
        device.thenItIsConfirmed();
      },
    );

    // UC-005 FR-017, boundary
    test('should_confirm_when_no_score_is_marked_sent', () async {
      // Arrange
      final device = DriftScoreQueueTestApi().givenNothingIsQueued();

      // Act
      await device.whenNoScoreIsMarkedSent();

      // Assert
      device.thenItIsConfirmed();
    });

    // UC-004 A6, BR-004-6
    test(
      'should_report_unavailable_when_the_device_cannot_queue_a_score',
      () async {
        // Arrange
        final device = await DriftScoreQueueTestApi()
            .givenTheDeviceStorageFails();

        // Act
        await device.whenALinesScoreIsQueued();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // UC-005 FR-017
    test(
      'should_report_unavailable_when_the_device_cannot_list_pending_scores',
      () async {
        // Arrange
        final device = await DriftScoreQueueTestApi()
            .givenTheDeviceStorageFails();

        // Act
        await device.whenThePendingLinesScoresAreListed();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // UC-005 FR-017
    test(
      'should_report_unavailable_when_the_device_cannot_mark_a_score_sent',
      () async {
        // Arrange
        final device = await DriftScoreQueueTestApi()
            .givenTheDeviceStorageFails();

        // Act
        await device.whenAScoreIsMarkedSent();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // An Error is a defect and propagates, as in LocalSessionStore
    test(
      'should_let_a_defect_propagate_when_the_database_adapter_breaks',
      () async {
        // Arrange
        final device = DriftScoreQueueTestApi()
            .givenTheDatabaseAdapterHasADefect();

        // Act
        await device.whenThePendingLinesScoresAreListedDespiteTheDefect();

        // Assert
        device.thenTheDefectPropagates();
      },
    );
  });
}
