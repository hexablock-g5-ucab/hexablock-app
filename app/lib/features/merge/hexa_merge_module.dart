import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../presentation/game/game_ui_models.dart';
import '../../presentation/game/game_ui_module.dart';
import '../../presentation/game/game_view_model.dart';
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
    final engine = MergeUndoEngine(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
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
          if (vm.state.canUndo)
            Chip(
              key: const Key('merge-undo-ready'),
              label: Text(text.merge_undoReady),
            ),
        ],
      ),
    );
  }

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
        Semantics(
          liveRegion: true,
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
    child: IconButton.outlined(
      key: ValueKey('merge-dir-${direction.name}'),
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
    ),
  );
}
