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
  String common_bestScore(int score) {
    return 'Récord: $score';
  }

  @override
  String get common_chooseGame => 'Elige un juego';

  @override
  String get common_comingSoon => 'Próximamente';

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
  String lines_cell(int q, int r) {
    return 'Casilla $q, $r';
  }

  @override
  String get lines_choosePieceFirst => 'Primero elige una pieza.';

  @override
  String lines_cleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count líneas eliminadas',
      one: '1 línea eliminada',
    );
    return '$_temp0';
  }

  @override
  String get lines_guideGoal => 'Completa líneas en tres direcciones';

  @override
  String get lines_guideInstructions =>
      'Gira una pieza de la bandeja y colócala en un espacio libre. Cuando llenas una línea de borde a borde, sus fichas desaparecen.';

  @override
  String get lines_guideTitle => 'Cómo jugar';

  @override
  String get lines_guideUnavailable => 'Partida próximamente disponible.';

  @override
  String get lines_invalidPlacement =>
      'La pieza no cabe aquí. Prueba otra casilla o gírala.';

  @override
  String get lines_placeHint => 'Elige una pieza y toca una casilla.';

  @override
  String get lines_play => 'Jugar';

  @override
  String get lines_recordUnavailable => 'No se pudo acceder al récord local.';

  @override
  String get lines_retryRecord => 'Reintentar récord';

  @override
  String get lines_rotate => 'Girar 60°';

  @override
  String lines_streak(int count) {
    return 'Racha: $count';
  }

  @override
  String get lines_title => 'Hexa Lines';

  @override
  String lines_trayPiece(int number) {
    return 'Pieza $number';
  }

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
