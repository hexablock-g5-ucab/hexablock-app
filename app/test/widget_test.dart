import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/main.dart';

void main() {
  for (final (language, menuTitle, guideTitle) in const [
    ('en', 'Choose a game', 'How to play'),
    ('es', 'Elige un juego', 'Cómo jugar'),
  ]) {
    testWidgets(
      'should_show_localized_lines_navigation_when_locale_is_$language',
      (tester) async {
        // Arrange
        tester.platformDispatcher.localesTestValue = [Locale(language)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 640);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        // Act
        final menuWasVisible = find.text(menuTitle).evaluate().length == 1;
        final lines = find.byKey(const Key('open-lines'));
        await tester.ensureVisible(lines);
        await tester.tap(lines);
        await tester.pumpAndSettle();
        final guideWasVisible = find.text(guideTitle).evaluate().length == 1;
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Assert
        expect(menuWasVisible, isTrue);
        expect(guideWasVisible, isTrue);
        expect(find.text(guideTitle), findsNothing);
        expect(find.text(menuTitle), findsOneWidget);
        expect(lines, findsOneWidget);
        expect(find.byKey(const Key('sort-option')), findsOneWidget);
        expect(find.byKey(const Key('merge-option')), findsOneWidget);
      },
    );
  }
}
