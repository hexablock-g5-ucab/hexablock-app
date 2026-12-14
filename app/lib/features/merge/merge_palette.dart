import 'package:material_ui/material_ui.dart';

/// Color ramp and foreground contrast mapping for power-of-two Hexa Merge tiles.
abstract final class MergePalette {
  static const Color _darkInk = Color(0xff1e2928);
  static const Color _lightInk = Color(0xfff4f7ff);
  static const Color _superTileFill = Color(0xff1b1f2a);

  static const Map<int, Color> _fills = <int, Color>{
    2: Color(0xfff4f7ff),
    4: Color(0xff96f6cf),
    8: Color(0xffffd464),
    16: Color(0xffff9763),
    32: Color(0xffd9624c),
    64: Color(0xffb83c32),
    128: Color(0xff45cadb),
    256: Color(0xff2c8085),
    512: Color(0xff1f6066),
    1024: Color(0xff7651ce),
    2048: Color(0xff4928a4),
  };

  /// Fill color for a tile holding [value] (uses the highest tier above `2048`).
  static Color fillOf(int value) => _fills[value] ?? _superTileFill;

  /// High-contrast text color paired with [fillOf].
  static Color foregroundOf(int value) => value <= 16 ? _darkInk : _lightInk;
}
