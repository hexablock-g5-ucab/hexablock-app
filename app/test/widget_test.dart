import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/main.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'presentation/mothers/view_model_mother.dart';

void main() {
  testWidgets(
    'should_keep_dark_mode_when_opening_lines_after_switching_theme',
    (tester) async {
      // Arrange
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      // Act
      await tester.tap(find.byKey(const Key('theme-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-lines')));
      await tester.pumpAndSettle();
      // Assert
      final context = tester.element(find.byKey(const Key('lines-score')));
      expect(Theme.of(context).brightness, Brightness.dark);
    },
  );

  for (final (language, menuTitle) in const [
    ('en', 'Choose a game'),
    ('es', 'Elige un juego'),
  ]) {
    Future<void> openMenu(WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
    }

    testWidgets('should_localize_theme_toggle_in_$language', (tester) async {
      await openMenu(tester);
      expect(
        find.byTooltip(language == 'es' ? 'Modo oscuro' : 'Dark mode'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('theme-toggle')));
      await tester.pumpAndSettle();
      expect(
        find.byTooltip(language == 'es' ? 'Modo claro' : 'Light mode'),
        findsOneWidget,
      );
    });

    testWidgets(
      'should_open_the_lines_game_when_the_lines_card_is_tapped_$language',
      (tester) async {
        // Arrange
        await openMenu(tester);
        final lines = find.byKey(const Key('open-lines'));
        await tester.ensureVisible(lines);
        // Act
        await tester.tap(lines);
        await tester.pumpAndSettle();
        // Assert
        expect(find.byKey(const Key('lines-score')), findsOneWidget);
      },
    );
    testWidgets('should_return_to_the_menu_when_back_is_tapped_$language', (
      tester,
    ) async {
      // Arrange
      await openMenu(tester);
      final lines = find.byKey(const Key('open-lines'));
      await tester.ensureVisible(lines);
      await tester.tap(lines);
      await tester.pumpAndSettle();
      // Act
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      // Assert
      expect(find.text(menuTitle), findsOneWidget);
      expect(find.byKey(const Key('lines-score')), findsNothing);
    });
  }
  testWidgets('should_consume_selected_piece_when_placed_at_board_center', (
    tester,
  ) async {
    // Arrange
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byKey(const Key('open-lines')));
    await tester.pumpAndSettle();
    final slot = find.byKey(const Key('lines-slot-0'));
    await tester.ensureVisible(slot);
    await tester.tap(slot);
    await tester.pumpAndSettle();
    final center = find.byKey(const Key('lines-cell-0-0'));
    await tester.ensureVisible(center);
    final score = find.byKey(const Key('lines-score'));
    final initialScore = tester.widget<Text>(score).data;

    // Act
    await tester.tap(center);
    await tester.pumpAndSettle();

    // Assert
    expect(slot, findsNothing);
    expect(tester.widget<Text>(score).data, isNot(initialScore));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'should_display_updated_lines_best_score_on_home_when_returning_after_defeat',
    (tester) async {
      // Arrange
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final module = ViewModelMother.defeatAfterOneTurnLinesModule();
      final providers = AppProviders(
        seeds: ViewModelMother.fixedSeeds(),
        logger: ViewModelMother.silentLogger(),
        extraModules: [module],
      );
      await tester.pumpWidget(MyApp(providers: providers));
      await tester.pumpAndSettle();
      final homeBestKey = find.byKey(const Key('lines-best-score'));
      final initialBestText = tester.widget<Text>(homeBestKey).data;

      await tester.tap(find.byKey(const Key('open-lines')));
      await tester.pumpAndSettle();

      final slot = find.byKey(const Key('lines-slot-0'));
      await tester.ensureVisible(slot);
      await tester.tap(slot);
      await tester.pumpAndSettle();
      final center = find.byKey(const Key('lines-cell-0-0'));
      await tester.ensureVisible(center);

      // Act
      await tester.tap(center);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Assert
      final updatedBestText = tester.widget<Text>(homeBestKey).data;
      expect(updatedBestText, isNot(initialBestText));
      expect(updatedBestText, contains('40'));
    },
  );

  testWidgets('should_consume_piece_when_dragged_from_tray_to_board_center', (
    tester,
  ) async {
    // Arrange
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byKey(const Key('open-lines')));
    await tester.pumpAndSettle();
    final slot = find.byKey(const Key('lines-slot-0'));
    final center = find.byKey(const Key('lines-cell-0-0'));
    final score = find.byKey(const Key('lines-score'));
    final initialScore = tester.widget<Text>(score).data;

    // Act
    final from = tester.getCenter(slot);
    final to = tester.getCenter(center);
    final piece = tester.widget<HexBoardView<TileColor>>(
      find.descendant(of: slot, matching: find.byType(HexBoardView<TileColor>)),
    );
    final drag = await tester.startGesture(from);
    await drag.moveBy(const Offset(0, -30));
    await tester.pump();
    await drag.moveTo(to);
    await tester.pump();
    for (final cell in piece.cells) {
      expect(
        find.byKey(ValueKey('preview-${cell.coord.q}-${cell.coord.r}')),
        findsOneWidget,
      );
    }
    await drag.moveTo(from);
    await tester.pump();
    expect(find.byKey(const Key('preview-0-0')), findsNothing);
    await drag.moveTo(to);
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    // Assert
    expect(slot, findsNothing);
    expect(tester.widget<Text>(score).data, isNot(initialScore));
    expect(tester.takeException(), isNull);
  });
}
