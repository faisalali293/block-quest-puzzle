import 'package:flutter/material.dart';

import '../../../../../domain/models/block_piece.dart';
import '../../../../../domain/models/board_state.dart';
import '../../../../../domain/models/grid_position.dart';
import '../../../../../domain/use_cases/puzzle_engine.dart';
import '../../../../core/block_colors.dart';
import 'piece_preview.dart';

/// Interactive 8x8 block puzzle board supporting ghost previews and tap-to-place.
class BoardGrid extends StatelessWidget {
  /// Creates a puzzle board widget reflecting [board] and preview overlays.
  const BoardGrid({
    super.key,
    required this.board,
    required this.gridKey,
    required this.ghostPiece,
    required this.ghostAnchor,
    required this.clearPreview,
    required this.recentClearedPositions,
    required this.onCellTap,
    required this.onCellHover,
    required this.onBoardExit,
  });

  /// Current immutable board state.
  final BoardState board;

  /// Key attached directly to the inner cell matrix for exact pointer mapping.
  final GlobalKey gridKey;

  /// Active piece being dragged or tap-selected, or `null`.
  final BlockPiece? ghostPiece;

  /// Valid anchor coordinate for [ghostPiece], or `null`.
  final GridPosition? ghostAnchor;

  /// Rows and columns that would clear if [ghostPiece] drops at [ghostAnchor].
  final ClearPreview clearPreview;

  /// Cells cleared during the previous move for transient flash highlight.
  final Set<GridPosition> recentClearedPositions;

  /// Called when the user taps cell `(row, col)`.
  final ValueChanged<GridPosition> onCellTap;

  /// Called when a mouse pointer hovers over cell `(row, col)`.
  final ValueChanged<GridPosition> onCellHover;

  /// Called when a mouse pointer exits the board grid.
  final VoidCallback onBoardExit;

  Set<GridPosition> _buildGhostCells() {
    final piece = ghostPiece;
    final anchor = ghostAnchor;
    if (piece == null || anchor == null) {
      return const <GridPosition>{};
    }
    return <GridPosition>{
      for (final offset in piece.offsets)
        GridPosition(anchor.row + offset.row, anchor.col + offset.col),
    };
  }

  @override
  Widget build(BuildContext context) {
    final ghostCells = _buildGhostCells();

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: BlockColors.boardFrame,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: BlockColors.emptyCellBorder,
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: MouseRegion(
          onExit: (_) => onBoardExit(),
          child: SizedBox.expand(
            key: gridKey,
            child: Column(
              children: <Widget>[
                for (var row = 0; row < board.rows; row++)
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        for (var col = 0; col < board.cols; col++)
                          Expanded(
                            child: _BoardCellView(
                              position: GridPosition(row, col),
                              cell: board.cellAt(row, col),
                              ghostColor: ghostCells
                                      .contains(GridPosition(row, col))
                                  ? ghostPiece?.colorId
                                  : null,
                              isClearPreview: clearPreview.rows.contains(row) ||
                                  clearPreview.cols.contains(col),
                              isRecentlyCleared: recentClearedPositions
                                  .contains(GridPosition(row, col)),
                              onTap: () => onCellTap(GridPosition(row, col)),
                              onHover: () =>
                                  onCellHover(GridPosition(row, col)),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardCellView extends StatelessWidget {
  const _BoardCellView({
    required this.position,
    required this.cell,
    required this.ghostColor,
    required this.isClearPreview,
    required this.isRecentlyCleared,
    required this.onTap,
    required this.onHover,
  });

  final GridPosition position;
  final BoardCell cell;
  final BlockColorId? ghostColor;
  final bool isClearPreview;
  final bool isRecentlyCleared;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final child = switch (cell) {
      EmptyCell() => ghostColor != null
          ? BlockTile(
              colorId: ghostColor!,
              isGhost: true,
              isClearHighlighted: isClearPreview,
            )
          : AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: isRecentlyCleared
                    ? BlockColors.accentGold.withValues(alpha: 0.55)
                    : isClearPreview
                        ? BlockColors.accentGold.withValues(alpha: 0.18)
                        : BlockColors.emptyCell,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isClearPreview
                      ? BlockColors.accentGold.withValues(alpha: 0.75)
                      : BlockColors.emptyCellBorder.withValues(alpha: 0.7),
                  width: isClearPreview ? 1.4 : 0.8,
                ),
              ),
            ),
      FilledCell(:final colorId) => BlockTile(
          colorId: colorId,
          isClearHighlighted: isClearPreview,
        ),
      GemCell(:final colorId) => BlockTile(
          colorId: colorId,
          isGem: true,
          isClearHighlighted: isClearPreview,
        ),
      ArmoredCell(:final colorId, :final hitsRemaining) => BlockTile(
          colorId: colorId,
          armorHits: hitsRemaining,
          isClearHighlighted: isClearPreview,
        ),
    };

    return MouseRegion(
      onEnter: (_) => onHover(),
      child: GestureDetector(
        key: Key('board_cell_${position.row}_${position.col}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: child,
        ),
      ),
    );
  }
}
