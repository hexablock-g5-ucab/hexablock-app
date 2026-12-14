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
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  children: [
                    Text(
                      text.sort_levelsProgress(
                        _vm.completedCount,
                        _vm.items.length,
                      ),
                      key: const Key('sort-levels-progress'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: _vm.items.isEmpty
                            ? 0
                            : _vm.completedCount / _vm.items.length,
                      ),
                      duration: motionTime(context, 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        minHeight: 9,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _vm.items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 114,
                          ),
                      itemBuilder: (context, index) =>
                          _buildLevelCard(context, _vm.items[index]),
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

  Widget _buildLevelCard(BuildContext context, SortLevelItem item) {
    final text = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final cardColor = item.isCompleted
        ? scheme.tertiaryContainer
        : (item.isUnlocked
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh);
    return Card(
      color: cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      elevation: item.isUnlocked ? 3 : 0,
      margin: EdgeInsets.zero,
      child: InkWell(
        key: ValueKey('sort-level-${item.levelId.value}'),
        onTap: item.isUnlocked ? () => _openLevel(item.setup) : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      text.sort_levelLabel(item.order),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  if (item.isCompleted)
                    AwardStar(
                      key: ValueKey('sort-level-done-${item.levelId.value}'),
                      size: 28,
                    )
                  else if (!item.isUnlocked)
                    Icon(
                      Icons.lock,
                      key: ValueKey('sort-level-locked-${item.levelId.value}'),
                      size: 20,
                    ),
                ],
              ),
              Text(
                item.isCompleted
                    ? text.sort_levelCompleted
                    : (item.isUnlocked
                          ? text.lines_play
                          : text.sort_levelLocked),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
