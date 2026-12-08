import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/hex_board_mother.dart';

final class HexBoardTestApi {
  final _CountingRenderer _renderer = _CountingRenderer();
  List<CellVM<TileColor>> _cells = const [];
  final List<BoardGesture> _gestures = <BoardGesture>[];
  ScrollController? _scrollController;
  HexDirection? _direction;
  HexCoord? _touched;

  HexBoardTestApi givenARadiusTwoBoard() {
    _cells = HexBoardMother.emptyRadiusTwo();
    return this;
  }

  HexBoardTestApi givenARadiusTwoBoardWithOneTile() {
    _cells = HexBoardMother.radiusTwoWithRedCenter();
    return this;
  }

  HexBoardTestApi whenSwiping(double dx, double dy) {
    _direction = HexBoardView.directionFor(Offset(dx, dy));
    return this;
  }

  HexBoardTestApi whenDraggingDisplacement(double dx, double dy) {
    _direction = HexBoardView.directionForDisplacement(Offset(dx, dy));
    return this;
  }

  Future<HexBoardTestApi> givenSwipeableBoardInScrollable(
    WidgetTester tester, {
    double touchSlop = 8.0,
  }) async {
    _gestures.clear();
    _cells = HexBoardMother.emptyRadiusTwo();
    final controller = ScrollController();
    _scrollController = controller;
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            gestureSettings: DeviceGestureSettings(touchSlop: touchSlop),
          ),
          child: Scaffold(
            body: ListView(
              controller: controller,
              children: [
                SizedBox(
                  width: 300,
                  height: 300,
                  child: HexBoardView<TileColor>(
                    cells: _cells,
                    renderer: _renderer,
                    enableSwipes: true,
                    cellKeyPrefix: 'board-cell',
                    onGesture: _gestures.add,
                  ),
                ),
                const SizedBox(height: 900),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexBoardTestApi> givenDropEnabledBoardWithTray(
    WidgetTester tester,
  ) async {
    _gestures.clear();
    _cells = HexBoardMother.emptyRadiusTwo();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                width: 300,
                height: 300,
                child: HexBoardView<TileColor>(
                  cells: _cells,
                  renderer: _renderer,
                  enableTrayDrops: true,
                  cellKeyPrefix: 'board-cell',
                  onGesture: _gestures.add,
                ),
              ),
              Draggable<int>(
                data: 2,
                feedback: const SizedBox(width: 40, height: 40),
                child: Container(
                  key: const Key('tray-item-2'),
                  width: 60,
                  height: 60,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexBoardTestApi> whenDraggingTrayItemToOriginCell(
    WidgetTester tester,
  ) async {
    final from = tester.getCenter(find.byKey(const Key('tray-item-2')));
    final to = tester.getCenter(find.byKey(const ValueKey('board-cell-0-0')));
    await tester.dragFrom(from, to - from);
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexBoardTestApi> whenSlowDraggingOnBoard(
    WidgetTester tester,
    Offset offset,
  ) async {
    await tester.drag(find.byType(HexBoardView<TileColor>), offset);
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexBoardTestApi> whenTappingOriginCell(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('board-cell-0-0')));
    await tester.pumpAndSettle();
    return this;
  }

  HexBoardTestApi whenTouchingTheCenter() {
    const bounds = Size(300, 300);
    _touched = _view().hitTest(bounds.center(Offset.zero), bounds);
    return this;
  }

  Future<HexBoardTestApi> whenRendered(WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 300, height: 300, child: _view()),
      ),
    );
    return this;
  }

  HexBoardTestApi thenDirectionIs(String name) {
    expect(_direction?.name, name);
    return this;
  }

  HexBoardTestApi thenNoDirection() {
    expect(_direction, isNull);
    return this;
  }

  HexBoardTestApi thenTouchedOrigin() {
    expect(_touched, const HexCoord(0, 0));
    return this;
  }

  HexBoardTestApi thenRendererPaintedOnce() {
    expect(_renderer.calls, 1);
    return this;
  }

  HexBoardTestApi thenRecordedSwipeIs(HexDirection expected) {
    expect(_gestures, hasLength(1));
    expect(_gestures.single.kind, GestureKind.swipe);
    expect(_gestures.single.direction, expected);
    return this;
  }

  HexBoardTestApi thenScrollableDidNotMove() {
    expect(_scrollController?.offset, 0.0);
    return this;
  }

  HexBoardTestApi thenRecordedTapIs(HexCoord expected) {
    expect(_gestures, hasLength(1));
    expect(_gestures.single.kind, GestureKind.tap);
    expect(_gestures.single.to, expected);
    return this;
  }

  HexBoardTestApi thenRecordedDragIs({
    required int trayIndex,
    required HexCoord to,
  }) {
    expect(_gestures, hasLength(1));
    expect(_gestures.single.kind, GestureKind.drag);
    expect(_gestures.single.trayIndex, trayIndex);
    expect(_gestures.single.to, to);
    return this;
  }

  HexBoardView<TileColor> _view() =>
      HexBoardView<TileColor>(cells: _cells, renderer: _renderer);
}

final class _CountingRenderer implements CellRenderer<TileColor> {
  int calls = 0;

  @override
  void paint(
    Canvas canvas,
    HexCoord coord,
    TileColor cell, [
    Size size = Size.zero,
  ]) => calls++;
}
