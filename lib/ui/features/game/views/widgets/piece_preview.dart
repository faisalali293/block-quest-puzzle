import 'package:flutter/material.dart';

import '../../../../../domain/models/block_piece.dart';
import '../../../../../domain/models/grid_position.dart';
import '../../../../core/block_colors.dart';

/// Single beveled puzzle block tile shared by the board, tray, and drag overlay.
class BlockTile extends StatelessWidget {
  /// Creates a styled tile for [colorId].
  const BlockTile({
    super.key,
    required this.colorId,
    this.isGhost = false,
    this.isGem = false,
    this.armorHits = 0,
    this.isClearHighlighted = false,
    this.borderRadius = 6,
  });

  /// Color theme for this tile.
  final BlockColorId colorId;

  /// Whether this tile is drawn as a translucent placement ghost.
  final bool isGhost;

  /// Whether this tile displays a collectible gem emblem.
  final bool isGem;

  /// Remaining armor hits (`0` if unarmored, `1` or `2` if iced).
  final int armorHits;

  /// Whether this tile belongs to a line previewed to clear.
  final bool isClearHighlighted;

  /// Corner radius applied to the tile surface.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final style = BlockColors.styleFor(colorId);
    final baseAlpha = isGhost ? 0.45 : 1.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            style.light.withValues(alpha: baseAlpha),
            style.dark.withValues(alpha: baseAlpha),
          ],
        ),
        border: Border.all(
          color: isClearHighlighted
              ? BlockColors.accentGold
              : armorHits > 0
                  ? const Color(0xFFE0F2FE)
                  : style.highlight.withValues(alpha: isGhost ? 0.6 : 0.45),
          width: isClearHighlighted || armorHits > 0 ? 1.8 : 1.0,
        ),
        boxShadow: isGhost
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: style.dark.withValues(alpha: 0.28),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (armorHits > 0)
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                color: Colors.white.withValues(
                  alpha: armorHits > 1 ? 0.34 : 0.18,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      armorHits > 1
                          ? Icons.ac_unit_rounded
                          : Icons.shield_outlined,
                      size: 13,
                      color: Colors.white,
                    ),
                    Text(
                      '$armorHits',
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.0,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else if (isGem)
            const Center(
              child: Icon(
                Icons.diamond_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders a complete polyomino [piece] scaled to [cellSize].
class BlockPieceWidget extends StatelessWidget {
  /// Creates a visual rendering of [piece] with each square sized at [cellSize].
  const BlockPieceWidget({
    super.key,
    required this.piece,
    required this.cellSize,
    this.cellGap = 2.0,
    this.isGhost = false,
  });

  /// Polyomino shape to draw.
  final BlockPiece piece;

  /// Side length of each grid unit in logical pixels.
  final double cellSize;

  /// Spacing inset around each cell tile.
  final double cellGap;

  /// Whether the piece is drawn semi-transparently.
  final bool isGhost;

  @override
  Widget build(BuildContext context) {
    final occupied = piece.offsets.toSet();
    final totalWidth = piece.width * cellSize;
    final totalHeight = piece.height * cellSize;

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var row = 0; row < piece.height; row++)
            SizedBox(
              height: cellSize,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (var col = 0; col < piece.width; col++)
                    SizedBox(
                      width: cellSize,
                      height: cellSize,
                      child: Padding(
                        padding: EdgeInsets.all(cellGap / 2),
                        child: occupied.contains(GridPosition(row, col))
                            ? BlockTile(
                                colorId: piece.colorId,
                                isGhost: isGhost,
                                borderRadius: (cellSize * 0.2).clamp(3, 8),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
