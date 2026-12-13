import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/game_screen.dart';
import 'game_ui_models.dart';
import 'game_view_model.dart';

/// Adapter-layer UI descriptor linking a variant's `GameId` to its localized
/// title, typed board view, move input strategy, controls and sound mappings.
abstract interface class IGameUiModule<TMove> {
  GameId get id;

  Key get scoreKey;

  String title(BuildContext context);

  Widget? buildHeader(BuildContext context, GameViewModel<TMove> vm);

  Widget? buildPreview();

  Widget buildBoard(GameViewModel<TMove> vm);

  IMoveInput<TMove> createMoveInput();

  Widget? buildControls(BuildContext context, GameViewModel<TMove> vm);

  Map<Type, String> get sounds;
}

/// Mixin supplying default typed [GameScreen] construction for any
/// [IGameUiModule] implementation so heterogeneous catalog lookup preserves the
/// reified `TMove` parameter.
abstract mixin class TypedGameUiScreenMixin<TMove>
    implements IGameUiModule<TMove> {
  @override
  Widget? buildPreview() => null;

  Widget buildScreenWith({
    required GameViewModel<M> Function<M>(IGameUiModule<M> module)
    createViewModel,
    GameSetup? setup,
    VoidCallback? onNextLevel,
  }) => GameScreen<TMove>(
    uiModule: this,
    createViewModel: () => createViewModel<TMove>(this),
    setup: setup,
    onNextLevel: onNextLevel,
  );
}
