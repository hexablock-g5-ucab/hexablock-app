import '../../geometry/hex_geometry.dart';
import '../../pieces/tile_color.dart';

/// Immutable bottom-to-top stack of colored chips placed on a Hexa Sort cell.
final class ColorStack {
  ColorStack(List<TileColor> chips)
    : _chips = List<TileColor>.unmodifiable(chips) {
    if (_chips.isEmpty) {
      throw ArgumentError.value(chips, 'chips', 'must not be empty');
    }
  }

  final List<TileColor> _chips;

  List<TileColor> get chips => _chips;

  int get length => _chips.length;

  TileColor get topColor => _chips.last;

  int get topRun {
    final top = topColor;
    var count = 0;
    for (var i = _chips.length - 1; i >= 0 && _chips[i] == top; i--) {
      count++;
    }
    return count;
  }

  /// Removes [maxCount] (or the full top run) and returns `(remainingOrNull, taken)`.
  (ColorStack?, List<TileColor>) takeTopRun([int? maxCount]) {
    final run = topRun;
    final count = maxCount ?? run;
    if (count < 1 || count > run) {
      throw ArgumentError.value(maxCount, 'maxCount', 'must be in 1..$run');
    }
    final split = _chips.length - count;
    final remaining = split == 0 ? null : ColorStack(_chips.sublist(0, split));
    return (remaining, _chips.sublist(split));
  }

  ColorStack push(List<TileColor> incoming) {
    if (incoming.isEmpty) {
      throw ArgumentError.value(incoming, 'incoming', 'must not be empty');
    }
    return ColorStack([..._chips, ...incoming]);
  }

  @override
  bool operator ==(Object other) {
    if (other is! ColorStack || other._chips.length != _chips.length) {
      return false;
    }
    for (var i = 0; i < _chips.length; i++) {
      if (_chips[i] != other._chips[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_chips);
}

/// Move placing a tray stack onto [coord] at explicit match timestamp [at].
final class PlaceStack {
  PlaceStack({
    required this.trayIndex,
    required this.coord,
    this.at = Duration.zero,
  }) {
    if (at.isNegative) {
      throw ArgumentError.value(at, 'at', 'must not be negative');
    }
  }

  final int trayIndex;
  final HexCoord coord;
  final Duration at;
}
