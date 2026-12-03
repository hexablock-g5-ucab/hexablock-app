import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'game_ui_models.dart';
import 'game_view_model.dart';

/// Adapter-layer UI descriptor linking a variant's `GameId` to its localized
/// title, typed board view, move input strategy, controls and sound mappings.
abstract interface class IGameUiModule<TMove> {
  GameId get id;

  Key get scoreKey;

  String title(BuildContext context);

  Widget? buildHeader(BuildContext context, GameViewModel<TMove> vm);

  Widget buildBoard(GameViewModel<TMove> vm);

  IMoveInput<TMove> createMoveInput();

  Widget? buildControls(BuildContext context, GameViewModel<TMove> vm);

  Map<Type, String> get sounds;
}
