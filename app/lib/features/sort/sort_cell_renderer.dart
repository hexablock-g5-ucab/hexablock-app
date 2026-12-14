import 'dart:math' as math;

import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/game/hex_board_view.dart';
import 'sort_palette.dart';

/// Renders a [ColorStack] bottom-to-top inside a hexagonal tile with a
/// top-color consecutive run badge centered on top of the stack.
final class SortCellRenderer implements CellRenderer<ColorStack> {
  const SortCellRenderer();

  /// Number displayed in the badge: the top-color run that triggers clears.
  static int badgeCountFor(ColorStack cell) => cell.topRun;

  static const Color _tileBase = Color(0xff202944);
  static const Color _divider = Color(0x88414e70);
  static const Color _badgeFill = Color(0xeb131939);

  @override
  void paint(
    Canvas canvas,
    HexCoord coord,
    ColorStack cell, [
    Size size = Size.zero,
  ]) {
    if (size.isEmpty) return;

    canvas.drawRect(Offset.zero & size, Paint()..color = _tileBase);

    final chips = cell.chips;
    final bandHeight = size.height / chips.length;
    final chipPaint = Paint();
    final dividerPaint = Paint()
      ..color = _divider
      ..strokeWidth = 1;

    for (var i = 0; i < chips.length; i++) {
      final bottom = size.height - i * bandHeight;
      final top = bottom - bandHeight;
      chipPaint.color = SortPalette.colorOf(chips[i]);
      canvas.drawRect(Rect.fromLTRB(0, top, size.width, bottom), chipPaint);
      if (i > 0) {
        canvas.drawLine(
          Offset(0, bottom),
          Offset(size.width, bottom),
          dividerPaint,
        );
      }
    }

    _paintCountBadge(canvas, size, badgeCountFor(cell));
  }

  static void _paintCountBadge(Canvas canvas, Size size, int count) {
    final center = Offset(size.width / 2, size.height / 2);
    final badgeRadius = math.max(9.0, math.min(size.width, size.height) * 0.21);
    canvas.drawCircle(center, badgeRadius, Paint()..color = _badgeFill);

    final painter = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(
          fontFamily: 'Roboto',
          color: const Color(0xfff7f4e9),
          fontSize: math.max(10.0, badgeRadius * 1.05),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    try {
      painter.layout();
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
    } finally {
      painter.dispose();
    }
  }
}
