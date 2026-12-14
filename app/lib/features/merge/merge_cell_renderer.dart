import 'dart:math' as math;

import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/game/hex_board_view.dart';
import 'merge_palette.dart';

/// Renders a [MergeTile] inside its hexagonal cell with a value-based fill
/// color and centered adaptive-size numeral.
final class MergeCellRenderer implements CellRenderer<MergeTile> {
  const MergeCellRenderer();

  @override
  void paint(
    Canvas canvas,
    HexCoord coord,
    MergeTile cell, [
    Size size = Size.zero,
  ]) {
    if (size.isEmpty) return;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = MergePalette.fillOf(cell.value),
    );

    final label = '${cell.value}';
    final minDim = math.min(size.width, size.height);
    final scale = switch (label.length) {
      <= 2 => 0.40,
      3 => 0.32,
      _ => 0.25,
    };

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: MergePalette.foregroundOf(cell.value),
          fontSize: math.max(10.0, minDim * scale),
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    try {
      painter.layout();
      painter.paint(
        canvas,
        Offset(
          (size.width - painter.width) / 2,
          (size.height - painter.height) / 2,
        ),
      );
    } finally {
      painter.dispose();
    }
  }
}
