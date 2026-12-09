import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Presentation model describing a single playable/locked level entry.
final class SortLevelItem {
  const SortLevelItem({
    required this.order,
    required this.levelId,
    required this.setup,
    required this.isUnlocked,
    required this.isCompleted,
    required this.goal,
  });

  final int order;
  final LevelId levelId;
  final GameSetup setup;
  final bool isUnlocked;
  final bool isCompleted;
  final ILevelGoal? goal;
}

/// Coordinates level catalog loading and progressive unlocking via
/// [LoadLevelsUseCase], [LoadProgressUseCase] and [LevelProgress].
class SortLevelsViewModel extends ChangeNotifier {
  SortLevelsViewModel({
    required this._loadLevels,
    required this._loadProgress,
    this.gameId = HexaSortFactory.gameId,
  });

  final UseCase<GameId, List<GameSetup>> _loadLevels;
  final UseCase<GameId, IProgressModel> _loadProgress;
  final GameId gameId;

  bool _isLoading = false;
  bool _disposed = false;
  AppFailure? _failure;
  List<SortLevelItem> _items = const <SortLevelItem>[];

  bool get isLoading => _isLoading;

  AppFailure? get failure => _failure;

  List<SortLevelItem> get items => _items;

  int get completedCount => _items.where((item) => item.isCompleted).length;

  Future<void> load() async {
    _isLoading = true;
    _failure = null;
    _notifySafely();

    final levelsResult = await _loadLevels.execute(gameId);
    final List<GameSetup> setups;
    switch (levelsResult) {
      case Failure(:final error):
        _items = const <SortLevelItem>[];
        _failure = error;
        _isLoading = false;
        _notifySafely();
        return;
      case Success(:final value):
        setups = value;
    }

    final levelIds = <LevelId>[
      for (var i = 0; i < setups.length; i++) _levelIdOf(setups[i], i + 1),
    ];
    // An empty store, unreadable data or a store failure leave no completed
    // level, so only the first level is playable (UC-004 A8, A10, A11).
    final completed = switch (await _loadProgress.execute(gameId)) {
      Success(value: LevelProgress(:final completed)) => completed,
      _ => const <LevelId>{},
    };
    final progress = levelIds.isEmpty
        ? LevelProgress(completed: completed)
        : LevelProgress(
            completed: completed,
            firstLevelId: levelIds.first,
            levelOrder: levelIds,
          );

    _items = List<SortLevelItem>.unmodifiable([
      for (var i = 0; i < setups.length; i++)
        SortLevelItem(
          order: i + 1,
          levelId: levelIds[i],
          setup: setups[i],
          isUnlocked: progress.isUnlocked(levelIds[i]),
          isCompleted: progress.completed.contains(levelIds[i]),
          goal: setups[i].spec['goal'] is ILevelGoal
              ? setups[i].spec['goal'] as ILevelGoal
              : null,
        ),
    ]);
    _isLoading = false;
    _notifySafely();
  }

  GameSetup? nextLevelAfter(LevelId current) {
    final index = _items.indexWhere((item) => item.levelId == current);
    if (index < 0 || index + 1 >= _items.length) {
      return null;
    }
    return _items[index + 1].setup;
  }

  static LevelId _levelIdOf(GameSetup setup, int order) =>
      switch (setup.levelId) {
        Some(:final value) => value,
        None() => LevelId('sort-${order.toString().padLeft(3, '0')}'),
      };

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
