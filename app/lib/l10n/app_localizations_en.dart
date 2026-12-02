// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get auth_loginAction => 'Sign in';

  @override
  String get auth_registerAction => 'Create account';

  @override
  String get common_appTitle => 'HexaBlock Suite';

  @override
  String common_bestScore(int score) {
    return 'Best score: $score';
  }

  @override
  String get common_chooseGame => 'Choose a game';

  @override
  String get common_comingSoon => 'Coming soon';

  @override
  String get common_defeatTitle => 'Game Over';

  @override
  String get common_languageLabel => 'Language';

  @override
  String get common_retry => 'Retry';

  @override
  String common_score(int score) {
    return 'Score: $score';
  }

  @override
  String get common_settingsTitle => 'Settings';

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
  String get lines_recordUnavailable => 'Could not access the local record.';

  @override
  String get lines_retryRecord => 'Retry record';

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
  String get merge_title => 'Hexa Merge';

  @override
  String get merge_undoAction => 'Undo';

  @override
  String sort_levelLabel(int number) {
    return 'Level $number';
  }

  @override
  String get sort_nextLevel => 'Next level';

  @override
  String get sort_title => 'Hexa Sort';
}
