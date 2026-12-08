// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get auth_confirmPasswordLabel => 'Repeat password';

  @override
  String get auth_displayNameLabel => 'Player name';

  @override
  String get auth_emailLabel => 'Email';

  @override
  String get auth_errorCheckDetails =>
      'The server did not accept these details. Check them and try again.';

  @override
  String get auth_errorDisplayNameRequired => 'Enter a player name.';

  @override
  String get auth_errorDisplayNameTooLong => 'Use 50 characters or fewer.';

  @override
  String get auth_errorEmailAlreadyRegistered =>
      'This email already has an account. Sign in instead.';

  @override
  String get auth_errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get auth_errorNoConnection =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get auth_errorNotSupported => 'This server does not offer accounts.';

  @override
  String get auth_errorPasswordRequired => 'Enter your password.';

  @override
  String get auth_errorPasswordTooLong =>
      'The password is too long. Use fewer characters, accents or emoji.';

  @override
  String get auth_errorPasswordTooShort => 'Use at least 8 characters.';

  @override
  String get auth_errorPasswordsDoNotMatch => 'The passwords do not match.';

  @override
  String get auth_errorSignOutFailed => 'Couldn\'t sign out. Try again.';

  @override
  String get auth_errorUnexpected => 'Something went wrong. Try again.';

  @override
  String get auth_errorWrongCredentials => 'Wrong email or password.';

  @override
  String get auth_loginAction => 'Sign in';

  @override
  String get auth_noAccountPrompt => 'No account yet?';

  @override
  String get auth_noticeAccountCreated =>
      'Account created. Sign in to continue.';

  @override
  String get auth_noticeSessionExpired =>
      'Your session expired. Sign in again; your progress is safe on this device.';

  @override
  String get auth_passwordLabel => 'Password';

  @override
  String get auth_registerAction => 'Create account';

  @override
  String get auth_registerTitle => 'Create your account';

  @override
  String get auth_signInSubtitle => 'Keep your best scores on every device.';

  @override
  String get auth_signInTitle => 'Your account';

  @override
  String get auth_signOutAction => 'Sign out';

  @override
  String get auth_signedInStatus => 'Signed in';

  @override
  String get common_appTitle => 'HexaBlock Suite';

  @override
  String common_bestScore(int score) {
    return 'Best: $score';
  }

  @override
  String get common_chooseGame => 'Choose a game';

  @override
  String get common_comingSoon => 'Coming soon';

  @override
  String get common_continue => 'Continue playing';

  @override
  String get common_defeatTitle => 'Game Over';

  @override
  String get common_languageEnglish => 'English';

  @override
  String get common_languageLabel => 'Language';

  @override
  String get common_languageSpanish => 'Spanish';

  @override
  String get common_languageSystem => 'System default';

  @override
  String get common_leaderboardEmpty =>
      'No scores yet. Finish a game to be the first.';

  @override
  String get common_leaderboardErrorNoConnection =>
      'Can\'t reach the leaderboard. Check your connection.';

  @override
  String get common_leaderboardErrorUnexpected =>
      'The leaderboard couldn\'t be loaded.';

  @override
  String common_leaderboardLevelLabel(int number) {
    return 'Level $number';
  }

  @override
  String common_leaderboardRowSemantics(int rank, String name, int score) {
    return 'Rank $rank, $name, $score points';
  }

  @override
  String get common_leaderboardTitle => 'Leaderboard';

  @override
  String common_levelsProgress(int count) {
    return '$count completed';
  }

  @override
  String get common_nextLevel => 'Next level';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_saveFailed => 'Could not save the match. Try again.';

  @override
  String common_score(int score) {
    return 'Score: $score';
  }

  @override
  String get common_settingsTitle => 'Settings';

  @override
  String get common_soundLabel => 'Mute audio';

  @override
  String get common_soundMuted => 'Sound effects and music are muted.';

  @override
  String get common_soundOn => 'Sound effects and music are active.';

  @override
  String get common_undo => 'Undo';

  @override
  String get common_victoryTitle => 'Victory!';

  @override
  String lines_cell(int q, int r) {
    return 'Cell $q, $r';
  }

  @override
  String get lines_choosePieceFirst => 'Choose a piece first.';

  @override
  String lines_cleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines cleared',
      one: '1 line cleared',
    );
    return '$_temp0';
  }

  @override
  String get lines_guideGoal => 'Complete lines in three directions';

  @override
  String get lines_guideInstructions =>
      'Rotate a piece from the tray and place it in an empty space. Fill a line from edge to edge to clear its tiles.';

  @override
  String get lines_guideTitle => 'How to play';

  @override
  String get lines_guideUnavailable => 'Gameplay coming soon.';

  @override
  String get lines_invalidPlacement =>
      'The piece does not fit here. Try another cell or rotate it.';

  @override
  String get lines_placeHint => 'Choose a piece, then tap a cell.';

  @override
  String get lines_play => 'Play';

  @override
  String get lines_rotate => 'Rotate 60°';

  @override
  String lines_streak(int count) {
    return 'Streak: $count';
  }

  @override
  String get lines_title => 'Hexa Lines';

  @override
  String lines_trayPiece(int number) {
    return 'Piece $number';
  }

  @override
  String merge_bestTile(int value) {
    return 'Best tile: $value';
  }

  @override
  String merge_cell(int q, int r) {
    return 'Cell $q, $r';
  }

  @override
  String get merge_dirEast => 'Slide east';

  @override
  String get merge_dirNorthEast => 'Slide north-east';

  @override
  String get merge_dirNorthWest => 'Slide north-west';

  @override
  String get merge_dirSouthEast => 'Slide south-east';

  @override
  String get merge_dirSouthWest => 'Slide south-west';

  @override
  String get merge_dirWest => 'Slide west';

  @override
  String get merge_invalidSlide => 'No tiles can move in that direction.';

  @override
  String merge_mergedPoints(int points) {
    return '+$points pts';
  }

  @override
  String get merge_swipeHint =>
      'Swipe in 6 directions or tap an arrow to merge tiles.';

  @override
  String merge_targetLabel(int value) {
    return 'Target: $value';
  }

  @override
  String merge_targetReached(int value) {
    return 'Target $value reached!';
  }

  @override
  String get merge_title => 'Hexa Merge';

  @override
  String get merge_undoAction => 'Undo';

  @override
  String sort_cell(int q, int r) {
    return 'Cell $q, $r';
  }

  @override
  String get sort_chooseStackFirst => 'Choose a stack first.';

  @override
  String get sort_colorBlue => 'Blue';

  @override
  String get sort_colorGreen => 'Green';

  @override
  String sort_colorProgress(String color, int current, int target) {
    return '$color: $current/$target';
  }

  @override
  String get sort_colorPurple => 'Purple';

  @override
  String get sort_colorRed => 'Red';

  @override
  String get sort_colorYellow => 'Yellow';

  @override
  String get sort_invalidPlacement =>
      'That cell is already occupied. Choose an empty cell.';

  @override
  String get sort_levelCompleted => 'Completed';

  @override
  String sort_levelLabel(int number) {
    return 'Level $number';
  }

  @override
  String get sort_levelLocked => 'Locked';

  @override
  String get sort_levelsLoadError => 'Could not load levels.';

  @override
  String sort_levelsProgress(int completed, int total) {
    return '$completed of $total completed';
  }

  @override
  String get sort_levelsTitle => 'Hexa Sort Levels';

  @override
  String get sort_nextLevel => 'Next level';

  @override
  String get sort_placeHint => 'Choose a stack, then tap an empty cell.';

  @override
  String sort_scoreGoal(int current, int target) {
    return 'Goal: $current/$target pts';
  }

  @override
  String sort_stacksCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stacks cleared',
      one: '1 stack cleared',
    );
    return '$_temp0';
  }

  @override
  String get sort_title => 'Hexa Sort';

  @override
  String sort_trayStack(int number, int count) {
    return 'Stack $number ($count chips)';
  }
}
