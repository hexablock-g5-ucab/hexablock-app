/// Layer 1 — entities: geometry, generic engine and the three assessed variants. Pure Dart.
library;

export 'src/board/game_state.dart';
export 'src/board/hex_board.dart';
export 'src/core/game_engine.dart';
export 'src/core/game_event.dart';
export 'src/core/game_rules.dart';
export 'src/core/ids.dart';
export 'src/core/level_builder.dart';
export 'src/core/mergeable.dart';
export 'src/core/move_history.dart';
export 'src/core/optional.dart';
export 'src/core/random.dart';
export 'src/core/undo_capabilities.dart';
export 'src/core/undoable_game_engine.dart';
export 'src/geometry/hex_geometry.dart';
export 'src/pieces/piece.dart';
export 'src/pieces/piece_source.dart';
export 'src/pieces/tile_color.dart';
export 'src/progress/game_result.dart';
export 'src/progress/high_score_progress.dart';
export 'src/progress/progress_model.dart';
export 'src/scoring/score.dart';
export 'src/scoring/scoring_policy.dart';
export 'src/variants/lines/line_clear_resolver.dart';
export 'src/variants/lines/hexa_lines_rules.dart';
export 'src/variants/lines/lines_setup.dart';
