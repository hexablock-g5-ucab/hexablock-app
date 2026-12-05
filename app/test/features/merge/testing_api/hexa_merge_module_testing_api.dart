import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/features/merge/hexa_merge_module.dart';
import 'package:hexablock/features/merge/merge_cell_renderer.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/game_view_model.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:hexablock/presentation/screens/game_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/merge_ui_mother.dart';

/// DSL driving [HexaMergeModule] inside a real [GameScreen] widget tree.
final class HexaMergeModuleTestingApi {
  HexaMergeModuleTestingApi(this.tester);

  final WidgetTester tester;
  late HexaMergeModule _module;
  late GameViewModel<Slide> _vm;
  late int _scoreBefore;
  late List<CellVM<MergeTile>> _boardBeforeUndo;
  late List<CellVM<MergeTile>> _boardBeforeSwipe;
  int? _paintedByteCount;

  Future<HexaMergeModuleTestingApi> givenStartedGame({
    required GameSetup setup,
    HexaMergeFactory? factory,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    _module = HexaMergeModule(factory: factory ?? const HexaMergeFactory());
    final providers = AppProviders(
      extraModules: [_module],
      clockFactory: () => MergeFakeClock(const Duration(seconds: 1)),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: GameScreen<Slide>(
          uiModule: _module,
          createViewModel: () {
            _vm = providers.createViewModel<Slide>(_module);
            return _vm;
          },
          setup: setup,
        ),
      ),
    );
    await tester.pumpAndSettle();
    _boardBeforeSwipe = _snapshotCells();
    _scoreBefore = _vm.state.score.value;
    return this;
  }

  Future<HexaMergeModuleTestingApi> givenAcceptedDirectionTapsPlayed(
    int count,
  ) async {
    const cycle = [
      HexDirection.east,
      HexDirection.west,
      HexDirection.northEast,
      HexDirection.southWest,
      HexDirection.northWest,
      HexDirection.southEast,
    ];
    for (var step = 0; step < count; step++) {
      final beforeBoard = _snapshotCells();
      if (step == 4) {
        _scoreBefore = _vm.state.score.value;
        _boardBeforeUndo = beforeBoard;
      }
      for (var offset = 0; offset < cycle.length; offset++) {
        final dir = cycle[(step + offset) % cycle.length];
        await _tapDirection(dir);
        if (!_sameCells(beforeBoard, _snapshotCells())) {
          break;
        }
      }
    }
    return this;
  }

  Future<HexaMergeModuleTestingApi> givenMergedUntilTargetReached() async {
    await whenSlidingUntilTargetReached();
    return this;
  }

  Future<HexaMergeModuleTestingApi> givenNoOpDirectionAgainstWall() async {
    // Slide repeatedly until one direction leaves the board untouched.
    for (var round = 0; round < 4; round++) {
      for (final dir in HexDirection.values) {
        await _tapDirection(dir);
        if (_vm.state.moveRejected) {
          _scoreBefore = _vm.state.score.value;
          return this;
        }
      }
    }
    fail('Expected a no-op slide direction.');
  }

  Future<HexaMergeModuleTestingApi> givenThreeUndosConsumedInUi() async {
    await givenAcceptedDirectionTapsPlayed(5);
    await _tapUndo();
    await givenAcceptedDirectionTapsPlayed(1);
    await _tapUndo();
    await givenAcceptedDirectionTapsPlayed(1);
    await _tapUndo();
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenPlayingOneMoreAcceptedSlide() async {
    await givenAcceptedDirectionTapsPlayed(1);
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenSlidingUntilFirstMerge() async {
    for (var i = 0; i < 12; i++) {
      await givenAcceptedDirectionTapsPlayed(1);
      if (_vm.state.lastEvents.any((e) => e is TilesMerged)) {
        return this;
      }
    }
    fail('Expected a merge within 12 slides.');
  }

  Future<HexaMergeModuleTestingApi> whenSlidingUntilTargetReached() async {
    for (var i = 0; i < 12; i++) {
      await givenAcceptedDirectionTapsPlayed(1);
      if (_vm.state.isVictory) return this;
    }
    fail('Expected TargetReached victory banner within 12 slides.');
  }

  Future<HexaMergeModuleTestingApi> whenRepeatingLastDirectionAsNoOp() async {
    for (var i = 0; i < 4; i++) {
      _scoreBefore = _vm.state.score.value;
      await _tapDirection(HexDirection.west);
      if (_vm.state.moveRejected) return this;
    }
    _scoreBefore = _vm.state.score.value;
    await _tapDirection(HexDirection.east);
    for (var i = 0; i < 4; i++) {
      _scoreBefore = _vm.state.score.value;
      await _tapDirection(HexDirection.east);
      if (_vm.state.moveRejected) return this;
    }
    fail('Expected no-op east or west slide against edge.');
  }

  Future<HexaMergeModuleTestingApi> whenSwipingBoardAnyValidAxis() async {
    final before = _snapshotCells();
    await tester.fling(
      find.byType(HexBoardView<MergeTile>),
      const Offset(240, 0),
      900,
    );
    await tester.pumpAndSettle();
    if (_sameCells(before, _snapshotCells())) {
      await tester.fling(
        find.byType(HexBoardView<MergeTile>),
        const Offset(-240, 0),
        900,
      );
      await tester.pumpAndSettle();
    }
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenTappingUndoButton() async {
    await _tapUndo();
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenTappingContinueAfterVictory() async {
    final btn = find.byKey(const Key('victory-primary'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pumpAndSettle();
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenFillingDistinctRadiusOneBoard() async {
    await givenAcceptedDirectionTapsPlayed(5);
    return this;
  }

  Future<HexaMergeModuleTestingApi> whenPaintingTileValues(
    List<int> values,
  ) async {
    _paintedByteCount = await tester.runAsync(() async {
      const renderer = MergeCellRenderer();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      renderer.paint(canvas, const HexCoord(0, 0), MergeTile(2), Size.zero);
      for (final value in values) {
        renderer.paint(
          canvas,
          const HexCoord(0, 0),
          MergeTile(value),
          const Size(64, 64),
        );
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(64, 64);
      final bytes = await image.toByteData();
      return bytes?.lengthInBytes ?? 0;
    });
    return this;
  }

  HexaMergeModuleTestingApi thenInitialScreenRendered({
    required String expectedTitle,
    required String expectedTargetText,
    required String expectedHint,
  }) {
    expect(find.text(expectedTitle), findsOneWidget);
    expect(find.byKey(const Key('merge-score')), findsOneWidget);
    expect(find.byKey(const Key('merge-header')), findsOneWidget);
    expect(find.byKey(const Key('merge-target')), findsOneWidget);
    expect(find.text(expectedTargetText), findsOneWidget);
    expect(find.byKey(const Key('merge-best-tile')), findsOneWidget);
    for (final dir in HexDirection.values) {
      expect(find.byKey(ValueKey('merge-dir-${dir.name}')), findsOneWidget);
    }
    expect(find.byKey(const Key('merge-feedback')), findsOneWidget);
    expect(find.text(expectedHint), findsOneWidget);
    expect(
      tester
          .widget<HexBoardView<MergeTile>>(find.byType(HexBoardView<MergeTile>))
          .enableSwipes,
      isTrue,
    );
    expect(find.byKey(const Key('game-undo')), findsNothing);
    expect(find.byKey(const Key('merge-undo-ready')), findsNothing);
    return this;
  }

  HexaMergeModuleTestingApi thenPointsAwardedAndMergeFeedbackShown(
    int expectedPoints,
  ) {
    expect(_vm.state.score.value, greaterThanOrEqualTo(expectedPoints));
    expect(find.text('+$expectedPoints pts'), findsOneWidget);
    return this;
  }

  HexaMergeModuleTestingApi thenBoardChangedOnSwipe() {
    expect(_sameCells(_boardBeforeSwipe, _snapshotCells()), isFalse);
    return this;
  }

  HexaMergeModuleTestingApi thenTilesRenderedWithoutError() {
    expect(_paintedByteCount, greaterThan(0));
    return this;
  }

  HexaMergeModuleTestingApi thenInvalidSlideFeedbackShown(
    String expectedMessage,
  ) {
    expect(find.text(expectedMessage), findsOneWidget);
    expect(_vm.state.score.value, _scoreBefore);
    return this;
  }

  HexaMergeModuleTestingApi thenUndoControlsVisible() {
    expect(find.byKey(const Key('game-undo')), findsOneWidget);
    expect(find.byKey(const Key('merge-undo-ready')), findsOneWidget);
    return this;
  }

  HexaMergeModuleTestingApi thenUndoRestoredBoardAndScore() {
    expect(_vm.state.score.value, _scoreBefore);
    expect(_sameCells(_snapshotCells(), _boardBeforeUndo), isTrue);
    expect(find.byKey(const Key('game-undo')), findsNothing);
    return this;
  }

  HexaMergeModuleTestingApi thenUndoControlsPermanentlyHidden() {
    expect(_vm.state.canUndo, isFalse);
    expect(find.byKey(const Key('game-undo')), findsNothing);
    expect(find.byKey(const Key('merge-undo-ready')), findsNothing);
    return this;
  }

  HexaMergeModuleTestingApi thenVictoryBannerShownAndBoardLocked() {
    expect(find.byKey(const Key('victory-panel')), findsOneWidget);
    expect(find.byKey(const Key('merge-target-reached')), findsOneWidget);
    expect(find.text('Continue playing'), findsOneWidget);
    final board = tester.widget<HexBoardView<MergeTile>>(
      find.byType(HexBoardView<MergeTile>),
    );
    expect(board.onGesture, isNull);
    return this;
  }

  HexaMergeModuleTestingApi thenPlayResumedEndlessAfterVictory() {
    expect(find.byKey(const Key('victory-panel')), findsNothing);
    expect(find.byKey(const Key('merge-target-reached')), findsOneWidget);
    expect(find.byKey(const Key('merge-dir-east')), findsOneWidget);
    final board = tester.widget<HexBoardView<MergeTile>>(
      find.byType(HexBoardView<MergeTile>),
    );
    expect(board.onGesture, isNotNull);
    return this;
  }

  HexaMergeModuleTestingApi thenDefeatPanelShownAndBoardLocked() {
    expect(find.byKey(const Key('defeat-panel')), findsOneWidget);
    final board = tester.widget<HexBoardView<MergeTile>>(
      find.byType(HexBoardView<MergeTile>),
    );
    expect(board.onGesture, isNull);
    return this;
  }

  Future<void> _tapDirection(HexDirection direction) async {
    final btn = find.byKey(ValueKey('merge-dir-${direction.name}'));
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pump();
  }

  Future<void> _tapUndo() async {
    final undo = find.byKey(const Key('game-undo'));
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pump();
  }

  List<CellVM<MergeTile>> _snapshotCells() => [
    for (final cell in _vm.board)
      CellVM<MergeTile>(
        coord: cell.coord,
        content: switch (cell.content) {
          Some(value: final MergeTile t) => Some<MergeTile>(t),
          _ => const None<MergeTile>(),
        },
      ),
  ];

  bool _sameCells(List<CellVM<MergeTile>> a, List<CellVM<MergeTile>> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].coord != b[i].coord || a[i].content != b[i].content) {
        return false;
      }
    }
    return true;
  }
}
