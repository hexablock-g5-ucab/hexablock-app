import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/main.dart';

void main() {
  testWidgets('should_return_to_game_menu_when_leaving_lines', (tester) async {
    // Arrange
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MyApp());
    final lines = find.byKey(const Key('open-lines'));
    final sort = find.byKey(const Key('sort-option'));
    final merge = find.byKey(const Key('merge-option'));
    final guide = find.byKey(const Key('lines-guide'));

    // Act
    await tester.ensureVisible(lines);
    await tester.tap(lines);
    await tester.pumpAndSettle();
    final guideOpened = guide.evaluate().length;
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Assert
    expect(guideOpened, 1);
    expect(guide, findsNothing);
    expect(lines, findsOneWidget);
    expect(sort, findsOneWidget);
    expect(merge, findsOneWidget);
  });
}
