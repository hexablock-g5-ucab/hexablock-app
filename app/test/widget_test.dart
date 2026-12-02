import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/main.dart';

void main() {
  for (final (language, menuTitle, guideTitle) in const [
    ('en', 'Choose a game', 'How to play'),
    ('es', 'Elige un juego', 'Cómo jugar'),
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

    testWidgets(
      'should_open_the_lines_guide_when_the_lines_card_is_tapped_$language',
      (tester) async {
        // Arrange
        await openMenu(tester);
        final lines = find.byKey(const Key('open-lines'));
        await tester.ensureVisible(lines);
        // Act
        await tester.tap(lines);
        await tester.pumpAndSettle();
        // Assert
        expect(find.text(guideTitle), findsOneWidget);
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
      expect(find.text(guideTitle), findsNothing);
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
    final start = find.byKey(const Key('lines-play'));
    await tester.ensureVisible(start);
    await tester.tap(start);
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
}
