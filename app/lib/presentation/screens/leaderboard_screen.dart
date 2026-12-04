import 'dart:async';

import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../leaderboard/leaderboard_ui_models.dart';
import '../leaderboard/leaderboard_view_model.dart';

// Same values as the private palette in `main.dart` (D11).
const _paper = Color(0xfff7f4e9);
const _ink = Color(0xff1e2928);
const _mint = Color(0xffd9f599);
const _field = Color(0xff123e3d);
const _banner = Color(0xffefeae0);
const _alert = Color(0xffb3261e);
const _rule = Color(0xffcccfc3);

/// One localized text per leaderboard error (FR-014, D4).
extension LeaderboardMessages on AppLocalizations {
  String leaderboardError(LeaderboardError error) => switch (error) {
    LeaderboardError.noConnection => common_leaderboardErrorNoConnection,
    LeaderboardError.unexpected => common_leaderboardErrorUnexpected,
  };
}

/// Leaderboard screen of UC-005 flow 5 (FR-017): one tab per game, a level
/// picker for a game played in levels, and the ranked players of the
/// selected board. The leaderboard is public, so it works signed out.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, required this.createViewModel});

  final LeaderboardViewModel Function() createViewModel;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late final LeaderboardViewModel _vm;
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
    _tabs = TabController(
      length: _vm.games.length,
      initialIndex: _vm.state.gameIndex,
      vsync: this,
    );
    unawaited(_vm.load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        title: Text(
          text.common_leaderboardTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        bottom: TabBar(
          controller: _tabs,
          labelColor: _ink,
          unselectedLabelColor: _ink.withValues(alpha: 0.6),
          indicatorColor: _field,
          onTap: (index) => unawaited(_vm.selectGame(index)),
          tabs: [
            for (final game in _vm.games)
              Tab(
                key: Key('leaderboard-game-${game.id.value}'),
                text: game.title(text),
              ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final state = _vm.state;
          final game = _vm.selectedGame;
          return SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (game.hasLevels)
                      _LevelPicker(
                        levels: game.levels,
                        selected: state.level,
                        onSelected: (level) =>
                            unawaited(_vm.selectLevel(level)),
                      ),
                    Expanded(
                      child: switch (state.status) {
                        LeaderboardStatus.loading => const Center(
                          child: CircularProgressIndicator(
                            key: Key('leaderboard-loading'),
                            color: _field,
                          ),
                        ),
                        LeaderboardStatus.empty => _EmptyBoard(
                          message: text.common_leaderboardEmpty,
                        ),
                        LeaderboardStatus.failed => _FailedBoard(
                          message: text.leaderboardError(state.error!),
                          retryLabel: text.common_retry,
                          onRetry: () => unawaited(_vm.retry()),
                        ),
                        LeaderboardStatus.loaded => _RankedRows(
                          rows: state.rows,
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LevelPicker extends StatelessWidget {
  const _LevelPicker({
    required this.levels,
    required this.selected,
    required this.onSelected,
  });

  final List<LevelId> levels;
  final LevelId? selected;
  final ValueChanged<LevelId> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const Key('leaderboard-level-picker'),
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Row(
      children: [
        for (final (index, level) in levels.indexed)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: Key('leaderboard-level-${level.value}'),
              label: Text(context.l10n.common_leaderboardLevelLabel(index + 1)),
              selected: level == selected,
              selectedColor: _mint,
              onSelected: (_) => onSelected(level),
            ),
          ),
      ],
    ),
  );
}

class _RankedRows extends StatelessWidget {
  const _RankedRows({required this.rows});

  final List<LeaderboardRow> rows;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
    itemCount: rows.length,
    separatorBuilder: (_, _) => const Divider(height: 1, color: _rule),
    itemBuilder: (context, index) => _RankedRow(row: rows[index]),
  );
}

class _RankedRow extends StatelessWidget {
  const _RankedRow({required this.row});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.common_leaderboardRowSemantics(
      row.rank,
      row.displayName,
      row.score,
    ),
    excludeSemantics: true,
    child: Padding(
      key: Key('leaderboard-row-${row.rank}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: row.rank == 1 ? _mint : _banner,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${row.rank}',
              style: const TextStyle(fontWeight: FontWeight.w800, color: _ink),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              row.displayName,
              key: Key('leaderboard-row-name-${row.rank}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, color: _ink),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${row.score}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _field,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      key: const Key('leaderboard-empty'),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.leaderboard_outlined, size: 48, color: _field),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, color: _ink, height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _FailedBoard extends StatelessWidget {
  const _FailedBoard({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Material(
        key: const Key('leaderboard-error'),
        color: _banner,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: _alert),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                    color: _ink,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      FilledButton(
        key: const Key('leaderboard-retry'),
        style: FilledButton.styleFrom(
          backgroundColor: _field,
          foregroundColor: _paper,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onRetry,
        child: Text(
          retryLabel,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}
