import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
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
    TileColor.red => const Color(0xffea826f),
    TileColor.blue => const Color(0xff8bd2ea),
    TileColor.green => const Color(0xffd9f599),
    TileColor.yellow => const Color(0xffffcf68),
    TileColor.purple => const Color(0xffcbb4ec),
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
    final slot = _selectedTrayIndex ?? gesture.trayIndex;
    final anchor = gesture.to;
    if (gesture.kind != GestureKind.tap || slot == null || anchor == null) {
      return null;
    }
    return PlacePiece(trayIndex: slot, anchor: anchor, rotation: _rotation);
  }
}

/// Adapter connecting `hexa-lines` to both [GameModule] (application catalog)
/// and [IGameUiModule] (presentation widgets and input mapping).
final class HexaLinesModule
    with TypedGameUiScreenMixin<PlacePiece>
    implements GameModule, IGameUiModule<PlacePiece> {
  const HexaLinesModule({this._factory = const HexaLinesFactory()});

  final HexaLinesFactory _factory;

  static const Color _mint = Color(0xffd9f599);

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
    return Text(context.l10n.lines_streak(streak));
  }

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
      cellKeyPrefix: 'lines-cell',
      cellLabel: (context, c) => context.l10n.lines_cell(c.q, c.r),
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
                    child: InkWell(
                      onTap: piece == null
                          ? null
                          : () {
                              moveInput.selectSlot(index);
                              vm.notifyControlsChanged();
                            },
                      child: ColoredBox(
                        color: selectedSlot == index
                            ? _mint
                            : const Color(0xffdddacf),
                        child: SizedBox(
                          height: 68,
                          child: piece == null
                              ? null
                              : _buildTrayPreview(
                                  piece.rotated(
                                    selectedSlot == index ? rotation : 0,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        OutlinedButton(
          onPressed: selectedSlot == null
              ? null
              : () {
                  moveInput.rotateClockwise();
                  vm.notifyControlsChanged();
                },
          child: Text(text.lines_rotate),
        ),
        Semantics(
          liveRegion: true,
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
