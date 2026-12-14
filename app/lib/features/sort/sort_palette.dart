import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Color and localized label mapping for Hexa Sort stacks.
abstract final class SortPalette {
  static Color colorOf(TileColor color) => switch (color) {
    TileColor.red => const Color(0xffff6479),
    TileColor.blue => const Color(0xff49caff),
    TileColor.green => const Color(0xff4ce3a6),
    TileColor.yellow => const Color(0xffffcb47),
    TileColor.purple => const Color(0xffb494ff),
  };

  static String labelOf(TileColor color, AppLocalizations text) =>
      switch (color) {
        TileColor.red => text.sort_colorRed,
        TileColor.blue => text.sort_colorBlue,
        TileColor.green => text.sort_colorGreen,
        TileColor.yellow => text.sort_colorYellow,
        TileColor.purple => text.sort_colorPurple,
      };
}
