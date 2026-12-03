import '../core/game_event.dart';
import '../core/ids.dart';
import '../core/optional.dart';
import 'game_result.dart';
import 'progress_model.dart';

/// Tracks completed levels and progressive unlocking for level-based
/// variants such as Hexa Sort (FR-002, FR-012; no stars in v6.3).
class LevelProgress implements IProgressModel {
  /// Creates a level progress tracker pre-populated with [completed].
  ///
  /// When [levelOrder] is provided, [isUnlocked] follows that sequence;
  /// otherwise it falls back to matching trailing numeric suffixes while
  /// preserving zero-padding width.
  LevelProgress({
    Iterable<LevelId> completed = const <LevelId>[],
    this.firstLevelId = const LevelId('sort-001'),
    List<LevelId>? levelOrder,
  }) : _completed = Set<LevelId>.of(completed),
       _levelOrder = levelOrder == null
           ? null
           : List<LevelId>.unmodifiable(levelOrder);

  static const String _completedKey = 'completed';
  static final RegExp _trailingNumber = RegExp(r'(\d+)$');

  final LevelId firstLevelId;
  final Set<LevelId> _completed;
  final List<LevelId>? _levelOrder;

  /// Read-only view of completed level identifiers.
  Set<LevelId> get completed => Set<LevelId>.unmodifiable(_completed);

  /// Records a completed level when [result] is a victory carrying a [LevelId].
  @override
  ProgressDelta record(GameResult result) {
    if (result.outcome != GameOutcome.victory) {
      return ProgressDelta(changed: false);
    }
    switch (result.levelId) {
      case None<LevelId>():
        return ProgressDelta(changed: false);
      case Some<LevelId>(value: final levelId):
        if (!_completed.add(levelId)) {
          return ProgressDelta(changed: false);
        }
        return ProgressDelta(changed: true, changes: _saved());
    }
  }

  /// Whether [levelId] can be played given the current completions.
  bool isUnlocked(LevelId levelId) {
    if (_completed.contains(levelId)) return true;
    final order = _levelOrder;
    if (order != null) {
      if (order.isEmpty) return levelId == firstLevelId;
      final index = order.indexOf(levelId);
      if (index < 0) return false;
      if (index == 0) return true;
      return _completed.contains(order[index - 1]);
    }
    if (levelId == firstLevelId) return true;
    return _isPreviousNumberCompleted(levelId);
  }

  bool _isPreviousNumberCompleted(LevelId levelId) {
    final match = _trailingNumber.firstMatch(levelId.value);
    if (match == null) return false;
    final digits = match.group(1)!;
    final number = int.tryParse(digits);
    if (number == null || number <= 1) return false;
    final unpadded = (number - 1).toString();
    final padded = unpadded.padLeft(digits.length, '0');
    if (digits.startsWith('0')) {
      return _completed.contains(
        LevelId(levelId.value.replaceRange(match.start, match.end, padded)),
      );
    }
    if (_completed.contains(
      LevelId(levelId.value.replaceRange(match.start, match.end, unpadded)),
    )) {
      return true;
    }
    return padded != unpadded &&
        _completed.contains(
          LevelId(levelId.value.replaceRange(match.start, match.end, padded)),
        );
  }

  @override
  Map<String, Object> toJson() => _saved();

  /// Replaces completed levels with saved [data].
  ///
  /// Throws a [FormatException], preserving existing progress unchanged, when
  /// `completed` is missing, not a list, or contains non-string/blank items.
  @override
  void restore(Map<String, Object> data) {
    final raw = data[_completedKey];
    if (raw is! List<Object?>) {
      throw FormatException(
        'The saved completed levels must be a list of strings',
        data,
      );
    }
    final parsed = <LevelId>{};
    for (final item in raw) {
      if (item is! String || item.trim().isEmpty) {
        throw FormatException(
          'Each completed level id must be a non-empty string',
          data,
        );
      }
      parsed.add(LevelId(item));
    }
    _completed
      ..clear()
      ..addAll(parsed);
  }

  Map<String, Object> _saved() {
    final ids = _completed.map((id) => id.value).toList()..sort();
    return <String, Object>{_completedKey: List<String>.unmodifiable(ids)};
  }
}
