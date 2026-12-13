import 'package:flutter/foundation.dart';

import 'block_piece.dart';
import 'grid_position.dart';

/// Represents the state of a single cell on the puzzle board.
@immutable
sealed class BoardCell {
  /// Creates a board cell.
  const BoardCell();

  /// Whether another block can be placed onto this cell.
  bool get isEmpty => this is EmptyCell;

  /// Whether this cell counts as filled for row and column completion.
  bool get isOccupied => this is! EmptyCell;
}

/// Unoccupied board cell available for piece placement.
final class EmptyCell extends BoardCell {
  /// Creates an empty board cell.
  const EmptyCell();

  @override
  bool operator ==(Object other) => other is EmptyCell;

  @override
  int get hashCode => (EmptyCell).hashCode;
}

/// Standard colored block cell cleared on a single completed line.
final class FilledCell extends BoardCell {
  /// Creates a filled cell with [colorId].
  const FilledCell({required this.colorId});

  /// Color identifier for rendering this block.
  final BlockColorId colorId;

  @override
  bool operator ==(Object other) =>
      other is FilledCell && colorId == other.colorId;

  @override
  int get hashCode => Object.hash(FilledCell, colorId);
}

/// Special collectible gem cell that awards objective progress when cleared.
final class GemCell extends BoardCell {
  /// Creates a gem cell with [colorId].
  const GemCell({required this.colorId});

  /// Color identifier for rendering this gem tile.
  final BlockColorId colorId;

  @override
  bool operator ==(Object other) =>
      other is GemCell && colorId == other.colorId;

  @override
  int get hashCode => Object.hash(GemCell, colorId);
}

/// Armored ice cell requiring [hitsRemaining] line clears to break.
final class ArmoredCell extends BoardCell {
  /// Creates an armored cell with [colorId] and [hitsRemaining].
  const ArmoredCell({
    required this.colorId,
    this.hitsRemaining = 2,
  });

  /// Color identifier for rendering the underlying block.
  final BlockColorId colorId;

  /// Number of line clears needed before this cell becomes empty.
  final int hitsRemaining;

  @override
  bool operator ==(Object other) =>
      other is ArmoredCell &&
      colorId == other.colorId &&
      hitsRemaining == other.hitsRemaining;

  @override
  int get hashCode => Object.hash(ArmoredCell, colorId, hitsRemaining);
}

/// Immutable 2D grid state of the block puzzle board.
@immutable
class BoardState {
  /// Creates a board state of dimensions [rows] by [cols] backed by [cells].
  BoardState({
    required this.rows,
    required this.cols,
    required List<BoardCell> cells,
  })  : assert(cells.length == rows * cols),
        cells = List<BoardCell>.unmodifiable(cells);

  /// Creates an empty [rows] by [cols] board.
  factory BoardState.empty({int rows = 8, int cols = 8}) {
    return BoardState(
      rows: rows,
      cols: cols,
      cells: List<BoardCell>.filled(rows * cols, const EmptyCell()),
    );
  }

  /// Number of rows in the board.
  final int rows;

  /// Number of columns in the board.
  final int cols;

  /// Row-major flat list of cells on the board.
  final List<BoardCell> cells;

  /// Whether `(row, col)` falls within the board boundaries.
  bool isInside(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < cols;

  /// Returns the cell at `(row, col)`.
  BoardCell cellAt(int row, int col) => cells[row * cols + col];

  /// Number of collectible [GemCell] tiles currently on the board.
  int get remainingGemsCount => cells.whereType<GemCell>().length;

  /// Number of non-empty cells currently on the board.
  int get occupiedCount => cells.where((cell) => cell.isOccupied).length;

  /// Returns a new [BoardState] with the given [updates] applied.
  BoardState withUpdates(Map<GridPosition, BoardCell> updates) {
    if (updates.isEmpty) {
      return this;
    }
    final nextCells = List<BoardCell>.of(cells);
    for (final entry in updates.entries) {
      final pos = entry.key;
      if (isInside(pos.row, pos.col)) {
        nextCells[pos.row * cols + pos.col] = entry.value;
      }
    }
    return BoardState(rows: rows, cols: cols, cells: nextCells);
  }
}
