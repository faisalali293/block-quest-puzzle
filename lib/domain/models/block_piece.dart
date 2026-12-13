import 'package:flutter/foundation.dart';

import 'grid_position.dart';

/// Visual color theme assigned to placed blocks and pieces.
enum BlockColorId {
  /// Bright cyan energy block.
  cyan,

  /// Warm amber gold block.
  amber,

  /// Vibrant emerald green block.
  emerald,

  /// Deep violet crystal block.
  violet,

  /// Vivid coral rose block.
  rose,

  /// Electric cobalt blue block.
  blue,
}

/// Immutable polyomino piece that players place on the board.
@immutable
class BlockPiece {
  /// Creates a block piece with normalized cell [offsets].
  const BlockPiece({
    required this.id,
    required this.name,
    required this.colorId,
    required this.offsets,
    required this.width,
    required this.height,
  });

  /// Unique catalog identifier for this piece shape.
  final String id;

  /// Human-readable display label for accessibility and debugging.
  final String name;

  /// Color palette identifier for cells created by this piece.
  final BlockColorId colorId;

  /// Relative coordinates occupied by this piece starting from `(0, 0)`.
  final List<GridPosition> offsets;

  /// Total horizontal span of this piece in board cells.
  final int width;

  /// Total vertical span of this piece in board cells.
  final int height;

  /// Number of individual cells covered by this piece.
  int get cellCount => offsets.length;

  /// Returns a copy of this piece using [newColorId].
  BlockPiece withColor(BlockColorId newColorId) {
    return BlockPiece(
      id: id,
      name: name,
      colorId: newColorId,
      offsets: offsets,
      width: width,
      height: height,
    );
  }
}
