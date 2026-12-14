import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../presentation/game/game_ui_models.dart';
import '../../presentation/game/game_ui_module.dart';
import '../../presentation/game/game_view_model.dart';
import '../../presentation/game/game_notice.dart';
import '../../presentation/game/hex_board_view.dart';
import 'merge_cell_renderer.dart';
import 'merge_move_input.dart';

typedef _DirSpec = ({
  HexDirection direction,
  IconData icon,
  String Function(AppLocalizations) label,
});

/// Adapter connecting `hexa-merge` to [GameModule] (application catalog) and
/// [IGameUiModule] (6-direction swipe + pad presentation with Memento undo).
final class HexaMergeModule
    with TypedGameUiScreenMixin<Slide>
    implements GameModule, IGameUiModule<Slide> {
  const HexaMergeModule({this._factory = const HexaMergeFactory()});

  final HexaMergeFactory _factory;

  static final List<List<_DirSpec>> _directionRows = <List<_DirSpec>>[
    <_DirSpec>[
      (
        direction: HexDirection.northWest,
        icon: Icons.north_west,
        label: (t) => t.merge_dirNorthWest,
      ),
      (
        direction: HexDirection.northEast,
        icon: Icons.north_east,
        label: (t) => t.merge_dirNorthEast,
      ),
    ],
    <_DirSpec>[
      (
        direction: HexDirection.west,
        icon: Icons.west,
        label: (t) => t.merge_dirWest,
      ),
      (
        direction: HexDirection.east,
        icon: Icons.east,
        label: (t) => t.merge_dirEast,
      ),
    ],
    <_DirSpec>[
      (
        direction: HexDirection.southWest,
        icon: Icons.south_west,
        label: (t) => t.merge_dirSouthWest,
      ),
      (
        direction: HexDirection.southEast,
        icon: Icons.south_east,
        label: (t) => t.merge_dirSouthEast,
      ),
    ],
  ];

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Merge';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => HexaMergeFactory.defaultBoardRadius;

  @override
  Optional<ILevelParser> get levelParser => const None<ILevelParser>();

  @override
  Key get scoreKey => const Key('merge-score');

  @override
  String title(BuildContext context) => context.l10n.merge_title;

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<MergeTile, Slide, MergeState> createSession(GameSetup setup) {
    final engine = UndoableGameEngine<MergeTile, Slide, MergeState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
      historyCapacity: 1,
    );
    return GameSession<MergeTile, Slide, MergeState>(engine);
  }

  @override
  IMoveInput<Slide> createMoveInput() => const MergeMoveInput();

  @override
  Map<Type, String> get sounds => const <Type, String>{
    TilesMerged: 'audio/merge_combine.wav',
    TargetReached: 'audio/merge_target.wav',
    GameEnded: 'audio/merge_end.wav',
  };

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<Slide> vm) {
    final gameState = vm.gameState;
    if (gameState is! MergeState) return null;
    final text = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        key: const Key('merge-header'),
        spacing: 8,
        runSpacing: 6,
        children: [
          Chip(
            key: const Key('merge-target'),
            label: Text(text.merge_targetLabel(gameState.target)),
          ),
          Chip(
            key: const Key('merge-best-tile'),
            label: Text(text.merge_bestTile(gameState.maxTile)),
          ),
          if (gameState.targetReached)
            Chip(
              key: const Key('merge-target-reached'),
              label: Text(text.merge_targetReached(gameState.target)),
            ),
        ],
      ),
    );
  }

  static const _numbers = {
    (-1, 0): 2,
    (0, 0): 16,
    (1, 0): 8,
    (0, -1): 4,
    (1, -1): 8,
    (-1, 1): 4,
    (0, 1): 2,
  };
  @override
  Widget buildPreview() => HexBoardView.preview(const MergeCellRenderer(), {
    for (final entry in _numbers.entries) entry.key: MergeTile(entry.value),
  });

  @override
  Widget buildBoard(GameViewModel<Slide> vm) {
    final ended = vm.state.outcome == GameOutcome.defeat || vm.state.isVictory;
    final typedCells = [
      for (final cell in vm.board)
        CellVM<MergeTile>(
          coord: cell.coord,
          content: switch (cell.content) {
            Some(value: final MergeTile tile) => Some<MergeTile>(tile),
            _ => const None<MergeTile>(),
          },
        ),
    ];
    return HexBoardView<MergeTile>(
      cells: typedCells,
      renderer: const MergeCellRenderer(),
      enableSwipes: true,
      cellKeyPrefix: 'merge-cell',
      cellLabel: (context, c) => context.l10n.merge_cell(c.q, c.r),
      motion: _motion(vm),
      onGesture: ended ? null : vm.onGesture,
    );
  }

  @override
  Widget? buildControls(BuildContext context, GameViewModel<Slide> vm) {
    if (vm.gameState is! MergeState) return null;
    final text = context.l10n;
    final feedback = _feedbackFor(text, vm.state);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in _directionRows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final spec in row)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _DirectionButton(
                      direction: spec.direction,
                      icon: spec.icon,
                      label: spec.label(text),
                      onPressed: () => vm.onGesture(
                        BoardGesture(
                          kind: GestureKind.swipe,
                          direction: spec.direction,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        GameNotice(
          warning: vm.state.moveRejected || vm.state.gestureIgnored,
          positive: feedback != null,
          child: Text(
            feedback ?? text.merge_swipeHint,
            key: const Key('merge-feedback'),
          ),
        ),
      ],
    );
  }

  static String? _feedbackFor(AppLocalizations text, UiState ui) {
    if (ui.moveRejected) return text.merge_invalidSlide;
    for (final event in ui.lastEvents.whereType<TilesMerged>()) {
      return text.merge_mergedPoints(event.value);
    }
    return null;
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({
    required this.direction,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final HexDirection direction;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    child: IconButton.filledTonal(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      key: ValueKey('merge-dir-${direction.name}'),
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
    ),
  );
}

BoardMotion? _motion(GameViewModel<Slide> vm) {
  final turn = vm.visualTurn;
  if (turn == null) return null;
  final before = turn.before as MergeState;
  final after = vm.gameState as MergeState;
  final direction = turn.move.direction;
  final paths = <HexCoord, HexCoord>{};
  final arrivals = <HexCoord, int>{};
  // Read each lane from its leading edge. A newly spawned tile trails
  // the occupied destinations, so it has no source in the previous frame.
  for (final edge in before.board.shape.cells) {
    if (before.board.shape.contains(edge.neighbor(direction))) continue;
    var target = edge;
    var source = edge;
    var collected = 0;
    while (before.board.shape.contains(source)) {
      final tile = before.board[source];
      if (tile != null) {
        final destination = after.board[target];
        if (destination == null) return null;
        paths[source] = target;
        arrivals[target] = (arrivals[target] ?? 0) + 1;
        collected += tile.value;
        if (collected == destination.value) {
          target = target - direction.delta;
          collected = 0;
        }
      }
      source = source - direction.delta;
    }
  }
  return BoardMotion(before, 260, (layer, t) {
    const renderer = MergeCellRenderer();
    final travel = Curves.easeOutCubic.transform((t / .68).clamp(0.0, 1.0));
    final settle = ((t - .68) / .32).clamp(0.0, 1.0);
    for (final coord in after.board.cells.keys) {
      layer.clear(coord);
    }
    if (t < .68) {
      for (final path in paths.entries) {
        layer.tile(
          renderer,
          path.key,
          before.board[path.key]!,
          to: path.value,
          travel: travel,
        );
      }
    } else {
      for (final entry in after.board.cells.entries) {
        final count = arrivals[entry.key] ?? 0;
        final pulse = count == 2 ? 4 * settle * (1 - settle) : 0.0;
        layer.tile(
          renderer,
          entry.key,
          entry.value,
          scale: count == 0
              ? Curves.easeOutBack.transform(settle)
              : 1 + .11 * pulse,
          flash: .24 * pulse,
        );
      }
    }
  });
}
