import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'game_ui_models.dart';

/// Strategy for painting a variant's `TCell` inside one hexagonal tile.
///
/// [size] is the tile's bounding box, so a renderer can draw numbers (Merge)
/// or stacked chips (Sort) and not only a flat colour.
abstract interface class CellRenderer<TCell extends Object> {
  void paint(
    Canvas canvas,
    HexCoord coord,
    TCell cell, [
    Size size = Size.zero,
  ]);
}

/// Generic axial board view: draws any [BoardShape] through a typed
/// [CellRenderer] and turns taps and swipes into [BoardGesture] events.
class HexBoardView<TCell extends Object> extends StatelessWidget {
  const HexBoardView({
    super.key,
    required this.cells,
    required this.renderer,
    this.onGesture,
    this.enableSwipes = false,
    this.enableTrayDrops = false,
    this.cellKeyPrefix,
    this.cellLabel,
    this.emptyColor = const Color(0xff336360),
  });

  final List<CellVM<TCell>> cells;
  final CellRenderer<TCell> renderer;
  final void Function(BoardGesture)? onGesture;
  final bool enableSwipes;
  final bool enableTrayDrops;
  final String? cellKeyPrefix;
  final String Function(BuildContext context, HexCoord coord)? cellLabel;
  final Color emptyColor;

  static const double _minSwipeVelocity = 200;
  static const double _minSwipeDistance = 24;

  /// Resolves [position] inside [bounds] to the tile under it, or `null`.
  HexCoord? hitTest(Offset position, Size bounds) {
    if (cells.isEmpty) return null;
    final layout = HexLayout.compute(cells.map((c) => c.coord), bounds);
    for (final cell in cells) {
      if ((position - layout.centerOf(cell.coord)).distance <=
          layout.radius * 0.9) {
        return cell.coord;
      }
    }
    return null;
  }

  /// Maps a screen-space swipe velocity (y grows downwards) to the nearest of
  /// the six pointy-top directions, or `null` when it is too slow.
  static HexDirection? directionFor(Offset velocity) {
    if (velocity.distance < _minSwipeVelocity) return null;
    return _sectorDirection(velocity);
  }

  /// Maps a screen-space drag displacement (y grows downwards) to the nearest
  /// of the six pointy-top directions, or `null` when shorter than 24 px.
  static HexDirection? directionForDisplacement(Offset delta) {
    if (delta.distance < _minSwipeDistance) return null;
    return _sectorDirection(delta);
  }

  static HexDirection _sectorDirection(Offset vector) {
    final degrees = math.atan2(-vector.dy, vector.dx) * 180 / math.pi;
    final sector = ((degrees + 360 + 30) % 360) ~/ 60;
    return const [
      HexDirection.east,
      HexDirection.northEast,
      HexDirection.northWest,
      HexDirection.west,
      HexDirection.southWest,
      HexDirection.southEast,
    ][sector];
  }

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) return const SizedBox.shrink();
    final emit = onGesture;
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounds = Size(constraints.maxWidth, constraints.maxHeight);
        final layout = HexLayout.compute(cells.map((c) => c.coord), bounds);
        final tileSize = Size(
          math.max(0, HexLayout.root3 * layout.radius - 2),
          math.max(0, 2 * layout.radius - 2),
        );
        final board = Stack(
          children: [
            for (final cell in cells)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: layout.centerOf(cell.coord),
                  width: tileSize.width,
                  height: tileSize.height,
                ),
                child: ClipPath(
                  clipper: const _HexTileClipper(),
                  child: _buildCellTile(
                    context: context,
                    cell: cell,
                    emit: emit,
                  ),
                ),
              ),
          ],
        );
        if (emit == null || !enableSwipes) return board;
        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: <Type, GestureRecognizerFactory>{
            _EagerSwipePanRecognizer:
                GestureRecognizerFactoryWithHandlers<_EagerSwipePanRecognizer>(
                  _EagerSwipePanRecognizer.new,
                  (_EagerSwipePanRecognizer instance) {
                    instance.onEnd = (details) {
                      final direction =
                          directionForDisplacement(instance.dragDelta) ??
                          directionFor(details.velocity.pixelsPerSecond);
                      if (direction != null) {
                        emit(
                          BoardGesture(
                            kind: GestureKind.swipe,
                            direction: direction,
                          ),
                        );
                      }
                    };
                  },
                ),
          },
          child: board,
        );
      },
    );
  }

  Widget _buildCellTile({
    required BuildContext context,
    required CellVM<TCell> cell,
    required void Function(BoardGesture)? emit,
  }) {
    final tile = CustomPaint(
      painter: _CellPainter<TCell>(
        renderer: renderer,
        cell: cell,
        emptyColor: emptyColor,
      ),
      child: emit == null
          ? null
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: cellKeyPrefix == null
                    ? null
                    : ValueKey(
                        '$cellKeyPrefix-${cell.coord.q}-${cell.coord.r}',
                      ),
                onTap: () =>
                    emit(BoardGesture(kind: GestureKind.tap, to: cell.coord)),
                child: Semantics(label: cellLabel?.call(context, cell.coord)),
              ),
            ),
    );
    if (emit == null || !enableTrayDrops) return tile;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => emit(
        BoardGesture(
          kind: GestureKind.drag,
          trayIndex: details.data,
          to: cell.coord,
        ),
      ),
      builder: (_, candidateData, _) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: candidateData.isNotEmpty ? const Color(0x44d9f599) : null,
        ),
        child: tile,
      ),
    );
  }
}

/// Pan recognizer that yields to child tap recognizers until pointer movement
/// passes an early claim threshold, then wins over ancestor [Scrollable] axes
/// and preserves net displacement so slow or normal drags still trigger moves.
final class _EagerSwipePanRecognizer extends PanGestureRecognizer {
  Offset? _downPosition;
  Offset? _currentPosition;

  Offset get dragDelta {
    final start = _downPosition;
    final end = _currentPosition;
    if (start == null || end == null) return Offset.zero;
    return end - start;
  }

  double _claimThreshold(double? deviceTouchSlop) {
    final baseSlop =
        deviceTouchSlop ?? gestureSettings?.touchSlop ?? kTouchSlop;
    return math.max(4.0, baseSlop * 0.5);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) => globalDistanceMoved.abs() > _claimThreshold(deviceTouchSlop);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _downPosition = event.position;
    _currentPosition = event.position;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _currentPosition = event.position;
      final start = _downPosition;
      if (start != null &&
          (event.position - start).distance > _claimThreshold(null)) {
        resolve(GestureDisposition.accepted);
      }
    } else if (event is PointerUpEvent) {
      _currentPosition = event.position;
    }
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _downPosition = null;
    _currentPosition = null;
  }
}

final class _CellPainter<TCell extends Object> extends CustomPainter {
  const _CellPainter({
    required this.renderer,
    required this.cell,
    required this.emptyColor,
  });

  final CellRenderer<TCell> renderer;
  final CellVM<TCell> cell;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    switch (cell.content) {
      case Some(value: final content):
        renderer.paint(canvas, cell.coord, content, size);
      case None():
        canvas.drawRect(Offset.zero & size, Paint()..color = emptyColor);
    }
  }

  @override
  bool shouldRepaint(_CellPainter<TCell> old) =>
      old.cell.coord != cell.coord ||
      old.cell.content != cell.content ||
      old.emptyColor != emptyColor ||
      old.renderer != renderer;
}

/// Pointy-top axial layout fitted into a bounding box.
final class HexLayout {
  const HexLayout._(
    this._points,
    this._left,
    this._top,
    this.radius,
    this._origin,
  );

  static const double root3 = 1.7320508075688772;

  final Map<HexCoord, Offset> _points;
  final double _left;
  final double _top;
  final double radius;
  final Offset _origin;

  factory HexLayout.compute(Iterable<HexCoord> coords, Size bounds) {
    final points = <HexCoord, Offset>{
      for (final c in coords) c: Offset(root3 * (c.q + c.r / 2), 1.5 * c.r),
    };
    final xs = points.values.map((p) => p.dx);
    final ys = points.values.map((p) => p.dy);
    final left = xs.reduce(math.min);
    final top = ys.reduce(math.min);
    final span = Offset(xs.reduce(math.max) - left, ys.reduce(math.max) - top);
    final radius = math.min(
      bounds.width / (span.dx + root3 + .5),
      bounds.height / (span.dy + 2.5),
    );
    final origin = Offset(
      (bounds.width - span.dx * radius) / 2,
      (bounds.height - span.dy * radius) / 2,
    );
    return HexLayout._(points, left, top, radius, origin);
  }

  Offset centerOf(HexCoord coord) {
    final p = _points[coord]!;
    return Offset(
      _origin.dx + (p.dx - _left) * radius,
      _origin.dy + (p.dy - _top) * radius,
    );
  }
}

class _HexTileClipper extends CustomClipper<Path> {
  const _HexTileClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height / 4)
    ..lineTo(size.width, size.height * 3 / 4)
    ..lineTo(size.width / 2, size.height)
    ..lineTo(0, size.height * 3 / 4)
    ..lineTo(0, size.height / 4)
    ..close();

  @override
  bool shouldReclip(_HexTileClipper oldClipper) => false;
}
