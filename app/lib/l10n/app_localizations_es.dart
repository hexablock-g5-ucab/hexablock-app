// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get auth_confirmPasswordLabel => 'Repite la contraseña';

  @override
  String get auth_displayNameLabel => 'Nombre de jugador';

  @override
  String get auth_emailLabel => 'Correo electrónico';

  @override
  String get auth_errorCheckDetails =>
      'El servidor no aceptó estos datos. Revísalos e inténtalo de nuevo.';

  @override
  String get auth_errorDisplayNameRequired => 'Escribe un nombre de jugador.';

  @override
  String get auth_errorDisplayNameTooLong => 'Usa 50 caracteres o menos.';

  @override
  String get auth_errorEmailAlreadyRegistered =>
      'Este correo ya tiene una cuenta. Inicia sesión.';

  @override
  String get auth_errorInvalidEmail => 'Escribe un correo electrónico válido.';

  @override
  String get auth_errorNoConnection =>
      'No se puede conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get auth_errorNotSupported => 'Este servidor no ofrece cuentas.';

  @override
  String get auth_errorPasswordRequired => 'Escribe tu contraseña.';

  @override
  String get auth_errorPasswordTooLong =>
      'La contraseña es demasiado larga. Usa menos caracteres, tildes o emojis.';

  @override
  String get auth_errorPasswordTooShort => 'Usa al menos 8 caracteres.';

  @override
  String get auth_errorPasswordsDoNotMatch => 'Las contraseñas no coinciden.';

  @override
  String get auth_errorSignOutFailed =>
      'No se pudo cerrar la sesión. Inténtalo de nuevo.';

  @override
  String get auth_errorUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get auth_errorWrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get auth_loginAction => 'Iniciar sesión';

  @override
  String get auth_noAccountPrompt => '¿Aún no tienes cuenta?';

  @override
  String get auth_noticeAccountCreated =>
      'Cuenta creada. Inicia sesión para continuar.';

  @override
  String get auth_noticeSessionExpired =>
      'Tu sesión expiró. Vuelve a iniciar sesión; tu progreso está a salvo en este dispositivo.';

  @override
  String get auth_passwordLabel => 'Contraseña';

  @override
  String get auth_registerAction => 'Crear cuenta';

  @override
  String get auth_registerTitle => 'Crea tu cuenta';

  @override
  String get auth_signInSubtitle =>
      'Guarda tus mejores puntajes en todos tus dispositivos.';

  @override
  String get auth_signInTitle => 'Tu cuenta';

  @override
  String get auth_signOutAction => 'Cerrar sesión';

  @override
  String get auth_signedInStatus => 'Sesión iniciada';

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
  String get common_continue => 'Seguir jugando';

  @override
  String get common_defeatTitle => 'Fin de la partida';

  @override
  String get common_languageEnglish => 'Inglés';

  @override
  String get common_languageLabel => 'Idioma';

  @override
  String get common_languageSpanish => 'Español';

  @override
  String get common_languageSystem => 'Idioma del sistema';

  @override
  String get common_leaderboardEmpty =>
      'Aún no hay puntuaciones. Termina una partida para ser el primero.';

  @override
  String get common_leaderboardErrorNoConnection =>
      'No se puede cargar la clasificación. Revisa tu conexión.';

  @override
  String get common_leaderboardErrorUnexpected =>
      'No se pudo cargar la clasificación.';

  @override
  String common_leaderboardLevelLabel(int number) {
    return 'Nivel $number';
  }

  @override
  String common_leaderboardRowSemantics(int rank, String name, int score) {
    return 'Puesto $rank, $name, $score puntos';
  }

  @override
  String get common_leaderboardTitle => 'Clasificación';

  @override
  String common_levelsProgress(int count) {
    return '$count completados';
  }

  @override
  String get common_nextLevel => 'Siguiente nivel';

  @override
  String get common_retry => 'Reintentar';

  @override
  String get common_saveFailed =>
      'No se pudo guardar la partida. Inténtalo de nuevo.';

  @override
  String common_score(int score) {
    return 'Puntaje: $score';
  }

  @override
  String get common_settingsTitle => 'Ajustes';

  @override
  String get common_soundLabel => 'Silenciar audio';

  @override
  String get common_soundMuted =>
      'Los efectos de sonido y la música están silenciados.';

  @override
  String get common_soundOn =>
      'Los efectos de sonido y la música están activos.';

  @override
  String get common_undo => 'Deshacer';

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
  String merge_bestTile(int value) {
    return 'Ficha máx.: $value';
  }

  @override
  String merge_cell(int q, int r) {
    return 'Casilla $q, $r';
  }

  @override
  String get merge_dirEast => 'Deslizar al este';

  @override
  String get merge_dirNorthEast => 'Deslizar al noreste';

  @override
  String get merge_dirNorthWest => 'Deslizar al noroeste';

  @override
  String get merge_dirSouthEast => 'Deslizar al sureste';

  @override
  String get merge_dirSouthWest => 'Deslizar al suroeste';

  @override
  String get merge_dirWest => 'Deslizar al oeste';

  @override
  String get merge_invalidSlide =>
      'Ninguna ficha puede moverse en esa dirección.';

  @override
  String merge_mergedPoints(int points) {
    return '+$points pts';
  }

  @override
  String get merge_swipeHint =>
      'Desliza en 6 direcciones o toca una flecha para combinar fichas.';

  @override
  String merge_targetLabel(int value) {
    return 'Meta: $value';
  }

  @override
  String merge_targetReached(int value) {
    return '¡Meta $value alcanzada!';
  }

  @override
  String get merge_title => 'Hexa Merge';

  @override
  String get merge_undoAction => 'Deshacer';

  @override
  String sort_cell(int q, int r) {
    return 'Casilla $q, $r';
  }

  @override
  String get sort_chooseStackFirst => 'Primero elige una pila.';

  @override
  String get sort_colorBlue => 'Azul';

  @override
  String get sort_colorGreen => 'Verde';

  @override
  String sort_colorProgress(String color, int current, int target) {
    return '$color: $current/$target';
  }

  @override
  String get sort_colorPurple => 'Morado';

  @override
  String get sort_colorRed => 'Rojo';

  @override
  String get sort_colorYellow => 'Amarillo';

  @override
  String get sort_invalidPlacement =>
      'Esa casilla ya está ocupada. Elige una casilla vacía.';

  @override
  String get sort_levelCompleted => 'Completado';

  @override
  String sort_levelLabel(int number) {
    return 'Nivel $number';
  }

  @override
  String get sort_levelLocked => 'Bloqueado';

  @override
  String get sort_levelsLoadError => 'No se pudieron cargar los niveles.';

  @override
  String sort_levelsProgress(int completed, int total) {
    return '$completed de $total completados';
  }

  @override
  String get sort_levelsTitle => 'Niveles de Hexa Sort';

  @override
  String get sort_nextLevel => 'Siguiente nivel';

  @override
  String get sort_placeHint => 'Elige una pila y toca una casilla vacía.';

  @override
  String sort_scoreGoal(int current, int target) {
    return 'Meta: $current/$target pts';
  }

  @override
  String sort_stacksCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilas completadas',
      one: '1 pila completada',
    );
    return '$_temp0';
  }

  @override
  String get sort_title => 'Hexa Sort';

  @override
  String sort_trayStack(int number, int count) {
    return 'Pila $number ($count fichas)';
  }
}
