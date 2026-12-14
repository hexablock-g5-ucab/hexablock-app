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
class HexBoardView<TCell extends Object> extends StatefulWidget {
  const HexBoardView({
    super.key,
    required this.cells,
    required this.renderer,
    this.onGesture,
    this.motion,
    this.dropPreview,
    this.enableSwipes = false,
    this.enableTrayDrops = false,
    this.cellKeyPrefix,
    this.cellLabel,
    this.emptyColor = const Color(0xff303d63),
  });

  /// Non-interactive miniature for a game card.
  factory HexBoardView.preview(
    CellRenderer<TCell> renderer,
    Map<(int, int), TCell> tiles,
  ) {
    return HexBoardView<TCell>(
      renderer: renderer,
      cells: [
        for (final coord in HexagonShape(2).cells)
          CellVM<TCell>(
            coord: coord,
            content: switch (tiles[(coord.q, coord.r)]) {
              final value? => Some<TCell>(value),
              null => None<TCell>(),
            },
          ),
      ],
    );
  }

  final List<CellVM<TCell>> cells;
  final CellRenderer<TCell> renderer;
  final void Function(BoardGesture)? onGesture;
  final BoardMotion? motion;
  final ({Set<HexCoord> coords, bool valid})? Function(
    int slot,
    HexCoord anchor,
  )?
  dropPreview;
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
  State<HexBoardView<TCell>> createState() => _BoardState<TCell>();

  Widget _build(BuildContext context, ValueNotifier<(int, HexCoord)?> hover) {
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
                    hover: hover,
                  ),
                ),
              ),
            if (motion case final animation?
                when !MediaQuery.disableAnimationsOf(context))
              Positioned.fill(
                child: IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    key: ObjectKey(animation.turn),
                    duration: Duration(milliseconds: animation.ms),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (_, t, _) => t == 1
                        ? const SizedBox.shrink()
                        : CustomPaint(
                            painter: _MotionPainter(
                              animation,
                              layout,
                              tileSize,
                              emptyColor,
                              t,
                            ),
                          ),
                  ),
                ),
              ),
            if (dropPreview case final preview? when emit != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: ValueListenableBuilder<(int, HexCoord)?>(
                    valueListenable: hover,
                    builder: (_, target, _) {
                      if (target == null) return const SizedBox.shrink();
                      final footprint = preview(target.$1, target.$2);
                      if (footprint == null) return const SizedBox.shrink();
                      return Stack(
                        children: [
                          for (final cell in cells)
                            if (footprint.coords.contains(cell.coord))
                              Positioned.fromRect(
                                rect: Rect.fromCenter(
                                  center: layout.centerOf(cell.coord),
                                  width: tileSize.width,
                                  height: tileSize.height,
                                ),
                                child: ClipPath(
                                  clipper: const _HexTileClipper(),
                                  child: ColoredBox(
                                    key: ValueKey(
                                      'preview-${cell.coord.q}-${cell.coord.r}',
                                    ),
                                    color: footprint.valid
                                        ? const Color(0x99d9f599)
                                        : const Color(0xaaef765d),
                                  ),
                                ),
                              ),
                        ],
                      );
                    },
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
    required ValueNotifier<(int, HexCoord)?> hover,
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
      onWillAcceptWithDetails: (details) {
        if (dropPreview != null) hover.value = (details.data, cell.coord);
        return true;
      },
      onLeave: (slot) {
        if (hover.value == (slot, cell.coord)) hover.value = null;
      },
      onAcceptWithDetails: (details) {
        hover.value = null;
        emit(
          BoardGesture(
            kind: GestureKind.drag,
            trayIndex: details.data,
            to: cell.coord,
          ),
        );
      },
      builder: (_, candidateData, _) => dropPreview != null
          ? tile
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: candidateData.isNotEmpty
                    ? const Color(0x44d9f599)
                    : null,
              ),
              child: tile,
            ),
    );
  }
}

class _BoardState<T extends Object> extends State<HexBoardView<T>> {
  final _hover = ValueNotifier<(int, HexCoord)?>(null);

  @override
  Widget build(BuildContext context) => widget._build(context, _hover);

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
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
        _paintDepth(canvas, size);
      case None():
        canvas.drawRect(Offset.zero & size, Paint()..color = emptyColor);
        _paintDepth(canvas, size, empty: true);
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

// Light from the upper left. The lower lip stays inside the hit polygon.
void _paintDepth(Canvas canvas, Size size, {bool empty = false}) {
  final rect = Offset.zero & size;
  final path = const _HexTileClipper().getClip(size);
  final depth = size.height * (empty ? .065 : .105);
  final face = path.shift(Offset(0, -depth));
  final paint = Paint();
  canvas.save();
  canvas.clipPath(path);
  canvas.drawRect(
    rect,
    paint
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: empty
            ? const [Color(0x77050e26), Color(0x06050e26), Color(0x153587eb)]
            : const [Color(0x88ffffff), Color(0x08ffffff), Color(0x280a1647)],
      ).createShader(rect),
  );
  paint.shader = null;
  if (!empty) {
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect)
        ..addPath(face, Offset.zero),
      paint..color = const Color(0x6208133b),
    );
    canvas.restore();
    canvas.drawPath(
      face,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .034
        ..color = const Color(0x51ffffff),
    );
  }
  canvas.drawPath(
    path,
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .06
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: empty
            ? const [Color(0x6606122b), Color(0x407091ca)]
            : const [Color(0xcfffffff), Color(0x18ffffff)],
      ).createShader(rect),
  );
  canvas.restore();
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

class TrayFrame extends StatelessWidget {
  const TrayFrame({super.key, required this.selected, required this.child});
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150),
    curve: Curves.easeOut,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: selected
            ? const [Color(0xff5851cf), Color(0xff1e2659)]
            : [
                Theme.of(context).colorScheme.surfaceContainerHigh,
                Theme.of(context).colorScheme.surfaceContainerHighest,
              ],
      ),
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        if (selected)
          const BoxShadow(
            color: Color(0x665959ee),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
      ],
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: selected ? const Color(0xff69eadf) : const Color(0x406b79b8),
        width: selected ? 3 : 1,
      ),
    ),
    child: AnimatedScale(
      scale: selected ? 1.065 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 230),
      curve: Curves.easeOutBack,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: child,
      ),
    ),
  );
}

/// Paint over the final board while keeping its hit targets and semantics live.
class BoardMotion {
  const BoardMotion(this.turn, this.ms, this.draw);
  final Object turn;
  final int ms;
  final void Function(TileLayer layer, double progress) draw;
}

class _MotionPainter extends CustomPainter {
  const _MotionPainter(
    this.motion,
    this.layout,
    this.tileSize,
    this.empty,
    this.progress,
  );
  final BoardMotion motion;
  final HexLayout layout;
  final Size tileSize;
  final Color empty;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    motion.draw(TileLayer(canvas, layout, tileSize, empty), progress);
  }

  @override
  bool shouldRepaint(_MotionPainter oldDelegate) => true;
}

class TileLayer {
  TileLayer(this._canvas, this._layout, this._size, this._empty);
  final Canvas _canvas;
  final HexLayout _layout;
  final Size _size;
  final Color _empty;
  late final _hex = const _HexTileClipper().getClip(_size);

  void clear(HexCoord coord) {
    _canvas.drawPath(
      _hex.shift(_layout.centerOf(coord) - _size.center(Offset.zero)),
      Paint()..color = _empty,
    );
  }

  void tile<T extends Object>(
    CellRenderer<T> renderer,
    HexCoord from,
    T content, {
    HexCoord? to,
    double travel = 0,
    double scale = 1,
    double flash = 0,
  }) {
    if (scale <= 0) return;
    final center = Offset.lerp(
      _layout.centerOf(from),
      _layout.centerOf(to ?? from),
      travel,
    )!;
    _canvas.save();
    _canvas.translate(center.dx, center.dy);
    _canvas.scale(scale);
    _canvas.translate(-_size.width / 2, -_size.height / 2);
    _canvas.clipPath(_hex);
    renderer.paint(_canvas, from, content, _size);
    _paintDepth(_canvas, _size);
    if (flash > 0) {
      _canvas.drawPath(
        _hex,
        Paint()..color = const Color(0xfffffce8).withValues(alpha: flash),
      );
    }
    _canvas.restore();
  }
}
