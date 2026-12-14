import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../presentation/prism.dart';
import 'sort_levels_view_model.dart';

/// Displays Hexa Sort levels with progressive lock/completion state and opens
/// the shared gameplay screen via [buildGameScreen] (FR-002, FR-007).
class SortLevelsScreen extends StatefulWidget {
  const SortLevelsScreen({
    super.key,
    required this.createViewModel,
    required this.buildGameScreen,
  });

  final SortLevelsViewModel Function() createViewModel;
  final Widget Function(GameSetup setup, VoidCallback? onNextLevel)
  buildGameScreen;

  @override
  State<SortLevelsScreen> createState() => _SortLevelsScreenState();
}

class _SortLevelsScreenState extends State<SortLevelsScreen> {
  late final SortLevelsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _openLevel(GameSetup setup) async {
    final navigator = Navigator.of(context);
    GameSetup? current = setup;
    while (mounted && current != null) {
      final level = current;
      final next = _nextFor(level);
      current = await navigator.push<GameSetup>(
        MaterialPageRoute<GameSetup>(
          builder: (_) => widget.buildGameScreen(
            level,
            next == null ? null : () => navigator.pop(next),
          ),
        ),
      );
    }
    if (mounted) await _vm.load();
  }

  GameSetup? _nextFor(GameSetup setup) => switch (setup.levelId) {
    Some(:final value) => _vm.nextLevelAfter(value),
    None() => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(text.sort_levelsTitle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            if (_vm.isLoading && _vm.items.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  key: Key('sort-levels-loading'),
                ),
              );
            }
            if (_vm.failure != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        text.sort_levelsLoadError,
                        key: const Key('sort-levels-error'),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        key: const Key('sort-levels-retry'),
                        onPressed: _vm.load,
                        child: Text(text.common_retry),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    Center(
                      child: GameStat(
                        Icons.auto_awesome_rounded,
                        text.sort_levelsProgress(
                          _vm.completedCount,
                          _vm.items.length,
                        ),
                        key: const Key('sort-levels-progress'),
                        progress: _vm.items.isEmpty
                            ? 0
                            : _vm.completedCount / _vm.items.length,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final (i, item) in _vm.items.indexed)
                      _LevelStop(
                        item: item,
                        index: i,
                        last: i == _vm.items.length - 1,
                        open: () => _openLevel(item.setup),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LevelStop extends StatelessWidget {
  const _LevelStop({
    required this.item,
    required this.index,
    required this.last,
    required this.open,
  });
  final SortLevelItem item;
  final int index;
  final bool last;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = context.l10n;
    final done = item.isCompleted;
    final playable = item.isUnlocked;
    final left = index.isEven;
    final palette = done
        ? const [Color(0xff21cba5), Color(0xff007968)]
        : playable
        ? const [Color(0xff9384ff), Color(0xff4932c4)]
        : [scheme.surfaceContainerHighest, scheme.surfaceContainerHigh];
    final label = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: left
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text(
          text.sort_levelLabel(item.order),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: playable ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          done
              ? text.sort_levelCompleted
              : playable
              ? text.lines_play
              : text.sort_levelLocked,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: playable ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final token = TweenAnimationBuilder<double>(
      duration: motionTime(context, 350 + index.clamp(0, 8) * 45),
      curve: Curves.easeOutBack,
      tween: Tween(begin: .75, end: 1),
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette,
          ),
          border: Border.all(
            width: 2,
            color: Colors.white.withValues(alpha: .42),
          ),
          boxShadow: [
            BoxShadow(
              color: playable
                  ? palette.last.withValues(alpha: .34)
                  : scheme.outlineVariant,
              offset: const Offset(0, 4),
            ),
            if (playable)
              BoxShadow(
                color: palette.first.withValues(alpha: .32),
                blurRadius: 22,
              ),
          ],
        ),
        child: Center(
          child: done
              ? AwardStar(
                  key: ValueKey('sort-level-done-${item.levelId.value}'),
                  size: 43,
                )
              : playable
              ? const Icon(
                  Icons.play_arrow_rounded,
                  size: 44,
                  color: Colors.white,
                )
              : Icon(
                  Icons.lock_rounded,
                  key: ValueKey('sort-level-locked-${item.levelId.value}'),
                  color: scheme.outline,
                  size: 23,
                ),
        ),
      ),
    );
    return CustomPaint(
      painter: _Trail(left, index == 0, last, scheme.outlineVariant),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('sort-level-${item.levelId.value}'),
          borderRadius: BorderRadius.circular(48),
          onTap: playable ? open : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              textDirection: left ? TextDirection.ltr : TextDirection.rtl,
              children: [
                const Spacer(flex: 3),
                Expanded(flex: 4, child: Center(child: token)),
                Expanded(flex: 8, child: label),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Match the centre of the token's flex column on alternating rows.
class _Trail extends CustomPainter {
  const _Trail(this.left, this.first, this.last, this.color);
  final bool left, first, last;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * (left ? 5 : 11) / 16;
    final mid = size.width / 2;
    final y = size.height / 2;
    final path = Path();
    if (!first) {
      path
        ..moveTo(mid, 0)
        ..cubicTo(x, 12, x, y - 24, x, y);
    }
    if (!last) {
      path
        ..moveTo(x, y)
        ..cubicTo(x, y + 24, x, size.height - 12, mid, size.height);
    }
    final paint = Paint()..color = color;
    for (final section in path.computeMetrics()) {
      for (double d = 4; d < section.length; d += 10) {
        final point = section.getTangentForOffset(d);
        if (point != null) canvas.drawCircle(point.position, 2.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Trail old) =>
      left != old.left ||
      first != old.first ||
      last != old.last ||
      color != old.color;
}
