import 'package:flutter/foundation.dart';

/// Immutable row and column coordinate on a puzzle board.
@immutable
class GridPosition {
  /// Creates a coordinate at [row] and [col].
  const GridPosition(this.row, this.col);

  /// Zero-based vertical row index.
  final int row;

  /// Zero-based horizontal column index.
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPosition &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'GridPosition($row, $col)';
}
