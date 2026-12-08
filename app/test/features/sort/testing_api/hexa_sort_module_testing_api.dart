import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/features/sort/hexa_sort_module.dart';
import 'package:hexablock/features/sort/sort_cell_renderer.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:hexablock/presentation/screens/game_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/sort_ui_mother.dart';

/// DSL driving [HexaSortModule] inside a real [GameScreen] widget tree.
final class HexaSortModuleTestingApi {
  HexaSortModuleTestingApi(this.tester);

  final WidgetTester tester;
  late HexaSortModule _module;
  late FakeClock _clock;

  Future<HexaSortModuleTestingApi> givenStartedGame({
    required GameSetup setup,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    _clock = FakeClock(const Duration(seconds: 1));
    _module = HexaSortModule(clockFactory: () => _clock);
    final providers = AppProviders(extraModules: [_module]);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: GameScreen<PlaceStack>(
          uiModule: _module,
          createViewModel: () => providers.createViewModel<PlaceStack>(_module),
          setup: setup,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexaSortModuleTestingApi> givenSlotSelected(int index) async {
    final slotFinder = find.byKey(ValueKey('sort-slot-$index'));
    await tester.ensureVisible(slotFinder);
    await tester.tap(slotFinder);
    await tester.pump();
    return this;
  }

  Future<HexaSortModuleTestingApi> givenStackPlacedAt(
    int slot,
    HexCoord coord,
  ) async {
    await givenSlotSelected(slot);
    _clock.advance(const Duration(seconds: 1));
    final cellFinder = find.byKey(ValueKey('sort-cell-${coord.q}-${coord.r}'));
    await tester.ensureVisible(cellFinder);
    await tester.tap(cellFinder);
    await tester.pump();
    return this;
  }

  Future<HexaSortModuleTestingApi> givenSixCellsFilledForDefeat() async {
    for (var i = 0; i < 6; i++) {
      await givenStackPlacedAt(i % 3, SortUiMother.radius1Order[i]);
    }
    return this;
  }

  Future<HexaSortModuleTestingApi> whenTappingSlot(int index) async {
    await givenSlotSelected(index);
    return this;
  }

  Future<HexaSortModuleTestingApi> whenTappingCell(HexCoord coord) async {
    _clock.advance(const Duration(seconds: 1));
    final cellFinder = find.byKey(ValueKey('sort-cell-${coord.q}-${coord.r}'));
    await tester.ensureVisible(cellFinder);
    await tester.tap(cellFinder);
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexaSortModuleTestingApi> whenDraggingSlotToCell(
    int slotIndex,
    HexCoord coord,
  ) async {
    _clock.advance(const Duration(seconds: 1));
    final slotFinder = find.byKey(ValueKey('sort-slot-$slotIndex'));
    final cellFinder = find.byKey(ValueKey('sort-cell-${coord.q}-${coord.r}'));
    final from = tester.getCenter(slotFinder);
    final to = tester.getCenter(cellFinder);
    await tester.dragFrom(from, to - from);
    await tester.pumpAndSettle();
    return this;
  }

  ui.Picture whenPaintingCellWithRenderer({
    required ColorStack stack,
    Size size = const Size(64, 72),
  }) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const SortCellRenderer().paint(canvas, const HexCoord(0, 0), stack, size);
    return recorder.endRecording();
  }

  HexaSortModuleTestingApi thenScoreGoalRendered(String expectedText) {
    expect(find.byKey(const Key('sort-goal')), findsOneWidget);
    expect(find.text(expectedText), findsOneWidget);
    return this;
  }

  HexaSortModuleTestingApi thenColorGoalChipsRendered(List<TileColor> colors) {
    for (final color in colors) {
      expect(find.byKey(ValueKey('sort-goal-${color.name}')), findsOneWidget);
    }
    return this;
  }

  HexaSortModuleTestingApi thenAllThreeTraySlotsRendered() {
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(ValueKey('sort-slot-$i')), findsOneWidget);
    }
    return this;
  }

  HexaSortModuleTestingApi thenTraySlotCleared(int index) {
    expect(find.byKey(ValueKey('sort-slot-$index')), findsNothing);
    return this;
  }

  HexaSortModuleTestingApi thenFeedbackShows(String expected) {
    final textWidget = tester.widget<Text>(
      find.byKey(const Key('sort-feedback')),
    );
    expect(textWidget.data, expected);
    return this;
  }

  HexaSortModuleTestingApi thenVictoryPanelVisible() {
    expect(find.byKey(const Key('victory-panel')), findsOneWidget);
    return this;
  }

  HexaSortModuleTestingApi thenBoardGesturesDisabled() {
    final board = tester.widget<HexBoardView<ColorStack>>(
      find.byType(HexBoardView<ColorStack>).first,
    );
    expect(board.onGesture, isNull);
    return this;
  }

  HexaSortModuleTestingApi thenDefeatPanelVisible() {
    expect(find.byKey(const Key('defeat-panel')), findsOneWidget);
    return this;
  }
}
