import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../prism.dart';
import 'game_notice.dart';
import 'game_ui_models.dart';
import 'game_ui_module.dart';
import 'game_view_model.dart';
import 'hex_board_view.dart';

export 'game_ui_module.dart';

/// Renders `TileColor` cells for `hexa-lines`.
final class LinesCellRenderer implements CellRenderer<TileColor> {
  const LinesCellRenderer();

  @override
  void paint(
    Canvas canvas,
    HexCoord coord,
    TileColor cell, [
    Size size = Size.zero,
  ]) => canvas.drawRect(Offset.zero & size, Paint()..color = _colorOf(cell));

  static Color _colorOf(TileColor color) => switch (color) {
    TileColor.red => const Color(0xffff6479),
    TileColor.blue => const Color(0xff49caff),
    TileColor.green => const Color(0xff4ce3a6),
    TileColor.yellow => const Color(0xffffcb47),
    TileColor.purple => const Color(0xffb494ff),
  };
}

/// Stateful input adapter for `hexa-lines`, holding the currently selected tray
/// slot and clockwise 60° rotation steps without polluting shared [UiState].
final class LinesMoveInput implements IMoveInput<PlacePiece> {
  int? _selectedTrayIndex;
  int _rotation = 0;

  int? get selectedTrayIndex => _selectedTrayIndex;

  int get rotation => _rotation;

  void selectSlot(int index) {
    _selectedTrayIndex = index;
    _rotation = 0;
  }

  void rotateClockwise() {
    if (_selectedTrayIndex == null) return;
    _rotation = (_rotation + 1) % 6;
  }

  @override
  void reset() {
    _selectedTrayIndex = null;
    _rotation = 0;
  }

  @override
  PlacePiece? toMove(BoardGesture gesture, UiState ui) {
    final slot = switch (gesture.kind) {
      GestureKind.drag => gesture.trayIndex,
      GestureKind.tap => _selectedTrayIndex ?? gesture.trayIndex,
      GestureKind.swipe => null,
    };
    final anchor = gesture.to;
    if (slot == null || slot < 0 || slot > 2 || anchor == null) {
      return null;
    }
    final pieceRotation =
        gesture.kind == GestureKind.drag && slot != _selectedTrayIndex
        ? 0
        : _rotation;
    return PlacePiece(trayIndex: slot, anchor: anchor, rotation: pieceRotation);
  }
}

/// Adapter connecting `hexa-lines` to both [GameModule] (application catalog)
/// and [IGameUiModule] (presentation widgets and input mapping).
final class HexaLinesModule
    with TypedGameUiScreenMixin<PlacePiece>
    implements GameModule, IGameUiModule<PlacePiece> {
  const HexaLinesModule({this._factory = const HexaLinesFactory()});

  final HexaLinesFactory _factory;

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Lines';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 4;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  Key get scoreKey => const Key('lines-score');

  @override
  String title(BuildContext context) => context.l10n.lines_title;

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) {
    final engine = GameEngine<TileColor, PlacePiece, LinesState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    );
    return GameSession<TileColor, PlacePiece, LinesState>(engine);
  }

  @override
  IMoveInput<PlacePiece> createMoveInput() => LinesMoveInput();

  @override
  Map<Type, String> get sounds => const <Type, String>{
    PiecePlaced: 'audio/lines_place.wav',
    LinesCleared: 'audio/lines_clear.wav',
    GameEnded: 'audio/lines_defeat.wav',
  };

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<PlacePiece> vm) {
    final gameState = vm.gameState;
    final streak = gameState is LinesState ? gameState.streak : 0;
    return GameStat(
      Icons.local_fire_department_rounded,
      context.l10n.lines_streak(streak),
      style: scoreStyle(context),
      color: const Color(0xffff7949),
    );
  }

  @override
  Widget buildPreview() => HexBoardView.preview(const LinesCellRenderer(), {
    for (var q = -2; q <= 2; q++)
      (q, 0): q == 2 ? TileColor.red : TileColor.green,
  });

  @override
  Widget buildBoard(GameViewModel<PlacePiece> vm) {
    final ended = vm.state.outcome == GameOutcome.defeat || vm.state.isVictory;
    final typedCells = [
      for (final cell in vm.board)
        CellVM<TileColor>(
          coord: cell.coord,
          content: switch (cell.content) {
            Some(value: final TileColor color) => Some<TileColor>(color),
            _ => const None<TileColor>(),
          },
        ),
    ];
    return HexBoardView<TileColor>(
      cells: typedCells,
      renderer: const LinesCellRenderer(),
      enableTrayDrops: true,
      dropPreview: (slot, anchor) {
        final state = vm.gameState;
        if (state is! LinesState) return null;
        final move = vm.input.toMove(
          BoardGesture(kind: GestureKind.drag, trayIndex: slot, to: anchor),
          vm.state,
        );
        if (move == null) return null;
        final piece = state.tray[move.trayIndex];
        if (piece == null) return null;
        final coords = piece
            .rotated(move.rotation)
            .placedAt(move.anchor)
            .keys
            .toSet();
        return (coords: coords, valid: coords.every(state.board.isFree));
      },
      cellKeyPrefix: 'lines-cell',
      cellLabel: (context, c) => context.l10n.lines_cell(c.q, c.r),
      motion: _motion(vm),
      onGesture: ended ? null : vm.onGesture,
    );
  }

  @override
  Widget? buildControls(BuildContext context, GameViewModel<PlacePiece> vm) {
    final gameState = vm.gameState;
    final moveInput = vm.input;
    if (gameState is! LinesState || moveInput is! LinesMoveInput) return null;
    final text = context.l10n;
    final ui = vm.state;
    final selectedSlot = moveInput.selectedTrayIndex;
    final rotation = moveInput.rotation;
    final feedback = _feedbackFor(text, ui);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (index, piece) in gameState.tray.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Semantics(
                    key: piece == null ? null : ValueKey('lines-slot-$index'),
                    label: text.lines_trayPiece(index + 1),
                    selected: selectedSlot == index,
                    child: _buildTraySlot(
                      index: index,
                      piece: piece,
                      selected: selectedSlot == index,
                      rotation: rotation,
                      moveInput: moveInput,
                      vm: vm,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Center(
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            icon: TweenAnimationBuilder<double>(
              key: ValueKey(rotation),
              tween: Tween(begin: -1.047, end: 0),
              duration: motionTime(context, 240),
              curve: Curves.easeOutCubic,
              builder: (context, angle, child) =>
                  Transform.rotate(angle: angle, child: child),
              child: const Icon(Icons.rotate_right_rounded, size: 20),
            ),
            onPressed: selectedSlot == null
                ? null
                : () {
                    moveInput.rotateClockwise();
                    vm.notifyControlsChanged();
                  },
            label: Text(text.lines_rotate),
          ),
        ),
        GameNotice(
          warning: ui.moveRejected || ui.gestureIgnored,
          positive: feedback != null,
          child: Text(feedback ?? text.lines_placeHint),
        ),
      ],
    );
  }

  static String? _feedbackFor(AppLocalizations text, UiState ui) {
    if (ui.gestureIgnored) return text.lines_choosePieceFirst;
    if (ui.moveRejected) return text.lines_invalidPlacement;
    final cleared = ui.lastEvents.whereType<LinesCleared>().firstOrNull?.count;
    if (cleared != null && cleared > 0) return text.lines_cleared(cleared);
    return null;
  }

  static Widget _buildTraySlot({
    required int index,
    required Piece<TileColor>? piece,
    required bool selected,
    required int rotation,
    required LinesMoveInput moveInput,
    required GameViewModel<PlacePiece> vm,
  }) {
    final slotTile = InkWell(
      onTap: piece == null
          ? null
          : () {
              moveInput.selectSlot(index);
              vm.notifyControlsChanged();
            },
      child: TrayFrame(
        selected: selected,
        child: SizedBox(
          height: 68,
          child: piece == null
              ? null
              : _buildTrayPreview(piece.rotated(selected ? rotation : 0)),
        ),
      ),
    );
    if (piece == null) return slotTile;
    return Draggable<int>(
      data: index,
      dragAnchorStrategy: (_, _, _) => const Offset(48, 48),
      onDragStarted: () {
        if (!selected) {
          moveInput.selectSlot(index);
          vm.notifyControlsChanged();
        }
      },
      feedback: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: 96,
          height: 96,
          child: IgnorePointer(
            child: Opacity(
              opacity: .45,
              child: _buildTrayPreview(piece.rotated(selected ? rotation : 0)),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: slotTile),
      child: slotTile,
    );
  }

  static Widget _buildTrayPreview(Piece<TileColor> piece) {
    final placed = piece.placedAt(const HexCoord(0, 0));
    return HexBoardView<TileColor>(
      cells: [
        for (final entry in placed.entries)
          CellVM<TileColor>(
            coord: entry.key,
            content: Some<TileColor>(entry.value),
          ),
      ],
      renderer: const LinesCellRenderer(),
    );
  }
}

BoardMotion? _motion(GameViewModel<PlacePiece> vm) {
  final turn = vm.visualTurn;
  if (turn == null) return null;
  final before = turn.before as LinesState;
  final move = turn.move;
  final placed = before.tray[move.trayIndex]!
      .rotated(move.rotation)
      .placedAt(move.anchor);
  final lines = turn.events.whereType<LinesCleared>().expand(
    (event) => event.lines,
  );
  final wave = <HexCoord, double>{};
  for (final line in lines) {
    for (final coord in before.board.shape.cells) {
      final axis = switch (line.axis) {
        HexAxis.q => coord.q,
        HexAxis.r => coord.r,
        HexAxis.s => coord.s,
      };
      if (axis == line.value) {
        final distance = (coord - move.anchor);
        wave[coord] =
            (distance.q.abs() + distance.r.abs() + distance.s.abs()) / 2;
      }
    }
  }
  return BoardMotion(before, wave.isEmpty ? 170 : 490, (layer, t) {
    const renderer = LinesCellRenderer();
    for (final entry in placed.entries) {
      if (wave.containsKey(entry.key)) continue;
      layer.clear(entry.key);
      layer.tile(
        renderer,
        entry.key,
        entry.value,
        scale: Curves.easeOutBack.transform((t * 2).clamp(0.0, 1.0)),
      );
    }
    for (final entry in wave.entries) {
      final coord = entry.key;
      final color = placed[coord] ?? before.board[coord];
      if (color == null) continue;
      final phase = ((t - .045 * entry.value) / .64).clamp(0.0, 1.0);
      final glow = 1 - (phase * 3 - 1).abs().clamp(0.0, 1.0);
      layer.tile(
        renderer,
        coord,
        color,
        scale:
            1 +
            .08 * glow -
            Curves.easeIn.transform(((phase - .3) / .7).clamp(0.0, 1.0)),
        flash: .72 * glow,
      );
    }
  });
}
