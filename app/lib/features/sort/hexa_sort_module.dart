import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../presentation/game/game_ui_models.dart';
import '../../presentation/game/game_ui_module.dart';
import '../../presentation/game/game_view_model.dart';
import '../../presentation/game/game_notice.dart';
import '../../presentation/game/hex_board_view.dart';
import 'sort_cell_renderer.dart';
import 'sort_move_input.dart';
import 'sort_palette.dart';

/// Adapter connecting `hexa-sort` to both [GameModule] (application catalog)
/// and [IGameUiModule] (presentation widgets and input mapping).
final class HexaSortModule implements GameModule, IGameUiModule<PlaceStack> {
  const HexaSortModule({
    required this._clockFactory,
    this._factory = const HexaSortFactory(),
    this._levelParser,
  });

  final HexaSortFactory _factory;
  final IClock Function() _clockFactory;
  final ILevelParser? _levelParser;

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Sort';

  @override
  ProgressKind get progressKind => ProgressKind.levels;

  @override
  int get defaultBoardRadius => 2;

  @override
  Optional<ILevelParser> get levelParser => switch (_levelParser) {
    final parser? => Some<ILevelParser>(parser),
    null => const None<ILevelParser>(),
  };

  @override
  Key get scoreKey => const Key('sort-score');

  @override
  String title(BuildContext context) => context.l10n.sort_title;

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<ColorStack, PlaceStack, SortState> createSession(
    GameSetup setup,
  ) {
    final engine = GameEngine<ColorStack, PlaceStack, SortState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    );
    return GameSession<ColorStack, PlaceStack, SortState>(engine);
  }

  @override
  IMoveInput<PlaceStack> createMoveInput() =>
      SortMoveInput(clockFactory: _clockFactory);

  @override
  Map<Type, String> get sounds => const <Type, String>{
    StackTransferred: 'audio/sort_transfer.wav',
    StackCompleted: 'audio/sort_complete.wav',
    GoalReached: 'audio/sort_end.wav',
    GameEnded: 'audio/sort_end.wav',
  };

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<PlaceStack> vm) {
    final gameState = vm.gameState;
    if (gameState is! SortState) return null;
    final text = context.l10n;
    final goal = gameState.goal;
    final progress = goal.progress(gameState);

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (goal) {
            ScoreGoal(:final target) => Text(
              text.sort_scoreGoal(gameState.points, target),
              key: const Key('sort-goal'),
            ),
            ColorsClearedGoal(:final required) => Wrap(
              key: const Key('sort-goal'),
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final entry in required.entries)
                  Chip(
                    key: ValueKey('sort-goal-${entry.key.name}'),
                    avatar: CircleAvatar(
                      backgroundColor: SortPalette.colorOf(entry.key),
                    ),
                    label: Text(
                      text.sort_colorProgress(
                        SortPalette.labelOf(entry.key, text),
                        gameState.cleared[entry.key] ?? 0,
                        entry.value,
                      ),
                    ),
                  ),
              ],
            ),
            _ => const SizedBox.shrink(key: Key('sort-goal')),
          },
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  static final _stacks = {
    (-1, 0): ColorStack([TileColor.red, TileColor.yellow, TileColor.yellow]),
    (0, -1): ColorStack([TileColor.blue, TileColor.blue, TileColor.red]),
    (0, 0): ColorStack([
      TileColor.green,
      TileColor.yellow,
      TileColor.yellow,
      TileColor.yellow,
    ]),
    (1, 0): ColorStack([TileColor.purple, TileColor.blue, TileColor.blue]),
    (-1, 1): ColorStack([TileColor.yellow, TileColor.green, TileColor.green]),
    (0, 1): ColorStack([TileColor.red, TileColor.purple, TileColor.purple]),
  };

  @override
  Widget buildPreview() =>
      HexBoardView.preview(const SortCellRenderer(), _stacks);

  @override
  Widget buildBoard(GameViewModel<PlaceStack> vm) {
    final ended = vm.state.outcome == GameOutcome.defeat || vm.state.isVictory;
    final typedCells = [
      for (final cell in vm.board)
        CellVM<ColorStack>(
          coord: cell.coord,
          content: switch (cell.content) {
            Some(value: final ColorStack stack) => Some<ColorStack>(stack),
            _ => const None<ColorStack>(),
          },
        ),
    ];
    return HexBoardView<ColorStack>(
      cells: typedCells,
      renderer: const SortCellRenderer(),
      enableTrayDrops: true,
      cellKeyPrefix: 'sort-cell',
      cellLabel: (context, c) => context.l10n.sort_cell(c.q, c.r),
      motion: _motion(vm),
      onGesture: ended ? null : vm.onGesture,
    );
  }

  @override
  Widget? buildControls(BuildContext context, GameViewModel<PlaceStack> vm) {
    final gameState = vm.gameState;
    final moveInput = vm.input;
    if (gameState is! SortState || moveInput is! SortMoveInput) return null;
    final text = context.l10n;
    final ui = vm.state;
    final selectedSlot = moveInput.selectedTrayIndex;
    final isFreshMatch =
        gameState.elapsed == Duration.zero && gameState.lastPlacedAt == null;
    final feedback = _feedbackFor(text, ui);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (index, stack) in gameState.tray.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Semantics(
                    key: stack == null ? null : ValueKey('sort-slot-$index'),
                    label: text.sort_trayStack(index + 1, stack?.length ?? 0),
                    selected: selectedSlot == index,
                    child: _buildTraySlot(
                      index: index,
                      stack: stack,
                      selected: selectedSlot == index,
                      isFreshMatch: isFreshMatch,
                      moveInput: moveInput,
                      vm: vm,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GameNotice(
          warning: ui.moveRejected || ui.gestureIgnored,
          positive: feedback != null,
          child: Text(
            feedback ?? text.sort_placeHint,
            key: const Key('sort-feedback'),
          ),
        ),
      ],
    );
  }

  static String? _feedbackFor(AppLocalizations text, UiState ui) {
    if (ui.gestureIgnored) return text.sort_chooseStackFirst;
    if (ui.moveRejected) return text.sort_invalidPlacement;
    final completed = ui.lastEvents.whereType<StackCompleted>().length;
    if (completed > 0) return text.sort_stacksCleared(completed);
    return null;
  }

  static Widget _buildTraySlot({
    required int index,
    required ColorStack? stack,
    required bool selected,
    required bool isFreshMatch,
    required SortMoveInput moveInput,
    required GameViewModel<PlaceStack> vm,
  }) {
    final slotTile = InkWell(
      onTap: stack == null
          ? null
          : () {
              moveInput.selectSlot(index, isFreshMatch: isFreshMatch);
              vm.notifyControlsChanged();
            },
      child: TrayFrame(
        selected: selected,
        child: SizedBox(
          height: 80,
          child: stack == null ? null : _buildTrayPreview(stack),
        ),
      ),
    );
    if (stack == null) return slotTile;
    return Draggable<int>(
      data: index,
      dragAnchorStrategy: (_, _, _) => const Offset(36, 40),
      onDragStarted: () {
        moveInput.selectSlot(index, isFreshMatch: isFreshMatch);
        vm.notifyControlsChanged();
      },
      feedback: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: 72,
          height: 80,
          child: IgnorePointer(child: _buildTrayPreview(stack)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: slotTile),
      child: slotTile,
    );
  }

  static Widget _buildTrayPreview(ColorStack stack) => HexBoardView<ColorStack>(
    cells: [
      CellVM<ColorStack>(
        coord: const HexCoord(0, 0),
        content: Some<ColorStack>(stack),
      ),
    ],
    renderer: const SortCellRenderer(),
  );
}

BoardMotion? _motion(GameViewModel<PlaceStack> vm) {
  final turn = vm.visualTurn;
  if (turn == null) return null;
  final before = turn.before as SortState;
  final move = turn.move;
  final placed = before.tray[move.trayIndex]!;
  final steps = turn.events
      .where((e) => e is StackTransferred || e is StackCompleted)
      .toList();
  final affected = {move.coord};
  for (final step in steps) {
    if (step is StackTransferred) affected.addAll([step.from, step.to]);
    if (step is StackCompleted) affected.add(step.coord);
  }
  return BoardMotion(before, (160 + steps.length * 170).clamp(160, 740), (
    layer,
    t,
  ) {
    const renderer = SortCellRenderer();
    final stacks = {...before.board.cells, move.coord: placed};
    for (final coord in affected) {
      layer.clear(coord);
    }
    final time = t * (steps.length + 1);
    final phase = Curves.easeInOut.transform(time % 1);
    for (final (index, event) in steps.indexed) {
      if (time < index + 1) break;
      final active = time < index + 2;
      if (event is StackTransferred) {
        final from = stacks.remove(event.from);
        if (from == null) continue;
        final remaining = from.chips.length - event.count;
        if (remaining > 0) {
          stacks[event.from] = ColorStack(from.chips.take(remaining).toList());
        }
        final chips = List.filled(event.count, event.color);
        if (active) {
          for (final entry in stacks.entries) {
            if (affected.contains(entry.key)) {
              layer.tile(renderer, entry.key, entry.value);
            }
          }
          layer.tile(
            renderer,
            event.from,
            ColorStack(chips),
            to: event.to,
            travel: phase,
            scale: 1 - .32 * 4 * phase * (1 - phase),
            flash: .16 * phase,
          );
          return;
        }
        stacks[event.to] = ColorStack([...?stacks[event.to]?.chips, ...chips]);
      } else if (event is StackCompleted) {
        final completed = stacks.remove(event.coord);
        if (active && completed != null) {
          layer.tile(
            renderer,
            event.coord,
            completed,
            scale: 1 - phase * phase,
            flash: .65 * phase,
          );
        }
      }
    }
    for (final coord in affected) {
      final stack = stacks[coord];
      if (stack != null) {
        layer.tile(
          renderer,
          coord,
          stack,
          scale: coord == move.coord && time < 1
              ? Curves.easeOutBack.transform(time)
              : 1,
        );
      }
    }
  });
}
