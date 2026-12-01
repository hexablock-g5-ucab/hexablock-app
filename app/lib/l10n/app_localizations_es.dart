// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get auth_loginAction => 'Iniciar sesión';

  @override
  String get auth_registerAction => 'Crear cuenta';

  @override
  String get common_appTitle => 'HexaBlock Suite';

  @override
  String get common_defeatTitle => 'Fin de la partida';

  @override
  String get common_languageLabel => 'Idioma';

  @override
  String get common_retry => 'Reintentar';

  @override
  String common_score(int score) {
    return 'Puntaje: $score';
  }

  @override
  String get common_settingsTitle => 'Ajustes';

  @override
  String get common_victoryTitle => '¡Victoria!';

  @override
  String get lines_title => 'Hexa Lines';

  @override
  String get merge_title => 'Hexa Merge';

  @override
  String get merge_undoAction => 'Deshacer';

  @override
  String sort_levelLabel(int number) {
    return 'Nivel $number';
  }

  @override
  String get sort_nextLevel => 'Siguiente nivel';

  @override
  String get sort_title => 'Hexa Sort';
}
