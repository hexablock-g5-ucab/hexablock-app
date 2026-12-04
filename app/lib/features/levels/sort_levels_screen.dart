import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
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

  static const Color _cardUnlocked = Color(0xffefeae0);
  static const Color _cardCompleted = Color(0xffd9f599);
  static const Color _cardLocked = Color(0xffdddacf);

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
    final nextSetup = _nextFor(setup);
    await navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => widget.buildGameScreen(
          setup,
          nextSetup == null
              ? null
              : () => _replaceWithNextLevel(navigator, nextSetup),
        ),
      ),
    );
    if (mounted) {
      await _vm.load();
    }
  }

  void _replaceWithNextLevel(NavigatorState navigator, GameSetup nextSetup) {
    final afterNext = _nextFor(nextSetup);
    navigator.pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => widget.buildGameScreen(
          nextSetup,
          afterNext == null
              ? null
              : () => _replaceWithNextLevel(navigator, afterNext),
        ),
      ),
    );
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
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _vm.items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.5,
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
    final cardColor = item.isCompleted
        ? _cardCompleted
        : (item.isUnlocked ? _cardUnlocked : _cardLocked);
    return Card(
      color: cardColor,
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
                  Text(
                    text.sort_levelLabel(item.order),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (item.isCompleted)
                    Icon(
                      Icons.check_circle,
                      key: ValueKey('sort-level-done-${item.levelId.value}'),
                      size: 20,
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
