/// An engine whose last accepted moves can be undone.
abstract interface class IUndoable {
  bool get canUndo;

  /// Undoes the last accepted move. Returns false, changing nothing, when
  /// there is nothing to undo.
  bool undo();
}

/// An engine whose undone moves can be played again. No current mode offers
/// it.
abstract interface class IRedoable {
  bool get canRedo;

  /// Redoes the last undone move. Returns false, changing nothing, when there
  /// is nothing to redo.
  bool redo();
}
