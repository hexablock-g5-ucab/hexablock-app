import 'game_result.dart';

/// What recording a result changed in the progress: nothing, or the saved
/// fields that took a new value.
class ProgressDelta {
  /// Copies [changes] into an unmodifiable map.
  ProgressDelta({required this.changed, Map<String, Object> changes = const {}})
    : changes = Map<String, Object>.unmodifiable(changes);

  final bool changed;

  final Map<String, Object> changes;
}

/// The progress of a variant (Strategy): how it records a finished game and
/// how it is saved and loaded. Each model saves its own data, with no fixed
/// columns.
abstract interface class IProgressModel {
  ProgressDelta record(GameResult result);

  Map<String, Object> toJson();

  /// Replaces the progress with saved [data]. Throws a [FormatException],
  /// changing nothing, when the data cannot be read.
  void restore(Map<String, Object> data);
}
