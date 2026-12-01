import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildLocalizedHarness({
  required Locale locale,
  required Widget Function(BuildContext context) builder,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: appSupportedLocales,
    home: Builder(builder: builder),
  );
}

File _resolveArbFile(String fileName) {
  final direct = File('lib/l10n/$fileName');
  if (direct.existsSync()) {
    return direct;
  }
  return File('app/lib/l10n/$fileName');
}

Map<String, String> _extractCatalogEntries(File arbFile) {
  final decoded =
      jsonDecode(arbFile.readAsStringSync()) as Map<String, dynamic>;
  return <String, String>{
    for (final entry in decoded.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

Set<String> _extractPlaceholders(String template) {
  return RegExp(r'\{([a-zA-Z0-9_]+)\}')
      .allMatches(template)
      .map((match) => match.group(1)!)
      .toSet();
}

void main() {
  group('FR-014 · Localization base', () {
    testWidgets('should_resolve_english_strings_when_locale_is_en', (
      WidgetTester tester,
    ) async {
      // Arrange
      late AppLocalizations resolved;
      final app = _buildLocalizedHarness(
        locale: const Locale('en'),
        builder: (BuildContext context) {
          resolved = context.l10n;
          return Text(context.l10n.common_victoryTitle);
        },
      );

      // Act
      await tester.pumpWidget(app);

      // Assert
      expect(resolved.common_appTitle, 'HexaBlock Suite');
      expect(resolved.common_settingsTitle, 'Settings');
      expect(resolved.common_victoryTitle, 'Victory!');
      expect(resolved.common_defeatTitle, 'Game Over');
      expect(resolved.merge_undoAction, 'Undo');
      expect(resolved.sort_nextLevel, 'Next level');
      expect(find.text('Victory!'), findsOneWidget);
    });

    testWidgets('should_resolve_spanish_strings_when_locale_is_es', (
      WidgetTester tester,
    ) async {
      // Arrange
      late AppLocalizations resolved;
      final app = _buildLocalizedHarness(
        locale: const Locale('es'),
        builder: (BuildContext context) {
          resolved = context.l10n;
          return Text(context.l10n.common_victoryTitle);
        },
      );

      // Act
      await tester.pumpWidget(app);

      // Assert
      expect(resolved.common_appTitle, 'HexaBlock Suite');
      expect(resolved.common_settingsTitle, 'Ajustes');
      expect(resolved.common_victoryTitle, '¡Victoria!');
      expect(resolved.common_defeatTitle, 'Fin de la partida');
      expect(resolved.merge_undoAction, 'Deshacer');
      expect(resolved.sort_nextLevel, 'Siguiente nivel');
      expect(find.text('¡Victoria!'), findsOneWidget);
    });

    testWidgets(
      'should_interpolate_numeric_placeholders_when_formatting_score_and_level',
      (WidgetTester tester) async {
        // Arrange
        late String enScore;
        late String enZeroScore;
        late String enLevel;
        late String esScore;
        late String esLevel;

        // Act
        await tester.pumpWidget(
          _buildLocalizedHarness(
            locale: const Locale('en'),
            builder: (BuildContext context) {
              enScore = context.l10n.common_score(1250);
              enZeroScore = context.l10n.common_score(0);
              enLevel = context.l10n.sort_levelLabel(4);
              return const SizedBox.shrink();
            },
          ),
        );
        await tester.pumpWidget(
          _buildLocalizedHarness(
            locale: const Locale('es'),
            builder: (BuildContext context) {
              esScore = context.l10n.common_score(1250);
              esLevel = context.l10n.sort_levelLabel(4);
              return const SizedBox.shrink();
            },
          ),
        );

        // Assert
        expect(enScore, 'Score: 1250');
        expect(enZeroScore, 'Score: 0');
        expect(enLevel, 'Level 4');
        expect(esScore, 'Puntaje: 1250');
        expect(esLevel, 'Nivel 4');
      },
    );

    testWidgets('should_fallback_to_english_when_locale_is_unsupported', (
      WidgetTester tester,
    ) async {
      // Arrange
      late AppLocalizations resolved;
      final app = _buildLocalizedHarness(
        locale: const Locale('fr'),
        builder: (BuildContext context) {
          resolved = context.l10n;
          return Text(context.l10n.common_retry);
        },
      );

      // Act
      await tester.pumpWidget(app);

      // Assert
      expect(resolved.localeName, 'en');
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('should_resolve_base_language_when_locale_has_region_tag', (
      WidgetTester tester,
    ) async {
      // Arrange
      late AppLocalizations resolved;
      final app = _buildLocalizedHarness(
        locale: const Locale('es', 'VE'),
        builder: (BuildContext context) {
          resolved = context.l10n;
          return Text(context.l10n.common_languageLabel);
        },
      );

      // Act
      await tester.pumpWidget(app);

      // Assert
      expect(resolved.localeName, 'es');
      expect(find.text('Idioma'), findsOneWidget);
    });

    testWidgets(
      'should_render_material_ui_widgets_without_error_when_locale_is_es',
      (WidgetTester tester) async {
        // Arrange
        late String backTooltip;
        final app = _buildLocalizedHarness(
          locale: const Locale('es'),
          builder: (BuildContext context) {
            backTooltip = MaterialLocalizations.of(context).backButtonTooltip;
            return Scaffold(
              appBar: AppBar(
                leading: const BackButton(),
                title: Text(context.l10n.sort_title),
              ),
              body: Tooltip(
                message: context.l10n.common_settingsTitle,
                child: Text(context.l10n.sort_levelLabel(1)),
              ),
            );
          },
        );

        // Act
        await tester.pumpWidget(app);

        // Assert
        expect(tester.takeException(), isNull);
        expect(backTooltip, isNot('Back'));
        expect(find.text('Hexa Sort'), findsOneWidget);
        expect(find.text('Nivel 1'), findsOneWidget);
      },
    );

    test('should_enforce_arb_key_parity_prefixes_order_and_scope_when_validating_catalogs', () {
      // Arrange
      const allowedPrefixes = <String>[
        'auth_',
        'common_',
        'lines_',
        'merge_',
        'sort_',
      ];
      final enFile = _resolveArbFile('app_en.arb');
      final esFile = _resolveArbFile('app_es.arb');

      // Act
      final enEntries = _extractCatalogEntries(enFile);
      final esEntries = _extractCatalogEntries(esFile);
      final enKeys = enEntries.keys.toList();
      final esKeys = esEntries.keys.toList();
      final sortedEnKeys = List<String>.from(enKeys)..sort();
      final sortedEsKeys = List<String>.from(esKeys)..sort();

      // Assert
      expect(enKeys, isNotEmpty);
      expect(esKeys, equals(enKeys));
      expect(enKeys, orderedEquals(sortedEnKeys));
      expect(esKeys, orderedEquals(sortedEsKeys));

      for (final key in enKeys) {
        final enValue = enEntries[key]!;
        final esValue = esEntries[key]!;
        expect(enValue.trim(), isNotEmpty, reason: 'Empty EN value for $key');
        expect(esValue.trim(), isNotEmpty, reason: 'Empty ES value for $key');
        expect(
          _extractPlaceholders(esValue),
          equals(_extractPlaceholders(enValue)),
          reason: 'Placeholder mismatch between EN and ES for $key',
        );
        expect(
          allowedPrefixes.any(key.startsWith),
          isTrue,
          reason: 'Key "$key" must start with one of $allowedPrefixes',
        );
        expect(
          key.startsWith('fit_'),
          isFalse,
          reason: 'Hexa Fit was removed from scope',
        );
        expect(
          key.startsWith('sort_') && key.toLowerCase().contains('star'),
          isFalse,
          reason: 'Hexa Sort does not use stars',
        );
      }
    });
  });
}
