import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/hex_board_mother.dart';

final class HexBoardTestApi {
  final _CountingRenderer _renderer = _CountingRenderer();
  List<CellVM<TileColor>> _cells = const [];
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
