import 'package:flutter_test/flutter_test.dart';

import '../testing_api/account_session_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Account session from Home', () {
    // A4: a stored session opens the account view, not the form
    testWidgets('should_open_the_account_view_when_the_player_is_signed_in', (
      tester,
    ) async {
      // Arrange
      final api = AccountSessionTestApi(tester);
      await api.givenThePlayerIsSignedIn();
      await api.givenHomeIsOpen();

      // Act
      await api.whenThePlayerOpensTheProfile();

      // Assert
      api.thenTheAccountViewIsVisible();
    });

    testWidgets('should_open_settings_from_the_signed_in_profile', (
      tester,
    ) async {
      // Arrange
      final api = AccountSessionTestApi(tester);
      await api.givenThePlayerIsSignedIn();
      await api.givenHomeIsOpen();
      await api.givenThePlayerOpenedTheProfile();

      // Act
      await api.whenOpeningAccountSettings();

      // Assert
      api.thenSettingsAreVisible();
    });

    // A4: without a session the profile keeps the sign-in form
    testWidgets('should_open_the_sign_in_form_when_the_player_is_signed_out', (
      tester,
    ) async {
      // Arrange
      final api = await AccountSessionTestApi(tester).givenHomeIsOpen();

      // Act
      await api.whenThePlayerOpensTheProfile();

      // Assert
      api.thenTheSignInFormIsVisible();
    });

    // A11 main / BR-003-13: sync first, then nothing of the account stays
    testWidgets(
      'should_sync_then_clear_the_progress_and_the_session_and_return_home_when_the_player_signs_out',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenPlayerAIsSignedInWithProgress();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();
        api.givenTheApiIsReachable();

        // Act
        await api.whenThePlayerTapsSignOut();

        // Assert
        await api.thenNoSessionIsStored();
        await api.thenNoProgressIsLeftOnTheDevice();
        api.thenHomeIsVisible().thenEveryGameWasSyncedBeforeSigningOut();
      },
    );

    // A11 / BR-003-13: Home's records are cleared without a restart
    testWidgets('should_show_no_records_on_home_when_the_player_signed_out', (
      tester,
    ) async {
      // Arrange
      final api = AccountSessionTestApi(tester);
      await api.givenPlayerAIsSignedInWithProgress();
      await api.givenHomeIsOpen();
      await api.givenThePlayerOpenedTheProfile();
      api.givenTheApiIsReachable();

      // Act
      await api.whenThePlayerTapsSignOut();

      // Assert
      api.thenHomeShowsNoProgress();
    });

    // A11 / BR-003-13: Sort's level list is cleared without a restart
    testWidgets(
      'should_show_no_completed_sort_level_when_the_player_signed_out',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenPlayerAIsSignedInWithProgress();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();
        await api.givenThePlayerSignedOut();

        // Act
        await api.whenThePlayerOpensSort();

        // Assert
        api.thenNoSortLevelIsCompleted();
      },
    );

    // A11 + A7 / BR-003-13: offline, sign out keeps everything and says so
    testWidgets(
      'should_keep_the_session_and_progress_and_show_the_error_when_the_api_is_down',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenPlayerAIsSignedInWithProgress();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();
        api.givenTheApiIsDown();

        // Act
        await api.whenThePlayerTapsSignOut();

        // Assert
        await api.thenTheSessionIsKept();
        await api.thenPlayerAProgressIsKept();
        api.thenTheSignOutErrorIsVisible();
      },
    );

    // A11 then A4: after signing out the profile offers the form again
    testWidgets(
      'should_open_the_sign_in_form_when_the_profile_is_reopened_after_signing_out',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenThePlayerIsSignedIn();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();
        await api.givenThePlayerSignedOut();

        // Act
        await api.whenThePlayerOpensTheProfile();

        // Assert
        api.thenTheSignInFormIsVisible();
      },
    );
  });
}
